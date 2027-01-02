# Reddit's Data API requires colon separators, which PowerShell's default
# User-Agent parser rejects. Both callers send this fixed format literally.
function Get-RedditUserAgent {
    [CmdletBinding()]
    [OutputType([string])]
    param ()

    $contact = $env:REDDIT_APP_USERNAME
    if (-not $contact -or $contact -cnotmatch '\A[A-Za-z0-9_-]+\z') {
        throw 'Set REDDIT_APP_USERNAME to the Reddit app contact username without the /u/ prefix.'
    }
    $version = $MyInvocation.MyCommand.Module.Version
    "powershell:com.github.lukeevanstech.psreddit:v$version (by /u/$contact)"
}
