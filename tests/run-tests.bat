@echo off
REM Studio OS test contract launcher for Last Fantasy
REM Outputs structured JSON to stdout

set GODOT_PATH=C:\Users\nick\Downloads\Godot_v4.6-stable_win64.exe\Godot_v4.6-stable_win64.exe
set PROJECT_PATH=%~dp0..

"%GODOT_PATH%" --headless --path "%PROJECT_PATH%" --script res://src/tests/test_runner.gd 2>nul
