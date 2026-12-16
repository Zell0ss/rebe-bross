@echo off
rem Abre el nivel 1. "jugar.bat gimnasio" abre la sala de pruebas; "jugar.bat cebolla", la sala de la cebolla; "jugar.bat 2", el nivel 2; "jugar.bat final", el final con los sobrinos.
rem Teclas: flechas, Z saltar (B), X carga (A), C cambiar (R1), Intro pausa. En el gimnasio y la cebolla, R reinicia.
set ESCENA=
if "%1"=="gimnasio" set ESCENA=res://escenas/gimnasio.tscn
if "%1"=="cebolla" set ESCENA=res://escenas/sala_cebolla.tscn
if "%1"=="2" set ESCENA=res://escenas/nivel2.tscn
if "%1"=="final" set ESCENA=res://escenas/nivel3.tscn -- --final
start "" "C:\Program Files\godot\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." %ESCENA%
