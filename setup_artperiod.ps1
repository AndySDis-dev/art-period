# 🎨 ART(period) Professional - One-Click Setup
# Save this as: setup_artperiod.ps1
# Run in PowerShell as Administrator: .\setup_artperiod.ps1

Write-Host "🎨 ART(period) Professional - One-Click Setup" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

# Check if running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Please run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

try {
    # 1. Install Chocolatey if not present
    Write-Host "`n📦 Installing Chocolatey..." -ForegroundColor Yellow
    if (!(Get-Command choco.exe -ErrorAction SilentlyContinue)) {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    }

    # 2. Install required tools
    Write-Host "`n🛠️ Installing development tools..." -ForegroundColor Yellow
    choco install git flutter nodejs vscode googlechrome -y

    # Refresh environment
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

    # 3. Setup Flutter
    Write-Host "`n📱 Setting up Flutter..." -ForegroundColor Yellow
    flutter doctor

    # 4. Create project
    Write-Host "`n📁 Creating ART(period) project..." -ForegroundColor Yellow
    $projectPath = "$env:USERPROFILE\Desktop\art-period-professional"
    
    if (Test-Path $projectPath) {
        Remove-Item -Path $projectPath -Recurse -Force
    }

    Set-Location "$env:USERPROFILE\Desktop"
    flutter create art_period_professional --project-name art_period
    Rename-Item "art_period_professional" "art-period-professional"
    Set-Location $projectPath

    # 5. Setup Supabase
    Write-Host "`n🗄️ Setting up Supabase..." -ForegroundColor Yellow
    npm install -g @supabase/cli
    supabase init

    # 6. Create professional files
    Write-Host "`n📝 Creating professional files..." -ForegroundColor Yellow
    
    # Create directories
    New-Item -ItemType Directory -Path "lib\features\authentication" -Force
    New-Item -ItemType Directory -Path "assets\ml_models" -Force
    New-Item -ItemType Directory -Path "scripts" -Force

    # Update pubspec.yaml with professional dependencies
    @"
name: art_period
description: "Professional museum-grade art authentication system"
version: 2.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: ">=3.16.0"

dependencies:
  flutter:
    sdk: flutter
  riverpod: ^2.4.9
  flutter_riverpod: ^2.4.9
  supabase_flutter: ^2.0.0
  camera: ^0.10.5+5
  image_picker: ^1.0.4
  hive_flutter: ^1.1.0
  dio: ^5.3.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/ml_models/
"@ | Out-File -FilePath "pubspec.yaml" -Encoding UTF8

    # Install dependencies
    flutter pub get

    # Create .env file
    @"
# ART(period) Professional Environment
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
BUILD_MODE=development
"@ | Out-File -FilePath ".env" -Encoding UTF8

    # Create simple build script
    @"
# Build script for ART(period)
param([string]`$platform = "web")

Write-Host "Building ART(period) for `$platform..." -ForegroundColor Cyan

flutter clean
flutter pub get

switch (`$platform) {
    "web" { flutter build web --release }
    "windows" { flutter build windows --release }
    "android" { flutter build apk --release }
}

Write-Host "Build complete!" -ForegroundColor Green
"@ | Out-File -FilePath "scripts\build.ps1" -Encoding UTF8

    # 7. Initialize git
    Write-Host "`n📚 Initializing Git..." -ForegroundColor Yellow
    git init
    git add .
    git commit -m "Initial ART(period) Professional setup"

    # 8. Success message
    Write-Host "`n🎉 SUCCESS! ART(period) Professional is ready!" -ForegroundColor Green
    Write-Host @"

📍 Project created at: $projectPath

🚀 Next steps:
1. Open project in VS Code: code .
2. Setup Supabase at https://supabase.com
3. Update .env file with your Supabase credentials
4. Run: flutter run -d chrome

🎨 Your professional art authentication system is ready!
"@ -ForegroundColor Cyan

    # Open VS Code
    Write-Host "`n🚀 Opening VS Code..." -ForegroundColor Yellow
    code .

} catch {
    Write-Host "`n❌ Setup failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Please check the error and try again." -ForegroundColor Yellow
}

Write-Host "`nPress Enter to continue..." -ForegroundColor Yellow
Read-Host