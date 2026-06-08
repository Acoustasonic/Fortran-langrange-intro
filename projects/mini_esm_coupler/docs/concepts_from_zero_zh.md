# MiniESM Coupler 从零讲解

这份文档用于重新理解本项目。它不假设你还记得 Fortran、MPI 或地球系统模式耦合器的细节，会从“这段代码为什么存在”开始讲。

## 1. Fortran 基础能力

本仓库的 `v0` 是 `projects/final_sort_dot_product/`。它原本是课程综合作业：从配置文件读取数据文件名和最大元素数，读入浮点数组和整数数组，排序后计算点积。

这个作业虽然简单，但刚好覆盖了 Fortran 科学计算程序常用的几个基础能力。

### 文件 I/O

文件 I/O 指程序从文件读数据、向文件写结果。

在 Fortran 里，典型流程是：

```fortran
open(unit=10, file='input.nml', status='old', action='read', iostat=io_status)
read(10, nml=params)
close(10)
```

关键点：

- `open`：打开文件。
- `unit=10`：Fortran 用一个整数编号代表打开的文件。
- `status='old'`：文件必须已经存在。
- `action='read'`：只读。
- `iostat=io_status`：把错误状态保存到变量里。
- `read`：从文件读内容。
- `close`：关闭文件。

项目里还用了 `NAMELIST`：

```fortran
namelist /params/ input_file, max_elements
```

对应的配置文件类似：

```fortran
&params
  input_file = 'data/file2'
  max_elements = 7
/
```

这样做的好处是：不用改源码，只改配置文件就能切换输入数据和处理规模。真实地球系统模式也大量依赖配置文件控制运行方式。

### 动态数组

动态数组指运行时才决定大小的数组。

在综合作业中，程序先数数据文件有多少行，再决定处理多少个元素：

```fortran
allocate(a(N))
allocate(b(N))
```

这比固定写死 `real :: a(100)` 更适合科学计算，因为真实数据规模经常由输入文件或网格分辨率决定。

最后要释放内存：

```fortran
deallocate(a)
deallocate(b)
```

在 MiniESM Coupler 里，网格和物理场也都是动态分配：

```fortran
allocate(grid%lon(nlon), grid%lat(nlat), grid%area(nlon, nlat))
allocate(field%value(grid%nlon, grid%nlat))
```

这让同一套代码可以运行在不同分辨率上，例如 `24 x 12` 的海洋网格和 `48 x 24` 的大气网格。

### module

`module` 是 Fortran 里组织代码的主要方式。可以把相关类型、变量、函数和子程序放在一起。

例如 `projects/mini_esm_coupler/src/common/grid_mod.f90` 里定义了：

```fortran
module grid_mod
  type :: grid_t
    integer :: nlon = 0
    integer :: nlat = 0
    real(dp), allocatable :: lon(:)
    real(dp), allocatable :: lat(:)
    real(dp), allocatable :: area(:,:)
  end type grid_t
contains
  subroutine init_regular_grid(grid, nlon, nlat)
    ...
  end subroutine init_regular_grid
end module grid_mod
```

可以把它理解成“网格相关代码的工具箱”。别的文件通过：

```fortran
use grid_mod, only: grid_t, init_regular_grid
```

来使用其中的类型和过程。

项目里的模块分工：

| 模块 | 负责什么 |
|---|---|
| `grid_mod` | 经纬度网格、网格面积 |
| `field_mod` | 物理场，例如 SST、空气温度、热通量 |
| `regrid_mod` | 网格重映射 |
| `diagnostics_mod` | RMSE、最大误差、积分误差 |
| `time_manager_mod` | 耦合时间判断 |
| `neural_remap_mod` | 坐标网络插值 |

### 泛型 interface

泛型 `interface` 可以让不同类型的数据使用同一个过程名。

综合作业里有：

```fortran
interface sort
    module procedure sort_int
    module procedure sort_real
end interface
```

这表示：

- 如果传入整数数组，调用 `sort_int`。
- 如果传入实数数组，调用 `sort_real`。
- 用户只需要写 `call sort(a, N)`。

这有点像其他语言里的函数重载。它让主程序更干净，也展示了 Fortran 的模块化和泛型能力。

