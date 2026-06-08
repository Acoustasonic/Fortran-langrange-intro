$ErrorActionPreference = "Stop"

function Invoke-Checked {
    param([scriptblock]$Command)
    & $Command
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed with exit code $LASTEXITCODE"
    }
}

function Compile-Objects {
    param(
        [string]$BuildDir,
        [string[]]$Sources
    )

    $objects = @()
    foreach ($src in $Sources) {
        $base = [System.IO.Path]::GetFileNameWithoutExtension($src)
        $obj = Join-Path $BuildDir "$base.o"
        Invoke-Checked { gfortran -J $BuildDir -I $BuildDir -c $src -o $obj }
        $objects += $obj
    }
    return $objects
}

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$buildV1 = Join-Path $root "build\v1"
$buildV3 = Join-Path $root "build\v3"

Get-ChildItem -Path $root -Filter "*.mod" -File -ErrorAction SilentlyContinue | Remove-Item -Force
Get-ChildItem -Path $root -Filter "*.o" -File -ErrorAction SilentlyContinue | Remove-Item -Force
New-Item -ItemType Directory -Force $buildV1, $buildV3 | Out-Null

$common = @(
    (Join-Path $root "src\common\esm_kinds.f90"),
    (Join-Path $root "src\common\grid_mod.f90"),
    (Join-Path $root "src\common\field_mod.f90"),
    (Join-Path $root "src\common\regrid_mod.f90"),
    (Join-Path $root "src\common\diagnostics_mod.f90")
)

$v1Sources = $common + @(
    (Join-Path $root "src\common\time_manager_mod.f90"),
    (Join-Path $root "src\v1_serial\mini_coupler_v1.f90")
)
$v1Objects = Compile-Objects -BuildDir $buildV1 -Sources $v1Sources
Invoke-Checked { gfortran @v1Objects -o (Join-Path $buildV1 "mini_coupler_v1.exe") }
Invoke-Checked { & (Join-Path $buildV1 "mini_coupler_v1.exe") }

$v3Sources = $common + @(
    (Join-Path $root "src\v3_neural\neural_remap_mod.f90"),
    (Join-Path $root "src\v3_neural\mini_coupler_v3_neural.f90")
)
$v3Objects = Compile-Objects -BuildDir $buildV3 -Sources $v3Sources
Invoke-Checked { gfortran @v3Objects -o (Join-Path $buildV3 "mini_coupler_v3.exe") }

Push-Location $root
try {
    Invoke-Checked { & (Join-Path $buildV3 "mini_coupler_v3.exe") }
}
finally {
    Pop-Location
}
