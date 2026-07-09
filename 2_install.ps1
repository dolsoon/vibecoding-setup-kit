# ============================================================
#  바이브코딩 세팅 - 2단계: 설치 (재부팅 후)
#  관리자 권한 PowerShell에서 실행됩니다.
#  * 이미 설치된 Ubuntu가 있으면 재사용하고, 없으면 여러 방법으로
#    설치를 시도합니다(구형/신형 Windows 모두 대응).
#  하는 일: Ubuntu 설치 -> 리눅스 설치 스크립트 배치 ->
#           Windows Terminal 프로파일 -> 바탕화면 아이콘
# ============================================================
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$ErrorActionPreference = "Continue"

# --- 관리자 권한 확인 ---
$IsAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $IsAdmin) {
    Write-Host "이 창은 '관리자 권한'이 아닙니다." -ForegroundColor Red
    Write-Host "2_install.bat 파일을 다시 더블클릭해서 실행해 주세요." -ForegroundColor Yellow
    Read-Host "엔터를 누르면 닫힙니다"
    exit 1
}

Write-Host ""
Write-Host "===== 바이브코딩 세팅 2단계 (설치) =====" -ForegroundColor Cyan

# --- WSL 준비 여부 확인 ---
if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    Write-Host "WSL이 아직 준비되지 않았습니다." -ForegroundColor Red
    Write-Host "먼저 1_prepare.bat 를 실행하고, 컴퓨터를 재부팅한 뒤 다시 시도하세요." -ForegroundColor Yellow
    Read-Host "엔터를 누르면 닫힙니다"
    exit 1
}

# 설치된 Ubuntu 목록을 깔끔하게 읽는 도우미
function Get-InstalledUbuntu {
    $list = (& wsl -l -q 2>$null) -replace "`0", "" | ForEach-Object { $_.Trim() } |
        Where-Object { $_ -ne "" }
    return ($list | Where-Object { $_ -match "Ubuntu" } | Select-Object -First 1)
}

# --- [1/5] WSL 업데이트 / WSL2 기본값 ---
Write-Host "[1/5] WSL 업데이트 및 WSL2 기본값" -ForegroundColor Cyan
wsl --update --web-download 2>$null
if ($LASTEXITCODE -ne 0) { wsl --update 2>$null }
wsl --set-default-version 2 2>$null

# --- [2/5] Ubuntu 설치 (이미 있으면 재사용) ---
Write-Host "[2/5] Ubuntu 준비" -ForegroundColor Cyan
$target = Get-InstalledUbuntu
if ($target) {
    Write-Host "     이미 설치된 Ubuntu 발견: $target (재사용)" -ForegroundColor Green
} else {
    # 설치 대상 이름 결정 (24.04 우선, 없으면 기본 Ubuntu)
    $target = "Ubuntu-24.04"
    try {
        $online = & wsl --list --online 2>$null
        if (-not ($online -match "Ubuntu-24.04")) { $target = "Ubuntu" }
    } catch { $target = "Ubuntu" }
    Write-Host "     설치 대상: $target (몇 분 걸릴 수 있어요)" -ForegroundColor DarkGray

    # 신형 -> 구형 순으로 설치 시도
    $attempts = @(
        @{ desc = "웹 다운로드 + 자동실행 안 함"; cmd = { wsl --install -d $target --no-launch --web-download } },
        @{ desc = "자동실행 안 함";               cmd = { wsl --install -d $target --no-launch } },
        @{ desc = "기본 설치";                     cmd = { wsl --install -d $target } }
    )
    foreach ($a in $attempts) {
        Write-Host "     시도: $($a.desc)" -ForegroundColor DarkGray
        & $a.cmd
        if ($LASTEXITCODE -eq 0) { break }
        Write-Host "     -> 실패, 다른 방법으로 재시도" -ForegroundColor Yellow
    }
    Start-Sleep -Seconds 3
    $found = Get-InstalledUbuntu
    if ($found) { $target = $found }
}
wsl --set-default $target 2>$null
Write-Host "     기본 배포판: $target" -ForegroundColor DarkGray

