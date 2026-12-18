# SXM672 -- Exam Royalty Summary By Exam Ctr
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Exam Royalty Summary By Exam Centre module (S487) lets an authorised School User
request a printed summary of exam royalties payable for one exam period (year/month),
scoped to YMS schools, satellite schools, or both. The interactive program (SXM672 on
screen SXM672FM, titled "Exam Royalty Payable Summary By Exam Ctr") only collects and
validates the print request; the controller (SXM672CL) then submits batch job SXM673JQ,
which restricts the exam payment file (SXMEPR) to the chosen period and facility scope and
to records with a non-zero royalty candidate count, and calls the print program SXM673.
SXM673 prints the summary on the 132-column printer file SXM673RP: detail lines per
(exam centre, exam) with royalty counts/amounts in three bands (exam level 11-13, exam
level 6-10, and the overall total band), each with its currency code, plus sub-totals per
centre and a grand total.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM672CL.CLP | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ | Controller: auth, job submission |
| SXM672.RPG | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ | Interactive print-request screen program |
| SXM672FM.DSPF | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ | Print-request screen (SCRN1) |
| SXM673JQ.CLP | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ | Batch job CLP: OPNQRYF filter + call SXM673 |
| SXM673.RPG | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ | Batch print program |
| SXM673RP.PRTF | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ | Printer file (HDR10/HDR12/DET11/SUB10/SUM10/DET02) |

### 1.2 Scope

In scope: the print-request screen and its validation, the controller's job submission
pattern, and the batch report logic. Out of scope: the SXMEPR/TBLSTR/SFCSTR file
definitions (not staged), SGM525 (not staged), and any menu configuration data.

---

## 2. Program Overview

### 2.1 SXM672CL (Controller, CLP)

Identical pattern to the sibling SXM690CL controller (verified by diff: only program names
differ):

- Retrieves the signed-on user profile (RTVUSRPRF) and calls SGM580 with type 'SCH',
  minimum level 1, and PRGNM 'SXM672'; on any cancel code other than 'OK' the program ends.
- Calls SXM672 with parameters: year/month, print option, run-at date, run-at time,
  command key.
- If the command key returns as 'KA' (Cmd01 Return), the controller ends without action.
- Otherwise it reads system control 8228 via MENU16 to obtain the target job queue and
  submits batch job SXM673JQ (JOB name SXM673JQ) -- scheduled with SCDDATE/SCDTIME when
  both run-at values are non-zero, otherwise immediately.
- Calls MSGJOBQ with 'SXM673JQ' to confirm the submission, then ends.

### 2.2 SXM672 (Interactive RPG)

- Header comment reads "PROGRAM NAME : SPM672" (source typo; member is SXM672), written
  14/12/2015 by TAYLH, "Print Sch Exam Royalty Summary by ExamCentre"; modification
  030417 "Chg sch to exam centre for report".
- Files: SXM672FM (WORKSTN, output), MENUCTL (input).
- Initialisation: reads MENUCTL, gets the system date via DATGET/DATCHG/DAT508/DAT507,
  derives the current yyyymm, and pre-fills the run-at date parameter with today's date.
- Screen loop (START tag): formats SCRN1; Cmd01 sets the command key 'KA' and ends. The
  entered year/month, option, and run-at values are validated (sections 6 and 10); any
  failure writes an error message and redisplays the screen.
- On successful validation with Cmd07, the command key is set to 'KG' and the program ends.

### 2.3 SXM672FM (Display File)

Same layout as the sibling module's screen (verified by diff: only titles/ids/dates
differ): record SCRN1, 24x80, title "Exam Royalty Payable Summary By Exam Ctr" at row 2,
program id 'SXM672' at row 1. Fields: system date, Exam Period (6Y 0, edit code Z,
"(yyyymm)"), Print For (1A) with description echo and the three choices, Run at Date
(8Y 0, "(dd/mm/yyyy)"), Run at Time (6Y 0, "(hh:mm:ss)"), red error line at row 20.
Function keys CF01/CF07/CF02; footer "Cmd 01 = Return", "Cmd 07 = Accept Print".

### 2.4 SXM673JQ (Batch Job CLP)