### 递归 quicksort

quicksort 是快速排序。基本思想：

1. 选一个 pivot。
2. 把数组分成小于 pivot 和大于 pivot 的两部分。
3. 分别继续排序左右两部分。

因为第 3 步会“函数调用自己”，所以代码需要写成递归：

```fortran
recursive subroutine qsort_real(arr, left, right)
```

递归的停止条件是区间长度已经不能继续分：

```fortran
if (left < right) then
    ...
end if
```

这部分可以介绍为：我不仅写了普通数组处理，还实现了一个递归排序算法，并用泛型接口支持整数和浮点数组。

## 2. coupler 具体在做什么

coupler 中文通常叫“耦合器”。在地球系统模式中，大气、海洋、陆面、海冰、化学等分量模式经常是不同代码、不同网格、不同时间步长。coupler 的任务就是让它们在正确时间交换正确变量。

本项目的 coupler 是教学版，只有两个分量：

- ocean component：产生海表温度 `SST`。
- atmosphere component：拥有空气温度 `T_air`，并根据 SST 计算感热通量。

### 步骤 1：建立两个不同网格

在 `v1_serial` 中：

```fortran
call init_regular_grid(ocean_grid, 24, 12)
call init_regular_grid(atm_grid, 48, 24)
```

含义：

- 海洋网格较粗：`24 x 12`。
- 大气网格较细：`48 x 24`。

真实耦合器也经常面对这种情况：海洋模式、大气模式和陆面模式的网格并不一样。

### 步骤 2：生成分量自己的物理场

海洋分量产生 SST：

```fortran
call fill_ocean_sst_at_time(ocean_sst, ocean_grid, real(hour, dp))
```

大气分量产生空气温度：

```fortran
call fill_air_temperature(atm_tair, atm_grid)
```

这里用的是合成函数，不是真实观测数据。这样做是为了让项目可复现，而且有解析真值可以计算误差。

### 步骤 3：判断是否到了耦合时刻

```fortran
if (is_coupling_time(hour, clock)) then
    ...
end if
```

当前设置是每 3 小时交换一次：

```fortran
integer :: coupling_dt_hour = 3
```

这模拟真实模式里的“不同分量不同步长”问题。例如大气可能 10 分钟一步，海洋可能 1 小时一步，coupler 需要决定什么时候交换。

### 步骤 4：把海洋 SST 重映射到大气网格

因为 ocean grid 和 atmosphere grid 不一样，所以不能直接把数组复制过去。

项目中做了三种传统 remapping：

```fortran
call nearest_remap(...)
call bilinear_remap(...)
call conservative_bias_correction(...)
```

这一步就是 coupler 的核心：把一个分量的场变量转换到另一个分量能使用的网格。

### 步骤 5：计算通量

大气拿到 SST 后，计算简化版感热通量：

```fortran
flux = rho_air * cp_air * ch * wind10 * (sst - tair)
```

这不是完整的大气边界层物理方案，但能表达真实耦合中的思想：海洋向大气提供 SST，大气根据 SST 和自身状态计算通量。

### 步骤 6：做诊断

项目输出：

- RMSE：平均误差。
- max abs error：最大绝对误差。
- integral mismatch：面积积分误差，也就是是否守恒。
- mean sensible heat flux：平均感热通量。

这一步很重要。真实耦合器不仅要“能交换”，还要检查交换是否合理、是否守恒、是否产生异常误差。

## 3. MPI 并行相关知识

MPI 是分布式内存并行编程接口。简单说，就是多个进程一起运行，每个进程有自己的内存，需要显式发送和接收数据。

### rank 和 size

MPI 程序启动后，每个进程都有一个编号：

```fortran
call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
call MPI_Comm_size(MPI_COMM_WORLD, size, ierr)
```

- `rank`：当前进程编号。
- `size`：总进程数。

例如 `mpirun -np 4 ./a.out`，就有 4 个进程，rank 是 0、1、2、3。

### communicator

communicator 是通信域。只有同一个 communicator 里的进程才能互相通信。

最常见的是：

```fortran
MPI_COMM_WORLD
```

它包含所有进程。

