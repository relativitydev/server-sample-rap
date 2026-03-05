[CmdletBinding()]
param(
    [string]$Version = "1.0.0.0",
    [string]$RelativityServerRelease = "2024",
    [string]$Configuration = "Release"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ArtifactsDir = Join-Path $PSScriptRoot "Artifacts"
$LogsDir = Join-Path $ArtifactsDir "Logs"
$LogFilePath = Join-Path $LogsDir "buildsummary.log"
$ErrorLogFilePath = Join-Path $LogsDir "builderrors.log"

function Step([string]$Message) {
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

# ---------------------------------------------------------------------------
# 1. Restore NuGet and npm packages
# ---------------------------------------------------------------------------
Step "Restoring NuGet packages for SampleRap.sln"

dotnet restore "$PSScriptRoot\Source\SampleRap.sln"
if ($LASTEXITCODE -ne 0) { throw "dotnet restore failed." }

Step "Restoring npm packages for SampleRap.CustomPage"
Set-Location "$PSScriptRoot\Source\SampleRap.CustomPage\"
npm install
if ($LASTEXITCODE -ne 0) { throw "npm install failed." }
Set-Location $PSScriptRoot


# ---------------------------------------------------------------------------
# 2. Build the solution
# ---------------------------------------------------------------------------
Step "Building SampleRap.sln (configuration: $Configuration)"
msbuild @("$PSScriptRoot\Source\SampleRap.sln",
        ("/property:Configuration=$Configuration"),
        ("/consoleloggerparameters:Summary"),
        ("/property:PublishWebProjects=True"),
        ("/nodeReuse:False"),
        ("/maxcpucount"),
        ("/nologo"),
        ("/fileloggerparameters1:LogFile=$LogFilePath"),
        ("/fileloggerparameters2:errorsonly;LogFile=$ErrorLogFilePath"))
if ($LASTEXITCODE -ne 0) { throw "msbuild failed." }

# ---------------------------------------------------------------------------
# 3. Build the RAP
# ---------------------------------------------------------------------------
Step "Building RAP with relsvr-rap (version $Version, target $RelativityServerRelease)"

relsvr-rap build `
    --source "$PSScriptRoot" `
    --input "DevelopmentScripts\build.xml" `
    --version $Version `
    --relativity-server-release $RelativityServerRelease `
    --log-file "$LogsDir\rapbuild.log"
if ($LASTEXITCODE -ne 0) { throw "relsvr-rap build failed." }

Step "Done. RAP written to Artifacts\SampleRap.rap"