- Parameters: year/month (char 6) and option.
- Builds a query selection string over SXMEPR per option -- every variant also requires
  SXPYSC (royalty candidate count) non-zero:
  - Option 1: SXPPER = period AND SXPFID = 000 AND SXPYSC <> 0
  - Option 2: SXPPER = period AND SXPFID >= 100 AND SXPYSC <> 0
  - Option 3: SXPPER = period AND SXPYSC <> 0
- Overrides SXMEPR (share *YES), opens it with OPNQRYF (key fields SXPFID, SXPSTR, SXPEXC,
  SXPELV, open id SXMEPR1), calls SXM673 with the numeric year/month, then ends.

### 2.5 SXM673 (Batch Print Program)

- Header: created 20/10/2015 by TAYLH, "Exam Royalty Payable Reports"; note the header
  says "Program Name : SXM656" -- a copy/paste remnant; the member is SXM673. Modification
  history in the header: 030417 "Chg sch to exam centre for report"; 291021 field-size
  changes (QAMTA/QAMTB from 7,2 to 8,2; QAMTM from 7,2 to 9,2).
- Files: MENUCTL, TBLSTR (keyed), SFCSTR (keyed), SXMEPR (input), SXM673RPO (printer).
  There is NO exam master file -- the exam code prints as stored.
- Reads the (overridden/filtered) SXMEPR sequentially. Break handling: on a change of
  facility id or centre number it closes out the previous exam total and centre sub-total;
  on a change of exam code it closes out the previous exam total. Centre descriptions come
  from TBLSTR (facility 0) or SFCSTR (otherwise).
- Accumulation per record (royalty bands):
  - Exam level 11-13 AND royalty amount <> 0: add royalty count (SXPYSC) to band-A count,
    royalty amount (SXPYTT) to band-A amount (8,2); band-A currency = SXPYCR.
  - Exam level 6-10 AND royalty amount <> 0: add to band B; band-B currency = SXPYCR.
  - Royalty amount <> 0 (any level): add to the total band (9,2); total currency = SXPYCR.
- PRTSCH/PRTEXC: sub-total and grand-total currency fields are set from the last
  contributing record only when the group amount is non-zero, otherwise blanked.
- Output: DET11 per (centre, exam); SUB10 per centre; SUM10 grand total at end of file;
  HDR10/HDR12 reprinted on page overflow (indicator 01).

### 2.6 SXM673RP (Printer File)

- 132-column report (create-parameter comment: *SCS, TEXT 'Exam Royalty Payable Summary'):
  HDR10 page header (user id, control text, date/time, "For The Period" yyyymm, page
  number), HDR12 column header (Exam Centre | Centre Description | Exam Code | three
  Count/Royalty/currency groups), DET11 detail (total band highlighted), SUB10 'Sub-Total'
  line, SUM10 'Grand Total' line, DET02 blank spacer line.

---

## 3. Functional Specification

### 3.1 Print Request Screen (SCRN1)

The user enters: Exam Period (yyyymm, mandatory), Print For (1/2/3, mandatory), and
optionally Run at Date (dd/mm/yyyy) and Run at Time (hh:mm:ss). Cmd01 returns without
action; Cmd07 accepts the request.

### 3.2 Validation and Return

Every Enter re-validates: period (not blank, valid date format, valid year range), option
(not blank, 1/2/3), and -- when a run-at date/time is given -- date existence, year range,
not-before-today, and time range/future rules. Failures display the mapped message on the
error line and redisplay the screen. Success with Cmd07 returns command key 'KG' to the
controller; Cmd01 returns 'KA'.

### 3.3 Job Submission

On 'KG' the controller reads the job queue from system control 8228 (MENU16), submits job
SXM673JQ (scheduled when both run-at values are non-zero, otherwise immediate), and calls
MSGJOBQ 'SXM673JQ' to confirm.

### 3.4 Batch Report Production

SXM673JQ filters SXMEPR by period, facility scope, and non-zero royalty candidate count,
and calls SXM673, which streams the records in key order and prints the royalty summary
described in section 15.

---

## 4. Logical Application Structure

