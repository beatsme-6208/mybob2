# Merge Comm Pay Tchr Token To Adj
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Merge Comm
Pay Tchr Token To Adj module (STC888CL/STC888) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module merges Token Pay payment records for the current payroll period into a Teacher
Adjustment batch. It validates a NEW adjustment batch for the current period, locates the
teacher token payment records for the period, and on Accept calls the merge program STC889.

**Screen reference:** SCRN1 (Payroll Process Month output, Payroll Batch Number and Token
Process Month inputs; screen title 'Merge Tchr Token Payment To Adj B-') and SCRN2 (new
batch confirmation window) -- confirmed from local read of
01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888FM.DSPF.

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

The Merge Comm Pay Tchr Token To Adj module lets an authorised user merge Token Pay
("comm pay" teacher token) payment records into a Teacher Adjustment batch for the current
payroll period. The module:

1. Determines the current payroll process month (PYYMM): the current calendar month, or the
   next month when today's day has reached or passed the school's teacher payroll processing
   day (from the Teacher Payroll Processing Day file SGMTRD).
2. Lets the user pick a Payroll Batch Number (Cmd03 batch search, STC544) or create a NEW
   adjustment batch (Cmd09, STC543 with adjustment type '5').
3. Validates the chosen batch: it must exist, must have status 'N' (NEW), must belong to the
   current payroll period, must be of Token Pay type, and the user must have school access.
4. Locates the teacher token payment records for the process month in the token payment
   files (STCTPH/STCTPD); the payment record's school/year/month identify the merge target.
5. On Cmd07 (Accept) calls the merge program STC889 with the user number, process month,
   school/year/month, batch number, and the group/pay-type parameters ('YMS'/'C').

| Property | Value |
|---|---|
| Module Name | Merge Comm Pay Tchr Token To Adj |
| Primary Program | STC888 |
| Controller | STC888CL |
| Screen File | STC888FM |
| DDS Record Formats | SCRN1 (entry), SCRN2 (confirmation window) |
| Primary Database Files | STCPRH (adjustment batch header), STCPRD (adjustment detail), STCTPH (token payment header), STCTPD (token payment detail) |
| Reference Files | MENUPRF (menu user profile), SGMTRD (payroll processing day) |
| Parameters | GRP='YMS', PYT='C' (passed from STC888CL to the shared RPG) |
| Business Area | Music School Administration -- Teacher Payroll / Adjustment |

---

## 2. How to Access This Module

This module is accessed from the Teacher Payroll/Adjustment area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.
Access requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Merge Comm Pay Tchr Token To Adj |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program STC888) |
| 5 | If authorised, the merge screen (SCRN1) opens with the payroll process month pre-filled |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC888-User-Stories.md.

- **US-001:** Secure access to Merge Comm Pay Tchr Token To Adj
- **US-002:** See the correct payroll process month automatically
- **US-003:** Select an existing batch or create a new adjustment batch
- **US-004:** Merge token payments into the batch only when everything checks out
- **US-005:** Clear error guidance when the merge cannot proceed

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC888CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'STC888') before launching STC888
with the parameters GRP='YMS' and PYT='C'. If the check fails, the program ends silently.

Source: STC888CL.CLP lines 5-6 (&GRP VALUE('YMS'), &PYT VALUE('C')), lines 13-29 (RTVUSRPRF,
CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL STC888 PARM(&GRP &PYT)).

---

### BR-002: Payroll Process Month Is Derived From the Processing Day

**Rule:** The module computes the current payroll process month (PYYMM): it starts from the
current calendar year/month; when the current day-of-month is greater than or equal to the
school's Teacher Payroll Processing Day (PDAY from SGMTRD), the process month rolls over to
the next month (computed by adding 88 to YYYYMM and normalising). The computed month is
shown on SCRN1 and is the period against which the batch is validated.

**Business Impact:**
- If the Teacher Payroll Processing Day record is missing for the school: "Payroll process
  month not found." (ERR,9) and the module cannot proceed.

Source: STC888.RPG (SGMTRD chain for PDAY, ERR,9 when not found; CURYM default; DAY GE PDAY
then +88 month rollover).

---

### BR-003: Batch Selection via Search or New-Batch Creation

