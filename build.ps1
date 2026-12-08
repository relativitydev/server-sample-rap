<#
.SYNOPSIS
    Builds the SampleRap Relativity Application Package (RAP).

.DESCRIPTION
    Restores NuGet and npm packages, compiles the solution with MSBuild,
    and packages the output into a RAP file using the relsvr-rap CLI.

.PARAMETER AssemblyVersion
    The three-part version number to embed in the assembly versions (e.g. "1.0.0").
    Defaults to "1.0.0". Note that this version is independent of the RAP version.
    This means that the assemblies in the RAP can have a different version number than the RAP itself, if desired.
    Separating this versions can be useful if the RAP repository is also being used to build libraries
    that are consumed by other projects, as it allows the library versions to be updated without changing the RAP version.

.PARAMETER RAPVersion
    The four-part version number to embed in the RAP (e.g. "1.0.0.0").
    Defaults to "1.0.0.0". Note that this version is independent of the assembly versions in the project files.

.PARAMETER RelativityServerRelease
    The Relativity Server release year the RAP is targeting.
    Must be one of: "2024", "2025", "2026".
    Also selects the Relativity SDK package versions for that release (see Source\Directory.packages.props).
    Defaults to "2024".

.PARAMETER Configuration
    The MSBuild build configuration to use (e.g. "Debug" or "Release").
    Defaults to "Release".

.EXAMPLE
    .\build.ps1

.EXAMPLE
    .\build.ps1 -RAPVersion "2.0.0.0" -RelativityServerRelease "2025" -Configuration "Debug"
#>
[CmdletBinding()]
param(
    [string]$AssemblyVersion = "1.0.0",

    [string]$RAPVersion = "1.0.0.0",

    [ValidateSet("2024", "2025", "2026")]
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
# Verify prerequisites
# ---------------------------------------------------------------------------
Step "Verifying relsvr-rap is available"

# Match any command shim (relsvr-rap.exe, relsvr-rap.cmd, ...) that a global tool install puts on PATH.
$RelsvrRapPath = Get-Command relsvr-rap -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $RelsvrRapPath) {
    throw "relsvr-rap not found. Install Server RAP Builder globally (dotnet tool install --global Relativity.Server.RAPTool) and make sure it is on your PATH."
}

# ---------------------------------------------------------------------------
# 1. Restore NuGet and npm packages
# ---------------------------------------------------------------------------
Step "Restoring NuGet packages for SampleRap.sln"

dotnet restore "$PSScriptRoot\Source\SampleRap.sln" "-p:RelativityServerRelease=$RelativityServerRelease"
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
        ("/property:Version=$AssemblyVersion"),
        ("/property:RelativityServerRelease=$RelativityServerRelease"),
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
Step "Building RAP with relsvr-rap (version $RAPVersion, target $RelativityServerRelease)"

# relsvr-rap stages the RAP contents in Artifacts\SampleRap and refuses to overwrite
# a staging folder left behind by an earlier failed build, so start from a clean one.
# The folder is named after <Application name="SampleRap"> in DevelopmentScripts\build.xml;
# keep the two in step if you rename the application.
$StagingDir = Join-Path $ArtifactsDir "SampleRap"
if (Test-Path $StagingDir) { Remove-Item $StagingDir -Recurse -Force }

$RapBuildArgs = @(
    "build",
    "--source", "$PSScriptRoot",
    "--input", "DevelopmentScripts\build.xml",
    "--version", $RAPVersion,
    "--relativity-server-release", $RelativityServerRelease,
    "--log-file", "$LogsDir\rapbuild.log")

# Server 2026 and later require every assembly in the RAP to target .NET Framework 4.8.1.
# The third-party assemblies the custom page bundles do not, so they are listed as exemptions.
if ([int]$RelativityServerRelease -ge 2026) {
    $RapBuildArgs += @("--target-framework-exemptions", "$PSScriptRoot\DevelopmentScripts\target-framework-exemptions.txt")
}

& $RelsvrRapPath.Source @RapBuildArgs
if ($LASTEXITCODE -ne 0) { throw "relsvr-rap build failed." }

Step "Done. RAP written to Artifacts\SampleRap.rap"
