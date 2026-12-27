# GitHub Workflows

GitHub Actions tests PSReddit, deploys the documentation and publishes the module.

## Testing

- **PSReddit - Test** runs `BuildNoIntegration` on Ubuntu, Windows and macOS for every pull request and push to `main`, including documentation and workflow changes. It checks formatting, runs PSScriptAnalyzer and unit tests with a 90% coverage floor, generates help, verifies the built module's exports and creates an archive. It needs no Reddit credentials.
- **PSReddit - Integration** runs the live Pester suite on the same three platforms, and only when started by hand. Reddit answers GitHub's hosted runners with an HTML 403 page on every listing call, so the live suite gates nothing. Run it from your own machine before a release (see Development).
- Manual runs in GitHub Actions require the repository secrets `REDDIT_CLIENT_ID` and `REDDIT_CLIENT_SECRET`. Set the repository variable `REDDIT_APP_USERNAME` to the Reddit app contact without the `/u/` prefix. Missing configuration, skipped tests and empty suites fail the job.
- **Lint** (`.github/workflows/lint.yml`): runs super-linter, including PSScriptAnalyzer with `.github/linters/.powershell-psscriptanalyzer.psd1`.

## Documentation Deployment

- **Docs** (`.github/workflows/docs.yml`): builds the Zensical site on pull requests that touch `docs/`, and publishes it to GitHub Pages on push to `main`.

## Module Publishing

**PSReddit - Publish Module** starts only when a release is published. It waits for the offline build to pass on the release tag before publishing to the PowerShell Gallery through the `psgallery` environment.
