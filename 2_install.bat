@echo off
chcp 65001 >nul
echo.
echo   [2 단계] 바이브코딩 설치를 시작합니다...
echo   관리자 권한 요청 창이 뜨면 "예" 를 눌러주세요.
echo.
powershell -NoProfile -Command "Start-Process powershell -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','\"%~dp02_install.ps1\"' -Verb RunAs"
