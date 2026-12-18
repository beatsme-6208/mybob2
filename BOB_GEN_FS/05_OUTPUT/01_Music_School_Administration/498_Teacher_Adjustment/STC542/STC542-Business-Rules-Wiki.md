# Teacher Adjustment
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Adjustment module (STC542CL/STC542) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module maintains Teacher Adjustment batches: it searches for an existing batch, views
its header and detail lines, maintains (amends) detail records, adds new batches, approves
batches, prints listings, and views batch detail -- all guarded by school access and program
access-level rules.

**Screen reference:** SCRN1 (Adjustment Batch# input; title 'Teacher Adjustment'; keys
Cmd01/Cmd03/Cmd05/Cmd07/Cmd09) and SCRN2 (batch header/status display with maintain,
approve and view-detail actions) -- confirmed from local read of
01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf.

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

The Teacher Adjustment module is the maintenance screen for Teacher Payroll Adjustment
batches (transaction type '2' among others). It supports:

1. **Search** (Cmd03): the shared batch search (STC544) finds a batch; the found batch is
   checked for access (CHKACC) and its header data is loaded (RTRBTH).
2. **View** (Cmd04 on SCRN2): the batch detail view program STC739 is called with the batch
   number and user number.
3. **Maintain/Amend** (Cmd02 on SCRN2): detail records are amended through the shared
   adjust-record program STC545 -- or STC861 when the batch's school is store 150 (EDU) --
   with the same 11 parameters. Amending is blocked for certain transaction types and for
   batches past the approval period.
4. **Add Batch** (Cmd09): a new adjustment batch is created through STC543 with
   ADJUST='2'; on success the new record flow (ADDREC) runs.
5. **Approve** (Cmd03 on SCRN2): approval requires the special program access level and a
   batch within the approval period.
6. **Print** (Cmd05): the batch print controller STC546CL is called (it authenticates under
   program name 'STC546' and submits a batch print job).

| Property | Value |
|---|---|
| Module Name | Teacher Adjustment |
| Primary Program | STC542 |
| Controller | STC542CL |
| Screen File | STC542FM |
| DDS Record Formats | SCRN1 (batch entry), SCRN2 (batch header/status) |
| Primary Database Files | STCPRH (batch header), STCPRD (batch detail) |
| Reference Files | MENUCTL, SCHUSR (user names), SCHUALL1 (user school access), SCHPAL (program access level), TBLSTR (school master), TBLFLD (field description table), SGMTRD (payroll processing day) |
| Business Area | Music School Administration -- Teacher Payroll / Adjustment |

---

## 2. How to Access This Module

Accessed from the Teacher Payroll/Adjustment area of the Music School Administration menu.
The exact menu option number was not confirmed from source code. Access requires a registered
School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Adjustment |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program STC542) |
| 5 | If authorised, the Teacher Adjustment screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC542-User-Stories.md.

- **US-001:** Secure access to Teacher Adjustment
- **US-002:** Find and view an adjustment batch
- **US-003:** Add a new adjustment batch
- **US-004:** Amend adjustment detail records under controlled rules
- **US-005:** Approve a batch within the approval period
- **US-006:** Print batch listings and view batch detail
- **US-007:** Clear error guidance when an action is rejected

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. STC542CL
retrieves the IBM i user profile and calls SGM580 (school type 'SCH', minimum access level
1, program name 'STC542') before launching STC542. If the check fails, the program ends
silently.

