[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$Local,
    [string]$Branch = "master",
    [switch]$Uninstall,
    [string]$Vs2026ExtensionPath
)

$ErrorActionPreference = "Stop"

$repo = "shashisadasivan/SSD365VSAddIn"
$dllName = "SSD365VSAddIn.dll"
$markerDll = "Microsoft.Dynamics.Framework.Tools.Extensibility.17.0.dll"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Find-VS2026DynamicsExtensionPaths {
    param([string]$ExplicitPath)

    if (-not [string]::IsNullOrWhiteSpace($ExplicitPath)) {
        if (-not (Test-Path -LiteralPath $ExplicitPath)) {
            throw "Specified -Vs2026ExtensionPath does not exist: $ExplicitPath"
        }
        $marker = Join-Path $ExplicitPath $markerDll
        if (-not (Test-Path -LiteralPath $marker)) {
            throw "Specified -Vs2026ExtensionPath does not contain '$markerDll': $ExplicitPath"
        }
        return @([IO.Path]::GetFullPath($ExplicitPath))
    }

    $found = New-Object 'System.Collections.Generic.List[string]'
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)

    $addIfValid = {
        param([string]$ExtDir)
        if ([string]::IsNullOrWhiteSpace($ExtDir)) { return }
        if (-not (Test-Path -LiteralPath (Join-Path $ExtDir $markerDll))) { return }
        $full = [IO.Path]::GetFullPath($ExtDir).TrimEnd('\')
        if ($seen.Add($full)) {
            $found.Add($full) | Out-Null
        }
    }

    # 1. Query vswhere for Visual Studio 2026 (18.x) installations
    $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path -LiteralPath $vswhere) {
        try {
            $installPaths = & $vswhere -all -prerelease -version "[18.0,19.0)" -property installationPath 2>$null
            foreach ($installPath in $installPaths) {
                if ([string]::IsNullOrWhiteSpace($installPath)) { continue }
                $extRoot = Join-Path $installPath "Common7\IDE\Extensions"
                if (Test-Path -LiteralPath $extRoot) {
                    Get-ChildItem -LiteralPath $extRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                        & $addIfValid $_.FullName
                    }
                }
            }
        }
        catch {
            Write-Verbose "vswhere query failed: $($_.Exception.Message)"
        }
    }

    # 2. Fallback glob under Program Files\Microsoft Visual Studio\18
    $vs18Root = Join-Path $env:ProgramFiles "Microsoft Visual Studio\18"
    if (Test-Path -LiteralPath $vs18Root) {
        Get-ChildItem -LiteralPath $vs18Root -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $extRoot = Join-Path $_.FullName "Common7\IDE\Extensions"
            if (Test-Path -LiteralPath $extRoot) {
                Get-ChildItem -LiteralPath $extRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                    & $addIfValid $_.FullName
                }
            }
        }
    }

    # 3. Per-user Visual Studio 2026 extension folders under LocalAppData
    $localVsRoot = Join-Path $env:LOCALAPPDATA "Microsoft\VisualStudio"
    if (Test-Path -LiteralPath $localVsRoot) {
        Get-ChildItem -LiteralPath $localVsRoot -Directory -Filter "18*" -ErrorAction SilentlyContinue | ForEach-Object {
            $extRoot = Join-Path $_.FullName "Extensions"
            if (Test-Path -LiteralPath $extRoot) {
                Get-ChildItem -LiteralPath $extRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                    & $addIfValid $_.FullName
                }
            }
        }
    }

    return $found.ToArray()
}

$extensionPaths = Find-VS2026DynamicsExtensionPaths -ExplicitPath $Vs2026ExtensionPath

if (-not $extensionPaths -or $extensionPaths.Count -eq 0) {
    throw @"
Could not find the Dynamics 365 Finance and Operations extension for Visual Studio 2026 (18.x).
Ensure Visual Studio 2026 and the Finance and Operations (Dynamics 365) UDE extension are installed,
or pass the extension folder explicitly using -Vs2026ExtensionPath <path>.
"@
}

$targetDirs = @($extensionPaths | ForEach-Object { Join-Path $_ "AddinExtensions" })

# Check whether elevation is required for Program Files locations
$programFilesPrefixes = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
$needsElevation = $false
foreach ($dir in $targetDirs) {
    foreach ($prefix in $programFilesPrefixes) {
        if ($dir.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
            $needsElevation = $true
        }
    }
}

