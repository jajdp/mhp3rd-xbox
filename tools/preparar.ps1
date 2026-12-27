# Trae Yakumo y todo lo que hace falta para llevar el juego a la consola, en las versiones con las que está probado, y le
# aplica el parche a Yakumo. Se puede repetir: lo que ya está se queda como está. No baja nada de Capcom.
. (Join-Path $PSScriptRoot 'comun.ps1')
$null = Find-Bash; $null = Find-Python; $null = Find-VisualStudio     # hacen falta después: que lo digan ya, si no están
$env:GIT_TERMINAL_PROMPT = '0'             # si una dirección ya no existe, que falle en vez de pedir una contraseña
$descargas = Join-Path $raiz 'descargas'
$tar = "$env:SystemRoot\System32\tar.exe"

# Un archivo, comprobado por su SHA-256.
function Get-Archivo([string]$url, [string]$destino, [string]$huella) {
    $nombre = Split-Path -Leaf $destino
    if (Test-Path -LiteralPath $destino) { Write-Host "== $nombre ya estaba" -ForegroundColor Cyan } else {
        Invoke-Paso "preparar-$nombre" {
            & curl.exe --fail -sSL --retry 3 -o "$destino.parte" $url
            if ($LASTEXITCODE -eq 0) { Move-Item -LiteralPath "$destino.parte" $destino -Force }
        }
    }
    $es = (Get-FileHash -LiteralPath $destino -Algorithm SHA256).Hash
    if ($es -ne $huella) { throw "$destino no es el archivo que se esperaba (SHA-256 $es): apártalo y repite." }
}

# Un repositorio en un commit concreto, sin su historia y con sus finales de línea tal como los publica, y con nuestro
# parche si lo lleva. Guarda una copia del parche aplicado: si una versión nueva de esta receta trae otro, quita aquel y
# pone este, sin volver a bajar nada.
function Get-Arbol([string]$destino, [string]$url, [string]$commit, [string]$parche) {
    $nombre = Split-Path -Leaf $destino
    $aplicado = "$destino\.git\parche-aplicado.patch"
    if (Test-Path -LiteralPath $destino) {
        if ((& git -C $destino rev-parse HEAD) -ne $commit) { throw "$destino ya existe y no es la versión que se espera ($commit): apártala y repite." }
        if ($parche -and (Get-FileHash -LiteralPath $aplicado).Hash -ne (Get-FileHash -LiteralPath $parche).Hash) {
            Invoke-Paso "actualizar-$nombre" {
                & git -C $destino apply --reverse --whitespace=nowarn $aplicado
                if ($LASTEXITCODE -eq 0) { & git -C $destino apply --whitespace=nowarn $parche }
            }
            Copy-Item -LiteralPath $parche $aplicado -Force
        } else { Write-Host "== $nombre ya estaba" -ForegroundColor Cyan }
        return
    }
    $previo = "$destino.a-medias"          # hasta que no está entero no se llama como debe
    if (Test-Path -LiteralPath $previo) { throw "Quedó a medias $previo de otra vez: apártala y repite." }
    Invoke-Paso "preparar-$nombre" {
        & git init -q $previo
        & git -C $previo config core.autocrlf input
        & git -C $previo fetch -q --depth 1 $url $commit
        if ($LASTEXITCODE -eq 0) { & git -C $previo -c advice.detachedHead=false checkout -q FETCH_HEAD }
        if ($LASTEXITCODE -eq 0 -and $parche) { & git -C $previo apply --whitespace=nowarn $parche }
    }
    if ($parche) { Copy-Item -LiteralPath $parche "$previo\.git\parche-aplicado.patch" }
    Move-Item -LiteralPath $previo $destino
}

New-Item -ItemType Directory -Force $piezas, $descargas | Out-Null

# --- Yakumo, con el parche y nuestra entrada para la consola -----------------------------------------------------------
Get-Arbol $yakumo 'https://github.com/TeamGDB/Yakumo' '692e9b29cecd7cbbba95d5b0defaa6d78a2a797e' (Join-Path $repo 'patches\01-yakumo-uwp.patch')
New-Item -ItemType Directory -Force "$yakumo\profiles\mhp3rd\host\platform" | Out-Null
Copy-Item -LiteralPath "$repo\src\uwp_app.cpp" -Destination "$yakumo\profiles\mhp3rd\host\platform" -Force

