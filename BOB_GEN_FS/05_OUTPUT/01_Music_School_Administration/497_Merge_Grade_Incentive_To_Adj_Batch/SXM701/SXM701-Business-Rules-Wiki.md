# Merge Grade Incentive To Adj Batch
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Merge Grade
Incentive To Adj Batch module (SXM701, module S497) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning migration
or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module merges the exam grade incentive records generated for an exam period into a
Teacher Adjustment payroll batch of transaction type '7' (Exam Grade Incentive). It can
create a new type-7 batch or reuse an existing NEW batch created by the same user, then
hands off to the merge program SXM702.

**Screen reference:** SCRN1 (Teacher Payroll Yr/Mth display, Payroll Batch Number input,
From Exam Period input; keys Cmd01/Cmd03/Cmd07/Cmd09) and SCRN2 (confirmation window after
batch creation) -- confirmed from local read of
01_SOURCE_FILE\SXM701_Merge_Grade_Incentive_To_Adj_Batch\SXM701FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

| Property | Value |
|---|---|
| Module Name | Merge Grade Incentive To Adj Batch |
| Primary Program | SXM701 |
| Controller | None (no CLP staged) |
| Screen File | SXM701FM |
| DDS Record Formats | SCRN1 (merge entry), SCRN2 (batch-created confirmation window) |
| Primary Database Files | STCPRH / STCPRHL1 (adjustment batch header), SXMGIDL2 (incentive detail list L2), SGMTRD (payroll processing day) |
| Reference Files | MENUCTL, MENUPRF, SCHUAL / SCHUALL1 |
| Business Area | Music School Administration -- Teacher Payroll / Exam Grade Incentive |

The module supports:

1. **Startup defaults**: the user's internal number (from MENUPRF), their default school
   (SCHUALL1), the current payment year/month (PYYMM, rolled forward once today has passed
   the payroll processing day from SGMTRD), and the "From Exam Period" (EYYMM) read from
   the incentive detail list (SXMGIDL2).
2. **Pre-selection**: on startup it searches the batch header list (STCPRHL1) for a NEW
   (status 'N') type '7' batch created by this user for the current payment month and, if
   found, pre-fills the batch number and raises indicator 11.
3. **Search Batch# (Cmd03)**: the shared batch search STC544.
4. **Create New Batch# (Cmd09)**: requires no pre-existing own NEW batch and an incentive
   record for the payment; creates a type-7 batch through STC543 and shows the confirmation
   window SCRN2.
5. **Accept (Cmd07)**: validates month, batch existence, NEW status, current period, type
   '7', and school access, then calls the merge program SXM702 with (payment month, exam
   period, batch number).

---

## 2. How to Access This Module

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. The program itself resolves the signed-in user's internal
number from the user-menu profile file and applies per-record school-access checks at
merge time (see section 9).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM701-User-Stories.md.

- **US-001:** Merge generated incentives into an adjustment batch
- **US-002:** Create a dedicated new batch for the merge
- **US-003:** Reuse a NEW batch I already created
- **US-004:** Find an existing batch through the shared search
- **US-005:** Be blocked with clear reasons when the batch cannot be used
- **US-006:** Return to the menu without merging

---

## 4. Business Rules

### BR-001: No Controller -- Menu-Level Authorisation Only

