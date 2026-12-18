# Business Rules Wiki — Student Detail Payment Listing (STC548)

**Module:** Student Detail Payment Listing  
**Program Group:** STC548CL → STC548 → SBMJOB (STC540JQ or STC703JQ)  
**Menu Reference:** S No 377 — Group 20, Teacher Payroll & Adjustments  
**Business Area:** School Payroll Administration — Student Payment Reports  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module provides a print prompt screen for submitting the Student Detail Payment Listing as a background batch job. Users enter a payroll year/month (YYYYMM) and optionally a school/store code. On acceptance, the CL controller determines the correct batch job queue from the MENU16 options table, then submits either STC540JQ (all schools) or STC703JQ (by school) as a background batch job. A message is displayed confirming submission.

| Program | Type | Purpose |
|---------|------|---------|
| STC548CL | CL Controller | Entry point; validates SCH user level 1 via SGM580; calls STC548 for screen input; retrieves job queue via MENU16; submits batch job |
| STC548 | RPG Screen | Print prompt — collects payroll YYYYMM, school/store, and additional feature flag |
| STC540JQ | Batch print | Generates student detail payment listing for all schools |
| STC703JQ | Batch print | Generates student detail payment listing for a specific school |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Payroll & Adjustments | S No 377 | STC548CL |

---

## 3. Business Rules

### BR-001 — Authority Check (SCH Level 1)
STC548CL calls SGM580 to verify the user is a valid School Administration ('SCH') user at minimum level 1.

### BR-002 — Payroll YYYYMM Must Be Entered
The payroll year/month field must not be blank/zero. Error: *"Payroll YYYYMM must not be blank !"*

### BR-003 — Payroll YYYYMM Must Be in Valid Format
The year/month must be a valid YYYYMM value (e.g. 202301). Error: *"Year/Month must be in YYYYMM format."*

### BR-004 — Payroll YYYYMM Must Not Be a Future Month
The entered YYYYMM must not be greater than the current year/month. Error: *"Payroll YYYYMM not allow for future month !"*

### BR-005 — School/Store Is Optional
If blank/zero, the report is generated for all authorised schools (STC540JQ is submitted). If a school code is entered, it must exist in the store/location reference and the user must be authorised to access that school. Error if not found: *"School/Store not exist, please check !"* Error if not authorised: *"You are not authorised to access this school."*

### BR-006 — Default School Is Pre-Populated
On entry, the system retrieves the user's default school assignment from the school user assignment file and pre-populates the school/store field.

### BR-007 — School Search (Cmd 02)
Pressing Cmd 02 opens SGM526 (authorised school search helper) to search for a school the user is authorised to access.

### BR-008 — Additional Feature (PDF/Email)
An optional additional feature flag ("X") is available on the screen. If the user's profile has an email address (checked via SGM670), the "X" option is active and can be used to request the report be delivered as a PDF via email attachment. Error if 'X' is entered but not a valid selection: *"Please select by 'X' only."*

### BR-009 — Batch Job Submission
After the screen is accepted (Cmd 07), the CL controller:
1. Retrieves the target job queue from the MENU16 options table (option 8228).
2. Submits STC540JQ (if no school code) or STC703JQ (if school code specified) to the retrieved job queue.
3. Calls MSGJOBQ to display a job submission confirmation message.

---

## 4. Screen Description

### Screen STC548 — Student Payment Listing Printing
*(green-screen title: 'Student Payment Listing Printing')*

| Field | Type | Description |
|-------|------|-------------|
| Payroll YYYYMM | Input | 6-digit year/month (e.g. 202301); mandatory; not future |
| School/Store | Input | 3-digit store code; blank = all schools |
| School Name | Display | Resolved from store/location reference |
| Additional Feature | Input | 'X' to request PDF/email delivery (if user has email) |

**Commands:** Cmd 01 = Return, Cmd 02 = Search Authorised School, Cmd 07 = Accept Print

---

## 5. Process Flow

1. User accesses Student Detail Payment Listing from the menu.
2. SGM580 verifies SCH user level 1.
3. STC548 is called; default school pre-populated.
4. User enters payroll YYYYMM, optionally changes school, optionally sets PDF flag.
5. User presses Cmd 07.
6. System validates YYYYMM, school code, and additional feature flag.
7. STC548CL retrieves job queue (MENU16 option 8228).
8. If no school code: submits STC540JQ for all schools.
9. If school code: submits STC703JQ for the specified school.
10. MSGJOBQ displays job submission confirmation.
11. Module exits.

---

## 6. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | SCH user level 1 | Module exits |
| Payroll YYYYMM not blank | YYYYMM field | Error shown |
| YYYYMM format valid | Date format check | Error shown |
| YYYYMM not future | Date vs current | Error shown |
| School exists | Store reference | Error shown |
| User authorised for school | SGM527 auth check | Error shown |
| Additional feature value | Blank or 'X' only | Error shown |

---

## 7. Error Messages

| Message | When Shown |
|---------|-----------|
| Payroll YYYYMM not allow for future month ! | YYYYMM is in the future |
| Year/Month must be in YYYYMM format. | Invalid YYYYMM format |
| Payroll YYYYMM must not be blank ! | YYYYMM is zero/blank |
| Please select by 'X' only. | Additional feature field has an invalid value |
| You are not authorised to access this school. | User not authorised for the entered school |
| All Authorised Schools | Displayed when school is blank (informational) |
| School/Store not exist, please check ! | Store code not found in reference |

---

## 8. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| SGM580 | Authority check — SCH, level 1 |
| SGM526 | Authorised school search helper (Cmd 02) |
| SGM527 | School authority validation for a specific user/school |
| SGM670 | Email address check for PDF/email feature |
| SGM525 | Date format validation utility |
| DAT506 | Date range validation utility |
| DAT507 / DAT508 | Date conversion utilities |
| MENU16 | Retrieves job queue name (option 8228) |
| MSGJOBQ | Displays batch job submission confirmation message |
| STC540JQ | Batch print — all schools student detail payment listing |
| STC703JQ | Batch print — single school student detail payment listing |
| Store/Location Reference (TBLSTR) | Validates school code and provides school name |
| School User Assignment (SCHUALL1) | Provides user's default school assignment |
| Menu Control | School/centre code and screen heading |

---

## 9. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Batch job routing | The job queue used for submission is controlled by MENU16 option 8228. If this option is misconfigured, batch jobs will be submitted to the wrong queue. |
| PDF/email feature dependency | The additional feature (PDF/email) is only available if the user has an email address in their profile. If the email infrastructure is not configured, this feature will not work even if the flag is set. |
| Future-month restriction | The system prevents reporting for future months. Business should confirm whether this is always the correct behaviour. |
| All-schools access | Leaving the school code blank submits a report for all schools (STC540JQ). Business should confirm whether all SCH level 1 users should have this capability. |

---

## 10. Considerations for Modernisation

1. Surface this as a scheduled or on-demand report from a modern web interface.
2. Eliminate the dependency on a manually configured job queue option (MENU16 8228).
3. Provide real-time report delivery via PDF/email as standard, without requiring the additional feature flag.
4. Add date-range filtering to allow period reporting beyond a single YYYYMM.

---

*End of Business Rules Wiki — STC548 Student Detail Payment Listing*
