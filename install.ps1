$ErrorActionPreference = "Stop"

$ThemesBase = Join-Path $env:APPDATA "spicetify\Themes"
$TargetDir = Join-Path $ThemesBase "spotify"
$RawBase = "https://raw.githubusercontent.com/tavt336-wq/theme-spotify/main/theme"
$files = @("color.ini", "user.css", "theme.js")

Write-Host "=========================================" -ForegroundColor DarkYellow
Write-Host "         Spotify Theme Installer         " -ForegroundColor DarkYellow
Write-Host "=========================================" -ForegroundColor DarkYellow

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
Set-Location -Path $TargetDir
Write-Host "Target folder: $TargetDir" -ForegroundColor Cyan

$LocalRoot = if ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { $null }
$LocalTheme = if ($LocalRoot) { Join-Path $LocalRoot "theme" } else { $null }
$copied = 0

foreach ($file in $files) {
    $dest = Join-Path $TargetDir $file
    $localSrc = if ($LocalTheme) { Join-Path $LocalTheme $file } else { $null }

    if ($localSrc -and (Test-Path $localSrc)) {
        Copy-Item -Path $localSrc -Destination $dest -Force
        Write-Host "Copied locally: $file" -ForegroundColor Gray
        $copied++
    } else {
        try {
            Invoke-WebRequest -Uri "$RawBase/$file" -OutFile $dest -UseBasicParsing
            Write-Host "Downloaded: $file" -ForegroundColor Gray
            $copied++
        } catch {
            Write-Host "Failed to get: $file" -ForegroundColor Red
        }
    }
}

Write-Host ""
Write-Host "Installed $copied file(s) into $TargetDir" -ForegroundColor Green

if (Get-Command spicetify -ErrorAction SilentlyContinue) {
    Write-Host "Configuring Spicetify for Spotify..." -ForegroundColor Cyan
    spicetify config current_theme spotify color_scheme spotify inject_css 1 replace_colors 1 overwrite_assets 1 inject_theme_js 1

    Write-Host "Applying theme to Spotify..." -ForegroundColor Cyan
    spicetify apply

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Running backup and apply..." -ForegroundColor Yellow
        spicetify backup apply
    }

    Write-Host ""
    Write-Host "Done! Theme is now applied to Spotify." -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Spicetify CLI not found in PATH." -ForegroundColor Red
    Write-Host "Install it in PowerShell with:" -ForegroundColor Yellow
    Write-Host "iwr -useb https://raw.githubusercontent.com/spicetify/cli/main/install.ps1 | iex" -ForegroundColor White
    Write-Host "Then run this installer again." -ForegroundColor Yellow
}
