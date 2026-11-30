@echo off
rem Double-click to install VIctory Luxury (detects your graphics card, installs what is needed, builds it).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1"
if errorlevel 1 pause
