@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
set "modo=docker"
set "arquivo=compose.yaml"
if "%~1"=="" goto iniciar
if /i "%~1"=="docker" goto iniciar
set "modo=fisico"
set "arquivo=compose.windows.yaml"
if /i "%~1"=="fisico" goto iniciar
if /i "%~1"=="fisico-host" (
  set "arquivo=compose.fisico.yaml"
  goto iniciar
)
echo Use iniciar.bat fisico, fisico-host ou docker
exit /b 2

:iniciar
docker compose version || goto erro
docker info >nul || goto erro
docker run --rm -it -v "%CD%:/projeto" -w /projeto python:3.12-slim-bookworm python configurar.py %modo% || goto erro
docker compose -f "%arquivo%" config --quiet || goto erro
docker compose -f "%arquivo%" up -d --build --wait --wait-timeout 300 || goto diagnostico
echo Abra http://localhost:8081 no navegador.
start "" "http://localhost:8081"
exit /b 0
:diagnostico
echo.
echo Estado dos servicos e ultimas mensagens da API:
docker compose -f "%arquivo%" ps -a
docker compose -f "%arquivo%" logs --no-color --tail 60 api
echo.
echo Se o MySQL local aceitar apenas localhost, consulte fisico-host no README.md.
:erro
echo Falha na inicializacao. Consulte a secao de diagnostico no README.md.
pause
exit /b 1
