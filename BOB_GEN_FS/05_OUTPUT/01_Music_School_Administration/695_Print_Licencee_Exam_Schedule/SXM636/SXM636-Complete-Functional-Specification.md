# SXM636 -- Print Licencee Exam Schedule

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S695 |
| Menu name | Print Licencee Exam Schedule |
| Entry program (CLP) | SXM636CL |
| Interactive program | SXM636 |
| Display file | SXM636FM |
| Batch job program | SXM637 -- submitted by the controller (SBMJOB) to the job queue named by system option 8228 after Confirm Print; program not staged |
| Source staged folder | 01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12 |

No rendered images are produced for this module (markdown-only build).

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full standalone Business Rules Wiki embedded)
9. User Stories (full standalone User Stories embedded)
9A. Embedded ERD (Business View) (full standalone ERD embedded)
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

## 1. Executive Summary

This module implements the "Print Licencee Exam Schedule" menu option (S695):
an authorized school user selects an examination schedule batch -- by typing
the batch number, searching one with Cmd 02 (via the search program SXM558),
or stepping through schedules with roll-up / roll-down -- and the full
schedule for that batch is displayed on the screen: centre and date, studio,
examination code and name, session start and end times, tea break 1, lunch
and tea break 2, the batch status with its description, up to three
examiners (reference number, resolved number, type and name), and the
creation and update audit information. Cmd 03 opens a read-only detail view
of the batch (via SXM542). When the user presses Cmd 07 (Confirm Print) with
a valid batch, the controller reads the print job queue from system option
8228 (via MENU16), submits the batch print job SXM637 with the batch number,
and then shows the job-status display for the submitted job (via MSGJOBQ).

The CL wrapper (SXM636CL) first performs the program access check via SGM580
with user group 'SCH', minimum access level 1 and PRGNM = 'SXM636' -- the
program's own name; there is no cross-naming quirk in this CLP. On a cancel
code other than 'OK' it ends silently without showing any screen. The screen
runs in the user's interactive job; the printing itself runs as a batch job
(this module DOES submit a job -- SBMJOB + MSGJOBQ are both present in the
staged controller). The module writes no master data file: every staged file
reference is an input file, and the only side effect of a Confirm Print is
the submitted batch job.

The print report itself lives in SXM637, whose source is not staged: what it
prints, its layout, sorting and any filtering are all Unable to determine
from source code. The search program SXM558 and the detail program SXM542
are likewise not staged. A per-school authorization check (SCHUAL, message
3) is present in the staged source only as commented-out code: as staged,
any user who passes the entry check can view and print the schedule of any
school's examination batch (Technical Observation O1).

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SXM636CL.CLP | 57 | 01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule\SXM636CL.CLP |
| SXM636.RPG | 437 | 01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule\SXM636.RPG |
| SXM636FM.DSPF | 135 | 01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule\SXM636FM.DSPF |

Batch print program SXM637: Not found. Search program SXM558 and detail
program SXM542: Not found (no staged source anywhere in 01_SOURCE_FILE).

Staged-file byte note: the staged SXM636.RPG contains 13 non-ASCII bytes
(invalid high bytes in the sequence-number area of 13 lines -- legacy SEU
change markers, so the affected lines remain active code, not comments;
ground truth verified: 437 lines, 109 column-7 '*' comment lines, 0
column-7 '-' lines). Those bytes have been replaced with '~' in the Appendix
B listing to keep this document ASCII-only; they are the only deviation from
the raw staged bytes. The staged CLP and DSPF are byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive screen program, the display file,
the validation logic, the detail-fill logic and the job-submission
orchestration, all as traceable from the staged source. Out of scope (marked
"Unable to determine from source code" where relevant): the batch print
program SXM637 (the printed listing), the search program SXM558, the detail
program SXM542, the MSGJOBFM job-status screen, SGM580's on-screen failure
presentation, and the internal layouts of the unstaged files SXMSDH, SGMEXM,
SFCMST, SXMENR, SXMTCH and SCHUAL.

## 2. Program Overview

### 2.1 SXM636CL.CLP (CL wrapper, 57 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the screen program; on Confirm Print read the job queue from system option 8228 (MENU16), submit the batch print job SXM637 (SBMJOB) and show the job-status display (MSGJOBQ) |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SXM636', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SXM636, IF/GOTO, CHGVAR (x3), CALL MENU16, SBMJOB, CALL MSGJOBQ |

Declared variables: &MINLVL (1 0, value 1), &INNBR (5 0, value 0), &STRNUM
(3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value 'SXM636'),
&USRLVL (1 0), &CANCOD (char 2), &KEY1 (char 2), &ES# (8 0), &JOBQ (char
10), &ES#C (char 8), &CTLQS (4 0), &CTLQDS (char 60), &CTLQST (char 1),
&CTLQNV (10 3), &CTLQED (char 1), &CTLQAL (char 10).

Flow: retrieve the signed-in user (RTVUSRPRF); SGM580 access check, GOTO END
unless &CANCOD = 'OK'; CALL SXM636 PARM(&INNBR &ES# &KEY1) -- the screen
returns &INNBR (the internal user number, passed through), &ES# (the selected
exam-schedule batch, 8 0) and &KEY1 (the outcome, 'KA' or 'KG'); GOTO END if
&KEY1 = 'KA' (cancel -- no job submitted, no message). Otherwise: CHGVAR
&CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED
&CTLQAL) -- &CTLQAL returns the option value (the job queue name); CHGVAR
&JOBQ = &CTLQAL; CHGVAR &ES#C = &ES# (the numeric batch converted to an
8-character string); SBMJOB CMD(CALL PGM(SXM637) PARM(&ES#C)) JOB(SXM637)
JOBQ(&JOBQ) -- the batch print job; CALL MSGJOBQ PARM('SXM637') -- the
job-status display. END: ENDPGM.

There is no MONMSG and no result check around MENU16 or SBMJOB (O7): a blank
or invalid job-queue value from the option goes straight into the job
submission.

### 2.2 SXM636.RPG (interactive program, OPM RPG, 437 lines)

| Attribute | Value |
|---|---|
| Header | PROGRAM NAME SXM636; CREATED BY TeeCH; CREATED ON 02 Mar 2010; DESCRIPTION "Print Licencee Examination Schedule." |
| Type | OPM RPG (fixed format); 437 lines, 109 column-7 '*' comment lines, 0 column-7 '-' lines (no commented-out code in the col-7-dash sense); 14 of the col-7 '*' lines hold old code disabled by commenting (two 7-line school-authorization blocks, O1); 13 invalid high bytes in the sequence-number area of 13 lines are legacy change markers, not comment markers (O11) |
| Files | SXM636FMCF (E WORKSTN), MENUCTL (I E DISK), STCMST (I E K), SXMTCH (I E K), SGMEXM (I E K), SXMSDH (I E K), SCHUSR (I E K), SFCMST (I E K), SXMENR (I E K), TBLFLD (I E K) |
| Arrays/structures | E table ERR (1 x 15 x 60) of screen messages, referenced ERR,1..ERR,3 via comma notation; SDS with *PROGRAM QPROG, *PARMS QPARMS, QJOBN (244-253), QUSER (254-263) -- never referenced (O6); no D-specs: the work fields (EXMNUM, SNAME, OPT, RTIME, FRDTE, TODTE, BASE#, ETYPE, FLD1, FLD2, TYPCDE, KEYSTR, CURYMD, TTIME, ADDFLG) are OPM implicitly-defined fields |
| Entry parameters | INNUMB (5 0, internal user number from SGM580), ES# (8 0, exam-schedule batch), KEY1 (2A, outcome 'KA'/'KG') -- matching the CL wrapper |
| Calls | DATE10, DAT507 (x4), SXM558, SXM542, SST508 (x6) |

Processing outline (all references to source lines of SXM636.RPG):

1. Lines 27-32: *ENTRY PLIST (INNUMB, ES#, KEY1); ADDFLG blanked once (dead
   flag, O6).
2. Line 34: CHAIN MENUCTL under the literal key 1, miss indicator 99 never
   tested (not a gate, O4).
3. Lines 38-48: CALL DATE10 -- SCDATE (the screen date, labelled 'With
   Century') and TTIME (a 60-character parameter, label TIME; an implicit
   work field, not the screen area, O3); CALL DAT507 converts the screen
   date DMY to YMD into CURYMD; CURYMD is never referenced again (dead
   assignment, O6).
4. Lines 50-53: START tag; EXFMT SCRN1; MOVEA '0000000' *IN,21 clears
   indicators 21-27; the error line is blanked.
5. Lines 55-58: Cmd 01 (key KA): MOVEL 'KA' KEY1, GOTO END (cancel).
6. Lines 63-68: Cmd 02 (key KB, Srch Schedule Batch): ES# zeroed, CALL
   SXM558 PARM ES# (the search returns a batch number into the screen
   field); the block ends without GOTO START, so the result falls through
   into the validation pass below.
7. Lines 73-112: Cmd 03 (key KC, View Detail): a 7-line SCHUAL
   authorization block is commented out (lines 75-81, O1); ES# = 0 ->
   ERR,1 + lock 21 + re-display; otherwise CHAIN SXMSDH by ES# (91): found
   (N91) -> MOVEL '2' OPT and CALL SXM542 with ES#, RTIME (20), FRDTE (80),
   TODTE (80), BASE# (30), OPT (1), ETYPE (1), under the comment "Display
   Only", then GOTO START; not found (91) -> ERR,2 + lock 21.
8. Lines 114-123: roll-up (indicator 88): SETOF 55; READ SXMSDH; at end of
   data the program wraps (Z-ADD 0 ES#, SETLL by the zeroed batch, READ);
   Z-ADD SXSBCH ES#; GOTO START.
9. Lines 125-134: roll-down (indicator 89): SETOF 55; READP SXMSDH; at the
   start of the file the program wraps (MOVEL *HIVAL ES#, SETGT, READP);
   Z-ADD SXSBCH ES#; GOTO START.
10. Lines 138-142: batch blank check: ES# = 0 -> ERR,1 + lock 21 +
    re-display.
11. Line 144: EXSR GETREC (validate existence and fill the detail screen).
12. Lines 146-156: KLIST KEYSTR (KFLD INNUMB, KFLD STRNO) is built; the
    second 7-line SCHUAL block is commented out (lines 150-156, O1) --
    message 3 is dead.
13. Line 158: NKG (Cmd 07 not pressed) -> GOTO START (re-display).
14. Lines 160-163: Cmd 07 path: MOVEL 'KG' KEY1; END tag; SETON LR (return
    to the controller with the batch).
15. Lines 167-376: GETREC, found branch (N91): STRNO = the schedule school;
    the centre name via CHAIN SFCMST (miss leaves it blank); the schedule
    date YMD to DMY (DAT507); STDNO = the studio; EXMNUM = the schedule exam
    number (6 0); the exam code and name via CHAIN SGMEXM (miss blanks
    both); the session start/end, tea break 1, lunch and tea break 2 times;
    SCHSTS = the status; EN1 = the first examiner reference; the status
    description via the TYPCDE key list (FLD1 = 'SXSSTS' fixed, FLD2 = the
    status) CHAIN TBLFLD (miss blanks it); the three examiner blocks
    (BR-007, including the EXNER1/EXNER2 write-target defect at lines
    282-292, O2); the creation audit (SXHCID/SXHCTI, SXHCDT via DAT507) and
    the update audit (SXHUID/SXHUTI, SXHUDT via DAT507); the creator and
    updater names via CHAIN SCHUSR (miss leaves them blank).
16. Lines 378-428: GETREC, not-found branch (91): every detail field zeroed
    or blanked, ERR,2 loaded, indicator 21 set, GOTO START.
17. Lines 432-437: the message-table block (the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section, not
    commented-out code) holding the three message texts listed in section
    17.

### 2.3 SXM636FM.DSPF (display file, 135 lines)

One record in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT, MSGLOC(24),
file-level PRINT attribute unused by any output specification in the staged
program, ROLLUP(88), ROLLDOWN(89)):

- SCRN1 (the sole record; no subfile): CF01, CF02, CF03, CF07, KEEP.
  'SXM636' (1,1, white); the CTLCTR control line (1,18, REFFLD CTLCTR
  MENUCTL, reverse video); the reverse-video title '  Print Licencee Exam
  Schedule Listing  ' (2,18); the CTLSCR control line (21,2, REFFLD CTLSCR
  MENUCTL); 'Date:' (1,65) with SCDATE (1,71, 8Y0, yellow high intensity,
  dd/mm/yyyy); 'Time:' (2,65) with the TIME named space (2,71, yellow) --
  never filled (O3); 'Examination Batch#...:' (3,8) with ES# (3,31, 8Y0, B,
  EDTCDE(Z), cyan; reverse video + cursor under indicator 21); the detail
  labels on rows 4-19; STRNO (4,31, 3Y0, Z), CTRNAM (4,35, 8A, blue),
  SCHDTE (4,44, 8Y0, pink, dd/mm/yyyy); STDNO (5,31, 3Y0, Z); EXAM (6,31,
  8A), EXMDSC (6,40, 40A, pink); SSTIME (8,31) / SETIME (8,64), 4Y0 hh:mm;
  TB1STM (9,31) / TB1ETM (9,64) yellow; LBSTM (10,31) / LBETM (10,64);
  TB2STM (11,31) / TB2ETM (11,64) yellow; 'Schedule Batch Status:' (12,8)
  with SCHSTS (12,31, 1A, red) and STSDSC (12,33, 35A, blue); examiner rows
  13-15, each with ENn (col 31, 8Y0, cyan, Z), EXMNn (col 40, 5Y0, Z),
  EXMNTn (col 46, 1A, yellow) and EXNERn (col 48, 30A, blue); the audit
  rows 16-19 with CREID (16,31, 5Y0, Z), CRENAM (16,37, 40A, pink), CREDTE
  (17,31, 8Y0, blue), CRETIM (17,42, 6Y0, hh:mm:ss), UPDID (18,31, 5Y0, Z),
  UPDNAM (18,37, 40A, pink), UPDDTE (19,31, 8Y0, blue), UPDTIM (19,42, 6Y0,
  hh:mm:ss); ERROR (60A, 20,11, red); legends 'Cmd 01 = Return' (22,2),
  'Cmd 02 = Srch Schedule Batch' (22,25), 'Cmd 03 = View Detail' (22,60),
  'Cmd 07 = Confirm Print' (23,25, red).

Command functions: CF01 (F1 = Cmd 01 Return, *INKA), CF02 (F2 = Cmd 02 Srch
Schedule Batch, *INKB), CF03 (F3 = Cmd 03 View Detail, *INKC), CF07 (F7 =
Cmd 07 Confirm Print, *INGK). Indicator usage: 21 (batch-number lock), 88
(roll-up), 89 (roll-down).

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Select an exam-schedule batch and print its licencee exam-schedule listing |
| Trigger | Menu option "Print Licencee Exam Schedule" (S695) |
| Entry | SXM636CL (authenticates via SGM580 and calls SXM636) |
| Inputs | Exam-schedule batch number (8 digits; entered, searched with Cmd 02, or stepped through with roll-up / roll-down) |
| Outputs | On Confirm Print: the selected batch number returned to the controller, which submits the batch print job SXM637 to the job queue from system option 8228 and shows the job-status display; the printed listing itself is produced by SXM637 (not staged) |
| Files written | none (all staged file references are input files) |
| Files read | SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH, STCMST, SCHUSR, TBLFLD, MENUCTL (+ INVDAT via DATE10) |
| Programs called | SGM580, SXM636, MENU16, SXM637 (via SBMJOB), MSGJOBQ (controller); DATE10, DAT507, SXM558, SXM542, SST508 (screen) |
| Batch job | Yes -- one SBMJOB (job name SXM637, queue from option 8228 via MENU16) and one MSGJOBQ ('SXM637') in the staged controller |

Feature list:

1. Entry is allowed only to authorized school users (BR-001).
2. The screen opens with an empty batch number and no pre-loaded schedule
   (BR-002).
3. Cmd 02 looks up a schedule batch number through the search program
   (BR-003).
4. The examination batch number is mandatory (BR-004).
5. The batch number must exist in the exam schedule master (BR-005).
6. The screen displays the full schedule for the selected batch (BR-006).
7. Examiners are resolved by type: satellite teacher or regular teacher
   (BR-007).
8. Cmd 03 opens a read-only detail view for a found batch (BR-008).
9. Roll-up / roll-down steps through the schedule master with wrap-around
   (BR-009).
10. Cmd 07 (Confirm Print) hands the selected batch back to the controller
    (BR-010).
11. Cmd 01 (Return) cancels without printing (BR-011).
12. Confirm Print submits the batch print job to the configured job queue
    (BR-012).
13. After submission the job-status display is shown (BR-013).
14. The printed report is produced outside the staged members (BR-014).
15. The per-school authorization restriction is disabled in the staged
    source (BR-015).

## 4. Logical Application Structure

Three-layer structure typical of the Yamaha exam-print family:

1. Controller layer -- SXM636CL: authentication (SGM580), orchestration,
   the job-queue option read (MENU16, option 8228), the job submission
   (SBMJOB SXM637) and the job-status display (MSGJOBQ).
2. Presentation/validation layer -- SXM636 + SXM636FM: one detail screen;
   all data reads are existence checks and display enrichment; no
   master-file writes.
3. Print layer -- SXM637: receives the accepted batch number as its single
   parameter and prints the licencee exam-schedule listing. Not staged:
   Unable to determine from source code.

| Component | Kind | Responsibility |
|---|---|---|
| SXM636CL | CL | Gate, launch, job-queue option, submit, job status |
| SXM636 | OPM RPG | Screen loop, batch validation, detail fill, Cmd 02 / Cmd 03 calls, roll-up / roll-down, confirm / cancel key |
| SXM636FM | DSPF | Screen layout, CF01/CF02/CF03/CF07, batch lock 21, roll-up / roll-down |
| SXM637 | Batch print program | Print the licencee exam-schedule listing for the submitted batch (not staged) |
| Shared utilities | CL/RPG | SGM580 auth; MENU16 option read; DATE10/DAT507 dates; SST508 name assembly; MSGJOBQ job status; SXM558 search; SXM542 detail |

## 5. Process Flow

### 5.1 Numbered Flow

1. The menu invokes SXM636CL.
2. RTVUSRPRF + SGM580 ('SCH', level 1, 'SXM636'); a non-OK cancel ends the
   run silently.
3. CALL SXM636: MENUCTL control read; DATE10/DAT507 date setup; the detail
   screen opens with an empty batch number.
4. The user enters a batch number, searches one (Cmd 02, via SXM558) or
   steps through schedules with roll-up / roll-down.
5. Every pass validates: a blank batch shows message 01 and locks the
   field; an existing batch fills the screen with the full schedule; an
   unknown batch clears the screen and shows message 02.
6. Cmd 03 (View Detail) opens the read-only detail program SXM542 for a
   found batch (option '2' = display only); a blank or unknown batch
   raises message 01 / 02 instead.
7. Cmd 07 (Confirm Print) with a valid batch returns the batch number with
   outcome 'KG'; Cmd 01 (Return) ends the screen with 'KA' without
   printing.
8. Back in the CLP: a 'KA' return ends the run (no job); otherwise the job
   queue is read from system option 8228 (MENU16) and the batch print job
   SXM637 is submitted with the batch number.
9. The controller shows the job-status display for job 'SXM637' (MSGJOBQ)
   and then ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S695: Print Licencee Exam Schedule"] --> B["Controller SXM636CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SXM636"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no print"]
    D -- "yes" --> F["Screen SXM636: empty batch number, detail areas blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: cancel outcome, no job submitted"]
    G -- "no" --> I{"Cmd 02 search / Cmd 03 detail / roll-up / roll-down"}
    I -- "Cmd 02" --> J["SXM558 returns a batch number into the screen field"]
    I -- "Cmd 03, batch found" --> K["SXM542 read-only detail view, then re-display"]
    I -- "Cmd 03, blank or not found" --> M
    I -- "roll-up or roll-down" --> L["Move to adjacent schedule record with wrap-around, re-display"]
    J --> M["Validate: blank batch shows message 01; existing batch fills the detail screen; unknown batch clears the screen and shows message 02"]
    K --> M
    L --> M
    M --> N{"Cmd 07 Confirm Print pressed"}
    N -- "no" --> F
    N -- "yes" --> O["Batch number and confirm outcome returned to controller"]
    O --> P["Read system option 8228 via MENU16 for the job queue name"]
    P --> Q["SBMJOB: submit batch print job SXM637 with the batch number on that job queue"]
    Q --> R["MSGJOBQ: show the job-status display for job SXM637"]
    R --> S["End"]
