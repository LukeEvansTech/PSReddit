# Development Guide

This guide provides instructions for building, testing, and developing the PSReddit module.

## Prerequisites

Before you begin, ensure you have the following installed:

- **PowerShell 7+**: The module and build scripts require PowerShell 7 or later.
- **Build Modules**: The build uses the modules `InvokeBuild` 5.12.1 (provides the `Invoke-Build` command), `Pester` 5.7.1 (the build accepts 5.2.2 to 5.99.99), `PSScriptAnalyzer` 1.23.0 and `platyPS` 0.12.0. Install them with the script that CI uses, from the repository root:

  ```powershell
  ./actions_bootstrap.ps1
  ```

  The script pins each version and installs from the PowerShell Gallery. It also marks `PSGallery` as a trusted repository for your user. To undo that afterwards, run:

  ```powershell
  Set-PSRepository -Name PSGallery -InstallationPolicy Untrusted
  ```

- **(Optional) Reddit API Credentials**: For running integration tests, you need an approved Reddit app, its client ID and secret, and the public Reddit username of the app contact (without `/u/`). Set these as environment variables:

  ```powershell
  $env:REDDIT_CLIENT_ID = 'your-client-id'
  $env:REDDIT_CLIENT_SECRET = 'your-client-secret'
  $env:REDDIT_APP_USERNAME = 'your-reddit-username'
  ```

## Build Process

The build process is managed by `Invoke-Build` using the `src/PSReddit.build.ps1` script. All build commands should be run from the `src/` directory.

```powershell
cd src
```

### Full Build

Runs the default sequence: Clean, Validate Requirements, Import Module Manifest, Formatting Check, Analyze, Test (Unit), Create Help, Build, Integration Test, Archive.

```powershell
Invoke-Build
```

The final module output will be placed in the `src/Artifacts/PSReddit/` directory, and a zipped archive in `src/Archive/`.

### Build Without Integration Tests

Runs the full build process _except_ for the integration tests.

```powershell
Invoke-Build BuildNoIntegration
```

## Testing

### Run Unit Tests

Runs static analysis (PSScriptAnalyzer) and Pester unit tests located in `src/Tests/Unit/`. Also generates code coverage reports; the build fails below 90% coverage (`$script:coverageThreshold` in `src/PSReddit.build.ps1`).

Unit tests mock `Invoke-RestMethod`, so they never call Reddit. Tests for a public function live in `src/Tests/Unit/Public/<Function>.Tests.ps1`, and tests for a private helper in `src/Tests/Unit/Private/`, using `InModuleScope`.

Before the tests run, a `DiscoveryCheck` task fails the build if `-Skip`, `-ForEach` or `-TestCases` reads a `$script:` variable. Pester expands those parameters at discovery, before `BeforeAll` runs, so such a test silently skips or runs zero cases. Set the value in `BeforeDiscovery` instead.

PSScriptAnalyzer settings live in one file, `.github/linters/.powershell-psscriptanalyzer.psd1`, shared by the build, super-linter and Visual Studio Code.

```powershell
Invoke-Build TestLocal
```

_Or, to run only the Pester unit tests without analysis:_

```powershell
Invoke-Build Test
```

Test results (NUnit XML) and code coverage reports (JaCoCo XML) are saved in `src/Artifacts/`.

### Run Integration Tests

Runs Pester integration tests located in `src/Tests/Integration/`. These tests interact with the live Reddit API and require the `REDDIT_CLIENT_ID` and `REDDIT_CLIENT_SECRET` environment variables to be set. Without those credentials, Pester reports every integration test as skipped. With credentials set, the module also requires `REDDIT_APP_USERNAME` before sending requests.

```powershell
Invoke-Build IntegrationTest
```

### Code Coverage (for Visual Studio Code)

To generate a `cov.xml` file at the project root compatible with the "Coverage Gutters" Visual Studio Code extension:

```powershell
Invoke-Build DevCC
```

## Documentation

### Generate Help Files

To regenerate the Markdown documentation and external help XML file (used by `Get-Help`):

```powershell
Invoke-Build HelpLocal
```

This runs the `Clean`, `ImportModuleManifest`, and `CreateHelpStart` tasks, including Markdown and external help generation. The generated Markdown files are placed in `src/Artifacts/docs/` and the XML help file in `src/Artifacts/en-US/`.

### Preview Documentation Site

This project uses Zensical with the Material theme. To preview the documentation site locally:

1. Ensure you have Python and pip installed.
2. Install Zensical:

   ```bash
   pip install -r docs/requirements.txt
   ```

3. Navigate to the `docs/` directory:

   ```bash
   cd docs
   ```

4. Run the Zensical development server:

   ```bash
   npm start
   # or directly: zensical serve
   ```

5. Open your browser to `http://localhost:8000`.

### Build Documentation Site

To build the static documentation site:

```bash
cd docs
npm run build
# or directly: zensical build
```

The built site will be in the `docs/site/` directory.

## Cleaning

To remove the `src/Artifacts` and `src/Archive` directories:

```powershell
Invoke-Build Clean
```
