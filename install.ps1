param(
    [string]$Game = "",
    [switch]$NoLaunch,
    [switch]$NoShortcut
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$payload = Join-Path $root 'payload'
if (-not (Test-Path -LiteralPath $payload -PathType Container)) { $payload = $root }
$logFile = Join-Path $env:TEMP 'WideFOV_Install.log'

function Log([string]$msg) {
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Write-Host $msg
    try { Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8 } catch { }
}

function Test-GameDir([string]$path) {
    if ([string]::IsNullOrWhiteSpace($path)) { return $false }
    try {
        return (Test-Path -LiteralPath (Join-Path $path 'HostileWaters.exe') -PathType Leaf)
    } catch { return $false }
}

function Get-GameCandidates() {
    $list = New-Object System.Collections.ArrayList
    if ($Game) { [void]$list.Add($Game) }
    if ($env:HW_GAME_DIR) { [void]$list.Add($env:HW_GAME_DIR) }
    [void]$list.Add($root)

    $steamRoots = @()
    foreach ($key in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        try {
            $item = Get-ItemProperty -Path $key -ErrorAction Stop
            if ($item.SteamPath) { $steamRoots += $item.SteamPath }
            if ($item.InstallPath) { $steamRoots += $item.InstallPath }
        } catch { }
    }
    foreach ($s in $steamRoots) {
        try {
            $s = $s.Replace('/', '\')
            [void]$list.Add((Join-Path $s 'steamapps\common\Hostile Waters Antaeus Rising'))
            $vdf = Join-Path $s 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $vdf) {
                $txt = Get-Content -LiteralPath $vdf -Raw
                foreach ($m in [regex]::Matches($txt, '"path"\s+"([^"]+)"')) {
                    $lib = $m.Groups[1].Value.Replace('\\', '\').Replace('/', '\')
                    [void]$list.Add((Join-Path $lib 'steamapps\common\Hostile Waters Antaeus Rising'))
                }
            }
        } catch { }
    }

    foreach ($rk in @(
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
        try {
            Get-ItemProperty -Path $rk -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName -like '*Hostile Waters*' } |
                ForEach-Object { if ($_.InstallLocation) { [void]$list.Add($_.InstallLocation) } }
        } catch { }
    }

    try {
        foreach ($d in Get-PSDrive -PSProvider FileSystem) {
            foreach ($rel in @(
                'SteamLibrary\steamapps\common\Hostile Waters Antaeus Rising',
                'Steam\steamapps\common\Hostile Waters Antaeus Rising',
                'Program Files (x86)\Steam\steamapps\common\Hostile Waters Antaeus Rising',
                'Program Files\Steam\steamapps\common\Hostile Waters Antaeus Rising',
                'Games\Hostile Waters Antaeus Rising',
                'GOG Games\Hostile Waters Antaeus Rising')) {
                [void]$list.Add((Join-Path $d.Root $rel))
            }
        }
    } catch { }
    return $list
}

function Test-Writable([string]$dir) {
    try {
        $probe = Join-Path $dir ('.hw_write_test_' + [guid]::NewGuid().ToString('N'))
        [IO.File]::WriteAllText($probe, 'x')
        Remove-Item -LiteralPath $probe -Force
        return $true
    } catch { return $false }
}

try {
    if (-not (Test-Path -LiteralPath $payload -PathType Container)) {
        throw "Package files not found next to the installer: $payload"
    }

    Log "Wide FOV Hi-Res Launcher - installer"

    $resolved = $null
    foreach ($cand in (Get-GameCandidates)) {
        try {
            if (Test-GameDir $cand) {
                $resolved = (Resolve-Path -LiteralPath $cand).Path
                break
            }
        } catch { }
    }

    if (-not $resolved) {
        Log "Game folder was not found automatically. Please select the folder containing HostileWaters.exe."
        try {
            Add-Type -AssemblyName System.Windows.Forms
            $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
            $dlg.Description = 'Select the Hostile Waters: Antaeus Rising folder (contains HostileWaters.exe)'
            $dlg.ShowNewFolderButton = $false
            if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                if (Test-GameDir $dlg.SelectedPath) { $resolved = (Resolve-Path -LiteralPath $dlg.SelectedPath).Path }
            }
        } catch { }
    }
    if (-not $resolved) { throw "Game folder not found. Install Hostile Waters: Antaeus Rising first, or run with -Game <folder>." }
    $game = $resolved
    Log ("Game folder: {0}" -f $game)

    $running = Get-Process -Name 'hwtest', 'Wide FOV Hi-Res Launcher' -ErrorAction SilentlyContinue
    if ($running) { throw "The game or launcher is running. Close it and run 'Install and Play' again." }

    if (-not (Test-Writable $game)) {
        $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
        $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        if (-not $isAdmin) {
            Log "Administrator rights are needed to write to the game folder. Requesting elevation..."
            $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $PSCommandPath + '"'), '-Game', ('"' + $game + '"'))
            if ($NoLaunch) { $argList += '-NoLaunch' }
            if ($NoShortcut) { $argList += '-NoShortcut' }
            Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $argList
            exit 0
        }
        throw "No write access to the game folder: $game"
    }

    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $backupDir = Join-Path $game ('_endcustomer_backup_' + $stamp)
    $backedUp = $false
    $items = @(
        @{ Name = 'DDraw.dll'; Backup = $true },
        @{ Name = 'D3DImm.dll'; Backup = $true },
        @{ Name = 'dgVoodoo.conf'; Backup = $true },
        @{ Name = 'Wide FOV Hi-Res Launcher.exe'; Backup = $false }
    )
    foreach ($it in $items) {
        $srcPath = Join-Path $payload $it.Name
        if (-not (Test-Path -LiteralPath $srcPath -PathType Leaf)) { throw "Package file missing: $srcPath" }
        $dstPath = Join-Path $game $it.Name
        if ($it.Backup -and (Test-Path -LiteralPath $dstPath -PathType Leaf)) {
            $same = $false
            try {
                $same = ((Get-FileHash -LiteralPath $dstPath -Algorithm SHA256).Hash -eq
                         (Get-FileHash -LiteralPath $srcPath -Algorithm SHA256).Hash)
            } catch { }
            if (-not $same) {
                if (-not (Test-Path -LiteralPath $backupDir)) {
                    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
                }
                Copy-Item -LiteralPath $dstPath -Destination (Join-Path $backupDir $it.Name) -Force
                $backedUp = $true
                Log ("Backed up existing: {0}" -f $it.Name)
            }
        }
        Copy-Item -LiteralPath $srcPath -Destination $dstPath -Force
        Log ("Installed: {0}" -f $it.Name)
    }
    if ($backedUp) { Log ("Previous files saved to: {0}" -f $backupDir) }

    $launcher = Join-Path $game 'Wide FOV Hi-Res Launcher.exe'

    if (-not $NoShortcut) {
        try {
            $desktop = [Environment]::GetFolderPath('Desktop')
            $lnk = Join-Path $desktop 'Wide FOV Hi-Res Launcher.lnk'
            $wsh = New-Object -ComObject WScript.Shell
            $sc = $wsh.CreateShortcut($lnk)
            $sc.TargetPath = $launcher
            $sc.WorkingDirectory = $game
            $sc.IconLocation = ($launcher + ',0')
            $sc.Description = 'Hostile Waters: Antaeus Rising - Wide FOV Hi-Res Launcher'
            $sc.Save()
            Log ("Desktop shortcut created: {0}" -f $lnk)
        } catch {
            Log ("Shortcut warning: {0}" -f $_.Exception.Message)
        }
    }

    if (-not $NoLaunch) {
        Start-Process -FilePath $launcher -WorkingDirectory $game
        Log "Launcher started."
    }
    Log "Done."
    exit 0
} catch {
    Write-Host ("ERROR: " + $_.Exception.Message) -ForegroundColor Red
    Log ("ERROR: " + $_.Exception.Message)
    exit 1
}
