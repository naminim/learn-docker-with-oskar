# =========================================================================
#  Installerar Kursappen (Docker-kursen) som ett vanligt program med ikon
#  i Start-menyn och på skrivbordet.
#
#  Du behöver inte köra den här filen direkt. Dubbelklicka i stället på:
#    installera.cmd      installerar Kursappen (eller installerar om)
#    avinstallera.cmd    tar bort Kursappen
#
#  Kursappen körs med Python direkt från repomappen, så när läraren
<<<<<<< HEAD
#  uppdaterar den (git pull) startar den om av sig själv.
=======
#  uppdaterar den (git pull) startar den om av sig själv. Python behöver
#  inte vara installerat: kursens egen Python hämtas till
#  %LOCALAPPDATA%\KursappenDocker\python första gången.
>>>>>>> a7fd8ea252f7a82a8d3eba082f9919df8800ea0f
# =========================================================================
param([switch]$Avinstallera, [switch]$BaraInstallera)

# Continue: felen från docker kontrolleras med $LASTEXITCODE i stället
$ErrorActionPreference = 'Continue'
$repo = Split-Path $PSScriptRoot -Parent
$bakgrund = Join-Path $PSScriptRoot 'bakgrund.ps1'
$namn = 'Kursappen Docker'
$genvagar = @(
    (Join-Path ([Environment]::GetFolderPath('Programs')) "$namn.lnk"),
    (Join-Path ([Environment]::GetFolderPath('Desktop')) "$namn.lnk")
)
$autostart = Join-Path ([Environment]::GetFolderPath('Startup')) "$namn.lnk"
$powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

function Stoppa-Allt {
    # Äldre Kursapp (Python på datorn) som håller port 5283
    try { Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:5283/api/stang' -TimeoutSec 3 | Out-Null; Start-Sleep -Seconds 1 } catch { }
    Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^pythonw?\.exe$|^py\.exe$' -and $_.CommandLine -like '*kursappen*app.py*' } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    # Bakgrunden
    Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like '*bakgrund.ps1*-Loop*' } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    docker rm -f kursappen-docker *> $null
}

Write-Host ""
if ($Avinstallera) {
    Stoppa-App
    $genvagar | Where-Object { Test-Path $_ } | Remove-Item
<<<<<<< HEAD
=======
    $pyMapp = Join-Path $env:LOCALAPPDATA 'KursappenDocker\python'
    $anvandarPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($anvandarPath) {
        [Environment]::SetEnvironmentVariable('Path', (($anvandarPath -split ';') | Where-Object { $_ -and $_ -ne $pyMapp }) -join ';', 'User')
    }
    if (Test-Path $pyMapp) { Remove-Item $pyMapp -Recurse -Force }
>>>>>>> a7fd8ea252f7a82a8d3eba082f9919df8800ea0f
    Write-Host "$namn är avinstallerad. Dina filer och commits påverkas inte." -ForegroundColor Green
    exit 0
}

<<<<<<< HEAD
# 1. Finns Python 3.10 eller senare?
$python = $null
foreach ($kandidat in @(@('py', '-3'), @('python'), @('python3'))) {
    if (-not (Get-Command $kandidat[0] -ErrorAction SilentlyContinue)) { continue }
    try {
        $argument = @($kandidat | Select-Object -Skip 1) + @('-c', 'import sys; print(sys.executable if sys.version_info >= (3, 10) else "")')
        $sokvag = (& $kandidat[0] @argument 2>$null | Select-Object -Last 1)
        if ($sokvag -and (Test-Path $sokvag)) { $python = $sokvag; break }
    } catch {
        # t.ex. Microsoft Store-genvägen som inte är riktig Python
    }
}
if (-not $python) {
    Write-Host "Hittar inte Python 3.10 eller senare. Installera Python först:" -ForegroundColor Red
    Write-Host "  winget install Python.Python.3.13"
    Write-Host "eller från python.org (kryssa i 'Add python.exe to PATH'). Starta sedan om PowerShell och kör installera.cmd igen."
    exit 1
}
$pythonw = Join-Path (Split-Path $python) 'pythonw.exe'
if (-not (Test-Path $pythonw)) { $pythonw = $python }
Write-Host "Python: $python"

=======
# 1. Kursens egen Python. Hämtas en gång till din profil: ingen installation och inga administratörsrättigheter.
#    Alla elever får samma version, oavsett vad som redan finns på datorn.
$pyVersion = '3.13.1'
$pyMapp = Join-Path $env:LOCALAPPDATA 'KursappenDocker\python'
$python = Join-Path $pyMapp 'python.exe'
if (-not (Test-Path $python)) {
    $arkitektur = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
    $url = "https://www.python.org/ftp/python/$pyVersion/python-$pyVersion-embed-$arkitektur.zip"
    $zip = Join-Path $env:TEMP "python-$pyVersion-embed.zip"
    Write-Host "Hämtar Python $pyVersion (ungefär 10 MB, görs en gång) ..."
    try {
        $ut = & $kommando @argument -c $test 2>$null
        $sokvag = ($ut | Select-Object -Last 1)
        if ($LASTEXITCODE -eq 0 -and $sokvag -and (Test-Path $sokvag.Trim())) { return $sokvag.Trim() }
    } catch { }
    return $null
}

