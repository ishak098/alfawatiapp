@echo off
REM Simple icon generation using PowerShell
powershell -NoProfile -Command ^
  "Add-Type -AssemblyName System.Drawing; ^
  $bmp = New-Object System.Drawing.Bitmap(1024, 1024); ^
  $graphics = [System.Drawing.Graphics]::FromImage($bmp); ^
  $graphics.Clear([System.Drawing.Color]::FromArgb(119, 84, 248)); ^
  $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White); ^
  $graphics.FillEllipse($brush, 100, 100, 824, 824); ^
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(119, 84, 248), 10); ^
  $graphics.DrawString('🛒', (New-Object System.Drawing.Font('Arial', 400)), (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(119, 84, 248))), 200, 250); ^
  $bmp.Save('icon.png'); ^
  Write-Host 'Icon generated successfully'"