```

## 6. Decision Logic

Key conditional decisions, in execution order:

| Decision | Condition | True path | False path |
|---|---|---|---|
| Access granted | &CANCOD = 'OK' from SGM580 | run the screen | end silently (END) |
| Screen outcome | &KEY1 not 'KA' after SXM636 returns | read the job-queue option and submit the job | end (END, no job) |
| Cmd 01 Return | indicator KA set | KEY1 = 'KA', end the run | continue |
| Cmd 02 search | indicator KB set | zero the batch, CALL SXM558, fall into validation | continue |
| Cmd 03 detail | indicator KC set | require a batch (ERR,1 if blank); CHAIN SXMSDH: found -> SXM542 display-only; not found -> ERR,2 | continue |
| Roll-up / roll-down | indicators 88 / 89 set | reposition the schedule master (wrap at the ends), copy the batch into the screen, re-display | continue |
| Batch entered | ES# not zero | continue to the existence check | ERR,1 + lock 21, re-display |
| Batch exists | CHAIN SXMSDH hit | fill the detail screen (GETREC) | clear the screen + ERR,2 + lock 21, re-display |
| Examiner type (x3 slots) | the slot's type character = '0' | satellite-teacher name lookup (SXMTCH) | regular-teacher name lookup (STCMST) |
| Name lookup hit (x3 slots) | CHAIN SXMTCH / STCMST hit | name assembled by SST508 | name left blank |
| Confirm Print | indicator KG set | KEY1 = 'KG', return the batch to the controller | re-display (START) |
| Job queue option | MENU16 returns &CTLQAL | the value goes straight into SBMJOB (no validation, O7) | (no check exists) |

The GETREC detail fill is a single pass of chained lookups (school, exam,
status table, three examiner pairs, two user lookups) with every miss
blanking the affected screen area rather than rejecting the record; the
only hard rejections in the module are the blank-batch and the
not-existing-batch checks.

## 7. State Transitions

The module is a single-screen selection followed by an asynchronous print
job; its state model:

| State | Trigger | Next state |
|---|---|---|
| ENTRY | menu invocation | AUTH |
| AUTH | SGM580 cancel not OK | END (silent) |
| AUTH | SGM580 OK | SCREEN (control read and date setup first) |
| SCREEN (awaiting input) | key KA (Cmd 01) | END (with 'KA', no job) |
| SCREEN (awaiting input) | key KB (Cmd 02) | SEARCH (SXM558) then VALIDATING |
| SCREEN (awaiting input) | key KC (Cmd 03) | DETAIL (SXM542) when the batch is found; VALIDATING messages when blank or not found |
| SCREEN (awaiting input) | roll-up / roll-down | NAVIGATE (reposition with wrap) then VALIDATING |
| VALIDATING | blank batch | SCREEN (message 01 + field lock) |
| VALIDATING | unknown batch | SCREEN (screen cleared, message 02 + field lock) |
| VALIDATING | valid, other key than KG | SCREEN |
| VALIDATING | valid, key KG (Cmd 07) | JOB_QUEUE (with 'KG' + batch) |
| JOB_QUEUE | MENU16 option 8228 read | SUBMIT (SBMJOB SXM637) |
| SUBMIT | job submitted (result unchecked) | JOBSTATUS (MSGJOBQ) |
| JOBSTATUS | display ends | END |

No persistent state is kept between runs: no master file is written, and
the only side effect of a confirmed run is the submitted batch job.

## 8. Business Rules

# Print Licencee Exam Schedule

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Print Licencee Exam Schedule module
(menu S695: controller program SXM636CL, interactive program SXM636, display
file SXM636FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module lets an authorised school user look up an examination schedule
batch and print its schedule listing. The user opens a single detail screen;
the examination batch number is entered directly or looked up with a search
command (Cmd 02). For the selected batch the screen shows the full schedule:
centre, date, studio, examination code and name, session start and end times,
two tea breaks and lunch, batch status and status description, up to three
examiners (number, type and name), and the creation and update audit
information. A read-only detail view (Cmd 03) and record-by-record navigation
(roll-up / roll-down) are available. When the user presses Cmd 07 (Confirm
Print), the controller picks the print job queue from a system option,
submits the batch print job (SXM637) to that queue with the selected batch
number, and then shows a job-status display for the submitted job.

Source basis: staged members SXM636CL.CLP (57 lines), SXM636.RPG (437
lines), SXM636FM.DSPF (135 lines) in
01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence area (columns 1-6) carries house
change markers that are stored as invalid high bytes in the staged copy (each
renders as a replacement character; the Complete Functional Specification
Appendix B listing shows them as '~'). Those markers are not comment markers;
a line is a comment only when column 7 is '*'. Ground truth verified for
SXM636.RPG: 437 lines, 109 comment lines (column 7 = '*'), 0 commented-out
code lines with column 7 = '-'. Fourteen of the column-7 '*' comment lines do
hold old code that was disabled by commenting out (two blocks of seven lines
each of the school authorization check; see BR-015).

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The Print Licencee Exam Schedule menu option produces a printed listing of a
licencee examination schedule batch. The user is presented with a single
detail screen. The examination batch number is the key input: it can be typed
in, looked up with Cmd 02 (a search program), or stepped through with
roll-up / roll-down. Once a batch is selected and valid, the screen is filled
with the full schedule for that batch -- centre and date, studio, examination
code and name, start and end times, tea break 1 and 2, lunch break, the batch
status with its description, up to three examiners (reference number, type
and name), and who created and last updated the schedule and when. Cmd 03
opens a deeper, view-only detail of the batch. Cmd 07 confirms the print: the
batch number is handed to the controller, which submits the actual print job
to a configured job queue and then displays the job-status screen.

| Program | Type | Purpose |
|---|---|---|
| SXM636CL | CL controller | access check (SGM580); run the selection screen; on Confirm Print pick the job queue from system option 8228 (MENU16), submit the batch print job SXM637 with the batch number (SBMJOB), and show the job status display (MSGJOBQ) |
| SXM636 | Interactive RPG | one detail screen: enter / search / navigate the examination batch number, validate it against the schedule master, display the full schedule (enriched with centre name, exam name, status description, examiner names), open the Cmd 03 detail view, and return the batch number (or a cancel outcome) to the controller |
| SXM636FM | Display file | the detail screen (title "Print Licencee Exam Schedule Listing"); legends Cmd 01 = Return, Cmd 02 = Srch Schedule Batch, Cmd 03 = View Detail, Cmd 07 = Confirm Print; roll-up / roll-down |
| SXM637 | Batch print program (submitted by the controller) | the actual printing of the licencee exam schedule listing for the submitted batch. Source not staged: report content and layout are Unable to determine from source code |
| SXM558 | Search program (called by the screen) | the Cmd 02 search that returns an examination schedule batch number into the screen field. Source not staged |
| SXM542 | Detail program (called by the screen) | the Cmd 03 view-only detail of an examination schedule batch (called with the option meaning "display only"). Source not staged |

The module performs no update to any master file: the staged programs are
read-only with respect to all master files. The only side effect of a
successful Confirm Print is the submission of the batch print job to the job
queue.

## 2. How to Access This Module

This module is offered as menu option "Print Licencee Exam Schedule"
(S No 695) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SXM636'); a user who fails the check never sees the screen. The
selection and detail work run in the user's interactive job; the printing
itself runs as a batch job on the job queue selected from system option 8228,
and after submission the user is shown a job-status display for that job.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 695) | (option number not confirmed from source) | SXM636CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SXM636-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Print Licencee Exam Schedule Screen | P0 | BR-001, BR-002 |
| US-002 | Enter or Search the Exam Schedule Batch Number | P0 | BR-003, BR-004, BR-005 |
| US-003 | Review the Full Schedule Detail on the Screen | P0 | BR-006, BR-007 |
| US-004 | Open the Exam Schedule Detail View (Cmd 03) | P1 | BR-008 |
| US-005 | Step Through Schedule Records with Roll-Up / Roll-Down | P2 | BR-009 |
| US-006 | Confirm Print: Submit the Batch Print Job | P0 | BR-010, BR-012, BR-013, BR-014 |
| US-007 | Cancel Without Printing | P1 | BR-011 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SXM636'. If the check does not return OK, the controller ends
immediately: no screen, no print, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name --
no cross-naming quirk.

Source: SXM636CL.CLP -- RTVUSRPRF followed by CALL PGM(SGM580) with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SXM636'; IF &CANCOD *NE 'OK' THEN GOTO END (ENDPGM).

### BR-002: The screen opens with an empty batch number and no pre-loaded schedule

The selection screen opens with the examination batch number field empty and
all detail areas blank: the screen program takes the system date (with
century, converted to day/month/year display), reads the menu control record
(for the screen control lines; a miss does not stop the run -- the result
indicator is never tested), and displays. Nothing is defaulted or pre-loaded
from the schedule master; the user must enter or search a batch number before
any schedule is shown. The screen shows the program reference 'SXM636' and
the title "Print Licencee Exam Schedule Listing".

Source: SXM636.RPG -- CHAIN MENUCTL (miss indicator 99 never tested); CALL
'DATE10'; CALL 'DAT507' (DMY to YMD); START tag with EXFMT SCRN1; no
subfile load at start. SXM636FM.DSPF -- title and 'SXM636' label.

### BR-003: Cmd 02 looks up a schedule batch number through the search program

Cmd 02 (Srch Schedule Batch, F2) first blanks the batch number field, then
calls the schedule batch search program SXM558, which returns a batch number
into the screen field (or leaves it at zero if the user returns without a
selection). Control then falls through to the normal validation pass
(BR-004/BR-005), so a search result is immediately validated and the schedule
is displayed on the next screen display. SXM558 is not staged: the search
screen it presents and its selection options are Unable to determine from
source code.

Source: SXM636.RPG -- key KB block: Z-ADD *ZERO ES#; CALL 'SXM558' PARM ES#;
the block ends without jumping back to the display tag, so the subsequent
validation and screen-fill statements run in the same pass.

### BR-004: The examination batch number is mandatory

On every screen pass after the command handling (Cmd 02, Cmd 03, roll-up,
roll-down all return to the display first, so this check governs plain Enter
and Cmd 07 as well): if the batch number field is blank or zero,
"Examination Schedule Batch# cannot be blank !" is shown, the batch number
field is locked (reverse video + cursor), and the screen re-displays. The
print cannot be confirmed while the batch number is empty.

Source: SXM636.RPG -- ES# IFEQ 0 branch: MOVEL ERR,1 to the error line,
SETON indicator 21 (field lock), GOTO START.

### BR-005: The batch number must exist in the exam schedule master

For a non-blank batch number, the schedule record is chained to the exam
schedule master (SXMSDH) on every screen pass. When the record is found, the
screen is filled with the full schedule detail (BR-006). When the record is
not found, every detail area of the screen is cleared and "Examination
Schedule Batch# not exist, please check!" is shown with the batch number
field locked; the screen re-displays. A batch that cannot be resolved never
reaches the print confirmation.

Source: SXM636.RPG -- GETREC subroutine: CHAIN SXMSDH by ES#; the found
branch fills all screen areas; the not-found branch zeros and blanks every
detail field, MOVEL ERR,2 to the error line, SETON indicator 21, GOTO START.

### BR-006: The screen displays the full schedule for the selected batch

For the selected batch the screen shows, from the schedule master and its
lookups:

- Centre name (from the school master for the schedule's school; blank when
  the school has no master record) and the schedule date (converted from
  year-month-day to day/month/year);
- the studio number;
- the examination code and examination name (from the exam master for the
  schedule's exam number; both blank when the exam has no master record);
- the session start time and end time;
- tea break 1 start/end, lunch break start/end, tea break 2 start/end;
- the schedule status (single character) with its description looked up in
  the code table file under the table name for schedule statuses; a status
  with no table row shows a blank description;
- up to three examiner slots: for each slot the examiner reference number,
  then the resolved examiner number, type and name (BR-007);
- creation audit (user number, user name, date, time) and update audit (user
  number, user name, date, time), the dates converted to day/month/year and
  the user names looked up in the school user file (blank when the user has
  no record).

Source: SXM636.RPG -- GETREC subroutine: CHAIN SFCMST by the schedule school
(SFFRDS to the centre name); DAT507 on the schedule date; Z-ADD of studio,
times, breaks; CHAIN SGMEXM by the schedule exam number (code and name,
blanked on a miss); TBLFLD chain on table 'SXSSTS' + status (description or
blank); per-examiner chains (BR-007); CHAIN SCHUSR by the created-by and
updated-by user numbers (names or blank).

### BR-007: Examiners are resolved by type: satellite teacher or regular teacher

Each of the three examiner slots of the schedule is resolved in two steps.
First, the slot's examiner reference number is chained to the exam
enrollment file: on a hit the examiner number and a one-character type are
taken from the enrollment record; on a miss the examiner number is set to
zero and the type left blank. Second, the type decides the name lookup: type
'0' chains the satellite (licencee) teacher file and assembles the name
(first, last, other) with the shared name utility SST508; any other type
chains the regular teacher master and assembles the name the same way. A
miss in the name lookup leaves the name blank. (A slot whose enrollment
record is missing takes the non-'0' path with examiner number zero, so its
name ends up blank.)

Source: SXM636.RPG -- GETREC, three blocks for examiner slots 1-3:
CHAIN SXMENR by the slot reference (hit: resource number and type from the
enrollment record; miss: zero number, blank type); IF type = '0' -> CHAIN
SXMTCH + CALL 'SST508' (satellite names); ELSE -> CHAIN STCMST + CALL
'SST508' (teacher names); misses blank the name field. Copy-paste defect in
the second block: its satellite-teacher branch (RPG lines 282-292) assembles
the name into the FIRST slot's name area (SNAME to EXNER1) instead of the
second slot's own area (EXNER2); the second slot's name area is then left as
it was, and only the second block's regular-teacher branch writes EXNER2.

### BR-008: Cmd 03 opens a read-only detail view for a found batch

Cmd 03 (View Detail, F3) first requires a non-blank batch number (otherwise
message 01, BR-004). It then chains the schedule master: when the batch is
found, the detail program SXM542 is opened with the batch number, the exam
master's reporting time and from/to dates, the exam base number, a
one-character option set to '2' (display only -- selection not allowed) and
the exam type; the screen then re-displays. When the batch is not found,
message 02 (BR-005) is shown instead. SXM542 is not staged: what the detail
view shows and checks is Unable to determine from source code.

Source: SXM636.RPG -- key KC block: ES# IFEQ 0 -> ERR,1; CHAIN SXMSDH; the
found branch: MOVEL '2' OPT, CALL 'SXM542' with seven parameters, GOTO
START; the not-found branch: ERR,2. The comment "Display Only" sits directly
above the call.

### BR-009: Roll-up / roll-down steps through the schedule master with wrap-around

The display file maps roll-up and roll-down to their indicators. On roll-up
the program reads the next schedule record; at the end of the file it
repositions to the first record and reads it (wrap-around). On roll-down the
program reads the previous record; at the beginning of the file it
repositions past the last record and reads the last record (wrap-around). In
both cases the batch number of the record now positioned is copied into the
screen field and the screen re-displays; the normal pass then validates the
new batch and reloads the detail (BR-004/BR-005). Navigation is free-form:
there is no restriction to a single school or a single exam (see BR-015).

Source: SXM636.RPG -- indicator 88 block: READ, on end-of-data Z-ADD 0 ES# +
SETLL SXMSDH + READ, then Z-ADD SXSBCH ES#, GOTO START. Indicator 89 block:
READP, on failure MOVEL *HIVAL ES# + SETGT SXMSDH + READP, then Z-ADD SXSBCH
ES#, GOTO START. SXM636FM.DSPF -- ROLLUP(88), ROLLDOWN(89).

### BR-010: Cmd 07 (Confirm Print) hands the selected batch back to the controller

On Cmd 07 (Confirm Print, F7) -- and only after the batch number has passed
the BR-004 and BR-005 checks on that pass -- the screen program sets its
outcome code to 'KG' (confirm) and returns to the controller with the
selected batch number. The controller then submits the print job (BR-012).
Any other key (plain Enter) simply re-displays the screen after validation;
nothing is printed.

Source: SXM636.RPG -- after the GETREC fill and the (disabled) authorization
key list: NKG GOTO START; otherwise MOVEL 'KG' KEY1, END tag, SETON LR,
return. SXM636FM.DSPF -- CF07 (F7 = *INGK = Cmd 07).

### BR-011: Cmd 01 (Return) cancels without printing

Cmd 01 (Return, F1) at any time ends the screen with outcome 'KA' (cancel);
the controller sees the non-confirm outcome and ends the run without
submitting any job and without any message.

Source: SXM636.RPG -- key KA block: MOVEL 'KA' KEY1, GOTO END. SXM636CL.CLP
-- IF &KEY1 *EQ 'KA' THEN GOTO END (ENDPGM).

### BR-012: Confirm Print submits the batch print job to the configured job queue

After a confirm return, the controller reads system option 8228 through the
shared option program MENU16, which returns the job queue name; the batch
number (8-digit numeric) is converted to a character string and the batch
print job is submitted: job name SXM637, on the returned job queue, running
CALL PGM(SXM637) with the batch number as its single parameter. The controller
does not check MENU16's result: if the option returns a blank or invalid job
queue name, the submission behaves as the system default for SBMJOB with such
a queue (Unable to determine from source code). The print job itself (SXM637)
is not staged: what it prints and its layout are Unable to determine from
source code.

Source: SXM636CL.CLP -- CHGVAR &CTLQS VALUE(8228); CALL PGM(MENU16) PARM(&CTLQS
&CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL); CHGVAR &JOBQ VALUE(&CTLQAL); CHGVAR
&ES#C VALUE(&ES#); SBMJOB CMD(CALL PGM(SXM637) PARM(&ES#C)) JOB(SXM637)
JOBQ(&JOBQ).

### BR-013: After submission the job-status display is shown

Immediately after the SBMJOB, the controller calls the shared job-status
display program MSGJOBQ with the job name 'SXM637'. MSGJOBQ (staged) takes
the job name as its parameter, gets the system date (DATE10), reads the menu
control lines (MENU13) and waits for user input on its screen (MSGJOBFM). The
screen itself (MSGJOBFM) is not staged: what the job-status display shows and
how the user leaves it are Unable to determine from source code.

Source: SXM636CL.CLP -- CALL PGM(MSGJOBQ) PARM('SXM637'). Staged MSGJOBQ.CLP
-- PGM &JOBNAM; DCLF MSGJOBFM; CALL DATE10; CALL MENU13; SNDRCVF RCDFMT(SCRN1).

### BR-014: The printed report is produced outside the staged members

The staged members contain no report layout: the report content, column
layout, sorting and any per-school or per-exam filtering all live in SXM637,
which is not staged: Unable to determine from source code. The staged
evidence for the print intent is the screen legend "Cmd 07 = Confirm Print",
the module name, and the controller's SBMJOB/MSGJOBQ wiring (BR-012/BR-013).

Source: SXM636FM.DSPF legend lines; SXM636CL.CLP SBMJOB/MSGJOBQ; SXM637 not
found in staging.

### BR-015: The per-school authorization restriction is disabled in the staged source

The staged source contains a per-school authorization check that has been
commented out in both places where it existed: before Cmd 03 detail access
and in the main validation path. The remaining live code only builds the key
(internal user number from the access check + the schedule's school number)
into a key list; the chain of the school user authorization file (SCHUAL) and
the rejection with "You are not authorised to access this school." (message
03) are gone. Consequently, in the staged source, any user who passes the
program-level access check (BR-001) can view and print the schedule of ANY
school's examination batch -- there is no per-school restriction. Whether the
live system has this restriction re-implemented elsewhere is Unable to
determine from source code.

Source: SXM636.RPG -- live: KLIST KEYSTR (KFLD INNUMB, KFLD STRNO) in the
main path. Commented out (column 7 = '*' comment lines holding old code):
two blocks, one in the Cmd 03 section and one in the main path, each reading
SETOF 96 / CHAIN SCHUAL by KEYSTR / on hit MOVEL ERR,3 + SETON 21 + GOTO
START. Message 03 "You are not authorised to access this school." is defined
in the message table and is never raised by live code.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Print Licencee Exam Schedule" from the menu; the
   controller SXM636CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SXM636'). If the check does not return OK, the run ends
   silently.
3. The screen program reads the menu control record, takes the system date
   and opens the detail screen with an empty batch number.
4. The user enters a batch number, searches one (Cmd 02, via SXM558) or steps
   through schedules with roll-up / roll-down.
5. Every pass validates: a blank batch number shows message 01 and locks the
   field; an existing batch number fills the screen with the full schedule
   (centre, date, studio, exam, times, breaks, status and description,
   examiners, audit); a non-existing batch number clears the screen and shows
   message 02.
6. Cmd 03 (View Detail) opens the read-only detail program SXM542 for a found
   batch (option "display only"); a blank or non-existing batch raises
   message 01 / 02 instead.
7. Cmd 07 (Confirm Print) with a valid batch returns the batch number and
   outcome 'KG' to the controller. Cmd 01 (Return), or Cmd 07 while a
   validation message is showing, ends the screen without printing.
8. On a confirm return, the controller reads system option 8228 (MENU16) for
   the job queue name and submits the batch print job SXM637 with the batch
   number.
9. The controller shows the job-status display for job 'SXM637' (MSGJOBQ)
   and then ends.

```mermaid
flowchart TD
    A["Menu S695: Print Licencee Exam Schedule"] --> B["Controller SXM636CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SXM636"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no print"]
    D -- "yes" --> F["Screen SXM636: empty batch number, detail areas blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: cancel outcome, no job submitted"]
    G -- "no" --> I{"Cmd 02 search / Cmd 03 detail / roll-up / roll-down"}
    I -- "Cmd 02" --> J["SXM558 returns a batch number into the screen field"]
    I -- "Cmd 03, batch found" --> K["SXM542 read-only detail view, then re-display"]
    I -- "Cmd 03, blank or not found" --> M
    I -- "roll-up or roll-down" --> L["Move to adjacent schedule record with wrap-around, re-display"]
    J --> M["Validate: blank batch shows message 01; existing batch fills the detail screen; unknown batch clears the screen and shows message 02"]
    K --> M
    L --> M
    M --> N{"Cmd 07 Confirm Print pressed"}
    N -- "no" --> F
    N -- "yes" --> O["Batch number and confirm outcome returned to controller"]
    O --> P["Read system option 8228 via MENU16 for the job queue name"]
    P --> Q["SBMJOB: submit batch print job SXM637 with the batch number on that job queue"]
    Q --> R["MSGJOBQ: show the job-status display for job SXM637"]
    R --> S["End"]
```

## 6. Validation Rules

All validations run in the screen program on every screen pass after the
command handling (Cmd 02 falls through into them; Cmd 03 and roll-up /
roll-down always jump back to the display first); a failure loads the message
onto the screen error line (row 20), locks the batch number field, and
re-displays the screen. Confirm Print (Cmd 07) only takes effect on a pass in
which both checks succeed.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Batch number must be entered | Batch number blank or zero | "Examination Schedule Batch# cannot be blank !"; batch number field locked |
| V2 | Batch exists in the exam schedule master | Batch number not in SXMSDH | "Examination Schedule Batch# not exist, please check!"; all detail areas cleared; batch number field locked |

Note: the checks run in the order listed (V1 then V2) on every keypress
after command handling -- not only for Cmd 07 -- and Cmd 01 (Return) is
handled before all of them. The former V3 (per-school authorization, message
03) exists only in commented-out code (BR-015) and is not enforced.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Exam schedule (SXMSDH) | One record per examination schedule batch: school, date, studio, exam number, batch status, start/end and break times, three examiner references, created/updated audit | central entity: existence check (BR-005), source of every screen detail (BR-006), navigation order (BR-009); file definition not staged |
| Exam master (SGMEXM) | Exam number, code, name, base number, reporting time, dates, exam type | exam code/name fill (BR-006); Cmd 03 detail parameters (BR-008); file definition not staged |
| School master (SFCMST) | School number and centre name | centre name fill (BR-006); file definition not staged |
| Exam enrollment (SXMENR) | Enrollment record per examiner reference: resource number and one-character type | first step of examiner resolution (BR-007); file definition not staged |
| Satellite teacher (SXMTCH) | Licencee/satellite teacher names (first, last, other) | examiner name lookup for type '0' (BR-007); file definition not staged |
| Teacher master (STCMST) | Teacher names (first, middle/last, last/maiden) | examiner name lookup for other types (BR-007); file definition staged (other module folder) |
| School user (SCHUSR) | User number and user name | creator / updater names (BR-006); file definition staged (_SUBPROGRAMS) |
| School user authorization (SCHUAL) | User / school pairs for the per-school authorization check | referenced only by the commented-out check (BR-015); file definition not staged |
| Code table (TBLFLD) | Table name + code to description rows | schedule status description (table 'SXSSTS') (BR-006); file definition staged (_SUBPROGRAMS) |
| Menu control (MENUCTL) | Control record read once at start | screen control lines; not a gate (BR-002) |
| Print request (no physical file) | The accepted batch number + job queue option + job name | the logical output of the module (BR-010, BR-012) |

## 8. External Interfaces

### Programs Called by This Module

Controller (SXM636CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SXM636') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM636 | The selection/detail program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | Read system option 8228 (job queue name) | Available (CTLSRC, per project notes for sibling CLPs; no staged member) |
| SXM637 | The batch print program (submitted via SBMJOB) | Not found |
| MSGJOBQ | Job-status display for the submitted job | Available (CTLSRC; staged, _SUBPROGRAMS) |

Screen program (SXM636):

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 (x4) | Date format conversion (DMY to YMD at start; YMD to DMY for schedule, created and updated dates) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM558 | Schedule batch search (Cmd 02) | Not found |
| SXM542 | Schedule detail view (Cmd 03, display only) | Not found |
| SST508 (x6) | Name assembly (first + last + other into a 40-character name) for the examiner lookups | Available (staged with real content in _SUBPROGRAMS) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SXM636FM | SXM636 | The detail screen (display file; declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SXMSDH | SXM636 | Exam schedule master (existence check, detail fill, navigation) | Not found (file definition not staged) |
| SGMEXM | SXM636 | Exam master (code/name fill; detail parameters) | Not found (file definition not staged) |
| SFCMST | SXM636 | School master (centre name) | Not found (file definition not staged) |
| SXMENR | SXM636 | Exam enrollment (examiner number and type per slot) | Not found (file definition not staged) |
| SXMTCH | SXM636 | Satellite teacher names (examiner type '0') | Not found (file definition not staged) |
| STCMST | SXM636 | Teacher names (examiner other types) | Available (definition staged in another module folder) |
| SCHUSR | SXM636 | School user names (created/updated by) | Available (staged, _SUBPROGRAMS) |
| TBLFLD | SXM636 | Code table (status description, table 'SXSSTS') | Available (MMSRC; staged, _SUBPROGRAMS) |
| MENUCTL | SXM636 | Control record read once at start | Available (CTLSRC; definition staged, _SUBPROGRAMS) |
| SCHUAL | SXM636 | School user authorization (commented-out check only) | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SXM636' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| View or print any school's schedule | No per-school check in the staged code | The school user authorization check (SCHUAL, message 03) is commented out (BR-015); any existing batch can be entered, viewed and printed |
| The print job itself | No password, ticket, or re-check in the staged source | SXM637 (the print program) is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SXM636' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'. The
  signed-in user ID is retrieved with RTVUSRPRF immediately before the check.
- The internal user number returned by the access check is passed to the
  screen program and is used only by the dead key list of the commented-out
  authorization check (BR-015).
- The menu control chain on the screen is not a gate (its miss indicator is
  never tested).
- Access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Examination Schedule Batch# cannot be blank ! | Batch number left blank (or search returned nothing) |
| 2 | Examination Schedule Batch# not exist, please check! | Entered / selected batch not in the exam schedule master |
| 3 | You are not authorised to access this school. | Defined, never raised: the school user authorization check is commented out (BR-015) |

The message table declares 15 slots but defines only these three texts.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch print program not staged | SXM637 (the actual print program) is not staged; the report content, layout, sorting and any filtering are Unable to determine from source code | BR-012, BR-014; US-006 |
| Search/detail programs not staged | SXM558 (batch search) and SXM542 (detail view) are not staged; their screens and checks cannot be documented | BR-003, BR-008; US-002, US-004 |
| Per-school authorization disabled | The school user authorization check (SCHUAL, message 03) exists only in commented-out code in both places; as staged, any authorised user can view and print any school's exam schedule -- a data-exposure risk if the live system matches the staged source | BR-015; US-003, US-006 |
| Master file definitions not staged | SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH and SCHUAL layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-005 to BR-009 |
| Job queue option unchecked | The controller does not verify MENU16's result: a blank or invalid job queue name from system option 8228 goes straight into SBMJOB | BR-012; US-006 |
| Job-status screen unknown | MSGJOBFM (the MSGJOBQ screen) is not staged; what the user sees after submission is Unable to determine from source code | BR-013; US-006 |
| Navigation is unrestricted | Roll-up / roll-down walks the whole schedule master with wrap-around and no school, exam or status filter | BR-009; US-005 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank | BR-002; US-001 |
| Staged RPG sequence-area markers corrupted | Columns 1-6 change markers are invalid bytes in the staged copy (shown as '~' in the Complete Functional Specification Appendix B); the logic was verified from column 7 onward (437 lines, 109 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM637** (and SXM558, SXM542) so the print report,
   the batch search and the detail view can be documented and tested before
   any replacement is scoped.
2. **Re-enable or deliberately retire the per-school authorization check**:
   either restore the commented-out SCHUAL check (message 03 already exists)
   or record that the restriction is intentionally removed; as staged the
   module exposes every school's exam schedules to every school user.
3. **Validate the job queue name** returned by system option 8228 before the
   SBMJOB, and surface a submission failure to the user.
4. **Remove the dead code**: the unused key list (internal user number +
   school number) left behind by the commented-out check, the unused
   work-area assignments, and the never-raised message 03 (or implement the
   check it describes).
5. **Consider a status filter on navigation** (e.g. only active schedule
   batches) so roll-up / roll-down does not walk voided or historical
   batches.
6. **Fill the screen time area** (or remove it) so the header is complete.
7. **Replace the shared date utilities** (DATE10, DAT507) with native IBM i
   date handling.

---

## 9. User Stories

# Print Licencee Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print
Licencee Exam Schedule module (SXM636CL/SXM636) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Licencee Exam Schedule (S695) |
| Primary Program | SXM636 |
| Controller | SXM636CL |
| Display file | SXM636FM |
| Batch job program | SXM637 -- submitted by the controller to the job queue from system option 8228 after Confirm Print; program not staged |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- exam (printed listing of a licencee exam schedule batch) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM636CL.CLP, SXM636.RPG, SXM636FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the detail screen (with the standard entry access check) |
| Epic 2: Selecting the Exam Batch | US-002, US-003 | Enter / search the batch number; the full schedule detail on screen |
| Epic 3: Detail View and Navigation | US-004, US-005 | Cmd 03 read-only detail view; roll-up / roll-down stepping through schedules |
| Epic 4: Confirming the Print | US-006, US-007 | Cmd 07 submits the batch print job (and the job-status display); Cmd 01 cancels |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Print Licencee Exam Schedule" (S No 695; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SXM636').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM636CL |

---

## Epic 1: Access

---

### US-001 | Open the Print Licencee Exam Schedule Screen

**As a** school administration user,
**I want to** open the "Print Licencee Exam Schedule" screen,
**so that** I can look up an examination schedule batch and arrange its
printed listing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SXM636'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SXM636', the reverse-video title "Print Licencee Exam Schedule Listing",
  the current date, and the legends 'Cmd 01 = Return', 'Cmd 02 = Srch
  Schedule Batch', 'Cmd 03 = View Detail' and 'Cmd 07 = Confirm Print'.
- Given the screen opens, then the Examination Batch# field is empty and all
  detail areas (centre/date, studio, examination, times, breaks, status,
  examiners, creation and update information) are blank: nothing is
  pre-loaded.
- Given the clock time is shown, note a source defect: the "Time:" area is
  never filled by the program and always displays blank (see Known Gaps).
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Confirm Print) with a valid batch number.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (screen
opens empty) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Print Licencee Exam Schedule -- detail screen (single record
SCRN1, 24 rows by 80 columns). (green-screen title: '  Print Licencee Exam
Schedule Listing  ')

Row 1 shows the program reference 'SXM636' at column 2, a control line at
column 18, "Date:" at column 65 and the current date with century at column
71 (dd/mm/yyyy). Row 2 shows the reverse-video title at column 18, "Time:"
at column 65 and a time area at column 71 (never filled, see Known Gaps).
Row 3 carries the "Examination Batch#...:" input field; rows 4-12 carry the
detail labels and fields; the red error line is at row 20. Command legends:
'Cmd 01 = Return' at row 22 column 2, 'Cmd 02 = Srch Schedule Batch' at row
22 column 25, 'Cmd 03 = View Detail' at row 22 column 60, 'Cmd 07 = Confirm
Print' at row 23 column 25. A second control line sits at row 21.

---

## Epic 2: Selecting the Exam Batch

---

### US-002 | Enter or Search the Exam Schedule Batch Number

**As a** school administration user,
**I want to** enter or search the examination schedule batch number,
**so that** I can target exactly the exam schedule I want to print.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open, then the Examination Batch# field (8 digits) is
  mandatory: pressing any key with the field empty shows "Examination
  Schedule Batch# cannot be blank !" and the field is locked (reverse video,
  cursor placed on it).
- Given I press Cmd 02 (Srch Schedule Batch), then the batch number field is
  cleared and the schedule batch search program (SXM558) opens; the batch
  number it returns is placed in the screen field and immediately validated.
  If I return from the search without a selection, the field stays empty and
  the blank-batch message is shown. (What SXM558 itself presents is Unable
  to determine from source code -- not staged.)
- Given I enter a batch number that is not in the exam schedule master, then
  "Examination Schedule Batch# not exist, please check!" is shown, all detail
  areas are cleared, and the batch number field is locked.
- Given I press Cmd 03 (View Detail) or any other key while the batch number
  is empty, then the blank-batch message is shown (Cmd 03 does not bypass
  the check).

**Business Rules Covered:** BR-003 (Cmd 02 search), BR-004 (batch number
mandatory), BR-005 (batch must exist) -- Business Rules Wiki section 4

#### User Interface

**Fields:** 'Examination Batch#...:' with the 8-digit batch number at row 3
column 31 (zero-suppressed; locked in reverse video with cursor under the
error condition). Error text appears on the red line at row 20.

---

### US-003 | Review the Full Schedule Detail on the Screen

**As a** school administration user,
**I want to** see the full schedule for the selected examination batch,
**so that** I can confirm it is the right batch before printing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid batch number is on the screen, then the detail areas are
  filled with: the centre name (blank when the school has no master record)
  and the schedule date (dd/mm/yyyy); the studio number; the examination
  code and examination name (both blank when the exam has no master
  record); the session start and end times; tea break 1 start/end, lunch
  break start/end and tea break 2 start/end; the schedule status character
  with its description (description blank when the status has no table
  row); up to three examiner slots, each showing the examiner reference
  number, examiner number, one-character type and name; and the creation and
  update audit (user number, user name, date, time).
- Given an examiner's type is '0', then the examiner name is resolved from
  the satellite (licencee) teacher master; for any other type the name is
  resolved from the regular teacher master; when the name cannot be resolved,
  the name shows blank.
- Given the created-by or updated-by user has no user record, then that user
  name shows blank (the user number, date and time still show).
- Note a source defect in the second examiner slot: when that examiner's
  type is '0' (satellite teacher), the assembled name is written into the
  FIRST examiner's name area instead, and the second slot's own name area is
  left as it was; the regular-teacher path of the second slot is unaffected
  (see the Technical Observations of the Complete Functional
  Specification).
- Given I change the batch number (or use search / roll-up / roll-down),
  then the detail areas are reloaded for the new batch on the next pass.
- Note a source risk: the per-school authorization check that was written
  for this screen is commented out in the staged source; as staged, any
  authorised user can review any school's exam schedule (see Known Gaps).

**Business Rules Covered:** BR-006 (full detail fill), BR-007 (examiner
resolution by type) -- Business Rules Wiki section 4

#### User Interface

**Detail area (rows 4-19):** 'Centre / Date........:' row 4 with centre name
(blue, column 35) and date (pink, dd/mm/yyyy, column 44); 'Examination
Studio...:' row 5 (column 31); 'Examination Code.....:' row 6 with code
(column 31) and name (pink, column 40); 'Schedule Start Time..:' /
'Schedule End Time..:' row 8 (hh:mm, columns 31 / 64); tea break 1 row 9,
lunch row 10, tea break 2 row 11 (start at column 31, end at column 64,
break times in yellow); 'Schedule Batch Status:' row 12 with status
character (red, column 31) and description (blue, column 33); examiner rows
13-15 each with reference number (cyan, column 31), examiner number (column
40), type (yellow, column 46) and name (blue, column 48); 'Creation
By..........:' row 16 (user number column 31, name pink column 37);
'Created Date / Time..:' row 17; 'Updated By...........:' row 18;
'Updated Date / Time..:' row 19.

---

## Epic 3: Detail View and Navigation

---

### US-004 | Open the Exam Schedule Detail View (Cmd 03)

**As a** school administration user,
**I want to** open the read-only detail view of the selected batch with Cmd
03,
**so that** I can inspect the schedule in more depth before printing.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the detail program
SXM542 is not staged)

#### Acceptance Criteria

- Given the batch number on screen exists in the exam schedule master and I
  press Cmd 03 (View Detail, F3), then the detail program (SXM542) opens
  with the batch number, the exam's reporting time and from/to dates, the
  exam base number, a one-character option meaning "display only, selection
  not allowed", and the exam type; the screen re-displays when the detail
  view returns.
- Given the batch number is empty and I press Cmd 03, then "Examination
  Schedule Batch# cannot be blank !" is shown (the detail view does not
  open).
- Given the batch number is not in the exam schedule master and I press Cmd
  03, then "Examination Schedule Batch# not exist, please check!" is shown.
- Note: what the detail view itself shows and checks is Unable to determine
  from source code (SXM542 not staged).

**Business Rules Covered:** BR-008 (Cmd 03 read-only detail) -- Business
Rules Wiki section 4

#### User Interface

The 'Cmd 03 = View Detail' legend is at row 22 column 60. No on-screen
change while the detail view is open; on return the screen re-displays with
the batch number unchanged.

---

### US-005 | Step Through Schedule Records with Roll-Up / Roll-Down

**As a** school administration user,
**I want to** step through the exam schedule records one by one,
**so that** I can browse available schedule batches without knowing their
numbers.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press roll-up, then the next schedule record in file order is
  taken: its batch number is placed in the Examination Batch# field and the
  screen re-displays with the normal validation and detail reload for that
  batch.
- Given I press roll-down, then the previous schedule record is taken the
  same way.
- Given I roll-up at the last record, then the display wraps around to the
  first record of the schedule master; given I roll-down at the first
  record, then the display wraps around to the last record.
- Note a limitation: the stepping walks the whole schedule master with no
  filter by school, exam or status; note also the source risk that the
  per-school authorization check is commented out (see Known Gaps).

**Business Rules Covered:** BR-009 (roll-up / roll-down with wrap-around) --
Business Rules Wiki section 4

#### User Interface

The display file maps the roll-up and roll-down keys (F16 / F17 style
navigation) to their indicators; the batch number field (row 3 column 31)
receives the batch number of the record now positioned, and the whole detail
area reloads on the next pass.

---

## Epic 4: Confirming the Print

---

### US-006 | Confirm Print: Submit the Batch Print Job

**As a** school administration user,
**I want to** press Cmd 07 (Confirm Print) to send the selected exam
schedule to the printer,
**so that** the licencee exam schedule listing is produced as a printed
report without any further action from me.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the print
program SXM637 is not staged)

#### Acceptance Criteria

- Given a valid batch number is displayed and I press Cmd 07 (Confirm Print,
  F7), then the screen program returns the batch number with the confirm
  outcome and the controller submits a batch print job: job name SXM637, on
  the job queue named by system option 8228, running the print program
  SXM637 with the batch number as its single parameter.
- Given the job queue option (8228) returns a blank or invalid queue name,
  note a source gap: the controller does not verify the option result before
  submitting (see Known Gaps).
- Given the job is submitted, then the controller shows the shared
  job-status display for job 'SXM637' (MSGJOBQ) and the run ends. What the
  job-status screen shows is Unable to determine from source code (its
  display file is not staged).
- Given I press Cmd 07 while a validation message is showing (blank or
  unknown batch), then no job is submitted: the message stays and the screen
  re-displays.
- Note: what the printed report contains and how it is laid out is Unable to
  determine from source code (SXM637 not staged).

**Business Rules Covered:** BR-010 (Cmd 07 returns the batch), BR-012
(job-queue option + SBMJOB), BR-013 (job-status display), BR-014 (report
lives outside the staged members) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Confirm Print' legend is at row 23 column 25. After the
submission the user is taken to the job-status display of the shared program
MSGJOBQ (content: Unable to determine from source code). No print
confirmation message is shown by the controller itself in the staged source.

---

### US-007 | Cancel Without Printing

**As a** school administration user,
**I want to** press Cmd 01 (Return) at any time,
**so that** I can leave the module without printing anything.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return, F1) at any point -- before or after entering
  a batch, with or without errors showing -- then the module ends without
  submitting any job and without any message.
- Given I press Cmd 01, then no batch print job appears on any job queue and
  no job-status display is shown.

**Business Rules Covered:** BR-011 (Cmd 01 cancels) -- Business Rules Wiki
section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 2.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Batch print program not staged | SXM637 (the actual print program) is not staged; the report content, layout, sorting and any filtering are Unable to determine from source code | US-006 |
| Search/detail programs not staged | SXM558 (batch search) and SXM542 (detail view) are not staged; their screens and checks cannot be documented | US-002, US-004 |
| Per-school authorization disabled | The school user authorization check (SCHUAL, message "You are not authorised to access this school.") exists only in commented-out code in both places; as staged, any authorised user can review and print any school's exam schedule | US-003, US-005, US-006 |
| Master file definitions not staged | SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH and SCHUAL layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | US-003, US-005 |
| Job queue option unchecked | The controller does not verify MENU16's result: a blank or invalid job queue name from system option 8228 goes straight into the job submission | US-006 |
| Job-status screen unknown | MSGJOBFM (the MSGJOBQ screen) is not staged; what the user sees after submission is Unable to determine from source code | US-006 |
| No print confirmation | The controller shows no confirmation of a successful submission; the user relies on the job-status display and the print output itself | US-006 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank | US-001 |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM637** (and SXM558, SXM542) so the print report,
   the batch search and the detail view can be documented and tested before
   any replacement is scoped.
2. **Re-enable or deliberately retire the per-school authorization check**:
   either restore the commented-out check (message text already exists) or
   record that the restriction is intentionally removed; as staged the module
   exposes every school's exam schedules to every school user.
3. **Validate the job queue name** from system option 8228 before submitting,
   and confirm the submission result to the user (a print-confirmation
   message is absent in the staged source).
4. **Consider a status filter on the roll-up / roll-down navigation** (e.g.
   only active schedule batches) so browsing does not walk voided or
   historical batches.
5. **Remove the dead code** left behind by the commented-out authorization
   check (the unused key list) and the never-raised message 03 (or implement
   the check it describes).
6. **Fill the screen time area** (or remove it) so the header is complete.
7. **Replace the shared date utilities** (DATE10, DAT507) with native IBM i
   date handling.

---

## 9A. Embedded ERD (Business View)

# Print Licencee Exam Schedule

## Entity Relationship Diagram (Business View)

> **Module:** Print Licencee Exam Schedule (SXM636CL / SXM636)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH, STCMST, SCHUSR,
> TBLFLD, MENUCTL (all read); SCHUAL (referenced only by commented-out
> code); SXM636FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| EXAM_SCHEDULE | SXMSDH | Examination batch number (8 0; CHAIN, SETLL, SETGT and READ/READP all key on the batch number) | Central entity: one record per examination schedule batch; source of every screen detail; the navigation order for roll-up / roll-down |
| EXAM_MASTER | SGMEXM | Exam number (6 0) | Exam code and name for the schedule; also the source of the Cmd 03 detail parameters (reporting time, from/to dates, base number, exam type) |
| SCHOOL_MASTER | SFCMST | School number (3 0) | Centre name for the schedule row |
| EXAM_ENROLLMENT | SXMENR | Examiner reference number (8 0) | First step of examiner resolution: maps each of the three examiner slots of a schedule to a resource number and a one-character type |
| SATELLITE_TEACHER | SXMTCH | Teacher number (5 0) | Licencee/satellite teacher names (first, last, other); used when the examiner type is '0' |
| TEACHER_MASTER | STCMST | Teacher number (5 0) | Regular teacher names (first, middle/last, last/maiden); used for all other examiner types |
| SCHOOL_USER | SCHUSR | User number (5 0) | Creator and updater names for the schedule audit |
| SCHOOL_USER_AUTH | SCHUAL | (Internal user number, school number) per the commented-out key list | Referenced ONLY by the commented-out per-school authorization check; no live reference in the staged source |
| TABLE_DEFINITION | TBLFLD | (Table name, code) | Description of the schedule status character (table name 'SXSSTS') |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| PRINT_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted batch number handed to the controller, plus the job queue (system option 8228) and the job name SXM637 |

Note: this module writes no master data file. Every staged file reference is
an input file. The only output of a Confirm Print is a submitted batch job
(SXM637 with the batch number); the print program itself is not staged, so
the report it produces is Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "exam number references the exam master"
    EXAM_SCHEDULE }o--|| SCHOOL_MASTER : "school number looks up the centre name"
    EXAM_SCHEDULE ||--o| EXAM_ENROLLMENT : "up to three examiner slots reference enrollment records"
    EXAM_ENROLLMENT }o--o| SATELLITE_TEACHER : "type 0 resources resolve to satellite teachers"
    EXAM_ENROLLMENT }o--o| TEACHER_MASTER : "other types resolve to regular teachers"
    EXAM_SCHEDULE }o--|| SCHOOL_USER : "created by and updated by user numbers"
    SCHOOL_USER ||--o| SCHOOL_USER_AUTH : "disabled per-school authorization key"
    EXAM_SCHEDULE ||--o| PRINT_REQUEST : "confirm print submits the batch number"
    EXAM_SCHEDULE }o--|| TABLE_DEFINITION : "status code described via table SXSSTS"
    MENU_CONTROL ||--o| PRINT_REQUEST : "control record read once at start"

    EXAM_SCHEDULE {
        numeric BATCH_NO "SXSBCH 8 0, primary key, entered on screen"
        numeric SCHOOL_NO "SXSSTR 3 0, centre name from SFCMST"
        date SCHEDULE_DATE "SXSDTE 8 0, year month day, shown dd/mm/yyyy"
        numeric STUDIO_NO "SXSSTD 3 0"
        numeric EXAM_NO "SXEXMN 6 0, exam code and name from SGMEXM"
        char STATUS "SXSSTS 1A, described via TBLFLD table SXSSTS"
        time SESSION_TIMES "SXSSTI, SXSETI, SXEB1S/E, SXELCS/E, SXEB2S/E, 4 0 each"
        numeric EXAMINER_REF_1 "SXEEM1 8 0, plus SXEEM2 and SXEEM3"
        numeric CREATED_BY "SXHCID 5 0, name from SCHUSR"
        numeric UPDATED_BY "SXHUID 5 0, name from SCHUSR"
        date AUDIT_TIMES "SXHCDT, SXHUDT, SXHCTI, SXHUTI"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the schedule exam number"
        string EXAM_CODE "SXMSNM, shown on screen"
        string EXAM_NAME "SXMNAM, shown on screen"
        string DETAIL_PARAMS "reporting time, from/to dates, base number, exam type -- passed to the Cmd 03 detail program"
    }

    SCHOOL_MASTER {
        numeric SCHOOL_NO_PK "chained by the schedule school"
        string CENTRE_NAME "SFFRDS, shown on the Centre / Date row"
    }

    EXAM_ENROLLMENT {
        numeric EXAMINER_REF_PK "chained by SXEEM1/2/3"
        numeric RESOURCE_NO "SXRTNU 5 0, the examiner number"
        char EXAMINER_TYPE "SXETTY 1A, 0 means satellite teacher"
    }

    SATELLITE_TEACHER {
        numeric TEACHER_NO_PK "chained when the examiner type is 0"
        string FIRST_NAME "SXFNAM, assembled by SST508"
        string LAST_NAME "SXLNAM, assembled by SST508"
        string OTHER_NAME "SXONAM, assembled by SST508"
    }

    TEACHER_MASTER {
        numeric TEACHER_NO_PK "chained for all other examiner types"
        string FIRST_NAME "STFNAM, assembled by SST508"
        string LAST_NAME "STLNAM, assembled by SST508"
        string OTHER_NAME "STONAM, assembled by SST508"
    }

    SCHOOL_USER {
        numeric USER_NO_PK "chained by created by and updated by"
        string USER_NAME "SCHNAM, shown on the audit rows"
    }

    SCHOOL_USER_AUTH {
        numeric INTERNAL_USER_NO "first key part of the commented-out key list"
        numeric SCHOOL_NO "second key part of the commented-out key list"
    }

    TABLE_DEFINITION {
        string TABLE_NAME "FLD1 6, fixed literal SXSSTS for statuses"
        string CODE "FLD2 6, the status character"
        string DESCRIPTION "TBLDSC, shown beside the status"
    }

    PRINT_REQUEST {
        numeric BATCH_NO "8 0, returned to the controller on Confirm Print"
        string JOB_QUEUE "name from system option 8228 via MENU16"
        string JOB_NAME "SXM637, submitted via SBMJOB"
    }

    MENU_CONTROL {
        string CONTROL_LINES "same-named fields fill the screen control lines"
    }
```

## 3. Entity Definitions

### 3.1 EXAM_SCHEDULE (SXMSDH)

Physical file SXMSDH, input, externally described, keyed. Every access in the
staged source keys on the examination batch number: CHAIN (existence check
and detail fill), SETLL (roll-up wrap to the first record, keyed on a
zeroed batch number), SETGT (roll-down wrap, keyed on the highest value),
READ/READP (roll-up/roll-down stepping). Referenced fields: SXSBCH (batch
number, 8 0), SXSSTR (school number, 3 0), SXSDTE (schedule date, 8 0,
year-month-day), SXSSTD (studio number, 3 0), SXEXMN (exam number, 6 0),
SXSSTS (schedule status, 1A), SXSSTI/SXSETI (session start/end times, 4 0),
SXEB1S/SXEB1E (tea break 1, 4 0), SXELCS/SXELCE (lunch, 4 0), SXEB2S/SXEB2E
(tea break 2, 4 0), SXEEM1/SXEEM2/SXEEM3 (examiner reference numbers, 8 0),
SXHCID/SXHCTI (created by number, 5 0 / time, 6 0), SXHCDT (created date, 8
0), SXHUID/SXHUTI (updated by number, 5 0 / time, 6 0), SXHUDT (updated
date, 8 0). Definition Not found: beyond the referenced fields the layout
and full key are Unable to determine from source code.

### 3.2 EXAM_MASTER (SGMEXM)

Physical file SGMEXM, input, externally described, keyed. CHAINed by the
schedule's exam number (SXEXMN, copied into a 6 0 numeric) to fill the exam
code (SXMSNM) and name (SXMNAM); on a miss both screen areas are blanked.
The Cmd 03 detail call additionally passes fields for the exam reporting
time, from/to dates, base number and exam type that are not explicitly
assigned anywhere in the staged member; they are presumed to be exam master
record fields (last populated by the CHAIN in the detail-fill pass), but
their exact source and timing are Unable to determine from source code.
Definition Not found.

### 3.3 SCHOOL_MASTER (SFCMST)

Physical file SFCMST, input, externally described, keyed by the 3-digit
school number. CHAINed by the schedule's school number during the detail
fill; on a hit the centre name (SFFRDS, 8A) is shown on the Centre / Date
row, on a miss the centre name is left blank (a miss does not reject the
record -- unlike the sibling module S690, there is no school-existence
filter here). Definition Not found.

### 3.4 EXAM_ENROLLMENT (SXMENR)

Physical file SXMENR, input, externally described, keyed. CHAINed three
times by the schedule's examiner reference numbers (SXEEM1/2/3, 8 0). On a
hit the resource number (SXRTNU, 5 0) and the one-character examiner type
(SXETTY, 1A) are taken; on a miss the examiner number is set to zero and
the type left blank. Definition Not found.

### 3.5 SATELLITE_TEACHER (SXMTCH)

Physical file SXMTCH, input, externally described, keyed by the 5-digit
examiner number. CHAINed when the examiner type is '0'; the three name
fields (SXFNAM first, SXLNAM last, SXONAM other) are passed to the shared
name utility SST508, which assembles them into a 40-character display name.
On a miss the name shows blank. Definition Not found.

### 3.6 TEACHER_MASTER (STCMST)

Physical file STCMST, input, externally described, keyed by the 5-digit
examiner number. CHAINed for every examiner whose type is not '0' (this also
includes slots whose enrollment record was missing, which arrive with
examiner number zero); the three name fields (STFNAM, STLNAM, STONAM) are
passed to SST508 the same way as for satellite teachers. Definition
Available: staged in another module folder
(01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf), confirming
the three name fields used here.

### 3.7 SCHOOL_USER (SCHUSR)

Physical file SCHUSR, input, externally described, keyed by the 5-digit user
number. CHAINed twice: by the schedule's created-by number (SXHCID) and
updated-by number (SXHUID); on a hit the user name (SCHNAM) is shown on the
audit rows, on a miss the name is left blank. Available; definition staged
(SCHUSR.pf in _SUBPROGRAMS), confirming the name field.

### 3.8 SCHOOL_USER_AUTH (SCHUAL)

Referenced only by commented-out code: two disabled blocks each read SETOF
96 / CHAIN SCHUAL with a two-part key list (the internal user number from
the access check, then the schedule's school number) and, on a hit, would
reject with "You are not authorised to access this school." (message 03).
The live key list (internal user number + school number) is still built on
every pass but is never used. No live reference exists in the staged source.
Definition Not found: the key structure is known only from the commented-out
key list; the full layout is Unable to determine from source code.

### 3.9 TABLE_DEFINITION (TBLFLD)

Physical file TBLFLD, input, externally described, keyed. CHAINed with a
two-part key: the table name (FLD1, 6 characters) fixed to the literal
'SXSSTS' (the table for schedule statuses) and the code (FLD2, 6 characters)
set from the schedule status character. On a hit the description (TBLDSC)
is shown beside the status; on a miss the description is blanked. Available;
definition staged (TBLFLD.pf in _SUBPROGRAMS).

### 3.10 MENU_CONTROL (MENUCTL)

Control file read once at start: CHAIN on the literal key 1 (miss indicator
99 never tested). Same-named fields merge into the display file's control
lines (rows 1 and 21). Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.11 PRINT_REQUEST (no physical file -- logical parameter set)

The output side of the module: the batch number (8 0) returned by the screen
program on Confirm Print, converted by the controller to an 8-character
string, and submitted via SBMJOB as the single parameter of the batch print
program SXM637, under job name SXM637, on the job queue named by system
option 8228 (read through MENU16). This parameter set plus the job queue is
the whole "record" of the module's output; the job-status display (MSGJOBQ
for job 'SXM637') is shown afterwards.

## 4. Relationship Descriptions

- EXAM_SCHEDULE to EXAM_MASTER (many-to-one): each schedule's exam number
  references the exam master; the exam code and name are filled by CHAIN
  during the detail pass, and the exam master also supplies the Cmd 03
  detail parameters.
- EXAM_SCHEDULE to SCHOOL_MASTER (many-to-one): each schedule's school
  number looks up the centre name; a missing school record leaves the centre
  name blank but does not reject the schedule.
- EXAM_SCHEDULE to EXAM_ENROLLMENT (one-to-zero-or-many, bounded by 3 in use):
  the schedule carries up to three examiner reference numbers, each CHAINed
  to the enrollment file for the examiner number and type.
- EXAM_ENROLLMENT to SATELLITE_TEACHER (many-to-zero-or-one): when the
  examiner type is '0', the examiner number is CHAINed to the satellite
  teacher file for the name.
- EXAM_ENROLLMENT to TEACHER_MASTER (many-to-zero-or-one): when the examiner
  type is any other value (including a missing enrollment record, which
  arrives with examiner number zero), the examiner number is CHAINed to the
  teacher master for the name.
- EXAM_SCHEDULE to SCHOOL_USER (many-to-one, twice): the created-by and
  updated-by user numbers reference the school user file for the audit names.
- SCHOOL_USER to SCHOOL_USER_AUTH (one-to-many): the internal user number and
  a school number would form the authorization key; the check is
  commented out, so no live relationship is exercised.
- EXAM_SCHEDULE to TABLE_DEFINITION (many-to-one): the schedule status
  character is looked up in table 'SXSSTS' for its description.
- EXAM_SCHEDULE to PRINT_REQUEST (one-to-zero-or-one): a Confirm Print on a
  valid schedule produces the submitted print request.
- MENU_CONTROL to PRINT_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.

## 5. Key Design Notes

- Read-only with respect to all master files: the staged programs only
  CHAIN, SETLL, SETGT, READ and READP; no UPDATE, INSERT or DELETE appears
  anywhere in the staged source.
- The examination batch number is the single access key of the module: the
  screen entry, the existence check, the detail fill and the navigation all
  key on it, and it is the only parameter of the submitted print job.
- Examiner resolution is two-level and type-driven (enrollment first, then
  the satellite teacher or the regular teacher master by the type character);
  the same pattern is repeated three times, once per examiner slot.
- The per-school authorization entity (SCHUAL) is part of the design but
  disabled in code: the key is still built, the chain and the rejection
  message are commented out (see BR-015 in the Business Rules Wiki).
- The status character is presented with a description from the shared code
  table (TBLFLD, table 'SXSSTS'), so the business meaning of a status is
  data-driven, not coded.
- The only output of the module is an asynchronous batch job; the job queue
  is configuration-driven (system option 8228), so the print destination is
  an environment property, not a program property.

## 6. Known Gaps and Migration Notes

- File definitions SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH and SCHUAL are not
  staged: field lists beyond the names referenced by this program, and all
  key structures beyond the observed usage, are Unable to determine from
  source code.
- SXM637 (the batch print program), SXM558 (the batch search) and SXM542 (the
  detail view) are not staged: the report, the search screen and the detail
  screen cannot be documented.
- The Cmd 03 detail parameters (exam reporting time, from/to dates, base
  number, exam type) are not assigned in the staged member; their presumed
  origin (exam master record fields, last CHAINed) is a reading of the code,
  not a proven fact.
- The per-school authorization check (SCHUAL) is commented out in both
  places; whether the live system still enforces a school restriction
  elsewhere is Unable to determine from source code. Migration to any new
  design must decide explicitly whether the restriction is kept (the message
  text already exists for it).
- The job queue name comes from system option 8228 with no validation in the
  controller; migration should validate the option result and confirm the
  submission.
- Copy-paste defect in the examiner fill: the second examiner slot's
  satellite-teacher name branch writes the name into the first slot's name
  field, leaving the second slot's name area stale; the regular-teacher
  branch of the second slot is unaffected (Complete Functional
  Specification, Technical Observations).

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule); Business View v2 standard |

