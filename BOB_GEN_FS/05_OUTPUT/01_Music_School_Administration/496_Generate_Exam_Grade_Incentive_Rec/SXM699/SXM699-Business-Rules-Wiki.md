# Generate Exam Grade Incentive Rec
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Generate
Exam Grade Incentive Rec module (SXM699CL/SXM699, module S496) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module selects an exam period, lists the exam codes whose incentive records are due
for that period, and -- for every exam the user marks with 'X' -- calls the generation
program to create the exam grade incentive records.

**Screen reference:** SCRN1 (Exam Period input; title 'Exam Grade Incentive Generation';
keys Cmd01/Cmd06/Cmd07), SCRN2 (exam selection subfile: Sel, Code, Name), SCRN3 (footer
with command help) -- confirmed from local read of
01_SOURCE_FILE\SXM699_Generate_Exam_Grade_Incentive_Rec\SXM699FM.DSPF.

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

The Generate Exam Grade Incentive Rec module is the entry point of the exam grade
incentive family. It:

1. **Asks for an exam period** (YYYYMM) on SCRN1.
2. **Loads a selection subfile** (LDSFLE): every exam grade incentive rate record whose
   validity window (start month SGTSYM through end month SGTEYM, where 0 = open-ended)
   covers the entered period, EXCLUDING any exam that already has a generated incentive
   record for that period (chain on the incentive detail list keyed by period + exam code).
3. **Accepts the user's selection** (Cmd06 marks every row 'X'; individual rows are marked
   by hand) and, for each row marked 'X', calls the generation program SXM700CL with the
   exam number and the exam period.

| Property | Value |
|---|---|
| Module Name | Generate Exam Grade Incentive Rec |
| Primary Program | SXM699 |
| Controller | SXM699CL (staged; the manifest also calls SXM699 directly -- see section 9) |
| Screen File | SXM699FM |
| DDS Record Formats | SCRN1 (period entry + subfile control), SCRN2 (exam subfile rows), SCRN3 (command footer) |
| Primary Database Files | SXMGIT (incentive rate master), SXMGIDL1 (incentive detail list L1), SGMEXML1 (exam master) |
| Reference Files | MENUCTL (screen text) |
| Business Area | Music School Administration -- Teacher Payroll / Exam Grade Incentive |

---

## 2. How to Access This Module

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Generate Exam Grade Incentive Rec |
| 3 | Select the option |
| 4 | If entered through the controller, SXM699CL retrieves the user profile and calls SGM580 (school type 'SCH', minimum access level 1, program name 'SXM699'); a failed check ends the program silently |
| 5 | The Generate screen (SCRN1) opens |

Note: the manifest for this module calls SXM699 directly (no CLP on the menu call), while
SXM699CL.CLP is staged in the same source folder. Both paths are documented in section 9.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM699-User-Stories.md.

- **US-001:** Secure access to the generation screen
- **US-002:** Generate incentive records for selected exams in one period
- **US-003:** Select all exams with one command key
- **US-004:** Be told when no exams are eligible for a period
- **US-005:** Get clear guidance when a selection is rejected
- **US-006:** Return to the menu without generating anything

---

## 4. Business Rules

### BR-001: Authentication Depends on the Call Path

