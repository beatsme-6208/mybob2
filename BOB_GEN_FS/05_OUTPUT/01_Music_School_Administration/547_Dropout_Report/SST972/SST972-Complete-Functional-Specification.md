# SST972 -- Dropout Report
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.8 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Dropout Report module (SST972) lets an authorised user select a termination-month
period (from / to month, YYYYMM), a school, a course unit, and up to four dropout
reports, and submit a background print job. The batch driver resolves the user's
school and course sets (as selected, or all authorised when blank), extracts the
matching class set, extracts the student termination (dropout) records for the
period, and prints the selected reports. There is no "as at" month in this module;
the period cap is a 12-month span.

| Property | Value |
|---|---|
| Module Name | Dropout Report |
| Primary Program | SST972 |
| Controller | SST972CL |
| Screen File | SST972FM (SCRN1) |
| Batch Driver | SST973JQ |
| Batch Extraction | SST973 (class set); SST974 (termination records, not staged) |
| Batch Job Name | SST973JQ |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

### 1.1 Source Files Analyzed

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST972CL.CLP | 87 | 01_SOURCE_FILE\SST972_Dropout_Report\SST972CL.CLP |
| SST972.RPG | 514 | 01_SOURCE_FILE\SST972_Dropout_Report\SST972.RPG |
| SST972FM.DSPF | 135 | 01_SOURCE_FILE\SST972_Dropout_Report\SST972FM.DSPF |
| SST973.RPG | 159 | 01_SOURCE_FILE\SST972_Dropout_Report\SST973.RPG |
| SST973JQ.CLP | 113 | 01_SOURCE_FILE\SST972_Dropout_Report\SST973JQ.CLP |

Not staged (referenced by the above): SST974 (termination extraction), SST975,
SST976, SST977, SST978, SST981 (print programs), the printer files they use, and the
work file definitions WRKSCN, WRKSCNL1, WRKSCNL2.

### 1.2 Scope

**In scope:** the selection screen and its validations; the controller's member
allocation and job submission; the batch driver's member creation, extraction calls,
report printing, and cleanup; the class-set derivation rules of SST973 (including
the all-authorised-school and all-authorised-course fallbacks).

**Out of scope:** the report layouts (print programs not staged); the termination
extraction detail (SST974 not staged); maintenance of the underlying master data;
the related modules Enrolment & Dropout By Comm. Month (SST783) and Enrolment &
Dropout By Active Month (SST787).

---

## 2. Program Overview

### 2.1 SST972CL -- CL Controller

OPM CL program, 87 lines staged. Responsibilities:

- No authentication call (no SGM580/GETUSR in the staged source).
- Obtain a work-file member name (MBRGET) and create members in WRKDPT and WRKDLC
  (ADDMBR); override both files to the member.
- CALL SST972 with 11 parameters (multi-school flag, multi-course flag, From/To
  months, four report flags, run-at date, run-at time, cancel code); receive the
  selections back.
- On "CANCEL  " (8-character compare): zero the two members (ZAPMBR), remove
  overrides (DLTOVR *ALL), end.
- On success: look up menu control option 9322 (CHGVAR + MENU16) to obtain the
  print job queue (&RUNQ); convert the months to character form; SBMJOB
  CALL SST973JQ under job name SST973JQ in &RUNQ -- scheduled with SCDDATE/SCDTIME
  when a run-at date was keyed (&XRUNDT non-zero), immediately otherwise; raise a
  job message via MSGJOBQ ('SST973JQ'); remove overrides and end.

### 2.2 SST972 -- Selection Screen RPG

OPM fixed-format RPG, 514 lines staged. Single display file record SCRN1 (24 x 80,
MSGLOC 24, KEEP/BLINK). File specs: SST972FM (CF), TBLSTR (IF K), MENUCTL (IF),
MENUPRF (IF K), SGMCCT (IF K), SGMCCUL1 (IF K), WRKDPT (UF K A), WRKDLC (UF K A).
Responsibilities:

- Resolve the signed-in user profile to an internal user number (MENUPRF); read the
  system control record (MENUCTL) for header/footer; default both From and To
  months to the current month (INIT subroutine).
- Screen title set from constant TTL,1 ('School Dropout Report'); blank-field hints
  from DSC,1 ('(Blank = all)') / DSC,2 ('(Blank = all authorised schools)');
  multi-selection hint from DSC,3 ('Multi-selected').
- Command keys: Cmd01 Return (cancel), Cmd02 Multi School (SST632), Cmd04 Multi
  Course Unit (SST633), Cmd07 Accept Selections.
- Validation chain on Enter (school, course unit, two months, four report boxes,
  optional run-at date/time).
- On success write the selection sets to WRKDLC (schools) and WRKDPT (course units)
  (WRTDTA) and return "ACCEPT".

### 2.3 SST972FM -- Display File

One record format (SCRN1), 135 lines staged: header, school field, course unit
field, termination month From/To, four report checkboxes (lines 12-15), optional
run-at date/time (lines 17-18), one error line (line 21, red), footer, and
command-key help lines (23/24). The DDS record TEXT reads "Event performance
reporting selection screen" -- a label carried over from a sibling module; the
displayed title is the program-set 'School Dropout Report'. See section 14.

### 2.4 SST973 -- Batch Class-Set Extraction RPG

OPM fixed-format RPG, 159 lines staged. Header comment: "Extract records to Work
File WRKDBT -- For print School Dropout Reports" (Janice Tay, 12/04/2017).
Responsibilities (called by the batch driver with the two multi-selection flags):

- Delete any remaining records of the WRKDBT member.
- Resolve the signed-in user to an internal user number (MENUPRF).
- When no school multi-selection was made (flag 'N'): loop the School Master and
  insert into WRKDLC every school for which SGM527 authorises the user.
- When no course unit multi-selection was made (flag 'N'): read the user's course
  authorisation (SCHUCT); for subscription flag 'A' or 'S', loop the Course Base
  (SGMBSE), skipping for 'S' any base present in the user's course table (SCHCPD);
  for each remaining base loop SGMCCTL3 and SGMCCUL2 to insert every course unit
  number into WRKDPT.
- Loop the school set (WRKDLC); per school read the Class Listing (SGMCLSL1 by
  store); each class whose course unit number is in the course set (WRKDPT) is
  written to WRKDBT (store number, class number, class actual start date in the
  WSMCSD field, course unit number in the WITEMN field).
- INTDTL at end.

### 2.5 SST973JQ -- Batch Job Driver

OPM CL program, 113 lines staged. Parameters: &FRYMC, &TOYMC (character months),
&MSTR, &MCRSEU, &REP1..&REP4, &MBR1. Responsibilities:

- Re-resolve the job queue (MENU16 option 9322) although the job already runs in
  it; the result (&RUNQ) is not used further.
- ADDMBR &MBR1 in WRKDBT and WRKSCN; ADDLFMBR &MBR1 in WRKSCNL1 and WRKSCNL2 over
  WRKSCN; OVRDBF WRKDBT/WRKSCN/WRKDLC (SHARE *YES) and WRKDPT.
- Convert the character months to 6 0 packed (MONMSG CPF0818).
- CLRPFM WRKDBT; CALL SST973 PARM(&MSTR &MCRSEU). CLRPFM WRKSCN; CALL SST974
  PARM(&FRYM &TOYM); re-override WRKSCN/WRKSCNL1/WRKSCNL2 with SHARE(*YES). The
  report-based gate around these calls is commented out -- extraction always runs.
- REP1: CALL SST975 PARM(&FRYM &TOYM); OPNQRYF over WRKSCN keyed (SCNBNM)(SCNCSM)
  (SCNUSM)(SCNRSN) OPNID(WRKSCN1); CALL SST976; CLOF.
- REP2: CALL SST977 PARM(&FRYM &TOYM). REP3: CALL SST978 PARM(&FRYM &TOYM).
- REP4: OPNQRYF keyed (SCNRSN)(SCNBNM)(SCNCSM)(SCNUSM) OPNID(WRKSCN2); CALL
  SST981; CLOF.
- No OVRPRTF in the staged driver; printer-file delivery is handled (or not) by the
  print programs themselves -- Unable to determine from source code.
- END: DLTOVR *ALL; ZAPMBR WRKSCNL1, WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, WRKDPT.

---

## 3. Functional Specification

### 3.1 SST972CL -- Member Allocation and Program Launch

1. PGM begins; no authentication step.
2. MBRGET returns a work-file member name (&MBR1).
3. ADDMBR creates &MBR1 in WRKDPT and in WRKDLC; OVRDBF overrides both files to the
   member (lines 38-42).
4. CALL SST972 PARM(&MSTR &MCRSEU &FRYM &TOYM &REP1 &REP2 &REP3 &REP4 &XRUNDT
   &XRUNTM &CANCOD); SST972 returns the selections and a cancel code (lines 44-47).

### 3.2 SST972 -- Mainline Initialisation

1. EXSR INIT (line 54): OPEN/CHAIN MENUCTL (header/footer); CHAIN MENUPRF by the
   signed-in user profile (not found -> internal user number 0); DATE10 gives the
   current date; DAT507 converts DMY->YMD (SYSDAT); WFRYM = SYSDAT / 100 (current
   YYYYMM); WTOYM = WFRYM (lines 477-486).
2. Name-field hints: WTRNAM / WGUDSC blanked, then set to 'Multi-selected' (DSC,3)
   or the blank hints ('(Blank = all authorised schools)' / '(Blank = all)')
   depending on the current selection state (lines 74-93).
3. Screen title set from TTL,1 ('School Dropout Report'); DSPF SCRN1 opens in a
   KEEP/BLINK work-station loop.

### 3.3 SST972 -- SCRN1 Command Key Routing

| Key | Action |
|---|---|
| Cmd01 (Return) | Set cancel code "CANCEL", end (controller path 3.1 cleanup) |
| Cmd02 (Multi School) | CALL SST632; on multi-select return, clear the single school field, show "Multi-selected", write-protect (indicator 22) |
| Cmd04 (Multi Course Unit) | CALL SST633; same pattern for the course unit field (indicator 24) |
| Cmd07 (Accept Selections) | After the full validation chain passes: run the selection write (WRTDTA, line 326), set cancel code "ACCEPT", end |
| Enter | Full validation chain; on failure redisplay with error + highlight |

### 3.4 SST972 -- Enter Validation Chain

Executed in order; first failure aborts to the error line:

1. School (line 99, skipped when indicator 22 is on): EXSR CHKSTR (lines 382-413) --
   CHAIN TBLSTR by the keyed school; not found -> ERR,1 "School selected does not
   exist.", highlight indicator 21; found -> school name resolved (WTRNAM) and
   SGM527 authority check (internal user number + store); not authorised -> ERR,15
   "You are not authorised to access this school.", indicator 21. When the field is
   blank, WTRNAM shows '(Blank = all authorised schools)'.
2. Course Unit (line 100, skipped when indicator 24 is on): EXSR CHKCRU (lines
   417-443) -- CHAIN SGMCCUL1 by the 8-character name; not found -> ERR,2 "Course
   unit selected does not exist.", indicator 23; found -> description resolved
   (WGUDSC) and the course code (SGCNUM) chained to SGMCCT; not found -> ERR,18
   "Course code does not exist for course unit selected.", indicator 23. When the
   field is blank, WGUDSC shows '(Blank = all)'.
