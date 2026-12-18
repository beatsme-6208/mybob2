# User Stories — Student Detail Payment Listing (STC548)

**Module:** Student Detail Payment Listing  
**Program Group:** STC548CL → STC548 → SBMJOB  
**Menu Reference:** S No 377 | **Document Version:** 1.0 | **Generated:** December 2026

---

## How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Payroll & Adjustments | S No 377 | STC548CL |

---

## US-001 — Authority Check (SCH Level 1)
**As a** school administrator, **I want to** be validated before accessing the print prompt, **so that** only authorised staff can generate student payment listings.
**Priority:** P0 | SGM580 SCH/level 1 check; not authorised → exit.

## US-002 — Enter Payroll Period
**As a** school administrator, **I want to** enter the payroll year/month (YYYYMM) for the report, **so that** the report covers the correct payment period.
**Priority:** P0 | YYYYMM must be entered, in valid format, and not a future month. Errors shown for each failure.

## US-003 — Select School (Optional)
**As a** school administrator, **I want to** optionally enter a school code to limit the report to one school, **so that** I can generate a focused report without viewing all schools.
**Priority:** P1 | Blank = all schools; entered code must exist and user must be authorised for it. School name is displayed. Cmd 02 opens authorised school search.

## US-004 — Request PDF Email Delivery (Optional)
**As a** school administrator with an email address on file, **I want to** enter 'X' in the additional feature field to request the report be delivered as a PDF email attachment, **so that** I can receive the report digitally.
**Priority:** P2 | Only available if user has email address (SGM670 check). 'X' is the only valid value.

## US-005 — Submit Print Job
**As a** school administrator, **I want to** press Cmd 07 to submit the report as a background batch job, **so that** the payment listing is generated without tying up my terminal.
**Priority:** P0 | Cmd 07 validates all inputs; submits STC540JQ (all schools) or STC703JQ (by school) to the job queue; displays confirmation message.

---

## Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Job queue dependency | Determined by MENU16 option 8228 — misconfiguration causes wrong-queue submission. |
| PDF/email requires email infrastructure | Feature only works if user profile has an email address and email system is configured. |
| All-schools access | SCH level 1 users can submit all-schools reports. |

---

*End of User Stories — STC548 Student Detail Payment Listing*
