# server-sample-rap

This repository is a sample Relativity Application Package (RAP) project targeting Relativity Server. It demonstrates the structure and tooling required to build a RAP that includes a compiled .NET assembly and an ASP.NET MVC custom page. It is intended as a reference for developers building Relativity Server applications.

> **Note:** This sample is only intended as an easy-to-use example of how to build a RAP with Server RAP Builder. It is not a template for a production application: review its project settings, package versions and target framework against your own application's requirements before reusing them. For example, both projects target .NET Framework 4.8.1, which Server 2026 and later require; for Server 2024 and Server 2025 RAPs, we don't recommend 4.8.1 unless every Relativity server has it installed.

## Prerequisites

Before running the build, ensure the following tools are installed and available on your `PATH`:

- **[.NET SDK](https://dotnet.microsoft.com/download)** — required for `dotnet restore`
- **[Visual Studio 2022 or later](https://visualstudio.microsoft.com/vs/)** (or [Build Tools for Visual Studio](https://visualstudio.microsoft.com/downloads/)) — required to compile the solution; includes MSBuild. Install the **ASP.NET and web development** workload (in Build Tools: **Web development build tools**), which the custom page project needs
- **`msbuild.exe` on your `PATH`** — `build.ps1` runs `msbuild` directly, and installing Visual Studio does not add it
  to the `PATH` of an ordinary PowerShell window. Either run the build from **Developer PowerShell for VS** (Start menu),
  which sets it up for you, or add the folder that contains `MSBuild.exe` to your `PATH` (see
  [MSBuild](https://learn.microsoft.com/en-us/visualstudio/msbuild/msbuild)). Check it with `msbuild -version`. To find
  the folder of the newest installation:

  ```powershell
  & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe'
  ```

- **[Node.js and npm](https://nodejs.org/)** — required to install front-end dependencies for the custom page
- **[relsvr-rap CLI](relsvr-rap-Usage-Guide.md)** — Server RAP Builder, Relativity's RAP build tool. Install it as a global .NET tool so that `relsvr-rap` is on your `PATH`: `dotnet tool install --global Relativity.Server.RAPTool`

## Building

Run the build script from the repository root in PowerShell, passing the Relativity Server release you are targeting:

```powershell
.\build.ps1 -RelativityServerRelease 2026
```

### Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `-AssemblyVersion` | `1.0.0` | The three-part version number to embed in the assembly versions (independent of the RAP version) |
| `-RAPVersion` | `1.0.0.0` | The four-part version number to embed in the RAP package |
| `-RelativityServerRelease` | `2026` | The target Relativity Server release year; must be one of: `2024`, `2025`, `2026`. Also selects the matching Relativity SDK package versions |
| `-Configuration` | `Release` | The MSBuild build configuration (e.g., `Debug` or `Release`) |

**Example with custom parameters:**

```powershell
.\build.ps1 -AssemblyVersion 2.0.0 -RAPVersion 2.0.0.0 -RelativityServerRelease 2025 -Configuration Debug
```

### What the build script does

1. Runs `dotnet restore` to restore NuGet packages for the solution, using the Relativity SDK versions for the target release
2. Runs `npm install` in the `SampleRap.CustomPage` project to install front-end dependencies
3. Runs `msbuild` to compile the full solution, writing build logs to `Artifacts/Logs/`
4. Runs `relsvr-rap build` to package the compiled outputs into a RAP file

### Relativity SDK versions

Each Relativity Server release supports its own versions of the Relativity SDK packages, and Server RAP Builder rejects a RAP built against the wrong ones. `Source/Directory.packages.props` pins the SDK versions for each release, and `build.ps1` picks the set that matches `-RelativityServerRelease`. Builds that don't pass a release (for example, from Visual Studio) use the 2026 set.

### Targeting Server 2026 and later

For Server 2026 and later, Server RAP Builder checks that every assembly in the RAP targets .NET Framework 4.8.1. The custom page bundles third-party and Microsoft assemblies (ASP.NET MVC 5, BCrypt, `System.*` compatibility packages) that target earlier frameworks, so `build.ps1` passes [`DevelopmentScripts/target-framework-exemptions.txt`](DevelopmentScripts/target-framework-exemptions.txt) to `relsvr-rap` with `--target-framework-exemptions`.

An exemption only skips the check. You are responsible for confirming that each exempted assembly, and the application as a whole, stays compatible with Relativity Server 2026 and later. Retarget your own assemblies to .NET Framework 4.8.1 instead of exempting them.

### The custom page project

`SampleRap.CustomPage` is an ASP.NET MVC 5 application in an SDK-style project. `Microsoft.NET.Sdk` compiles it, and the project then imports Visual Studio's `Microsoft.WebApplication.targets` to transform `Web.config` and publish the site. That import is why the custom page needs MSBuild from Visual Studio (with the ASP.NET and web development workload) rather than `dotnet build`.

`build.ps1` passes `PublishWebProjects=True`, which publishes the site with `Properties/PublishProfiles/SampleRap.pubxml` into `Source/SampleRap.CustomPage/SampleRap.CustomPage`, the folder that `DevelopmentScripts/build.xml` packages as the custom page. C# files and everything under `Views` and `Content` are picked up automatically. Other files the site serves, such as the bootstrap files from `node_modules`, are listed as `Content` items in the project file, so add new ones there.

#### Working in Visual Studio

You can open `Source/SampleRap.sln` in Visual Studio to edit and build the code, but publish the custom page with `build.ps1`, not from Visual Studio:

- Visual Studio treats the SDK-style custom page as a class library, not a web project. Its **Publish** dialog doesn't offer `SampleRap.pubxml` and offers to create a plain folder profile instead, which skips the `Web.config` transform and the folder that `build.xml` packages. Don't create or commit one.
- There is no local run or debug (F5) for the custom page. It runs inside Relativity, so test it by installing the RAP on a Relativity Server instance.

## Build Artifacts

After a successful build, the following files are created under the `Artifacts/` directory:

```
Artifacts/
├── Logs/
│   ├── buildsummary.log    # General MSBuild output summary
│   ├── builderrors.log     # MSBuild errors only
│   └── rapbuild.log        # Output from the relsvr-rap build step
└── SampleRap.rap           # The final Relativity Application Package
```

**`SampleRap.rap`** is the primary deployable output. It is a ZIP-based package that can be installed into a Relativity Server environment. It contains:
- `SampleRap.dll` — the main .NET assembly (agents, event handlers, services)
- The compiled `SampleRap.CustomPage` ASP.NET MVC application (zipped as a custom page)
- `application.xml` — the Relativity application schema defining the app's components