---

## 10. Validation Rules

All validations run in the screen program on every screen pass after the
command handling (Cmd 02 falls through into them; Cmd 03 and roll-up /
roll-down always re-display first); a failure loads the message onto the
red error line (row 20), sets the batch-number lock indicator (21), and
re-displays the screen. Indicators 21-27 are cleared before each display
pass (MOVEA '0000000' *IN,21 after every EXFMT; the error line is blanked
at the same point).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Batch number blank (zero) | Zero test | "Examination Schedule Batch# cannot be blank !" (ERR 1) | Batch number (21) |
| V2 | Batch exists in the exam schedule master | CHAIN SXMSDH by the batch | "Examination Schedule Batch# not exist, please check!" (ERR 2) | Batch number (21); every detail area cleared |

The former V3 (per-school authorization via SCHUAL, message 3) exists only
in commented-out code (O1) and is not enforced.

After V2, the confirm test runs: if Cmd 07 (KG) was not pressed, the screen
simply re-displays; if it was, the batch is returned with outcome 'KG'.
Cancel (Cmd 01 / KA) is handled before all of the above.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Signed-in user from the CLP (RTVUSRPRF); internal user number INNUMB (5 0) from SGM580 -- used only by the dead key list of the commented-out check (O1); the SDS QJOBN/QUSER area is present but never read |
| Exam schedule | SXMSDH row: school, date, studio, exam number, batch status, session/break times, three examiner references, created/updated audit; the central entity and the navigation order |
| Exam master | SGMEXM row keyed by exam number: code (SXMSNM), name (SXMNAM); source of the Cmd 03 detail parameters (reporting time, from/to dates, base number, exam type) |
| School master | SFCMST row keyed by the 3-digit school number: centre name (SFFRDS) |
| Examiner slot | One of the three SXEEMn references, resolved via SXMENR (resource number + type) and then SXMTCH (type '0') or STCMST (other) with SST508 name assembly |
| Code table row | TBLFLD row (table 'SXSSTS' + status character) -> description (TBLDSC) |
| School user | SCHUSR row keyed by the 5-digit user number: name (SCHNAM); the audit names |
| Run outcome | KEY1 = 'KA' (cancel) or 'KG' (confirm) plus ES# (the selected 8-digit batch) |
| Print request | The batch number (as an 8-character string) + the job queue name (system option 8228 via MENU16) + the job name SXM637, submitted via SBMJOB |
| Menu control record | MENUCTL record read once at start; same-named fields fill the screen control lines (O4) |