3. Termination Month From (lines 102-139): blank -> ERR,9, indicator 25; DAT507
   first-day conversion; SGM525 calendar check -> ERR,10, indicator 25; DAT506 year
   range (its own message), indicator 25.
4. Termination Month To (lines 141-184): blank -> ERR,11, indicator 26; SGM525 ->
   ERR,12; DAT506; To < From -> ERR,13, indicators 25/26.
5. Period span (lines 186-194): WMDIFF = WTOYM - WFRYM; while WMDIFF > 88 subtract
   88 (year rollover normalisation); WMDIFF > 11 -> ERR,14 "Months difference must
   not be greater than 12 months.", indicators 25/26.
6. Report boxes (lines 197-209): WREP1..WREP4 all not 'X' -> ERR,3 "At least one
   report must be selected.", indicators 27/28 set (plus 29/30, which are not
   mapped to any field in the staged display file).
7. Run at Date/Time (lines 216-321, when either is present): date validity (DAT505
   century handling, IDATE, DAT506), not later than today (ERR,6); time pairing
   (ERR,7), time range 00:00:00..23:59:59 and not before now when date is today
   (ERR,8). DSPF indicators 31/32 highlight the fields.

### 3.5 SST972 -- Selection Write (WRTDTA) and Accept

On a fully valid Cmd07 (line 326):

- School set into WRKDLC: the single keyed school is inserted by chain-then-write
  (written when the key is not already present); when a multi-selection was made,
  the WRKDLC member already holds the set chosen in SST632.
- Course unit set into WRKDPT: the single keyed course unit (resolved to its course
  unit number) is inserted the same way; a multi-selection is already in the member.
- Cancel code "ACCEPT" returned; program ends.

### 3.6 SST972CL -- Job Submission Chain (on success)

1. CHGVAR &CTLQS 9322; CALL MENU16 resolves the print job queue name into &RUNQ
   (lines 57-61).
2. CHGVAR converts &FRYM/&TOYM to the 6-character &FRYMC/&TOYMC (lines 64-65).
3. If &XRUNDT = 0: GOTO SCREEN1 -- SBMJOB CALL SST973JQ PARM(&FRYMC &TOYMC &MSTR
   &MCRSEU &REP1 &REP2 &REP3 &REP4 &MBR1) JOB(SST973JQ) JOBQ(&RUNQ) immediately
   (lines 78-81).
4. Otherwise: convert &XRUNDT/&XRUNTM to character &XSCHDT/&XSCHTM and SBMJOB with
   SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (lines 68-73).
5. MSGJOBQ 'SST973JQ' raises the job message on both paths (lines 74, 81).
6. END: DLTOVR *ALL; ENDPGM (line 86-87).

### 3.7 SST973JQ -- Batch Driver Mainline

1. MENU16 option 9322 re-resolves the job queue (lines 37-40); result unused.
2. ADDMBR/ADDLFMBR create &MBR1 in WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2; OVRDBF all
   four plus WRKDLC/WRKDPT (lines 42-49).
3. CHGVAR converts the character months to packed 6 0 with MONMSG CPF0818 (lines
   51-54).
4. The commented gate (lines 57-58, 70) formerly limited extraction to REP1/REP2;
   as staged the extraction runs unconditionally:
   - CLRPFM WRKDBT; CALL SST973 PARM(&MSTR &MCRSEU) (lines 61-62).
   - CLRPFM WRKSCN; CALL SST974 PARM(&FRYM &TOYM); re-override WRKSCN and the two
     logicals with SHARE(*YES) (lines 65-69).
5. If &REP1 = 'X' (lines 74-82): CALL SST975 PARM(&FRYM &TOYM); OPNQRYF FILE((WRKSCN))
   KEYFLD((SCNBNM)(SCNCSM)(SCNUSM)(SCNRSN)) OPNID(WRKSCN1); CALL SST976 PARM(&FRYM
   &TOYM); CLOF.
6. If &REP2 = 'X': CALL SST977 PARM(&FRYM &TOYM) (lines 87-89).
7. If &REP3 = 'X': CALL SST978 PARM(&FRYM &TOYM) (lines 93-95).
8. If &REP4 = 'X' (lines 98-103): OPNQRYF KEYFLD((SCNRSN)(SCNBNM)(SCNCSM)(SCNUSM))
   OPNID(WRKSCN2); CALL SST981 PARM(&FRYM &TOYM); CLOF.
9. END: DLTOVR *ALL; ZAPMBR WRKSCNL1, WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, WRKDPT
   (lines 105-111).

### 3.8 SST973 -- Class-Set Extraction

For the batch run (called with the multi-selection flags):

1. Any remaining WRKDBT records are deleted.
2. The signed-in user is resolved to an internal user number (MENUPRF).
3. School set: if the multi-school flag is 'N', the School Master is looped and
   each school for which SGM527 (internal user + store) returns 'Y' is inserted
   into WRKDLC.
4. Course set: if the multi-course flag is 'N', the user's course authorisation
   (SCHUCT by user + course base) is read; when the subscription flag (SUSBSL) is
   'A' (all) or 'S', the Course Base (SGMBSE) is looped -- for 'S', bases present
   in the user's course table (SCHCPD) are skipped; for each remaining base,
   SGMCCTL3 (by base) and SGMCCUL2 (by course) are looped and every course unit
   number is inserted into WRKDPT.
5. Class set: WRKDLC is looped; for each store the Class Listing (SGMCLSL1) is read;
   each class whose course unit number is found in WRKDPT is written to WRKDBT
   (store number, class number SCLNUM, class actual start date SCLASD into the
   WSMCSD field, course unit number SGUNUM into the WITEMN field).
6. INTDTL ends the program.

The business meaning of the SCHUCT subscription flags ('A'/'S') and of SCHCPD is
Unable to determine from source code (file definitions not staged); the behaviour
described is what the staged code does.

---

## 4. Logical Application Structure

```
SST972CL (CL controller)
 |-- MBRGET             Work-file member name
 |-- ADDMBR             Create WRKDPT / WRKDLC members
 |-- OVRDBF             Override WRKDPT / WRKDLC to the member
 |-- SST972             Selection screen (11 params, returns cancel code)
 |-- [only on success]
 |    |-- MENU16         Resolve print job queue (option 9322)
 |    |-- SBMJOB         Submit SST973JQ as job SST973JQ (optionally scheduled)
 |    |-- MSGJOBQ        Job message 'SST973JQ'
 |-- [on CANCEL]
 |    |-- ZAPMBR WRKDLC / WRKDPT
 |-- END: DLTOVR *ALL

SST973JQ (batch driver, submitted job)
 |-- MENU16             Re-resolve job queue (result unused)
 |-- ADDMBR / ADDLFMBR  Create WRKDBT / WRKSCN / WRKSCNL1 / WRKSCNL2 members
 |-- OVRDBF             Override all six work files to the member
 |-- CLRPFM WRKDBT; CALL SST973 PARM(&MSTR &MCRSEU)
 |-- CLRPFM WRKSCN; CALL SST974 PARM(&FRYM &TOYM)   [Not staged]
 |-- [REP1] CALL SST975; OPNQRYF (SCNBNM SCNCSM SCNUSM SCNRSN); CALL SST976  [Not staged]
 |-- [REP2] CALL SST977 PARM(&FRYM &TOYM)                              [Not staged]
 |-- [REP3] CALL SST978 PARM(&FRYM &TOYM)                              [Not staged]
 |-- [REP4] OPNQRYF (SCNRSN SCNBNM SCNCSM SCNUSM); CALL SST981         [Not staged]
 |-- END: DLTOVR *ALL; ZAPMBR x6

SST972 internals
 |-- SCRN1              Selection screen (single record, KEEP/BLINK)
 |-- Cmd01              Cancel
 |-- Cmd02              Multi school (SST632)
 |-- Cmd04              Multi course unit (SST633)
 |-- Cmd07              Accept -> WRTDTA -> "ACCEPT"
 |-- Enter              Validation chain
 |-- Validation references
 |    |-- TBLSTR        School master (existence + name)
 |    |-- SGM527        School authority (active, unlike SST783)
 |    |-- SGMCCUL1      Course unit lookup (existence + description + unit number)
 |    |-- SGMCCT        Course code (existence for the keyed unit)
 |    |-- SGM525 / DAT506 / DAT507   Month validity / year range / conversion
 |    |-- DATE10        Current date
 |    |-- DAT505 / IDATE             Run-at date validity
 |-- WRTDTA             Write school set (WRKDLC) and course set (WRKDPT)

SST973 internals
 |-- MENUPRF            User profile -> internal user number
 |-- TBLSTR + SGM527    All-authorised-schools set (when no multi-selection)
 |-- SCHUCT / SCHCPD    Course authorisation (subscription flag, base exclusions)
 |-- SGMBSE / SGMCCTL3 / SGMCCUL2   All-authorised course-unit set
 |-- WRKDLC / WRKDPT    Selection (or derived) school / course sets
 |-- SGMCLSL1           Class listing by store -> WRKDBT
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module; SST972CL allocates per-run members (WRKDPT, WRKDLC)
   and opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, termination months, four report checkboxes, optional
   run-at date-time). Every Enter re-runs the full validation chain.
3. Cmd07 (Accept) writes the selection sets to WRKDLC/WRKDPT and returns success;
   the controller resolves the job queue (menu option 9322) and submits SST973JQ
   under job name SST973JQ (immediately or scheduled).
4. In batch, the driver resolves the school/course sets (as selected, or all
   authorised), extracts the class set (SST973), extracts the termination records
   for the period (SST974, not staged), prints the selected reports, and cleans up
   all members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Dropout Report] --> B[SST972CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST972]
    B --> C[SST972: resolve user number, default From and To to current month, open SCRN1]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists and authorised, course unit valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid, ordered, span within 12 months?}
    J -- no --> I
    J -- yes --> K{At least one report marked X?}
    K -- no --> I
    K -- yes --> L{Run at date/time valid, not in future?}
    L -- no --> I
    L -- yes --> M[Write selections to WRKDLC and WRKDPT, return ACCEPT]
    M --> N[Controller: look up job queue via MENU16 option 9322]
    N --> O{Run at date entered?}
    O -- yes --> P[SBMJOB SST973JQ scheduled at given date/time]
    O -- no --> Q[SBMJOB SST973JQ immediately, job name SST973JQ]
    P --> R[SST973JQ: create batch members, call SST973 to build school/course/class sets]
    Q --> R
    R --> S[SST974: extract termination records for From..To into WRKSCN]
    S --> T{Report 1 selected?}
    T -- yes --> U[SST975 detail, then OPNQRYF sort by base, course, unit, reason, SST976 summary]
    T -- no --> V{Report 2 selected?}
    U --> V
    V -- yes --> W[Print SST977 by teacher, course unit, school, comm month, class]
    V -- no --> X{Report 3 selected?}
    W --> X
    X -- yes --> Y[Print SST978 by teacher with page break per teacher]
    X -- no --> Z{Report 4 selected?}
    Y --> Z
    Z -- yes --> AA[OPNQRYF sort by reason, base, course, unit; print SST981]
    Z -- no --> AB[Cleanup: remove overrides, zero all six work members]
    AA --> AB
```

