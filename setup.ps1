# ------------------------------------------------------------------
#  ICIChat3D – helper bootstrap script
# ------------------------------------------------------------------
# ── configuration (change the values if needed) ───────────────────

$projectRoot = 'C:\Temp\ICIChat3D'          # path to the repo (no trailing slash)
$repoUrl     = 'https://github.com/youraccount/ICIChat3D.git'   # GitHub URL
$repoBranch  = 'main'                       # branch to clone / update

# ------------------------------------------------------------------
#  helper functions
# ------------------------------------------------------------------

function Log {
    <#
        Log a user‑friendly message.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,
        [string]$Level = 'Info'          # one of 'Info', 'Warning', 'Error', 'Success'
    )

    switch ($Level) {
        'Warning' { $color = 'Yellow'  }
        'Error'   { $color = 'Red'     }
        'Success' { $color = 'Green'   }
        default   { $color = 'Gray'    }
    }
    Write-Host ($Message) -ForegroundColor $color
}

function Clean-Installation {
    <#
        Deletes everything inside the given folder.
        (Currently unused – kept for potential future use.)
    #>
    param([string]$Path)

    if (Test-Path $Path) {
        Get-ChildItem -LiteralPath $Path -Recurse -Force |
            Remove-Item -Force -Recurse
        Log "Folder '$Path' cleaned." Success
    }
}

function CloneOrUpdate {
    <#
        Clone the repo if it doesn't exist; otherwise pull the latest changes.
    #>
    param(
        [string]$Path,
        [string]$Url,
        [string]$Branch
    )

    if (-not (Test-Path $Path)) {
        Log "Cloning repository..." Info
        git clone --branch $Branch $Url $Path | Out-Null
    } else {
        Log "Repository present – updating." Info
        Push-Location $Path
        git fetch | Out-Null
        git checkout $Branch | Out-Null
        git pull | Out-Null
        Pop-Location
    }
}

function Verify-Repo {
    <#
        Return $true if the repo exists locally and the branch matches.
    #>
    param([string]$Path, [string]$ExpectedUrl)

    if (-not (Test-Path $Path)) { return $false }

    Push-Location $Path
    $url = (git remote get-url origin).TrimEnd('\', '/')
    Pop-Location

    return $url -eq $ExpectedUrl
}

function Ensure-Packages {
    <#
        Make sure the required command‑line tools are installed.
        Attempts a Chocolatey install if anything is missing.
    #>
    foreach ($pkg in @('git','nodejs','python')) {
        if (-not (Get-Command $pkg -ErrorAction SilentlyContinue)) {
            Log "$pkg not found – attempting to install via Chocolatey…" Warning
            choco install $pkg -y | Out-Null
            if ($LASTEXITCODE -ne 0) {
                Log "Failed to install $pkg – aborting." Error
                exit 1
            }
        } else {
            Log "$pkg already installed." Success
        }
    }
}

function Run-Install {
    <#
        If the repo contains a package.json, run npm install.
    #>
    param([string]$Path)

    Push-Location $Path
    try {
        if (Test-Path 'package.json') {
            Log 'Running npm install…' Info
            npm install
        }
    } finally {
        Pop-Location
    }
}

# ------------------------------------------------------------------
#  main
# ------------------------------------------------------------------
Log '=== ICIChat3D Setup ===' Success

#  Step 1 – verify repo existence / branch
CloneOrUpdate -Path $projectRoot -Url $repoUrl -Branch $repoBranch

#  Step 2 – ensure utilities
Ensure-Packages

#  Step 3 – build / install the project
Run-Install -Path $projectRoot

Log 'Setup completed successfully.' Success
