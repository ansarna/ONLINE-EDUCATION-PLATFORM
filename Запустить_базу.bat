@echo off
cd /d "%~dp0"
set "PGBIN=C:\Program Files\PostgreSQL\18\bin"
set PGCLIENTENCODING=UTF8

if not exist "pgdata\PG_VERSION" (
  echo [1/3] First run: creating PostgreSQL server in folder pgdata ...
  "%PGBIN%\initdb.exe" -D pgdata -U postgres -A trust -E UTF8 --locale=C >nul
)

"%PGBIN%\pg_ctl.exe" -D pgdata status >nul 2>&1
if errorlevel 1 (
  echo [2/3] Starting PostgreSQL on port 5433 ...
  "%PGBIN%\pg_ctl.exe" -D pgdata -l pgdata.log -w -o "-p 5433 -c listen_addresses=localhost" start >nul
)

"%PGBIN%\psql.exe" -h localhost -p 5433 -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname='edu_platform'" | findstr 1 >nul
if errorlevel 1 (
  echo [3/3] Creating database edu_platform and loading sql files ...
  "%PGBIN%\psql.exe" -h localhost -p 5433 -U postgres -q -c "CREATE DATABASE edu_platform ENCODING 'UTF8' TEMPLATE template0"
  "%PGBIN%\psql.exe" -h localhost -p 5433 -U postgres -d edu_platform -q -f sql\01_schema.sql 2>nul
  "%PGBIN%\psql.exe" -h localhost -p 5433 -U postgres -d edu_platform -q -f sql\02_data.sql
)

echo.
echo  READY! PostgreSQL is running: localhost:5433, database edu_platform
echo  pgAdmin: Servers - EduPlatform (Case 22) - Databases - edu_platform
echo  If pgAdmin asks for a password - leave it empty and press OK.
echo.
pause