**Rule:** No CLP is staged for this module. The menu calls SXM701 directly; the program has
no SGM580-style gate of its own. It resolves the internal user number (INUSR#) by chaining
MENUPRF on the user profile (zero when the profile is not registered), and the default
school number (WTRNUM) from the user's school-access list (SCHUALL1 with access flag 'Y').

Source: SXM701.RPG lines 43-49 (MENUPRF chain, SCHUALL1 chain on KUAL1 with 'Y' flag).

---

### BR-002: Payment Month Is Derived From the Payroll Processing Day

**Rule:** The current payment year/month (PYYMM) starts as the system year/month and is
rolled forward by one month when today's day has reached or passed the school's Teacher
Payroll Processing Day (PDAY from SGMTRD), with the +88 arithmetic rollover for December.
A missing SGMTRD record for the current month blocks the module with "Payroll payment date
for current month not found." (ERR,4).

Source: SXM701.RPG lines 70-86 (SGMTRD chain, ERR,4 line 73, +88 rollover lines 81-85).

---

### BR-003: The From Exam Period Comes From the Incentive Detail List

**Rule:** "From Exam Period" (EYYMM) is read by chaining the incentive detail list
(SXMGIDL2) on the key value 0; on a hit the record's exam year/month (SGIEYM) becomes the
default. At merge time EYYMM must resolve to a non-zero value, otherwise "Exam grade
incentive record not found for payment." (ERR,7).

Source: SXM701.RPG lines 103-105 (startup chain), 145-152 (Cmd09 re-check, ERR,7 at
line 148).

---

### BR-004: A NEW Type-7 Batch Created by This User Is Pre-selected

**Rule:** On startup the program reads the batch header list (STCPRHL1) positioned on
(payment month PYYMM, school WTRNUM) and takes the first record whose amount field
(STPBAM) is zero, whose creator (STPCID) is this user, whose status (STPSTS) is 'N' (NEW),
and whose transaction type (STPTYP) is '7'. When found, its batch number pre-fills the
batch field and indicator 11 is raised.

Source: SXM701.RPG lines 88-101 (SETLL/READE loop; STPBAM=0 / STPCID=INUSR# / STPSTS='N' /
STPTYP='7' tests at lines 92-95; SETON 11 line 97).

---

### BR-005: Create New Batch Is Blocked When an Own NEW Batch Already Exists

**Rule:** Cmd09 first checks indicator 11: if a NEW type-7 batch created by this user was
already found at startup, creation is refused with "Payroll Batch# created by you and zero
amt exist." (ERR,9). Otherwise it re-checks the incentive record (ERR,7 on miss), resets
the batch number, and calls the batch-create program STC543 with ADJTYP='7' for the current
payment month. If STC543 does not return 'KG' (created), the attempt is reported as
"Payroll Batch# is creation is cancelled." (ERR,8); on success the confirmation window
SCRN2 shows the new batch number.

Source: SXM701.RPG lines 137-176 (indicator-11 gate line 139, ERR,9 line 140; ERR,7
line 148; CALL STC543 line 159 with ADJTYP='7' line 157; CMDKEY test line 169; SCRN2
window lines 174-176).

---

### BR-006: Accept Runs a Five-Part Batch Validation

**Rule:** On Cmd07 the program validates, in order: (1) the SGMTRD record for the current
month (ERR,4); (2) batch number not zero ("Payroll Batch# must not be BLANK.", ERR,1);
(3) batch exists in STCPRH (ERR,2 "Payroll Batch# is not EXIST, please check."); (4) batch
status is 'N' -- "Batch# is not 'NEW Adjustment Batch', access not allowed." (ERR,3); and
(5) the batch's payment month (STPMTH) equals the current window month (WYYMM) -- "Payroll
Batch selected is not for current Payroll period." (ERR,5). The batch's transaction type
must be '7' -- "Payroll Batch is NOT for Student leave relief payment." (ERR,6; the message
text names student leave relief but the code tests type '7', see Known Gaps).

Source: SXM701.RPG lines 181-219 (validations in order; ERR,1 line 190, ERR,2 line 196,
ERR,3 line 203, ERR,5 line 209, ERR,6 line 216).

---

### BR-007: School Access Is Checked Before the Merge

**Rule:** The user's school-access record (SCHUAL, keyed on user number + school number)
must exist; a miss reports the same ERR,8 text as a cancelled batch creation ("Payroll
Batch# is creation is cancelled.", ERR,8). Only then does the program call the merge
program SXM702 with the payment month (PYYMM), the exam period (EYYMM) and the batch
number (PBTH#).

Source: SXM701.RPG lines 221-246 (KEYSTR chain, ERR,8 line 227, CALL SXM702 line 242).

---

### BR-008: Search Batch# Uses the Shared Search Program

**Rule:** Cmd03 calls STC544 (Adjustment Batch Search) with the current batch number, the
system year/month, and the user's internal number; a non-zero returned batch number fills
the batch field.

Source: SXM701.RPG lines 122-134 (KC block, CALL STC544 line 126).

---

### BR-009: The Screen Warns That Void/Change Is Locked After Merge

**Rule:** The SCRN1 footer carries a standing warning: "VOID/CHANGE OF PAYMENT ADJUSTMENT -
IS NOT ALLOW AFTER MERGE". The staged program enforces this only indirectly -- after a
successful merge the batch is no longer status 'N' (the merge program's status handling is
Unable to determine from source code), so subsequent attempts fail the status check
BR-006(4).

Source: SXM701FM.DSPF lines 62-65 (warning text); SXM701.RPG lines 201-206 (status check).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Grade Incentive To Adj Batch] --> B[Direct call -- no CLP wrapper]
    B --> C[Startup: user number, default school, processing day]
    C --> D{Processing day record found?}
    D -- no --> E[Error: payment date not found] --> F[Return to menu]
    D -- yes --> G[Compute payment month, pre-select own NEW type-7 batch]
    G --> H[SCRN1: batch number and exam period entry]
    H --> I{User action}
    I -- Cmd01 Return --> F
    I -- Cmd03 Search --> J[STC544 search, fill batch number] --> H
    I -- Cmd09 Create New --> K{Own NEW batch already found?}
    K -- yes --> L[Error: batch created by you and zero amt exist] --> H
    K -- no --> M{Incentive record for payment?}
    M -- no --> N[Error: incentive record not found] --> H
    M -- yes --> O[STC543 creates type-7 batch] --> P{Created?}
    P -- no --> Q[Error: creation cancelled] --> H
    P -- yes --> R[SCRN2 window shows new batch number] --> H
    I -- Cmd07 Accept --> S{Month, batch exists, status NEW, current period, type 7, school access?}
    S -- no --> T[Error on screen] --> H
    S -- yes --> U[Call SXM702 merge with payment month, exam period, batch number] --> H
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (startup) | SGMTRD record | Processing day exists for current month | "Payroll payment date for current month not found." |
| V-002 | SCRN1 | Batch number | Not zero | "Payroll Batch# must not be BLANK." |
| V-003 | SCRN1 | STCPRH | Batch exists | "Payroll Batch# is not EXIST, please check." |
| V-004 | SCRN1 | STPSTS | Status = 'N' (NEW) | "Batch# is not 'NEW Adjustment Batch', access not allowed." |
| V-005 | SCRN1 | STPMTH vs WYYMM | Batch month = current window month | "Payroll Batch selected is not for current Payroll period." |
| V-006 | SCRN1 | STPTYP | Type = '7' (Exam Grade Incentive) | "Payroll Batch is NOT for Student leave relief payment." (text mismatch -- see Known Gaps) |
| V-007 | SCRN1 | SCHUAL | User has access to the batch's school | ERR,8 text shown |
| V-008 | Cmd09 | Indicator 11 | No pre-existing own NEW batch | "Payroll Batch# created by you and zero amt exist." |
| V-009 | Cmd09 | SXMGIDL2 | Incentive record for payment | "Exam grade incentive record not found for payment." |

---

## 7. Data Entities

### Adjustment Batch Header (STCPRH / STCPRHL1)

**Purpose:** Teacher Payroll Transaction Header -- one record per batch. STCPRHL1 is read
sequentially to pre-select a NEW type-7 batch; STCPRH is chained on the batch number for
the merge validations. Definitions staged in _SUBPROGRAMS (STCPRH.pf, STCPRHL1.lf).

### Exam Grade Incentive Detail List L2 (SXMGIDL2)

**Purpose:** Keyed on a period field (SGIPYM); the record keyed 0 carries the exam year/
month (SGIEYM) used as "From Exam Period". Definition not staged.

### Teacher Payroll Processing Day (SGMTRD)

**Purpose:** Supplies the payroll processing day (SGMPRD) that decides whether the payment
month rolls forward. Staged in _SUBPROGRAMS.

### Reference Files

- **MENUCTL:** screen text. Staged in _SUBPROGRAMS.
- **MENUPRF:** user profile -> internal user number. Staged in _SUBPROGRAMS.
- **SCHUAL / SCHUALL1:** user school access. Staged in _SUBPROGRAMS.
- **SXM701FM:** display file (staged in this folder).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 / DAT507 | System date / format conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| STC544 | Adjustment Batch Search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Create Adjustment Batch (Cmd09, ADJTYP='7') | Available (staged in _SUBPROGRAMS) |
| SXM702 | Merge incentives into the batch (Cmd07) | **Not found** -- not staged; internals Unable to determine from source code. |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUPRF | Read (CHAIN) | User -> internal number |
| SCHUALL1 | Read (CHAIN) | Default school ('Y' row) |
| SGMTRD | Read (CHAIN) | Payroll processing day |
| STCPRHL1 | Read (SETLL/READE) | Pre-select own NEW type-7 batch |
| SXMGIDL2 | Read (CHAIN) | From Exam Period (key 0 -> SGIEYM) |
| STCPRH | Read (CHAIN) | Merge validations |
| SCHUAL | Read (CHAIN) | School access check |
| MENUCTL | Read (CHAIN) | Screen text |

---

## 9. Security and Authorization

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. In-program controls: the internal user number gates the
pre-selection and the batch-creation creator stamp (STPCID), and the SCHUAL chain gates the
merge by school access. SXM702's own checks: Unable to determine from source code.

---

## 10. Error Messages

Compile-time ERR table (ERR,1-9, "ERR 1 15 60 ERROR MESSAGE"), shown in the red ERROR
field on SCRN1 (line 20) with indicator-21 highlight.

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Payroll Batch# must not be BLANK." | Batch number zero on Cmd07 |
| ERR,2 | "Payroll Batch# is not EXIST, please check." | Batch not in STCPRH |
| ERR,3 | "Batch# is not 'NEW Adjustment Batch', access not allowed." | Status <> 'N' |
| ERR,4 | "Payroll payment date for current month not found." | SGMTRD record missing |
| ERR,5 | "Payroll Batch selected is not for current Payroll period." | STPMTH <> WYYMM |
| ERR,6 | "Payroll Batch is NOT for Student leave relief payment." | STPTYP <> '7' (text mismatch -- see Known Gaps) |
| ERR,7 | "Exam grade incentive record not found for payment." | SXMGIDL2 chain misses on Cmd09 |
| ERR,8 | "Payroll Batch# is creation is cancelled." | STC543 returns non-'KG'; also reused for the SCHUAL miss |
| ERR,9 | "Payroll Batch# created by you and zero amt exist." | Cmd09 when an own NEW batch was pre-found |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SXM702 not staged | The actual merge -- which incentive records are picked, amounts written, and batch status changes -- is "Unable to determine from source code." | BR-007 |
| ERR,6 text mismatch | The type check tests STPTYP='7' (Teacher Exam Grade Incentive) but the message says "Student leave relief payment" -- copy-paste residue; users see a misleading text. | BR-006 |
| ERR,8 double duty | The same "creation is cancelled" text is used both for a cancelled STC543 and for a missing SCHUAL access row. | BR-007 |
| +88 month rollover | The December-to-January rollover uses arithmetic (+88) -- fragile for migration. | BR-002 |
| Indicator 21/22 overlap | One error path sets indicators 21 and 22 together (line 116 area of related programs); in this program ERR paths set 21 only. No hidden state machine. | -- |
| No CLP gate | Direct-call path means no SGM580 check; menu-level authority is the only entry control. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Obtain SXM702 source** -- the merge itself is undocumented without it.
2. **Fix the ERR,6 message text** to name the Exam Grade Incentive type.
3. **Split the ERR,8 message** into creation-cancelled vs no-school-access texts.
4. **Replace the +88 rollover** with native date arithmetic.
5. **Consider a CLP wrapper** to bring this module in line with SGM580-gated peers.

---

*End of SXM701 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM701_Merge_Grade_Incentive_To_Adj_Batch\SXM701FM.DSPF*
*Business rules traced to local staged source: SXM701.RPG plus staged references STCPRH.pf, STCPRHL1.lf, SGMTRD.pf, MENUPRF.pf, SCHUAL.pf, SCHUALL1.lf, MENUCTL.pf, STC543.rpg, STC544.rpg*
*Document standard: Business View v2 | December 2026*