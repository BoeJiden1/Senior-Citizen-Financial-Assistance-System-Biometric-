# Quick Setup Script for Scanner Bridge
Write-Host "=== Scanner Bridge Quick Setup ===" -ForegroundColor Cyan
Write-Host ""

$projectPath = "C:\Users\Goko\Desktop\BSIT 3-A\Sir. Body\CitizenAssistance"
$bridgePath = "$projectPath\ScannerBridge"
$dllSource = "$projectPath\CitizenAssistance\CitizenAssistance\bin"

# Step 1: Check if project exists
Write-Host "[1/3] Checking ScannerBridge project..." -ForegroundColor Yellow
if (Test-Path "$bridgePath\ScannerBridge.csproj") {
    Write-Host "  ✓ Project found!" -ForegroundColor Green
} else {
    Write-Host "  ✗ Project not found!" -ForegroundColor Red
    exit
}

# Step 2: Copy DLLs
Write-Host "[2/3] Copying scanner DLLs..." -ForegroundColor Yellow
$dllsToCopy = @(
    "libzkfpcsharp.dll",
    "libzkfp.dll", 
    "libzksensorcore.dll",
    "ZKFPCap.dll",
    "zkfputil.dll"
)

$copiedCount = 0
foreach ($dll in $dllsToCopy) {
    $source = Join-Path $dllSource $dll
    if (Test-Path $source) {
        Copy-Item $source $bridgePath -Force
        $copiedCount++
        Write-Host "  ✓ Copied $dll" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ $dll not found (may be optional)" -ForegroundColor DarkYellow
    }
}

Write-Host "  Copied $copiedCount DLL files" -ForegroundColor Green

# Step 3: Attempt to build (if MSBuild available)
Write-Host "[3/3] Building ScannerBridge..." -ForegroundColor Yellow

$msbuildPaths = @(
    "C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe",
    "C:\Program Files (x86)\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe",
    "C:\Program Files\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe"
)

$msbuild = $null
foreach ($path in $msbuildPaths) {
    if (Test-Path $path) {
        $msbuild = $path
        break
    }
}

if ($msbuild) {
    Write-Host "  Found MSBuild at: $msbuild" -ForegroundColor Gray
    
    Push-Location $bridgePath
    & $msbuild "ScannerBridge.csproj" /p:Configuration=Debug /p:Platform=AnyCPU /t:Build /v:quiet
    Pop-Location
    
    if (Test-Path "$bridgePath\bin\Debug\ScannerBridge.exe") {
        Write-Host "  ✓ Build successful!" -ForegroundColor Green
        Write-Host ""
        Write-Host "=== SETUP COMPLETE! ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Cyan
        Write-Host "1. Right-click START_SCANNER_BRIDGE.bat" -ForegroundColor White
        Write-Host "2. Select 'Run as administrator'" -ForegroundColor White
        Write-Host "3. Keep the console window open" -ForegroundColor White
        Write-Host "4. Open your web app and test enrollment!" -ForegroundColor White
        Write-Host ""
        
        $response = Read-Host "Start Scanner Bridge now? (Y/N)"
        if ($response -eq 'Y' -or $response -eq 'y') {
            Write-Host ""
            Write-Host "Starting Scanner Bridge..." -ForegroundColor Yellow
            Start-Process "$bridgePath\bin\Debug\ScannerBridge.exe" -Verb RunAs
        }
    } else {
        Write-Host "  ✗ Build failed - executable not found" -ForegroundColor Red
        Write-Host ""
        Write-Host "Please build manually in Visual Studio:" -ForegroundColor Yellow
        Write-Host "1. Open CitizenAssistance.sln" -ForegroundColor White
        Write-Host "2. Add ScannerBridge.csproj to solution" -ForegroundColor White
        Write-Host "3. Right-click ScannerBridge -> Build" -ForegroundColor White
    }
} else {
    Write-Host "  ⚠ MSBuild not found - Please build in Visual Studio" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Manual build steps:" -ForegroundColor Cyan
    Write-Host "1. Open CitizenAssistance.sln in Visual Studio" -ForegroundColor White
    Write-Host "2. Right-click solution -> Add -> Existing Project" -ForegroundColor White
    Write-Host "3. Select ScannerBridge\ScannerBridge.csproj" -ForegroundColor White
    Write-Host "4. Right-click ScannerBridge project -> Build" -ForegroundColor White
    Write-Host "5. Run START_SCANNER_BRIDGE.bat as administrator" -ForegroundColor White
}

Write-Host ""
Write-Host "Setup script completed!" -ForegroundColor Cyan