# --- lo que va en el paquete -----------------------------------------------------------------------------------------
# SDL3, ya compilada para la consola: la ventana, el mando y el sonido.
Get-Arbol "$piezas\uwp-dep" 'https://github.com/XboxEmulationHub/uwp-dep' 'ae39aa004ae127bd00f8262d28b401f8e4ed8728' ''
# Dozen, que es parte de Mesa: el Vulkan de la consola, hecho encima de su Direct3D 12.
Get-Archivo 'https://github.com/XboxEmulationHub/mesa-uwp/releases/download/26.2.2/26.2.2.zip' "$descargas\mesa-uwp-26.2.2.zip" `
    '7776E83908D21AC9A0886B99505E0CFC8C9E47BD55063969EE6095D60A995E0F'
if (-not (Test-Path -LiteralPath "$piezas\mesa\bin\vulkan_dzn.dll")) {
    New-Item -ItemType Directory -Force "$piezas\mesa" | Out-Null
    & $tar -xf "$descargas\mesa-uwp-26.2.2.zip" -C "$piezas\mesa" bin/vulkan_dzn.dll
    if ($LASTEXITCODE) { throw 'No se ha podido sacar Dozen de mesa-uwp-26.2.2.zip' }
}
# dxil.dll, de Microsoft: Dozen la pide al arrancar, y sin ella no hay Vulkan.
Get-Archivo 'https://raw.githubusercontent.com/worleydl/uwp-dep/0ec87d2406b47743772e2787654275a6f6c0e284/x64/bin/dxil.dll' "$piezas\dxil.dll" `
    '0DAF173C97C81641632976DE55FF6A7A5259799F34A2BC46EDC9D71386F38053'
# La letra del juego: la PSP la lleva dentro, y no está en el disco.
Get-Archivo 'https://raw.githubusercontent.com/notofonts/noto-cjk/523d033d6cb47f4a80c58a35753646f5c3608a78/Sans/OTF/Japanese/NotoSansCJKjp-Regular.otf' `
    "$piezas\NotoSansCJKjp-Regular.otf" '68A3FC98800B2A27B371F2FB79991DAF3633BD89309D4FFAA6946FD587F375B5'
# FFmpeg, que lee la música y las películas: su código, porque no se publica compilado para la consola.
Get-Archivo 'https://ffmpeg.org/releases/ffmpeg-7.1.5.tar.xz' "$piezas\ffmpeg-7.1.5.tar.xz" `
    'DE668509CAF9E35E3CD162473441FDB29538C6D96ED080292B3CF9E6FC5D558F'

# --- con qué se compila ----------------------------------------------------------------------------------------------
# Las cabeceras de Vulkan, y glslang, que compila los sombreadores del juego.
Get-Arbol "$piezas\Vulkan-Headers" 'https://github.com/KhronosGroup/Vulkan-Headers' 'e3b1eec08173d6b825cd3ac88c885a63b621504a' ''
Get-Arbol "$piezas\glslang" 'https://github.com/KhronosGroup/glslang' '168d452a4f460d24b588fed08477a81c44ee27a1' ''
# GNU make: FFmpeg lo pide, y ni Git ni Visual Studio lo traen.
Get-Archivo 'https://ftp.gnu.org/gnu/make/make-4.4.1.tar.gz' "$descargas\make-4.4.1.tar.gz" `
    'DD16FB1D67BFAB79A72F5E8390735C49E3E8E70B4945A15AB1F81DDB78658FB3'
if (-not (Test-Path -LiteralPath "$piezas\make-4.4.1\build_w32.bat")) {
    & $tar -xf "$descargas\make-4.4.1.tar.gz" -C $piezas
    if ($LASTEXITCODE) { throw 'No se ha podido descomprimir make-4.4.1.tar.gz' }
}
Write-Host "todo listo en $raiz. La carpeta «descargas» ya no hace falta." -ForegroundColor Green