**Rule:** When the module is entered through the staged controller SXM699CL, the controller
retrieves the IBM i user profile (RTVUSRPRF) and calls SGM580 with school type 'SCH',
minimum level 1 and program name 'SXM699'; if the returned cancel code is not 'OK' the
controller ends silently without calling SXM699. When the menu calls SXM699 directly (the
manifest's called program), SXM699 itself performs NO authentication of its own --
authorisation is then enforced by the calling menu and IBM i object authority.

Source: SXM699CL.CLP (RTVUSRPRF, CALL SGM580 PARM('SCH' ...), IF &CANCOD *NE 'OK' THEN
GOTO END, CALL SXM699); SXM699.RPG (no entry parameter list, no SGM580 call).

---

### BR-002: Exam Period Is Required and Cannot Exceed the System Month

**Rule:** On Cmd07 (Accept) the entered Exam Period (YYYYMM) must not be zero ("Exam Period
must not be blank.", ERR,3) and must not be greater than the current system year/month
("Exam Period cannot greater than system month.", ERR,7). The period is then converted from
YYYYMMDD (day forced to 01) via DAT507 and checked for calendar validity by SGM525 ("Exam
Period not valid.", ERR,4) and for year-range validity by DAT506 (an error text is passed
back into the screen error field on failure).

Source: SXM699.RPG lines 87-131 (WEXMYM=0 test line 87, CURYM compare line 105, SGM525
call line 113, DAT506 call line 123); error table lines 250-256.

---

### BR-003: The Subfile Lists Only Exams Due for the Period Without an Existing Record

**Rule:** LDSFLE reads the incentive rate master (SXMGIT) and keeps a rate record only when
its validity window covers the entered period: records with start month (SGTSYM) later than
the period are skipped, and records with a non-zero end month (SGTEYM) earlier than the
period are skipped. Each kept rate record's exam code (SGTEXM) is then checked against the
incentive detail list (SXMGIDL1) keyed by (period, exam code): a row is added to the
selection subfile ONLY when that chain MISSES -- i.e. only exams without an already
generated incentive record for the period are offered. The exam name is resolved from the
exam master (SGMEXML1) on the exam code; a miss leaves the name blank and the internal exam
number zero.

Source: SXM699.RPG LDSFLE subroutine lines 203-244 (SGTSYM skip line 212, SGTEYM skip
line 216, KGIDL1 chain line 221, Do 99 block lines 222-231, SGMEXML1 chain line 227).

---

### BR-004: Only Rows Marked 'X' Are Generated

**Rule:** Before generating, the program reads every subfile row: any row whose Sel field
is not 'X' and not blank is rejected with "Please key in X=SELECT and I=VIEW Detail only."
(ERR,5) and the screen returns to the top. The error text mentions an 'I' (VIEW) option,
but the staged program contains no 'I' handling -- see Known Gaps.

Source: SXM699.RPG lines 156-164 (SEL test, ERR,5 at line 158); error table line 254.

---

### BR-005: Generation Calls SXM700CL Per Selected Exam

**Rule:** For each subfile row marked 'X', the program calls SXM700CL with the internal
exam number (from SGMEXML1, zero when the exam-code chain missed) and the exam period.
SXM700CL is NOT staged: what it writes, and its own validation, is
"Unable to determine from source code." The staged program contains no database write of
its own -- all generation is delegated to SXM700CL.

Source: SXM699.RPG lines 168-177 (Do loop, SEL='X' test line 171, CALL SXM700CL line 172
with PARM YEXM# and PARM WEXMYM). SXM700CL not found in staging.

---

### BR-006: Cmd06 Selects All Rows

**Rule:** Cmd06 (Select All) walks every subfile row (up to 50) and sets Sel='X' on each
row that exists, then rewrites the subfile. Cmd01 returns to the menu.

Source: SXM699.RPG lines 75-83 (KF/DO block, CHAIN SCRN2, MOVEL'X' SEL, UPDATSCRN2).

---

### BR-007: An Empty Eligible List Is Rejected

**Rule:** If the subfile holds no rows for the entered period ("no detail"), the program
displays "No Records available for select, please check." (ERR,6) and returns to the top
without generating.

Source: SXM699.RPG lines 144-147 (N51 test, MOVELERR,6, GOTO START).

---

### BR-008: After Generation the List Is Rebuilt

**Rule:** After the SXM700CL calls finish, the program reruns the option-reload subroutine
(NEWOPT -> LDSFLE) so the subfile is rebuilt for the same period; exams whose records were
just generated no longer appear (their SXMGIDL1 chain now hits), unless SXM700CL stores the
generated records elsewhere -- which cannot be determined from source code because SXM700CL
is not staged.

Source: SXM699.RPG lines 178-179 (EXSR NEWOPT, GOTO START); NEWOPT subroutine lines
188-199.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Generate Exam Grade Incentive Rec] --> B{Call path}
    B -- via SXM699CL --> C{SGM580 School User check, minimum level 1}
    C -- not authorised --> D[Controller ends silently]
    C -- authorised --> E[SXM699 called with no parameters]
    B -- direct menu call --> E
    E --> F[SCRN1: Exam Period entry opens]
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd06 Select All --> I[Mark every subfile row X] --> F
    G -- Cmd07 Accept --> J{Period not blank and not later than system month and valid date and year in range}
    J -- no --> K[Error on screen, reload subfile] --> F
    J -- yes --> L{Subfile has rows?}
    L -- no --> M[Error: no records available for select] --> F
    L -- yes --> N{Every row blank or X?}
    N -- no --> O[Error: key in X to select] --> F
    N -- yes --> P[For each row marked X: call SXM700CL with exam number and period]
    P --> Q[Rebuild subfile for same period] --> F
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (entry) | SXM699CL path | SGM580 school user check, min level 1 | Controller ends silently (direct-call path has no check) |
| V-002 | SCRN1 | Exam Period (WEXMYM) | Not zero | "Exam Period must not be blank." |
| V-003 | SCRN1 | Exam Period vs system month | Not greater than current YYYYMM | "Exam Period cannot greater than system month." |
| V-004 | SCRN1 | Exam Period | Calendar-valid date (SGM525) | "Exam Period not valid." |
| V-005 | SCRN1 | Exam Period | Year within DAT506 range | DAT506 error text shown in the error field |
| V-006 | SCRN1 | Subfile | At least one eligible exam row | "No Records available for select, please check." |
| V-007 | SCRN2 | Sel column | Blank or 'X' only | "Please key in X=SELECT and I=VIEW Detail only." |

---

## 7. Data Entities

### Exam Grade Incentive Rate Master (SXMGIT)

**Purpose:** One record per exam incentive rate: exam code (SGTEXM), validity window
(start month SGTSYM, end month SGTEYM where 0 = open-ended), per-student percentage
(SGTPRA) and per-student amount (SGTPSA), plus last-update date (SGTPRA-adjacent field
SGTUDT, read in the companion enquiry SXM716). Read sequentially by LDSFLE. Definition
not staged in this folder.

### Exam Grade Incentive Detail List L1 (SXMGIDL1)

**Purpose:** Keyed list of incentive detail records by (exam period WEXMYM, exam code
SGTEXM). Used here as an "already generated?" filter: a chain HIT suppresses the exam from
the selection subfile. Definition not staged in this folder.

### Exam Master (SGMEXML1)

**Purpose:** Exam code master. Chained on exam code to resolve the internal exam number
(SXMNUM) and exam name (SXMNAM) for the subfile row. Definition not staged in this folder.

### Reference Files

- **MENUCTL:** screen header/footer text (CTLCTR/CTLSCR). Staged in _SUBPROGRAMS.
- **SXM699FM:** display file (staged in this folder).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (called by SXM699CL) | Available (staged in _SUBPROGRAMS) |
| DATE10 | System date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Date year-range check | Available (staged in _SUBPROGRAMS) |
| SXM700CL | Exam grade incentive record generation (per selected exam) | **Not found** -- not staged; internals Unable to determine from source code. |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMGIT | Read (sequential READ) | Incentive rate master; window filter |
| SXMGIDL1 | Read (CHAIN) | Generated-record filter by (period, exam) |
| SGMEXML1 | Read (CHAIN) | Exam name / internal exam number |
| MENUCTL | Read (CHAIN) | Screen text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Controller path | SXM699CL: RTVUSRPRF + SGM580 ('SCH', MINLVL=1, PRGNM='SXM699'); silent exit when CANCOD <> 'OK' |
| Direct-call path | Manifest calls SXM699 directly; no in-program check -- "No CLP wrapper on this path -- called directly from the menu; authorisation enforced by the calling menu and IBM i object authority." |
| In-module authority | None beyond the above; all writes are delegated to SXM700CL (not staged) |

The staged CLP passes PRGNM='SXM699' -- the same name as the program it calls (no
PRGNM-quirk in this controller).

---

## 10. Error Messages

All messages are stored in a compile-time table (ERR, "ERR 1 15 60 ERROR MESSAGE"; 7
message texts supplied) and shown in the red ERROR field on SCRN3.

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Exam Code must not be blanks." | Declared; not assigned in staged source |
| ERR,2 | "Exam Code does not exist." | Declared; not assigned in staged source |
| ERR,3 | "Exam Period must not be blank." | Period zero on Cmd07 |
| ERR,4 | "Exam Period not valid." | SGM525 date check fails |
| ERR,5 | "Please key in X=SELECT and I=VIEW Detail only." | Subfile row marked with something other than blank/'X' |
| ERR,6 | "No Records available for select, please check." | No eligible exam rows for the period |
| ERR,7 | "Exam Period cannot greater than system month." | Period later than current system YYYYMM |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SXM700CL not staged | The generation program itself -- what it validates and what it writes -- is not in staging. All generation behaviour is "Unable to determine from source code." | BR-005, BR-008 |
| 'I' = VIEW promise unkept | ERR,5 tells the user to key "X=SELECT and I=VIEW Detail only", but no 'I' handling exists in the staged program. Either the detail view was removed or lives in unsourced code. | BR-004 |
| ERR,1 / ERR,2 unused | "Exam Code must not be blanks." / "Exam Code does not exist." are declared but never assigned in the staged source. | -- |
| Dual call path | The manifest calls SXM699 directly (no SGM580 gate) while SXM699CL implements the gate. Whether the live menu uses the CLP or the direct call cannot be determined from source code. | BR-001 |
| Row cap of 50 | Both the Select-All loop and the generation loop are bounded at 50 subfile rows; a period with more than 50 eligible exams would be silently truncated. | BR-005, BR-006 |
| Indicator 23 | A selection error sets indicator 23, but the staged DSPF shows no indicator-23 field on SCRN2; the visible effect cannot be determined from source code. | BR-004 |

---

## 12. Considerations for Modernisation

1. **Obtain SXM700CL source** before any migration of this family -- the write path is
   entirely inside it.
2. **Decide the call path** (CLP gate vs direct call) and enforce one consistently.
3. **Remove or implement the 'I' = VIEW option** advertised by ERR,5.
4. **Raise or paginate the 50-row subfile cap** to avoid silent truncation.
5. **Replace the window-filter read loop** with a set-at-a-time query on the period.
6. **Standardise error wording** and retire unused ERR,1/ERR,2 texts.

---

*End of SXM699 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM699_Generate_Exam_Grade_Incentive_Rec\SXM699FM.DSPF*
*Business rules traced to local staged source: SXM699CL.CLP, SXM699.RPG*
*Document standard: Business View v2 | December 2026*