---

## 6. Decision Logic

### 6.1 Single vs Multi Selection

Each of school and course unit has two modes: a single keyed value (validated and
used directly) or a multi-selection via SST632/SST633 (field cleared, shown as
"Multi-selected", write-protected; the set lives in the per-run work files). The
multi-selection flags (MTRNUM/MCRSEU) gate the screen validation (indicators 22/24)
and are passed to the batch driver to decide whether the derived all-authorised set
is built.

### 6.2 All-Authorised vs Keyed Selection

When no school is keyed (and no multi-selection made), the batch loops the School
Master and includes every school for which SGM527 authorises the signed-in user.
When no course unit is keyed, the batch derives the course set from the user's
SCHUCT record (subscription flag 'A' or 'S'), SGMBSE, SGMCCTL3, and SGMCCUL2, with
SCHCPD base exclusions for 'S' users. Unlike the sibling module SST783, these
authorisation checks are ACTIVE in this module (not commented out).

### 6.3 Month Span Decision

Two months interact: To > From, and the normalised difference (To - From, minus 88
when the raw difference exceeds 88) must not be greater than 11. The enforced
maximum period is 12 months inclusive. There is no As At month in this module.

### 6.4 Report Mix

Four report checkboxes are independent: any non-empty combination can be run. The
print calls are each guarded by their own flag; the report 1 summary (SST976) and
report 4 (SST981) additionally use OPNQRYF sorted views over WRKSCN. The
class/termination extractions are NOT gated by the report flags (the former gate is
commented out), so they run for any combination, including report 3 or 4 alone.

### 6.5 Immediate vs Scheduled Submission

The presence of a Run at Date (with its time) switches SBMJOB from immediate to
SCDDATE/SCDTIME-scheduled. Both paths use the same job name (SST973JQ) and queue.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Screen open | SCRN1 displayed, both months defaulted to current | Program start | Any user action |
| Multi-school mode | School field write-protected, set in work file | SST632 returns multi-select | Return to menu |
| Multi-course mode | Course unit field write-protected, set in work file | SST633 returns multi-select | Return to menu |
| Validation failure | Error line set, field highlighted | Any failed Enter check | Next user action |
| Selection written | WRKDLC/WRKDPT populated, success code returned | Valid Cmd07 | Controller submission |
| Cancelled | Cancel code "CANCEL  ", no job | Cmd01 | Controller cleanup |
| Job running (batch) | SST973JQ executing the batch driver | SBMJOB | Job completion + cleanup |

---

## 8. Business Rules

The full Business Rules content of the companion document
(SST972-Business-Rules-Wiki.md, section "4. Business Rules") is embedded below.
Rules are numbered BR-001 through BR-021; each carries its Source evidence line.
## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST972CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program resolves the signed-in user profile to an internal user number
(MENUPRF) used for the school and course authorization checks, and reads the system
control record (MENUCTL) for the screen header/footer.

Source: SST972CL.CLP (no RTVUSRPRF/SGM580/GETUSR statements); SST972.RPG lines 46-52
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a member name (MBRGET) and
creates members in the work files WRKDPT and WRKDLC, then overrides both files to that
member. The same member name is passed to the batch driver, which additionally creates
members in WRKDBT and WRKSCN plus two logical members over WRKSCN (WRKSCNL1,
WRKSCNL2). On cancel (Cmd01 path), the controller zeroes the WRKDLC/WRKDPT members;
on any exit, all file overrides are removed. The batch driver zeroes all six of its
members at the end.

Source: SST972CL.CLP lines 38-42, 84-87; SST973JQ.CLP lines 42-49, 105-111.

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens the school multi-selection program SST632; Cmd04
(Multi Course Unit) opens the course unit multi-selection program SST633. When either
returns "multi-selected" (flag 'Y'), the single-value field is cleared (school number
zeroed, name blanked) and shown as write-protected with the "Multi-selected" label
(DSC,3); the selections are held by those programs in the per-run work files. If the
user returns without a multi-selection, the screen keeps a single school number /
single course unit name (or blank = all). The multi-select flags (MTRNUM/MCRSEU) are
returned to the controller and passed on to the batch driver.

Source: SST972.RPG lines 68-97 (Cmd02/Cmd04 handlers; MTRNUM/MCRSEU set to 'Y' or
'N'; SETON 22/24 write-protect); SST972CL.CLP lines 44-47, 70-80.

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is entered (not multi-selected), it must exist
in the School Master (TBLSTR); the school name is then displayed. If it does not
exist, "School selected does not exist." is shown and the field is highlighted.
When it exists, the user must also be authorised for the school: the school
authorization check SGM527 (internal user number + store number) returns 'Y' (OK) or
'N' (not authorised); a rejection shows "You are not authorised to access this
school." and highlights the field. When no school is keyed, the label reads "(Blank
= all authorised schools)" and the batch job includes every school the user is
authorised for.

Source: SST972.RPG subroutine CHKSTR lines 382-413 (WTRNUM CHAIN TBLSTR; not found ->
ERR,1, indicator 21; found -> name + CALL SGM527, OUTCDA 'Y' -> OK, else ERR,15);
DSC texts lines 493-495.

### BR-005: Single Course Unit Entered Must Exist and Have a Course Code

**Rule:** When a single course unit is entered (not multi-selected), it must exist in
the course unit lookup (SGMCCUL1 keyed by the 8-character course unit name); the
description is then displayed. If it does not exist, "Course unit selected does not
exist." is shown. When it exists, its course code (SGCNUM) must also exist in the
Course Code master (SGMCCT); otherwise "Course code does not exist for course unit
selected." is shown and the field is highlighted. When blank, the label reads
"(Blank = all)" and the batch job derives the course set from the user's course
authorisation.

Source: SST972.RPG subroutine CHKCRU lines 417-443 (WGUSNM CHAIN SGMCCUL1; not found
-> ERR,2, indicator 23; found -> WGUDSC = SGUDSC, SGCNUM CHAIN SGMCCT; not found ->
ERR,18).

### BR-006: Termination Month From Is Mandatory and Validated

**Rule:** The Termination Month From field (YYYYMM) must not be blank. Its first day
is converted to a full date and validated as a real calendar month (SGM525: "Month
From must be in YYYYMM format.") and as a year inside the allowed range (DAT506: its
own message). Failures highlight the From field.

Source: SST972.RPG lines 102-139 (WFRYM IFEQ *ZERO -> ERR,9; DAT507 YMD->DMY; SGM525
-> ERR,10; DAT506 -> indicator 25).

### BR-007: Termination Month To Is Mandatory, Validated, and Must Be Greater Than From

**Rule:** The Termination Month To field (YYYYMM) must not be blank, must be a valid
calendar month in the allowed year range (same utilities as From), and must be
greater than the From month ("Month To must be greater than Month From.").

Source: SST972.RPG lines 141-184 (WTOYM IFEQ *ZERO -> ERR,11; SGM525 -> ERR,12;
DAT506; WTOYM IFLT WFRYM -> ERR,13).

### BR-008: The Period Spans at Most 12 Months

**Rule:** The difference between the To and From months (normalised for year rollover
by subtracting 88 whenever the raw difference exceeds 88) must not be greater than
11; otherwise "Months difference must not be greater than 12 months." is shown. The
largest valid period is therefore 12 months inclusive (for example, January to
December of the same year, difference 11).

Source: SST972.RPG lines 186-194 (WMDIFF = WTOYM - WFRYM; DOWGT 88: WMDIFF = WMDIFF -
88; WMDIFF IFGT 11 -> ERR,14, indicators 25/26).

### BR-009: Both Months Default to the Current Month

**Rule:** At initialisation, both the From and To termination months are set to the
current month (the system date converted to YYYYMM).

Source: SST972.RPG subroutine INIT lines 477-486 (DATE10 -> SCDATE; DAT507 DMY->YMD
-> SYSDAT; WFRYM = SYSDAT / 100; WTOYM = WFRYM).

### BR-010: At Least One Report Must Be Selected and 'X' Is the Valid Mark

**Rule:** Report checkboxes 1-4 each accept only 'X' (selected) or blank. At least
one must be 'X'; otherwise "At least one report must be selected." is shown and the
report boxes are highlighted (indicators 27/28; indicators 29/30 are also set but are
not mapped to any field in the staged display file -- see section 11). The declared
message "Please use 'X' only" (ERR,4) is not placed on the error line in the staged
source.

Source: SST972.RPG lines 197-209 (WREP1..WREP4 all ANDNE 'X' -> SETON 2728, SETON
2930, ERROR = ERR,3); ERR array lines 499-500.

### BR-011: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** The Run at Date (DD/MM/YYYY, 8-digit) and Run at Time (HH:MM:SS, 6-digit)
are both optional but must be given together. When given: the date must be a valid
system date (DAT505 century handling, IDATE format check, DAT506 year-range check)
and must not be later than the current system date; the time must be non-zero, within
00:00:00..23:59:59, with minutes and seconds not above 59; and if the date is today,
the time must not be earlier than the current system time.

Source: SST972.RPG lines 216-321 (run date/time validation block, tag SKIP,
indicators 31/32).

### BR-012: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** When all validations pass and the user presses Cmd07 (Accept Selections),
the program writes the selection set to the work files and returns "ACCEPT" to the
controller. School set: the single keyed school is inserted into WRKDLC (chain
update -- written when the key is not already present). Course set: the single keyed
course unit (resolved to its course unit number) is inserted into WRKDPT the same
way. When a multi-selection was made, the corresponding work file already holds the
set chosen in SST632/SST633. The controller then proceeds only on "ACCEPT".

Source: SST972.RPG lines 324-329 (KG -> EXSR WRTDTA, CANCOD 'ACCEPT', GOTO END) and
WRTDTA lines 338-378 (WSTORE CHAIN WRKDLC / WRITER; SGUNUM CHAIN WRKDPT / WRITER);
SST972CL.CLP line 49 (IF &CANCOD = 'CANCEL' THEN GOTO END1).

### BR-013: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Pressing Cmd01 (Return) at any time sets the cancel code "CANCEL" and
returns to the controller, which zeroes the WRKDLC and WRKDPT members allocated for
the run, removes all file overrides, and ends without submitting any job.

Source: SST972.RPG lines 62-65 (KA -> CANCOD 'CANCEL', GOTO END); SST972CL.CLP lines
49-51, 84-87 (END1: ZAPMBR x2; END: DLTOVR *ALL).

### BR-014: The Batch Job Runs in a Named Job Queue from Menu Option 9322

**Rule:** The controller looks up menu control option 9322 (via MENU16) to obtain the
print job queue name, then submits SBMJOB CALL SST973JQ under job name SST973JQ. When
a Run at Date/Time was entered, the job is scheduled with that date/time
(SCDDATE/SCDTIME); otherwise it is submitted immediately. A message is raised for the
job via MSGJOBQ with the job name 'SST973JQ'.