Source: STC542CL.clp (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' silent END).

---

### BR-002: Payment Year/Month Is Derived From the Processing Day

**Rule:** The module computes the current payment year/month (PYYMM) and the approval window
month (WYYMM) with the same logic: current calendar month, rolled to the next month when
today's day has reached or passed the school's Teacher Payroll Processing Day (PDAY from
SGMTRD). A missing SGMTRD record blocks startup with "Teacher Payroll Processing Day not
being set up !" (ERR,10).

Source: STC542.rpg lines ~90-113 (SGMTRD chain, ERR,10 at line 111; +88 month rollover).

---

### BR-003: Batch Number Is Required and the Batch Must Exist

**Rule:** On Cmd07 (Accept) the Adjustment Batch# must not be zero, and the batch must exist
in the batch header file (STCPRH). On success the header data is loaded (RTRBTH): payment
month, store number, school name (TBLSTR), transaction-type description, status description
(TBLFLD), created/approved/processed user names (SCHUSR), and the detail-line total from
STCPRD (sum of STPAMT, last sequence TOTNUM).

**Business Impact:**
- Batch number zero: "Adjustment Batch Number cannot be zero !" (ERR,1)
- Batch not found: "Batch record not exist, please check !" (ERR,3)

Source: STC542.rpg lines 195 (ERR,1), 515 (CHKACC ERR,3), RTRBTH subroutine (~lines 390-505).

---

### BR-004: Access to a Batch Requires School Access and Program Access Level

**Rule:** CHKACC runs after every batch lookup. It verifies: (1) the batch exists in STCPRH
(else ERR,3); (2) the shared school access check SGM527 confirms the user (else ERR,7 "Batch
is not accessible, please check your access school !"); (3) the user's school access level
(SCHUALL1 for the user with access flag 'Y'; zero when no record) against the program access
level control record for program 'STC542' (SCHPAL): below the ordinary access level SCHPCL
-> ERR,8 "You are not allow to access the school Adjustment records !"; a missing SCHPAL
record -> ERR,9 "Program Access Level Control record not being set up !"; at or above the
special level SCHPSL -> the approval-authority flag APPFLG is set to 'A'.

Source: STC542.rpg CHKACC subroutine lines 510-575 (ERR,3 line 515, ERR,7 line 537,
SCHUALL1 chain, PRGNAM='STC542' line 552, ERR,8 line 557, APPFLG='A' line 563, ERR,9
line 569).

---

### BR-005: Search Fills the Batch and Loads the Header

**Rule:** Cmd03 (Srch Adjustm Batch) on SCRN1 opens the shared batch search (STC544). The
picked batch number is kept, CHKACC runs, and on success the header data is loaded and
SCRN2 is displayed (TAG01/TAG02).

Source: STC542.rpg lines ~140-160 (KC block, CALL STC544, GOTO TAG01 line 151), TAG01
line 206, TAG02 line 214 (EXFMT SCRN2 + CHKACC).

---

### BR-006: Add Batch Creates a New Adjustment Batch (Type 2)

**Rule:** Cmd09 (Add Batch) calls the batch create program STC543 with ADJUST='2' (Teacher
Adjustment). When STC543 succeeds, the ADDREC flow runs; ADDREC calls the adjust-record
program STC545 -- or STC861 when the batch's school number is 150 (the EDU store) -- passing
the same 11 parameters in both cases.

Source: STC542.rpg lines ~168-197 (KI block, MOVEL'2' ADJUST line 173, CALL STC543,
GOTO ADDREC line 187); ADDREC subroutine (SNUM=150 test, CALL STC861 else STC545).

---

### BR-007: Amend (Maintain) Is Restricted by Transaction Type and Period

**Rule:** On SCRN2, Cmd02 (Maint Batch Detail) starts the amendment flow. It is blocked when
the batch's transaction type does not allow amendment (ALLOWA='N', set for types 1, 3, 4, 5,
6 and 7 -- only type 2 Adjustment allows amend): "Amendment not allow for MC Ref/Exam/
Incentive/Token Batch." (ERR,13). It is also blocked when the entered payment month differs
from the approval window month: "Sorry, you are not allowed to MAINTAIN records !" (ERR,12).
When allowed, detail records are maintained through STC545 (or STC861 for store 150).

Source: STC542.rpg lines 229 (ERR,13), 236 (ERR,12); RTRBTH type-to-ALLOWA mapping
(lines ~403-432: types 1/3/4/5/6/7 -> ALLOWA='N', type 2 -> 'Y'); ADDREC calls.

---

### BR-008: Approve Requires Special Authority and the Approval Period

**Rule:** On SCRN2, Cmd03 (Approve Batch) approves the batch only when the user holds the
special program access level (APPFLG='A', set in CHKACC when SCHALN >= SCHPSL for STC542)
and the batch is within the approval period. A batch whose month (STPMTH) is earlier than
the approval window month (WYYMM) triggers "Batch past approval period.Not allow to
approve." (ERR,15) -- note: the GOTO that would branch on this error is commented out in
the staged source, so the flow falls through to the approval test, which then rejects with
ERR,11 when APPFLG is not set. Otherwise: "Sorry, you are not authorised to Approve the
batch !" (ERR,11).

Source: STC542.rpg lines 284 (ERR,15, change-bar commented), 286 (commented GOTO TAG02),
331 (ERR,11), 382 (NKG gate), 563 (APPFLG='A' in CHKACC).

---

### BR-009: View Batch Detail Calls STC739

**Rule:** On SCRN2, Cmd04 (View Batch Detail) calls STC739 with the batch number and the
user number. A type guard that would restrict viewing (with ERR,14 "Sorry,This is not
Teacher Medical Relief Batch cannotView!") is commented out in the staged source, so all
batch types are passed to STC739. STC739's own behaviour: Unable to determine from source
code beyond its staged source (available in _SUBPROGRAMS).

Source: STC542.rpg lines ~341-355 (KD block; line 341 commented MOVELERR,14; GOTO TAG02).

---

### BR-010: Print Calls STC546CL

**Rule:** Cmd05 (Print) calls the batch print controller STC546CL, which authenticates
under program name 'STC546', determines the output queue from menu option 8228 (MENU16),
and submits the batch print job. A parameter line for 'STC507' is commented out in the
staged source.

Source: STC542.rpg KE block (CALL STC546CL; commented PARM 'STC507'); STC546CL.clp
(staged in _SUBPROGRAMS: PRGNM 'STC546', CHGVAR &CTLQS VALUE(8228), CALL MENU16, OVRPRTF
SXM715RP for TYPE '7').

---

### BR-011: Transaction-Type Descriptions and Status Resolution

**Rule:** The header display resolves the transaction type (STPTYP) to a description:
'7'='GrdInct' (Exam Grade Incentive), '6'='StdRelf' (Student Relief), '5'='Token  ' (Token
Pay), '4'='Inctive' (incentive -- typo verbatim in source), '3'='ExrFee ' (Examination
Relief Fee), '2'='Adjment' (Adjustment), '1'='ClsRelf' (Class Relief). Status descriptions
are resolved through the field-description table TBLFLD (fields STPSTS and ASTS).
User names for created/approved/processed (STPCID/STPAID/STPPID) are resolved through
SCHUSR.

Source: STC542.rpg RTRBTH lines ~403-464 (DESC assignments lines 403-421; FLD1='STPSTS'
line 439; TBLFLD lookups; APPOK handling line 464).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Adjustment] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Startup: processing day, payment month and approval window month]
    D --> E{Processing day record found?}
    E -- no --> F[Error: processing day not set up] --> E2[Return to menu]
    E -- yes --> G[SCRN1: Teacher Adjustment entry opens]
    G --> H{User action}
    H -- Cmd01 Return --> I[Exit module]
    H -- Cmd03 Search Batch --> J[Open STC544 search, keep batch number, run access checks]
    J --> K{Batch exists and accessible?}
    K -- no --> L[Error: not exist or no access] --> G
    K -- yes --> M[Load header data, show SCRN2]
    H -- Cmd05 Print --> N[Call STC546CL batch print] --> G
    H -- Cmd09 Add Batch --> O[Call STC543 with adjust type 2, then ADDREC via STC545 or STC861 for store 150] --> G
    H -- Cmd07 Accept --> P{Batch number not zero, batch exists, access checks?}
    P -- no --> Q[Error: batch zero, not exist, or no access] --> G
    P -- yes --> M
    M --> R{Action on SCRN2}
    R -- Cmd02 Maint Detail --> S{Type allows amend and month in window?}
    S -- no --> T[Error: amendment not allowed or maintain not allowed] --> M
    S -- yes --> U[Maintain detail via STC545 or STC861 for store 150] --> M
    R -- Cmd03 Approve --> V{Special authority and within approval period?}
    V -- no --> W[Error: not authorised to approve or past approval period] --> M
    V -- yes --> X[Approve batch] --> M
    R -- Cmd04 View Detail --> Y[Call STC739 with batch number and user] --> M
    R -- Cmd01 Return --> G
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (startup) | SGMTRD record | Processing day exists | "Teacher Payroll Processing Day not being set up !" |
| V-002 | SCRN1 | Adjustment Batch# | Not zero | "Adjustment Batch Number cannot be zero !" |
| V-003 | (CHKACC) | STCPRH | Batch exists | "Batch record not exist, please check !" |
| V-004 | (CHKACC) | SGM527 | School access confirmed | "Batch is not accessible, please check your access school !" |
| V-005 | (CHKACC) | SCHPAL vs SCHUALL1 level | Level >= SCHPCL for 'STC542' | "You are not allow to access the school Adjustment records !" |
| V-006 | (CHKACC) | SCHPAL record | Record exists for 'STC542' | "Program Access Level Control record not being set up !" |
| V-007 | SCRN2 | Batch type (ALLOWA) | Type allows amendment (type 2) | "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." |
| V-008 | SCRN2 | Payment month vs WYYMM | PYYMM = WYYMM for maintain | "Sorry, you are not allowed to MAINTAIN records !" |
| V-009 | SCRN2 | Approve authority | APPFLG='A' (special level) | "Sorry, you are not authorised to Approve the batch !" |
| V-010 | SCRN2 | Batch month vs WYYMM | STPMTH not earlier than WYYMM | "Batch past approval period.Not allow to approve." (guard commented out -- falls through) |

