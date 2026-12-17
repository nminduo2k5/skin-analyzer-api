@echo off
rem Dua server Clever Skincare len may chu cong ty.
rem Can: may nay da vao mang Tailscale cua cong ty, khoa SSH da duoc them cho tai khoan.
rem Cach dung (cmd, o thu muc K:\DACS\skin-ai):
rem   scripts\deploy_server.bat                     lan dau: chep 3 mo hinh (~430 MB) + cai dat, nhanh main
rem   scripts\deploy_server.bat nomodels            cap nhat, khong chep lai mo hinh
rem   scripts\deploy_server.bat models feat/abc     chon nhanh khac (vd khi PR chua merge)
rem Doi may chu: set SSH_TARGET=user@host va SSH_PORT=22 truoc khi chay.
setlocal
if "%SSH_TARGET%"=="" set "SSH_TARGET=duongnm@100.92.227.67"
if "%SSH_PORT%"=="" set "SSH_PORT=22"
set "BRANCH=%~2"
if "%BRANCH%"=="" set "BRANCH=main"
set "ROOT=%~dp0.."
set "UP=/tmp/clever-skincare-upload"
set "D=%ROOT%\server\deploy"

echo == Ket noi %SSH_TARGET% cong %SSH_PORT%
ssh -p %SSH_PORT% %SSH_TARGET% "mkdir -p %UP%" || exit /b 1

echo == Chep script cai dat
scp -P %SSH_PORT% "%D%\setup_server.sh" "%D%\clever-skincare-api.service" "%D%\models.sha256" "%D%\Caddyfile.snippet" %SSH_TARGET%:%UP%/ || exit /b 1

if /i not "%~1"=="nomodels" (
  echo == Chep 3 mo hinh, co the mat vai phut
  scp -P %SSH_PORT% "%ROOT%\server\models\best_p2.pt" "%ROOT%\server\models\yolo11x.pt" "%ROOT%\server\models\rtdetr_l.pt" %SSH_TARGET%:%UP%/ || exit /b 1
)

echo == Cai dat tren may chu, nhanh %BRANCH% (se hoi mat khau sudo neu can)
ssh -t -p %SSH_PORT% %SSH_TARGET% "sudo BRANCH=%BRANCH% bash %UP%/setup_server.sh"
