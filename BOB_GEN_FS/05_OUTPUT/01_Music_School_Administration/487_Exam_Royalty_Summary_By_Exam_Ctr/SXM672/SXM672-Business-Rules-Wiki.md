# Exam Royalty Summary By Exam Ctr
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Royalty Summary By Exam Centre module (S487, SXM672CL / SXM672) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user request a printed summary of exam royalties payable for
one exam period (year/month), scoped to YMS schools, satellite schools, or both. The user
does not see the report on screen: the interactive program only collects and validates the
print request, and the controller submits a batch job that reads the exam payment records
(which carry royalty candidate counts and royalty amounts per exam level band) and prints
the summary grouped by exam centre and exam, with per-band counts/amounts, sub-totals per
centre, and a grand total.

**DDS screen references:** SCRN1 (print request) -- confirmed from local read of
01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\SXM672FM.DSPF (title "Exam Royalty
Payable Summary By Exam Ctr").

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

The Exam Royalty Summary By Exam Centre module produces a printed report of royalty amounts
payable per exam centre for a chosen exam period. The interactive screen collects:

- **Exam Period** (yyyymm) -- the month of exam records to include (mandatory);
- **Print For** -- scope: 1 = only YMS schools, 2 = only satellite schools, 3 = both YMS
  and satellite schools (mandatory);
- **Run at Date** (dd/mm/yyyy) and **Run at Time** (hh:mm:ss) -- optional; when both are
  filled the print job is scheduled to run at that date/time, otherwise it is submitted
  immediately.

On Cmd07 (Accept Print) the controller submits batch job SXM673JQ to the job queue
configured under system control 8228. The batch job opens the exam payment file restricted
to the chosen period, facility scope, and records with a non-zero royalty candidate count,
and program SXM673 prints the summary: one detail line per (exam centre, exam) showing
royalty counts and amounts in three bands (exam level 11-13, exam level 6-10, and the
overall total band), each with its currency code, plus a sub-total per centre and a grand
total. The report prints on the 132-column SXM673RP printer file.

| Property | Value |
|---|---|
| Module Name | Exam Royalty Summary By Exam Ctr (S487) |
| Primary Program | SXM672 |
| Controller | SXM672CL |
| Screen File | SXM672FM (SCRN1) |
| Batch Chain | SXM673JQ (job CLP) -> SXM673 (print program) -> SXM673RP (printer file) |
| Primary Database File | SXMEPR -- Exam Payment records (read by the batch program) |
| Related Files | TBLSTR (YMS School Master), SFCSTR (Satellite School Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Examination (Exam Royalty reporting) |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Royalty Summary By Exam Ctr |
| 3 | Select the option; the system runs SXM672CL |
| 4 | SXM672CL checks the School User registration via SGM580 (minimum level 1, program name 'SXM672') |
| 5 | If authorised, SXM672 is called (year/month 0, option blank, run-at values 0) and the print-request screen opens |
| 6 | Enter the Exam Period, Print For scope, and optional Run at Date/Time, then press Cmd07 (Accept Print) |
| 7 | The controller submits batch job SXM673JQ and shows the job-queue confirmation message (MSGJOBQ 'SXM673JQ') |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM672-User-Stories.md.

- **US-001:** Secure access to the Exam Royalty Summary print request
- **US-002:** Request a royalty summary for one exam period and school scope
- **US-003:** Schedule the print run for a future date and time
- **US-004:** Receive confirmation that the batch print job was submitted

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this module.
The controller retrieves the IBM i user profile and calls SGM580 with the program name
'SXM672' and minimum level 1 before launching SXM672. If the check fails, the program ends
silently.

Source: SXM672CL.CLP (same controller pattern as SXM690CL: &PRGNM VALUE('SXM672'),
&MINLVL VALUE(1), RTVUSRPRF, CALL SGM580 PARM('SCH' &ASUSR &MINLVL ... &PRGNM ...),
IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Exam Period Is Mandatory and Must Be a Valid Year/Month

**Rule:** The Exam Period (yyyymm) must not be blank ("Exam Year/Month must not be
blank."). The program converts it to a first-of-month date and validates the date format
via SGM525 (failure: "Year/Month must be in YYYYMM format.") and the year range via
DAT506 (failure: the error message returned by DAT506 is displayed).

Source: SXM672.RPG lines 92-132 (YYMM IFEQ *ZERO -> ERR,1; DAT507 YMD->DMY; SGM525 ->
ERR,6; DAT506 -> ERROR), O-spec message table lines 278-291.

### BR-003: Print For Scope Must Be 1, 2, or 3

**Rule:** The 'Print For' option must be 1 (Only YMS Schools), 2 (Only Satellite Schools),
or 3 (Both YMS & Satellite Schools). Blank is rejected ("'Print For' must not be blank.")
and any other value is rejected ("'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both.").
The chosen description is echoed back on screen.

Source: SXM672.RPG lines 134-157 (WOPT validations, ERR,7/ERR,8, WDESC from DSC table),
O-spec message table lines 278-291.

### BR-004: Scope Is Enforced by the Batch Job's Record Selection, Plus a Non-Zero Royalty Count

**Rule:** The batch job selects exam payment records restricted to the chosen exam period
and facility scope (option 1: facility id = 000; option 2: facility id >= 100; option 3:
all facilities), and in every case additionally requires the royalty candidate count
(SXPYSC) to be non-zero -- records without royalty candidates never reach the report.

Source: SXM673JQ.CLP lines 12-38 (OPNQRYF QRYSLT per &OPT over SXMEPR, each selection
includes "(SXPYSC *NE 0)", KEYFLD SXPFID SXPSTR SXPEXC SXPELV).

### BR-005: Run-at Date and Time Are Optional but Strictly Validated

**Rule:** If both Run at Date and Run at Time are zero the print is submitted immediately
and run-at validation is skipped. Otherwise: a zero Run at Date with a non-zero Run at
Time is rejected ("Invalid Run at Date entered."); the date is validated for existence
(IDATE) and year range (DAT506); a Run at Date before the current date is rejected
("Run at Date cannot be before Current Date."); a zero Run at Time is rejected ("Run at
Time can only be 0 if the Run at Date is blank."); a Run at Time outside 00:00:00-23:59:59
(or with minutes/seconds over 59) is rejected ("Invalid Run at Time entered."); and if the
Run at Date is today, the Run at Time must be later than the current system time (same
error message).

Source: SXM672.RPG lines 158-265 (XXRUND/XRUNTM both zero -> SKIP; ERR,2/3/4/5 checks;
DAT505, IDATE, DAT506, DATCHG comparisons; TIME QTIME comparison), O-spec message table
lines 283-287.

### BR-006: Cmd01 Returns, Cmd07 Submits the Print Job

**Rule:** Cmd01 (Return) sets the command key to 'KA' and ends the program without
submitting anything. Cmd07 (Accept Print) sets the command key to 'KG' and ends the
program; the controller then submits the batch job only when the key is not 'KA'.

Source: SXM672.RPG lines 84-90 (KA DO -> XCMDKY='KA', GOTO END), lines 266-274 (NKG ->
XCMDKY='KG', END); SXM672CL.CLP (IF &KEY1 *EQ 'KA' GOTO END before submission).

### BR-007: The Print Job Runs in Batch Under a Fixed Job Name and Configured Job Queue

**Rule:** The controller looks up the job queue from system control number 8228 (MENU16)
and submits batch job SXM673JQ with the job name SXM673JQ to that queue. When a run-at
date/time was entered, the submission is scheduled (SCDDATE/SCDTIME); otherwise it runs
immediately. After submitting, the controller calls MSGJOBQ with 'SXM673JQ' to confirm the
job to the user.

Source: SXM672CL.CLP (CHGVAR &CTLQS VALUE(8228), CALL MENU16, &JOBQ = &CTLQAL, SBMJOB
CMD(CALL PGM(SXM673JQ) PARM(&YYMMC &OPT)) JOB(SXM673JQ) JOBQ(&JOBQ) with optional
SCDDATE/SCDTIME, CALL MSGJOBQ 'SXM673JQ').

### BR-008: The Report Is Grouped by Exam Centre, Then by Exam

**Rule:** The batch print program reads the (filtered) exam payment records in facility /
centre / exam order. When the centre changes it closes out the previous exam line and
centre sub-total; when the exam code changes it closes out the previous exam line. Centre
short names and descriptions are resolved from the YMS School Master for facility id 0
records and from the Satellite School Master otherwise (chain miss leaves them blank).
Unlike the sibling payment summary, the exam code is printed as stored -- there is no
exam-name lookup in this program.

Source: SXM673.RPG lines 50-86 (READ SXMEPR loop; XFID/XSCH change -> PRTEXC/PRTSCH;
CHAINTBLSTR for SXPFID=0 else CHAINSFCSTR; XEXM change -> PRTEXC; WEXMC = SXPEXC with no
description chain); file list lines 13-17 (no exam master file declared).

### BR-009: Royalty Amounts Accumulate into Three Bands by Exam Level

**Rule:** For each record with a non-zero royalty amount: records with exam level 11 to 13
add their royalty candidate count and royalty amount to band A; records with exam level 6
to 10 add to band B; and every record with a non-zero royalty amount also adds to the
total band. Each band carries the record's currency code; sub-total and grand-total
currency fields are set from the last record of the group only when the group amount is
non-zero (otherwise blank). The business meaning of the level bands (e.g. grade categories)
is Unable to determine from source code.

Source: SXM673.RPG lines 88-111 (SXPELV IFGE 11 ANDLE13 AND SXPYTT ANDNE0 -> ADD SXPYSC
QCNTA, ADD SXPYTT QAMTA (8,2), WCURA=SXPYCR; SXPELV IFGE 6 ANDLE10 ... -> QCNTB/QAMTB,
WCURB; SXPYTT IFNE 0 -> QCNTM/QAMTM (9,2), WCURM), lines 179-253 (PRTSCH/PRTEXC currency
carry logic).

### BR-010: Report Layout and Totalling

**Rule:** The report prints on the 132-column SXM673RP printer file with a page header
(user id, date/time, "For The Period" yyyymm, page number), a column header (Exam Centre,
Centre Description, Exam Code, then three Count/Royalty/currency groups), detail lines per
(exam centre, exam) with the three bands (the total band highlighted), a 'Sub-Total' line
per centre, and a 'Grand Total' line at the end. Page overflow reprints the header block
before the next section.

Source: SXM673RP.PRTF records HDR10, HDR12, DET11 (fields WCNTA/WAMTA/WCURA,
WCNTB/WAMTB/WCURB, WCNTM/WAMTM/WCURM with HIGHLIGHT on the total band), SUB10, SUM10,
DET02; SXM673.RPG lines 54-60, 100-103, 179-264 (PRTSCH writes SUB10, PRTEXC writes
DET11, mainline writes SUM10, OVRFLW writes HDR10/HDR12).

### BR-011: No Database Writes

**Rule:** Neither the interactive nor the batch program writes to any database file; the
printer file is the only output.

Source: SXM672.RPG line 11 (FMENUCTL IF only; FSXM672FMCF WORKSTN); SXM673.RPG lines
13-17 (all files input except SXM673RPO PRINTER output).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Royalty Summary By Exam Ctr] --> B{SGM580 School User check, minimum level 1, program SXM672}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM672 called, SCRN1 print request opens]
    D --> E{User action}
    E -- Cmd01 Return --> F[Set command key KA, exit without submitting]
    E -- Enter or Cmd07 --> G{Exam Period valid yyyymm?}
    G -- no --> H[Error line shown, redisplay screen] --> E
    G -- yes --> I{Print For is 1, 2 or 3?}
    I -- no --> H
    I -- yes --> J{Run at Date and Time both blank?}
    J -- yes --> K[Skip run-at validation]
    J -- no --> L{Run at date and time valid, not before now?}
    L -- no --> H
    L -- yes --> K
    K --> M[Cmd07 sets command key KG, exit to controller]
    M --> N[Controller reads job queue from system control 8228 via MENU16]
    N --> O[SBMJOB SXM673JQ scheduled or immediate]
    O --> P[MSGJOBQ confirmation for SXM673JQ]
    O -.batch.-> Q[SXM673JQ opens SXMEPR filtered by period, scope, and non-zero royalty count]
    Q --> R[SXM673 prints royalty summary by exam centre with three level bands, sub-totals, and grand total on SXM673RP]
```

Narrative:

1. SXM672CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SXM672 shows the print-request screen (SCRN1). The user enters the Exam Period, the
   Print For scope, and optionally a Run at Date/Time.
3. On Cmd07 the program validates everything, sets the command key to 'KG', and returns;
   Cmd01 returns with 'KA' and the controller does nothing further.
4. The controller resolves the target job queue (system control 8228) and submits batch
   job SXM673JQ (scheduled if a run-at date/time was given), then calls MSGJOBQ to confirm.
5. In batch, SXM673JQ restricts SXMEPR to the period, facility scope, and non-zero royalty
   candidate counts, and calls SXM673, which prints the royalty summary with three level
   bands, sub-totals, and a grand total on printer file SXM673RP.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM672' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Exam Period (Enter) | Not blank; valid yyyymm date format; valid year range | "Exam Year/Month must not be blank." / "Year/Month must be in YYYYMM format." / DAT506 message |
| V-003 | SCRN1 | Print For (Enter) | Not blank; must be 1, 2, or 3 | "'Print For' must not be blank." / "'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both." |
| V-004 | SCRN1 | Run at Date (Enter) | Valid date (IDATE); valid year (DAT506); not before current date | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-005 | SCRN1 | Run at Time (Enter) | Not 0 when a date is given; within 00:00:00-23:59:59 with seconds/minutes <= 59; if date is today, later than current time | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

Error messages are held in a compile-time array (ERR, 10 elements, 60 characters each);
the eight message texts are listed in section 10.

---

## 7. Data Entities

### Exam Payment Record (SXMEPR)

**Purpose:** The central data store for this module's report. Each record holds royalty
candidate counts and royalty amounts for an exam period at an exam centre, broken down by
exam level. Fields confirmed from usage: Exam Period (SXPPER), Facility Id (SXPFID;
0 = YMS, >= 100 = satellite), Centre Number (SXPSTR), Exam Code (SXPEXC), Exam Level
(SXPELV), Royalty Candidate Count (SXPYSC), Royalty Amount (SXPYTT), Currency Code
(SXPYCR). Complete layout: Unable to determine from source code (SXMEPR file source is not
staged). Read-only in this module.

### YMS School Master (TBLSTR) and Satellite School Master (SFCSTR)

**Purpose:** Resolve the facility/centre number to the printed centre short name and
description. TBLSTR is used when facility id = 0; SFCSTR (keyed on facility id + centre
number) otherwise. Neither is staged.

### System Control (MENUCTL / MENU16 control 8228)

**Purpose:** MENUCTL supplies screen header/footer text and the report header control text
(read-only). System control number 8228 supplies the target job queue name for the batch
print job, read by the controller via MENU16.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by SXM672CL | Available (SCSRC) |
| MENU16 | System control lookup (control 8228 -> job queue) | Available (CTLSRC) |
| MSGJOBQ | Confirmation message for submitted job SXM673JQ | Available (CTLSRC) |
| SXM673JQ | Batch job CLP: OPNQRYF filter + call SXM673 | Available (staged in the same folder) |
| SXM673 | Batch print program: reads SXMEPR, prints summary | Available (staged in the same folder) |
| DATGET / DATCHG / DAT505 / DAT506 / DAT507 / DAT508 / IDATE | Date utilities | Available (CTLSRC) |
| SGM525 | Date format validation | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMEPR | Read (batch; OPNQRYF-filtered) | Primary entity; not staged |
| TBLSTR | Read (chain, YMS school name) | Not staged |
| SFCSTR | Read (chain, satellite school name) | Not staged |
| MENUCTL | Read | Staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM672' from SXM672CL |
| Access level | Hardcoded as 1 in SXM672CL; changing it requires a source change |
| Write authority | None -- interactive and batch programs are read-only against database files |
| Batch execution | The print runs under job name SXM673JQ; the batch CLP performs no further authorisation check |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 10 elements, 60 characters each);
eight are defined in the staged source.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Exam Year/Month must not be blank." | Exam Period left blank |
| ERR,2 | "Invalid Run at Date entered." | Run at Time given but Run at Date blank, or IDATE says the date does not exist |
| ERR,3 | "Run at Date cannot be before Current Date." | Run at Date earlier than today |
| ERR,4 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Date given, Run at Time = 0 |
| ERR,5 | "Invalid Run at Time entered." | Time outside range, minutes/seconds > 59, or today's run time already passed |
| ERR,6 | "Year/Month must be in YYYYMM format." | SGM525 rejects the converted period date |
| ERR,7 | "'Print For' must not be blank." | Print For left blank |
| ERR,8 | "'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both." | Print For not 1/2/3 |

DAT506 may also return its own year-range error message, which is displayed verbatim.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definitions missing | SXMEPR, TBLSTR, SFCSTR sources are not staged; full layouts and key structures cannot be confirmed. | BR-008, BR-009 |
| Band meaning unprovable | The business meaning of exam level bands 11-13 and 6-10 (and of the currency codes) is not documented anywhere in the staged source. | BR-009 |
| SGM525 not staged | The date-format validator is not in the source mirror; its exact acceptance rules cannot be confirmed. | BR-002 |
| Stale program header | SXM673.RPG header says "Program Name : SXM656" -- a copy/paste remnant from the Exam Royalty Payable Reports program; the member is SXM673 (noted, not a behaviour). | -- |
| Currency carry logic | Sub-total/grand-total currency is taken from the last contributing record only; mixed-currency groups would print one currency code. Whether mixed currencies can occur is Unable to determine from source code. | BR-009 |
| Job queue dependency | The target job queue comes from system control 8228; if that control record is missing, submission behaviour is Unable to determine from source code. | BR-007 |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions** (SXMEPR, TBLSTR, SFCSTR) before migration;
   the royalty data model cannot be rebuilt from staging alone.
2. **Document the exam level bands** (11-13, 6-10) and currency code domain with the
   business before re-implementation.
3. **Replace the OPNQRYF + shared-record read pattern** with a parameterised query in the
   target platform.
4. **Make the job queue configurable per environment** instead of reading system control
   8228 at run time.
5. **Add job monitoring.** Submission is confirmed only by MSGJOBQ; there is no staged
   mechanism to report batch print failures back to the requester.
6. **Fix the stale program header** in SXM673 during any source maintenance.

---

*End of SXM672 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\SXM672FM.DSPF*
*Business rules traced to local staged source: SXM672.RPG, SXM672CL.CLP, SXM673.RPG, SXM673JQ.CLP, SXM673RP.PRTF*
*Document standard: Business View v2 | December 2026*