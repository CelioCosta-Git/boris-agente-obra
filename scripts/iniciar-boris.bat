@echo off
title Boris - Inicializacao
color 0A
cd /d "%~dp0.."

if not exist ".env" (
  echo [ERRO] Arquivo .env nao encontrado. Copie .env.example para .env e preencha os valores.
  pause
  exit /b 1
)

rem Le as variaveis do .env (ignora linhas de comentario)
for /f "usebackq eol=# tokens=1,* delims==" %%a in (".env") do set "%%a=%%b"

echo.
echo  ============================================
echo   BORIS - Subindo n8n (Docker)...
echo  ============================================
docker compose up -d
if errorlevel 1 (
  echo [ERRO] Nao consegui subir o n8n. O Docker Desktop esta aberto?
  pause
  exit /b 1
)

echo.
echo  ============================================
echo   BORIS - Abrindo tunel ngrok em %NGROK_DOMAIN%
echo   NAO FECHE esta janela enquanto usar o Boris!
echo  ============================================
ngrok http --url=%NGROK_DOMAIN% 5678
pause
