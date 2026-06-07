from __future__ import annotations

import os
import re
import shutil
import subprocess
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


LECTURES = {
    "面向科学计算的Fortran程序设计 第一讲 计算机概论与课程绪论.pptx": "course_materials/lectures/01_course_intro_computer_overview.pptx",
    "第2讲. 科学计算中的Fortran软件.pdf": "course_materials/lectures/02_fortran_for_scientific_computing_software.pdf",
    "面向科学计算的Fortran程序设计 第三讲 开发环境与工具.pptx": "course_materials/lectures/03_development_environment_and_tools.pptx",
    "面向科学计算的Fortran程序设计 第四讲 Fortran程序设计基础.pptx": "course_materials/lectures/04_fortran_programming_basics.pptx",
    "面向科学计算的Fortran程序设计 第五讲 输入输出及声明.pptx": "course_materials/lectures/05_input_output_and_declarations.pptx",
    "面向科学计算的Fortran程序设计 第六讲 流程控制与逻辑运算.pptx": "course_materials/lectures/06_control_flow_and_logic.pptx",
    "面向科学计算的Fortran程序设计 第七讲 循环.pptx": "course_materials/lectures/07_loops.pptx",
    "面向科学计算的Fortran程序设计 第八讲 数组.pptx": "course_materials/lectures/08_arrays.pptx",
    "面向科学计算的Fortran程序设计 第九讲 函数.pptx": "course_materials/lectures/09_functions.pptx",
    "面向科学计算的Fortran程序设计 第九讲 函数 (1).pptx": "course_materials/lectures/09_functions_duplicate_copy.pptx",
    "面向科学计算的Fortran程序设计 第十讲 文件.pptx": "course_materials/lectures/10_files_and_namelist.pptx",
    "第11讲.数值方法.pptx": "course_materials/lectures/11_numerical_methods.pptx",
    "第12讲.并行程序设计入门.pptx": "course_materials/lectures/12_parallel_programming_intro.pptx",
    "第13讲.MPI的组通信+MPI通信域管理+非连续数据发送.pptx": "course_materials/lectures/13_mpi_collectives_communicators_datatypes.pptx",
    "第14讲.并行程序设计深入.pptx": "course_materials/lectures/14_advanced_parallel_programming.pptx",
    "第15讲. OpenMP与科学计算库.pptx": "course_materials/lectures/15_openmp_and_scientific_libraries.pptx",
}


ASSIGNMENTS = {
    "第二次作业.docx": "assignments/02_homework_development_tools/01_prompt.docx",
    "第三次作业.docx": "assignments/03_homework_control_flow/01_prompt.docx",
    "第四次作业.docx": "assignments/04_homework_loops/01_prompt.docx",
    "第五次作业.docx": "assignments/05_homework_functions/01_prompt.docx",
}


EXPLANATIONS = {
    "第一次课后作业讲解.pptx": "course_materials/homework_explanations/01_homework_explanation.pptx",
    "第二课课后作业讲解.pptx": "course_materials/homework_explanations/02_homework_explanation.pptx",
    "第三次课后作业讲解.pptx": "course_materials/homework_explanations/03_homework_explanation.pptx",
    "第四次课后作业讲解.pptx": "course_materials/homework_explanations/04_homework_explanation.pptx",
}


TOP_LEVEL_CODE = {
    "IO_Practice.F": "assignments/05_homework_functions/src/io_practice.F",
    "mpi_homework.f90": "projects/mpi_message_passing/src/mpi_homework.f90",
    "mcpi.F90.f90_tmp": "projects/mpi_monte_carlo_pi/src/mcpi.F90",
    "基础部分综合题.docx": "projects/final_sort_dot_product/docs/01_prompt.docx",
}


ARCHIVES = {
    "fortran第一次作业.zip": ("archives/01_homework_intro_submission.zip", "assignments/01_homework_intro/submission"),
    "第一次作业.rar": ("archives/01_homework_intro_submission_duplicate.rar", "assignments/01_homework_intro/submission_duplicate"),
    "Fortran第3次作业.zip": ("archives/03_homework_control_flow_submission.zip", "assignments/03_homework_control_flow/submission"),
    "fortran_hw4.zip": ("archives/04_homework_loops_submission.zip", "assignments/04_homework_loops/submission"),
    "Fortran第八讲作业_杜一郎.zip": ("archives/08_homework_arrays_submission.zip", "assignments/08_homework_arrays/submission"),
    "Fortran综合作业.zip": ("archives/99_final_sort_dot_product_submission.zip", "projects/final_sort_dot_product/submission"),
    "Jacobi 迭代 - 实验报告.zip": ("archives/98_jacobi_mpi_report_and_code.zip", "projects/jacobi_mpi/submission"),
}


