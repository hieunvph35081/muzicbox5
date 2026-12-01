@echo off
title Muzic Box Central Server v2.4
cd /d "%~dp0"

if not exist "node_modules" (
    echo Dang cai dat thu vien lan dau...
    call npm install
)

echo Running Muzic Box Central Server...
node server.js
pause