```
Menu
  -> SXM672CL (controller)
       -> SGM580        (School User auth, MINLVL=1, PRGNM='SXM672')
       -> SXM672        (print-request screen; returns KA/KG + run-at values)
       -> MENU16        (system control 8228 -> job queue)
       -> SBMJOB SXM673JQ (immediate or SCDDATE/SCDTIME)
            -> SXM673JQ  (OPNQRYF over SXMEPR; period + facility + royalty-count filter)
                 -> SXM673 (reads filtered SXMEPR; prints SXM673RP)
       -> MSGJOBQ       (confirmation 'SXM673JQ')
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM672CL authenticates via SGM580; failure ends silently.
2. SXM672 opens SCRN1; the user enters period, scope, and optional run-at values.
3. Cmd01 exits with 'KA' (no submission). Cmd07 validates everything; failures redisplay
   the screen with the mapped error message.
4. On success the controller reads the job queue (control 8228) and submits SXM673JQ.
5. MSGJOBQ confirms the submission to the user.
6. In batch, SXM673JQ overlays SXMEPR with the period/scope/royalty-count query and calls
   SXM673, which prints the royalty summary with level bands, sub-totals, and grand total.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

Interactive program (SXM672) -- identical decision table to the sibling module:

| Decision | Condition | True | False |
|---|---|---|---|
| Auth gate | SGM580 CANCOD = 'OK' | Call SXM672 | End silently |
| Return vs submit | Command key = 'KA' | End (no submission) | Continue to submission |
| Period blank | YYMM = 0 | ERR,1; redisplay | Convert to first-of-month date and validate |
| Period format | SGM525 returns 'Y' | ERR,6; redisplay | Continue |
| Period year | DAT506 returns 'Y' | Show DAT506 message; redisplay | Continue |
| Option blank | WOPT = blank | ERR,7; redisplay | Continue |
| Option value | WOPT not in 1/2/3 | ERR,8; redisplay | Set WDESC description; continue |
| Run-at skip | Run-at date = 0 AND time = 0 | Skip to submit | Validate run-at |
| Run-at date blank | Date = 0 (time given) | ERR,2; redisplay | IDATE + DAT506 + not-before-today checks |
| Run-at date past | Date < current date | ERR,3; redisplay | Continue |
| Run-at time zero | Time = 0 (date given) | ERR,4; redisplay | Range check 0..235959, minutes/seconds <= 59 |
| Today's time passed | Date = today AND time < current time | ERR,5; redisplay | Continue to submit |

Batch program (SXM673) accumulation decisions:

| Decision | Condition | Action |
|---|---|---|
| Centre change | Facility id or centre number differs from previous record | Close exam line (if data seen), close centre sub-total, resolve new centre names |
| Exam change | Exam code differs from previous record | Close previous exam line (if data seen), start new exam context |
| Band A | Level 11-13 AND royalty amount <> 0 | Add count/amount to band A; set band-A currency |
| Band B | Level 6-10 AND royalty amount <> 0 | Add count/amount to band B; set band-B currency |
| Total band | Royalty amount <> 0 | Add count/amount to total band; set total currency |
| Sub-total currency | Group amount <> 0 | Set from last record's currency; else blank |
| Page overflow | Indicator 01 on | Write HDR10 + HDR12, reset indicator |

---

## 7. State Transitions

The module is stateless between sessions; within a session the screen cycles:

| State | Trigger | Next State |
|---|---|---|
| Screen shown (initial) | Enter with invalid data | Screen shown with error message |
| Screen shown (with error) | Corrected Enter | Validation passed -> ready to submit |
| Ready to submit | Cmd07 | Controller submits job -> module ends |
| Any state | Cmd01 | Module ends (command key 'KA') |

No database state changes anywhere in the module.

---

## 8. Business Rules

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

## 9. User Stories

### US-001 | Secure access to the Exam Royalty Summary print request

**As a** school administration user
**I want to** open the Exam Royalty Summary By Exam Ctr module only if I am a registered
School User with sufficient access level
**So that** royalty data can only be requested by authorised staff.

**Acceptance Criteria:**

- [ ] SXM672CL retrieves the signed-on user profile and calls SGM580 with type 'SCH',
      minimum level 1, and program name 'SXM672'.
- [ ] If SGM580 returns a cancel code other than 'OK', the module ends silently and no
      screen is shown.
- [ ] If authorised, SXM672 is called and screen SCRN1 opens.

Source: SXM672CL.CLP (SGM580 gate pattern, &PRGNM VALUE('SXM672'), &MINLVL VALUE(1)).

### US-002 | Request a royalty summary for one exam period and school scope

**As a** school administration user
**I want to** request the royalty payable summary for a specific exam period, limited to
YMS schools, satellite schools, or both
**So that** I can obtain royalty totals scoped to the schools I am responsible for.

**Acceptance Criteria:**

- [ ] The screen requires Exam Period in yyyymm format; a blank entry is rejected with
      "Exam Year/Month must not be blank."
- [ ] An invalid period is rejected with "Year/Month must be in YYYYMM format." or the
      year-range message from the date validation utility.
- [ ] 'Print For' must be 1 (Only YMS Schools), 2 (Only Satellite Schools), or 3 (Both);
      blank or other values are rejected with the corresponding message.
- [ ] On Cmd07 (Accept Print) the controller submits batch job SXM673JQ; the batch job
      selects exam payment records for the entered period with facility id = 000 for
      option 1, facility id >= 100 for option 2, no facility filter for option 3 -- and in
      every case only records with a non-zero royalty candidate count.
- [ ] Cmd01 (Return) exits without submitting any job.

Source: SXM672.RPG lines 84-157; SXM672CL.CLP (submission block); SXM673JQ.CLP lines
12-38 (selection strings include "(SXPYSC *NE 0)").

### US-003 | Schedule the print run for a future date and time

**As a** school administration user
**I want to** optionally schedule the print run at a specific date and time
**So that** the report is produced at a convenient moment (for example overnight).

**Acceptance Criteria:**

- [ ] Leaving both Run at Date and Run at Time blank submits the job immediately.
- [ ] A Run at Time without a Run at Date is rejected ("Invalid Run at Date entered.").
- [ ] A Run at Date before the current date is rejected ("Run at Date cannot be before
      Current Date."); a non-existent date is rejected with the same invalid-date message.
- [ ] A Run at Time of 0 with a date given is rejected ("Run at Time can only be 0 if the
      Run at Date is blank."); a time outside 00:00:00-23:59:59 is rejected ("Invalid Run
      at Time entered."); if the date is today the time must be later than the current
      system time.
- [ ] When both are filled, the SBMJOB carries SCDDATE/SCDTIME so the job is scheduled.

Source: SXM672.RPG lines 158-265; SXM672CL.CLP (SBMJOB with SCDDATE/SCDTIME branch).

### US-004 | Receive a royalty summary report with level-band totals

**As a** finance/royalty user
**I want to** receive a printed royalty summary showing counts and amounts per exam level
band, per exam centre and exam, with sub-totals and a grand total
**So that** I can process royalties payable to examiners.

**Acceptance Criteria:**

- [ ] After submission, the controller calls MSGJOBQ with 'SXM673JQ' to confirm the job.
- [ ] The batch program reads the filtered records and prints one detail line per
      (exam centre, exam): centre short name and description, exam code, then three
      Count/Royalty/currency groups -- band A (exam level 11-13), band B (exam level
      6-10), and the total band (all records with a non-zero royalty amount, highlighted).
- [ ] A 'Sub-Total' line prints per exam centre and a 'Grand Total' line at the end.
- [ ] Centre names resolve from the YMS School Master (facility 0) or the Satellite School
      Master (facility >= 100); a chain miss leaves the names blank without aborting.
- [ ] The business meaning of the two level bands is Unable to determine from source code.

Source: SXM673.RPG lines 50-111, 179-253; SXM673RP.PRTF records HDR10, HDR12, DET11,
SUB10, SUM10.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Royalty Summary By Exam Ctr (SXM672CL / SXM672 + batch chain SXM673JQ / SXM673)
> **Physical Files:** SXMEPR, TBLSTR, SFCSTR, MENUCTL (none of the first three staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Payment Record | SXMEPR | Unable to determine from source code | Period + Facility Id + Centre + Exam Code + Exam Level (OPNQRYF key order in SXM673JQ) | Primary data source for the report; read-only, filtered by period, facility scope, and non-zero royalty candidate count |
| YMS School Master | TBLSTR | Unable to determine from source code | School/Centre Number (chained on SXPSTR when facility id = 0) | Centre short name and description for YMS records |
| Satellite School Master | SFCSTR | Unable to determine from source code | Facility Id + Centre Number (KLIST SXPFID+SXPSTR) | Centre short name and description for satellite records |
| System Control | MENUCTL | Unable to determine from source code | Control number | Screen/report header text; control 8228 supplies the batch job queue |

Note: unlike the sibling Examiner Payment Summary (SXM691), this module does NOT read the
exam master lookup -- the exam code is printed as stored.

### 9A.2 Entity Definitions

#### 9A.2.1 Exam Payment Record (SXMEPR)

**Purpose:** The central data store. Each record holds royalty candidate counts and royalty
amounts for an exam period at an exam centre, per exam level. Read-only in this module;
the batch program reads it through an OPNQRYF overlay restricted to the chosen period,
facility scope, and non-zero royalty candidate count.

> **Gap:** the SXMEPR file definition is not staged. Fields below are confirmed from usage
> only; the complete layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Exam Period | SXPPER | Numeric (6) | Year/month of the exam records (selection key) |
| Facility Id | SXPFID | Numeric (3) | 0 = YMS school, >= 100 = satellite school (selection key) |
| Centre Number | SXPSTR | Numeric | Exam centre / school number within the facility (selection key) |
| Exam Code | SXPEXC | Character (8) | Exam identifier (selection key; printed as stored) |
| Exam Level | SXPELV | Numeric | Exam level; bands 11-13 and 6-10 drive the two count/amount columns (selection key) |
| Royalty Candidate Count | SXPYSC | Numeric | Selection requires non-zero; accumulated per band |
| Royalty Amount | SXPYTT | Numeric | Accumulated per band when non-zero |
| Currency Code | SXPYCR | Character (3) | Printed beside each band amount |

#### 9A.2.2 YMS School Master (TBLSTR)

**Purpose:** Supplies the centre short name and description for records with facility id 0.
Chained on the centre number field (SXPSTR). Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| School Name | STRNAM | Character | Printed as Centre Description |
| School Short Name | STSHRT | Character | Printed as Exam Centre |

#### 9A.2.3 Satellite School Master (SFCSTR)

**Purpose:** Supplies the centre short name and description for satellite records. Chained
on Facility Id + Centre Number. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Location Description | SFLOCD | Character | Printed as Centre Description |
| School Short Name | SFLOSN | Character | Printed as Exam Centre |

#### 9A.2.4 System Control (MENUCTL)

**Purpose:** Screen header/footer text for the interactive screen and the report header
(REFFLD RMENUCTL/CTLCTR in SXM673RP). System control number 8228 holds the batch job queue
name, read by the controller via MENU16. File definition not staged; usage patterns staged
in the module sources.

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Record | YMS School Master | SXMEPR -> TBLSTR | Many-to-one | Confirmed (usage) | Facility id 0 records chain the YMS school master on the centre number; miss = blank names. |
| R-002 | Exam Payment Record | Satellite School Master | SXMEPR -> SFCSTR | Many-to-one | Confirmed (usage) | Other records chain the satellite school master on facility id + centre number; miss = blank names. |
| R-003 | System Control | Exam Payment Record (batch) | MENUCTL/MENU16 -> SXMEPR job | n/a (configuration) | Confirmed | Control 8228 supplies the job queue for the batch print of the payment records. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Two-stage execution | Interactive (SXM672) only collects and validates; all data reading and printing happens in batch job SXM673JQ. |
| OPNQRYF filtering | Period, facility scope, and "royalty count non-zero" are enforced by a query overlay on SXMEPR (share *YES), keyed on facility, centre, exam, level. |
| Level bands | Band A = exam level 11-13, band B = exam level 6-10, total band = every record with a non-zero royalty amount; band business meanings not documented in source. |
| Currency carry | Band currency comes from the contributing record; sub-total/grand-total currency is set from the last record of a non-zero-amount group only. |
| No exam-name lookup | The exam code prints as stored; no exam master chain exists in SXM673. |
| No writes | Neither stage writes to any database file; the printer file is the only output. |

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_RECORD {
        numeric ExamPeriod "SXPPER, yyyymm"
        numeric FacilityId "SXPFID, 0=YMS 100+=satellite"
        numeric CentreNumber "SXPSTR"
        string ExamCode "SXPEXC, printed as stored"
        numeric ExamLevel "SXPELV, bands 11-13 and 6-10"
        numeric RoyaltyCount "SXPYSC, selection requires non-zero"
        numeric RoyaltyAmount "SXPYTT"
        string CurrencyCode "SXPYCR, printed per band"
    }
    YMS_SCHOOL_MASTER {
        numeric CentreNumber "key, chained on SXPSTR"
        string SchoolName "STRNAM"
        string SchoolShortName "STSHRT"
    }
    SATELLITE_SCHOOL_MASTER {
        numeric FacilityId "part of key"
        numeric CentreNumber "part of key"
        string LocationDescription "SFLOCD"
        string SchoolShortName "SFLOSN"
    }
    SYSTEM_CONTROL {
        numeric ControlNumber "8228 = batch job queue"
    }
    EXAM_PAYMENT_RECORD }o--|| YMS_SCHOOL_MASTER : "facility 0 records resolve centre name"
    EXAM_PAYMENT_RECORD }o--|| SATELLITE_SCHOOL_MASTER : "facility 100+ records resolve centre name"
    SYSTEM_CONTROL ||--|| EXAM_PAYMENT_RECORD : "control 8228 supplies job queue for the batch print"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM672' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Exam Period (Enter) | Not blank; valid yyyymm date format; valid year range | "Exam Year/Month must not be blank." / "Year/Month must be in YYYYMM format." / DAT506 message |
| V-003 | SCRN1 | Print For (Enter) | Not blank; must be 1, 2, or 3 | "'Print For' must not be blank." / "'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both." |
| V-004 | SCRN1 | Run at Date (Enter) | Valid date (IDATE); valid year (DAT506); not before current date | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-005 | SCRN1 | Run at Time (Enter) | Not 0 when a date is given; within 00:00:00-23:59:59 with seconds/minutes <= 59; if date is today, later than current time | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Print request | Screen transaction | Captures period, scope, optional schedule; returns KA/KG |
| Batch job SXM673JQ | Submitted job | Filters and prints the royalty summary |
| Exam royalty summary | Printed report | Per-centre, per-exam three-band totals with sub/grand totals |

---

## 12. Database Analysis

### 12.1 SXMEPR (Exam Payment Record)

Read-only in batch via OPNQRYF overlay. Selection: SXPPER = period; SXPFID = 000 / >= 100 /
any per option; SXPYSC <> 0 always. Key order used: SXPFID, SXPSTR, SXPEXC, SXPELV. Fields
used: SXPPER, SXPFID, SXPSTR, SXPEXC, SXPELV, SXPYSC, SXPYTT, SXPYCR. Full layout: Unable
to determine from source code (file not staged).

> **Figure 4 -- ERD** (see section 9A.5 for the mermaid source)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 TBLSTR (YMS School Master)

Keyed read on the centre number for facility-0 records; fields STRNAM (description) and
STSHRT (short name) printed. Not staged.

### 12.3 SFCSTR (Satellite School Master)

Keyed read on facility id + centre number; fields SFLOCD (description) and SFLOSN (short
name) printed. Not staged.

### 12.4 MENUCTL (System Control)

Read by both stages for screen/report header text; control 8228 read by the controller via
MENU16 for the job queue. File definition not staged.

---

## 13. Data Flow

1. User keystrokes -> SXM672 validation -> command key + (adjusted) run-at values ->
   SXM672CL.
2. SXM672CL -> MENU16 (control 8228) -> job queue name.
3. SXM672CL -> SBMJOB(SXM673JQ, parameters = period char + option).
4. SXM673JQ -> OPNQRYF selection string -> SXMEPR overlay -> SXM673 (period numeric).
5. SXM673 -> SXMEPR read loop -> band accumulators -> SXM673RP printer records.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (SXM672FM)

Same layout as the sibling module (verified by diff): program id 'SXM672' row 1; title
"Exam Royalty Payable Summary By Exam Ctr" row 2; system date row 1 col 70; time row 2
col 70; Exam Period row 7 col 30 ("(yyyymm)"); Print For row 9 col 30 with description
echo row 9 col 38 and the three blue choice lines rows 11-13; Run at Date row 16 col 38
("(dd/mm/yyyy)"); Run at Time row 18 col 38 ("(hh:mm:ss)"); red error line row 20 col 11;
menu control fields rows 1/21; CF01/CF07/CF02 with footer "Cmd 01 = Return" / "Cmd 07 =
Accept Print".

---

## 15. Reports

### 15.1 Exam Royalty Payable Summary By Exam Centre (SXM673RP)

- 132-column report (*SCS per the create-parameter comment; TEXT 'Exam Royalty Payable
  Summary').
- HDR10: user id, control text, date, time, "For The Period" yyyymm, page number.
- HDR12: column headers -- Exam Centre | Centre Description | Exam Code | then three
  Count/Royalty groups (band A, band B, total) each with a currency column.
- DET11: one line per (centre, exam): centre short name, centre description, exam code,
  band-A count/amount/currency, band-B count/amount/currency, total count/amount/currency
  (total band highlighted).
- SUB10: 'Sub-Total' line per centre with all six band values plus currencies.
- SUM10: 'Grand Total' line with rule lines above and below.
- DET02: blank spacer lines between sections.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM672CL | SGM580 | School User auth (SCH, MINLVL=1, PRGNM='SXM672') | Available (SCSRC) |
| SXM672CL | SXM672 | Print-request screen | Available (staged, same folder) |
| SXM672CL | MENU16 | System control 8228 -> job queue | Available (CTLSRC) |
| SXM672CL | SXM673JQ (via SBMJOB) | Batch print job | Available (staged, same folder) |
| SXM672CL | MSGJOBQ | Submission confirmation | Available (CTLSRC) |
| SXM672 | DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE | Date retrieval/conversion/validation | Available (CTLSRC) |
| SXM672 | SGM525 | Date format validation | Not found |
| SXM673JQ | SXM673 | Print program | Available (staged, same folder) |
| SXM673 | DAT507, DAT508 | Date conversion for report header | Available (CTLSRC) |

### 16.2 Display Files

| File | Records | Used by |
|---|---|---|
| SXM672FM | SCRN1 | SXM672 (EXFMT) |

---

## 17. Error Handling

- Interactive validation errors are displayed on the SCRN1 error line (red,
  high-intensity) and the screen redisplays; no program abort.
- Auth failure ends the controller silently (no message in source).
- No monitor/block boundaries or batch error handling are present in the staged source;
  batch failure reporting is Unable to determine from source code.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 with MINLVL=1 and PRGNM='SXM672' from SXM672CL |
| Access level | Hardcoded 1 in SXM672CL |
| Write authority | None -- all database access is read-only |
| Batch | No further authorisation inside SXM673JQ/SXM673; runs under the submitted job |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM672CL controller]
    CLP --> AUTH[SGM580 auth gate]
    CLP --> RPG[SXM672 interactive screen program]
    RPG --> DATEUTILS[DATGET DATCHG DAT505 DAT506 DAT507 DAT508 IDATE SGM525]
    CLP --> M16[MENU16 control 8228]
    CLP --> JOB[SBMJOB SXM673JQ]
    JOB --> JQCLP[SXM673JQ batch CLP]
    JQCLP --> PRINT[SXM673 print program]
    PRINT --> PRTF[SXM673RP printer file]
    CLP --> MSG[MSGJOBQ confirmation]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM672CL | Controller |
| 1 | SXM672 | Interactive screen |
| 1 | SXM673JQ | Batch job entry |
| 2 | SXM673 | Batch print |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM672CL] --> RPG[SXM672]
    CLP --> M16[MENU16]
    CLP --> MSGJOBQ[MSGJOBQ]
    CLP --> SGM580[SGM580]
    RPG --> DSPF[SXM672FM SCRN1]
    RPG --> MENUCTL[MENUCTL]
    RPG --> DAT[Date utilities]
    JQCLP[SXM673JQ] --> SXM673[SXM673]
    SXM673 --> SXMEPR[(SXMEPR)]
    SXM673 --> TBLSTR[(TBLSTR)]
    SXM673 --> SFCSTR[(SFCSTR)]
    SXM673 --> PRTF[SXM673RP]
```

