@echo off
rem Abre el nivel 1. "jugar.bat gimnasio" abre la sala de pruebas; "jugar.bat cebolla", la sala de la cebolla.
rem Teclas: flechas, Z saltar (B), X carga (A), C cambiar (R1), Intro pausa. En el gimnasio y la cebolla, R reinicia.
set ESCENA=
if "%1"=="gimnasio" set ESCENA=res://escenas/gimnasio.tscn
if "%1"=="cebolla" set ESCENA=res://escenas/sala_cebolla.tscn
start "" "C:\Program Files\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." %ESCENA%
