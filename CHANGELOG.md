# Changelog

All notable changes to this project will be documented in this file.

### 20-Dec-2026
- [REL-1438702](https://relativity-oda.atlassian.net/browse/REL-1438702) - remove the `relativity-web-components`
  dependency and the unused `relativity-web-assets` jspm dependency from `SampleRap.CustomPage`; both are available only
  on Relativity's internal npm registry, so `npm install` failed for customers; also state in the README that
  `msbuild.exe` must be on the `PATH`

### 08-Dec-2026
- [REL-1424037](https://relativity-oda.atlassian.net/browse/REL-1424037) - fix `.\build.ps1 -RelativityServerRelease 2026` and default to Server 2026: pin Relativity SDK versions per target release, exempt bundled third-party assemblies from the 4.8.1 check, accept any `relsvr-rap` command shim, clear stale RAP staging before packaging, and convert `SampleRap.CustomPage` to an SDK-style project

### 09-Apr-2026
- [REL-1275252](https://jira.kcura.com/browse/REL-1275252) - use relsvr-rap.exe directly

### 03-Mar-2026
- [REL-1238691](https://jira.kcura.com/browse/REL-1238691) - initial commit