---

## 21. Logical Architecture

- Presentation layer: SXM672FM SCRN1 driven by SXM672 (OPM RPG, fixed-format).
- Control layer: SXM672CL (CLP) -- auth, parameter passing, job submission.
- Batch layer: SXM673JQ (query overlay) + SXM673 (report generator).
- Data layer: SXMEPR (primary), TBLSTR/SFCSTR (school lookup), MENUCTL (control).
- The two layers communicate only through SBMJOB parameters (period char, option char).

---

## 22. Diagram Index

| Figure | File | Location in this doc |
|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | Sections 12.1 and 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- SXM672 is a single-screen validation loop, byte-for-byte the same pattern as the sibling
  SXM690 (diff confirms only names/titles differ).
- SXM673 uses classic control-break accumulation over a keyed sequential read of the
  OPNQRYF overlay, with three parallel band accumulator sets (A/B/total) and currency
  carry logic.

### 23.2 Notable Patterns

- Submit-to-batch pattern shared by the S486/S487/S488 family.
- Facility id convention: 0 = YMS, >= 100 = satellite.
- SXM673JQ's selection adds "SXPYSC *NE 0" to every option -- a report-level data filter
  that the interactive program neither knows nor controls.
- The 291021 modification in the SXM673 header widened the amount fields (QAMTA/QAMTB to
  8,2; QAMTM to 9,2) -- evidence that royalty totals outgrew their original widths.

