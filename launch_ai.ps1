Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32Focus {
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
}
"@

$procs = Get-Process -Name "portable_ai_flutter" -ErrorAction SilentlyContinue
$visible = $procs | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1

if ($visible) {
    if ([Win32Focus]::IsIconic($visible.MainWindowHandle)) {
        [Win32Focus]::ShowWindow($visible.MainWindowHandle, 9) | Out-Null
    }
    [Win32Focus]::SetForegroundWindow($visible.MainWindowHandle) | Out-Null
    exit 0
}

# Kill any stuck headless zombie instances holding Hive .lock files
if ($procs) {
    $procs | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500
}

# Remove stale Hive lock files
$docs = [Environment]::GetFolderPath("MyDocuments")
@("chats.lock", "settings.lock", "models_meta.lock") | ForEach-Object {
    $lockFile = Join-Path $docs $_
    if (Test-Path $lockFile) {
        Remove-Item -LiteralPath $lockFile -Force -ErrorAction SilentlyContinue
    }
}

$wd  = Join-Path $PSScriptRoot "build\windows\x64\runner\Release"
$exe = Join-Path $wd "portable_ai_flutter.exe"
if (Test-Path $exe) {
    Start-Process -FilePath $exe -WorkingDirectory $wd
}
