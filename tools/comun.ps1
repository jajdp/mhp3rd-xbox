# Lo que comparten los demás guiones: las rutas, Visual Studio y cómo se cuenta cada paso. No se ejecuta solo.
#
# Todo va en una misma carpeta, la que contiene a este repositorio:
#
#   <raíz>\mhp3rd-xbox\   este repositorio
#   <raíz>\yakumo\        Yakumo, que traduce el juego, con el parche puesto                   \  los trae
#   <raíz>\piezas\        lo demás que se baja: SDL3, Dozen, FFmpeg, la letra del juego...     /  preparar.ps1
#   <raíz>\compilado\     lo que sale de compilar
#   <raíz>\paquetes\      lo que va a la consola: el paquete y, en «datos», tu disco en partes
#   <raíz>\registros\     todo lo que dice cada paso
$ErrorActionPreference = 'Stop'
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'       # compila con todos los núcleos sin estorbar a lo demás

$repo      = Split-Path -Parent $PSScriptRoot
$raiz      = Split-Path -Parent $repo
$yakumo    = Join-Path $raiz 'yakumo'
$piezas    = Join-Path $raiz 'piezas'
$compilado = Join-Path $raiz 'compilado'
$paquetes  = Join-Path $raiz 'paquetes'
$registros = Join-Path $raiz 'registros'

# El juego se compila en miles de archivos con nombres muy largos: con una carpeta larga no caben en Windows.
if ($raiz -notmatch '^[A-Za-z]:\\[A-Za-z0-9_.\\-]{1,30}$') {
    throw "La carpeta $raiz no sirve: tiene que ser corta, y sin espacios ni tildes. Por ejemplo, C:\mhp3rd."
}

function Confirm-Ruta([string]$ruta, [string]$que) {
    if (-not (Test-Path -LiteralPath $ruta)) { throw "No está $ruta`n   $que" }
}

# La carpeta de Visual Studio 2022, si tiene las dos piezas que hacen falta. Si no, dice cuál falta.
function Find-VisualStudio {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    Confirm-Ruta $vswhere 'Falta Visual Studio 2022.'
    $deVs = [ordered]@{
        'Microsoft.VisualStudio.Component.VC.Tools.x86.x64' = 'Desktop development with C++'
        'Microsoft.VisualStudio.ComponentGroup.UWP.Support' = 'Universal Windows Platform tools'
    }
    $vs = & $vswhere -latest -products '*' -version '[17.0,18.0)' -requires @($deVs.Keys) -property installationPath
    if (-not $vs) {
        $faltan = @($deVs.Keys | Where-Object { -not (& $vswhere -products '*' -version '[17.0,18.0)' -requires $_ -property installationPath) })
        throw 'A Visual Studio 2022 le falta: ' + (@($faltan | ForEach-Object { "«$($deVs[$_])»" }) -join ', ') + '. Se añade con su instalador.'
    }
    return $vs
}

# Trae a esta sesión el entorno de Visual Studio: con «x64» se compila para este PC, y con «x64 store», para la consola.
# Siempre parte de las variables con las que empezó el guion: si no, las del primero se quedarían detrás de las del segundo.
$partida = @{}
Get-ChildItem Env: | ForEach-Object { $partida[$_.Name] = $_.Value }
function Import-VisualStudio([ValidateSet('x64', 'x64 store')][string]$para) {
    foreach ($v in @(Get-ChildItem Env:)) { [Environment]::SetEnvironmentVariable($v.Name, $partida[$v.Name]) }
    $bat = Join-Path (Find-VisualStudio) 'VC\Auxiliary\Build\vcvarsall.bat'
    & cmd.exe /c "`"$bat`" $para >nul 2>&1 && set" | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') { [Environment]::SetEnvironmentVariable($Matches[1], $Matches[2]) }
    }
    if ($env:VSCMD_ARG_app_plat -ne $(if ($para -eq 'x64') { 'Desktop' } else { 'UWP' })) { throw "vcvarsall.bat $para no ha dejado su entorno." }
}

# Python 3, sea por su lanzador («py») o por su nombre. El «python» de un Windows sin Python solo abre la Tienda: ese no vale.
function Find-Python {
    $ErrorActionPreference = 'SilentlyContinue'
    foreach ($orden in @('py', '-3'), @('python'), @('python3')) {
        if (-not (Get-Command $orden[0])) { continue }
        $opciones = @($orden | Select-Object -Skip 1)
        $ruta = & $orden[0] @opciones -c 'import sys; print(sys.executable if sys.version_info >= (3, 8) else 0)' 2>$null
        if ($ruta -and (Test-Path -LiteralPath $ruta)) { return $ruta }
    }
    throw 'Falta Python 3.8 o más nuevo: https://www.python.org/downloads/windows/'
}

# El bash que viene con Git: FFmpeg se compila con él.
function Find-Bash {
    if (-not (Get-Command git -EA SilentlyContinue)) { throw 'Falta Git: https://git-scm.com/downloads/win' }
    $bash = Join-Path (& git --exec-path) '..\..\..\bin\bash.exe'
    Confirm-Ruta $bash 'Ese Git no trae bash. Hace falta el completo: https://git-scm.com/downloads/win'
    return (Resolve-Path -LiteralPath $bash).ProviderPath
}

# Ejecuta un paso guardando todo lo que dice en registros\<nombre>.log. Si falla, enseña lo que importa y se detiene.
# Sus variables empiezan todas por «paso»: la orden que recibe ve las de esta función antes que las de su propio guion.
function Invoke-Paso([string]$pasoNombre, [scriptblock]$pasoOrden) {
    New-Item -ItemType Directory -Force $registros | Out-Null
    $pasoRegistro = Join-Path $registros "$pasoNombre.log"
    Write-Host "== $pasoNombre" -ForegroundColor Cyan
    $pasoReloj = [Diagnostics.Stopwatch]::StartNew()
    $pasoAntes = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'     # para la PowerShell de Windows, un simple aviso por stderr es un error
    $global:LASTEXITCODE = 0
    $pasoSalida = New-Object IO.StreamWriter($pasoRegistro, $false, (New-Object Text.UTF8Encoding $false))
    $pasoSalida.AutoFlush = $true           # para poder leerlo mientras trabaja
    try {
        & $pasoOrden *>&1 | ForEach-Object {
            $pasoSalida.WriteLine("$_")
            if ("$_" -match '^\[(\d+)/(\d+)\] ') {       # así cuenta Ninja por dónde va: que se vea
                Write-Progress -Activity $pasoNombre -Status "$($Matches[1]) de $($Matches[2])" -PercentComplete (100 * $Matches[1] / $Matches[2])
            }
        }
        $pasoCodigo = $LASTEXITCODE
    } finally { $pasoSalida.Close(); $ErrorActionPreference = $pasoAntes; Write-Progress -Activity $pasoNombre -Completed }
    if ($pasoCodigo) {
        $pasoMalas = @(Select-String -LiteralPath $pasoRegistro -Pattern '\berror\b|fatal:|FAILED:|Setup failed' | Select-Object -First 8)
        if ($pasoMalas) { $pasoMalas | ForEach-Object { Write-Host "   $($_.Line)" } }
        else { Get-Content -LiteralPath $pasoRegistro -Tail 12 | ForEach-Object { Write-Host "   $_" } }
        throw "$pasoNombre ha fallado (código $pasoCodigo). Entero, en $pasoRegistro"
    }
    Write-Host ('   bien, {0:N0} s' -f $pasoReloj.Elapsed.TotalSeconds) -ForegroundColor Green
}
