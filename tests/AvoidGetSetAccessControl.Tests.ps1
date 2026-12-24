Describe 'AvoidGetSetAccessControl method names' {
    BeforeAll {
        Import-Module PSScriptAnalyzer -ErrorAction Stop
        Import-Module (Join-Path $PSScriptRoot '../AvoidGetSetAccessControl.psm1') -Force
    }

    It 'ignores longer names and dynamic member expressions' {
        $source = '$item.ResetAccessControl(); $item.GetAccessControlList(); $item.$getAccessControl()'
        $records = @(AvoidGetSetAccessControl -ScriptBlockAst ([scriptblock]::Create($source).Ast))
        if ($records.Count -ne 0) {
            throw "Unexpected diagnostic for $source"
        }
    }

    It 'reports exact method names including quoted and mixed-case calls' {
        $source = '$item."GetAccessControl"(); $item.setAccessControl($acl)'
        $records = @(AvoidGetSetAccessControl -ScriptBlockAst ([scriptblock]::Create($source).Ast))
        if ($records.Count -ne 2 -or
            $records[0].RuleSuppressionID -cne 'GetAccessControl' -or
            $records[1].RuleSuppressionID -cne 'setAccessControl') {
            throw "Expected two literal method names for $source"
        }
    }
}