Source: SST972CL.CLP lines 57-61 (CTLQS 9322, MENU16), 67-76 (schedule branch),
78-82 (SCREEN1 immediate branch), 74/81 (MSGJOBQ).

### BR-015: The Batch Driver Extracts the Class Set (SST973)

**Rule:** In batch, SST973JQ creates the per-run members (WRKDBT, WRKSCN, plus the
logical members WRKSCNL1/WRKSCNL2 over WRKSCN) and overrides them. It then clears
WRKDBT and calls SST973, which:
- deletes any remaining WRKDBT records;
- resolves the signed-in user to an internal user number (MENUPRF);
- when no single/multi school selection was made (MTRNUM = 'N'), loops the School
  Master and inserts into WRKDLC every school for which SGM527 authorises the user;
- when no single/multi course unit selection was made (MCRSEU = 'N'), reads the
  user's course authorisation record (SCHUCT keyed by user + course base): if its
  subscription flag (SUSBSL) is 'A' (all) or 'S', loops the Course Base table
  (SGMBSE); for flag 'S' a base that appears in the user's course table (SCHCPD) is
  skipped; for each remaining base, loops the course control table (SGMCCTL3 by base)
  and the course unit lookup (SGMCCUL2 by course number) and inserts every course
  unit number into WRKDPT;
- loops the school set (WRKDLC) and, for each school, reads the class listing
  (SGMCLSL1 keyed by store); each class whose course unit number is found in the
  course set (WRKDPT) is written to WRKDBT with the store number, class number, the
  class actual start date (stored in the WSMCSD field), and the course unit number
  (stored in the WITEMN field).

The exact business meaning of the SCHUCT subscription flags ('A'/'S') and of SCHCPD
is Unable to determine from source code (file definitions not staged); the behaviour
described is what the staged code does.

Source: SST973JQ.CLP lines 42-49, 61-62; SST973.RPG lines 45-50 (delete), 54-56
(user), 62-80 (all-authorised-schools loop), 86-124 (course set derivation),
126-144 (class extraction), 151-158 (INTDTL).

### BR-016: Termination Records Are Extracted by the Period (SST974, not staged)

**Rule:** After the class extraction, the driver clears WRKSCN and calls SST974 with
the From and To months to extract the student termination (dropout) records into
WRKSCN. The extraction detail (which movement records qualify as a termination, and
how they relate to the WRKDBT class set) is Unable to determine from source code
(SST974 not staged). The record fields proven by the report sort keys are: course
base number (SCNBNM), course name (SCNCSM), course unit name (SCNUSM), and exit
reason (SCNRSN).

Source: SST973JQ.CLP lines 64-69 (CLRPFM WRKSCN; CALL SST974 PARM(&FRYM &TOYM));
OPNQRYF key fields lines 78-79, 99-100.

### BR-017: Report 1 Prints Dropout Detail and Summary by Course Unit

**Rule:** When report 1 is selected, the batch driver first runs print program SST975
(dropout report by course unit, commencement month, school), then creates a sorted
view of the termination work file ordered by course base number, course name, course
unit name, and exit reason, and runs print program SST976 (dropout summary by course
unit). The exact layouts are Unable to determine from source code (not staged).

Source: SST973JQ.CLP lines 74-82 (REP1 block: CALL SST975; OPNQRYF KEYFLD(SCNBNM)
(SCNCSM)(SCNUSM)(SCNRSN); CALL SST976).

### BR-018: Reports 2 and 3 Print Dropout by Teacher

**Rule:** When report 2 is selected, print program SST977 produces the dropout report
by teacher number, course unit, school, commencement month, and class number. When
report 3 is selected, print program SST978 produces the same family of report with a
page break per teacher. Layouts: Unable to determine from source code (not staged).

Source: SST973JQ.CLP lines 87-89 (REP2: CALL SST977) and 93-95 (REP3: CALL SST978).

### BR-019: Report 4 Prints Dropout by Reason Code

**Rule:** When report 4 is selected (report added by the 200717 change, 20/7/2017),
the driver creates a sorted view of the termination work file ordered by exit reason,
course base number, course name, and course unit name, and runs print program SST981.
Layout: Unable to determine from source code (not staged).

Source: SST973JQ.CLP lines 97-103 (REP4 block: OPNQRYF KEYFLD(SCNRSN)(SCNBNM)(SCNCSM)
(SCNUSM); CALL SST981); change header SST972.RPG line 9 and SST972CL.CLP line 8.

### BR-020: Class and Termination Extraction Runs Regardless of Report Mix

**Rule:** In the staged driver, the extraction calls (SST973 and SST974) are NOT
gated by the report checkboxes: a commented-out block shows they were once wrapped in
"IF (REP1 = 'X') OR (REP2 = 'X')". As staged, both extractions run for any report
selection, including a report 3 or 4 only run.

Source: SST973JQ.CLP lines 57-58 and 70 (commented-out IF/ENDDO) vs lines 61-66
(active unconditional extraction calls).

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch driver, all file overrides are removed and the
members in WRKSCNL1, WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, and WRKDPT are zeroed
(ZAPMBR).

Source: SST973JQ.CLP lines 105-111 (END: DLTOVR *ALL; ZAPMBR x6).

---


---

## 9. User Stories

The full content of the companion document (SST972-User-Stories.md) is embedded below.


**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Dropout Report
module (SST972CL/SST972/SST973/SST973JQ) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Dropout Report |
| Primary Program | SST972 |
| Controller | SST972CL |
| Screen File | SST972FM (SCRN1) |
| Batch Driver | SST973JQ (job name SST973JQ) |
| Batch Extraction | SST973 (class set); SST974 (termination records, not staged) |
| Menu | Music School Administration (exact option number not confirmed from source) |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## Table of Contents

