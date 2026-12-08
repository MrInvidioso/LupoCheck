@echo off
chcp 65001 >nul
title Lupo Check - RavnVarg
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0LupoCheck.ps1"
