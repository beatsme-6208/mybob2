# Business Rules Wiki — STC871 Merge Fixed Pay Incentive To Adj

**Module:** STC871  
**Menu Title:** Merge Fixed Pay Incentive To Adj  
**Menu Number:** S400  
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

STC871 is an interactive programme that merges **fixed-pay teacher incentive records** into a payroll adjustment batch. The user specifies an Adjustment Batch Number and an Incentive Item Month; the system validates both against the current payroll period and the target batch, then calls STC872 to perform the actual merge. All processing is interactive — no background job is submitted.

The active payroll period (PYYMM) is determined automatically from the system SGMTRD record (PDAY field), not entered by the user.

---

## 2. Access Control

| Item | Detail |
|------|--------|
| Authority Program | SGM580 |
| Authority Parameters | Application `SCH`, Level `1` |

If the user does not hold system-level authority, entry to the screen is denied. Additionally, school-level authority for the batch's school is validated via SGM527 during batch validation.

---

## 3. Screen Descriptions

### SCRN1 — Merge Incentive to Pay Adjustment

**Screen Title:** `Merge Tchr Incentive To Pay Adjustment`

| Field | Label | Description |
|-------|-------|-------------|
| Adjustment Batch # | PBTH# | Adjustment batch number to merge incentives into |
| Incentive Item Month | ITMYM | Six-digit incentive month in YYYYMM format |

**Function Keys:**

| Key | Action |
|-----|--------|
| F1 | Return to menu |
| F3 | Search for Adjustment Batch # (STC544) |
| F7 | Accept — validate and perform merge |
| F9 | Create New Adjustment Batch (STC543, type `4`) |

### SCRN2 — New Batch Created Pop-up

After creating a new batch via F9 (STC543), a pop-up screen (SCRN2) is displayed showing the newly created batch number for reference. The user acknowledges and returns to SCRN1 with the new batch number populated.

---

## 4. Business Rules

### BR-STC871-001 — Payroll Period Determined from SGMTRD
On entry, STC871 reads the SGMTRD master record to retrieve the **PDAY** (Payroll Day). The current PYYMM is calculated from this date. If SGMTRD is not found, Error 05 is raised at startup and processing cannot continue.

### BR-STC871-002 — Adjustment Batch Number Must Not Be Blank
The PBTH# field is mandatory. The system cannot perform the merge without a target batch number.

### BR-STC871-003 — Batch Must Exist in STCPRH
The entered batch number must exist in the STCPRH (Payroll Header) table.

### BR-STC871-004 — Batch Must Have Status 'N' (New)
Only batches with status `N` (New) can be used as the merge target. Batches with any other status are rejected.

### BR-STC871-005 — Batch Must Be of Type '4' (Incentive Adjustment)
The target batch must be of type `4`, which designates it as an incentive adjustment batch. Batches of other types are rejected with an appropriate error.

### BR-STC871-006 — Batch Must Match Current Payroll Period
The PYYMM recorded on the target batch in STCPRH must match the current active payroll period (derived from SGMTRD PDAY). Batches belonging to a different payroll period are rejected.

### BR-STC871-007 — User Must Be Authorised for the Batch's School
SGM527 is called to verify that the logged-in user holds authority for the school associated with the batch. Unauthorised access is blocked.

### BR-STC871-008 — Incentive Item Month Must Not Be Blank
The ITMYM (Incentive Item Month) field is mandatory.

### BR-STC871-009 — Incentive Item Month Must Be a Valid YYYYMM
The entered ITMYM must be a valid six-digit year-month format.

### BR-STC871-010 — F3 Search for Existing Batch
Pressing F3 opens STC544 to search for an existing adjustment batch. The selected batch number is returned to SCRN1.

### BR-STC871-011 — F9 Create New Adjustment Batch
Pressing F9 calls STC543 to create a new adjustment batch of type `4`. The newly created batch number is displayed in a pop-up (SCRN2) and then populated in the PBTH# field on SCRN1.

### BR-STC871-012 — Merge Executed via STC872
On successful validation (F7 / Cmd07), STC871 calls STC872 with parameters: Installation Number (INNUMB), current PYYMM, Incentive Item Month (ITMYM), and Batch Number (PBTH#). STC872 performs the actual merge of incentive records into the adjustment batch.

---

## 5. Validation Rules

| Rule ID | Field | Condition | Error Code |
|---------|-------|-----------|------------|
| VAL-00 | SGMTRD | Not found on startup | Error 05 (startup) |
| VAL-01 | PBTH# | Blank | Error 01 |
| VAL-02 | PBTH# | Not found in STCPRH | Error 08 |
| VAL-03 | PBTH# | Status not 'N' | Error 02 |
| VAL-04 | PBTH# | School not authorised (SGM527) | Error 03 |
| VAL-05 | PBTH# | PYYMM does not match current period | Error 04 |
| VAL-06 | PBTH# | Type not '4' | Error 05 |
| VAL-07 | ITMYM | Blank | Error 06 |
| VAL-08 | ITMYM | Invalid YYYYMM format | Error 07 |

---

## 6. Integration Points

| Program / File | Role |
|----------------|------|
| SGM580 | Entry-point authority check (SCH, level 1) |
| MENUCTL | Menu control — session context |
| SGMTRD | System master — provides active payroll period (PDAY) |
| STCPRH | Payroll Header — batch existence, status, type, PYYMM, school |
| SGM527 | School-level authority check |
| STC544 | F3 batch search |
| STC543 | F9 create new adjustment batch (type '4') |
| STC872 | Performs the actual incentive-to-adjustment merge |
| DAT507 | Date utility |
| DAT508 | Date utility |
| SGM525 | Session parameter passing |
| DAT506 | Date utility |

---

## 7. Error Messages

| Code | Field / Context | Message |
|------|----------------|---------|
| 01 | PBTH# | Batch number cannot be blank |
| 02 | PBTH# | Batch is not a New adjustment batch |
| 03 | PBTH# | Not authorised for this school |
| 04 | PBTH# | Batch does not belong to the current payroll period |
| 05 | PBTH# / Startup | Not an incentive batch type / SGMTRD not found |
| 06 | ITMYM | Incentive Item Month cannot be blank |
| 07 | ITMYM | Incentive Item Month is not a valid YYYYMM |
| 08 | PBTH# | Batch number does not exist in STCPRH |
