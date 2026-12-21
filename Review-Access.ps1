$ErrorActionPreference = 'Stop'

$employees = Import-Csv (Join-Path $PSScriptRoot 'hr-roster.csv')
$accounts = Import-Csv (Join-Path $PSScriptRoot 'account-access.csv')
$policy = Import-Csv (Join-Path $PSScriptRoot 'access-policy.csv')

$findings = @(
    foreach ($account in $accounts) {
        $employee = $employees | Where-Object {
            $_.EmployeeID -eq $account.EmployeeID
        }

        if ($null -eq $employee) {
            [PSCustomObject]@{
                Name        = 'No matching HR record'
                Username    = $account.Username
                Department  = 'Unknown'
                ActualGroup = $account.Group
                Finding     = 'Account has no matching HR employee'
                NextStep    = 'Verify account owner, purpose, and HR data'
            }
            continue
        }

        $issues = @()

        if (
            $employee.EmploymentStatus -eq 'Terminated' -and
            $account.AccountEnabled -eq 'True'
        ) {
            $issues += @{
                Finding = 'Terminated employee account is still enabled'
                NextStep = 'Verify offboarding and escalate for disablement'
            }
        }

        if ($employee.EmploymentStatus -eq 'Active') {
            $allowedGroups = @(
                $policy |
                    Where-Object {
                        $_.Department -eq $employee.Department
                    } |
                    Select-Object -ExpandProperty AllowedGroup
            )

            if ($account.Group -notin $allowedGroups) {
                $issues += @{
                    Finding = 'Group not approved for current department'
                    NextStep = 'Review access with the department owner'
                }
            }
        }

        foreach ($issue in $issues) {
            [PSCustomObject]@{
                Name        = $employee.Name
                Username    = $account.Username
                Department  = $employee.Department
                ActualGroup = $account.Group
                Finding     = $issue.Finding
                NextStep    = $issue.NextStep
            }
        }
    }
)

$reportPath = Join-Path $PSScriptRoot 'access-review-findings.csv'

if ($findings.Count -gt 0) {
    $findings | Export-Csv -Path $reportPath -NoTypeInformation
    $findings | Format-Table Name, Username, Finding -AutoSize
}
else {
    '"Name","Username","Department","ActualGroup","Finding","NextStep"' |
        Set-Content -Path $reportPath
}

Write-Host "Review complete: $($findings.Count) finding(s)."
Write-Host "Report saved to: $reportPath"

