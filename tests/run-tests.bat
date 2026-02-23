@echo off
REM Studio OS test contract launcher for Last Fantasy
REM Outputs structured JSON to stdout

set GODOT_PATH=Z:\godot\godot.exe
set PROJECT_PATH=%~dp0..

"%GODOT_PATH%" --headless --path "%PROJECT_PATH%" --scene res://src/tests/test_runner.tscn 2>nul