1. [Roles](#1-roles)
2. [Theme A -- Making the Selection](#2-theme-a--making-the-selection)
3. [Theme B -- Validation and Errors](#3-theme-b--validation-and-errors)
4. [Theme C -- Job Submission](#4-theme-c--job-submission)
5. [Theme D -- Report Production (Batch)](#5-theme-d--report-production-batch)
6. [Theme E -- Cancellation and Cleanup](#6-theme-e--cancellation-and-cleanup)
7. [Out of Scope](#7-out-of-scope)

---

## 1. Roles

| Role | Description |
|---|---|
| Reporter | An authorised staff user who runs student termination (dropout) reports for management review |
| System (batch) | The unattended batch job that extracts termination records and prints the selected reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the termination period, school, course unit, and reports

**As a** Reporter
**I want to** choose the termination-month period (From and To, YYYYMM), a school, a
course unit, and which of the four dropout reports to produce
**so that** the batch job produces exactly the dropout view I need.

**Acceptance criteria:**

1. When I open the screen, both the Termination Month From and Termination Month To
   fields are pre-filled with the current month.
2. I may leave the School field blank; the label then shows that blank means all
   authorised schools will be used.
3. I may leave the Course Unit field blank; the label then shows that blank means all
   authorised course units will be used.
4. I can mark any combination of the four report boxes with 'X':
   1. Dropout By Course Unit (+ Summary By Unit, Reason)
   2. Dropout By Teacher #, Course Unit
   3. Dropout By Teacher # (Page break by Teacher #)
   4. Dropout By Reason Code
5. Every change I make re-validates the screen and displays the resolved school name
   and course unit description next to the fields I have keyed.
6. I cannot proceed until at least one report is marked and all entered values are
   valid.

### US-002: Multi-select schools and course units

**As a** Reporter
**I want to** pick several schools (Cmd02) and several course units (Cmd04) in one
go
**so that** one report run covers a group of schools or course units instead of one
at a time.

**Acceptance criteria:**

1. Cmd02 opens a school multi-selection screen; after I confirm a set of schools, the
   single school field is cleared, shown as protected, and labelled "Multi-selected".
2. Cmd04 opens a course unit multi-selection screen with the same single-field
   behaviour.
3. I can change my mind and clear the multi-selection, then key a single value
   instead.
4. The multi-selection flags are carried through to the batch job, so the batch uses
   the same school and course sets I chose.

---

## 3. Theme B -- Validation and Errors

### US-003: See clear errors when my selections are invalid

**As a** Reporter
**I want to** see a specific error message and a highlighted field whenever I enter
something invalid
**so that** I can correct my input without guessing what was wrong.

**Acceptance criteria:**

1. A single school that does not exist shows "School selected does not exist." with
   the school field highlighted.
2. A single school I am not authorised for shows "You are not authorised to access
   this school." with the field highlighted.
3. A single course unit that does not exist shows "Course unit selected does not
   exist."; a valid course unit whose course code is missing shows "Course code does
   not exist for course unit selected."
4. Blank From/To months, malformed months (not YYYYMM), or out-of-range years show
   the corresponding "Month From/To ..." message with the field highlighted.
5. If the To month is not after the From month, "Month To must be greater than Month
   From." is shown.
6. If the period would span more than 12 months, "Months difference must not be
   greater than 12 months." is shown.
7. If no report box is marked 'X', "At least one report must be selected." is shown.
8. An invalid Run at Date or Time (or a future date, or a time before now for today)
   is rejected with the matching "Invalid Run at Date/Time" message.
9. Errors are shown on the red error line at the bottom of the screen; the screen
   remains open so I can correct and re-enter.

---

## 4. Theme C -- Job Submission

### US-004: Submit the report job immediately or schedule it

**As a** Reporter
**I want to** accept my selections (Cmd07) and, optionally, give a Run at Date and
Time
**so that** the report is produced right away or at a scheduled moment without me
staying at the screen.

**Acceptance criteria:**

1. When I press Cmd07 with valid selections, my school and course selections are
   saved for the run and the screen returns the success response.
2. If I did not enter a Run at Date/Time, the report job is submitted to the
   configured print job queue immediately under the job name SST973JQ.
3. If I entered a Run at Date and Time, the job is scheduled to start at that
   date/time in the same queue.
4. A message about the submitted job is raised so I can confirm the submission.
5. The print job queue is the one configured for this menu option (control option
   9322); I do not name it on the screen.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the four dropout reports in the print queue

**As a** Reporter
**I want** the background job to extract the termination records for my period and
print each report I selected
**so that** I can review dropout detail by course unit and by teacher, plus a reason
code summary.

**Acceptance criteria:**

1. The batch run first resolves my school set (as selected, or all schools I am
   authorised for) and my course set (as selected, or all authorised course units
   derived from my course authorisation).
2. For those schools, the batch collects the matching classes and extracts the
   student termination (dropout) records whose termination month falls within my
   From..To period.
3. Report 1, when selected, produces the dropout report by course unit and a
   summary by course unit and exit reason, sorted by course base, course, unit, and
   reason.
4. Report 2, when selected, produces the dropout report by teacher number, course
   unit, school, commencement month, and class.
5. Report 3, when selected, produces the teacher dropout report with a page break per
   teacher.
6. Report 4, when selected, produces the dropout report by reason code, sorted by
   reason, course base, course, and unit.
7. All selected reports are printed from the batch job to the configured print
   output.

### US-006: Know that only my authorised data is processed

**As a** Reporter
**I want** the batch run to be limited to the schools and course units I am
authorised for
**so that** I cannot obtain dropout data outside my scope.

**Acceptance criteria:**

1. When no school was selected, the batch includes only schools for which my user
   profile passes the school authority check.
2. When no course unit was selected, the batch includes only course units derived
   from my course authorisation record.
3. The batch never reads or prints data outside those derived sets.

---

## 6. Theme E -- Cancellation and Cleanup

### US-007: Cancel my selection without side effects

**As a** Reporter
**I want to** press Cmd01 (Return) at any point before accepting
**so that** nothing is submitted and no leftover data remains for the next user.

**Acceptance criteria:**

1. Cmd01 returns me to the menu without submitting any job.
2. The work-file members allocated for my run are cleared, so a later user's run
   starts from a clean state.
3. No report is printed for a cancelled run.

### US-008: Batch run leaves no residue

**As a** Reporter
**I want** the batch job to clean up its temporary data when it finishes
**so that** the work files do not accumulate run data.

**Acceptance criteria:**

1. When the batch driver completes (after printing the selected reports), all of its
   temporary members are zeroed and its file overrides are removed.
2. A failed or early-ended run still reaches the cleanup section.

---

## 7. Out of Scope

- Maintenance of the termination reason codes or the movement transactions that
  produce them (handled by the enrolment/termination transaction modules).
- Definition of the report column layouts (print programs SST975-SST981 are not
  staged in this documentation set).
- Management of print job queues (system administration).
- Authorisation model changes (menu access, school and course authorisation tables).

---

*End of SST972 User Stories (Business View v2.0)*
*Business behaviour traced to local staged source: SST972CL.CLP, SST972.RPG, SST972FM.DSPF, SST973.RPG, SST973JQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 9A. Embedded ERD (Business View)

The full content of the companion document (SST972-ERD.md) is embedded below.


> **Module:** Dropout Report (SST972CL / SST972 / SST973 / SST973JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCT, SGMCCUL1, MENUPRF, MENUCTL, SCHUCT, SCHCPD, SGMBSE, SGMCCTL3, SGMCCUL2, SGMCLSL1, WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Eleven reference/authorisation files and six per-run work files are accessed by the
SST972 module. There is no single central movement file in this module: the batch
first builds a **Class Extraction** set (WRKDBT) from the **Class Listing**
(SGMCLSL1), filtered by the user's school and course sets, and then the termination
records for the period (WRKSCN, populated by SST974 which is not staged) carry the
dropout detail to the print programs. The **School Selection** (WRKDLC) and **Course
Selection** (WRKDPT) work files carry the selection -- or the all-authorised derived
set -- between the screen program, the batch extraction, and the print chain.
Authorisation entities (**User Profile Preference**, **User Course
Authorisation**, **User Course Table**) scope both what the screen validates and
what the batch may include when no school/course was keyed.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in batch to build the all-authorised-schools set |
| Course Code | SGMCCT | Read | Keyed course unit's course code must exist here |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; resolve description and course unit number |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| User Course Authorisation | SCHUCT | Read (batch) | Per-user course subscription flag ('A'/'S') driving all-course derivation |
| User Course Table | SCHCPD | Read (batch) | Course base exclusions for flag 'S' users |
| Course Base | SGMBSE | Read (batch) | Register of course bases; looped when no course unit selected |
| Course Control | SGMCCTL3 | Read (batch) | Enumerate courses of an included course base |
| Course Unit Listing | SGMCCUL2 | Read (batch) | Enumerate course units of a course |
| Class Listing | SGMCLSL1 | Read (batch) | Classes per school; source of the class set |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or derived) schools for the batch run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or derived) course units for the batch run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set (store, class number, class actual start date, course unit number) |
| Termination Record | WRKSCN | Read-write (per-run member) | Dropout records for the period (from SST974) |
| Termination View | WRKSCNL1 / WRKSCNL2 | Read (per-run member, logical) | Sorted views of WRKSCN consumed by the print programs |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_LISTING : "hosts classes"
    COURSE_UNIT_LOOKUP ||--o{ COURSE_UNIT_LISTING : "name and number views"
    COURSE_CODE ||--o{ COURSE_UNIT_LOOKUP : "codes the unit"
    COURSE_BASE ||--o{ COURSE_CONTROL : "contains courses"
    COURSE_CONTROL ||--o{ COURSE_UNIT_LISTING : "enumerates units"
    COURSE_UNIT_LISTING ||--o{ CLASS_LISTING : "offered in classes"
    CLASS_LISTING ||--o{ CLASS_EXTRACTION : "extracted into"
    USER_PROFILE_PREFERENCE ||--|| USER_COURSE_AUTHORIZATION : "authorises courses"
    USER_COURSE_AUTHORIZATION }o--o{ COURSE_BASE : "subscribes to"
    USER_COURSE_AUTHORIZATION }o--o{ USER_COURSE_TABLE : "excludes bases"
    CLASS_EXTRACTION ||--o{ TERMINATION_RECORD : "dropout detail for"
    TERMINATION_RECORD ||--o{ TERMINATION_VIEW : "viewed sorted as"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_LISTING : "references"
```

Attribute details are in the Entity Definitions below; only attributes proven by
usage in the staged source are shown.

---

## 3. Entity Definitions

### SCHOOL_MASTER (physical file TBLSTR)

**Business Purpose:** Register of schools/stores.

**Attributes proven by staged usage:** STRNUM (school/store number, key), STRNAM
(school name, displayed on screen). Staged definition: TBLSTR.pf.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes; the keyed course unit's course code
must exist here.

**Attributes proven by staged usage:** SGCNUM (course code, key); SGBNUM (base
number), SGBSBS (sub-base), SGBCAT (category), SGCSNM (course name) appear as
sorting/display dimensions of the termination records. Staged definition: SGMCCT.pf.

### COURSE_UNIT_LOOKUP (physical file SGMCCUL1)

**Business Purpose:** Lookup keyed by the 8-character course unit name; used for
keyed-value validation (description and course unit number).

**Attributes proven by staged usage:** 8-character course unit name (key), SGUDSC
(description displayed on screen), SGCNUM (course code, checked in SGMCCT), SGUNUM
(course unit number written to the course selection). Staged definition:
SGMCCUL1.lf.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used for the school and course authorisation checks.

**Attributes proven by staged usage:** user profile (key), internal user number.
Staged definition: MENUPRF.pf.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Staged
definition: MENUCTL.pf.

### USER_COURSE_AUTHORIZATION (physical file SCHUCT)

**Business Purpose:** Per-user course authorisation record keyed by user and course
base; its subscription flag (SUSBSL, 'A' or 'S' in the staged logic) decides whether
the all-course-unit derivation runs and how. Business meaning of the flags: Unable
to determine from source code (file definition not staged).

### USER_COURSE_TABLE (physical file SCHCPD)

**Business Purpose:** Per-user course base table; for subscription flag 'S' users, a
course base present here is excluded from the derived course set. Definition not
staged; exact contents Unable to determine from source code.

### COURSE_BASE (physical file SGMBSE)

**Business Purpose:** Register of course bases; looped in batch when no course unit
selection was made. Staged definition: SGMBSE.pf.

### COURSE_CONTROL (physical file SGMCCTL3)

**Business Purpose:** Course control table keyed by course base number; looped in
batch to enumerate the courses of each included base. Definition not staged.

### COURSE_UNIT_LISTING (physical file SGMCCUL2)

**Business Purpose:** Course unit lookup keyed by course number; looped in batch to
enumerate the course units of each course and write them to the course selection.
Staged definition: SGMCCUL2.lf.

### CLASS_LISTING (physical file SGMCLSL1)

**Business Purpose:** Class listing keyed by store number; read per school in batch
to build the class set.

**Attributes proven by staged usage:** store number (key), SCLNUM (class number,
written to WRKDBT), SCLASD (class actual start date, written to the WSMCSD field of
WRKDBT), SGUNUM (course unit number, written to the WITEMN field of WRKDBT and used
to test membership of the course set). Staged definition: SGMCLSL1.lf (base file
SGMCLS is staged separately; SGMCLSL1 is the listing view used here).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run temporary member holding the selected schools -- the
single keyed school, the multi-selected set, or (in batch) the all-authorised set
inserted by SST973. Staged definition: WRKDLC.pf.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run temporary member holding the selected course unit
numbers -- the single keyed unit, the multi-selected set, or (in batch) the
derived all-authorised set. Staged definition: WRKDPT.pf.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run temporary member holding the extracted class set.
Record fields written by SST973: store number, class number (SCLNUM), class actual
start date (WSMCSD field), course unit number (WITEMN field). The staged WRKDBT
definition carries the header text "School Debtor Trx File" -- a shared
multi-member work file reused across modules; the layout for this use is what SST973
writes. Staged definition: WRKDBT.pf (shared).

### TERMINATION_RECORD (physical file WRKSCN)

**Business Purpose:** Per-run temporary member holding the student termination
(dropout) records for the From..To period, populated by SST974 (not staged).

**Attributes proven by usage (report sort keys):** SCNBNM (course base number),
SCNCSM (course name), SCNUSM (course unit name), SCNRSN (exit reason). Full layout:
Unable to determine from source code (definition not staged and populating program
not staged).

### TERMINATION_VIEW (physical files WRKSCNL1 / WRKSCNL2)

**Business Purpose:** Logical files over WRKSCN providing the sorted views consumed
by the print programs. Sorted orders proven by the driver's query keys: report 1
summary -- course base number, course name, course unit name, exit reason; report 4
-- exit reason, course base number, course name, course unit name. Definitions not
staged.

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Basis in Source |
|---|---|---|
| School Master -- Class Listing | One school hosts many classes | SGMCLSL1 keyed by store number, read per school in SST973 |
| Course Unit Lookup -- Course Unit Listing | Name and number views of the unit register | SGMCCUL1 keyed by unit name; SGMCCUL2 keyed by course number |
| Course Code -- Course Unit Lookup | One course code codes many units | Keyed unit's SGCNUM chained to SGMCCT in screen validation |
| Course Base -- Course Control | One base contains many courses | SGMCCTL3 read by course base in SST973 |
| Course Control -- Course Unit Listing | One course enumerates many units | SGMCCUL2 looped by course number in SST973 |
| Course Unit Listing -- Class Listing | One unit offered in many classes | Class row's SGUNUM tested against the course set in SST973 |
| Class Listing -- Class Extraction | Extracted classes are a per-run subset | SST973 writes matching class rows to WRKDBT |
| Class Extraction -- Termination Record | One extracted class contributes dropout detail | SST974 (not staged) populates WRKSCN for the class set; linkage details Unable to determine from source code |
| Termination Record -- Termination View | View is a sorted read of the same member | WRKSCNL1/WRKSCNL2 are logicals over WRKSCN; OPNQRYF sorts per report |
| User Profile Preference -- User Course Authorisation | One internal user has course authorisation rows | SCHUCT keyed by user + course base, read in SST973 |
| User Course Authorisation -- Course Base / User Course Table | Subscription flag scopes bases and exclusions | SUSBSL 'A'/'S' logic in SST973; business meaning Unable to determine from source code |
| School Selection / Course Selection -- Masters | Temporary selections reference master data | WRKDLC/WRKDPT populated from TBLSTR / SGMCCUL1 (screen) or TBLSTR / SGMBSE-SGMCCTL3-SGMCCUL2 (batch) |

Cardinalities beyond what the staged code demonstrates (for example whether a class
can change course unit during its life) are Unable to determine from source code.

---

## 5. Key Design Notes

1. **Per-run member architecture.** Every work file (WRKDLC, WRKDPT, WRKDBT,
   WRKSCN, WRKSCNL1, WRKSCNL2) is a multi-member file; a member name is obtained at
   start (MBRGET), created (ADDMBR / ADDLFMBR), and zeroed at end (ZAPMBR). All
   programs run with file overrides pointing at that member.
2. **Selection falls back to authorisation.** When no school or course unit is
   keyed (and no multi-selection made), the batch derives the sets from the user's
   MENUPRF/SCHUCT/SCHCPD authorisation rows rather than from the master registers
   alone.
3. **The dropout period is on the termination record, not the class.** Unlike the
   sibling enrolment/dropout module (S546), the class set here is not filtered by a
   commencement-month window; SST974 applies the From..To termination-month period
   when it builds WRKSCN (not staged).
4. **Two sorted views, one data set.** The report 1 summary and report 4 read the
   same WRKSCN member through different OPNQRYF sort orders created immediately
   before each print call.

---

## 6. Known Gaps and Migration Notes

| Gap / Risk | Detail |
|---|---|
| Termination extractor not staged | SST974 absent; which movement records qualify as a termination and how they link to the WRKDBT class set is not provable |
| Print programs not staged | SST975, SST976, SST977, SST978, SST981 and their printer files absent; report columns cannot be modelled |
| Authorisation tables not staged | SCHUCT, SCHCPD, SGMCCTL3 definitions not staged; the business meaning of the subscription flags ('A'/'S') and of SCHCPD exclusions is not provable |
| Work file layouts partial | WRKSCN/WRKSCNL1/WRKSCNL2 layouts inferred from the report sort keys only; WRKDBT is a shared multi-member file whose staged definition is titled "School Debtor Trx File" |
| Extraction always runs | The class and termination extractions run even when only report 3 or 4 is selected (the report gate is commented out in the staged driver) |
| Hardcoded job name | The batch job always runs as SST973JQ regardless of report mix |

---

*End of SST972 ERD (Business View v2.0)*
*Entities and attributes traced to local staged source: SST972CL.CLP, SST972.RPG, SST972FM.DSPF, SST973.RPG, SST973JQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School (when single value) | Must exist in the School Master (TBLSTR) | "School selected does not exist." |
| V-002 | School (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Course Unit (when single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-004 | Course Unit (when single value) | Its course code must exist in the Course Code master (SGMCCT) | "Course code does not exist for course unit selected." |
| V-005 | Termination Month From | Must not be blank | "Month From must not be blank." |
| V-006 | Termination Month From | Valid YYYYMM calendar month (SGM525) | "Month From must be in YYYYMM format." |
| V-007 | Termination Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | Termination Month To | Must not be blank | "Month To must not be blank." |
| V-009 | Termination Month To | Valid YYYYMM calendar month (SGM525) | "Month To must be in YYYYMM format." |
| V-010 | Termination Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | Month To vs Month From | To must be > From | "Month To must be greater than Month From." |
| V-012 | To - From | Normalised difference must not be greater than 11 | "Months difference must not be greater than 12 months." |
| V-013 | Report checkboxes | At least one must be 'X' | "At least one report must be selected." |
| V-014 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-015 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search Criteria | School, course unit, termination months From/To, four report flags, optional run-at date/time | Entered on the screen; drives the batch run |
| Per-Run Member | The member name obtained from MBRGET and created in the work files | Allocated at CLP start; zeroed at end/cancel |
| School Set | The WRKDLC member contents (single school, multi-set, or all-authorised loop) | Written on Accept or derived in batch; read by SST973 |
| Course Set | The WRKDPT member contents (single unit, multi-set, or derived set) | Written on Accept or derived in batch; read by SST973 |
| Class Set | The WRKDBT member contents written by SST973 | Created in batch; input to the termination extraction |
| Termination Set | The WRKSCN member contents written by SST974 | Created in batch; consumed by the print programs |
| Sorted Views | OPNQRYF views WRKSCN1/WRKSCN2 over WRKSCN | Created immediately before the report 1 summary and report 4 print calls |
| Job Submission | SBMJOB of SST973JQ (immediate or scheduled) | Created on Accept; runs in the print job queue |

---

## 12. Database Analysis

### 12.1 TBLSTR -- School Master

Staged definition (TBLSTR.pf). Used: chain by store number for single-school
validation and name (STRNAM) in the screen program; sequential loop in batch (SST973)
to build the all-authorised-schools set, with SGM527 applied per school.

### 12.2 SGMCCT -- Course Code

Staged definition (SGMCCT.pf). Used: the keyed course unit's course code (SGCNUM)
must chain here in screen validation. SGBNUM (base number), SGBSBS (sub-base),
SGBCAT (category), and SGCSNM (course name) are the grouping/display dimensions
carried on the termination records (SCNBNM/SCNCSM sort keys).

### 12.3 SGMCCUL1 -- Course Unit Lookup

Staged definition (SGMCCUL1.lf). Used: keyed by the 8-character course unit name for
validation; SGUDSC (description), SGCNUM (course code), and SGUNUM (course unit
number) resolved on screen; the unit number is written to the course selection.

### 12.4 MENUPRF -- User Profile Preferences

Staged definition (MENUPRF.pf). Used: chain by the signed-in user profile (screen
and batch); internal user number used by SGM527 and the course-derivation reads; 0
when the profile is unknown.

### 12.5 MENUCTL -- System Control

Staged definition (MENUCTL.pf). Used: screen header (CTLCTR) and footer (CTLSCR)
text; read-only.

### 12.6 SCHUCT -- User Course Authorisation

Definition not staged. Used in batch: keyed by user and course base; the
subscription flag (SUSBSL) is tested against 'A' and 'S' to decide whether the
all-course-unit derivation runs and how. Business meaning of the flags: Unable to
determine from source code.

### 12.7 SCHCPD -- User Course Table

Definition not staged. Used in batch: for subscription flag 'S' users, a course base
present in this table is skipped in the SGMBSE loop. Exact contents: Unable to
determine from source code.

### 12.8 SGMBSE -- Course Base

Staged definition (SGMBSE.pf). Used in batch: looped to enumerate the course bases
included in the derived course set.

### 12.9 SGMCCTL3 -- Course Control

Definition not staged. Used in batch: keyed by course base number; looped to
enumerate the courses of each included base.

### 12.10 SGMCCUL2 -- Course Unit Listing

Staged definition (SGMCCUL2.lf). Used in batch: keyed by course number; looped to
enumerate the course units of each course; the unit numbers are inserted into the
course selection (WRKDPT).

### 12.11 SGMCLSL1 -- Class Listing

Staged definition (SGMCLSL1.lf; the staged SGMCLS.pf is the base class master).
Used in batch: keyed by store number; per school, the class number (SCLNUM), actual
start date (SCLASD), and course unit number (SGUNUM) are read; matching classes are
written to WRKDBT.

### 12.12 WRKDLC / WRKDPT -- School and Course Selection

Staged definitions (WRKDLC.pf, WRKDPT.pf). Multi-member work files; the per-run
member carries the selected (or batch-derived) school set and course-unit set.

### 12.13 WRKDBT -- Class Extraction

Staged definition (WRKDBT.pf, shared multi-member file; the staged header reads
"School Debtor Trx File" -- the layout for this module's use is what SST973 writes:
store number, class number, class actual start date in the WSMCSD field, course
unit number in the WITEMN field).

### 12.14 WRKSCN / WRKSCNL1 / WRKSCNL2 -- Termination Records and Views

Definitions not staged. WRKSCN holds the period's termination records written by
SST974; fields proven by usage (report sort keys): SCNBNM (course base number),
SCNCSM (course name), SCNUSM (course unit name), SCNRSN (exit reason). WRKSCNL1 and
WRKSCNL2 are logical files over WRKSCN (per-run member) providing sorted read order;
the OPNQRYF query views (WRKSCN1/WRKSCN2) additionally order by the per-report key
fields.

### 12.15 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_LISTING : "hosts classes"
    COURSE_UNIT_LOOKUP ||--o{ COURSE_UNIT_LISTING : "name and number views"
    COURSE_CODE ||--o{ COURSE_UNIT_LOOKUP : "codes the unit"
    COURSE_BASE ||--o{ COURSE_CONTROL : "contains courses"
    COURSE_CONTROL ||--o{ COURSE_UNIT_LISTING : "enumerates units"
    COURSE_UNIT_LISTING ||--o{ CLASS_LISTING : "offered in classes"
    CLASS_LISTING ||--o{ CLASS_EXTRACTION : "extracted into"
    USER_PROFILE_PREFERENCE ||--|| USER_COURSE_AUTHORIZATION : "authorises courses"
    USER_COURSE_AUTHORIZATION }o--o{ COURSE_BASE : "subscribes to"
    USER_COURSE_AUTHORIZATION }o--o{ USER_COURSE_TABLE : "excludes bases"
    CLASS_EXTRACTION ||--o{ TERMINATION_RECORD : "dropout detail for"
    TERMINATION_RECORD ||--o{ TERMINATION_VIEW : "viewed sorted as"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_LISTING : "references"
```

The full entity overview, per-entity definitions, and relationship descriptions are
in section 9A (Embedded ERD).

---

## 13. Data Flow

```
User entry (SCRN1)
  |  School, Course Unit, Termination Month From/To, Report 1-4 checkboxes,
  |  optional Run at Date/Time
  v
SST972 validation chain
  |-- read: MENUPRF (user profile -> internal user number)
  |-- read: MENUCTL (header/footer)
  |-- call: DATE10 / DAT507 (current date -> default months)
  |-- read: TBLSTR (school existence + name)      [CHKSTR]
  |-- call: SGM527 (school authority)             [CHKSTR]
  |-- read: SGMCCUL1 (course unit existence + description + unit number) [CHKCRU]
  |-- read: SGMCCT (course code existence)        [CHKCRU]
  |-- call: SGM525 / DAT506 / DAT507 (month validity, year range, conversion)
  |-- call: DAT505 / IDATE / DATCHG (run-at date validity and conversion)
  v
Cmd07 Accept
  |-- WRTDTA: write school set to WRKDLC, course set to WRKDPT
  |-- return success code to the controller
  v
SST972CL
  |-- MENU16 option 9322 -> print job queue
  |-- SBMJOB SST973JQ as job SST973JQ (immediate or SCDDATE/SCDTIME)
  |-- MSGJOBQ 'SST973JQ'
  v
SST973JQ (batch)
  |-- ADDMBR/ADDLFMBR: WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2; overrides
  |-- CALL SST973 PARM(&MSTR &MCRSEU)
  |      |-- read MENUPRF (internal user number)
  |      |-- [flag N] read TBLSTR + call SGM527 -> WRKDLC (all-authorised schools)
  |      |-- [flag N] read SCHUCT / SCHCPD / SGMBSE / SGMCCTL3 / SGMCCUL2 -> WRKDPT
  |      |-- read WRKDLC + SGMCLSL1 + WRKDPT -> write WRKDBT (class set)
  |-- CALL SST974 PARM(&FRYM &TOYM)  [not staged] -> WRKSCN (termination set)
  |-- [REP1] CALL SST975; OPNQRYF (SCNBNM SCNCSM SCNUSM SCNRSN); CALL SST976
  |-- [REP2] CALL SST977
  |-- [REP3] CALL SST978
  |-- [REP4] OPNQRYF (SCNRSN SCNBNM SCNCSM SCNUSM); CALL SST981
  |-- END: DLTOVR *ALL; ZAPMBR WRKSCNL1, WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, WRKDPT
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SST972FM)

Display file: 24 x 80, *DS3, CHGINPDFT(CS), MSGLOC(24), KEEP, BLINK, PRINT;
command formats CF01, CF02, CF04, CF07. The DDS record TEXT reads "Event performance
reporting selection screen" (carried over from a sibling module); the displayed
title is program-set.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SST972' | Text | Program id |
| 1,20 | CTLCTR (40A, reverse) | Output | Centred system name (System Control) |
| 1,65-71 | 'Date:' + SCDATE (8Y, underlined yellow, '  /  /    ') | Output | Today's date with century |
| 2,20 | TITLE (40A, reverse) | Output | Screen title; set by the program from TTL,1 ('School Dropout Report') |
| 2,65-71 | 'Time:' + TIME (colon edit, underlined yellow) | Output | Current time |
| 4,3 | 'School.....:' label | Text | School prompt |
| 4,16 | WTRNUM (3Y 0, Z edit) | Input | Single school number; highlight/protect indicator 21; write-protected (N22) when multi-selected; hint '(Blank = all authorised schools)' when blank |
| 4,21 | WTRNAM (40A, pink) | Output | Resolved school name or blank hint |
| 6,3 | 'Course Unit:' label | Text | Course unit prompt |
| 6,16 | WGUSNM (8A) | Input | Single course unit name; highlight/protect indicators 23/24; write-protected (N24) when multi-selected; hint '(Blank = all)' when blank |
| 6,26 | WGUDSC (40A, yellow) | Output | Resolved course unit description or blank hint |
| 9,3 | 'Termination Month From.:' label | Text | Period prompt |
| 9,28 | WFRYM (6Y 0, EDT4) | Input | From month YYYYMM; highlight/protect indicator 25 (default current month) |
| 9,35 | 'To' label | Text | -- |
| 9,38 | WTOYM (6Y 0, EDT4) | Input | To month YYYYMM; highlight/protect indicator 26 (default current month) |
| 9,46 | '(YYYYMM)' | Text | Format hint |
| 12,3 | 'Report(s) Include' label | Text | Report section heading |
| 12,21 | '(X)' | Text | Mark hint |
| 12,26 | WREP1 (1A) | Input | Report 1 box; highlight/protect indicator 27 |
| 12,28 | ' 1. Dropout By Course Unit + Summary By Unit,Reason' (green) | Text | Report 1 label |
| 13,26 | WREP2 (1A) | Input | Report 2 box; highlight/protect indicator 27 |
| 13,28 | ' 2. Dropout By Teacher #,Course Unit' (green) | Text | Report 2 label |
| 14,26 | WREP3 (1A) | Input | Report 3 box; highlight/protect indicator 27 |
| 14,28 | ' 3. Dropout By Teacher # (Page break by Teacher#)' (green) | Text | Report 3 label |
| 15,26 | WREP4 (1A) | Input | Report 4 box; highlight/protect indicator 28 |
| 15,28 | ' 4. Dropout By Reason Code' (green) | Text | Report 4 label |
| 17,10 | 'Run at Date.......:' label | Text | Schedule prompt |
| 17,30 | WWRUND (8Y 0, '  /  /    ') | Input | Run-at date DD/MM/YYYY; highlight/protect indicator 31 |
| 17,42 | '(DD/MM/YYYY)' | Text | Format hint |
| 18,10 | 'Run at Time.......:' label | Text | Schedule prompt |
| 18,30 | WRUNTM (6Y 0, '  :  :  ') | Input | Run-at time HH:MM:SS; highlight/protect indicator 32 |
| 18,42 | '(HH:MM:SS)' | Text | Format hint |
| 21,10 | ERROR (60A, red, high intensity) | Output | Validation error message |
| 22,2 | CTLSCR (78A) | Output | Screen footer (System Control) |
| 23,2 | 'Cmd 01 = Return' | Text | Exit |
| 23,26 | 'Cmd 02 = Multi School' | Text | Multi-school selection |
| 23,54 | 'Cmd 07 = Accept Selections' | Text | Accept |
| 24,26 | 'Cmd 04 = Multi Course Unit' | Text | Multi-course selection |

Field highlighting on error: school (21), school-multi (22), course unit (23/24),
From month (25), To month (26), report boxes 1-3 (27), report box 4 (28), run-at
date (31), run-at time (32) -- reverse video with protection. Indicators 29/30 are
set by the report-selection error in the staged RPG but are not mapped to any field
in this display file.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| 1a. Dropout By Course Unit (detail) | WREP1 = 'X' | SST975 print program, called with From/To months, from the batch job | Dropout detail by course unit, commencement month, school. Exact layout: Unable to determine from source code (SST975 not staged) |
| 1b. Dropout Summary By Unit, Reason | WREP1 = 'X' | SST976 print program reading the WRKSCN query view ordered by course base, course name, course unit, exit reason | Summary of dropouts by course unit and exit reason. Exact layout: Unable to determine from source code (SST976 not staged) |
| 2. Dropout By Teacher #, Course Unit | WREP2 = 'X' | SST977 print program | Dropout report by teacher number, course unit, school, commencement month, class number. Exact layout: Unable to determine from source code (SST977 not staged) |
| 3. Dropout By Teacher # (Page break by Teacher #) | WREP3 = 'X' | SST978 print program | Same report family as report 2 with a page break per teacher. Exact layout: Unable to determine from source code (SST978 not staged) |
| 4. Dropout By Reason Code | WREP4 = 'X' | SST981 print program reading the WRKSCN query view ordered by exit reason, course base, course name, course unit | Dropout report by reason code. Exact layout: Unable to determine from source code (SST981 not staged) |

No OVRPRTF page overrides appear in the staged batch driver; the print programs
carry their own printer-file handling, which is Unable to determine from source
code (print programs not staged).

---

## 16. External Interfaces

### 16.1 Program Calls

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST972CL | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST972CL, SST973JQ | Create work-file members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | SST973JQ | Create logical work-file members (WRKSCNL1/WRKSCNL2) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST972CL, SST973JQ | Zero work-file members (cleanup) | Available (staged in _SUBPROGRAMS) |
| SST972 | SST972CL | Selection screen program | This module |
| MENU16 | SST972CL, SST973JQ | Resolve print job queue from control option 9322 | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | SST972CL | Job message for the submitted job | Available (staged in _SUBPROGRAMS) |
| SST632 | SST972 (Cmd02) | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | SST972 (Cmd04) | Multi-course unit selection | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST972 (CHKSTR), SST973 | School access authority check | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST972 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST972 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST972 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SST972 (INIT) | Current date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | SST972 | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | SST972 | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | SST972 | Run-at date century handling | Available (staged in _SUBPROGRAMS) |
| IDATE | SST972 | Run-at date validity check | Available (staged in _SUBPROGRAMS) |
| SST973 | SST973JQ | School/course/class set extraction | This module |
| SST974 | SST973JQ | Termination record extraction | Not found |
| SST975 | SST973JQ | Report 1 detail print program | Not found |
| SST976 | SST973JQ | Report 1 summary print program | Not found |
| SST977 | SST973JQ | Report 2 print program | Not found |
| SST978 | SST973JQ | Report 3 print program | Not found |
| SST981 | SST973JQ | Report 4 print program | Not found |

IBM i commands used (not programs): CHGVAR, MONMSG, SBMJOB, OVRDBF, CLRPFM,
OPNQRYF, CLOF, DLTOVR, GOTO/CMDLBL.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SST972FM | SCRN1 | Selection screen (fields, checkboxes, schedule, error line) |

---

## 17. Error Handling

Errors are handled with a compile-time message table (ERR, 18 elements, 60
characters each, shown on DSPF line 21 in red) and per-field highlight indicators.
Two display-string constants (DSC,1-3) and one title constant (TTL,1) supply the
name-field hints and the screen title. No errors are raised to the operating
system; the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School selected does not exist." | Single school not in TBLSTR | WTRNUM (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | WGUSNM (23) |
| ERR,3 | "At least one report must be selected." | No report box marked 'X' | WREP1-3 (27), WREP4 (28); 29/30 set but unmapped |
| ERR,4 | "Please use 'X' only" | Declared only; never placed on the error line in the staged source | -- |
| ERR,5 | "Invalid Run at Date entered." | Run-at date missing or invalid | WWRUND (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run-at date in the future | WWRUND (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Date/time pairing violated | WRUNTM (32) / WWRUND (31) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range or before now | WRUNTM (32) |
| ERR,9 | "Month From must not be blank." | From month blank | WFRYM (25) |
| ERR,10 | "Month From must be in YYYYMM format." | SGM525 rejects From month | WFRYM (25) |
| ERR,11 | "Month To must not be blank." | To month blank | WTOYM (26) |
| ERR,12 | "Month To must be in YYYYMM format." | SGM525 rejects To month | WTOYM (26) |
| ERR,13 | "Month To must be greater than Month From." | To < From | WFRYM/WTOYM (25/26) |
| ERR,14 | "Months difference must not be greater than 12 months." | Normalised (To - From) > 11 | WFRYM/WTOYM (25/26) |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school | WTRNUM (21) |
| ERR,16 | "You are not authorised to access this course unit." | Declared only; no active code path uses it | -- |
| ERR,17 | "You are not authorised to access course base." | Declared only; no active code path uses it | -- |
| ERR,18 | "Course code does not exist for course unit selected." | Keyed course unit's course code not in SGMCCT | WGUSNM (23) |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields). Title:
TTL,1 "School Dropout Report". The DAT506 year-range message is written by DAT506
itself into the error line, not from this table.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen and batch extraction); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows ERR,15 |
| All-schools authority | In batch, SST973 loops the School Master and inserts only schools for which SGM527 returns 'Y' |
| Course scope | When no course unit is selected, the batch course set is derived from the user's SCHUCT record (subscription flag 'A'/'S') with SCHCPD exclusions for 'S'; exact business meaning Unable to determine from source code |
| Write authority | Screen program writes only to the per-run work-file members (WRKDLC, WRKDPT); batch programs write only to WRKDBT/WRKSCN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST972CL]
    CLP --> MBRGET[MBRGET member name]
    CLP --> ADDMBR[ADDMBR add members]
    CLP --> MAIN[SST972 main program]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP --> ZAPMBR[ZAPMBR zero members]
    CLP --> JQ[SST973JQ batch driver, job SST973JQ]
    JQ --> ADDLFMBR[ADDLFMBR logical members]
    JQ --> SST973[SST973 set extraction]
    JQ --> SST974[SST974 termination extraction, not staged]
    JQ --> PRT1[SST975 / SST976 report 1, not staged]
    JQ --> PRT2[SST977 report 2, not staged]
    JQ --> PRT3[SST978 report 3, not staged]
    JQ --> PRT4[SST981 report 4, not staged]
    MAIN --> SST632[SST632 multi-school]
    MAIN --> SST633[SST633 multi-course]
    MAIN --> AUTH[SGM527 school authority]
    MAIN --> UTILS[SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE]
    SST973 --> AUTH2[SGM527 per school]
    SST973 --> FILES[(TBLSTR, SCHUCT, SCHCPD, SGMBSE, SGMCCTL3, SGMCCUL2, SGMCLSL1, WRKDLC, WRKDPT, WRKDBT)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SST972CL | 1 |
| 2 | MBRGET, ADDMBR, SST972, MENU16, MSGJOBQ, ZAPMBR, SST973JQ | 2 |
| 3 | SST632, SST633, SGM527, SGM525, DAT505-DAT507, DATE10, DATGET, DATCHG, IDATE, ADDLFMBR, SST973, SST974, SST975, SST976, SST977, SST978, SST981 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SST972FM screen file] --> RPG[SST972]
    CLP[SST972CL] --> RPG
    CLP --> CHAIN1[MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR]
    RPG --> TBLSTR[(TBLSTR)]
    RPG --> SGMCCUL1[(SGMCCUL1)]
    RPG --> SGMCCT[(SGMCCT)]
    RPG --> MENUPRF[(MENUPRF)]
    RPG --> MENUCTL[(MENUCTL)]
    RPG --> WRKS[(WRKDLC, WRKDPT)]
    RPG --> SST632[SST632]
    RPG --> SST633[SST633]
    RPG --> AUTH[SGM527]
    RPG --> UTILS[SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE]
    CLP --> JQ[SST973JQ]
    JQ --> ADDLFMBR[ADDLFMBR]
    JQ --> SST973[SST973]
    JQ --> SST974[SST974 not staged]
    JQ --> PRT[SST975 to SST981, not staged]
    JQ --> WRKB[(WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2)]
    SST973 --> FILES[(TBLSTR, SCHUCT, SCHCPD, SGMBSE, SGMCCTL3, SGMCCUL2, SGMCLSL1)]
```

Not staged: SST974, SST975, SST976, SST977, SST978, SST981 and their printer files,
work file definitions WRKSCN/WRKSCNL1/WRKSCNL2, and the authorisation tables
SCHUCT/SCHCPD/SGMCCTL3. All other dependencies are staged.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III and OPM
  CL. Programs reference database files and other programs by simple name without
  library qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file, single record (SCRN1),
  KEEP/BLINK, command-key routing (Cmd01/02/04/07), per-field highlight indicators
  21-28 and 31/32.
- **Data access:** keyed chains for reference lookups; sequential loops for the
  all-authorised-school, course-base, course-control, and course-unit derivations in
  batch; per-store keyed reads of the class listing.
- **Controller pattern:** two-phase controller (member allocation + interactive ->
  job submission). No authentication phase in the staged source; the school and
  course authorisation checks live in the screen program and the batch extraction.
- **Batch pattern:** per-run multi-member work files (MBRGET/ADDMBR/ADDLFMBR/
  ZAPMBR lifecycle), CLRPFM before each extraction, OPNQRYF sorted views over
  WRKSCN for the two summary-style reports, independent print programs per report.
- **Error model:** screen-level compile-time message table with field highlighting;
  DAT506 writes its own message text into the error line.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain, submission, and batch chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to batch and leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A / 12.15 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low to moderate: one screen program with a straightforward validation chain and
  two validation subroutines (CHKSTR, CHKCRU); one batch extraction RPG (SST973)
  with sequential loops; two CL programs (controller and driver) that are mostly
  linear.

### 23.2 Notable Patterns

- No authentication gate in the controller (no SGM580/GETUSR); consistent with the
  report-family pattern of menu-level access control.
- Unlike the sibling module SST783, the SGM527 school-authority check is ACTIVE
  here, both on screen and in the all-schools batch loop.
- Per-run member lifecycle (MBRGET -> ADDMBR/ADDLFMBR -> overrides -> ZAPMBR) shared
  between controller and batch driver; the same member name travels as a parameter.
- Job queue resolved dynamically via MENU16 option 9322 rather than hard-coded.
- The month-span normalisation (subtract 88 from the raw difference when it exceeds
  88) is the shared idiom for comparing YYYYMM months across year boundaries.

### 23.3 Missing Documentation

- SST974 (termination extraction) not staged: which movement records qualify as a
  termination, and how the WRKDBT class set and the From/To months are applied, is
  Unable to determine from source code.
- SST975, SST976, SST977, SST978, SST981 and their printer files not staged: report
  column layouts cannot be documented.
- WRKSCN/WRKSCNL1/WRKSCNL2 definitions not staged: the termination record layout is
  known only from the report sort keys.
- SCHUCT/SCHCPD/SGMCCTL3 definitions not staged: the subscription-flag semantics
  ('A'/'S') and the base-exclusion rule are documented only as staged behaviour.

### 23.4 Commented-out / Removed Code

- **Report gate disabled:** in SST973JQ the former gate around the extraction calls
  ("IF (REP1 = 'X') OR (REP2 = 'X')" at lines 57-58 and the matching ENDDO at line
  70) is commented out; the class and termination extractions therefore run for
  every report combination.
- **DSPF TEXT mismatch:** the display file record TEXT reads "Event performance
  reporting selection screen" -- a label carried over from a related report; the
  displayed title is the program-set "School Dropout Report" (TTL,1).
- **Unused error messages:** ERR,4 ("Please use 'X' only"), ERR,16, and ERR,17
  (course-authorization messages) are declared but never used by active code.
- **Unmapped indicators:** the report-selection error sets indicators 29 and 30,
  which are not mapped to any field in the staged display file.
- **Redundant job-queue lookup:** the batch driver re-resolves the job queue
  (MENU16 option 9322) although the job already runs in that queue; the result is
  not used for any submission.
- **Shared work file header:** the staged WRKDBT definition carries the header text
  "School Debtor Trx File" -- the file is a shared multi-member work file reused
  across modules; the layout written by SST973 is as documented in section 12.13.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| TBLSTR | Read (screen + batch) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| SGMCCT | Read (screen) | Available | Staged in _SUBPROGRAMS\SGMCCT.pf |
| SGMCCUL1 | Read (screen) | Available | Staged in _SUBPROGRAMS\SGMCCUL1.lf |
| MENUPRF | Read (screen + batch) | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | Read (screen) | Available | Staged in _SUBPROGRAMS\MENUCTL.pf |
| SCHUCT | Read (batch) | Not found | Definition not staged |
| SCHCPD | Read (batch) | Not found | Definition not staged |
| SGMBSE | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMBSE.pf |
| SGMCCTL3 | Read (batch) | Not found | Definition not staged |
| SGMCCUL2 | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMCCUL2.lf |
| SGMCLSL1 | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMCLSL1.lf (base SGMCLS staged in _SUBPROGRAMS\SGMCLS.pf) |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS (.pf) |
| WRKDBT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS\WRKDBT.pf (shared multi-member file; header "School Debtor Trx File") |
| WRKSCN | Read-write (per-run member) | Not found | Definition not staged |
| WRKSCNL1 / WRKSCNL2 | Read (per-run member, logical) | Not found | Definitions not staged |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SST972 / SST973 / SST973JQ | This module | This module |
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add work-file member | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Add logical work-file member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero work-file member | Available (staged in _SUBPROGRAMS) |
| MENU16 | Job queue lookup (option 9322) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job message | Available (staged in _SUBPROGRAMS) |
| SST632 | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (active) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| DAT505 / DAT506 / DAT507 | Date handling | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Date handling | Available (staged in _SUBPROGRAMS) |
| IDATE | Run-date validity | Available (staged in _SUBPROGRAMS) |
| SST974 | Termination extraction | Not found |
| SST975 | Report 1 detail print | Not found |
| SST976 | Report 1 summary print | Not found |
| SST977 | Report 2 print | Not found |
| SST978 | Report 3 print | Not found |
| SST981 | Report 4 print | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST972FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| Printer files for SST975-SST981 | Not found (not staged; no OVRPRTF in the staged driver) |

### A.5 Summary

17 database/work files: 11 available (TBLSTR, SGMCCT, SGMCCUL1, MENUPRF, MENUCTL,
SGMBSE, SGMCCUL2, SGMCLSL1, WRKDLC, WRKDPT, WRKDBT), 6 not found (SCHUCT, SCHCPD,
SGMCCTL3, WRKSCN, WRKSCNL1, WRKSCNL2). 26 programs in the call map: 17 available,
3 in this module (SST972, SST973, SST973JQ), 6 not found (SST974, SST975, SST976,
SST977, SST978, SST981). 1 display file (staged). Printer files not staged.

---

## Appendix B: Source Code Listing

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST972CL.CLP | 87 | 01_SOURCE_FILE\SST972_Dropout_Report\SST972CL.CLP |
| SST972.RPG | 514 | 01_SOURCE_FILE\SST972_Dropout_Report\SST972.RPG |
| SST972FM.DSPF | 135 | 01_SOURCE_FILE\SST972_Dropout_Report\SST972FM.DSPF |
| SST973.RPG | 159 | 01_SOURCE_FILE\SST972_Dropout_Report\SST973.RPG |
| SST973JQ.CLP | 113 | 01_SOURCE_FILE\SST972_Dropout_Report\SST973JQ.CLP |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SST972CL (6 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDPT/WRKDLC members | Available (staged in _SUBPROGRAMS) |
| SST972 | Selection screen (returns selections + cancel code) | This module |
| MENU16 | Resolve print job queue (option 9322) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job message 'SST973JQ' | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero members on cancel | Available (staged in _SUBPROGRAMS) |
| (SBMJOB) | Submit SST973JQ as job SST973JQ | IBM i command |

### D.2 SST972 (11 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (CHKSTR) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range (own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | YMD/DMY conversion | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Current date and run-date handling | Available (staged in _SUBPROGRAMS) |
| DAT505 / IDATE | Run-at date validity | Available (staged in _SUBPROGRAMS) |

### D.3 SST973JQ (8 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Job queue lookup (result unused) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDBT/WRKSCN members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Create WRKSCNL1/WRKSCNL2 logical members | Available (staged in _SUBPROGRAMS) |
| SST973 | School/course/class set extraction | This module |
| SST974 | Termination extraction | Not found |
| SST975 / SST976 | Report 1 detail + summary print | Not found |
| SST977 / SST978 | Report 2 / report 3 print | Not found |
| SST981 | Report 4 print | Not found |
| ZAPMBR | Zero members at end | Available (staged in _SUBPROGRAMS) |

### D.4 SST973 (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM527 | Per-school authority in the all-schools loop | Available (staged in _SUBPROGRAMS) |

*End of SST972 Complete Functional Specification (Business View v2.0)*
