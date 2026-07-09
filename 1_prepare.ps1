# ============================================================
#  바이브코딩 세팅 - 1단계: 준비 (재부팅 전)
#  관리자 권한 PowerShell에서 실행됩니다.
#  * Windows 버전에 맞춰 자동으로 동작을 조절합니다(기능 감지 방식).
#  하는 일: 환경 감지 -> .wslconfig(메모리 상한) -> WSL/가상머신
#           기능 켜기 -> WSL2 -> Windows Terminal 설치
# ============================================================
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$ErrorActionPreference = "Continue"

# --- 관리자 권한 확인 ---
$IsAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $IsAdmin) {
    Write-Host "이 창은 '관리자 권한'이 아닙니다." -ForegroundColor Red
    Write-Host "1_prepare.bat 파일을 다시 더블클릭해서 실행해 주세요." -ForegroundColor Yellow
    Read-Host "엔터를 누르면 닫힙니다"
    exit 1
}

Write-Host ""
Write-Host "===== 바이브코딩 세팅 1단계 (준비) =====" -ForegroundColor Cyan

# --- [환경 감지] Windows 버전 / 가상화 여부 ---
Write-Host "[감지] 이 컴퓨터 환경 확인" -ForegroundColor Cyan
$build  = [System.Environment]::OSVersion.Version.Build
try { $osName = (Get-CimInstance Win32_OperatingSystem).Caption } catch { $osName = "Windows" }
Write-Host "     $osName (빌드 $build)" -ForegroundColor DarkGray

try {
    $cs  = Get-CimInstance Win32_ComputerSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $virtOK = $cs.HypervisorPresent -or $cpu.VirtualizationFirmwareEnabled
} catch { $virtOK = $true }
if (-not $virtOK) {
    Write-Host "     [주의] CPU 가상화(BIOS)가 꺼져 있을 수 있습니다." -ForegroundColor Yellow
    Write-Host "            나중에 WSL2가 안 되면, BIOS에서 'Virtualization/SVM/Intel VT-x'를 켜야 합니다." -ForegroundColor Yellow
}
if ($build -lt 19041) {
    Write-Host "     [주의] 이 Windows 빌드는 WSL2를 지원하지 않을 수 있습니다." -ForegroundColor Yellow
    Write-Host "            먼저 'Windows 업데이트'를 진행하세요(권장 빌드 19041 이상)." -ForegroundColor Yellow
}

# --- [1/5] WSL 메모리 상한(.wslconfig) ---
Write-Host "[1/5] WSL 메모리 설정(.wslconfig) 작성" -ForegroundColor Cyan
try {
    $totalGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
} catch { $totalGB = 8 }
$capGB = [math]::Max(4, [math]::Floor($totalGB / 2))   # 전체 램의 절반, 최소 4GB
$wslcfg = "$env:USERPROFILE\.wslconfig"
if (Test-Path $wslcfg) { Copy-Item $wslcfg "$wslcfg.backup" -Force }
@"
[wsl2]
memory=${capGB}GB
processors=2
swap=2GB
"@ | Set-Content -Path $wslcfg -Encoding ASCII
Write-Host "     -> 메모리 상한 ${capGB}GB (전체 ${totalGB}GB)" -ForegroundColor DarkGray

# --- [2/5] Windows 기능 켜기 (+ 재부팅 필요 여부 감지) ---
Write-Host "[2/5] WSL / 가상머신 플랫폼 기능 켜기" -ForegroundColor Cyan
$needReboot = $false
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart | Out-Null
if ($LASTEXITCODE -eq 3010) { $needReboot = $true }   # 3010 = 재부팅 필요
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart | Out-Null
if ($LASTEXITCODE -eq 3010) { $needReboot = $true }

# --- [3/5] Hypervisor 자동 시작 ---
Write-Host "[3/5] Hypervisor 자동 시작 설정" -ForegroundColor Cyan
bcdedit /set hypervisorlaunchtype Auto | Out-Null

# --- [4/5] WSL 엔진 업데이트 + WSL2 기본값 (wsl 명령이 있을 때만) ---
Write-Host "[4/5] WSL 엔진 업데이트 및 WSL2 기본값" -ForegroundColor Cyan
if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
    wsl --update --web-download 2>$null
    if ($LASTEXITCODE -ne 0) { wsl --update 2>$null }
    wsl --set-default-version 2 2>$null
} else {
    Write-Host "     (wsl 명령은 재부팅 후 사용 가능해집니다 - 정상)" -ForegroundColor DarkGray
}

# --- [5/5] Windows Terminal 설치 확인 ---
Write-Host "[5/5] Windows Terminal 설치 확인" -ForegroundColor Cyan
if (-not (Get-Command wt.exe -ErrorAction SilentlyContinue)) {
    Write-Host "     Windows Terminal 자동 설치 시도..." -ForegroundColor DarkGray
    try {
        winget install --id Microsoft.WindowsTerminal -e --source winget `
            --accept-package-agreements --accept-source-agreements
    } catch {
        Write-Host "     자동 설치 실패 - 나중에 Microsoft Store에서 'Windows Terminal'을 설치하세요." -ForegroundColor Yellow
    }
} else {
    Write-Host "     이미 설치되어 있습니다." -ForegroundColor DarkGray
}

# --- 마무리: 재부팅 필요 여부에 따라 안내 ---
Write-Host ""
Write-Host "===== 1단계 완료! =====" -ForegroundColor Green
if ($needReboot) {
    Write-Host "새 기능을 켰으니 '재부팅'이 필요합니다. 재부팅 후 2_install.bat 를 실행하세요." -ForegroundColor Green
    Write-Host ""
    $r = Read-Host "지금 자동으로 재부팅할까요? (y = 예 / n = 나중에)"
    if ($r -eq 'y') {
        Write-Host "10초 후 재부팅합니다. 열려있는 작업을 저장하세요..." -ForegroundColor Yellow
        Start-Sleep -Seconds 10
        Restart-Computer
    } else {
        Write-Host "직접 재부팅 후 2_install.bat 를 실행해 주세요." -ForegroundColor Yellow
        Read-Host "엔터를 누르면 닫힙니다"
    }
} else {
    Write-Host "필요한 기능이 이미 켜져 있어, 재부팅 없이 바로 2_install.bat 를 실행해도 됩니다." -ForegroundColor Green
    Write-Host "(혹시 2단계에서 오류가 나면, 그때 재부팅 후 다시 시도하세요.)" -ForegroundColor DarkGray
    Read-Host "엔터를 누르면 닫힙니다"
}
