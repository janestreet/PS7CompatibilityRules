Describe 'AvoidDeprecatedTypes with New-Object' {
    BeforeAll {
        Import-Module PSScriptAnalyzer -ErrorAction Stop
        Import-Module (Join-Path $PSScriptRoot '../AvoidDeprecatedTypes.psm1') -Force
    }

    It 'reports a deprecated type with positional, named and attached arguments' {
        foreach ($source in @(
            'New-Object Net.WebClient'
            'New-Object -TypeName System.Net.WebClient'
            'New-Object -TypeName:Net.WebClient'
            'Microsoft.PowerShell.Utility\New-Object Net.WebClient'
        )) {
            $records = @(AvoidDeprecatedTypes -ScriptBlockAst ([scriptblock]::Create($source).Ast))
            if ($records.Count -ne 1 -or $records[0].RuleSuppressionID -notmatch '^(System\.)?Net\.WebClient$') {
                throw "Expected a WebClient diagnostic for $source"
            }
        }
    }

    It 'ignores constructor arguments, COM names and nonliteral type names' {
        foreach ($source in @(
            'New-Object System.Text.StringBuilder "System.Net.WebClient"'
            'New-Object -ArgumentList "Net.WebClient" -TypeName System.Text.StringBuilder'
            'New-Object -ComObject Net.WebClient'
            'New-Object $type -ArgumentList "Net.WebClient"'
        )) {
            $records = @(AvoidDeprecatedTypes -ScriptBlockAst ([scriptblock]::Create($source).Ast))
            if ($records.Count -ne 0) {
                throw "Unexpected diagnostic for $source"
            }
        }
    }
}
