$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "Launching Talentra DB Visualization Studio (:5173) and Enterprise Portal (:5174)..."
Start-Process "http://localhost:5173"
Start-Process "http://localhost:5174"
python -u "$Root\app\launch_both.py"