在 `v2_mpi` 里还创建了二维 Cartesian communicator：

```fortran
call MPI_Dims_create(size, 2, dims, ierr)
call MPI_Cart_create(MPI_COMM_WORLD, 2, dims, periods, reorder, cart_comm, ierr)
```

这样可以把进程组织成二维网格，更像地球系统模式里的二维区域分块。

### domain decomposition

domain decomposition 是区域分解。比如全球网格是 `48 x 24`，如果用 4 个 MPI 进程，可以把它切成 4 块，每个 rank 负责一块。

好处：

- 每个进程只算自己那块，计算更快。
- 每个进程只存一部分数据，内存压力更小。

问题：

- 边界附近计算需要邻居的数据。
- 所以需要 halo exchange。

### halo exchange

halo 是每个进程本地网格外面额外存的一圈边界数据。

如果一个 rank 负责中间某块区域，它计算边界格点时需要左边、右边、上边、下边 rank 的数据。所以每一步计算前要交换边界。

项目里 `v2_mpi` 使用：

```fortran
call MPI_Sendrecv(...)
```

`MPI_Sendrecv` 同时发送和接收，适合相邻进程交换边界，能减少死锁风险。

在代码里：

- 左右边界不是连续内存，所以先 pack 到 `send_left`、`send_right`。
- 上下边界在 Fortran 的列主序下是连续片段，可以直接发。

这是非常典型的 HPC/地球系统模式通信模式。

### reduction

局地计算结束后，每个 rank 都有自己的局地诊断量。要得到全局结果，需要 reduction：

```fortran
call MPI_Reduce(local_sum, global_sum, 1, MPI_DOUBLE_PRECISION, MPI_SUM, 0, cart_comm, ierr)
```

含义：把所有 rank 的 `local_sum` 加起来，结果放到 rank 0 的 `global_sum`。

项目中用它汇总全局通量和最大异常值。

## 4. coordinate-network remapper 怎么实现

`v3_neural` 是现代扩展。它想表达的是：传统 remapping 依赖几何插值权重，而现代 AI4Science 可以尝试学习一个从坐标到物理场的映射。

当前版本不是完整 PINN，而是一个 coordinate-network remapper。

### 输入是什么

输入是目标网格上的坐标：

```text
lon, lat
```

### 输出是什么

输出是目标网格上的 SST：

```text
SST(lon, lat)
```

### 模型形式

Fortran 里定义了一组坐标特征：

```fortran
value = coeff(1) &
      + coeff(2) * sin(lat) &
      + coeff(3) * cos(lon) &
      + coeff(4) * sin(lat) * cos(lon) &
      + coeff(5) * cos(2.0_dp * lat) &
      + coeff(6) * sin(lon) * cos(lat) &
      + coeff(7) * lon_norm * lat_norm
```

这可以理解为一个很小的“坐标网络”：输入经纬度，经过一组非线性坐标基函数，线性组合出物理场。

### 权重怎么来

权重保存在：

```text
projects/mini_esm_coupler/data/neural_weights.txt
```

权重由 Python 脚本拟合：

```text
projects/mini_esm_coupler/scripts/train_neural_remapper.py
```

这个脚本用最小二乘拟合合成 SST 场。真实研究版本可以替换成 PyTorch 或 JAX 训练的 MLP/PINN。

### Fortran 怎么使用权重

`neural_remap_mod.f90` 做三件事：

1. 读取权重文件。
2. 对目标网格每个 `(lon, lat)` 计算预测值。
3. 做守恒校正。

核心调用：

```fortran
call coordinate_network_remap("data/neural_weights.txt", ocean_grid, ocean_sst, atm_grid, sst_neural)
```

### 为什么说是 PINN-style

完整 PINN 通常会把物理方程残差写进 loss，比如：

```text
loss = data_loss + lambda1 * PDE_residual + lambda2 * conservation_loss
```

当前版本只做了两件接近 PINN 思想的事：

- 用坐标作为输入学习连续物理场。
- 在推理后加守恒约束修正。

所以介绍时要说“PINN-style prototype”，不要说已经实现了完整 PINN。

## 5. remapping 方法之间的区别