---

## 7. Data Entities

### Adjustment Batch Header (STCPRH)

**Purpose:** Teacher Payroll Transaction Header -- one record per batch. Chained on the
entered batch number; fields read for display (month, store, type, status, audit stamps) and
for the access/approval decisions. File definition staged (01_SOURCE_FILE\_SUBPROGRAMS\
STCPRH.pf).

### Adjustment Detail (STCPRD)

**Purpose:** Detail lines of the batch. Summed for the header total (WRKAMT += STPAMT over
the detail; TOTNUM = last STPSEQ). Amended through STC545/STC861. Definition staged.

### Reference Files

- **MENUCTL:** screen header/footer text. Staged.
- **SCHUSR:** School User master -- resolves created/approved/processed user numbers to
  names. Staged.
- **SCHUALL1:** user school access level (flag 'Y' row). Staged.
- **SCHPAL:** Program Access Level Control for 'STC542' (SCHPCL ordinary level, SCHPSL
  special level). Staged.
- **TBLSTR:** School Master -- school name for the batch's store number. Staged.
- **TBLFLD:** field description table -- status descriptions (STPSTS, ASTS). Staged.
- **SGMTRD:** Teacher Payroll Processing Day. Staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC542'), called by STC542CL | Available (SCSRC) |
| STC544 | Batch search popup (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Batch create (Cmd09, ADJUST='2') | Available (staged in _SUBPROGRAMS) |
| STC545 | Adjust-record maintenance (ADDREC; non-EDU stores) | Available (staged in _SUBPROGRAMS) |
| STC861 | Adjust-record maintenance (ADDREC; store 150 / EDU) | Available (staged in _SUBPROGRAMS) |
| STC546CL | Batch print controller (Cmd05) | Available (staged in _SUBPROGRAMS) |
| STC739 | Batch detail view (Cmd04 on SCRN2) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCPRH | Read (CHAIN) | Batch header; access and approval decisions |
| STCPRD | Read (scan) | Detail total loop |
| MENUCTL | Read | Screen text |
| SCHUSR | Read (CHAIN) | User name lookups (STPCID/STPAID/STPPID) |
| SCHUALL1 | Read (CHAIN) | User access level (flag 'Y') |
| SCHPAL | Read (CHAIN) | Program access level for 'STC542' |
| TBLSTR | Read (CHAIN) | School name |
| TBLFLD | Read (CHAIN) | Status descriptions |
| SGMTRD | Read (CHAIN) | Payroll processing day |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='STC542'; silent exit on failure |
| Batch access | SGM527 per batch; SCHPAL ordinary level (SCHPCL) gate |
| Approval authority | Special level (SCHPSL) sets APPFLG='A'; only then can Cmd03 Approve proceed |
| Amendment guard | Only transaction type 2 (Adjustment) allows amend; period must match the approval window |
| Print authority | STC546CL re-authenticates under PRGNM='STC546' |

---

## 10. Error Messages

All error messages are stored in a compile-time table (ERR, "ERR 1 15 60 ERROR MESSAGE";
15 message texts are supplied). Messages are displayed in the red ERROR field (SCRN1 row
19, SCRN2 row 20).

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Adjustment Batch Number cannot be zero !" | Batch number is zero on Cmd07 |
| ERR,2 | "Please specify adjustment YYYYMM !" | Declared; not assigned in staged source |
| ERR,3 | "Batch record not exist, please check !" | STCPRH chain fails (CHKACC) |
| ERR,4 | "Adjustment Code not found, please check !" | Declared; not assigned in staged source |
| ERR,5 | "Adjustment Status is not valid, please check !" | Declared; not assigned in staged source |
| ERR,6 | "Adjustment Status cannot be blank !" | Declared; not assigned in staged source |
| ERR,7 | "Batch is not accessible, please check your access school !" | SGM527 fails (CHKACC) |
| ERR,8 | "You are not allow to access the school Adjustment records !" | Access level below SCHPCL |
| ERR,9 | "Program Access Level Control record not being set up !" | SCHPAL record missing for 'STC542' |
| ERR,10 | "Teacher Payroll Processing Day not being set up !" | SGMTRD record missing (startup) |
| ERR,11 | "Sorry, you are not authorised to Approve the batch !" | Approve without APPFLG='A' |
| ERR,12 | "Sorry, you are not allowed to MAINTAIN records !" | Maintain when month outside window |
| ERR,13 | "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." | Type with ALLOWA='N' |
| ERR,14 | "Sorry,This is not Teacher Medical Relief Batch cannotView!" | Guard commented out in staged source |
| ERR,15 | "Batch past approval period.Not allow to approve." | STPMTH < WYYMM (guard commented out -- falls through) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Commented-out approval-period guard | The ERR,15 test for a past-approval-period batch has its GOTO commented out, so the program falls through to the approval authority test. A past-period batch may therefore be handled by the ERR,11 path instead of ERR,15. Documented as staged. | BR-008 |
| Commented-out view type guard | The ERR,14 medical-relief type guard on Cmd04 (View Batch Detail) is commented out; all batch types reach STC739. | BR-009 |
| Commented-out F*PTIONS declaration | The staged source declares F*PTIONS IF E K DISK as a comment line; an options file was removed from this program at some point. | -- |
| STPPDT date conversion anomaly | In RTRBTH, the DAT507 call for the processed-date field (STPPDT) passes the DMY/YMD parameters in reversed order relative to the other date conversions. Whether this mis-displays the processed date cannot be determined from source code. | BR-011 |
| Store 150 special case | ADDREC routes store/school number 150 (EDU) to STC861 and all other stores to STC545 with identical parameters; why the EDU store needs a separate program is not documented in source. | BR-006, BR-007 |
| Desc typo 'Inctive' | Type '4' description is 'Inctive' (apparently 'Incentive') verbatim in source. | BR-011 |
| Print parameter commented out | The KE (print) block contains a commented parameter line for 'STC507'. | BR-010 |

---

## 12. Considerations for Modernisation

1. **Restore or delete the commented guards** (ERR,14/ERR,15 flows) -- commented control
   flow makes the approval behaviour hard to reason about.
2. **Merge STC545/STC861 routing** into one parameterised program unless the EDU-store split
   is a genuine business rule.
3. **Replace the +88 month rollover** with native date arithmetic.
4. **Standardise error wording** (mix of "!", ".", truncated sentences like
   "...cannotView!").
5. **Fix the STPPDT conversion anomaly** and add a display test for the processed date.
6. **Move the type-to-ALLOWA matrix and type descriptions into the TBLFLD-style reference
   data** instead of hard-coded MOVEL chains.

---

*End of STC542 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf*
*Business rules traced to local staged source: STC542CL.clp, STC542.rpg, plus staged references STCPRH.pf, STCPRD.pf, SCHUSR.pf, SCHUALL1.lf, SCHPAL.pf, TBLSTR.pf, TBLFLD.pf, SGMTRD.pf, MENUCTL.pf, STC543.rpg, STC544.rpg, STC545.rpg, STC546CL.clp, STC739.rpg, STC861.rpg, SGM527.rpg*
*Document standard: Business View v2 | December 2026*
*Provenance: S498 documentation set -- copy+adapt of the S410 set (05_OUTPUT\01_Music_School_Administration\410_Teacher_Adjustment\STC542). S-No metadata updated to S498 (Teacher Adjustment, module S498). Spot-checked against staged sources 01_SOURCE_FILE\STC542_Teacher_Adjustment\ (STC542.rpg, STC542CL.clp, STC542FM.dspf) -- BR set, auth section, and file names current.*