## 12. Database Analysis

The staged source reads ten files and writes none.

### 12.1 SXM636FM (display file)

Workstation display file (F-spec E WORKSTN, file reference SXM636FMCF).
One record: SCRN1 (the detail screen; no subfile). The file-level PRINT
attribute is referenced by no output specification in the staged program.

### 12.2 SXMSDH (exam schedule master)

Input, externally described, keyed. Every access in the staged source keys
on the examination batch number: CHAIN (existence check at line 90 and in
GETREC at line 170), SETLL (roll-up wrap, keyed on the zeroed batch),
SETGT (roll-down wrap, keyed on *HIVAL), READ/READP (roll-up / roll-down
stepping). Referenced fields: SXSBCH (8 0), SXSSTR (3 0), SXSDTE (8 0,
year-month-day), SXSSTD (3 0), SXEXMN (6 0), SXSSTS (1A), SXSSTI/SXSETI
(4 0), SXEB1S/SXEB1E/SXELCS/SXELCE/SXEB2S/SXEB2E (4 0), SXEEM1/2/3 (8 0),
SXHCID (5 0), SXHCTI (6 0), SXHCDT (8 0), SXHUID (5 0), SXHUTI (6 0),
SXHUDT (8 0). Definition Not found: beyond the referenced fields the layout
and full key are Unable to determine from source code.

