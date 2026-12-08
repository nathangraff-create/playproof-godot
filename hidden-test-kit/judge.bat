@echo off
rem Runs a hidden test twice: normal (must PASS) and sabotaged (must FAIL).
rem Usage: judge.bat C:\path\to\your\project fireball^|fire_dome [C:\path\to\godot.exe]
setlocal
set "P=%~1"
set "T=%~2"
if "%T%"=="" set "T=fireball"
set "GODOT=%~3"
if "%GODOT%"=="" set "GODOT=godot"
if not exist "%P%\project.godot" (
  echo Usage: judge.bat C:\path\to\project fireball^|fire_dome [godot.exe]
  exit /b 2
)
if not exist "%P%\tests" mkdir "%P%\tests"
copy /y "%~dp0tests\judge_fireball.gd" "%P%\tests\" >nul
copy /y "%~dp0tests\judge_fire_dome.gd" "%P%\tests\" >nul
if not exist "%P%\tests\judge_adapter.gd" copy /y "%~dp0tests\judge_adapter.gd" "%P%\tests\" >nul
"%GODOT%" --headless --path "%P%" --import >nul 2>&1
echo == normal (must PASS)
"%GODOT%" --headless --path "%P%" --fixed-fps 60 --script "res://tests/judge_%T%.gd" 2>&1 | findstr /c:"[JUDGE]"
echo == sabotage (must FAIL)
"%GODOT%" --headless --path "%P%" --fixed-fps 60 --script "res://tests/judge_%T%.gd" -- --sabotage 2>&1 | findstr /c:"[JUDGE] END"
