@rem Rukundo Kenny - 20252SEN454 - Group D - Night Watch
@echo off
setlocal
cd /d "%~dp0"
py -3 -c "import sys;sys.exit(sys.version_info < (3,9))" >nul 2>&1
if not errorlevel 1 (
  py -3 run.py %*
  goto done
)
python -c "import sys;sys.exit(sys.version_info < (3,9))" >nul 2>&1
if not errorlevel 1 (
  python run.py %*
  goto done
)
echo Python 3.9 or newer is required. No pip packages are needed.
:done
pause
