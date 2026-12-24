Describe 'NoHtmlParsing property access' {
    BeforeAll {
        Import-Module PSScriptAnalyzer -ErrorAction Stop
        Import-Module (Join-Path $PSScriptRoot '../NoHtmlParsing.psm1') -Force
    }

    It 'ignores Forms on unrelated variables and expressions' {
        foreach ($source in @(
            '$item.Forms'
            '($items[0]).Forms'
            '($item | Select-Object -First 1).Forms'
        )) {
            $records = @(NoHtmlParsing -ScriptBlockAst ([scriptblock]::Create($source).Ast) -ErrorAction Stop)
            if ($records.Count -ne 0) {
                throw "Unexpected diagnostic for $source"
            }
        }
    }

    It 'still reports Forms on a web response after unrelated property access' {
        $source = '$item.Forms; (Invoke-WebRequest -UseBasicParsing https://example.org).Forms'
        $records = @(NoHtmlParsing -ScriptBlockAst ([scriptblock]::Create($source).Ast) -ErrorAction Stop)
        if ($records.Count -ne 1 -or $records[0].Extent.Text -notlike '(Invoke-WebRequest*).Forms') {
            throw "Expected a diagnostic on the web response for $source"
        }
    }
}