### 12.3 SGMEXM (exam master)

Input, externally described, keyed. CHAINed by the schedule's exam number
(SXEXMN copied into EXMNUM, 6 0) to fill the exam code (SXMSNM) and name
(SXMNAM); a miss blanks both. The Cmd 03 detail call additionally passes
RTIME, FRDTE, TODTE, BASE# and ETYPE, none of which is explicitly assigned
in the staged member; they are presumed exam-master record fields (O9).
Definition Not found.

### 12.4 SFCMST (school master)

Input, externally described, keyed by the 3-digit school number. CHAINed by
the schedule's school number (STRNO) during the detail fill; on a hit the
centre name (SFFRDS, 8A) is shown, on a miss the centre name is blank (a
miss does not reject the record). Definition Not found.

### 12.5 SXMENR (exam enrollment)

Input, externally described, keyed. CHAINed three times by the examiner
references (EN1/EN2/EN3, 8 0); on a hit the resource number (SXRTNU, 5 0)
and the type (SXETTY, 1A) are taken; on a miss the examiner number is zero
and the type blank. Definition Not found.

### 12.6 SXMTCH (satellite teacher)

Input, externally described, keyed by the 5-digit examiner number. CHAINed
on each examiner slot's type '0' path; the name fields (SXFNAM, SXLNAM,
SXONAM) feed SST508. Definition Not found.