# 1. Git och Docker
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git är inte installerat. Räck upp handen." -ForegroundColor Red
    exit 1
}

$python = Hitta-Python
# Ingen Python: installera den med winget (för dig, utan administratörsrättigheter)
if (-not $python -and (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "Installerar Python 3.13 åt dig med winget (tar någon minut, görs en gång) ..."
    winget install -e --id Python.Python.3.13 --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
    $python = Hitta-Python
}
if ($python) {
    Write-Host "Använder Python som redan finns: $python"
} else {
    # Kursens egen Python
    $pyVersion = '3.13.1'
    $egen = Join-Path $pyMapp 'python.exe'
    if (-not (Test-Path $egen)) {
        $arkitektur = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
        $url = "https://www.python.org/ftp/python/$pyVersion/python-$pyVersion-embed-$arkitektur.zip"
        $zip = Join-Path $env:TEMP "python-$pyVersion-embed.zip"
        Write-Host "Hämtar Python $pyVersion (ungefär 10 MB, görs en gång) ..."
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -ErrorAction Stop
            if (Test-Path $pyMapp) { Remove-Item $pyMapp -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $pyMapp | Out-Null
            Expand-Archive $zip -DestinationPath $pyMapp -Force -ErrorAction Stop
            Remove-Item $zip -Force
        } catch {
            Write-Host "Kunde inte hämta Python från python.org: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    if (Test-Path $egen) { $python = Prova-Python $egen @() }
    if (-not $python) {
        Write-Host ""
        Write-Host "Kunde inte sätta upp Python på den här datorn." -ForegroundColor Red
        Write-Host "Räck upp handen och visa den här rutan."
        exit 1
    }
    Write-Host "Använder kursens egen Python: $python"

    # Så att du kan skriva "python" i nya PowerShell-fönster (övning 17-19), eftersom ingen annan Python finns.
    $anvandarPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (-not $anvandarPath) { $anvandarPath = '' }
    if (($anvandarPath -split ';') -notcontains $pyMapp) {
        [Environment]::SetEnvironmentVariable('Path', ($pyMapp + ';' + $anvandarPath).TrimEnd(';'), 'User')
        Write-Host "Kommandot python finns nu i nya PowerShell-fönster."
    }
}
New-Item -ItemType Directory -Force -Path $dataMapp | Out-Null
[IO.File]::WriteAllText($valFil, $python)
$pythonw = Join-Path (Split-Path $python) 'pythonw.exe'
if (-not (Test-Path $pythonw)) { $pythonw = $python }

>>>>>>> a7fd8ea252f7a82a8d3eba082f9919df8800ea0f
# 2. Är Docker igång?
docker version --format '{{.Server.Version}}' *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker svarar inte. Starta Docker Desktop, vänta tills det är igång och kör installera.cmd igen." -ForegroundColor Red
    exit 1
}

# 2. Stäng det som är igång och starta Kursappen i en container
Stoppa-Allt
Write-Host "Startar Docker och bygger Kursappen (första gången tar det någon minut) ..."
& $powershell -NoProfile -ExecutionPolicy Bypass -File $bakgrund -Starta
if ($LASTEXITCODE -ne 0) {
    Write-Host "Kursappen kunde inte starta. Räck upp handen och visa den här rutan." -ForegroundColor Red
    exit 1
}

# 3. Genvägar: Start-menyn och skrivbordet öppnar Kursappen, och bakgrunden startar med Windows (utan fönster)
$skal = New-Object -ComObject WScript.Shell
foreach ($fil in $genvagar) {
    New-Item -ItemType Directory -Force -Path (Split-Path $fil) | Out-Null
    $genvag = $skal.CreateShortcut($fil)
    $genvag.TargetPath = $powershell
    $genvag.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$bakgrund`" -Oppna"
    $genvag.WorkingDirectory = $repo
    $genvag.WindowStyle = 7
    $genvag.Description = 'Kursappen: din progression i Docker-kursen'
    $genvag.Save()
}
$genvag = $skal.CreateShortcut($autostart)
$genvag.TargetPath = $powershell
$genvag.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$bakgrund`" -Loop"
$genvag.WorkingDirectory = $repo
$genvag.WindowStyle = 7
$genvag.Description = 'Kursappen: pushar ditt arbete av sig själv och håller appen igång'
$genvag.Save()

Write-Host ""
Write-Host "Klart! $namn finns nu i Start-menyn och på skrivbordet, och startar med Windows." -ForegroundColor Green
Write-Host "Den sparar och pushar ditt arbete av sig själv, så att läraren ser din progression."
& $powershell -NoProfile -ExecutionPolicy Bypass -File $bakgrund -Oppna
