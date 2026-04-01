# RAP Builder Documentation

RAP Builder (`relsvr-rap`) is a command-line tool for building Relativity Application Packages (RAPs) targeting Relativity Server. It validates your application components, verifies SDK compatibility, and produces a properly structured `.rap` file ready for deployment.

> **Note:** RAP Builder is currently in **beta**. If you encounter any issues, please reach out to Relativity support.

## What is a RAP?

A Relativity Application Package (RAP) is a distributable archive containing all the components needed by a Relativity Server application — compiled .NET assemblies, custom pages, resource files, and an application schema. RAP Builder automates the creation of these packages from your build artifacts.

## Key Features

- **Automated RAP packaging** — Bundles assemblies, custom pages, and resource files into a `.rap` archive.
- **Schema validation** — Cross-references your `build.xml` and `application.xml` to catch mismatches before deployment.
- **SDK version verification** — Validates that your assemblies reference the correct Relativity Server SDK versions for your target release.
- **Hash generation** — Automatically computes SHA1 hashes for assemblies and custom pages.
- **Flexible integration** — Run standalone from the command line or integrate into your MSBuild/dotnet build pipeline.

## Documentation

| Guide | Description |
|-------|-------------|
| [Getting Started](getting-started.md) | Install RAP Builder and build your first RAP. |
| [CLI Reference](cli-reference.md) | Complete reference for all command-line arguments. |
| [Configuration Reference](configuration-reference.md) | Schema details for `build.xml` and `application.xml`. |
| [Validation and Errors](validation-and-errors.md) | Understanding validation output, error messages, and SDK checks. |
| [Troubleshooting](troubleshooting.md) | Common issues and solutions. |
| [Migration Guide](migration-guide.md) | Migrate from manual packaging or Publish to Relativity Tool. |

## Requirements

- **Operating System:** Windows (x64)
- **[.NET SDK](https://dotnet.microsoft.com/download)** — required to install the tool via `dotnet tool`
- **Relativity Server 2024 or later** (minimum supported target version)
- **MSBuild or Visual Studio Build Tools** — only required if you compile .NET assemblies or integrate RAP Builder into your build pipeline.
- **Node.js and npm** — only required if your application includes custom pages that must be built (for example, from TypeScript or a front-end framework).

## Quick Example

```powershell
# Install RAP Builder globally
dotnet tool install --global Relativity.Server.RAPTool

# Build a RAP
relsvr-rap build --source . --input DevelopmentScripts/build.xml --version 1.0.0.0 --relativity-server-release 2024
```

See the [server-sample-rap](https://github.com/relativitydev/server-sample-rap) repository for a complete working example project.
