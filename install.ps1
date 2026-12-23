$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$ThemeSource = Join-Path $RepoRoot "theme"
$ThemesBase = Join-Path $env:APPDATA "spicetify\Themes"
$TargetDir = Join-Path $ThemesBase "spotify"

Write-Host "=========================================" -ForegroundColor DarkYellow
Write-Host "         Spotify Theme Installer         " -ForegroundColor DarkYellow
Write-Host "=========================================" -ForegroundColor DarkYellow

if (-not (Test-Path $ThemeSource)) {
    Write-Host "Error: 'theme' folder not found next to install.ps1." -ForegroundColor Red
    exit 1
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
Set-Location -Path $TargetDir
Write-Host "Target folder: $TargetDir" -ForegroundColor Cyan

$files = @("color.ini", "user.css", "theme.js")
$copied = 0

foreach ($file in $files) {
    $src = Join-Path $ThemeSource $file
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination (Join-Path $TargetDir $file) -Force
        Write-Host "Copied: $file" -ForegroundColor Gray
        $copied++
    } else {
        Write-Host "Missing file: $src" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Copied $copied file(s) into $TargetDir" -ForegroundColor Green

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
    Write-Host "Then run install.cmd again." -ForegroundColor Yellow
}
