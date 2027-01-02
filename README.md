# PSReddit

## Synopsis

A cross-platform PowerShell 7+ module for authenticating with Reddit and retrieving posts from subreddits.

## Description

This module provides cmdlets to authenticate with the Reddit API using OAuth 2.0 client credentials flow and fetch posts based on subreddit, sort order, and timeframe. It requires PowerShell 7+ and reads the client ID, secret and public Reddit contact username from environment variables.

## Why

<!-- Short reason you created the project -->

## Documentation

Full documentation is available at: [https://lukeevanstech.github.io/PSReddit/](https://lukeevanstech.github.io/PSReddit/)

## Features

- OAuth authentication (using environment variables for secrets)
- Retrieve posts by subreddit with `Get-RedditSubredditPost`
- Retrieve posts from specific users with `Get-RedditUserPost`
- Support for various sort types (Top, New, Hot, etc.) and timeframes (for Top/Controversial)
- Pester tests for integration testing
- Documentation site built with [Zensical](https://zensical.org)

## Getting Started

### Prerequisites

- PowerShell 7+
- An [approved Reddit app](https://support.reddithelp.com/hc/en-us/articles/42728983564564-Responsible-Builder-Policy) with these environment variables:
  - `REDDIT_CLIENT_ID`
  - `REDDIT_CLIENT_SECRET`
  - `REDDIT_APP_USERNAME` — the public Reddit username of the app contact, without `/u/`. OAuth and listing requests include it in the [User-Agent](https://support.reddithelp.com/hc/en-us/articles/16160319875092-Reddit-Data-API-Wiki).

### Installation

```powershell
# Import the module locally from the source directory
Import-Module ./src/PSReddit/PSReddit.psd1 -Force
```

### Quick start (Usage Example)

```powershell
# Set environment variables (replace with your actual credentials)
$env:REDDIT_CLIENT_ID = 'your-client-id'
$env:REDDIT_CLIENT_SECRET = 'your-client-secret'
$env:REDDIT_APP_USERNAME = 'your-reddit-username'

# Get an OAuth token
$token = Get-RedditOAuthToken

# Get the top 5 posts from the 'powershell' subreddit from the last day
$posts = Get-RedditSubredditPost -Subreddit 'powershell' -Sort Top -LastDay -Count 5

# Display post titles
$posts.title
```

## Docs

See the [guide](./docs/docs/index.md) for installation and usage, and the [development guide](./docs/docs/development.md) for working on the module. The same pages are on the [documentation site](https://lukeevanstech.github.io/PSReddit/).

## Running the tests

The unit tests need [Pester](https://pester.dev) 5 and PowerShell 7, and never contact Reddit:

```powershell
Invoke-Pester ./src/Tests/Unit
```

`src/Tests/Integration` calls the live API and skips itself unless `REDDIT_CLIENT_ID` and `REDDIT_CLIENT_SECRET` are set.

## Development

- Run lint and tests: `Invoke-Build -File ./src/PSReddit.build.ps1 TestLocal` (see the development guide in `docs/docs/development.md`)
- Style guide: PSScriptAnalyzer settings are in `.github/linters/.powershell-psscriptanalyzer.psd1`; formatting follows OTBS.
- Contributions welcome! Please follow standard fork & pull request workflow.

## Author

Luke Evans
