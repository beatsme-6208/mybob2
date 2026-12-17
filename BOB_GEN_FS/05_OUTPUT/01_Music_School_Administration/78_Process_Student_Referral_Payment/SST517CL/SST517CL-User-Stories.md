# Process Student Referral Payment
## User Stories

**Module:** Process Student Referral Payment
**Primary Program:** SST517CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Processes and confirms student referral commission payouts |

---

## User Stories

### US-001: Authenticate and Determine Referral Processing Month
**As a** School Administrator, **I want to** log in securely and see the current referral processing month, **so that** I know which month's referrals will be paid.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Teacher payroll date for the current month must exist in SGMTRD; otherwise an error is shown.
- AC: If today's date is past the payroll cutoff day, the processing month shown is the next calendar month.
- AC: If today's date is on or before the payroll cutoff day, the processing month is the current month.

### US-002: Confirm Referral Payout and Print Report
**As a** School Administrator, **I want to** confirm the referral payout and print the report, **so that** HRD can enter the payout into the EASYPAY payroll system.
- AC: Cmd 07 calls SST518 with the user number and determined processing month.
- AC: SST518 prints the referral payout report.
- AC: After SST518 returns, the main screen is redisplayed.
- AC: Cmd 01 exits the program.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
