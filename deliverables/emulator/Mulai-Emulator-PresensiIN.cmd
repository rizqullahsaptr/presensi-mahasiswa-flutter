@echo off
setlocal
set "PRESENSIIN_EMULATOR=C:\Android\Sdk\emulator\emulator.exe"
if not exist "%PRESENSIIN_EMULATOR%" (
  echo Android Emulator tidak ditemukan di C:\Android\Sdk\emulator.
  pause
  exit /b 1
)
tasklist /FI "IMAGENAME eq qemu-system-x86_64.exe" /NH 2>nul | find /I "qemu-system-x86_64.exe" >nul
if not errorlevel 1 (
  echo Emulator Android sudah berjalan. Gunakan jendela yang ada.
  exit /b 0
)
rem Emulator may reset its saved window scale to -1 on exit. Normalize only window geometry.
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $p=Join-Path $env:USERPROFILE '.android\avd\Medium_Phone.avd\emulator-user.ini'; if(!(Test-Path -LiteralPath $p)){throw 'Pengaturan Medium_Phone tidak ditemukan.'}; $c=[IO.File]::ReadAllText($p); foreach($k in @('window.x','window.y','window.scale')){if([regex]::Matches($c,'(?m)^'+[regex]::Escape($k)+'\s*=').Count -ne 1){throw ('Pengaturan jendela tidak valid: '+$k)}}; $b=$p+'.before-presensiin-window-fix'; if(!(Test-Path -LiteralPath $b)){Copy-Item -LiteralPath $p -Destination $b}; $c=[regex]::Replace($c,'(?m)^window\.x\s*=.*$','window.x = 650'); $c=[regex]::Replace($c,'(?m)^window\.y\s*=.*$','window.y = 20'); $c=[regex]::Replace($c,'(?m)^window\.scale\s*=.*$','window.scale = 0.300000'); [IO.File]::WriteAllText($p,$c,[Text.UTF8Encoding]::new($false))"
if errorlevel 1 (
  echo Gagal menyiapkan posisi jendela. Emulator belum dijalankan.
  pause
  exit /b 1
)
start "" "%PRESENSIIN_EMULATOR%" -avd Medium_Phone -gpu host -feature -Vulkan -no-snapshot
exit /b 0