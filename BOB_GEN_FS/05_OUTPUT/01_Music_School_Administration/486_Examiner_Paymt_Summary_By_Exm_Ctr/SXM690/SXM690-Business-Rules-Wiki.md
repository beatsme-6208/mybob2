# Examiner Paymt Summary By Exm Ctr
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Examiner
Payment Summary By Exam Centre module (S486, SXM690CL / SXM690) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user request a printed summary of examiner payments for one
exam period (year/month), scoped to YMS schools, satellite schools, or both. The user does
not see the report on screen: the interactive program only collects and validates the print
request, and the controller submits a batch job that reads the exam payment records and
prints the summary (grouped by exam centre, then by exam, with sub-totals and a grand
total).

**DDS screen references:** SCRN1 (print request) -- confirmed from local read of
01_SOURCE_FILE\SXM690_Examiner_Payment_Summary_By_Exam_Ctr\SXM690FM.DSPF.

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

The Examiner Payment Summary By Exam Centre module produces a printed report of examiner
payment amounts per exam centre for a chosen exam period. The interactive screen collects:

- **Exam Period** (yyyymm) -- the month of exam records to include (mandatory);
- **Print For** -- scope: 1 = only YMS schools, 2 = only satellite schools, 3 = both YMS
  and satellite schools (mandatory);
- **Run at Date** (dd/mm/yyyy) and **Run at Time** (hh:mm:ss) -- optional; when both are
  filled the print job is scheduled to run at that date/time, otherwise it is submitted
  immediately.

On Cmd07 (Accept Print) the controller submits batch job SXM691JQ to the job queue
configured under system control 8228. The batch job opens the exam payment file restricted
to the chosen period and scope, and program SXM691 prints the summary: one detail line per
(exam centre, exam) combination with candidate count and paid amount, a sub-total per exam
centre, and a grand total. The report prints on the 132-column SXM691RP printer file.

