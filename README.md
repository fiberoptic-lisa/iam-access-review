# iam-access-review
PowerShell lab for reviewing employee access against HR records and department policies

# Identity & Access Review Automation

A PowerShell personal lab that compares fictional employee records, account data, and department access policies to identify potential access issues.

## What it checks

- Terminated employees whose accounts remain enabled.
- Active employees with group memberships outside their department's approved access.
- Accounts without a matching employee ID in the HR roster.

Each finding includes a recommended next step for human review.

## Tools and environment

- PowerShell 7
- Built and demonstrated on macOS with Apple Silicon
- CSV files for input data and reporting

## How it works

The script matches accounts to HR records using EmployeeID, checks employment status and group membership, and exports findings to access-review-findings.csv.

It reports issues without modifying the input files or changing live accounts.

## Files

| File | Purpose |
|---|---|
| Review-Access.ps1 | Runs the access review |
| hr-roster.csv | Fictional employee records |
| account-access.csv | Fictional account status and group memberships |
| access-policy.csv | Approved groups by department |
| access-review-findings.csv | Results from the latest review |
| baseline-findings.csv | Saved findings before the initial corrections |
| pandapple-before-findings.csv | Saved unmatched-account finding, if included |

## Run the project

Install PowerShell 7, download the repository, and open PowerShell in the project folder.

```powershell
./Review-Access.ps1
```

The script displays findings and writes access-review-findings.csv. Each run replaces the previous results file.

## Demonstrated scenarios

| Scenario | Finding | Simulated correction |
|---|---|---|
| Hello Kitty was terminated but her account remained enabled | Enabled account for a terminated employee | Changed the sample account status to disabled |
| Usahana worked in Marketing but had Finance-Read membership | Department-access mismatch | Changed the sample group to Marketing-Read |
| Pandapple had an account without a matching HR record | Unmatched employee ID | Demonstrated the missing-record investigation scenario |

The initial Hello Kitty and Usahana review produced two findings. After correcting their sample records, rerunning the review produced zero findings. The unmatched-account check separately detected Pandapple.

The results you see depend on the current sample data. Saved reports document earlier scenarios.

## Limitations

- This is a guided learning project using synthetic data.
- It does not connect to Active Directory, Microsoft Entra ID, or a production environment.
- Findings require investigation; they do not prove unauthorized activity.
- The lab assumes unique employee IDs in the HR roster and one group membership per account row.
- Zero findings means the data passed the three implemented checks, not that all security risks have been ruled out.

## Author

Lisa Brady
