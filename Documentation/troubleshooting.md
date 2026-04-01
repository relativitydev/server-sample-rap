# Troubleshooting

This guide covers common issues you may encounter when using RAP Builder and how to resolve them.

## General Debugging Steps

Before diving into specific issues, try these steps:

1. **Enable verbose logging** to see detailed output:
   ```powershell
   relsvr-rap build ... --log-level Verbose --log-file logs/debug.log
   ```

2. **Review the log file** in the `RAPBuilderLogs/` directory (or your custom location).

3. **Verify your project builds first** — RAP Builder operates on compiled output, so compile your solution before running `relsvr-rap build`.

4. **Check file paths** — all paths in `build.xml` are relative to the `--source` directory.

5. **Check exit codes** — exit code `1` indicates a general error (bad path, missing file), while exit code `4` indicates a validation or build logic error (schema mismatch, SDK version failure).

---

## Build Failures

### RAP File Not Created

**Symptoms:**
- Build appears to complete but no `.rap` file exists in the output directory.
- No error messages displayed.

**Solutions:**

1. Check the `<Destination>` path in `build.xml`. The path is relative to `--source`:

   ```xml
   <Destination>Artifacts\MyApp.rap</Destination>
   ```

2. Verify the output directory exists or can be created by RAP Builder.

3. Check file system permissions on the output directory.

4. Enable verbose logging to see what happened:

### Exit Code 1

**Symptoms:**

- Build fails and returns exit code `1`.
- Error messages appear in console output.

**Solutions:**

1. Review the log file in the `RAPBuilderLogs/` directory.

2. Look for specific error messages — they indicate exactly what failed. See [Validation and Errors](validation-and-errors.md).

3. If the failure is caused by SDK version errors (for example, an SDK version mismatch reported during validation), fix the SDK version references in your project.

---

## Configuration Problems

### Path Not Found

**Error:**
```
Could not find file 'C:\MyApp\Source\MyApp\bin\MyApp.dll'
```

**Cause:** An assembly, resource file, or custom page path in `build.xml` resolves to a location that doesn't exist.

**Solutions:**

1. **Verify your `--source` parameter** points to the correct root directory:

   ```powershell
   relsvr-rap build --source C:\MyApp --input DevelopmentScripts\build.xml ...
   ```

2. **Understand path resolution.** Paths in `build.xml` are joined with `--source`:
   - `--source` = `C:\MyApp`
   - `build.xml` entry = `Source\MyApp\bin\MyApp.dll`
   - Resolved path = `C:\MyApp\Source\MyApp\bin\MyApp.dll`

3. **Build before running RAP Builder:**

   ```powershell
   dotnet build --configuration Release
   relsvr-rap build -s . -i DevelopmentScripts\build.xml -v 1.0.0 -r 2024
   ```

---

### Case Sensitivity

RAP Builder treats all file names and GUIDs as **case-sensitive**. The most common case-sensitivity issues are:

| What | Example Mismatch | Fix |
|------|-----------------|-----|
| Assembly names | `myapp.dll` vs `MyApp.dll` | Use the same casing in both files |
| Resource file names | `Logo.PNG` vs `logo.png` | Use the same casing in both files |
| Custom page GUIDs | `A1B2C3D4-...` vs `a1b2c3d4-...` | Use lowercase GUIDs consistently |

---

## Custom Page Issues

### Custom Page GUID Mismatch

**Error:**
```
Custom Page <guid> in schema was not found
```

**Solution:**
Ensure the GUID in `build.xml` matches the `<Guid>` in `application.xml` exactly:

   **build.xml:**
   ```xml
   <CustomPage guid="f28fb91d-16ea-40f3-b869-a08b1cd7159c">...</CustomPage>
   ```

   **application.xml:**
   ```xml
   <CustomPage>
     <Guid>f28fb91d-16ea-40f3-b869-a08b1cd7159c</Guid>
     ...
   </CustomPage>
   ```

### Custom Page Directory Not Found

**Error:**
```
Custom page directory not found
```

**Solution:** The `<CustomPage>` element text in `build.xml` should point to the **directory** containing the custom page files — not to an individual file:

```xml
<CustomPage guid="...">Source\MyApp.CustomPage\MyPage</CustomPage>
```

---

## SDK Validation Issues

### Multiple SDK Versions Detected

**Cause:** Your project has transitive dependencies pulling in different versions of the same SDK assembly.

**Solutions:**

1. Use central package version management in a `Directory.Build.props` file:

   ```xml
   <Project>
     <ItemGroup>
       <PackageReference Update="Relativity.ObjectManager" Version="5000.0.2.0" />
     </ItemGroup>
   </Project>
   ```

2. Pin the version in your `.csproj`:

   ```xml
   <PackageReference Include="Relativity.ObjectManager" Version="5000.0.2.0" />
   ```

---

## Invalid XML

**Error:**

```
Failed to parse build.xml: Invalid XML format
```

**Solutions:**

1. Validate your XML files with an XML validator or use `--log-level Verbose` to see parsing details.

2. Check for common XML issues:
   - Missing closing tags (e.g., `<Assembly>` without `</Assembly>`)
   - Unescaped special characters — use XML entities:
     | Character | Entity |
     |-----------|--------|
     | `<` | `&lt;` |
     | `>` | `&gt;` |
     | `&` | `&amp;` |
     | `"` | `&quot;` |
     | `'` | `&apos;` |
   - Incorrect nesting or structure

---

## Log File Reference

### Default Log Location

Logs are written to `RAPBuilderLogs/log_<ddMMyyyy_HHmmss>.txt` in the current working directory.

### Custom Log Location

```powershell
relsvr-rap build ... --log-file C:\logs\rapbuilder.log
```

### Log Levels Reference

| Level | Use When | Output Volume |
|-------|----------|---------------|
| `Verbose` | Debugging internal operations | Very High |
| `Debug` | Troubleshooting build issues | High |
| `Information` | Normal builds (default) | Medium |
| `Warning` | Monitoring warnings only | Low |
| `Error` | Tracking errors only | Very Low |
| `Fatal` | Critical failures only | Minimal |

### What to Look For in Logs

- **`[Error]`** entries — Direct cause of build failures.
- **`[Warning]`** entries — Non-critical or advisory issues that do not by themselves fail the build.
- **`[Debug]`** entries — File read operations, path resolutions, and hash computations (visible at `Debug` or `Verbose` level).

---

## Tool Not Found

### `relsvr-rap` is Not Recognized

**Error:**
```
relsvr-rap : The term 'relsvr-rap' is not recognized as the name of a cmdlet, function, script file, or operable program.
```

**Cause:** The `Relativity.Server.RAPTool` .NET tool is not installed or not on your `PATH`.

**Solutions:**

1. **Install globally:**

   ```powershell
   dotnet tool install --global Relativity.Server.RAPTool
   ```

   If the `.nupkg` was downloaded locally:

   ```powershell
   dotnet tool install --global Relativity.Server.RAPTool --add-source C:\path\to\local\folder
   ```

2. **Verify installation:**

   ```powershell
   dotnet tool list --global | Select-String "Relativity.Server.RAPTool"
   ```

3. **Ensure the .NET tools directory is on your `PATH`.** The global tools directory is typically `%USERPROFILE%\.dotnet\tools`.

---

## Getting Help

If you cannot resolve an issue using this guide:

1. Run the build with `--log-level Verbose` and review the full log output.
2. Verify your `build.xml` and `application.xml` against the [Configuration Reference](configuration-reference.md).
3. Contact Relativity developer support with your log file and configuration files.