# --- [3/5] 리눅스 설치 스크립트 배치 ---
Write-Host "[3/5] 리눅스 설치 스크립트 준비" -ForegroundColor Cyan
$kitDir = $PSScriptRoot
New-Item -ItemType Directory -Path "C:\vibecoding" -Force | Out-Null
Copy-Item (Join-Path $kitDir "ubuntu_setup.sh") "C:\vibecoding\ubuntu_setup.sh" -Force
$sh = Get-Content "C:\vibecoding\ubuntu_setup.sh" -Raw
$sh = $sh -replace "`r`n", "`n"      # bash가 읽도록 LF로 정규화
[System.IO.File]::WriteAllText("C:\vibecoding\ubuntu_setup.sh", $sh, [System.Text.UTF8Encoding]::new($false))

# --- [4/5] Windows Terminal 프로파일 등록 (fragment) ---
Write-Host "[4/5] Windows Terminal 프로파일(아이콘 메뉴) 등록" -ForegroundColor Cyan
$fragDir = "$env:LOCALAPPDATA\Microsoft\Windows Terminal\Fragments\VibeCoding"
New-Item -ItemType Directory -Path $fragDir -Force | Out-Null
$fragment = @'
{
  "profiles": [
    {
      "name": "OpenCode (수업앱)",
      "commandline": "wsl.exe -- bash -lic \"apps; exec bash -l\"",
      "icon": "🧑‍🏫",
      "colorScheme": "One Half Dark"
    },
    {
      "name": "OpenCode (워크숍-test)",
      "commandline": "wsl.exe -- bash -lic \"cd ~/apps/test && opencode; exec bash -l\"",
      "icon": "🧪",
      "colorScheme": "One Half Dark"
    },
    {
      "name": "Ubuntu 개발",
      "commandline": "wsl.exe -- bash -lic \"cd ~ && exec bash -l\"",
      "icon": "🐧"
    }
  ]
}
'@
[System.IO.File]::WriteAllText((Join-Path $fragDir "vibecoding.json"), $fragment, [System.Text.UTF8Encoding]::new($false))

# --- [5/5] 바탕화면 아이콘 생성 ---
Write-Host "[5/5] 바탕화면 아이콘 만들기" -ForegroundColor Cyan
$wt = "$env:LOCALAPPDATA\Microsoft\WindowsApps\wt.exe"
$desktop = [Environment]::GetFolderPath("Desktop")
$ws = New-Object -ComObject WScript.Shell
function New-WtShortcut($name, $argStr) {
    $lnk = $ws.CreateShortcut((Join-Path $desktop "$name.lnk"))
    $lnk.TargetPath = $wt
    $lnk.Arguments  = $argStr
    $lnk.IconLocation = "$wt,0"
    $lnk.Save()
}
New-WtShortcut "OpenCode 시작"          '-p "OpenCode (수업앱)"'
New-WtShortcut "OpenCode (워크숍 test)" '-p "OpenCode (워크숍-test)"'
New-WtShortcut "개발모드 (분할화면)"    '-p "OpenCode (수업앱)" ; split-pane -V -p "Ubuntu 개발"'

Write-Host ""
Write-Host "===== 2단계 완료! 마지막 한 걸음 =====" -ForegroundColor Green
Write-Host ""
Write-Host "1) 시작 메뉴에서 'Ubuntu' 를 찾아 실행하세요." -ForegroundColor White
Write-Host "   * 처음이면: 사용자 이름(영문 소문자) + 비밀번호를 만듭니다" -ForegroundColor White
Write-Host "     (비밀번호는 화면에 안 보이는 게 정상이에요)" -ForegroundColor DarkGray
Write-Host "   * 이미 계정이 있으면: 바로 다음 단계로" -ForegroundColor White
Write-Host "2) 프롬프트가 뜨면 아래 '한 줄'을 붙여넣고 엔터:" -ForegroundColor White
Write-Host ""
Write-Host "     bash /mnt/c/vibecoding/ubuntu_setup.sh" -ForegroundColor Yellow
Write-Host ""
Write-Host "   (이 창에서 붙여넣기는 '마우스 오른쪽 버튼' 입니다)" -ForegroundColor DarkGray
Write-Host "3) '설치 완료' 문구가 나오면 exit 입력." -ForegroundColor White
Write-Host "4) 바탕화면의 'OpenCode 시작' 아이콘을 더블클릭하면 끝!" -ForegroundColor Green
Write-Host ""
Read-Host "엔터를 누르면 닫힙니다"