def ensure_parent(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)


def move_file(src_name: str, dst_name: str) -> None:
    src = ROOT / src_name
    dst = ROOT / dst_name
    if not src.exists():
        return
    ensure_parent(dst)
    if dst.exists():
        return
    shutil.move(str(src), str(dst))


def safe_zip_name(name: str) -> str:
    parts = []
    for part in Path(name).parts:
        try:
            repaired = part.encode("cp437").decode("gbk")
        except Exception:
            repaired = part
        repaired = repaired.replace("\\", "_").replace("/", "_").strip()
        if repaired and repaired not in {".", ".."}:
            parts.append(repaired)
    return "/".join(parts)


def extract_zip(src: Path, dst: Path) -> None:
    dst.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(src) as archive:
        for info in archive.infolist():
            name = safe_zip_name(info.filename)
            if not name:
                continue
            out = dst / name
            if info.is_dir():
                out.mkdir(parents=True, exist_ok=True)
                continue
            ensure_parent(out)
            with archive.open(info) as handle, out.open("wb") as target:
                shutil.copyfileobj(handle, target)


def extract_rar_with_tar(src: Path, dst: Path) -> None:
    dst.mkdir(parents=True, exist_ok=True)
    subprocess.run(["tar", "-xf", str(src), "-C", str(dst)], cwd=ROOT, check=False)


def copy_if_exists(src: Path, dst: Path) -> None:
    if not src.exists():
        return
    ensure_parent(dst)
    shutil.copy2(src, dst)


def promote_project_files() -> None:
    final = ROOT / "projects/final_sort_dot_product/submission"
    copy_if_exists(final / "hw_smalltest.f90", ROOT / "projects/final_sort_dot_product/src/hw_smalltest.f90")
    copy_if_exists(final / "input.nml", ROOT / "projects/final_sort_dot_product/data/input.nml")
    copy_if_exists(final / "file1", ROOT / "projects/final_sort_dot_product/data/file1")
    copy_if_exists(final / "file2", ROOT / "projects/final_sort_dot_product/data/file2")

    jacobi = ROOT / "projects/jacobi_mpi/submission"
    copy_if_exists(jacobi / "jacobi_mpi.f90", ROOT / "projects/jacobi_mpi/src/jacobi_mpi.f90")
    copy_if_exists(jacobi / "run.sh", ROOT / "projects/jacobi_mpi/scripts/run.sh")

    array_hw = ROOT / "assignments/08_homework_arrays/submission"
    copy_if_exists(array_hw / "array_problem1.f90", ROOT / "assignments/08_homework_arrays/src/array_problem1.f90")
    copy_if_exists(array_hw / "array_problem2.f90", ROOT / "assignments/08_homework_arrays/src/array_problem2.f90")

    control = ROOT / "assignments/03_homework_control_flow/submission"
    copy_if_exists(control / "Control_Practice.F90", ROOT / "assignments/03_homework_control_flow/src/Control_Practice.F90")
    copy_if_exists(control / "Control_Practice_optimised.F90", ROOT / "assignments/03_homework_control_flow/src/Control_Practice_optimised.F90")

    loops = ROOT / "assignments/04_homework_loops/submission"
    copy_if_exists(loops / "KMP.F90", ROOT / "assignments/04_homework_loops/src/KMP.F90")
    copy_if_exists(loops / "loop_practice.F90", ROOT / "assignments/04_homework_loops/src/loop_practice.F90")

    intro = ROOT / "assignments/01_homework_intro/submission"
    copy_if_exists(intro / "main.F", ROOT / "assignments/01_homework_intro/src/main.F")


def main() -> None:
    for folder in [
        "course_materials/lectures",
        "course_materials/homework_explanations",
        "assignments",
        "projects",
        "docs",
        "archives",
        "tools",
    ]:
        (ROOT / folder).mkdir(parents=True, exist_ok=True)

    for mapping in [LECTURES, ASSIGNMENTS, EXPLANATIONS, TOP_LEVEL_CODE]:
        for src, dst in mapping.items():
            move_file(src, dst)

    for src_name, (archive_dst, extract_dst) in ARCHIVES.items():
        src = ROOT / src_name
        if src.exists():
            archive_path = ROOT / archive_dst
            ensure_parent(archive_path)
            shutil.move(str(src), str(archive_path))
        else:
            archive_path = ROOT / archive_dst
        if archive_path.exists():
            if archive_path.suffix.lower() == ".zip":
                extract_zip(archive_path, ROOT / extract_dst)
            elif archive_path.suffix.lower() == ".rar":
                extract_rar_with_tar(archive_path, ROOT / extract_dst)

    promote_project_files()


if __name__ == "__main__":
    main()