**Rule:** Cmd03 (SearchBatch#) opens the shared batch search (STC544) and keeps the picked
Payroll Batch Number. Cmd09 (CrtNewBatch#) calls the adjustment create program (STC543)
with adjustment type '5'; when STC543 reports success (CMDKEY='KG'), the confirmation window
SCRN2 is shown ("You have created Teacher Adjustment", the new Batch# is displayed, and
"Cmd 07 = to Continue" returns the user to SCRN1 with the new batch number filled in).

Source: STC888.RPG (KC block CALL 'STC544'; KI block MOVEL'5' ADJTYP, MOVEL'A' NEWFLG,
CALL 'STC543', CMDKEY/SCRN2 window). STC888FM.DSPF SCRN2 lines ("You have created Teacher
Adjustmen-", "Batch# :", "Cmd 07 = to Continue").

---

### BR-004: Payroll Batch Number Is Required

**Rule:** The Payroll Batch Number must not be blank.

**Business Impact:**
- Fail: "Payroll Batch# must not be BLANK !"

Source: STC888.RPG line 144 (PBTH# zero check -> ERR,1); message table line 325.

---

### BR-005: The Batch Must Exist and Be a NEW Adjustment Batch

**Rule:** The chosen Payroll Batch Number must exist in the adjustment batch header file
(STCPRH) and its status (STPSTS) must be 'N' (NEW). Any other status blocks the merge.

**Business Impact:**
- Batch not found: "Payroll Batch does not exist."
- Status not 'N': "Batch# is not 'NEW Adjustment Batch', access not allowed!"

Source: STC888.RPG CHKACC block (STCPRH chain not found -> ERR,8 line 284; STPSTS IFNE 'N'
-> ERR,2 line 290); message table lines 326, 332.

---

### BR-006: The Batch Must Belong to the Current Payroll Period

**Rule:** The batch header's payroll month (STPMTH) must equal the derived process month
(PYYMM). Otherwise the batch is not mergeable for this period.

**Business Impact:**
- Fail: "Payroll Batch selected is not for current Payroll Period."

Source: STC888.RPG (STPMTH IFNE PYYMM -> ERR,4 line 296); message table line 328.

---

### BR-007: The User Must Have School Access to the Batch

**Rule:** The shared school access check (SGM527) must confirm authority for the current
user against the batch's school.

**Business Impact:**
- Fail: "You have no authority to access the Payroll Batch !"

Source: STC888.RPG (CALL SGM527; flag not 'Y' -> ERR,3 line 310); message table line 327.

---

### BR-008: The Batch Must Be a Token Pay Batch

**Rule:** The batch header transaction type (STPTYP) must be '5' (Token Pay). For the YMS
group variant used here, the batch's payroll type/group are additionally checked against
the permitted YMS group values.

**Business Impact:**
- Fail: "Payroll Batch is NOT for Token Pay, Merge not allowed."

Source: STC888.RPG (STPTYP IFNE '5' -> ERR,5 line 315); message table line 329. The
WGRP/WPYT branching of the shared RPG (YMS group checks) is documented in the S408/S409
documents of this batch.

---

### BR-009: Token Payment Records Must Exist and Be Unprocessed

**Rule:** The Token Process Month (ITMYM) must not be blank and must be valid. The token
payment header (STCTPH) must exist for the school/year/month derived from the token payment
detail scan. In the token payment detail file (STCTPD), the module scans for records with
school number zero, sequence zero and a non-zero amount (the summary detail line); when
found, its school/year/month become the merge target (SYM/EYM) and the work status is set
to 'OK'.

**Business Impact:**
- Token Process Month blank: "Token Pay Process Month must not be blank."
- Token Process Month invalid: "Token Pay Process Month not valid."
- Token payment header missing: "Token payment record not found for the process month."
- No qualifying unprocessed detail line: "Token payment record processed, pls check."

Source: STC888.RPG (ITMYM checks ERR,6 line 153 / ERR,7 line 176; STCTPH chain -> ERR,10
line 194; STCTPD scan STDBTH=0 + STDBSQ=0 + STDETA<>0 -> SYM/EYM, WRSTS='OK', else ERR,11
line 248); message table lines 330-334.

---

### BR-010: The Merge Is Performed by STC889 on Cmd07 Only

**Rule:** Validation runs on every return of control, but the merge program STC889 is
called only when Cmd07 (Accept) is active and all validations have passed. STC889 receives:
internal user number, payroll process month (PYYMM), school number, year, month (SYM/EYM),
the payroll batch number, and the group/pay-type parameters (WGRP, WPYT). The internal
behaviour of STC889: Unable to determine from source code (not staged).

Source: STC888.RPG (Cmd07/KG guard; CALL STC889 PARM INUSR#, PYYMM, SYM, EYM, PBTH#, WGRP,
WPYT). Function-key indicator convention (KG = Cmd07) per house standard.

---

### BR-011: User Identity Comes From the Menu Profile

**Rule:** The internal user number used for the access checks and the merge call is read
from the menu user profile record (MENUPRF) for the current user, not passed from the CLP.

Source: STC888.RPG (MENUPRF chain -> INUSR# = MENUSR).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Comm Pay Tchr Token To Adj] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Read MENUPRF for user number, SGMTRD for processing day, derive process month]
    D --> E{Processing day record found?}
    E -- no --> F[Error: payroll process month not found] --> E2[Return to menu]
    E -- yes --> G[SCRN1: merge screen opens with process month shown]
    G --> H{User action on SCRN1}
    H -- Cmd01 Return --> I[Exit module]
    H -- Cmd03 Search Batch --> J[Open STC544, keep picked batch number] --> G
    H -- Cmd09 Create New Batch --> K[Call STC543 with adjustment type 5] --> L{Created?}
    L -- yes --> M[SCRN2 window: batch created, Cmd07 to continue] --> G
    L -- no --> G
    H -- Enter or Cmd07 --> N{Batch number not blank?}
    N -- no --> O[Error: payroll batch number must not be blank] --> G
    N -- yes --> P{Batch exists, status N, current period, school access, type 5?}
    P -- no --> Q[Error: batch does not exist, not new, wrong period, no access, or not token pay] --> G
    P -- yes --> R{Token process month present and valid, token records found and unprocessed?}
    R -- no --> S[Error: token month blank, invalid, record not found, or already processed] --> G
    R -- yes --> T{Cmd07 pressed?}
    T -- no --> G
    T -- yes --> U[Call STC889 with user, period, school year month, batch, group and pay type] --> G
```

Narrative:

1. The user selects the module from the menu. STC888CL performs the SGM580 School User
   check (minimum level 1) and launches STC888 with GRP='YMS', PYT='C'.
2. Startup: MENUPRF gives the user number; SGMTRD gives the payroll processing day; the
   process month (PYYMM) is derived with next-month rollover.
3. SCRN1 opens. The user can: Cmd01 exit; Cmd03 search a batch (STC544); Cmd09 create a NEW
   batch (STC543, then SCRN2 confirmation); Enter or Cmd07 to validate.
4. Validation runs in order: batch number present; batch exists and is NEW; batch period
   equals the process month; school access; batch type is Token Pay (5); token process month
   present and valid; token payment records exist and are unprocessed.
5. Only Cmd07 calls STC889 (the merge). The entry screen is then re-displayed.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (startup) | Payroll processing day | SGMTRD record exists for the school | "Payroll process month not found." |
| V-002 | SCRN1 | Payroll Batch Number | Must not be blank | "Payroll Batch# must not be BLANK !" |
| V-003 | SCRN1 | Payroll Batch Number | Must exist in STCPRH | "Payroll Batch does not exist." |
| V-004 | SCRN1 | Batch status | Must be 'N' (NEW) | "Batch# is not 'NEW Adjustment Batch', access not allowed!" |
| V-005 | SCRN1 | Batch period | STPMTH must equal derived PYYMM | "Payroll Batch selected is not for current Payroll Period." |
| V-006 | SCRN1 | School access | SGM527 must confirm 'Y' | "You have no authority to access the Payroll Batch !" |
| V-007 | SCRN1 | Batch type | STPTYP must be '5' (Token Pay) | "Payroll Batch is NOT for Token Pay, Merge not allowed." |
| V-008 | SCRN1 | Token Process Month | Must not be blank | "Token Pay Process Month must not be blank." |
| V-009 | SCRN1 | Token Process Month | Must be a valid period | "Token Pay Process Month not valid." |
| V-010 | SCRN1 | Token payment header | STCTPH must exist for the period | "Token payment record not found for the process month." |
| V-011 | SCRN1 | Token payment detail | Qualifying unprocessed detail line must exist | "Token payment record processed, pls check." |

---

## 7. Data Entities

### Adjustment Batch Header (STCPRH)

**Purpose:** Teacher Payroll Transaction Header. One record per batch; the module chains it
on the entered Payroll Batch Number and reads status, period, type, and school. File
definition staged (01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf).

### Adjustment Detail (STCPRD)

**Purpose:** Teacher Payroll Transaction Detail lines belonging to the batch. File
definition staged. Used by the batch search/view flows.

### Token Payment Header (STCPH)

**Purpose:** Header of the token payment process for a school/year/month. Chained to verify
the token payment run exists for the Token Process Month. File definition not staged;
complete layout: Unable to determine from source code.

### Token Payment Detail (STCTPD)

**Purpose:** Detail lines of the token payment run. Scanned for the summary line (school
number zero, sequence zero, non-zero amount) that identifies the merge target. File
definition not staged; complete layout: Unable to determine from source code.

### Reference Files

- **MENUPRF:** menu user profile; provides the internal user number (INUSR# = MENUSR).
  Staged (01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf).
- **SGMTRD:** Teacher Payroll Processing Day; provides PDAY for the process-month rollover.
  Staged (01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC888'), called by STC888CL | Available (SCSRC) |
| STC544 | Payroll batch search popup (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Adjustment batch create (Cmd09, ADJTYP='5') | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS) |
| STC889 | Token-to-adjustment merge (Cmd07) | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCPRH | Read (CHAIN) | Batch header: status, period, type, school |
| STCPRD | Read | Adjustment detail (search/view flows) |
| STCTPH | Read (CHAIN) | Token payment header for the process month |
| STCTPD | Read (scan) | Token payment detail; summary line identifies merge target |
| MENUPRF | Read (CHAIN) | User number resolution |
| SGMTRD | Read (CHAIN) | Payroll processing day |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='STC888' from STC888CL; silent exit on failure |
| Batch access | SGM527 school access check per batch (BR-007) |
| Batch state guard | Only status 'N' (NEW) batches may be merged (BR-005) |
| Period guard | Batch period must equal the derived process month (BR-006) |
| Write authority | The merge itself happens in STC889 (not staged); STC888 performs no writes |

---

## 10. Error Messages

All error messages are stored in a compile-time table (ERR, 12 entries declared in the E-spec
"ERR 1 12 60 ERROR MESSAGE"; 11 message texts are supplied). Messages are displayed in the
red ERROR field at SCRN1 row 19.

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Payroll Batch# must not be BLANK !" | Payroll Batch Number is zero |
| ERR,2 | "Batch# is not 'NEW Adjustment Batch', access not allowed!" | Batch status is not 'N' |
| ERR,3 | "You have no authority to access the Payroll Batch !" | SGM527 access check fails |
| ERR,4 | "Payroll Batch selected is not for current Payroll Period." | Batch month differs from derived PYYMM |
| ERR,5 | "Payroll Batch is NOT for Token Pay, Merge not allowed." | Batch type is not '5' |
| ERR,6 | "Token Pay Process Month must not be blank." | Token Process Month is zero |
| ERR,7 | "Token Pay Process Month not valid." | Token Process Month fails validation |
| ERR,8 | "Payroll Batch does not exist." | Batch not found in STCPRH |
| ERR,9 | "Payroll process month not found." | SGMTRD processing day record missing (startup) |
| ERR,10 | "Token payment record not found for the process month." | Token payment header missing |
| ERR,11 | "Token payment record processed, pls check." | No qualifying unprocessed token detail line |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Merge program missing from staging | STC889 (the program that performs the actual merge) is not staged. What exactly is written to the adjustment detail file cannot be documented. | BR-010 |
| Token payment file definitions missing | STCTPH and STCTPD file definitions are not staged; field semantics (school/year/month keys, amount field) are inferred from usage only. | BR-009 |
| Shared RPG serves three modules | STC888 is shared by STC888CL (this module), STC888C2 (fixed pay) and STC888C3 (Lic/Sat) via different parameters; behaviour differences between the variants are driven by the WGRP/WPYT parameters. | BR-001 |
| User identity source | The internal user number comes from MENUPRF, not from the CLP; if the menu profile is out of step with the signed-on user, the access check uses the menu profile value. | BR-011 |
| Batch number field naming | The display file field is named PBTH# (8-digit) while the CLP batch variables elsewhere use different names; no impact on behaviour. | BR-004 |

---

## 12. Considerations for Modernisation

1. **Consolidate the three merge variants.** STC888/C2/C3 share one RPG with parameter
   branching; a single parameterised service would reduce regression risk.
2. **Recover or re-specify the token payment files.** STCTPH/STCTPD definitions must be
   recovered from the live system before migration.
3. **Document STC889.** The merge semantics live entirely in an undocumented program.
4. **Replace the +88 month rollover trick** with native IBM i date arithmetic.
5. **Standardise the error message wording** (mix of "!", ".", "pls", abbreviated forms).
6. **Surface batch status transitions** to the user (which status value the batch is in, and
   what that means) instead of a single "not NEW" message.

---

*End of STC888 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888FM.DSPF*
*Business rules traced to local staged source: STC888CL.CLP, STC888.RPG, plus staged references STCPRH.pf, STCPRD.pf, MENUPRF.pf, SGMTRD.pf, SGM527.rpg, STC543.rpg, STC544.rpg*
*Document standard: Business View v2 | December 2026*