if ($needsElevation -and -not (Test-IsAdministrator) -and -not $WhatIfPreference) {
    Write-Host "Administrator privileges are required to modify AddinExtensions under Program Files:" -ForegroundColor Yellow
    foreach ($dir in $targetDirs) {
        Write-Host "  $dir" -ForegroundColor Yellow
    }
    Write-Host "Please re-run this script from an elevated (Run as Administrator) PowerShell prompt." -ForegroundColor Yellow
    exit 1
}

if ($Uninstall) {
    foreach ($dir in $targetDirs) {
        $targetFile = Join-Path $dir $dllName
        if (Test-Path -LiteralPath $targetFile) {
            if ($PSCmdlet.ShouldProcess($targetFile, "Remove $dllName")) {
                Remove-Item -LiteralPath $targetFile -Force
                Write-Host "Removed: $targetFile" -ForegroundColor Green
            }
        }
        else {
            Write-Host "Not installed in: $dir"
        }
    }
    Write-Host ""
    Write-Host "Restart Visual Studio 2026 to finish uninstalling."
    exit 0
}

# Resolve source DLL (local build or GitHub raw)
$sourceDll = $null
$tempFile = $null
$localCandidate = $null

if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    $localCandidate = Join-Path $PSScriptRoot "OutputDlls\$dllName"
}

try {
    if ($Local) {
        if ([string]::IsNullOrWhiteSpace($localCandidate) -or -not (Test-Path -LiteralPath $localCandidate)) {
            throw "Local DLL not found at '$localCandidate'. Build VS2026UDE\SSD365VSAddIn.sln first."
        }
        $sourceDll = $localCandidate
        Write-Host "Using local build: $sourceDll"
    }
    elseif ($localCandidate -and (Test-Path -LiteralPath $localCandidate)) {
        $sourceDll = $localCandidate
        Write-Host "Using local build: $sourceDll"
    }
    else {
        $downloadUrl = "https://raw.githubusercontent.com/$repo/$Branch/VS2026UDE/OutputDlls/$dllName"
        $tempFile = Join-Path ([IO.Path]::GetTempPath()) ("SSD365VSAddIn_VS2026UDE_" + [Guid]::NewGuid().ToString("N") + ".dll")
        Write-Host "Downloading $dllName from branch '$Branch'..."
        Write-Host "  $downloadUrl"
        if ($PSCmdlet.ShouldProcess($downloadUrl, "Download $dllName to temporary file")) {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -Uri $downloadUrl -OutFile $tempFile -UseBasicParsing
            if (-not (Test-Path -LiteralPath $tempFile) -or (Get-Item -LiteralPath $tempFile).Length -eq 0) {
                throw "Downloaded file is missing or empty: $tempFile"
            }
            $sourceDll = $tempFile
        }
        else {
            $sourceDll = $downloadUrl
        }
    }

    foreach ($dir in $targetDirs) {
        if (-not (Test-Path -LiteralPath $dir)) {
            if ($PSCmdlet.ShouldProcess($dir, "Create AddinExtensions directory")) {
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
            }
        }

        $destFile = Join-Path $dir $dllName
        if ($PSCmdlet.ShouldProcess($destFile, "Install $dllName (only SSD365VSAddIn.dll)")) {
            Copy-Item -LiteralPath $sourceDll -Destination $destFile -Force
            Unblock-File -LiteralPath $destFile
            Write-Host "Installed: $destFile" -ForegroundColor Green
        }
    }

    Write-Host ""
    Write-Host "Installation complete!" -ForegroundColor Cyan
    Write-Host "Next steps:"
    Write-Host "  1. Restart Visual Studio 2026."
    Write-Host "  2. Open a Dynamics 365 F&O project."
    Write-Host "  3. Main menu add-ins: Extensions > Dynamics 365 > Addins"
    Write-Host "  4. Context menu add-ins: Right-click elements inside Table, Form, Class, or Security designers."
    Write-Host "  5. Note: When AddinExtensions is read-only (non-admin VS), model settings are saved in:"
    Write-Host "     $env:LOCALAPPDATA\SSD365VSAddIn"
}
finally {
    if ($tempFile -and (Test-Path -LiteralPath $tempFile)) {
        Remove-Item -LiteralPath $tempFile -Force -ErrorAction SilentlyContinue
    }
}
