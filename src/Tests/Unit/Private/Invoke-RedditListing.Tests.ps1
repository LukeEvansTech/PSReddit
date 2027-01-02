BeforeAll {
    $manifest = [System.IO.Path]::Combine($PSScriptRoot, '..', '..', '..', 'PSReddit', 'PSReddit.psd1')
    Get-Module -Name 'PSReddit' -ErrorAction SilentlyContinue | Remove-Module -Force
    Import-Module $manifest -Force

    # Calls the private function with fixed arguments plus any extra ones.
    function Get-Listing {
        param ([hashtable]$Option = @{})
        $arguments = @{
            Path  = 'r/powershell/search'
            Query = [ordered]@{ q = "a&b=c d#$([char]0xE9)"; limit = 5 }
            Token = 'token-1'
            Kind  = 'subreddit'
            Name  = 'powershell'
        } + $Option
        # GitHub's shell sets Stop globally, which would throw before 2>&1 sees the error.
        if (-not $arguments.ErrorAction) { $arguments.ErrorAction = 'Continue' }
        InModuleScope PSReddit -Parameters @{ Arguments = $arguments } { Invoke-RedditListing @Arguments }
    }
}

Describe 'Invoke-RedditListing' -Tag Unit {
    BeforeEach {
        $savedContact = $env:REDDIT_APP_USERNAME
        $env:REDDIT_APP_USERNAME = 'test_contact-42'
    }
    AfterEach {
        $env:REDDIT_APP_USERNAME = $savedContact
    }

    It 'escapes query values, so they cannot add parameters, and keeps their order' {
        Mock Invoke-RestMethod -ModuleName PSReddit { @{ data = @{ children = @(@{ data = @{ id = 'p1' } }) } } }

        $null = Get-Listing

        Should -Invoke Invoke-RestMethod -ModuleName PSReddit -Times 1 -Exactly -ParameterFilter {
            $Uri.AbsoluteUri -ceq 'https://oauth.reddit.com/r/powershell/search?q=a%26b%3Dc%20d%23%C3%A9&limit=5' -and
            $Headers.Authorization -ceq 'bearer token-1' -and
            $SkipHeaderValidation -and
            $Headers['User-Agent'] -cmatch '^powershell:com\.github\.lukeevanstech\.psreddit:v\d+\.\d+\.\d+ \(by /u/test_contact-42\)$'
        }
    }

    It 'reports a missing contact without sending a listing request' {
        Mock Invoke-RestMethod -ModuleName PSReddit { throw 'should not be called' }
        $env:REDDIT_APP_USERNAME = ''
        $problem = Get-Listing 2>&1

        "$problem" | Should -Match 'Failed to retrieve posts.*REDDIT_APP_USERNAME'
        Should -Invoke Invoke-RestMethod -ModuleName PSReddit -Times 0 -Exactly
    }

    It 'rejects a token with a line break before sending any headers' {
        Mock Invoke-RestMethod -ModuleName PSReddit { throw 'should not be called' }

        $problem = InModuleScope PSReddit {
            Invoke-RedditListing -Path 'r/test/new' -Query ([ordered]@{ limit = 1 }) -Token "token`r`nextra" -Kind 'subreddit' -Name 'test' -ErrorAction Continue 2>&1
        }

        "$problem" | Should -Be 'Invalid bearer token.'
        Should -Invoke Invoke-RestMethod -ModuleName PSReddit -Times 0 -Exactly
    }

    It 'returns one object for each post, in order' {
        Mock Invoke-RestMethod -ModuleName PSReddit {
            '{"data": {"children": [{"data": {"id": "p1"}}, {"data": {"id": "p2"}}]}}' | ConvertFrom-Json
        }

        (Get-Listing).id | Should -Be @('p1', 'p2')
    }

    It 'writes an error that a caller can carry on from when the answer is <Case>' -ForEach @(
        @{ Case = 'an empty listing'; Answer = '{"data": {"children": []}}' }
        @{ Case = 'not a listing'; Answer = '{"message": "ok"}' }
        @{ Case = 'null'; Answer = 'null' }
    ) {
        Mock Invoke-RestMethod -ModuleName PSReddit { $Answer | ConvertFrom-Json }

        $result = @(Get-Listing 2>&1)

        $result.Count | Should -Be 1
        $result[0] | Should -BeOfType [System.Management.Automation.ErrorRecord]
        "$result" | Should -Be 'No posts found or invalid subreddit: powershell'
    }

    Context 'When Reddit refuses the request' {
        BeforeAll {
            Mock Invoke-RestMethod -ModuleName PSReddit {
                $response = [System.Net.Http.HttpResponseMessage]::new([System.Net.HttpStatusCode]::ServiceUnavailable)
                $exception = [Microsoft.PowerShell.Commands.HttpResponseException]::new('Service busy', $response)
                $record = [System.Management.Automation.ErrorRecord]::new($exception, 'Http', 'InvalidOperation', $null)
                $record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('try later')
                throw $record
            }
        }

        It 'names the target and the reason' {
            $problem = Get-Listing 2>&1

            "$problem" | Should -Match "Failed to retrieve posts for subreddit 'powershell': "
        }

        It 'shows the status and body with -DebugApi, but never the token' {
            $text = Get-Listing @{ DebugApi = $true; Verbose = $true; ErrorAction = 'SilentlyContinue' } 4>&1 | Out-String

            $text | Should -Match 'Status: 503 ServiceUnavailable'
            $text | Should -Match 'Body: try later'
            $text | Should -Not -Match 'token-1'
        }
    }
}