| Property | Value |
|---|---|
| Module Name | Examiner Paymt Summary By Exm Ctr (S486) |
| Primary Program | SXM690 |
| Controller | SXM690CL |
| Screen File | SXM690FM (SCRN1) |
| Batch Chain | SXM691JQ (job CLP) -> SXM691 (print program) -> SXM691RP (printer file) |
| Primary Database File | SXMEPR -- Exam Payment records (read by the batch program) |
| Related Files | SGMEXML1 (Exam Master lookup), TBLSTR (YMS School Master), SFCSTR (Satellite School Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Examination (Examiner Payment reporting) |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Examiner Paymt Summary By Exm Ctr |
| 3 | Select the option; the system runs SXM690CL |
| 4 | SXM690CL checks the School User registration via SGM580 (minimum level 1, program name 'SXM690') |
| 5 | If authorised, SXM690 is called (year/month 0, option blank, run-at values 0) and the print-request screen opens |
| 6 | Enter the Exam Period, Print For scope, and optional Run at Date/Time, then press Cmd07 (Accept Print) |
| 7 | The controller submits batch job SXM691JQ and shows the job-queue confirmation message (MSGJOBQ 'SXM691JQ') |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM690-User-Stories.md.

- **US-001:** Secure access to the Examiner Payment Summary print request
- **US-002:** Request an examiner payment summary for one exam period and school scope
- **US-003:** Schedule the print run for a future date and time
- **US-004:** Receive confirmation that the batch print job was submitted

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this module.
The controller retrieves the IBM i user profile and calls SGM580 with the program name
'SXM690' and minimum level 1 before launching SXM690. If the check fails, the program ends
silently.

Source: SXM690CL.CLP lines 10, 34-37 (RTVUSRPRF, CALL SGM580 PARM('SCH' &ASUSR &MINLVL ...
&PRGNM ...), &MINLVL VALUE(1), &PRGNM VALUE('SXM690'), IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Exam Period Is Mandatory and Must Be a Valid Year/Month

**Rule:** The Exam Period (yyyymm) must not be blank ("Exam Year/Month must not be
blank."). The program converts it to a first-of-month date and validates the date format
via SGM525 (failure: "Year/Month must be in YYYYMM format.") and the year range via
DAT506 (failure: error message returned by DAT506 is displayed).

Source: SXM690.RPG lines 92-131 (YYMM IFEQ *ZERO -> ERR,1; DAT507 YMD->DMY; SGM525 ->
ERR,6; DAT506 -> ERROR), O-spec message table lines 281-288.

### BR-003: Print For Scope Must Be 1, 2, or 3

**Rule:** The 'Print For' option must be 1 (Only YMS Schools), 2 (Only Satellite Schools),
or 3 (Both YMS & Satellite Schools). Blank is rejected ("'Print For' must not be blank.")
and any other value is rejected ("'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both.").
The chosen description is echoed back on screen.

Source: SXM690.RPG lines 133-156 (WOPT validations, ERR,7/ERR,8, WDESC from DSC table),
O-spec message table lines 277-288.

### BR-004: Scope Is Enforced by the Batch Job's Record Selection

**Rule:** The scope filters the exam payment records in the batch job: option 1 selects
records with facility id = 000 (YMS), option 2 selects facility id >= 100 (satellite),
option 3 selects all facilities -- always restricted to the chosen exam period. The
interactive program itself reads no payment data.

Source: SXM691JQ.CLP lines 12-38 (OPNQRYF QRYSLT per &OPT over SXMEPR, KEYFLD SXPFID
SXPSTR SXPEXC SXPELV).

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

Source: SXM690.RPG lines 158-264 (XXRUND/XRUNTM both zero -> SKIP; ERR,2/3/4/5 checks;
DAT505, IDATE, DAT506, DATCHG comparisons; TIME QTIME comparison), O-spec message table
lines 282-286.

### BR-006: Cmd01 Returns, Cmd07 Submits the Print Job

**Rule:** Cmd01 (Return) sets the command key to 'KA' and ends the program without
submitting anything. Cmd07 (Accept Print) sets the command key to 'KG' and ends the
program; the controller then submits the batch job only when the key is not 'KA'.

Source: SXM690.RPG lines 82-88 (KA DO -> XCMDKY='KA', GOTO END), lines 266-272 (NKG ->
XCMDKY='KG', END); SXM690CL.CLP line 46 (IF &KEY1 *EQ 'KA' GOTO END).

### BR-007: The Print Job Runs in Batch Under a Fixed Job Name and Configured Job Queue

**Rule:** The controller looks up the job queue from system control number 8228 (MENU16)
and submits batch job SXM691JQ with the job name SXM691JQ to that queue. When a run-at
date/time was entered, the submission is scheduled (SCDDATE/SCDTIME); otherwise it runs
immediately. After submitting, the controller calls MSGJOBQ with 'SXM691JQ' to confirm the
job to the user.

Source: SXM690CL.CLP lines 50-74 (CHGVAR &CTLQS VALUE(8228), CALL MENU16, &JOBQ =
&CTLQAL, SBMJOB CMD(CALL PGM(SXM691JQ) PARM(&YYMMC &OPT)) JOB(SXM691JQ) JOBQ(&JOBQ) with
optional SCDDATE/SCDTIME, CALL MSGJOBQ 'SXM691JQ').

### BR-008: The Report Is Grouped by Exam Centre, Then by Exam

**Rule:** The batch print program reads the (filtered) exam payment records in facility /
centre / exam order. When the school changes it prints a school header context (school
short name and description), and when the exam changes it prints an exam detail line.
School names are resolved from the YMS School Master for facility id 0 records and from
the Satellite School Master otherwise; exam descriptions are resolved from the Exam Master
lookup (missing exam code leaves the description blank).

Source: SXM691.RPG lines 47-95 (READ SXMEPR loop; XFID/XSCH change -> PRTEXC/PRTSCH;
CHAINTBLSTR for SXPFID=0 else CHAINSFCSTR; XEXM change -> PRTEXC), lines 83-87 (WEXMC
CHAIN SGMEXML1 -> WEXDSC = SXMNAM).

### BR-009: Amounts Accumulate Only When the Payment-Added Flag Is Set

**Rule:** For every exam payment record the candidate count is always accumulated. The
paid amount is accumulated only when the record's payment-added flag equals 'Y', using the
record's fee amount field. No currency conversion or rounding logic appears in the staged
source.

Source: SXM691.RPG lines 89-92 (ADD SXPTCN QCNTM; SXPPAD IFEQ 'Y' ADD SXPFTT QAMTM).

### BR-010: Report Layout and Totalling

**Rule:** The report prints on the 132-column SXM691RP printer file with a page header
(user id, date/time, "For The Period" yymm, page number), a column header (Exam Centre,
Centre Description, Exam Code, Exam Description, Total Candidates, Paid Amt), detail lines
per exam per centre, a 'Sub-Total' line per centre, and a 'Grand Total' line at the end.
Page overflow reprints the header block before the next section.

Source: SXM691RP.PRTF records HDR10, HDR12, DET11, SUB10, SUM10, DET02; SXM691.RPG lines
54-57, 100-103, 142-179 (PRTSCH writes SUB10, PRTEXC writes DET11, mainline writes
SUM10, OVRFLW writes HDR10/HDR12).

### BR-011: No Interactive Database Writes

**Rule:** The interactive program performs no database writes; it only validates the print
request and returns parameters. The batch program is also read-only against SXMEPR (its
printer file SXM691RP is output-only).

Source: SXM690.RPG line 11 (FMENUCTL IF only; FSXM690FMCF WORKSTN); SXM691.RPG lines
9-17 (all files input except FSXM691RPO PRINTER output).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Paymt Summary By Exm Ctr] --> B{SGM580 School User check, minimum level 1, program SXM690}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM690 called, SCRN1 print request opens]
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
    N --> O[SBMJOB SXM691JQ scheduled or immediate]
    O --> P[MSGJOBQ confirmation for SXM691JQ]
    O -.batch.-> Q[SXM691JQ opens SXMEPR filtered by period and scope]
    Q --> R[SXM691 prints summary by exam centre with sub-totals and grand total on SXM691RP]
```

Narrative:

1. SXM690CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SXM690 shows the print-request screen (SCRN1). The user enters the Exam Period, the
   Print For scope, and optionally a Run at Date/Time.
3. On Cmd07 the program validates everything, sets the command key to 'KG', and returns;
   Cmd01 returns with 'KA' and the controller does nothing further.
4. The controller resolves the target job queue (system control 8228) and submits batch
   job SXM691JQ (scheduled if a run-at date/time was given), then calls MSGJOBQ to confirm.
5. In batch, SXM691JQ restricts SXMEPR to the period and facility scope via OPNQRYF and
   calls SXM691, which prints the examiner payment summary with sub-totals and a grand
   total on printer file SXM691RP.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM690' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Exam Period (Enter) | Not blank; valid yyyymm date format; valid year range | "Exam Year/Month must not be blank." / "Year/Month must be in YYYYMM format." / DAT506 message |
| V-003 | SCRN1 | Print For (Enter) | Not blank; must be 1, 2, or 3 | "'Print For' must not be blank." / "'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both." |
| V-004 | SCRN1 | Run at Date (Enter) | Valid date (IDATE); valid year (DAT506); not before current date | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-005 | SCRN1 | Run at Time (Enter) | Not 0 when a date is given; within 00:00:00-23:59:59 with seconds/minutes <= 59; if date is today, later than current time | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

Error messages are held in a compile-time array (ERR, 10 elements, 60 characters each);
the eight message texts are listed in section 10.

---

## 7. Data Entities

### Exam Payment Record (SXMEPR)

**Purpose:** The central data store for this module's report. Each record holds one
examiner payment amount for an exam period. Fields confirmed from usage: Exam Period
(SXPPER), Facility Id (SXPFID; 0 = YMS, >= 100 = satellite), School/Centre Number
(SXPSTR), Exam Code (SXPEXC), Exam Level (SXPELV), Candidate Count (SXPTCN),
Payment-Added Flag (SXPPAD), Fee Amount (SXPFTT). Complete layout: Unable to determine
from source code (SXMEPR file source is not staged). Read-only in this module.

### Exam Master Lookup (SGMEXML1)

**Purpose:** Resolves the exam code to the exam name (SXMNAM) printed beside each detail
line. A missing exam code leaves the description blank (no error). Not staged.

### YMS School Master (TBLSTR) and Satellite School Master (SFCSTR)

**Purpose:** Resolve the facility/centre number to the printed centre short name and
description. TBLSTR is used when facility id = 0; SFCSTR (keyed on facility id + centre
number) otherwise. Neither is staged.

### System Control (MENUCTL / MENU16 control 8228)

**Purpose:** MENUCTL supplies screen header/footer text (read-only, staged in
_SUBPROGRAMS). System control number 8228 supplies the target job queue name for the batch
print job, read by the controller via MENU16.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by SXM690CL | Available (SCSRC) |
| MENU16 | System control lookup (control 8228 -> job queue) | Available (CTLSRC) |
| MSGJOBQ | Confirmation message for submitted job SXM691JQ | Available (CTLSRC) |
| SXM691JQ | Batch job CLP: OPNQRYF filter + call SXM691 | Available (staged in the same folder) |
| SXM691 | Batch print program: reads SXMEPR, prints summary | Available (staged in the same folder) |
| DATGET / DATCHG / DAT505 / DAT506 / DAT507 / DAT508 / IDATE | Date utilities (current date, format conversion, validation) | Available (CTLSRC) |
| SGM525 | Date format validation | Unable to determine from source code (not found in staging) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMEPR | Read (batch; OPNQRYF-filtered) | Primary entity; not staged |
| SGMEXML1 | Read (chain, exam name) | Not staged |
| TBLSTR | Read (chain, YMS school name) | Not staged |
| SFCSTR | Read (chain, satellite school name) | Not staged |
| MENUCTL | Read | Staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM690' from SXM690CL |
| Access level | Hardcoded as 1 in SXM690CL; changing it requires a source change |
| Write authority | None -- interactive and batch programs are read-only against database files |
| Batch execution | The print runs under job user SXM691JQ; the batch CLP performs no further authorisation check |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 10 elements, 60 characters each);
eight are assigned/defined in the staged source.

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
| Primary file definitions missing | SXMEPR, SGMEXML1, TBLSTR, SFCSTR sources are not staged; full layouts and key structures cannot be confirmed. | BR-008, BR-009 |
| SGM525 not staged | The date-format validator called for period validation is not in the source mirror; its exact acceptance rules cannot be confirmed. | BR-002 |
| Field semantics inferred | Meanings of SXPPAD ('payment added' flag) and SXPFTT (fee amount) are inferred from usage in SXM691; the file layout would confirm them. | BR-009 |
| Report totals semantics | Whether SXPTCN counts candidates or sessions, and whether amounts are per-exam-level, is not provable from the staged source. | BR-009 |
| Job queue dependency | The target job queue comes from system control 8228; if that control record is missing or wrong, submission behaviour is Unable to determine from source code. | BR-007 |
| Source header typo | SXM690.RPG header comment says "PROGRAM NAME : SPM690"; the member is SXM690 (noted, not a behaviour). | -- |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions** (SXMEPR, SGMEXML1, TBLSTR, SFCSTR) before
   migration; the payment data model cannot be rebuilt from staging alone.
2. **Replace the OPNQRYF + shared-record read pattern** with a parameterised query in the
   target platform.
3. **Make the job queue configurable per environment** instead of reading system control
   8228 at run time.
4. **Add job monitoring.** Submission is confirmed only by MSGJOBQ; there is no staged
   mechanism to report batch print failures back to the requester.
5. **Replace shared date utilities** (DATGET, DATCHG, DAT505-508, IDATE) with native IBM i
   or platform date handling.
6. **Consider on-screen preview.** The module is submit-only; a preview option would
   remove the round trip through the print queue.

---

*End of SXM690 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM690_Examiner_Payment_Summary_By_Exam_Ctr\SXM690FM.DSPF*
*Business rules traced to local staged source: SXM690.RPG, SXM690CL.CLP, SXM691.RPG, SXM691JQ.CLP, SXM691RP.PRTF*
*Document standard: Business View v2 | December 2026*