### 23.3 Missing Documentation

- SXMEPR, TBLSTR, SFCSTR, MENUCTL file definitions are not staged.
- SGM525 is not in the source mirror.
- The meaning of exam level bands 11-13 / 6-10 and the currency code domain is not
  documented in the staged source.
- Menu option number for this module is not confirmed from source code.

### 23.4 Commented-out / removed code

- SXM673.RPG lines 92, 101, 108: the old 7,2-position ADD lines are commented out with
  the "29101C" modification marker and replaced by the 8,2/9,2 lines (93, 102, 109).
  Noted here per the commented-code rule; behaviour is the replacement lines.
- SXM673.RPG header says "Program Name : SXM656" -- copy/paste remnant from the Exam
  Royalty Payable Reports program; the member is SXM673.
- SXM672.RPG header says "PROGRAM NAME : SPM672" -- source typo; member is SXM672.
- No other column-7 '-' commented-out blocks were found in the staged members.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SXMEPR | Exam payment records (primary, read) | Not found |
| TBLSTR | YMS school master (read) | Not found |
| SFCSTR | Satellite school master (read) | Not found |
| MENUCTL | System control / screen text (read) | Available (staged in _SUBPROGRAMS usage) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SXM672CL | Controller | Available |
| SXM672 | Interactive screen program | Available |
| SXM673JQ | Batch job CLP | Available (staged in the same folder) |
| SXM673 | Batch print program | Available (staged in the same folder) |
| SGM580 | Auth gate | Available (SCSRC) |
| MENU16 | Control lookup | Available (CTLSRC) |
| MSGJOBQ | Job confirmation | Available (CTLSRC) |
| DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE | Date utilities | Available (CTLSRC) |
| SGM525 | Date format validation | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM672FM | Available (staged) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SXM673RP | Available (staged) |

