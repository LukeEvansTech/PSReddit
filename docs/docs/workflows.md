# GitHub Workflows

GitHub Actions tests PSReddit, deploys the documentation and publishes the module.

## Testing

- **PSReddit - Test** runs `BuildNoIntegration` on Ubuntu, Windows and macOS for every pull request and push to `main`, including documentation and workflow changes. It checks formatting, runs PSScriptAnalyzer and unit tests with a 90% coverage floor, generates help, verifies the built module's exports and creates an archive. It needs no Reddit credentials.
- **PSReddit - Integration** runs the live Pester suite on the same three platforms when a pull request or push to `main` changes `src/` or `actions_bootstrap.ps1`. It also runs daily at 06:23 UTC and before publishing a release. Fork pull requests run the offline build only. Their code gets live tests on merge to `main`.
- Live runs require the repository secrets `REDDIT_CLIENT_ID` and `REDDIT_CLIENT_SECRET`. Set the repository variable `REDDIT_APP_USERNAME` to the Reddit app contact without the `/u/` prefix. Missing configuration, skipped tests and empty suites fail the job.
- **Lint** (`.github/workflows/lint.yml`): runs super-linter, including PSScriptAnalyzer with `.github/linters/.powershell-psscriptanalyzer.psd1`.

## Documentation Deployment

- **Docs** (`.github/workflows/docs.yml`): builds the Zensical site on pull requests that touch `docs/`, and publishes it to GitHub Pages on push to `main`.

## Module Publishing

**PSReddit - Publish Module** starts only when a release is published. It waits for the live tests to pass on the release tag before publishing to the PowerShell Gallery through the `psgallery` environment.