### 12.7 STCMST (teacher master)

Input, externally described, keyed by the 5-digit examiner number. CHAINed
on each examiner slot's non-'0' path (including a missing enrollment
record, which arrives with examiner number zero); the name fields (STFNAM,
STLNAM, STONAM) feed SST508. Available: definition staged in another module
folder (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf),
confirming the three name fields used here.

### 12.8 SCHUSR (school user)

Input, externally described, keyed by the 5-digit user number. CHAINed by
the created-by (SXHCID) and updated-by (SXHUID) numbers; on a hit the name
(SCHNAM) is shown, on a miss blank. Available; definition staged
(SCHUSR.pf in _SUBPROGRAMS).

### 12.9 TBLFLD (code table)

Input, externally described, keyed. CHAINed under the two-part key TYPCDE
(FLD1 = 'SXSSTS' fixed literal, FLD2 = the status character, both 6); on a
hit the description (TBLDSC) is shown, on a miss blank. Available (MMSRC);
definition staged (TBLFLD.pf in _SUBPROGRAMS).

### 12.10 MENUCTL (menu control)

Input, externally described, unkeyed in the staged definition; CHAIN under
the literal key 1 at start, miss indicator 99 not tested, with no OPEN /
CLOSE (OPM automatic file handling). Same-named CTLCTR / CTLSCR fields fill
the screen control lines (O4). Available (CTLSRC); definition staged
(MENUCTL.pf in _SUBPROGRAMS).

### 12.11 SCHUAL (school user authorization)

Referenced only by commented-out code (O1): two disabled blocks would
CHAIN it under the two-part key KEYSTR (internal user number, school
number) and, on a hit, reject with message 3. No live reference in the
staged source. Definition Not found: the key structure is known only from
the commented-out key list; the full layout is Unable to determine from
source code.

### 12.12 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

Second-level reads inside called utilities: INVDAT (DATE10), and the files
of the unstaged SXM558 / SXM542 / SXM637.

## 13. Data Flow

```
Menu
  |
  v
SXM636CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SXM636', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no print)
  |
  |  CALL SXM636 (&INNBR, &ES#, &KEY1)
  v
SXM636 (screen loop)
  |  reads:  SXM636FM (display), MENUCTL (control lines), SXMSDH (existence
  |          check + detail fill + navigation), SFCMST (centre name),
  |          SGMEXM (exam code/name), TBLFLD (status description),
  |          SXMENR (examiner number/type), SXMTCH / STCMST (examiner
  |          names), SCHUSR (audit names)
  |  writes: (none)
  |  calls:  DATE10, DAT507 (x4, dates), SXM558 (batch search, Cmd 02),
  |          SXM542 (detail, Cmd 03, display only), SST508 (x6, names)
  |  returns: &KEY1 = 'KA' (cancel) / 'KG' (confirm), &ES# = selected batch
  |
  v
SXM636CL (continued)
  |  &KEY1 = 'KA' -> end (no job)
  |  CHGVAR &CTLQS = 8228
  |  CALL MENU16 -> &CTLQAL (job queue name)
  |  &JOBQ = &CTLQAL; &ES#C = &ES# (8-char)
  |  SBMJOB CMD(CALL PGM(SXM637) PARM(&ES#C)) JOB(SXM637) JOBQ(&JOBQ)
  |  CALL MSGJOBQ PARM('SXM637')
  |  end
  v
SXM637 (batch job, not staged)
      -> licencee exam-schedule listing print:
         Unable to determine from source code
```

## 14. User Interface Analysis

Screen SXM636FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT, MSGLOC(24), PRINT
attribute unused). Key mapping: *INKA = F1 = "Cmd 01 = Return", *INKB = F2
= "Cmd 02 = Srch Schedule Batch", *INKC = F3 = "Cmd 03 = View Detail",
*INGK = F7 = "Cmd 07 = Confirm Print". Green-screen title: '  Print
Licencee Exam Schedule Listing  '.

Layout:

| Row | Content |
|---|---|
| 1 | 'SXM636' (col 2, white); CTLCTR control line (reverse video, col 18); 'Date:' (col 65); SCDATE 8Y0 dd/mm/yyyy (col 71, yellow high intensity) |
| 2 | title reverse video (col 18); 'Time:' (col 65); TIME named space (col 71, yellow) -- never written by the program (O3) |
| 3 | 'Examination Batch#...:' (col 8); ES# 8Y0 (col 31, EDTCDE(Z), cyan; reverse video + cursor under indicator 21) |
| 4 | 'Centre / Date........:' (col 8); STRNO 3Y0 (col 31, Z); CTRNAM 8A (col 35, blue); SCHDTE 8Y0 (col 44, pink, dd/mm/yyyy) |
| 5 | 'Examination Studio...:' (col 8); STDNO 3Y0 (col 31, Z) |
| 6 | 'Examination Code.....:' (col 8); EXAM 8A (col 31); EXMDSC 40A exam name (col 40, pink) |
| 8 | 'Schedule Start Time..:' (col 8); SSTIME 4Y0 (col 31, hh:mm); 'Schedule End Time..:' (col 43); SETIME 4Y0 (col 64, hh:mm) |
| 9 | 'Tea Break Start Time1:' (col 8); TB1STM (col 31, yellow); 'Tea Break End Time1:' (col 43); TB1ETM (col 64, yellow) |
| 10 | 'Lunch Start Time.....:' (col 8); LBSTM (col 31); 'Lunch End Time.....:' (col 43); LBETM (col 64) |
| 11 | 'Tea Break Start Time2:' (col 8); TB2STM (col 31, yellow); 'Tea Break End Time2:' (col 43); TB2ETM (col 64, yellow) |
| 12 | 'Schedule Batch Status:' (col 8); SCHSTS 1A (col 31, red); STSDSC 35A (col 33, blue) |
| 13-15 | 'Examiner#/Type/Name..:' (col 8); ENn 8Y0 (col 31, cyan, Z); EXMNn 5Y0 (col 40, Z); EXMNTn 1A (col 46, yellow); EXNERn 30A (col 48, blue) -- for n = 1, 2, 3 on rows 13, 14, 15 |
| 16 | 'Creation By..........:' (col 8); CREID 5Y0 (col 31, Z); CRENAM 40A (col 37, pink) |
| 17 | 'Created Date / Time..:' (col 8); CREDTE 8Y0 (col 31, blue, dd/mm/yyyy); CRETIM 6Y0 (col 42, hh:mm:ss) |
| 18 | 'Updated By...........:' (col 8); UPDID 5Y0 (col 31, Z); UPDNAM 40A (col 37, pink) |
| 19 | 'Updated Date / Time..:' (col 8); UPDDTE 8Y0 (col 31, blue); UPDTIM 6Y0 (col 42, hh:mm:ss) |
| 20 | ERROR 60A message line (col 11, red) |
| 21 | CTLSCR control line (col 2) |
| 22 | 'Cmd 01 = Return' (col 2); 'Cmd 02 = Srch Schedule Batch' (col 25); 'Cmd 03 = View Detail' (col 60) |
| 23 | 'Cmd 07 = Confirm Print' (col 25, red) |

