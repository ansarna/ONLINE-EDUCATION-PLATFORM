@echo off
cd /d "%~dp0"
set "PGBIN=C:\Program Files\PostgreSQL\18\bin"
set PGCLIENTENCODING=UTF8
echo Database edu_platform will be recreated from sql\01_schema.sql and sql\02_data.sql
pause
"%PGBIN%\psql.exe" -h localhost -p 5433 -U postgres -d edu_platform -q -f sql\01_schema.sql 2>nul
"%PGBIN%\psql.exe" -h localhost -p 5433 -U postgres -d edu_platform -q -f sql\02_data.sql
echo Done.
pause