remapping 也叫 regridding 或 interpolation。它解决的问题是：源网格和目标网格不同，如何把源网格上的物理场转到目标网格。

### nearest remapping

nearest 是最近邻插值。

对目标网格每个点，找到离它最近的源网格点，直接使用那个值。

优点：

- 实现简单。
- 速度快。
- 不会产生源数据范围之外的新值。

缺点：

- 结果不平滑。
- 误差通常较大。
- 对连续物理场不够精细。

在本项目里：

```fortran
call nearest_remap(ocean_grid, ocean_sst, atm_grid, sst_nearest)
```

### bilinear remapping

bilinear 是双线性插值。

对目标点，找到它周围四个源网格点，然后按距离加权平均。

可以理解成：

```text
target = w11 * source_11
       + w12 * source_12
       + w21 * source_21
       + w22 * source_22
```

优点：

- 比 nearest 平滑。
- 对连续场通常更准确。
- 实现难度适中。

缺点：

- 不严格守恒。
- 对复杂网格、遮罩、海陆边界会更麻烦。

项目运行结果里，bilinear 的 RMSE 明显小于 nearest。

### conservation correction

守恒校正关注的不是每个点误差，而是总量是否守恒。

例如 SST 本身不是严格守恒量，但热通量、质量、水量、能量这类变量经常需要守恒。重映射后，如果面积积分变了，就可能导致模式漂移。

本项目做的是一个简单全局 bias correction：

```fortran
src_mean = area_integral(src_grid, src) / sum(src_grid%area)
dst_mean = area_integral(dst_grid, dst) / sum(dst_grid%area)
dst%value = dst%value + (src_mean - dst_mean)
```

含义：让目标场的面积平均值等于源场的面积平均值。

优点：

- 简单。
- 能显著降低全局积分误差。

缺点：

- 不是真正的一阶保守重映射。
- 只修正全局均值，不保证局地守恒。

真实 coupler 里更严肃的 conservative remapping 会计算源网格和目标网格单元的重叠面积。

### coordinate-network remapping

coordinate-network remapping 不直接查找附近网格点，而是学习：

```text
field = f(lon, lat)
```

然后在任意目标坐标上求值。

优点：

- 输出是连续函数。
- 可以在任意分辨率网格上取值。
- 可以加入物理约束，发展成 PINN。

缺点：

- 需要训练。
- 可能外推失败。
- 守恒性需要额外约束。
- 对复杂真实场不一定比传统方法稳。

### PINN-style remapping

PINN-style remapping 是在 coordinate network 基础上加物理约束。

例如可以加入：

- 守恒损失：源网格积分和目标网格积分接近。
- 平滑性损失：避免插值结果出现非物理振荡。
- PDE 残差：例如扩散方程、平流方程、椭圆方程残差。
- 边界条件损失：海岸线、极区、周期边界等。

传统方法更确定、更可解释；现代方法更灵活，但需要训练数据和物理约束。

## 6. 真实耦合器要解决的核心问题

### 分量注册

分量注册指每个模式告诉 coupler：“我是谁，我有哪些场变量，我在哪个网格上运行。”

例如：

```text
atmosphere component:
  exports: T_air, wind10m, humidity
  imports: SST, sea_ice_fraction

ocean component:
  exports: SST, ocean_current
  imports: heat_flux, freshwater_flux, wind_stress
```

本项目没有写完整注册表，但用模块和变量模拟了这个概念：

- `ocean_sst` 是 ocean 输出场。
- `atm_tair` 是 atmosphere 自己的状态场。
- `heat_flux` 是耦合后计算出的通量。

### 时间同步

不同分量的时间步长不同，coupler 需要知道什么时候交换。

例如：

```text
atmosphere dt = 1 hour
ocean dt = 3 hours
coupling dt = 3 hours
```

本项目用：

```fortran
is_coupling_time(hour, clock)
```

来判断当前是否交换。

真实系统还要处理：

- 日历。
- restart。
- lag。
- 时间平均。
- 累积通量。
- 不同步长分量之间的插值。

### 网格重映射

不同分量网格不同，coupler 必须转换变量。

例子：

