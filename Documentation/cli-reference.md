# CLI Reference

RAP Builder is invoked using the `relsvr-rap` command. It has one command — `build` — that accepts the arguments described below.

## Synopsis

```
relsvr-rap build [OPTIONS]
```

## Arguments

### Required Arguments

| Argument | Short Form | Type | Description |
|----------|-----------|------|-------------|
| `--source` | `-s` | string | The root directory of your repository. All relative paths in the `--input` file are resolved against this directory. |
| `--input` | `-i` | string | Path to the `build.xml` file that describes the RAP components to package. |
| `--version` | `-v` | string | The application version to stamp on the RAP (e.g., `1.0.0.0`). This updates the `<Version>` element in `application.xml`. |
| `--relativity-server-release` | `-r` | integer | The Relativity Server version this RAP targets. Valid values: `2024`, `2025`, `2026`. |

### Optional Arguments

| Argument | Short Form | Type | Default | Description |
|----------|-----------|------|---------|-------------|
| `--warnings-as-errors` | `-w` | boolean | `true` | Treat warnings as build failures when set to `true`. |
| `--log-file` | `-l` | string | `RAPBuilderLogs/log_<timestamp>.txt` | Path for the build log file. If not specified, a timestamped log file is created in a `RAPBuilderLogs` directory. |
| `--log-level` |  | string | `Information` | Minimum severity level for log output. See [Log Levels](#log-levels) below. |

## Log Levels

The `--log-level` argument accepts the following values (from most to least verbose):

| Level | Description |
|-------|-------------|
| `Debug` | Logs diagnostic information useful for troubleshooting. |
| `Information` | Logs standard progress messages. **This is the default.** |
| `Warning` | Logs only warnings and errors. |
| `Error` | Logs only errors. |
| `Fatal` | Logs only fatal errors that halt execution. |

## Usage Examples

### Basic Build

```powershell
relsvr-rap build --source . --input build.xml --version 1.0.0 --relativity-server-release 2025
```

### Using Short-Form Arguments

```powershell
relsvr-rap build -s . -i build.xml -v 1.0.0 -r 2025
```

### Build with Verbose Logging

```powershell
relsvr-rap build `
  --source . `
  --input DevelopmentScripts/build.xml `
  --version 2.1.0.0 `
  --relativity-server-release 2025 `
  --log-level Verbose `
  --log-file logs/build-debug.log
```

### Allow Warnings Without Failing the Build

```powershell
relsvr-rap build `
  --source . `
  --input build.xml `
  --version 1.0.0 `
  --relativity-server-release 2025 `
  --warnings-as-errors false
```

## Exit Codes

| Code | Meaning |
|------|---------|
| `0` | Build completed successfully. |
| `1` | General error (bad path, missing file, invalid arguments). |
| `4` | RAPBuilder validation or build logic error (schema mismatch, SDK version failure, etc.). |

## Viewing Help

To display built-in help text:

```powershell
relsvr-rap --help
relsvr-rap build --help
```

To display the installed version:

```powershell
relsvr-rap --version
```
