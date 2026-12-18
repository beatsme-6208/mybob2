# Business Rules Wiki — STC856 Teacher Payment Detail AF Merge

**Module:** STC856  
**Menu Title:** Teacher Payment Detail A/F Merge  
**Menu Number:** S399  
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

STC856 provides a minimal interactive print prompt for the **Teacher Payment Details (STCTCL) Listing**. Users specify a Payroll Year/Month and the system submits a background print job (STC562JQ) to produce the payment detail listing. This module has only one validation — the entered payroll period must not be a future month.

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

### SCRN1 — Print Teacher Payment Details

**Screen Title:** `Print Teacher Payment Details - STCTCL`

| Field | Label | Description |
|-------|-------|-------------|
| Payroll Year/Month | YYYYMM | Six-digit payroll period (e.g., 202501) |

**Function Keys:**

| Key | Action |
|-----|--------|
| F1 | Return to menu |
| F7 | Accept — validate and submit print job |

---

## 4. Business Rules

### BR-STC856-001 — Payroll Year/Month Must Not Be a Future Month
The only validation performed by this module is that the entered PYYMM must not be greater than the current processing month. Printing for a future payroll period is not permitted.

### BR-STC856-002 — No Blank or Format Check in RPG
Unlike other payroll print modules, STC856 does not validate for a blank PYYMM or invalid format within the RPG program. Only the future-month check is applied.

### BR-STC856-003 — Print Job Submitted as STC562JQ
Upon passing the future-month check, the system submits STC562JQ as a background batch job with the Payroll Year/Month as a character parameter. A job-queue notification is sent via MSGJOBQ.

---

## 5. Validation Rules

| Rule ID | Field | Condition | Error Code |
|---------|-------|-----------|------------|
| VAL-01 | PYYMM | Is a future month | Error 01 |

---

## 6. Integration Points

| Program / File | Role |
|----------------|------|
| SGM580 | Entry-point authority check (SCH, level 1) |
| MENU16 | Menu option key validation (8228) |
| STC562JQ | Batch print job submitted upon acceptance |
| MSGJOBQ | Sends job-queue submission notification |

---

## 7. Error Messages

| Code | Field | Message |
|------|-------|---------|
| 01 | PYYMM | Future payroll month — cannot print |