- 大气网格：规则经纬度。
- 海洋网格：曲线网格。
- 陆面网格：带海陆掩膜。
- 海冰网格：可能跟海洋一致，也可能不同。

本项目做了规则经纬度网格上的 nearest、bilinear、守恒校正和 coordinate network。

真实系统会用更复杂的权重文件、掩膜、面积、并行重映射库。

### 并行通信

真实模式通常运行在很多 MPI 进程上。coupler 需要解决：

- 同一分量内部的 halo exchange。
- 不同分量之间的数据交换。
- 源网格分块和目标网格分块不同。
- 并行 remapping 权重怎么分配。
- 数据通信是否成为瓶颈。

本项目的 `v2_mpi` 展示了最基础的并行通信模式：二维分块、邻居查找、halo exchange、全局 reduction。

### 守恒检查

如果交换的是能量、水量、质量等变量，重映射前后的总量应该尽量一致。

例如降水从大气传给陆面，如果重映射后总降水量变多或变少，长期积分会产生系统性偏差。

本项目用：

```fortran
area_integral(grid, field)
```

检查面积积分，并输出：

```text
integral mismatch
```

这就是最简化版本的守恒检查。

## 7. 你可以怎么介绍这个项目

简历英文版：

```text
MiniESM Coupler: Implemented a Fortran prototype for Earth system component coupling,
including atmosphere-ocean field exchange, grid remapping, conservation diagnostics,
MPI halo exchange, and a coordinate-network remapping prototype.
```

中文面试版：

```text
我把原来的 Fortran 综合作业扩展成了一个教学版地球系统模式耦合器。
项目从文件 I/O、动态数组、module 和泛型 interface 出发，进一步实现了
大气-海洋分量之间的场交换、不同分辨率网格重映射、守恒误差诊断、
MPI halo exchange，以及一个 PINN-style 坐标网络插值原型。
```

如果老师问“和真实耦合器有什么关系”，可以说：

```text
真实耦合器要处理分量注册、时间同步、网格重映射、并行通信和守恒检查。
我的项目没有直接接入 ESMF 或 C-Coupler，而是用小规模 Fortran 代码复现这些核心机制。
例如 grid_t 和 field_t 对应网格和耦合场，time_manager_mod 对应耦合时间控制，
regrid_mod 对应重映射层，v2_mpi 对应并行分块和 halo exchange。
```

如果老师问“PINN 部分是不是真的 PINN”，可以说：

```text
当前版本是 PINN-style prototype，不是完整 PDE-constrained PINN。
它先实现了 coordinate network remapper：用 lon/lat 坐标预测目标网格上的物理场，
并在推理后做守恒修正。下一步可以把 loss 扩展为 data loss + conservation loss +
PDE residual，把它变成真正的物理约束插值器。
```

## 8. 推荐复习顺序

1. 先读 `projects/final_sort_dot_product/src/hw_smalltest.f90`，恢复 Fortran 基础。
2. 再读 `projects/mini_esm_coupler/src/common/`，理解网格、场、重映射和诊断模块。
3. 读 `src/v1_serial/mini_coupler_v1.f90`，理解 coupler 串行流程。
4. 读 `src/v2_mpi/mini_coupler_v2_mpi.f90`，理解 MPI 分块和 halo exchange。
5. 读 `src/v3_neural/neural_remap_mod.f90`，理解 coordinate-network remapper。
6. 最后读 `docs/architecture.md`，把本项目和 ESMF/OASIS/C-Coupler/YAC 对应起来。

## 9. 参考资料

- ESMF Regridding: https://earthsystemmodeling.org/regrid/
- OASIS3-MCT User Guide: https://www.cerfacs.fr/oa4web/oasis3-mct_6.0/oasis3mct_UserGuide/
- MPI halo exchange example: https://learning.rc.virginia.edu/courses/parallel-computing-introduction/distributed_mpi_halo_sendrecv/
- MPI send/receive tutorial: https://mpitutorial.com/tutorials/mpi-send-and-receive/
- C-Coupler3.0 paper: https://gmd.copernicus.org/articles/16/2833/2023/
- YAC documentation: https://dkrz-sw.gitlab-pages.dkrz.de/yac/

