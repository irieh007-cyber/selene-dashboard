<#
.SYNOPSIS
  Detects Node.js/npm and installs Node (via Chocolatey or winget) if missing. Optionally runs `npm install` and installs Playwright browsers.

.DESCRIPTION
  This script is designed for Windows PowerShell. It will:
   - Check for `node` and `npm` in PATH and print versions if present.
   - If missing, try to install Node.js LTS using Chocolatey (if installed) or winget (if available).
   - After Node is available, optionally run `npm install` in the target project and run `npx playwright install --with-deps`.

.NOTES
  - Running the Node installer may require Administrator privileges.
  - If you don't want the script to install dependencies, omit the -InstallPlaywright switch.

.PARAMETER ProjectPath
  Path to the project folder where `npm install` should be run. Defaults to the current folder.

.PARAMETER InstallPlaywright
  If present, after installing Node the script will run `npm install` and `npx playwright install --with-deps` in `ProjectPath`.

.EXAMPLE
  # Run detection only
  .\install-node-playwright.ps1

  # Install Node (if needed), then install project deps and Playwright browsers
  .\install-node-playwright.ps1 -ProjectPath 'C:\path\to\repo' -InstallPlaywright
#>

param(
    [string]$ProjectPath = (Get-Location).Path,
    [switch]$InstallPlaywright
)

function Write-Info($msg){ Write-Host "[INFO]  $msg" -ForegroundColor Cyan }
function Write-Success($msg){ Write-Host "[OK]    $msg" -ForegroundColor Green }
function Write-Warn($msg){ Write-Host "[WARN]  $msg" -ForegroundColor Yellow }
function Write-ErrorAndExit($msg){ Write-Host "[ERROR] $msg" -ForegroundColor Red; exit 1 }

Write-Info "Project path: $ProjectPath"

# Helper to check if command exists
function Command-Exists($name){
    return (Get-Command $name -ErrorAction SilentlyContinue) -ne $null
}

# Check Node and npm
$nodePresent = Command-Exists 'node'
$npmPresent = Command-Exists 'npm'

if ($nodePresent -and $npmPresent) {
    $nodeV = (& node -v) -replace "\r|\n",""
    $npmV  = (& npm -v) -replace "\r|\n",""
    Write-Success "Node is already installed: node $nodeV, npm $npmV"
    if (-not $InstallPlaywright) { Write-Info "No further action requested. Exiting."; exit 0 }
} else {
    Write-Warn "Node or npm not found on PATH. Attempting installation."

    # Try Chocolatey
    if (Command-Exists 'choco') {
        Write-Info "Chocolatey detected. Installing Node.js LTS via choco (requires admin)."
        try {
            choco install nodejs-lts -y --no-progress
        } catch {
            Write-Warn "choco install failed: $_"
        }
    }
    elseif (Command-Exists 'winget') {
        Write-Info "winget detected. Installing Node.js LTS via winget (may require confirmation)."
        try {
            winget install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements
        } catch {
            Write-Warn "winget install failed: $_"
        }
    }
    else {
        Write-Warn "Neither Chocolatey nor winget were found."
        Write-Info "You can install Node.js manually from https://nodejs.org/ or install Chocolatey (https://chocolatey.org/install) and re-run this script."
        Write-ErrorAndExit "Automatic installation not possible on this machine without a package manager."
    }

    Write-Info "Attempting to refresh session PATH and detect node/npm"
    # Common install paths to try adding to PATH for current session
    $possiblePaths = @(
        "C:\Program Files\nodejs",
        "$env:USERPROFILE\AppData\Roaming\nvm",
        "$env:ProgramFiles\nodejs",
        "$env:LOCALAPPDATA\Programs\nodejs",
        "$env:APPDATA\npm"
    )

    foreach ($p in $possiblePaths) {
        if (Test-Path $p) {
            Write-Info "Adding $p to PATH for this session"
            if (-not ($env:PATH -split ';' | Where-Object { $_ -eq $p })) {
                $env:PATH = "$env:PATH;$p"
            }
        }
    }

    Start-Sleep -Seconds 2
    $nodePresent = Command-Exists 'node'
    $npmPresent = Command-Exists 'npm'
    if (-not ($nodePresent -and $npmPresent)) {
        Write-Warn "node/npm still not detected in this session. You may need to close and re-open PowerShell to pick up PATH changes."
        Write-Info "After reopening PowerShell, re-run this script with -InstallPlaywright to continue installing project deps and Playwright browsers."
        exit 0
    }
    else {
        $nodeV = (& node -v) -replace "\r|\n",""
        $npmV  = (& npm -v) -replace "\r|\n",""
        Write-Success "Node installed: node $nodeV, npm $npmV"
    }
}

# If we reach here and InstallPlaywright was requested, run npm install and Playwright install
if ($InstallPlaywright) {
    if (-not (Test-Path $ProjectPath)) { Write-ErrorAndExit "Project path not found: $ProjectPath" }

    Push-Location $ProjectPath
    try {
        Write-Info "Running npm install in $ProjectPath"
        npm install
        Write-Success "npm install completed (or attempted)."
    } catch {
        Write-Warn "npm install failed: $_"
    }

    # Use npm exec if npx is not available
    if (Command-Exists 'npx') {
        Write-Info "Installing Playwright browsers via npx playwright install --with-deps"
        try {
            npx playwright install --with-deps
            Write-Success "Playwright browsers installed."
        } catch {
            Write-Warn "Playwright install via npx failed: $_"
            Write-Info "Try: npm exec -- playwright install --with-deps"
            try { npm exec --yes playwright install --with-deps; Write-Success "Playwright browsers installed via npm exec." } catch { Write-Warn "npm exec also failed: $_" }
        }
    } else {
        Write-Info "npx not found; trying npm exec"
        try {
            npm exec --yes playwright install --with-deps
            Write-Success "Playwright browsers installed via npm exec."
        } catch {
            Write-ErrorAndExit "Playwright installation failed: $_\nYou can try running 'npx playwright install --with-deps' manually after ensuring npm is available."
        }
    }

    Pop-Location
}

Write-Success "Script finished. If changes to PATH were made you may need to restart PowerShell."
Write-Info "If you did not run with -InstallPlaywright, run: .\install-node-playwright.ps1 -ProjectPath '$ProjectPath' -InstallPlaywright"