### A.5 Summary

4 database files (3 not staged), 12+ utility programs (1 not found: SGM525), 1 display
file, 1 printer file.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM672CL.CLP | 75 | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ |
| SXM672.RPG | 291 | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ |
| SXM672FM.DSPF | 73 | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ |
| SXM673JQ.CLP | 42 | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ |
| SXM673.RPG | 265 | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ |
| SXM673RP.PRTF | (see staged file) | 01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\ |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md and S451_S500_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SXM672CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Auth (SCH, MINLVL=1, PRGNM='SXM672') | BIBASSRC/SCSRC (Available) |
| SXM672 | Print-request screen | This folder (Available) |
| MENU16 | Control 8228 -> job queue | CTLSRC (Available) |
| SXM673JQ (SBMJOB) | Batch print job | This folder (Available) |
| MSGJOBQ | Confirmation | CTLSRC (Available) |

### SXM672.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATGET / DATCHG | System date retrieval/conversion | CTLSRC (Available) |
| DAT507 / DAT508 | Date format conversion | CTLSRC (Available) |
| SGM525 | Period date format validation | Not found |
| DAT506 / DAT505 / IDATE | Run-at date validation | CTLSRC (Available) |

### SXM673JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM673 | Print program | This folder (Available) |

### SXM673.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT507 / DAT508 | Report header date conversion | CTLSRC (Available) |

---

*End of SXM672 Complete Functional Specification -- Business View v2.0*
*Traced to local staged source: SXM672CL.CLP, SXM672.RPG, SXM672FM.DSPF, SXM673JQ.CLP, SXM673.RPG, SXM673RP.PRTF*
*Document standard: Business View v2 | December 2026*