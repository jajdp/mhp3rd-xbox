# Saca de tu disco el código del juego y lo compila para la consola: compilado\juego\bin\
#   compilar.ps1 -Disco 'D:\discos\Monster Hunter Portable 3rd HD.iso'
# Deja además, en paquetes\datos\, lo que hay que subirle: tu disco en partes, su programa principal y los ajustes.
# Es largo: casi todo se va en compilar el código del juego. Si se corta, repítelo y sigue donde estaba. Tu disco no se toca.
param([Parameter(Mandatory)][string]$Disco)
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta $Disco 'Es la ruta que has puesto en -Disco.'
Confirm-Ruta "$piezas\make-4.4.1\build_w32.bat" 'Falta lo que se baja: ejecuta preparar.ps1.'
$Disco = (Resolve-Path -LiteralPath $Disco).ProviderPath
if ($Disco -match '[^ -~]') {       # Yakumo toma por UTF-8 lo que Windows le da en otra codificación
    throw "La ruta de tu disco lleva tildes u otras letras que Yakumo no entiende: $Disco`n   Muévelo a otra carpeta, por ejemplo a $raiz."
}
$python = Find-Python
$bash = Find-Bash
$datos = Join-Path $paquetes 'datos'
New-Item -ItemType Directory -Force $datos, "$compilado\make", "$compilado\disco" | Out-Null

# --- lo que hace falta en este PC --------------------------------------------------------------------------------------
Import-VisualStudio 'x64'
if (-not (Test-Path -LiteralPath "$compilado\make\make.exe")) {
    Invoke-Paso 'compilar-1-make' {
        Push-Location "$piezas\make-4.4.1"
        & cmd.exe /c "$piezas\make-4.4.1\build_w32.bat" --without-guile
        Pop-Location
        if (-not $LASTEXITCODE) { Copy-Item -LiteralPath "$piezas\make-4.4.1\WinRel\gnumake.exe" "$compilado\make\make.exe" }
    }
}
Invoke-Paso 'compilar-2-glslang' {
    & cmake -S "$piezas\glslang" -B "$compilado\glslang" -G Ninja -DCMAKE_BUILD_TYPE=Release -DENABLE_OPT=OFF -DGLSLANG_TESTS=OFF
    if (-not $LASTEXITCODE) { & cmake --build "$compilado\glslang" --target glslang-standalone }
}
# Yakumo para este PC, sin ventana ni sonido: el que lee tu disco (Yakumo.exe) y el que traduce el código (psp_recomp.exe).
if (-not (Test-Path -LiteralPath "$compilado\pc\bin\Yakumo.exe")) {
    Invoke-Paso 'compilar-3-traductor' {
        & cmake -S $yakumo -B "$compilado\pc" -G Ninja -DCMAKE_BUILD_TYPE=Release -DPSPRECOMP_PROFILE=mhp3rd -DPSPRECOMP_CCACHE=OFF `
            -DMHP3RD_RENDERER=OFF -DMHP3RD_FFMPEG=OFF
        if (-not $LASTEXITCODE) { & cmake --build "$compilado\pc" --target psp_recomp Yakumo }
    }
}

# --- tu disco --------------------------------------------------------------------------------------------------------
# Yakumo comprueba que es el que hace falta, y saca su programa principal ya descifrado: EBOOT.ELF.
$env:MHP3RD_DATA_DIR = "$compilado\disco"
Invoke-Paso 'compilar-4-disco' {
    & "$compilado\pc\bin\Yakumo.exe" --install $Disco --in-place
    if (-not $LASTEXITCODE) { & $python -X utf8 (Join-Path $PSScriptRoot 'disco.py') $Disco $datos }
}
Copy-Item -LiteralPath "$compilado\disco\EBOOT.ELF", "$repo\package\settings.ini" -Destination $datos -Force
Invoke-Paso 'compilar-5-codigo' {
    & $python -X utf8 (Join-Path $PSScriptRoot 'codigo.py') $yakumo "$compilado\pc" "$compilado\disco\EBOOT.ELF" $Disco $compilado
}

# --- lo que va a la consola ------------------------------------------------------------------------------------------
Import-VisualStudio 'x64 store'
if (-not (Test-Path -LiteralPath "$compilado\ffmpeg\COPYING.LGPLv2.1")) {
    Invoke-Paso 'compilar-6-ffmpeg' {
        & $bash (Join-Path $PSScriptRoot 'ffmpeg.sh') "$piezas\ffmpeg-7.1.5.tar.xz" "$compilado\ffmpeg-obra" "$compilado\make" "$compilado\ffmpeg"
    }
}
$consola = '-G', 'Ninja', '-DCMAKE_SYSTEM_NAME=WindowsStore', '-DCMAKE_SYSTEM_VERSION=10.0', '-DCMAKE_BUILD_TYPE=Release',
    '-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL', "-DPython3_EXECUTABLE=$python", "-DVulkan_INCLUDE_DIR=$piezas\Vulkan-Headers\include"
Invoke-Paso 'compilar-7-vulkan' {
    & cmake -S "$repo\src\vulkan" -B "$compilado\vulkan" @consola
    if (-not $LASTEXITCODE) { & cmake --build "$compilado\vulkan" }
}
Invoke-Paso 'compilar-8-juego' {
    & cmake -S $yakumo -B "$compilado\juego" @consola -DPSPRECOMP_PROFILE=mhp3rd -DPSPRECOMP_CCACHE=OFF -DMHP3RD_RELEASE=ON -DMHP3RD_UWP=ON `
        "-DSDL3_DIR=$repo\src\sdl3" "-DSDL3_UWP=$piezas\uwp-dep\x64" "-DVulkan_LIBRARY=$compilado\vulkan\vulkan-1.lib" `
        "-DMHP3RD_GLSLANG=$compilado\glslang\StandAlone\glslang.exe" -DMHP3RD_FFMPEG=bundled "-DMHP3RD_FFMPEG_UWP_PREFIX=$compilado\ffmpeg"
    if (-not $LASTEXITCODE) { & cmake --build "$compilado\juego" --target Yakumo @(Get-Content -LiteralPath "$compilado\overlays.txt") }
}
$exe = "$compilado\juego\bin\Yakumo.exe"
Confirm-Ruta $exe 'La compilación no ha dejado el programa.'
Write-Host ('listo: {0}  ({1:N1} MB)' -f $exe, ((Get-Item -LiteralPath $exe).Length / 1MB)) -ForegroundColor Green
Write-Host "       y lo que se sube a la consola: $datos" -ForegroundColor Green
