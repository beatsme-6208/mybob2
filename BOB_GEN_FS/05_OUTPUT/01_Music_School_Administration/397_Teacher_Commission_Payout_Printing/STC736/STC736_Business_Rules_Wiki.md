# Business Rules Wiki — STC736 Teacher Commission Payout Printing

**Module:** STC736  
**Menu Title:** Teacher Commission Payout Printing  
**Menu Number:** S397  
**Category:** Music School Administration — Teacher Payroll  
**Last Updated:** 2026-12-17  

---

## Table of Contents
1. [Overview](#overview)
2. [Access Control](#access-control)
3. [Screen Descriptions](#screen-descriptions)
4. [Business Rules](#business-rules)
5. [Validation Rules](#validation-rules)
6. [Integration Points](#integration-points)
7. [Error Messages](#error-messages)

---

## 1. Overview

STC736 provides a print prompt for generating the **Teacher Commission Payout Listing**. Users specify a Payroll Year/Month and a School/Store, the system validates that HR has completed the teacher payroll merge for the selected school, and then submits a background print job (STC737JQ).

---

## 2. Access Control

| Item | Detail |
|------|--------|
| Authority Program | SGM580 |
| Authority Parameters | Application `SCH`, Level `1` |
| Menu Option Check | MENU16 key `8228` |
| School-Level Authority | SGM527 validates the user is authorised for the selected school |

If the user does not have system-level authority, entry to the screen is denied. If the user does not have authority for the selected school, an "Not Authorised" error is shown on that field.

---

## 3. Screen Descriptions

### SCRN1 — Teacher Commission Payout Printing

**Screen Title:** `Teacher Commission Payout Printing`

| Field | Label | Description |
|-------|-------|-------------|
| Payroll Year/Month | YYYYMM | Six-digit payroll period (e.g., 202501) |
| School/Store | School | School code for which the listing is printed |

**Function Keys:**

| Key | Action |
|-----|--------|
| F1 | Return to menu |
| F2 | Search/lookup school (SGM526) |
| F7 | Accept — validate and submit print job |

---

## 4. Business Rules

### BR-STC736-001 — Payroll Year/Month Must Not Be Blank
The Payroll Year/Month field must be entered before the listing can be submitted.

### BR-STC736-002 — Payroll Year/Month Must Not Be a Future Month
The entered PYYMM must not be greater than the current processing month. Printing for a future payroll period is not permitted.

### BR-STC736-003 — Payroll Year/Month Must Be a Valid Format
The entered value must be a valid six-digit year-month in `YYYYMM` format (e.g., `202501`). Invalid numeric formats are rejected.

### BR-STC736-004 — School/Store Must Not Be Blank
The School/Store field is mandatory. The system does not permit submitting for "all schools" in one run; a specific school must be selected.

### BR-STC736-005 — Default School from User Profile
On entry, the School/Store field is pre-filled with the school code associated with the logged-in user's profile (from SCHUALL1).

### BR-STC736-006 — School Must Exist in School Table
The entered school code must exist in the school/store master table (TBLSTR). Non-existent school codes are rejected.

### BR-STC736-007 — User Must Be Authorised for the School
After confirming the school exists, SGM527 is called to verify that the logged-in user holds authority for the selected school. Unauthorised attempts are blocked.

### BR-STC736-008 — HR Must Have Completed Teacher Payroll Processing
Before the print job is accepted, the system scans STCLPRL1 (Teacher Payroll file) for a record matching the selected Payroll Year/Month and School with status `C` (Confirmed/Completed). If no such record is found, the submission is blocked with an appropriate error message indicating that HR has not yet processed teacher payroll for the period.

### BR-STC736-009 — Print Job Submitted as Background Job
Upon successful validation, the print program STC737 is submitted to batch as job **STC737JQ** with parameters: Payroll Year/Month, School/Store code, and Installation Number. A job-queue message is sent via MSGJOBQ to notify the user of submission.

---

## 5. Validation Rules

| Rule ID | Field | Condition | Error Code |
|---------|-------|-----------|------------|
| VAL-01 | PYYMM | Is a future month | Error 01 |
| VAL-02 | PYYMM | Invalid format | Error 02 |
| VAL-03 | PYYMM | Blank | Error 03 |
| VAL-04 | School | Blank | Error 04 |
| VAL-05 | School | Not authorised (SGM527) | Error 05 |
| VAL-06 | School | "All Authorised Schools" label shown | Error 06 |
| VAL-07 | School | Does not exist in TBLSTR | Error 07 |
| VAL-08 | STCLPRL1 | No confirmed payroll for school+PYYMM | Error 08 |

---

## 6. Integration Points

| Program / File | Role |
|----------------|------|
| SGM580 | Entry-point authority check (SCH, level 1) |
| MENU16 | Menu option key validation (8228) |
| SCHUALL1 | Retrieve default school for logged-in user |
| SGM526 | F2 school lookup (interactive search) |
| SGM527 | School-level authority check per record |
| TBLSTR | School/Store master — validates school existence |
| STCLPRL1 | Teacher payroll file — HR merge completion check (status 'C') |
| STC737JQ | Batch print job submitted upon acceptance |
| MSGJOBQ | Sends job-queue submission notification |

---

## 7. Error Messages

| Code | Field | Message |
|------|-------|---------|
| 01 | PYYMM | Future payroll month — cannot print |
| 02 | PYYMM | Invalid YYYYMM format |
| 03 | PYYMM | Payroll Year/Month cannot be blank |
| 04 | School | School/Store cannot be blank |
| 05 | School | Not authorised for this school |
| 06 | School | All Authorised Schools (informational label) |
| 07 | School | School/Store does not exist |
| 08 | School | Teacher payroll not processed by HR yet |