Behaviour notes: KEEP is set on the record, so the filled detail stays
displayed across passes; indicators 21-27 are cleared after every EXFMT, so
a corrected re-entry shows no stale lock; ROLLUP(88) / ROLLDOWN(89) give
record-by-record navigation with wrap-around (BR-009); the batch field (ES#)
is the only B (both in and out) field -- every other field is output-only.

## 15. Reports

This module's printed output is produced outside the staged members: the
controller submits the batch print job SXM637 (job name SXM637, queue from
system option 8228) with the selected batch number, and SXM637 -- not
staged -- produces the listing. The report content, column layout, sorting
and any per-school or per-exam filtering are all Unable to determine from
source code. The staged display file declares a file-level PRINT attribute
that no output specification references, and the RPG contains no printer
file. The only report-related evidence in the staged source is the screen
legend 'Cmd 07 = Confirm Print', the module name, the header description
"Print Licencee Examination Schedule.", and the controller's SBMJOB /
MSGJOBQ wiring.

## 16. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM636CL | Access check (user group 'SCH', minimum level 1, program 'SXM636') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM636 | SXM636CL | The selection/detail program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SXM636CL | Read system option 8228 (job queue name) | Available (CTLSRC, per the _SUBPROGRAMS README note; no staged member) |
| SXM637 | SXM636CL (via SBMJOB) | The batch print program | Not found |
| MSGJOBQ | SXM636CL | Job-status display for the submitted job | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DATE10 | SXM636 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | SXM636 (x4) | Date format conversion (DMY to YMD at start; YMD to DMY for the schedule, created and updated dates) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM558 | SXM636 | Schedule batch search (Cmd 02) | Not found |
| SXM542 | SXM636 | Schedule detail view (Cmd 03, display only) | Not found |
| SST508 | SXM636 (x6) | Name assembly (first + last + other into a 40-character name) for the examiner lookups | Available (staged with real content in _SUBPROGRAMS) |

Second-level calls made by the staged utilities: DATE10 reads INVDAT.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SXM636FM | SXM636 | The detail screen (display file; declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SXMSDH | SXM636 | Exam schedule master (existence check, detail fill, navigation) | Not found (file definition not staged) |
| SGMEXM | SXM636 | Exam master (code/name fill; detail parameters) | Not found (file definition not staged) |
| SFCMST | SXM636 | School master (centre name) | Not found (file definition not staged) |
| SXMENR | SXM636 | Exam enrollment (examiner number and type per slot) | Not found (file definition not staged) |
| SXMTCH | SXM636 | Satellite teacher names (examiner type '0') | Not found (file definition not staged) |
| STCMST | SXM636 | Teacher names (examiner other types) | Available (definition staged in another module folder) |
| SCHUSR | SXM636 | School user names (created/updated by) | Available (staged, _SUBPROGRAMS) |
| TBLFLD | SXM636 | Code table (status description, table 'SXSSTS') | Available (MMSRC; staged, _SUBPROGRAMS) |
| MENUCTL | SXM636 | Control record read once at start | Available (CTLSRC; definition staged, _SUBPROGRAMS) |
| SCHUAL | SXM636 | School user authorization (commented-out check only) | Not found (file definition not staged) |

## 17. Error Handling

- Message presentation: all validation failures MOVEL the message from the
  ERR E-table (block at RPG lines 432-437; the 'O* T A B L E S' and '**'
  lines are the structural markers of the table section, not commented-out
  code) into the 60-char ERROR field shown red on row 20, then SETON
  indicator 21 and GOTO START. The message table declares 15 element slots
  but defines texts 1-3 only.
- Message inventory (verbatim, item number in parentheses): 1 "Examination
  Schedule Batch# cannot be blank !"; 2 "Examination Schedule Batch# not
  exist, please check!"; 3 "You are not authorised to access this school."
  (dead text -- the check that would raise it is commented out, O1).
- Utility-supplied text: SGM580's rejection presentation is its own (not
  staged here); MENU16's failure behaviour is its own and is not examined
  by the controller (O7).
- Unchecked conditions: the MENUCTL chain sets indicator 99 without testing
  it; there is no file-status or program-status handling anywhere in the
  RPG.
- Controller: no MONMSG and no return-code checks around SXM636, MENU16,
  SBMJOB or MSGJOBQ; a failed submission surfaces as a system message
  outside this module's control (O7).
- Recovery: none needed -- no file overrides or work members are created by
  this module.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SXM636' -- its own name, so there is no cross-naming quirk like
the SWS556/SGM664 pattern seen in some sibling modules. Failure = silent
end. The signed-in user id is retrieved with RTVUSRPRF immediately before
the check.

Layer 2 (data scope): the staged source contains no live per-school
authorization: the school-user-authorization check (SCHUAL under the key
internal-user-number + school number, message 3 "You are not authorised to
access this school.") is commented out in both places (O1), and any
existing batch can be entered, viewed and printed by any user who passes
layer 1. The menu-control chain on the screen is not a gate (its miss
indicator is never tested). Whether the live system enforces a school
restriction elsewhere is Unable to determine from source code.

Layer 3 (print job): no password, ticket, or re-check in the staged source;
the print program SXM637 is not staged and its internal checks are Unable
to determine from source code.

Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S695"] --> CLP["SXM636CL"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SXM636 interactive RPG"]
    CLP --> MENU16["MENU16 option 8228 job queue"]
    CLP --> SXM637["SXM637 batch print job, via SBMJOB, not staged"]
    CLP --> MSGJOBQ["MSGJOBQ job-status display"]
    RPG --> DATE10["DATE10 date with century"]
    RPG --> DAT507["DAT507 date conversion, four times"]
    RPG --> SXM558["SXM558 batch search, not staged"]
    RPG --> SXM542["SXM542 schedule detail, not staged"]
    RPG --> SST508["SST508 name assembly, six times"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation"] --> CL["SXM636CL CL wrapper"]
    CL --> R["SXM636 interactive RPG"]
    CL --> U1["SGM580 access check"]
    CL --> U2["MENU16 option 8228 job queue"]
    CL --> B["SXM637 batch print job, via SBMJOB, not staged"]
    CL --> U3["MSGJOBQ job-status display"]
    R --> F1["SXM636FM detail screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["SXMSDH exam schedule master"]
    R --> F4["SFCMST school master"]
    R --> F5["SGMEXM exam master"]
    R --> F6["SXMENR examiner enrollment"]
    R --> F7["SXMTCH / STCMST examiner names"]
    R --> F8["SCHUSR audit names"]
    R --> F9["TBLFLD status description"]
    R --> U4["Date helpers: DATE10, DAT507"]
    R --> U5["SXM558 search / SXM542 detail, not staged"]
```

## 21. Logical Architecture

- Presentation: one OPM detail screen (SXM636FM) with four recognized
  commands (Cmd 01 Return, Cmd 02 Srch Schedule Batch, Cmd 03 View Detail,
  Cmd 07 Confirm Print) and roll-up / roll-down navigation; single record,
  no subfile.
- Application logic: a single validated screen loop (SXM636) that turns
  user input into an accepted request (exam batch, outcome 'KG'); all data
  access is read-only existence checking and display enrichment.
- Orchestration: the CL wrapper owns the access gate (SGM580), the
  job-queue option read (MENU16, option 8228), the job submission (SBMJOB)
  and the job-status display (MSGJOBQ); the selection work runs in the
  user's interactive job, the printing in the submitted batch job.
- Print: the licencee exam-schedule listing is produced by SXM637 (not
  staged): Unable to determine from source code.
- Lookup services: shared date utilities for the header and the audit
  dates; TBLFLD for the status description; SST508 for the examiner name
  assembly; MENUCTL for the screen control lines; SXM558/SXM542 for search
  and detail.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.12 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop plus one subroutine
  (GETREC, the detail fill) with three repeated examiner blocks (437 staged
  lines, 109 column-7 '*' comments, 0 column-7 '-' lines), ten file
  references and 13 utility calls. Complexity is low; the densest logic is
  the GETREC fill and the three examiner blocks.
- The CL wrapper is the standard Yamaha exam-print pattern (SGM580 gate,
  screen call, MENU16 option read, SBMJOB, MSGJOBQ) -- structurally
  different from the sibling module S694 (SXM632), whose printing runs
  in-job via SXM635 / SXM634CL.

### 23.2 Notable Patterns and Defects

- O1 (per-school authorization commented out): two 7-line blocks (RPG lines
  75-81 in the Cmd 03 section and lines 150-156 in the main path) would
  SETOF 96 / CHAIN SCHUAL under the key KEYSTR (internal user number +
  school number) and, on a hit, reject with message 3 "You are not
  authorised to access this school." In the staged source both blocks are
  disabled by commenting; the live code still builds the KEYSTR key list on
  every pass (unused), and message 3 is defined but never raised. As
  staged, any authorized user can view and print any school's exam
  schedule. Whether the live system re-implements the restriction elsewhere
  is Unable to determine from source code.
- O2 (examiner-2 satellite name written to the examiner-1 area): in the
  second examiner block the satellite-teacher branch (RPG lines 282-292)
  moves the assembled name into EXNER1 (the first slot's name field)
  instead of EXNER2; the second slot's own name area is left as it was, and
  only the second block's regular-teacher branch (lines 296-305) writes
  EXNER2. Copy-paste defect; the first and third blocks are consistent.
- O3 (Time area never filled): the display file's row-2 time area is the
  named space TIME (DSPF line 38). DATE10 is called with a 60-character
  parameter TTIME (label TIME, RPG line 40), but TTIME is an implicit work
  field, not the screen area, and nothing writes the screen's TIME named
  space, so it displays blank on every pass. Cosmetic defect; as-coded.
- O4 (MENUCTL chain populates the screen control lines): MENUCTL is
  CHAINed under the literal key 1 with failure indicator 99 (not tested) at
  start, with no OPEN / CLOSE (OPM automatic file handling). Same-named
  fields merge with the display file's control lines (rows 1 and 21). The
  staged MENUCTL definition shows no key field; the chain key structure is
  Unable to determine from source code.
- O5 (validations run on every keypress): the confirm-key test (NKG at line
  158) sits after all validations and the detail fill; only the KA (cancel)
  branch precedes them. A plain Enter on an invalid screen therefore raises
  errors even though the user did not request confirmation.
- O6 (dead code): the SDS QPROG / QPARMS area (QJOBN 244-253, QUSER 254-263)
  is never referenced; ADDFLG is blanked once and never tested; CURYMD (the
  DMY-to-YMD converted screen date, line 48) is assigned and never read; the
  KEYSTR key list is built but only the commented-out code would use it
  (O1).
- O7 (option and submission unchecked): the controller does not verify
  MENU16's result -- a blank or invalid job-queue name from system option
  8228 goes straight into SBMJOB -- and it performs no MONMSG or
  return-code check around SBMJOB; a failed submission surfaces as a system
  message outside the module.
- O8 (job-status screen unknown): MSGJOBQ is staged (job-name parameter,
  DATE10, MENU13, SNDRCVF on MSGJOBFM), but the MSGJOBFM display file is
  not staged: what the user sees after submission and how the display ends
  are Unable to determine from source code.
- O9 (detail parameters not assigned): the SXM542 call (RPG lines 95-102)
  passes RTIME, FRDTE, TODTE, BASE# and ETYPE, none of which is explicitly
  assigned in the staged member; they are presumed exam-master record
  fields (last populated by the GETREC CHAIN), so their values are Unable
  to determine from source code.
- O10 (unused PRINT attribute): SXM636FM declares PRINT at file level, but
  no output specification in the staged program uses it; the message-table
  block (RPG lines 432-437) is an E-table section, not print output.
- O11 (staged-file marker bytes): 13 non-ASCII bytes in SXM636.RPG (invalid
  high bytes in the sequence-number area of 13 lines) are legacy SEU change
  marks. Per the fixed-format rule they do not make any line a comment: all
  lines remain active code. Appendix B shows them as '~' to keep this
  document ASCII-only. The staged CLP and DSPF are byte-clean ASCII.
- O12 (indicator hygiene): MOVEA '0000000' *IN,21 clears indicators 21-27
  after every EXFMT; 22-27 are never used.
- O13 (single-record screen, no subfile): unlike the selection screens of
  the sibling exam modules, SCRN1 holds exactly one batch's detail;
  navigation is record-by-record via ROLLUP(88) / ROLLDOWN(89) over the
  whole schedule master with wrap-around and no school, exam or status
  filter.

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SXM636CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SXM636 | SXM636CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| SGM580 | SXM636CL | Program access check ('SCH', minimum level 1, 'SXM636') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| MENU16 | SXM636CL | Read system option 8228 (job queue name) | Available (CTLSRC, per the _SUBPROGRAMS README note; no staged member) |
| SXM637 | SXM636CL (via SBMJOB) | Batch print program for the licencee exam-schedule listing | Not found |
| MSGJOBQ | SXM636CL | Job-status display for the submitted job | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DATE10 | SXM636 | Screen date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | SXM636 (x4) | Date format conversion | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM558 | SXM636 | Schedule batch search (Cmd 02) | Not found |
| SXM542 | SXM636 | Schedule detail view (Cmd 03, display only) | Not found |
| SST508 | SXM636 (x6) | Name assembly for the examiner lookups | Available (staged with real content in _SUBPROGRAMS) |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SXM636FM | SXM636 | Detail screen (display file) | Available (SCSRC) -- staged with this module |
| SXMSDH | SXM636 | Exam schedule master (existence check, detail fill, navigation) | Not found (definition not staged) |
| SGMEXM | SXM636 | Exam master (code/name fill; Cmd 03 detail parameters) | Not found (definition not staged) |
| SFCMST | SXM636 | School master (centre name) | Not found (definition not staged) |
| SXMENR | SXM636 | Exam enrollment (examiner number and type) | Not found (definition not staged) |
| SXMTCH | SXM636 | Satellite teacher names (examiner type '0') | Not found (definition not staged) |
| STCMST | SXM636 | Teacher names (examiner other types) | Available (definition staged in another module folder) |
| SCHUSR | SXM636 | School user names (created/updated by) | Available (CTLSRC); definition staged (SCHUSR.pf in _SUBPROGRAMS) |
| TBLFLD | SXM636 | Code table (status description, table 'SXSSTS') | Available (MMSRC; definition staged in _SUBPROGRAMS) |
| MENUCTL | SXM636 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SCHUAL | SXM636 | School user authorization (commented-out check only) | Not found (definition not staged) |
| MSGJOBFM | MSGJOBQ (second level) | Job-status display screen | Not found (definition not staged) |
| INVDAT | DATE10 (second level) | Internal date source of DATE10 | Not found (definition not staged) |

### A.3 Not-found summary

SXM637 (the batch print program -- the print half of this module), SXM558
(the schedule batch search) and SXM542 (the schedule detail view) are not
staged, as are the file definitions SXMSDH, SGMEXM, SFCMST, SXMENR,
SXMTCH, SCHUAL, MSGJOBFM and INVDAT. Everything else this module calls is
available: SGM580, MSGJOBQ, DATE10, DAT507, SST508, MENUCTL, SCHUSR and
TBLFLD are staged with real content (SCHUSR.pf, MENUCTL.pf, TBLFLD.pf in
_SUBPROGRAMS), MENU16 is confirmed in CTLSRC by the project notes, and
STCMST's definition is staged in another module folder.

## Appendix B: Source Code Listing

Staged folder: 01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule.
Legacy SEU change-mark bytes (non-ASCII, 13 bytes in the RPG sequence-number
area) are displayed as '~' so that this document stays ASCII-only; every
other byte is reproduced as staged, including trailing blanks.

### B.1 SXM636CL.CLP (57 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM636')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&ES#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&ES#C) TYPE(*CHAR) LEN(8)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SXM636) PARM(&INNBR &ES# &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&ES#C) VALUE(&ES#)

             SBMJOB     CMD(CALL PGM(SXM637) PARM(&ES#C)) +
                          JOB(SXM637) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SXM637')

 END:        ENDPGM

```

### B.2 SXM636.RPG (437 lines)

```
    ~H****************************************************************
    ~H* Program Name : SXM636                                        *
    ~H* Created By   : TeeCH                                         *
    ~H* Created on   : 02 Mar 2010                                   *
    ~H* Description  : Print Licencee Examination Schedule.          *
    ~H*--------------------------------------------------------------*
     FSXM636FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSTCMST  IF  E           K        DISK
     FSXMTCH  IF  E           K        DISK
     FSGMEXM  IF  E           K        DISK
     FSXMSDH  IF  E           K        DISK
     FSCHUSR  IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     FSXMENR  IF  E           K        DISK
     FTBLFLD  IF  E           K        DISK
    ~F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    ~E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           ES#     80
     C                     PARM           KEY1    2
     C*
     C                     MOVEL*BLANKS   ADDFLG  1
     C*
     C           1         CHAINMENUCTL              99
     C*
    ~C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C*
     C                     Z-ADDOTDATE    CURYMD  80
 ~   C*
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                DO
     C                     MOVEL'KA'      KEY1
     C                     GOTO END                        CMD 01
     C                     ENDDO
     C*
     C*=============================================================
      *CMD 02 = SEARCH Examination Schedule Batch#
     C*=============================================================
     C   KB                DO
     C                     Z-ADD*ZERO     ES#
     C                     CALL 'SXM558'
     C                     PARM           ES#
     C*
     C                     ENDDO
     C*
     C*=============================================================
      *CMD 03 = VIEW Examination Schedule DETAIL
     C*=============================================================
     C   KC                DO
     C*
     C*                    SETOF                     96
     C*          KEYSTR    CHAINSCHUAL               96
     C*  96                DO
     C*                    MOVELERR,3     ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDDO
     C*
     C           ES#       IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C*
     C                     SETOF                     91
     C           ES#       CHAINSXMSDH               91
     C  N91                DO
     C*Display Only
     C*
     C                     MOVEL'2'       OPT     1
     C                     CALL 'SXM542'
     C                     PARM           ES#
     C                     PARM           RTIME   20
     C                     PARM           FRDTE   80
     C                     PARM           TODTE   80
     C                     PARM           BASE#   30
     C                     PARM           OPT     1
     C                     PARM           ETYPE   1
     C                     GOTO START
     C                     ENDDO
     C   91                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C                     ENDIF
     C                     ENDDO
     C*=============================================================
     C   88                DO
     C                     SETOF                     55
     C                     READ SXMSDH                   55
     C   55                Z-ADD0         ES#
     C   55      ES#       SETLLSXMSDH
     C   55                READ SXMSDH                   55
     C                     Z-ADDSXSBCH    ES#
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C   89                DO
     C                     SETOF                     55
     C                     READPSXMSDH                   55
     C   55                MOVEL*HIVAL    ES#
     C   55      ES#       SETGTSXMSDH
     C   55                READPSXMSDH                   55
     C                     Z-ADDSXSBCH    ES#
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C*Check record exist
     C*
     C           ES#       IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C                     EXSR GETREC
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INNUMB
     C                     KFLD           STRNO
     C*
     C*                    SETOF                     96
     C*          KEYSTR    CHAINSCHUAL               96
     C*  96                DO
     C*                    MOVELERR,3     ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDDO
     C*
     C  NKG                GOTO START
     C*
     C                     MOVEL'KG'      KEY1
     C*
     C           END       TAG
     C                     SETON                     LR
     C********************************************************************
     C* Retrieve Schedule Information                                    *
     C********************************************************************
     C           GETREC    BEGSR
     C*
     C                     SETOF                     91
     C           ES#       CHAINSXMSDH               91
     C  N91                DO
     C                     Z-ADDSXSSTR    STRNO
     C*
     C                     SETOF                     92
    ~C*
     C                     MOVEL*BLANK    CTRNAM
     C           STRNO     CHAINSFCMST               92
     C  N92                MOVELSFFRDS    CTRNAM
 ~   C*
     C                     CALL 'DAT507'
     C                     PARM SXSDTE    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     MOVELOTDATE    SCHDTE
     C*
     C                     Z-ADDSXSSTD    STDNO
     C                     Z-ADDSXEXMN    EXMNUM  60
     C*
     C                     SETOF                     84
     C           EXMNUM    CHAINSGMEXM               84
     C  N84                DO
     C                     MOVELSXMSNM    EXAM
     C                     MOVELSXMNAM    EXMDSC
     C                     ENDDO
     C   84                DO
     C                     MOVEL*BLANKS   EXAM
     C                     MOVEL*BLANKS   EXMDSC
     C                     ENDDO
     C*
     C                     Z-ADDSXSSTI    SSTIME
     C                     Z-ADDSXSETI    SETIME
     C                     Z-ADDSXEB1S    TB1STM
     C                     Z-ADDSXEB1E    TB1ETM
     C                     Z-ADDSXELCS    LBSTM
     C                     Z-ADDSXELCE    LBETM
     C                     Z-ADDSXEB2S    TB2STM
     C                     Z-ADDSXEB2E    TB2ETM
     C                     MOVELSXSSTS    SCHSTS
     C                     Z-ADDSXEEM1    EN1
     C*
     C           TYPCDE    KLIST
     C                     KFLD           FLD1    6
     C                     KFLD           FLD2    6
     C*
     C                     MOVEL*BLANKS   FLD1
     C                     MOVEL*BLANKS   FLD2
     C*
     C                     MOVEL'SXSSTS'  FLD1
     C                     MOVELSCHSTS    FLD2
     C*
     C                     SETOF                     99
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    STSDSC
     C   99                MOVEL*BLANK    STSDSC
     C*
     C                     SETOF                     93
     C           EN1       CHAINSXMENR               93
     C  N93                DO
     C                     Z-ADDSXRTNU    EXMN1
     C                     MOVELSXETTY    EXMNT1
     C                     ENDDO
     C   93                DO
     C                     Z-ADD0         EXMN1
     C                     MOVEL*BLANK    EXMNT1
     C                     ENDDO
     C*
     C           EXMNT1    IFEQ '0'
     C                     SETOF                     98
     C           EXMN1     CHAINSXMTCH               98
     C  N98                DO
     C*
     C                     CALL 'SST508'
     C                     PARM           SXFNAM
     C                     PARM           SXLNAM
     C                     PARM           SXONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER1
     C                     ENDDO
     C*
     C   98                MOVEL*BLANK    EXNER1
     C                     ELSE
     C                     SETOF                     97
     C           EXMN1     CHAINSTCMST               97
     C  N97                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM
     C                     PARM           STLNAM
     C                     PARM           STONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER1
     C                     ENDDO
     C*
     C   97                MOVEL*BLANK    EXNER1
     C                     ENDIF
     C*
     C                     Z-ADDSXEEM2    EN2
     C                     SETOF                     93
     C           EN2       CHAINSXMENR               93
     C  N93                DO
     C                     Z-ADDSXRTNU    EXMN2
     C                     MOVELSXETTY    EXMNT2
     C                     ENDDO
     C   93                DO
     C                     Z-ADD0         EXMN2
     C                     MOVEL*BLANK    EXMNT2
     C                     ENDDO
     C*
     C           EXMNT2    IFEQ '0'
     C                     SETOF                     98
     C           EXMN2     CHAINSXMTCH               98
     C  N98                DO
     C*
     C                     CALL 'SST508'
     C                     PARM           SXFNAM
     C                     PARM           SXLNAM
     C                     PARM           SXONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER1
     C                     ENDDO
     C*
     C   98                MOVEL*BLANK    EXNER1
     C                     ELSE
     C                     SETOF                     97
     C           EXMN2     CHAINSTCMST               97
     C  N97                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM
     C                     PARM           STLNAM
     C                     PARM           STONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER2
     C                     ENDDO
     C*
     C   97                MOVEL*BLANK    EXNER2
     C                     ENDIF
     C*
     C                     Z-ADDSXEEM3    EN3
     C                     SETOF                     93
     C           EN3       CHAINSXMENR               93
     C  N93                DO
     C                     Z-ADDSXRTNU    EXMN3
     C                     MOVELSXETTY    EXMNT3
     C                     ENDDO
     C   93                DO
     C                     Z-ADD0         EXMN3
     C                     MOVEL*BLANK    EXMNT3
     C                     ENDDO
     C*
     C           EXMNT3    IFEQ '0'
     C                     SETOF                     98
     C           EXMN3     CHAINSXMTCH               98
     C  N98                DO
     C*
     C                     CALL 'SST508'
     C                     PARM           SXFNAM
     C                     PARM           SXLNAM
     C                     PARM           SXONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER3
     C                     ENDDO
     C*
     C   98                MOVEL*BLANK    EXNER3
     C                     ELSE
     C                     SETOF                     97
     C           EXMN3     CHAINSTCMST               97
     C  N97                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM
     C                     PARM           STLNAM
     C                     PARM           STONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER3
     C                     ENDDO
     C*
     C   97                MOVEL*BLANK    EXNER3
     C                     ENDIF
     C*
     C                     MOVELSXHCID    CREID
     C                     MOVELSXHCTI    CRETIM
     C*
     C                     CALL 'DAT507'
     C                     PARM SXHCDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     MOVELOTDATE    CREDTE
     C*
     C                     MOVELSXHUID    UPDID
     C                     MOVELSXHUTI    UPDTIM
     C*
     C                     CALL 'DAT507'
     C                     PARM SXHUDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     MOVELOTDATE    UPDDTE
     C*
     C           SXHCID    CHAINSCHUSR               88
     C  N88                MOVELSCHNAM    CRENAM
     C   88                MOVEL*BLANK    CRENAM
    ~C*
     C           SXHUID    CHAINSCHUSR               89
     C  N89                MOVELSCHNAM    UPDNAM
     C   89                MOVEL*BLANK    UPDNAM
     C                     ENDDO
     C*
     C   91                DO
     C                     Z-ADD0         STRNO
     C                     MOVEL*BLANKS   SNAME
     C                     Z-ADD0         SCHDTE
     C*
     C                     Z-ADD0         STDNO
     C                     Z-ADD0         EXMNUM  60
     C                     MOVEL*BLANKS   CTRNAM
     C*
     C                     MOVEL*BLANKS   EXAM
     C                     MOVEL*BLANKS   EXMDSC
     C*
     C                     Z-ADD0         SSTIME
     C                     Z-ADD0         SETIME
     C                     Z-ADD0         TB1STM
     C                     Z-ADD0         TB1ETM
     C                     Z-ADD0         LBSTM
     C                     Z-ADD0         LBETM
     C                     Z-ADD0         TB2STM
     C                     Z-ADD0         TB2ETM
     C                     MOVEL*BLANKS   SCHSTS
     C                     MOVEL*BLANK    STSDSC
     C                     Z-ADD0         EN1
     C                     Z-ADD0         EXMN1
     C                     MOVEL*BLANKS   EXMNT1
     C                     MOVEL*BLANKS   EXNER1
     C                     Z-ADD0         EN2
     C                     Z-ADD0         EXMN2
     C                     MOVEL*BLANKS   EXMNT2
     C                     MOVEL*BLANKS   EXNER2
     C                     Z-ADD0         EN3
     C                     Z-ADD0         EXMN3
     C                     MOVEL*BLANKS   EXMNT3
     C                     MOVEL*BLANKS   EXNER3
     C*
     C                     Z-ADD0         CREID
     C                     Z-ADD0         CRETIM
     C*
     C                     Z-ADD0         CREDTE
     C*
     C                     Z-ADD0         UPDID
     C                     Z-ADD0         UPDTIM
     C*
     C                     Z-ADD0         UPDDTE
     C*
     C                     MOVEL*BLANK    CRENAM
     C                     MOVEL*BLANK    UPDNAM
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C                     ENDSR
     C*
     O* T A B L E S
     O*=====================================================================
**
         Examination Schedule Batch# cannot be blank !      01
     Examination Schedule Batch# not exist, please check!   02
     You are not authorised to access this school.          03

```

### B.3 SXM636FM.DSPF (135 lines)

```
     A*%%TS  SD  20110302  152511  TEECH       REL-V5R4M0  5722-WDS
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      ROLLUP(88)
     A                                      ROLLDOWN(89)
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20110302  152511  TEECH       REL-V5R4M0  5722-WDS
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      CF03
     A                                      KEEP
     A                                  1  2'SXM636'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'  Print Licencee Exam Schedule Lis-
     A                                      ting  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 25'Cmd 02 = Srch Schedule Batch'
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 20 11COLOR(RED)
     A                                  3  8'Examination Batch#...:'
     A                                      COLOR(WHT)
     A            ES#            8Y 0B  3 31EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                 23 25'Cmd 07 = Confirm Print'
     A                                      COLOR(RED)
     A                                  9  8'Tea Break Start Time1:'
     A                                      COLOR(WHT)
     A                                  4  8'Centre / Date........:'
     A                                      COLOR(WHT)
     A                                  6  8'Examination Code.....:'
     A                                      COLOR(WHT)
     A                                  5  8'Examination Studio...:'
     A                                      COLOR(WHT)
     A                                  8  8'Schedule Start Time..:'
     A                                      COLOR(WHT)
     A                                  8 43'Schedule End Time..:'
     A                                      COLOR(WHT)
     A                                  9 43'Tea Break End Time1:'
     A                                      COLOR(WHT)
     A                                 10  8'Lunch Start Time.....:'
     A                                      COLOR(WHT)
     A                                 10 43'Lunch End Time.....:'
     A                                      COLOR(WHT)
     A                                 11  8'Tea Break Start Time2:'
     A                                      COLOR(WHT)
     A                                 11 43'Tea Break End Time2:'
     A                                      COLOR(WHT)
     A            STRNO          3Y 0O  4 31EDTCDE(Z)
     A            CTRNAM         8A  O  4 35COLOR(BLU)
     A            SCHDTE         8Y 0O  4 44EDTWRD('  /  /    ')
     A                                      COLOR(PNK)
     A            STDNO          3Y 0O  5 31EDTCDE(Z)
     A            EXAM           8A  O  6 31
     A            SSTIME         4Y 0O  8 31EDTWRD('  :  ')
     A            SETIME         4Y 0O  8 64EDTWRD('  :  ')
     A            TB1STM         4Y 0O  9 31EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            TB1ETM         4Y 0O  9 64EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            LBSTM          4Y 0O 10 31EDTWRD('  :  ')
     A            LBETM          4Y 0O 10 64EDTWRD('  :  ')
     A            TB2STM         4Y 0O 11 31EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            TB2ETM         4Y 0O 11 64EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            EXMDSC        40A  O  6 40COLOR(PNK)
     A                                 12  8'Schedule Batch Status:'
     A                                      COLOR(WHT)
     A            SCHSTS         1A  O 12 31COLOR(RED)
     A            STSDSC        35A  O 12 33COLOR(BLU)
     A                                 16  8'Creation By..........:'
     A                                      COLOR(WHT)
     A                                 17  8'Created Date / Time..:'
     A                                      COLOR(WHT)
     A                                 18  8'Updated By...........:'
     A                                      COLOR(WHT)
     A                                 19  8'Updated Date / Time..:'
     A                                      COLOR(WHT)
     A            CREID          5Y 0O 16 31EDTCDE(Z)
     A            CRENAM        40A  O 16 37COLOR(PNK)
     A            CREDTE         8Y 0O 17 31EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            CRETIM         6Y 0O 17 42EDTWRD('  :  :  ')
     A            UPDID          5Y 0O 18 31EDTCDE(Z)
     A            UPDNAM        40A  O 18 37COLOR(PNK)
     A            UPDDTE         8Y 0O 19 31EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            UPDTIM         6Y 0O 19 42EDTWRD('  :  :  ')
     A                                 13  8'Examiner#/Type/Name..:'
     A                                      COLOR(WHT)
     A            EXMN1          5Y 0O 13 40EDTCDE(Z)
     A            EXMN2          5Y 0O 14 40EDTCDE(Z)
     A            EXMN3          5Y 0O 15 40EDTCDE(Z)
     A            EXMNT1         1A  O 13 46COLOR(YLW)
     A            EXMNT2         1A  O 14 46COLOR(YLW)
     A            EXMNT3         1A  O 15 46COLOR(YLW)
     A            EXNER1        30A  O 13 48COLOR(BLU)
     A            EXNER2        30A  O 14 48COLOR(BLU)
     A            EXNER3        30A  O 15 48COLOR(BLU)
     A            EN1            8Y 0O 13 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A            EN2            8Y 0O 14 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A            EN3            8Y 0O 15 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A                                 22 60'Cmd 03 = View Detail'
     A                                      COLOR(WHT)

```

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 437 lines, 109 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SXM636CL | Outbound call | Program access check ('SCH', minimum level 1, 'SXM636'); a non-OK cancel ends the run |
| SXM636 | SXM636CL | Outbound call | Interactive entry program (this module); returns the selected batch and the outcome |
| MENU16 | SXM636CL | Outbound call | Read system option 8228 (job queue name); result not checked |
| SXM637 | SXM636CL | SBMJOB (asynchronous) | Batch print job with the batch number; job name SXM637, queue from the option; result not checked. Program Not found in staging |
| MSGJOBQ | SXM636CL | Outbound call | Job-status display for job 'SXM637'; the MSGJOBFM screen is Not found in staging |
| DATE10 | SXM636 | Outbound call | Screen date with century (SCDATE + 60-char parameter) |
| DAT507 | SXM636 (x4) | Outbound call | Date format conversions (start DMY to YMD; schedule, created and updated dates YMD to DMY) |
| SXM558 | SXM636 | Outbound call | Schedule batch search (Cmd 02). Program Not found in staging |
| SXM542 | SXM636 | Outbound call | Schedule detail view (Cmd 03, display only, option '2'). Program Not found in staging |
| SST508 | SXM636 (x6) | Outbound call | Name assembly for the three examiner slots (satellite or regular path) |

One asynchronous job submission in this module: the SBMJOB of SXM637 (queue
from system option 8228); everything else is a synchronous call in the
user's interactive job.

### D.2 File I/O

| File | Program(s) | Access |
|---|---|---|
| SXM636FM | SXM636 | EXFMT SCRN1 (single record, no subfile) |
| MENUCTL | SXM636 | CHAIN (key 1) at start; miss indicator 99 not tested |
| SXMSDH | SXM636 | CHAIN (batch: Cmd 03 path and GETREC); SETLL + READ (roll-up wrap and step); SETGT + READP (roll-down wrap and step) |
| SFCMST | SXM636 | CHAIN (the schedule school, centre name) in GETREC |
| SGMEXM | SXM636 | CHAIN (the schedule exam number, code and name) in GETREC |
| TBLFLD | SXM636 | CHAIN (TYPCDE: table 'SXSSTS' + status) in GETREC |
| SXMENR | SXM636 | CHAIN x3 (the examiner references) in GETREC |
| SXMTCH | SXM636 | CHAIN x3 (the examiner number, type '0' path) in GETREC |
| STCMST | SXM636 | CHAIN x3 (the examiner number, other-type path) in GETREC |
| SCHUSR | SXM636 | CHAIN x2 (created-by and updated-by user numbers) in GETREC |
| SCHUAL | SXM636 | CHAIN (KEYSTR) -- commented out only, no live access (O1) |

Total outbound operations traced: SXM636CL makes 4 CALLs (SGM580, SXM636,
MENU16, MSGJOBQ) plus 1 SBMJOB (SXM637); SXM636 makes 13 CALLs (DATE10,
DAT507 x4, SXM558, SXM542, SST508 x6). Only the SBMJOB is asynchronous;
all others are synchronous.
