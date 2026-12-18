# Business Rules Wiki — STC583 Teacher Adjustment Confirm/Unconfirm Listing

**Module:** STC583  
**Menu Title:** Teacher Adj Conf/Unconf Listing  
**Menu Number:** S398  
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

STC583 provides a minimal print prompt for generating the **Teacher Adjustment Confirm/Unconfirm Listing**. Users specify a Payroll Year/Month and a printing status (Confirm or Unconfirm), and the system submits a background print job (STC584 as job STC540).

---

## 2. Access Control

| Item | Detail |
|------|--------|
| Authority Program | SGM580 |
| Authority Parameters | Application `SCH`, Level `1` |
| Menu Option Check | MENU16 key `8228` |

If the user does not hold system-level authority, entry to the screen is denied.

---

## 3. Screen Descriptions

### SCRN1 — Teacher Adjustment Confirm/Unconfirm Listing

**Screen Title:** `Teacher Adjustment Confirm/Unconfirm Rp`

| Field | Label | Description |
|-------|-------|-------------|
| Payroll Year/Month | YYYYMM | Six-digit payroll period (e.g., 202501) |
| Printing For | STS | Status filter: `C` = Confirm, `U` = Unconfirm |

**Function Keys:**

| Key | Action |
|-----|--------|
| F1 | Return to menu |
| F7 | Accept — validate and submit print job |

---

## 4. Business Rules

### BR-STC583-001 — Payroll Year/Month Must Not Be a Future Month
The entered PYYMM must not be greater than the current processing month. Printing for a future payroll period is not permitted.

### BR-STC583-002 — Payroll Year/Month Must Not Be Blank
The Payroll Year/Month field must be entered before the listing can be submitted.

### BR-STC583-003 — Payroll Year/Month Must Be a Valid Format
The entered value must be a valid six-digit year-month in `YYYYMM` format. Invalid formats are rejected.

### BR-STC583-004 — Printing Status Must Not Be Blank
The Printing For (STS) field is mandatory. The user must specify whether they want the Confirmed or Unconfirmed adjustment listing.

### BR-STC583-005 — Printing Status Must Be C or U
The STS field only accepts two values:
- `C` — Confirm
- `U` — Unconfirm

Any other value is rejected.

### BR-STC583-006 — Print Job Submitted as Background Job STC540
Upon successful validation, STC584 is submitted to batch as job **STC540** with parameters: Payroll Year/Month (character) and STS. A job-queue message is sent via MSGJOBQ to notify the user.

---

## 5. Validation Rules

| Rule ID | Field | Condition | Error Code |
|---------|-------|-----------|------------|
| VAL-01 | PYYMM | Is a future month | Error 01 |
| VAL-02 | PYYMM | Invalid format | Error 02 |
| VAL-03 | PYYMM | Blank | Error 03 |
| VAL-04 | STS | Blank | Error 04 |
| VAL-05 | STS | Not 'C' or 'U' | Error 05 |

---

## 6. Integration Points

| Program / File | Role |
|----------------|------|
| SGM580 | Entry-point authority check (SCH, level 1) |
| MENU16 | Menu option key validation (8228) |
| STC584 | Print program submitted as batch job STC540 |
| MSGJOBQ | Sends job-queue submission notification |
| DAT507 | Date utility used by CL for date handling |
| DAT508 | Date utility used by CL |
| SGM525 | Used by CL for session parameter passing |
| DAT506 | Date utility used by CL |

---

## 7. Error Messages

| Code | Field | Message |
|------|-------|---------|
| 01 | PYYMM | Future payroll month — cannot print |
| 02 | PYYMM | Invalid YYYYMM format |
| 03 | PYYMM | Payroll Year/Month cannot be blank |
| 04 | STS | Printing For cannot be blank |
| 05 | STS | Must be C (Confirm) or U (Unconfirm) |
