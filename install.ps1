# Installs Bled, or brings it up to date, on Windows 10 and 11:
#
#     irm https://raw.githubusercontent.com/Tech-Matt/blood-text-editor/main/install.ps1 | iex
#
# Everything goes into your own folders, so it doesn't need an administrator. To take it away again, run
# this file with -Remove. The updates inside Bled run it too.
param([switch]$Remove)

function Install-Bled([bool]$Remove) {
    $ErrorActionPreference = 'Stop'
    # The progress bar of old PowerShells makes downloads ten times slower.
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $url = if ($env:BLED_URL) { $env:BLED_URL } else { 'https://github.com/Tech-Matt/blood-text-editor/releases' }
    $dir = Join-Path $env:LOCALAPPDATA 'Programs\Bled'
    $data = Join-Path $env:LOCALAPPDATA 'Bled\data\app'
    $link = Join-Path ([Environment]::GetFolderPath('Programs')) 'Bled.lnk'
    $exe = Join-Path $dir 'bled.exe'

    # The usual way to change PATH replaces things like %USERPROFILE% in it with what they stand for today.
    # This reads and writes it as it is. Setting a variable that isn't there tells other programs to look again.
    function Edit-Path([scriptblock]$change) {
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
        $old = [string]$key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        $new = (@($old -split ';' | Where-Object { $_ }) | & $change) -join ';'
        if ($new -ne $old) {
            $key.SetValue('Path', $new, 'ExpandString')
            [Environment]::SetEnvironmentVariable('BledNudge', $null, 'User')
        }
        $key.Close()
    }

    if ($Remove) {
        foreach ($f in @($dir, $data, $link)) { if (Test-Path $f) { Remove-Item -Recurse -Force $f } }
        Edit-Path { process { if ($_ -ne $dir) { $_ } } }
        Write-Output "Bled is gone. Your settings are still in $env:APPDATA\Bled"
        return
    }
    if (-not [Environment]::Is64BitOperatingSystem) { throw 'bled: this needs a 64-bit Windows' }

    # A folder on this computer is for trying out a release. Everything else has to be https.
    function Get-File($from, $to) {
        if ($from -like 'https://*') { Invoke-WebRequest -UseBasicParsing -Uri $from -OutFile $to }
        elseif (Test-Path $from) { Copy-Item $from $to }
        else { throw "bled: $from isn't an https address" }
    }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('bled-' + [Guid]::NewGuid())
    New-Item -ItemType Directory $tmp | Out-Null
    try {
        Get-File "$url/latest/download/latest.txt" "$tmp\latest.txt"
        $list = Get-Content "$tmp\latest.txt"
        $version = $list[0] -replace '^version ', ''
        if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'bled: the list of versions looks broken' }
        $want = ($list | Where-Object { $_ -like 'windows-x64 *' }) -replace '^windows-x64 ', ''
        if (-not $want) { throw "bled: version $version has no build for Windows" }
        $have = if (Test-Path "$data\installed") { @(Get-Content "$data\installed")[0] } else { '' }
        if ($have -eq $version -and (Test-Path $exe)) { Write-Output "Bled $version is already here"; return }

        Write-Output "Downloading Bled $version"
        Get-File "$url/download/v$version/bled-windows-x64.zip" "$tmp\bled.zip"
        if ((Get-FileHash -Algorithm SHA256 "$tmp\bled.zip").Hash -ne $want) { throw 'bled: the download was damaged on the way. Try again' }
        Expand-Archive "$tmp\bled.zip" "$tmp\new"

        # Better to find out now than after the old version is gone.
        $try = Start-Process -FilePath "$tmp\new\bled.exe" -ArgumentList '--version' -Wait -PassThru -WindowStyle Hidden
        if ($try.ExitCode -ne 0) { throw "bled: it doesn't start on this computer (code $($try.ExitCode)), so nothing was changed" }

        New-Item -ItemType Directory -Force $dir, $data | Out-Null
        # Windows doesn't let you replace a program that's running, but you can give it another name.
        Get-ChildItem $dir -Filter 'old-*.exe' | Remove-Item -Force -ErrorAction SilentlyContinue
        if (Test-Path $exe) { Move-Item $exe (Join-Path $dir ('old-' + [Guid]::NewGuid() + '.exe')) }
        Copy-Item "$tmp\new\*" $dir -Recurse -Force
        [IO.File]::WriteAllLines("$data\installed", @($version, (Join-Path $dir 'install.ps1')))

        Edit-Path { begin { $seen = $false } process { if ($_ -eq $dir) { $seen = $true }; $_ } end { if (-not $seen) { $dir } } }
        $shell = New-Object -ComObject WScript.Shell
        $s = $shell.CreateShortcut($link)
        $s.TargetPath = $exe
        $s.WorkingDirectory = $env:USERPROFILE
        $s.Save()
        Write-Output "Bled $version is ready. It's in the start menu, and in a new terminal you can type: bled"
    } finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
}

Install-Bled $Remove.IsPresent
