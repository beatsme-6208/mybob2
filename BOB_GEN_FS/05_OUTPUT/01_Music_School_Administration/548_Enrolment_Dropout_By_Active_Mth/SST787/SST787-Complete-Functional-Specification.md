# SST787 -- Enrolment & Dropout By Active Mth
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.15 |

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

The Enrolment & Dropout By Active Mth module (SST787) lets an authorised user select
an active-month period (From / To month, YYYYMM), a school, a course unit, an
optional teacher (with an include-inactive-teacher flag), and up to two reports,
and submit a background print job. The batch driver filters the class master to
classes that were active at some point during the period, extracts the class set
(SST791, not staged), counts monthly active and dropout students per class and
teacher (SST788), and prints the selected reports. There is no "as at" month and no
default month in this module; the period cap is a 12-month difference.

| Property | Value |
|---|---|
| Module Name | Enrolment & Dropout By Active Mth |
| Primary Program | SST787 |
| Controller | SST787CL |
| Screen File | SST787FM (SCRN1) |
| Batch Driver | SST788JQ |
| Batch Aggregation | SST788 (monthly counts); SST791 (class extraction, not staged) |
| Batch Job Name | SST788JQ |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

### 1.1 Source Files Analyzed

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST787CL.CLP | 86 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787CL.CLP |
| SST787.RPG | 570 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787.RPG |
| SST787FM.DSPF | 139 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787FM.DSPF |
| SST788.RPG | 511 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST788.RPG |
| SST788JQ.CLP | 106 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST788JQ.CLP |

Not staged (referenced by the above): SST791 (class extraction), SST789 (report 1
print), SST790 (report 2 print), the printer files SST789RP/SST789R2/SST790RP, and
the work file definitions WRKSSN and WRKSSNL2.

### 1.2 Scope

**In scope:** the selection screen and its validations; the controller's member
allocation and job submission; the batch driver's member creation, class filter,
extraction/aggregation calls, report printing, and cleanup; the monthly
active/dropout counting rules of SST788 (including the previous-month dropout rule
and the class-final-month TRM/TFR rule).

**Out of scope:** the report layouts (print programs not staged); the class
extraction detail (SST791 not staged); maintenance of the underlying master data;
the related modules Enrolment & Dropout By Comm. Month (SST783) and Dropout Report
(SST972).

---

## 2. Program Overview

### 2.1 SST787CL -- CL Controller

OPM CL program, 86 lines staged. Responsibilities:

- No authentication call (no SGM580/GETUSR in the staged source).
- Obtain a work-file member name (MBRGET) and create members in WRKDPT and WRKDLC
  (ADDMBR); override both files to the member (lines 36-40).
- CALL SST787 with 9 parameters (From month, To month, include-inactive flag,
  teacher number, two report flags, run-at date, run-at time, cancel code); receive
  the selections back (lines 42-45).
- On "CANCEL  " (8-character compare): zero the two members (ZAPMBR), remove
  overrides (DLTOVR *ALL), end (lines 47-49, 83-86).
- On success: look up menu control option 9322 (CHGVAR + MENU16) to obtain the
  print job queue (&RUNQ); convert the months and teacher number to character form;
  SBMJOB CALL SST788JQ under job name SST788JQ in &RUNQ -- scheduled with
  SCDDATE/SCDTIME when a run-at date was keyed (&XRUNDT non-zero), immediately
  otherwise; raise a job message via MSGJOBQ ('SST788JQ'); remove overrides and end
  (lines 55-86).

### 2.2 SST787 -- Selection Screen RPG

OPM fixed-format RPG, 570 lines staged. Single display file record SCRN1 (24 x 80,
MSGLOC 24, KEEP/BLINK). File specs: SST787FM (CF), TBLSTR (IF E K), MENUCTL (IF E),
MENUPRF (IF E K), STCMST (IF E K), SGMCCUL1 (IF E K), WRKDPT (UF E K A), WRKDLC
(UF E K A); the SCHUAL F-spec from the 240212 change is commented out.
Responsibilities:

- Resolve the signed-in user profile to an internal user number (MENUPRF); read the
  system control record (MENUCTL) for header/footer; screen date with century
  (INIT subroutine; the From/To month fields are deliberately NOT defaulted).
- Screen title set from constant TTL,1; blank-field hints from DSC,1
  ('(Blank = all)') / DSC,2 ('(Blank = all authorised schools)'); multi-selection
  hint from DSC,3 ('Multi-selected').
- Command keys: Cmd01 Return (cancel), Cmd02 Multi School (SST632), Cmd04 Multi
  Course Unit (SST633), Cmd07 Accept Selections.
- Validation chain on Enter (school, course unit, optional teacher +
  include-inactive flag, two months, two report boxes, optional run-at date/time).
- On success write the selection sets to WRKDLC (schools) and WRKDPT (course units)
  (WRTDTA) and return "ACCEPT".

### 2.3 SST787FM -- Display File

One record format (SCRN1), 139 lines staged: header, school field, course unit
field, teacher field, active month From/To, include-inactive-teacher flag, two
report checkboxes (lines 14-15), optional run-at date/time (lines 18-19), one error
line (line 21, red), footer, and command-key help lines (23/24). The DDS record
TEXT reads "Event performance reporting selection screen" -- a label carried over
from a sibling module; the displayed title is the program-set one. See section 14.

### 2.4 SST788 -- Batch Monthly Aggregation RPG

OPM fixed-format RPG, 511 lines staged. Header comment: "Retrieve Record to Work
File to be able to print retention Report by Active month, Teacher (Allow to user
to sel active or inactive teacher)" (Janice Tay, 13/02/2006); header notes record
the counting rules ("1st month: No dropout count (student trm in prev mth)";
"Student end date ym = class actual end ym, only TRM, TFR students will be counted
as dropout in next mth") and the 28/04/06 change ("Check for student Trm/Tfr out of
the class for the last month (especially individual)"); a 08/06/2011 recompile note
records the added StudentType field on WRKDBT. File specs: SSTMTML2 (IF E K),
SGMCLJL1 (IF E K), STCMST (IF E K), SGMCCU (IF E K), SGMCCT (IF E K), WRKDLC
(IF E K), WRKDBT (IF E K), WRKSSNL2 (UF E K A). Responsibilities (called by the
batch driver with From month, To month, teacher number, include-inactive flag):

- Delete any remaining records of the WRKSSNL2 member so a re-run starts clean.
- Resolve the current date with century (DAT508, DAT507) for the teacher quit-date
  test.
- For each class in the extracted class set (WRKDBT): compute the class end month +
  1 (with year rollover), then for each month From..To: count students active in
  the month and, from the 2nd month onwards, students whose enrolment ended in the
  previous month (with the TRM/TFR-only rule when the student end month equals the
  class end month); attribute the count to the teacher in charge around the 15th of
  the relevant month (GETCLS for active, GETCL2 for dropout); write/update one row
  per school/class/teacher in WRKSSN (WRTSSN) with the counts in month columns
  (active SSN001-SSN015, dropout SSN021-SSN035; MOVVAL).
- Subroutines: GETCLS (lines 193-241), GETCL2 (lines 245-291), WRTSSN (lines
  295-343), INTDTL (lines 347-410), STREND (lines 414-442), MOVVAL (lines 447-509).

### 2.5 SST788JQ -- Batch Job Driver

OPM CL program, 106 lines staged. Parameters: &FRYMC, &TOYMC (character months),
&INACT (include-inactive flag), &TCHNC (character teacher number), &REP1, &REP2,
&MBR1. Responsibilities:

- Re-resolve the job queue (MENU16 option 9322) although the job already runs in
  it; the result (&RUNQ) is not used further (lines 33-36).
- ADDMBR &MBR1 in WRKDBT and WRKSSN; ADDLFMBR &MBR1 in WRKSSNL2 over WRKSSN;
  OVRDBF WRKDBT, WRKSSN (SHARE *YES), WRKSSNL2, WRKDLC (SHARE *YES), WRKDPT
  (lines 38-45).
- Convert the character months and teacher number to packed (MONMSG CPF0818);
  build the From date (From month day 01) and To date (To month day 31); build the
  selection condition `(SCLASD *LE <To date>) *AND (SCLAED *GE <From date>)` and
  open the Class Master through an OPNQRYF query view mapping SCLASD (lines 48-67).
- CLRPFM WRKDBT; CALL SST791 PARM(&TCHN) -- extract the class set into WRKDBT
  (reads WRKDLC and WRKDPT per the staged comment); remove the SGMCLS override and
  close it (lines 69-73).
- CLRPFM WRKSSN; CALL SST788 PARM(&FRYM &TOYM &TCHN &INACT) -- the monthly
  aggregation (lines 75-76).
- REP1: OPNQRYF over WRKSSN keyed (SSNSCT)(SSNTCH)(SSNCMM)(SSNCSM)(SSNUSM)
  (SSNSTR)(SSNCLN) OPNID(WRKSSN1); OVRPRTF SST789RP and SST789R2 (180 lines, 12
  CPI); CALL SST789 PARM(&FRYM &TOYM); CLOF (lines 78-87).
- REP2: OPNQRYF over WRKSSN keyed (SSNSCT)(SSNTCH)(SSNBNM)(SSNCSM)(SSNCSM)
  (course name key listed twice in the staged driver) OPNID(WRKSSN2); OVRPRTF
  SST790RP (180 lines, 12 CPI); CALL SST790 PARM(&FRYM &TOYM); CLOF (lines 90-97).
- END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT (lines
  99-104).

---

## 3. Functional Specification

### 3.1 SST787CL -- Member Allocation and Program Launch

1. PGM begins; no authentication step.
2. MBRGET returns a work-file member name (&MBR1) (line 36).
3. ADDMBR creates &MBR1 in WRKDPT and in WRKDLC; OVRDBF overrides both files to the
   member (lines 37-40).
4. CALL SST787 PARM(&FRYM &TOYM &INACT &TCHN &REP1 &REP2 &XRUNDT &XRUNTM &CANCOD);
   SST787 returns the selections and a cancel code (lines 42-45).

### 3.2 SST787 -- Mainline Initialisation

1. OPEN/CHAIN/CLOSE MENUCTL for the header/footer (lines 45-47).
2. CHAIN MENUPRF by the signed-in user profile; not found -> internal user number 0
   (lines 49-51).
3. EXSR INIT (line 53; subroutine lines 503-540): DATGET/DATCHG/DATE10 produce the
   screen date with century (SCDATE); DAT507 performs the conversion. The Active
   Month From/To fields are NOT defaulted -- the screen opens with both blank.
4. Screen title set from TTL,1; DSPF SCRN1 opens in a KEEP/BLINK work-station loop
   (START tag, line 55).

### 3.3 SST787 -- SCRN1 Command Key Routing

| Key | Action |
|---|---|
| Cmd01 (Return) | Set cancel code "CANCEL  ", end (controller path 3.1 cleanup) |
| Cmd02 (Multi School) | CALL SST632; on multi-select return, clear the single school field, show "Multi-selected", write-protect (indicator 22) |
| Cmd04 (Multi Course Unit) | CALL SST633; same pattern for the course unit field (indicator 24), then UNLCK WRKDPT |
| Cmd07 (Accept Selections) | After the full validation chain passes: run the selection write (WRTDTA), set cancel code "ACCEPT", end (lines 355-357) |
| Enter | Full validation chain; on failure redisplay with error + highlight |

The multi-select flags (MTRNUM/MCRSEU) are local to the screen program: they gate
the single-field validation (indicators 22/24) but are NOT returned to the
controller and are NOT passed to the batch driver -- the batch works from the
contents of WRKDLC/WRKDPT only.

### 3.4 SST787 -- Enter Validation Chain

Executed in order; first failure aborts to the error line:

1. School (line 98, skipped when indicator 22 is on): EXSR CHKSTR (lines 447-481)
   -- when blank, the hint '(Blank = all authorised schools)' is shown; otherwise
   CHAIN TBLSTR by the keyed school; not found -> ERR,1 "School base selected does
   not exist.", highlight indicator 21; found -> school name resolved (WTRNAM);
   the sales-team/staff SCHUAL chain from the 240212 change is commented out; the
   SGM527 authority check (internal user number + store) runs; not authorised ->
   ERR,15 "You are not authorised to access this school.", indicator 21.
2. Course Unit (line 99, skipped when indicator 24 is on): EXSR CHKCRU (lines
   485-499) -- CHAIN SGMCCUL1 by the 8-character name; not found -> ERR,2 "Course
   unit selected does not exist.", indicator 23; found -> description resolved
   (WGUDSC). When blank, the hint '(Blank = all)' is shown.
3. Teacher # (lines 101-119, only when non-zero): CHAIN STCMST; not found ->
   ERR,20 "Teacher # is not valid.", indicator 29; found -> if no school was keyed,
   the teacher's own school (STCSTR) fills the school field; the teacher's full
   name is resolved by ARR004 (STFNAM/STLNAM/STONAM -> WTCNAM).
4. Active Month From (lines 121-166): blank -> ERR,9, indicator 25; DAT507
   first-day conversion (YMD -> DMY); SGM525 calendar check -> ERR,10, indicator
   25; DAT506 year range (its own message), indicator 25.
5. Active Month To (lines 170-197): blank -> ERR,16, indicator 27; SGM525 ->
   ERR,17, indicator 27; DAT506 year range, indicator 27; To < From -> ERR,18
   "Commencement month to must be >=Commencement month from.", indicators 25/27.
6. Period span (lines 204-213): WMDIFF = WTOYM - WFRYM; while WMDIFF > 88 subtract
   88 (year rollover normalisation); WMDIFF > 12 -> ERR,14 "Months difference must
   not be greater than 13 months.", indicators 25/27.
7. Include Inactive Teacher (lines 215-228): a teacher number entered with the flag
   'N' -> ERR,22 "Include inactive tchr must be 'Y' if tchr# is entered.",
   indicator 26; a flag value other than 'Y'/'N' -> ERR,21 "Include inactive
   teacher flag must be 'Y' or 'N.'", indicator 26.
8. Report boxes (lines 230-238): WREP1 and WREP2 both not 'X' -> ERR,3 "At least
   one report must be selected.", indicator 28.
9. Run at Date/Time (lines 245-350, when either is present): date validity (DAT505
   century handling, IDATE, DAT506), not later than today (ERR,6); time pairing
   (ERR,7), time range 00:00:00..23:59:59 and not before now when date is today
   (ERR,8); missing date with a time (ERR,5). DSPF indicators 31/32 highlight the
   fields.

### 3.5 SST787 -- Selection Write (WRTDTA) and Accept

On a fully valid Cmd07 (lines 355-357), WRTDTA (lines 367-443) runs:

- School set into WRKDLC: the single keyed school is inserted by chain-then-write
  (written when the key is not already present); when no school was keyed (and no
  multi-selection made), the School Master is looped and every school for which
  SGM527 (internal user number + store) returns 'Y' is chain-written -- the
  all-schools write IS authority-filtered in this module. When a multi-selection
  was made, the WRKDLC member already holds the set chosen in SST632 and is left
  untouched.
- Course unit set into WRKDPT: the single keyed course unit is resolved through
  SGMCCUL1 and inserted the same way (course unit number in ASNUM, the
  department/class fields zeroed); when no course unit was keyed, EVERY record of
  the SGMCCUL1 lookup is written. A multi-selection is already in the member.
- Cancel code "ACCEPT" returned; program ends.

### 3.6 SST787CL -- Job Submission Chain (on success)

1. CHGVAR &CTLQS 9322; CALL MENU16 resolves the print job queue name into &RUNQ
   (lines 55-59).
2. CHGVAR converts &FRYM/&TOYM to the 6-character &FRYMC/&TOYMC and &TCHN to the
   5-character &TCHNC (lines 62-64).
3. If &XRUNDT = 0: GOTO SCREEN1 -- SBMJOB CALL SST788JQ PARM(&FRYMC &TOYMC &INACT
   &TCHNC &REP1 &REP2 &MBR1) JOB(SST788JQ) JOBQ(&RUNQ) immediately (lines 77-81).
4. Otherwise: convert &XRUNDT/&XRUNTM to character &XSCHDT/&XSCHTM and SBMJOB with
   SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (lines 67-75).
5. MSGJOBQ 'SST788JQ' raises the job message on both paths (lines 73, 80).
6. END: DLTOVR *ALL; ENDPGM (lines 85-86).

### 3.7 SST788JQ -- Batch Driver Mainline

1. MENU16 option 9322 re-resolves the job queue (lines 33-36); result unused.
2. ADDMBR/ADDLFMBR create &MBR1 in WRKDBT, WRKSSN, WRKSSNL2; OVRDBF all of them
   plus WRKDLC/WRKDPT (lines 38-45).
3. CHGVAR converts the character months and teacher number to packed with MONMSG
   CPF0818 (lines 48-54).
4. The period bounds are built: &FRDATE = From month day 01, &TODATE = To month
   day 31; &SELCON = `(SCLASD *LE (<To date>)) *AND (SCLAED *GE (<From date>))`
   (lines 55-63).
5. OVRDBF SGMCLS SHARE(*YES); OPNQRYF FILE((SGMCLS)) QRYSLT(&SELCON)
   MAPFLD((SCLASD 'SGMCLS/SCLASD')) opens the active-during-period class view
   (lines 65-67).
6. CLRPFM WRKDBT; CALL SST791 PARM(&TCHN) -- extract the class set into WRKDBT
   (reads the school set WRKDLC and course set WRKDPT per the staged comment);
   DLTOVR SGMCLS; CLOF (lines 70-73).
7. CLRPFM WRKSSN; CALL SST788 PARM(&FRYM &TOYM &TCHN &INACT) (lines 75-76).
8. If &REP1 = 'X' (lines 78-87): OPNQRYF over WRKSSN KEYFLD((SSNSCT)(SSNTCH)
   (SSNCMM)(SSNCSM)(SSNUSM)(SSNSTR)(SSNCLN)) OPNID(WRKSSN1); OVRPRTF SST789RP and
   SST789R2 (PAGESIZE(*N 180) CPI(12)); CALL SST789 PARM(&FRYM &TOYM); CLOF.
9. If &REP2 = 'X' (lines 90-97): OPNQRYF KEYFLD((SSNSCT)(SSNTCH)(SSNBNM)(SSNCSM)
   (SSNCSM)) OPNID(WRKSSN2); OVRPRTF SST790RP (PAGESIZE(*N 180) CPI(12)); CALL
   SST790 PARM(&FRYM &TOYM); CLOF.
10. END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT (lines
    99-104).

### 3.8 SST788 -- Monthly Active/Dropout Aggregation

For the batch run (called with From month, To month, teacher number,
include-inactive flag):

1. Any remaining WRKSSNL2 records are deleted (lines 59-64).
2. The current date with century is resolved (DAT508/DAT507) for the teacher
   quit-date test (lines 66-74).
3. Per class in the extracted set (WRKDBT loop, lines 80-185): the class end month
   + 1 is computed from the class actual end date (WSMCED), with the month-12
   rollover (add 88) (lines 84-92).
4. Per month From..To (lines 98-181), STREND (lines 414-442) maintains: the
   current-month window (day 01..day 31) and the current-month 15th (WDATE); from
   the 2nd month, also the previous-month window and the previous-month 15th
   (WXSTRD/WXENDD/WDATE2).
5. Dropout count (lines 104-145, only for the 2nd month onwards): the class
   movement records (SSTMTML2 by class number) are read; a record counts when the
   class has not ended before the month (class end month + 1 >= month), the
   previous-month window exists, and the enrolment END date (SSMCED) falls within
   the previous month's day 01..day 31. Records with a zero end date, a start
   equal to the end, or a start after the end of the counted month are skipped.
   When the student's end month equals the class's actual end month, only exit
   transactions 26 (TRM) and 25 (TFR) count (the 28/04/06 rule). If at least one
   record qualified, the teacher in charge around the 15th of the PREVIOUS month
   is resolved (GETCL2, lines 245-291) and, if found, the count is written
   (WRTSSN).
6. Active count (lines 149-178): the same records are read again; a record counts
   when the enrolment span (SSMCSD..SSMCED; zero end date treated as 99999999)
   overlaps the current month's day 01..day 31. Records with a start equal to the
   end, or a start after the end of the month, are skipped. If at least one
   record qualified, the teacher in charge around the 15th of the CURRENT month is
   resolved (GETCLS, lines 193-241) and, if found, the count is written.
7. Teacher attribution (GETCLS/GETCL2): the class-teacher assignments (SGMCLJL1 by
   class) are read; an assignment is accepted when its range covers the 15th of
   the referenced month. When a teacher number was requested, only the assignment
   to that teacher is accepted (no master check). Otherwise the teacher must exist
   in STCMST, must not be skipped by the include-inactive rule (flag 'N' AND quit
   date set AND quit date before today -> skip), and the teacher's school must be
   in the school set (WRKDLC); otherwise the assignment is not accepted and no row
   is written for that class/month.
8. Row write (WRTSSN, lines 295-343): the row is keyed by store, class number, and
   teacher; on update only the count (and assignment) fields change. On insert the
   row carries: store (SSNSTR), class number (SSNCLN), class commencement month
   (SSNCMM = class actual start date / 100) and start date (SSNASD), the course
   unit (SGMCCU by course unit number: SSNUNM/SSNCNM/SSNUSM) and the course (SGMCCT
   by course code: SSNBNM/SSNSBS/SSNCAT/SSNSCT = teacher's school/SSNCSM), and the
   teacher (SSNTCH) with the accepted assignment's start date (SSNSSD), teacher id
   (SSNSTH) and day part (SSNDAY).
9. Count placement (MOVVAL, lines 447-509): for month N (1..15) the active count
   goes to SSN00N and the dropout count to SSN02N; months beyond 15 of the period
   are not represented (the work file has 15 count columns per dimension).

---

## 4. Logical Application Structure

```
SST787CL (CL controller)
 |-- MBRGET             Work-file member name
 |-- ADDMBR             Create WRKDPT / WRKDLC members
 |-- OVRDBF             Override WRKDPT / WRKDLC to the member
 |-- SST787             Selection screen (9 params, returns cancel code)
 |-- [only on success]
 |    |-- MENU16         Resolve print job queue (option 9322)
 |    |-- SBMJOB         Submit SST788JQ as job SST788JQ (optionally scheduled)
 |    |-- MSGJOBQ        Job message 'SST788JQ'
 |-- [on CANCEL]
 |    |-- ZAPMBR WRKDLC / WRKDPT
 |-- END: DLTOVR *ALL

SST788JQ (batch driver, submitted job)
 |-- MENU16             Re-resolve job queue (result unused)
 |-- ADDMBR / ADDLFMBR  Create WRKDBT / WRKSSN / WRKSSNL2 members
 |-- OVRDBF             Override all five work files to the member
 |-- OVRDBF SGMCLS; OPNQRYF where class active during period (SCLASD/SCLAED)
 |-- CLRPFM WRKDBT; CALL SST791 PARM(&TCHN)        [Not staged]
 |-- CLRPFM WRKSSN; CALL SST788 PARM(&FRYM &TOYM &TCHN &INACT)
 |-- [REP1] OPNQRYF (SSNSCT SSNTCH SSNCMM SSNCSM SSNUSM SSNSTR SSNCLN); OVRPRTF SST789RP/SST789R2; CALL SST789  [Not staged]
 |-- [REP2] OPNQRYF (SSNSCT SSNTCH SSNBNM SSNCSM SSNCSM); OVRPRTF SST790RP; CALL SST790            [Not staged]
 |-- END: DLTOVR *ALL; ZAPMBR x5

SST787 internals
 |-- SCRN1              Selection screen (single record, KEEP/BLINK)
 |-- Cmd01              Cancel
 |-- Cmd02              Multi school (SST632)
 |-- Cmd04              Multi course unit (SST633)
 |-- Cmd07              Accept -> WRTDTA -> "ACCEPT"
 |-- Enter              Validation chain
 |-- Validation references
 |    |-- TBLSTR        School master (existence + name)
 |    |-- SGM527        School authority (active; SCHUAL use commented out)
 |    |-- STCMST        Teacher master (existence + name + own school)
 |    |-- SGMCCUL1      Course unit lookup (existence + description + unit number)
 |    |-- SGM525 / DAT506 / DAT507   Month validity / year range / conversion
 |    |-- DAT505 / IDATE / DATCHG    Run-at date validity and conversion
 |    |-- DATE10 / DATGET            Current date with century (INIT)
 |-- WRTDTA             Write school set (WRKDLC) and course set (WRKDPT)
 |    + all-authorised-schools loop (TBLSTR + SGM527) when school blank
 |    + all-course-units loop (SGMCCUL1) when course blank

SST788 internals
 |-- WRKDBT             Extracted class set (per-run member)
 |-- WRKDLC             School set (school-scope test for teachers)
 |-- SSTMTML2           Student class movement (active + dropout counting)
 |-- SGMCLJL1           Class teacher assignment (GETCLS / GETCL2)
 |-- STCMST             Teacher master (existence, quit date, school)
 |-- SGMCCU / SGMCCT    Course unit + course code (row content)
 |-- WRKSSNL2           Aggregation rows (per-run member, logical)
 |-- Subroutines        GETCLS, GETCL2, WRTSSN, INTDTL, STREND, MOVVAL
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module; SST787CL allocates per-run members (WRKDPT, WRKDLC)
   and opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, optional teacher with the include-inactive flag, active
   months From/To -- both mandatory, no default, two report checkboxes, optional
   run-at date-time). Every Enter re-runs the full validation chain.
3. Cmd07 (Accept) writes the school set (single school, or all authorised schools)
   and the course set (single unit, or all units) to WRKDLC/WRKDPT and returns
   success; the controller resolves the job queue (menu option 9322) and submits
   SST788JQ under job name SST788JQ (immediately or scheduled).
4. In batch, the driver filters the class master to classes active during the
   period, extracts the class set (SST791, not staged), aggregates the monthly
   active/dropout counts per class and teacher (SST788), prints the selected
   reports, and cleans up all members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Enrolment and Dropout By Active Mth] --> B[SST787CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST787]
    B --> C[SST787: resolve user number, open SCRN1 with months blank]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists and authorised, course unit exists, teacher valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid, ordered, span within 12, include-inactive flag valid?}
    J -- no --> I
    J -- yes --> K{At least one report marked X?}
    K -- no --> I
    K -- yes --> L{Run at date/time valid, not in future?}
    L -- no --> I
    L -- yes --> M[Write selections: schools to WRKDLC, course units to WRKDPT, return ACCEPT]
    M --> N[Controller: look up job queue via MENU16 option 9322]
    N --> O{Run at date entered?}
    O -- yes --> P[SBMJOB SST788JQ scheduled at given date/time]
    O -- no --> Q[SBMJOB SST788JQ immediately, job name SST788JQ]
    P --> R[SST788JQ: create batch members, OPNQRYF SGMCLS where class active during period]
    Q --> R
    R --> S[SST791: extract class set to WRKDBT using teacher, school and course sets]
    S --> T[SST788: per class per month count active and previous-month dropouts, attribute teacher, write WRKSSN]
    T --> U{Report 1 selected?}
    U -- yes --> V[Sort WRKSSN by school, teacher, class mth, course, unit, store, class; print SST789 via SST789RP/SST789R2]
    U -- no --> W{Report 2 selected?}
    V --> W
    W -- yes --> X[Sort WRKSSN by school, teacher, course base, course name; print SST790 via SST790RP]
    W -- no --> Y[Cleanup: remove overrides, zero all five work members]
    X --> Y
```

---

## 6. Decision Logic

### 6.1 Single vs Multi Selection

Each of school and course unit has two modes: a single keyed value (validated and
used directly) or a multi-selection via SST632/SST633 (field cleared, shown as
"Multi-selected", write-protected; the set lives in the per-run work files). The
multi-select flags (MTRNUM/MCRSEU) gate the screen validation (indicators 22/24)
only -- unlike the Dropout Report sibling, they are not returned to the controller
and not passed to the batch driver; the batch works from the work file contents.

### 6.2 All-Authorised vs Keyed Selection

When no school is keyed (and no multi-selection made), the screen's selection write
loops the School Master and inserts every school for which SGM527 authorises the
signed-in user -- the all-schools set is authority-filtered. When no course unit is
keyed, the FULL course unit register (SGMCCUL1) is written -- the course dimension
is not authority-filtered in this module.

### 6.3 Teacher vs No Teacher, and the Inactive Flag

When a teacher number is entered it must exist (STCMST); it auto-fills the school
field when the school is blank; and it forces the include-inactive-teacher flag to
'Y'. In batch, a requested teacher is attributed directly (SCJTCH = requested
number, no master check); otherwise the assignment's teacher must exist, must not
be a quit teacher when the flag is 'N', and must belong to a school in the school
set.

### 6.4 Month Span Decision

Two months interact: both mandatory (no default), To >= From, and the normalised
difference (To - From, minus 88 while the raw difference exceeds 88) must not be
greater than 12. The enforced maximum period is a 12-month difference (the message
text says "13 months" -- a known text/behaviour mismatch). There is no As At month
in this module.

### 6.5 Report Mix

Two report checkboxes are independent: any non-empty combination can be run. The
print calls are each guarded by their own flag; both reports additionally use
OPNQRYF sorted views over WRKSSN (WRKSSN1/WRKSSN2). The class filter, extraction,
and aggregation are NOT gated by the report flags -- they run for any combination.

### 6.6 Immediate vs Scheduled Submission

The presence of a Run at Date (with its time) switches SBMJOB from immediate to
SCDDATE/SCDTIME-scheduled. Both paths use the same job name (SST788JQ) and queue.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Screen open | SCRN1 displayed, months blank | Program start | Any user action |
| Multi-school mode | School field write-protected, set in work file | SST632 returns multi-select | Return to menu |
| Multi-course mode | Course unit field write-protected, set in work file | SST633 returns multi-select | Return to menu |
| Validation failure | Error line set, field highlighted | Any failed Enter check | Next user action |
| Selection written | WRKDLC/WRKDPT populated, success code returned | Valid Cmd07 | Controller submission |
| Cancelled | Cancel code "CANCEL  ", no job | Cmd01 | Controller cleanup |
| Job running (batch) | SST788JQ executing the batch driver | SBMJOB | Job completion + cleanup |

---

## 8. Business Rules

The full Business Rules content of the companion document
(SST787-Business-Rules-Wiki.md, section "4. Business Rules") is embedded below.
Rules are numbered BR-001 through BR-021; each carries its Source evidence line.
## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST787CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program resolves the signed-in user profile to an internal user number
(MENUPRF) used for the school authorization checks (SGM527), and reads the system
control record (MENUCTL) for the screen header/footer.

Source: SST787CL.CLP (no RTVUSRPRF/SGM580/GETUSR statements); SST787.RPG lines 45-53
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a member name (MBRGET) and
creates members in the work files WRKDPT and WRKDLC, then overrides both files to that
member. The same member name is passed to the batch driver, which additionally creates
members in WRKDBT and WRKSSN plus a logical member over WRKSSN (WRKSSNL2). On cancel
(Cmd01 path), the controller zeroes the WRKDLC/WRKDPT members; on any exit, all file
overrides are removed. The batch driver zeroes all five of its members at the end.

Source: SST787CL.CLP lines 36-40, 83-86; SST788JQ.CLP lines 38-45, 99-104.

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens the school multi-selection program SST632; Cmd04
(Multi Course Unit) opens the course unit multi-selection program SST633. When either
returns "multi-selected" (flag 'Y'), the single school field is cleared and shown as
write-protected with the "Multi-selected" label (DSC,3); the selections are held by
those programs in the per-run work files. Unlike the sibling Dropout Report module,
the multi-select flags are NOT returned to the controller and are not passed to the
batch driver -- the batch works from the contents of the work files only.

Source: SST787.RPG lines 67-96 (Cmd02/Cmd04 handlers; MTRNUM/MCRSEU local flags;
SETON 22/24 write-protect; UNLCK WRKDPT); SST787CL.CLP line 42-45 (no MSTR/MCRSEU
parameters).

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is entered (not multi-selected, not blank), it
must exist in the School Master (TBLSTR); the school name is then displayed. If it
does not exist, "School base selected does not exist." is shown and the field is
highlighted. When it exists, the user must also be authorised for the school: the
school authorization check SGM527 (internal user number + store number) returns 'Y'
(OK) or 'N' (not authorised); a rejection shows "You are not authorised to access
this school." and highlights the field. When no school is keyed, the name line shows
"(Blank = all authorised schools)" and the accepted selection writes every school the
user is authorised for (see BR-012). The per-store sales-team/staff check (SCHUAL
chain) that was part of the 240212 change is present in the source but commented out;
the SGM527 check itself is active.

Source: SST787.RPG subroutine CHKSTR lines 447-481 (WTRNUM IFEQ *ZEROS -> DSC,2 hint;
WTRNUM CHAIN TBLSTR, not found -> ERR,1, indicator 21; found -> name + CALL SGM527,
OUTCDA 'Y' -> OK, else ERR,15, indicator 21; lines 465-466 CHAIN SCHUAL commented).

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit is entered (not multi-selected, not blank), it
must exist in the course unit lookup (SGMCCUL1 keyed by the 8-character course unit
name); the description is then displayed. If it does not exist, "Course unit selected
does not exist." is shown and the field is highlighted. When blank, the label reads
"(Blank = all)" and the accepted selection writes every course unit in the lookup.
Unlike the Dropout Report module, there is no course-code existence check on the
keyed unit.

Source: SST787.RPG subroutine CHKCRU lines 485-499 (WGUSNM CHAIN SGMCCUL1; not found
-> ERR,2, indicator 23; found -> WGUDSC = SGUDSC).

### BR-006: Teacher Number Is Optional, Must Exist, and Drives the School and the Inactive Flag

**Rule:** When a teacher number is entered, it must exist in the Teacher Master
(STCMST); otherwise "Teacher # is not valid." is shown and the field is highlighted.
When it exists, the teacher's full name is resolved (ARR004 from the first/last/other
name parts). If no school was entered, the teacher's own school (STCSTR) is used as
the school value. When a teacher number is entered, the Include Inactive Teacher flag
MUST be 'Y' -- "Include inactive tchr must be 'Y' if tchr# is entered." (see BR-009).
In batch, the teacher number restricts the counting to that teacher only (see BR-017).

Source: SST787.RPG lines 101-119 (WTCNUM CHAIN STCMST, not found -> ERR,20, indicator
29; found -> WTRNUM = STCSTR when WTRNUM is 0; CALL ARR004 -> WTCNAM).

### BR-007: Active Month From and To Are Mandatory and Validated

**Rule:** The Active Month From and Active Month To fields (YYYYMM) must not be
blank; they are NOT defaulted to the current month (the screen opens with both blank).
Each must be a valid calendar month (SGM525: "Commencement month must be in YYYYMM
format." / "Commencement month to must be in YYYYMM format.") and within the allowed
year range (DAT506: its own message). Failures highlight the corresponding field.

Source: SST787.RPG lines 121-197 (WFRYM IFEQ *ZERO -> ERR,9; DAT507 first-day
conversion; SGM525 -> ERR,10; DAT506; WTOYM IFEQ *ZERO -> ERR,16; SGM525 -> ERR,17;
DAT506); INIT subroutine lines 503-540 (no WFRYM/WTOYM defaulting).

### BR-008: Month To Must Be After Month From, and the Span Is Capped

**Rule:** The To month must be >= the From month ("Commencement month to must be
>=Commencement month from."). The difference between the two months (normalised for
year rollover by subtracting 88 whenever the raw difference exceeds 88) must not be
greater than 12; otherwise "Months difference must not be greater than 13 months."
is shown. The message text ("13 months") and the enforced limit (difference greater
than 12) are inconsistent -- the largest accepted difference is 12.

Source: SST787.RPG lines 199-213 (WTOYM IFLT WFRYM -> ERR,18; WMDIFF = WTOYM - WFRYM;
DOWGT 88: WMDIFF = WMDIFF - 88; WMDIFF IFGT 12 -> ERR,14).

### BR-009: Include Inactive Teacher Must Be Y/N, and Y When a Teacher Is Entered

**Rule:** The Include Inactive Teacher field accepts only 'Y' or 'N'; anything else
shows "Include inactive teacher flag must be 'Y' or 'N.'" If a teacher number IS
entered and the flag is 'N', "Include inactive tchr must be 'Y' if tchr# is
entered." is shown (an explicitly requested teacher is always included, so
excluding inactive teachers is meaningless in that case). When the flag is 'N',
batch counting skips class-teacher assignments to teachers who have a quit date in
the past (unless the teacher number was explicitly requested).

Source: SST787.RPG lines 216-228 (WTCNUM IFNE *ZERO AND WINACT ANDEQ 'N' -> ERR,22;
WINACT neither 'Y' nor 'N' -> ERR,21; indicator 26); SST788.RPG GETCLS/GETCL2 lines
219-224 / 269-274 (WINACT 'N' AND STQDAT > 0 AND STQDAT < SYSDAT -> assignment
skipped).

### BR-010: At Least One Report Must Be Selected

**Rule:** Report checkboxes 1 and 2 each accept only 'X' (selected) or blank. At
least one must be 'X'; otherwise "At least one report must be selected." is shown
and both boxes are highlighted (indicator 28). The declared message "Please use 'X'
only" (ERR,4) is not placed on the error line in the staged source.

Source: SST787.RPG lines 230-238 (WREP1 IFNE 'X' AND WREP2 ANDNE 'X' -> SETON 28,
ERROR = ERR,3); ERR array line 552.

### BR-011: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** The Run at Date (DD/MM/YYYY, 8-digit) and Run at Time (HH:MM:SS, 6-digit)
are both optional but must be given together. When given: the date must be a valid
system date (DAT505 century handling, IDATE format check, DAT506 year-range check)
and must not be later than the current system date; the time must be non-zero, within
00:00:00..23:59:59, with minutes and seconds not above 59; and if the date is today,
the time must not be earlier than the current system time.

Source: SST787.RPG lines 245-350 (run date/time validation block, tag SKIP,
indicators 31/32).

### BR-012: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** When all validations pass and the user presses Cmd07 (Accept Selections),
the program writes the selection set to the work files and returns "ACCEPT" to the
controller. School set into WRKDLC: the single keyed school (chain-update -- written
when the key is not already present); or, when no school is keyed, every school in
the School Master for which SGM527 (internal user + store) returns 'Y' is written --
the all-schools loop IS authority-filtered in this module. Course unit set into
WRKDPT: the single keyed course unit (resolved to its course unit number, with the
department/class fields zeroed); or, when blank, EVERY record of the course unit
lookup is written. When a multi-selection was made, the corresponding work file
already holds the set chosen in SST632/SST633 and is left untouched.

Source: SST787.RPG WRTDTA lines 367-443 (school branch 369-404: WTRNUM<>0 ->
chain/write; WTRNUM=0 -> SETLL/READ TBLSTR loop, CALL SGM527 per store, OUTCDA 'Y'
-> chain/write; course branch 408-442: WGUSNM<>blank -> single write; blank ->
SGMCCUL1 all-loop write); line 355-357 (KG -> EXSR WRTDTA, CANCOD 'ACCEPT').

### BR-013: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Pressing Cmd01 (Return) at any time sets the cancel code "CANCEL" and
returns to the controller, which zeroes the WRKDLC and WRKDPT members allocated for
the run, removes all file overrides, and ends without submitting any job.

Source: SST787.RPG lines 61-64 (*INKA -> CANCOD 'CANCEL', GOTO ENDPGM);
SST787CL.CLP lines 47-49, 83-86 (END1: ZAPMBR x2; END: DLTOVR *ALL).

### BR-014: The Batch Job Runs in a Named Job Queue from Menu Option 9322

**Rule:** The controller looks up menu control option 9322 (via MENU16) to obtain
the print job queue name, converts the months and teacher number to character form,
then submits SBMJOB CALL SST788JQ under job name SST788JQ. When a Run at Date/Time
was entered (run date non-zero), the job is scheduled with that date/time
(SCDDATE/SCDTIME); otherwise it is submitted immediately. A message is raised for
the job via MSGJOBQ with the job name 'SST788JQ'.

Source: SST787CL.CLP lines 55-59 (CHGVAR 9322, MENU16), 62-64 (conversions),
66-73 (schedule branch), 77-80 (SCREEN1 immediate branch), 73/80 (MSGJOBQ).

### BR-015: The Batch Class Filter Is "Class Active During the Period"

**Rule:** In batch, the driver builds the selection condition
`(SCLASD *LE <To date>) *AND (SCLAED *GE <From date>)` (To date = To month day 31,
From date = From month day 01) and opens the Class Master (SGMCLS) through a query
file on that condition. A class therefore qualifies when it actually started on or
before the end of the period AND has not ended before the start of the period -- i.e.
it was active at some point during the period. This differs from the sibling
"By Comm. Month" module, which requires the class to have STARTED inside the period.
The query view carries the class actual start date field (mapped SGMCLS/SCLASD).

Source: SST788JQ.CLP lines 55-58 (&FRDATE = FRYM*100+01, &TODATE = TOYM*100+31),
61-63 (&SELCON), 65-67 (OVRDBF SGMCLS, OPNQRYF QRYSLT MAPFLD).

### BR-016: Monthly Active and Dropout Counts per Class and Teacher

**Rule:** For each class in the extracted class set, the aggregation program counts,
for each month from the From month through the To month:

- **Active count:** a student record (from the student class movement file, read by
  class) is active in month N when the enrolment span (start date SSMCSD, end date
  SSMCED; a zero end date is treated as 99999999, i.e. still enrolled) overlaps the
  window day 1..day 31 of month N. Records where start equals end are skipped, as
  are records that start after the end of month N.
- **Dropout count (from the 2nd month of the period only):** the first month of the
  period has NO dropout count (by design, per the program header note "1st month: No
  dropout count (student trm in prev mth)"). From the 2nd month onwards, a student
  record counts as a dropout for month N when the class has not ended before month N
  (class actual end month + 1 >= month N), and the enrolment END date falls within
  day 1..day 31 of the PREVIOUS month (N-1). Records where start equals end are
  skipped, as are records that start after the end of month N.
- **Class-end special case:** when the student's end month equals the class's actual
  end month, only exit transactions 26 (TRM) and 25 (TFR) are counted as dropouts --
  other exit types are skipped. This implements the 28/04/06 change "Check for
  student Trm/Tfr out of the class for the last month (especially individual)".
- **Teacher attribution:** for each month with a non-zero count, the class-teacher
  assignment effective around the 15th of the counted month is resolved (current
  month for the active count, previous month for the dropout count); if no teacher
  is found, no row is written for that class/month at all.
- **Output row:** one row per school/class/teacher in the aggregation work file,
  with the active count placed in month column N (columns 1-15) and the dropout
  count in column N+20 (columns 21-35). The row carries the class start month and
  date, the course unit name/description, the course code fields (base number,
  sub-base, category, course name), and the teacher's school.

Source: SST788.RPG header note lines 20-24; main loop lines 80-185 (dropout pass
104-145 with N IFGE 2 gate, previous-month window, WSSNYM IFEQ WCLNYM / SMTXTX 26/25
special case; active pass 148-178); GETCLS lines 193-241, GETCL2 lines 245-291;
WRTSSN lines 295-343; MOVVAL lines 447-509; STREND lines 414-442; class-end
computation lines 84-92.

### BR-017: The Teacher Number Restricts Batch Counting to That Teacher

**Rule:** When a teacher number was entered on the screen, it is passed through the
controller and the batch driver to the aggregation program. In the teacher
attribution lookups (GETCLS for active months, GETCL2 for dropout months), an
assignment to any other teacher is ignored and only the assignment to the requested
teacher (SCJTCH = teacher number) is accepted -- the active-status and school-set
checks do not apply to an explicitly requested teacher. When no teacher number was
entered, the assignment's teacher must exist in the Teacher Master, must not be
skipped by the include-inactive-teacher rule (BR-009), and the teacher's school must
be in the school selection set (WRKDLC); otherwise the assignment is not accepted.

Source: SST788JQ.CLP lines 71, 76 (CALL SST791 PARM(&TCHN); CALL SST788 PARM(&FRYM
&TOYM &TCHN &INACT)); SST788.RPG GETCLS lines 205-231 and GETCL2 lines 257-281
(WTCHN IFNE 0 -> SCJTCH ANDEQ WTCHN -> SETON 52, LEAVE; else STCMST chain +
WINACT/STQDAT check + STCSTR CHAIN WRKDLC).

### BR-018: Report 1 Prints Active & Dropout Count By Teacher

**Rule:** When report 1 is selected, the batch driver creates a sorted view of the
aggregation work file ordered by school, teacher, class start month, course name,
course unit name, store, and class number; overrides the printer files SST789RP and
SST789R2 (180 lines, 12 CPI); and runs print program SST789 with the From and To
months. The exact layout is Unable to determine from source code (SST789 not staged).

Source: SST788JQ.CLP lines 78-87 (REP1 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNCMM)
(SSNCSM)(SSNUSM)(SSNSTR)(SSNCLN); OVRPRTF SST789RP/SST789R2; CALL SST789).

### BR-019: Report 2 Prints Summary Of Active & Dropout By Teacher, Course

**Rule:** When report 2 is selected, the batch driver creates a sorted view of the
aggregation work file ordered by school, teacher, course base number, and course
name (the course name key is listed TWICE in the staged driver -- the intended second
key is probably the course unit name), overrides the printer file SST790RP (180
lines, 12 CPI), and runs print program SST790 with the From and To months. The exact
layout is Unable to determine from source code (SST790 not staged).

Source: SST788JQ.CLP lines 90-97 (REP2 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNBNM)
(SSNCSM)(SSNCSM); OVRPRTF SST790RP; CALL SST790).

### BR-020: Class Extraction Is Delegated to SST791 (Not Staged)

**Rule:** After the query view on the Class Master is open, the driver clears the
class work file (WRKDBT) and calls SST791 with the teacher number to extract the
class set, reading the school selection (WRKDLC) and course selection (WRKDPT) work
files (per the staged comment). The record layout of WRKDBT is proven by usage in
SST788: store (WTRNUM), class number (WCLNUM), class actual start date (WSMCSD),
class actual end date (WSMCED), course unit number (WITEMN). What SST791 writes for
an open-ended class end date is Unable to determine from source code (SST791 not
staged).

Source: SST788JQ.CLP lines 69-73 (comment "Extract Class master recs into WRKDBT
(Read WRKDLC,WRKDPT)", CLRPFM WRKDBT, CALL SST791 PARM(&TCHN), DLTOVR SGMCLS,
CLOF); SST788.RPG field usage (WSMCED line 84, WSMCSD line 318, WITEMN line 320,
WTRNUM line 314, WCLNUM lines 106/150).

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch driver, all file overrides are removed and the
members in WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, and WRKDPT are zeroed (ZAPMBR). Before
counting, any records already present in the WRKSSNL2 member are deleted so a
re-run starts clean.

Source: SST788JQ.CLP lines 99-104 (END: DLTOVR *ALL; ZAPMBR x5); SST788.RPG lines
59-64 (SETLL/READ/DELET loop over WRKSSNL2).

---


---

## 9. User Stories

The full content of the companion document (SST787-User-Stories.md) is embedded below.


**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Enrolment &
Dropout By Active Mth module (SST787CL/SST787/SST788/SST788JQ) from the perspective
of the people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review them
without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Enrolment & Dropout By Active Mth |
| Primary Program | SST787 |
| Controller | SST787CL |
| Screen File | SST787FM (SCRN1) |
| Batch Driver | SST788JQ (job name SST788JQ) |
| Batch Aggregation | SST788 (monthly active/dropout counts); SST791 (class extraction, not staged) |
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
| Reporter | An authorised staff user who runs active (enrolment) and dropout reports by active month for management review |
| System (batch) | The unattended batch job that extracts the class set, counts active and dropout students per month, and prints the selected reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the active-month period, school, course unit, teacher, and reports

**As a** Reporter
**I want to** choose the active-month period (From and To, YYYYMM), a school, a
course unit, an optional teacher (with an include-inactive-teacher flag), and which
of the two reports to produce
**so that** the batch job produces exactly the enrolment/dropout view I need.

**Acceptance criteria:**

1. When I open the screen, the Active Month From and Active Month To fields are
   blank (no default); I must enter both.
2. I may leave the School field blank; the label then shows "(Blank = all
   authorised schools)".
3. I may leave the Course Unit field blank; the label then shows "(Blank = all)".
4. I may enter a Teacher # (optional). If I do, the Include Inactive Teacher flag
   must be 'Y', and if I left the School blank, the teacher's own school is used.
5. I can mark either or both of the two report boxes with 'X':
   1. Active & Dropout Count By Teacher
   2. Summary Of Active & Dropout By Teacher, Course
6. Every change I make re-validates the screen and displays the resolved school
   name, course unit description, and teacher name next to the fields I have keyed.
7. I cannot proceed until at least one report is marked and all entered values are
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
4. The batch run uses exactly the school and course sets I chose (they are written
   into the per-run work files that the batch reads).

---

## 3. Theme B -- Validation and Errors

### US-003: See clear errors when my selections are invalid

**As a** Reporter
**I want to** see a specific error message and a highlighted field whenever I enter
something invalid
**so that** I can correct my input without guessing what was wrong.

**Acceptance criteria:**

1. A single school that does not exist shows "School base selected does not exist."
   with the school field highlighted.
2. A single school I am not authorised for shows "You are not authorised to access
   this school." with the field highlighted.
3. A single course unit that does not exist shows "Course unit selected does not
   exist." with the field highlighted.
4. A teacher number that does not exist shows "Teacher # is not valid." with the
   field highlighted.
5. Blank From/To months, malformed months (not YYYYMM), or out-of-range years show
   the corresponding "Commencement month ..." message with the field highlighted.
6. If the To month is not after the From month, "Commencement month to must be
   >=Commencement month from." is shown.
7. If the period would span more than a 12-month difference, "Months difference must
   not be greater than 13 months." is shown.
8. An include-inactive-teacher value other than 'Y'/'N' shows "Include inactive
   teacher flag must be 'Y' or 'N.'"; a teacher number entered with the flag 'N'
   shows "Include inactive tchr must be 'Y' if tchr# is entered."
9. If no report box is marked 'X', "At least one report must be selected." is shown.
10. An invalid Run at Date or Time (or a future date, or a time before now for
    today) is rejected with the matching "Invalid Run at Date/Time" message.
11. Errors are shown on the red error line at the bottom of the screen; the screen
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
   configured print job queue immediately under the job name SST788JQ.
3. If I entered a Run at Date and Time, the job is scheduled to start at that
   date/time in the same queue.
4. A message about the submitted job is raised so I can confirm the submission.
5. The print job queue is the one configured for this menu option (control option
   9322); I do not name it on the screen.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the active & dropout reports by teacher and by course

**As a** Reporter
**I want** the background job to extract the classes active during my period and
print each report I selected
**so that** I can review active (enrolment) and dropout counts by teacher, and a
summary by teacher and course, month by month.

**Acceptance criteria:**

1. The batch run considers only classes that were active at some point during my
   From..To period (started on or before the end of the period and not ended before
   the start of the period).
2. For each such class and each month in the period, the run counts the students
   active during that month and, from the second month of the period onwards, the
   students whose enrolment ended in the PREVIOUS month (the first month of the
   period shows no dropout count by design).
3. When a student left in the class's final active month, only termination (TRM) and
   transfer-out (TFR) exits are counted as dropouts for that month.
4. Each counted month is attributed to the teacher assigned to the class around the
   15th of the relevant month; a class/month with no identifiable teacher is not
   listed.
5. Report 1, when selected, produces the active & dropout count by teacher, sorted
   by school, teacher, class commencement month, course, course unit, store, and
   class.
6. Report 2, when selected, produces the summary of active & dropout by teacher and
   course, sorted by school, teacher, and course.
7. All selected reports are printed from the batch job to the configured print
   output.

### US-006: Know that only my authorised schools are processed

**As a** Reporter
**I want** the batch run to be limited to the schools and course units I am
authorised for
**so that** I cannot obtain enrolment/dropout data outside my scope.

**Acceptance criteria:**

1. When no school was selected, only schools for which my user profile passes the
   school authority check are written to the run's school set and therefore
   processed.
2. When no course unit was selected, all course units are used (the course
   dimension is not authority-filtered in this module).
3. In batch, a counted month is attributed to a teacher only when that teacher's
   school is in my school set, unless I explicitly requested that teacher number.
4. The batch never reads or prints data outside those derived sets.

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

1. Before counting, any leftover aggregation records from an earlier run are
   deleted, so a re-run starts clean.
2. When the batch driver completes (after printing the selected reports), all of its
   temporary members are zeroed and its file overrides are removed.

---

## 7. Out of Scope

- Maintenance of the enrolment/termination transactions that produce the counts
  (handled by the enrolment/termination transaction modules).
- Definition of the report column layouts (print programs SST789/SST790 and the
  extraction program SST791 are not staged in this documentation set).
- Management of print job queues (system administration).
- Authorisation model changes (menu access, school and course authorisation
  tables).

---

*End of SST787 User Stories (Business View v2.0)*
*Business behaviour traced to local staged source: SST787CL.CLP, SST787.RPG, SST787FM.DSPF, SST788.RPG, SST788JQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 9A. Embedded ERD (Business View)

The full content of the companion document (SST787-ERD.md) is embedded below.


> **Module:** Enrolment & Dropout By Active Mth (SST787CL / SST787 / SST788 / SST788JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SGMCCU, SGMCCT, STCMST, MENUPRF, MENUCTL, SCHUAL, SGMCLS, SSTMTML2, SGMCLJL1, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2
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

Eleven reference/authorisation files and five per-run work files are accessed by the
SST787 module. The batch first filters the **Class Master** to classes that were
active at some point during the selected From..To period, extracts the matching class
set into a **Class Extraction** work file (SST791, not staged), and then the
aggregation program counts, for each class and each month of the period, the students
active during that month and the students who left in the previous month, attributing
each count to the **Class Teacher Assignment** effective around the 15th of the
relevant month. The results go to the **Aggregation Work** file, which the print
programs read through a sorted view. The **School Selection** (WRKDLC) and **Course
Selection** (WRKDPT) work files carry the user's selection (or, when blank, the
all-authorised-schools / all-course-units set) between the screen program and the
batch.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in the all-authorised-schools write |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; looped for the all-units write |
| Course Unit Register | SGMCCU | Read (batch) | Resolve unit name (SGUSNM) and course code for output rows |
| Course Code | SGMCCT | Read (batch) | Resolve base number, sub-base, category, course name for output rows |
| Teacher Master | STCMST | Read | Keyed-teacher validation (screen); name parts (ARR004); teacher's school (STCSTR); quit date (STQDAT) |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| School Authorization | SCHUAL | (commented-out use) | Sales team/staff store scope (240212 change); not effective in staged source |
| Class Master | SGMCLS | Read (batch) | OPNQRYF filter: class actual start <= To date AND class actual end >= From date |
| Student Class Movement | SSTMTML2 | Read (batch, by class) | Per-student class enrolment spans (start/end dates, entry/exit transactions, exit reason) |
| Class Teacher Assignment | SGMCLJL1 | Read (batch, by class) | Teacher in charge per date range; used to attribute each counted month |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or all-authorised) schools for the run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or all) course units for the run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set (store, class number, class start/end dates, course unit number) |
| Aggregation Work | WRKSSN | Read-write (per-run member) | One row per school/class/teacher with 15 active-month and 15 dropout-month count columns |
| Aggregation View | WRKSSNL2 | Read (per-run member, logical) | Sorted views of WRKSSN consumed by the print programs |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_CODE ||--o{ COURSE_UNIT_REGISTER : "codes the unit"
    COURSE_UNIT_REGISTER ||--o{ CLASS_MASTER : "offered in classes"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "has teacher assignments"
    TEACHER_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "teaches"
    CLASS_MASTER ||--o{ STUDENT_CLASS_MOVEMENT : "enrolment records"
    STUDENT_CLASS_MOVEMENT ||--o{ AGGREGATION_WORK : "counted into"
    CLASS_TEACHER_ASSIGNMENT ||--o{ AGGREGATION_WORK : "attributes counts"
    AGGREGATION_WORK ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_SELECTION : "authorises schools"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_REGISTER : "references"
    CLASS_EXTRACTION }o--o{ CLASS_MASTER : "references"
```

Attribute details are in the Entity Definitions below; only attributes proven by
usage in the staged source are shown.

---

## 3. Entity Definitions

### SCHOOL_MASTER (physical file TBLSTR)

**Business Purpose:** Register of schools/stores.

**Attributes proven by staged usage:** STRNUM (school/store number, key), STRNAM
(school name, displayed on screen). Staged definition: TBLSTR.pf.

### COURSE_UNIT_LOOKUP (physical file SGMCCUL1)

**Business Purpose:** Lookup keyed by the 8-character course unit name; used on the
screen for keyed-value validation (description) and looped in the all-units write.

**Attributes proven by staged usage:** 8-character course unit name (key), SGUDSC
(description displayed on screen), SGUNUM (course unit number written to the course
selection). Staged definition: SGMCCUL1.lf.

### COURSE_UNIT_REGISTER (physical file SGMCCU)

**Business Purpose:** Register of course units keyed by course unit number; read in
batch to resolve the unit name (SGUSNM) and the course code (SGCNUM) carried on the
aggregation rows. Staged definition: SGMCCU.pf.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes; read in batch to resolve base number
(SGBNUM), sub-base (SGBSBS), category (SGBCAT), and course name (SGCSNM) for the
output rows. Staged definition: SGMCCT.pf.

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** teacher number (key), STFNAM/STLNAM/STONAM
(name parts used by ARR004), STCSTR (teacher's school, used for auto-school-fill and
the school-set test), STQDAT (quit date, used by the include-inactive-teacher
rule). Definition not staged.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used by the SGM527 school authorization checks. Staged definition: MENUPRF.pf.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Staged
definition: MENUCTL.pf.

### SCHOOL_AUTHORIZATION (physical file SCHUAL)

**Business Purpose:** Sales team/staff store-scope table introduced by the 240212
change. The F-spec and the chain statements referencing it are COMMENTED OUT in the
staged source, so the effective school scope is set by SGM527 alone. Staged
definition: SCHUAL.pf.

### CLASS_MASTER (physical file SGMCLS)

**Business Purpose:** Register of classes. The batch filters it with
`(SCLASD *LE <To date 31>) *AND (SCLAED *GE <From date 01>)` -- classes active at
some point during the period. Staged definition: SGMCLS.pf.

**Attributes proven by staged usage:** SCLASD (class actual start date, used in the
filter and carried to the extraction), SCLAED (class actual end date, used in the
filter; the class end month drives the dropout gate and the TRM/TFR special case).
The key used to open the query view is Unable to determine from source code (query
created in the staged driver with OPNQRYF; SGMCLS definition staged).

### STUDENT_CLASS_MOVEMENT (physical file SSTMTML2, logical over SSTMTM.pf)

**Business Purpose:** One record per student per class; the enrolment span is what
the aggregation counts.

**Attributes proven by staged usage:** SSMCSD (student start date), SSMCED (student
end date; zero = still enrolled, treated as 99999999), SMTETX (entry transaction),
SMTXTX (exit transaction; 26 = TRM, 25 = TFR in the class-final-month rule), SMTRSN
(exit reason). Staged definition: SSTMTML2.lf over SSTMTM.pf.

### CLASS_TEACHER_ASSIGNMENT (physical file SGMCLJL1, logical over SGMCLJ)

**Business Purpose:** Teacher assigned to a class over a date range; the assignment
covering around the 15th of the counted month receives the count. Staged
definition: SGMCLJL1.lf (base file SGMCLJ not staged).

**Attributes proven by staged usage:** SCJSDT (assignment start date), SCJEDT
(assignment end date), SCJTCH (assigned teacher number).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run temporary member holding the selected schools -- the
single keyed school, the multi-selected set, or (when blank) the all-authorised set
written by the screen after SGM527 passes per school. Staged definition: WRKDLC.pf.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run temporary member holding the selected course unit
numbers -- the single keyed unit, the multi-selected set, or (when blank) the full
course unit register. Staged definition: WRKDPT.pf.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run temporary member holding the extracted class set.
Record fields proven by SST788 usage: store (WTRNUM), class number (WCLNUM), class
actual start date (WSMCSD), class actual end date (WSMCED), course unit number
(WITEMN). The staged WRKDBT definition carries the header text "School Debtor Trx
File" -- a shared multi-member work file reused across modules; the 08/06/2011 change
added a StudentType field. Populating program SST791 not staged. Staged definition:
WRKDBT.pf (shared).

### AGGREGATION_WORK (physical file WRKSSN)

**Business Purpose:** Per-run temporary member holding one aggregation row per
school/class/teacher, with the 15 active-month count columns (SSN001-SSN015) and
the 15 dropout-month count columns (SSN021-SSN035).

**Attributes proven by usage (sort keys and row content):** SSNSTR (store, from the
class set), SSNSCT (teacher's school, from the accepted assignment), SSNTCH
(teacher), SSNCMM (class commencement month), SSNASD (class actual start date),
SSNCSM (course name), SSNUSM (course unit name), SSNCLN (class number), SSNBNM
(course base number), SSNSSD/SSNSTH/SSNDAY (accepted assignment's start date,
teacher id, day part). Full layout: Unable to determine from source code
(definition not staged).

### AGGREGATION_VIEW (physical file WRKSSNL2)

**Business Purpose:** Logical file over WRKSSN providing the sorted views consumed
by the print programs. Sorted orders proven by the driver's query keys: report 1 --
school, teacher, class commencement month, course name, course unit name, store,
class; report 2 -- school, teacher, course base number, course name (key listed
twice in the staged driver). Definition not staged.

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Basis in Source |
|---|---|---|
| School Master -- Class Master | One school hosts many classes | SGMCLS opened per-run by the batch driver; the query view maps SCLASD |
| Course Code -- Course Unit Register | One course code codes many units | SGMCCU's SGCNUM chained to SGMCCT in SST788 MOVVAL |
| Course Unit Register -- Class Master | One unit offered in many classes | Class set carries course unit number (WITEMN) used to resolve SGMCCU |
| Class Master -- Class Extraction | Extracted classes are a per-run subset | SST791 (not staged) writes qualifying class rows to WRKDBT |
| Class Master -- Class Teacher Assignment | One class has many dated teacher assignments | SGMCLJL1 read by class in GETCLS/GETCL2 |
| Teacher Master -- Class Teacher Assignment | One teacher appears in many assignments | SCJTCH chained to STCMST in the attribution lookups |
| Class Master -- Student Class Movement | One class has many student enrolment records | SSTMTML2 read by class number in the counting loops |
| Student Class Movement -- Aggregation Work | Enrolment records are counted into aggregation rows | Active/dropout counting in SST788 main loop writes WRKSSN |
| Class Teacher Assignment -- Aggregation Work | The effective assignment names the row's teacher | GETCLS (month N) / GETCL2 (month N-1) resolve SCJTCH |
| Aggregation Work -- Aggregation View | View is a sorted read of the same member | WRKSSNL2 logical over WRKSSN; OPNQRYF sorts per report |
| User Profile Preference -- School Selection | One internal user authorises a set of schools | MENUPRF chain at startup; SGM527 per school in the blank-school write |
| School Selection / Course Selection -- Masters | Temporary selections reference master data | WRKDLC from TBLSTR; WRKDPT from SGMCCUL1 on the screen |

Cardinalities beyond what the staged code demonstrates (for example whether a class
can change course unit during its life) are Unable to determine from source code.

---

## 5. Key Design Notes

1. **Per-run member architecture.** Every work file (WRKDLC, WRKDPT, WRKDBT,
   WRKSSN, WRKSSNL2) is a multi-member file; a member name is obtained at start
   (MBRGET), created (ADDMBR / ADDLFMBR), and zeroed at end (ZAPMBR). All programs
   run with file overrides pointing at that member.
2. **The active period is on the class, not the student.** Unlike the sibling
   "By Comm. Month" module (which requires the class to have STARTED inside the
   period), this module selects classes active at any point in the period via the
   OPNQRYF condition on SCLASD/SCLAED; the student-level period logic lives in the
   monthly counting (active window of month N, dropout window of month N-1).
3. **Two count dimensions, one row.** Active counts occupy month columns 1-15 and
   dropout counts columns 21-35 of the same WRKSSN row; the print programs reshape
   them per report.
4. **Teacher attribution has two lookups.** Active months resolve the assignment
   around the 15th of the same month (GETCLS); dropout months do so for the
   PREVIOUS month (GETCL2), because the dropout belongs to when the student left.

---

## 6. Known Gaps and Migration Notes

| Gap / Risk | Detail |
|---|---|
| Extraction program not staged | SST791 absent; the exact WRKDBT population rules (including what end date is written for an open-ended class) are not provable |
| Print programs not staged | SST789, SST790 and printer files SST789RP/SST789R2/SST790RP absent; report columns cannot be modelled |
| Teacher master not staged | STCMST definition not staged; attribute list inferred from usage (STFNAM/STLNAM/STONAM, STCSTR, STQDAT) |
| Work file layouts partial | WRKSSN/WRKSSNL2 layouts inferred from sort keys and column usage only; WRKDBT is a shared multi-member file whose staged definition is titled "School Debtor Trx File" |
| School authorization check commented out | The SCHUAL chain from the 240212 change is present but commented; only SGM527 is effective |
| Duplicate sort key in report 2 | The driver lists the course name key twice for the report 2 view; the intended second key is probably the course unit name |
| Hardcoded job name | The batch job always runs as SST788JQ regardless of report mix |

---

*End of SST787 ERD (Business View v2.0)*
*Entities and attributes traced to local staged source: SST787CL.CLP, SST787.RPG, SST787FM.DSPF, SST788.RPG, SST788JQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School Base (when single value) | Must exist in the School Master (TBLSTR) | "School base selected does not exist." |
| V-002 | School Base (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Course Unit (when single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-004 | Teacher # (when entered) | Must exist in the Teacher Master (STCMST) | "Teacher # is not valid." |
| V-005 | Active Month From | Must not be blank | "Commencement month start from must not be blank !" |
| V-006 | Active Month From | Valid YYYYMM calendar month (SGM525) | "Commencement month must be in YYYYMM format." |
| V-007 | Active Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | Active Month To | Must not be blank | "Commencement month to must not be blank !" |
| V-009 | Active Month To | Valid YYYYMM calendar month (SGM525) | "Commencement month to must be in YYYYMM format." |
| V-010 | Active Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | Month To vs Month From | To must be >= From | "Commencement month to must be >=Commencement month from." |
| V-012 | To - From | Normalised difference must not be greater than 12 | "Months difference must not be greater than 13 months." (text/behaviour mismatch) |
| V-013 | Include Inactive Teacher | Must be 'Y' or 'N' | "Include inactive teacher flag must be 'Y' or 'N'." |
| V-014 | Teacher # + Include Inactive | If a teacher # is entered, the flag must be 'Y' | "Include inactive tchr must be 'Y' if tchr# is entered." |
| V-015 | Report checkboxes | At least one must be 'X' | "At least one report must be selected." |
| V-016 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-017 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search Criteria | Active months From/To, school, course unit, optional teacher # + include-inactive flag, two report flags, optional run-at date/time | Entered on the screen; drives the batch run |
| Per-Run Member | The member name obtained from MBRGET and created in the work files | Allocated at CLP start (WRKDPT/WRKDLC) and batch start (WRKDBT/WRKSSN/WRKSSNL2); zeroed at end/cancel |
| School Set | The WRKDLC member contents (single school, multi-set, or all-authorised loop) | Written on Accept (screen); read by SST791 and by the teacher-scope test in SST788 |
| Course Set | The WRKDPT member contents (single unit, multi-set, or full register) | Written on Accept (screen); read by SST791 |
| Class Set | The WRKDBT member contents written by SST791 (classes active during the period) | Created in batch; input to the aggregation |
| Aggregation Set | The WRKSSN member contents written by SST788 (one row per school/class/teacher with month count columns) | Created in batch; consumed by the print programs |
| Sorted Views | OPNQRYF views WRKSSN1/WRKSSN2 over WRKSSN | Created immediately before each print call |
| Job Submission | SBMJOB of SST788JQ (immediate or scheduled) | Created on Accept; runs in the print job queue |

---

## 12. Database Analysis

### 12.1 TBLSTR -- School Master

Staged definition (TBLSTR.pf). Used: chain by store number for single-school
validation and name (STRNAM) in the screen program; sequential loop in the
screen's selection write (WRTDTA) to build the all-authorised-schools set, with
SGM527 applied per school.

### 12.2 SGMCCUL1 -- Course Unit Lookup

Staged definition (SGMCCUL1.lf). Used: keyed by the 8-character course unit name
for screen validation; SGUDSC (description) and SGUNUM (course unit number)
resolved on screen; the full register is looped in WRTDTA when no course unit was
keyed, writing every unit to the course selection.

### 12.3 STCMST -- Teacher Master

Definition not staged. Used: chain by teacher number for the keyed-teacher
validation (screen); name parts STFNAM/STLNAM/STONAM used by ARR004; STCSTR
(teacher's school) used for the auto-school-fill and the batch school-set test;
STQDAT (quit date) used by the include-inactive-teacher rule (batch).

### 12.4 MENUPRF -- User Profile Preferences

Staged definition (MENUPRF.pf). Used: chain by the signed-in user profile (screen);
internal user number (MENUSR) used by the SGM527 school-authorization checks; 0
when the profile is unknown.

### 12.5 MENUCTL -- System Control

Staged definition (MENUCTL.pf). Used: screen header (CTLCTR) and footer (CTLSCR)
text; read-only.

### 12.6 SCHUAL -- School Authorization

Staged definition (SCHUAL.pf). The F-spec and the chain statements referencing it
(240212 change) are COMMENTED OUT in the staged source; the effective school scope
is set by SGM527 alone. No active read in this module.

### 12.7 SGMCLS -- Class Master

Staged definition (SGMCLS.pf). Used in batch: opened through an OPNQRYF query view
on the condition `(SCLASD *LE <To date>) *AND (SCLAED *GE <From date>)` (classes
active at some point during the period), mapping SCLASD into the view for the
extractor.

### 12.8 SSTMTML2 -- Student Class Movement

Staged definition (SSTMTML2.lf over SSTMTM.pf). Used in batch: read by class
number (SETLL/READ) for the active and dropout counting. Fields in use: SSMCSD
(student start date), SSMCED (student end date; zero = still enrolled, treated as
99999999), SMTETX (entry transaction), SMTXTX (exit transaction; 26 = TRM, 25 =
TFR in the class-final-month rule), SMTRSN (exit reason).

### 12.9 SGMCLJL1 -- Class Teacher Assignment

Staged definition (SGMCLJL1.lf; the base file SGMCLJ is not staged). Used in
batch: read by class number to find the assignment covering the 15th of the
referenced month (current month for the active count, previous month for the
dropout count). Fields in use: SCJSDT (assignment start date), SCJEDT (assignment
end date), SCJTCH (assigned teacher number), SCJSTI (teacher id carried to
SSNSTH), SCJDAY (day part carried to SSNDAY).

### 12.10 SGMCCU -- Course Unit Register

Staged definition (SGMCCU.pf). Used in batch: chained by course unit number
(WITEMN) to resolve SGUNUM, SGCNUM (course code), and SGUSNM (unit name) for the
aggregation rows.

### 12.11 SGMCCT -- Course Code

Staged definition (SGMCCT.pf). Used in batch: chained by the course unit's course
code to resolve SGBNUM (base number), SGBSBS (sub-base), SGBCAT (category), and
SGCSNM (course name) for the aggregation rows.

### 12.12 WRKDLC / WRKDPT -- School and Course Selection

Staged definitions (WRKDLC.pf, WRKDPT.pf). Multi-member work files; the per-run
member carries the selected (or derived) school set and course-unit set between
the screen and the batch programs.

### 12.13 WRKDBT -- Class Extraction

Staged definition (WRKDBT.pf, shared multi-member file; the staged header reads
"School Debtor Trx File" -- the layout for this module's use is what SST791 writes
and SST788 reads: store WTRNUM, class number WCLNUM, class actual start date
WSMCSD, class actual end date WSMCED, course unit number WITEMN; the 08/06/2011
recompile note records an added StudentType field).

### 12.14 WRKSSN / WRKSSNL2 -- Aggregation Rows and View

Definitions not staged. WRKSSN holds one aggregation row per school/class/teacher
with 15 active-month count columns (SSN001-SSN015) and 15 dropout-month count
columns (SSN021-SSN035), plus the descriptive fields documented in section 3.8.
WRKSSNL2 is the logical file (per-run member) over WRKSSN used for the read/write
in SST788; the OPNQRYF query views (WRKSSN1/WRKSSN2) additionally order by the
per-report key fields.

### 12.15 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_CODE ||--o{ COURSE_UNIT_REGISTER : "codes the unit"
    COURSE_UNIT_REGISTER ||--o{ CLASS_MASTER : "offered in classes"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "has teacher assignments"
    TEACHER_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "teaches"
    CLASS_MASTER ||--o{ STUDENT_CLASS_MOVEMENT : "enrolment records"
    STUDENT_CLASS_MOVEMENT ||--o{ AGGREGATION_WORK : "counted into"
    CLASS_TEACHER_ASSIGNMENT ||--o{ AGGREGATION_WORK : "attributes counts"
    AGGREGATION_WORK ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_SELECTION : "authorises schools"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_REGISTER : "references"
    CLASS_EXTRACTION }o--o{ CLASS_MASTER : "references"
```

The full entity overview, per-entity definitions, and relationship descriptions
are in section 9A (Embedded ERD).

---

## 13. Data Flow

```
User entry (SCRN1)
  |  School, Course Unit, Teacher # + Include Inactive flag,
  |  Active Month From/To, Report 1-2 checkboxes, optional Run at Date/Time
  v
SST787 validation chain
  |-- read: MENUPRF (user profile -> internal user number)
  |-- read: MENUCTL (header/footer)
  |-- call: DATGET / DATCHG / DATE10 (screen date with century)     [INIT]
  |-- read: TBLSTR (school existence + name) + call SGM527 (authority) [CHKSTR]
  |-- read: SGMCCUL1 (course unit existence + description)         [CHKCRU]
  |-- read: STCMST (teacher existence + name + own school) + call ARR004
  |-- call: SGM525 / DAT506 / DAT507 (month validity, year range, conversion)
  |-- call: DAT505 / IDATE / DATCHG (run-at date validity and conversion)
  v
Cmd07 Accept
  |-- WRTDTA: write school set to WRKDLC (single, multi, or all-authorised loop)
  |-- WRTDTA: write course set to WRKDPT (single, multi, or full register)
  |-- return success code to the controller
  v
SST787CL
  |-- MENU16 option 9322 -> print job queue
  |-- SBMJOB SST788JQ as job SST788JQ (immediate or SCDDATE/SCDTIME)
  |-- MSGJOBQ 'SST788JQ'
  v
SST788JQ (batch)
  |-- ADDMBR/ADDLFMBR: WRKDBT, WRKSSN, WRKSSNL2; overrides
  |-- OVRDBF SGMCLS; OPNQRYF where (SCLASD <= To date 31) AND (SCLAED >= From date 01)
  |-- CLRPFM WRKDBT; CALL SST791 PARM(&TCHN)  [not staged]
  |      (reads WRKDLC school set, WRKDPT course set; writes WRKDBT class set)
  |-- CLRPFM WRKSSN; CALL SST788 PARM(&FRYM &TOYM &TCHN &INACT)
  |      |-- delete residual WRKSSNL2 records
  |      |-- per class in WRKDBT, per month From..To:
  |      |      read SSTMTML2 by class -> active count (month N window)
  |      |      read SSTMTML2 by class -> dropout count (month N-1 window, N >= 2,
  |      |                              TRM/TFR-only when student end mth = class end mth)
  |      |      resolve teacher (SGMCLJL1 + STCMST + WRKDLC scope) -> WRTSSN
  |      |-- write/update WRKSSN rows (counts in SSN00N active / SSN02N dropout)
  |-- [REP1] OPNQRYF (SSNSCT SSNTCH SSNCMM SSNCSM SSNUSM SSNSTR SSNCLN); OVRPRTF SST789RP/SST789R2; CALL SST789
  |-- [REP2] OPNQRYF (SSNSCT SSNTCH SSNBNM SSNCSM SSNCSM); OVRPRTF SST790RP; CALL SST790
  |-- END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SST787FM)

Display file: 24 x 80, *DS3, CHGINPDFT(CS), MSGLOC(24), KEEP, BLINK, PRINT;
command formats CF01, CF02, CF04, CF07. The DDS record TEXT reads "Event
performance reporting selection screen" (carried over from a sibling module); the
displayed title is program-set.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SST787' | Text | Program id |
| 1,20 | CTLCTR (40A, reverse) | Output | Centred system name (System Control) |
| 1,65-71 | 'Date:' + SCDATE (8Y, underlined yellow, '  /  /    ') | Output | Today's date with century |
| 2,20 | TITLE (40A, reverse) | Output | Screen title; set by the program from TTL,1 ('Enrolment & Dropout By Teacher') |
| 2,65-71 | 'Time:' + TIME (colon edit, underlined yellow) | Output | Current time |
| 4,3 | 'School Base:' label | Text | School prompt |
| 4,16 | WTRNUM (3Y 0, Z edit) | Input | Single school number; highlight/protect indicator 21; write-protected (N22) when multi-selected; hint '(Blank = all authorised schools)' when blank |
| 4,21 | WTRNAM (40A, pink) | Output | Resolved school name or blank hint |
| 6,3 | 'Course Unit:' label | Text | Course unit prompt |
| 6,16 | WGUSNM (8A) | Input | Single course unit name; highlight/protect indicators 23/24; write-protected (N24) when multi-selected; hint '(Blank = all)' when blank |
| 6,26 | WGUDSC (40A, yellow) | Output | Resolved course unit description or blank hint |
| 8,3 | 'Teacher #..:' label | Text | Teacher prompt |
| 8,16 | WTCNUM (5Y 0, EDT4) | Input | Optional teacher number; highlight/protect indicator 29 |
| 8,23 | WTCNAM (40A, blue) | Output | Resolved teacher name (ARR004) |
| 10,3 | 'Active Month From...... :' label | Text | Period prompt |
| 10,29 | WFRYM (6Y 0, EDT4) | Input | From month YYYYMM; highlight/protect indicator 25 (no default -- opens blank) |
| 10,36 | 'To' label | Text | -- |
| 10,39 | WTOYM (6Y 0, EDT4) | Input | To month YYYYMM; highlight/protect indicator 27 (no default -- opens blank) |
| 10,47 | '(YYYYMM)' | Text | Format hint |
| 12,3 | 'Include Inactive Teacher:' label | Text | Flag prompt |
| 12,29 | WINACT (1A) | Input | Include inactive teacher Y/N; highlight/protect indicator 26 |
| 12,32 | '(Y - Yes, N - No)' | Text | Value hint |
| 14,3 | 'Report(s) Include' label | Text | Report section heading |
| 14,22 | '(X)' | Text | Mark hint |
| 14,26 | WREP1 (1A) | Input | Report 1 box; highlight/protect indicator 28 |
| 14,29 | '1. Active & Dropout Count By Teacher' (green) | Text | Report 1 label |
| 15,26 | WREP2 (1A) | Input | Report 2 box; highlight/protect indicator 28 |
| 15,29 | '2. Summary Of Active & Dropout By Teacher,Course' (green) | Text | Report 2 label |
| 18,10 | 'Run at Date.......:' label | Text | Schedule prompt |
| 18,30 | WWRUND (8Y 0, '  /  /    ') | Input | Run-at date DD/MM/YYYY; highlight/protect indicator 31 |
| 18,42 | '(DD/MM/YYYY)' | Text | Format hint |
| 19,10 | 'Run at Time.......:' label | Text | Schedule prompt |
| 19,30 | WRUNTM (6Y 0, '  :  :  ') | Input | Run-at time HH:MM:SS; highlight/protect indicator 32 |
| 19,42 | '(HH:MM:SS)' | Text | Format hint |
| 21,10 | ERROR (60A, red, high intensity) | Output | Validation error message |
| 22,2 | CTLSCR (78A) | Output | Screen footer (System Control) |
| 23,2 | 'Cmd 01 = Return' | Text | Exit |
| 23,26 | 'Cmd 02 = Multi School' | Text | Multi-school selection |
| 23,54 | 'Cmd 07 = Accept Selections' | Text | Accept |
| 24,26 | 'Cmd 04 = Multi Course Unit' | Text | Multi-course selection |

Field highlighting on error: school (21), school-multi (22), course unit (23/24),
teacher (29), include-inactive flag (26), From month (25), To month (27), report
boxes (28), run-at date (31), run-at time (32) -- reverse video with protection.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| 1. Active & Dropout Count By Teacher | WREP1 = 'X' | SST789 print program reading the WRKSSN query view ordered by school (SSNSCT), teacher, class commencement month, course name, course unit name, store, class; OVRPRTF SST789RP and SST789R2 (180 lines, 12 CPI) | Monthly active and dropout counts by teacher and class. Exact layout: Unable to determine from source code (SST789 not staged) |
| 2. Summary Of Active & Dropout By Teacher, Course | WREP2 = 'X' | SST790 print program reading the WRKSSN query view ordered by school (SSNSCT), teacher, course base number, course name (key listed twice in the staged driver); OVRPRTF SST790RP (180 lines, 12 CPI) | Summary of active and dropout counts by teacher and course. Exact layout: Unable to determine from source code (SST790 not staged) |

The batch driver carries the explicit OVRPRTF overrides for all three printer
files (SST789RP, SST789R2, SST790RP); the physical delivery destination of those
printer files is Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST787CL | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST787CL, SST788JQ | Create work-file members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | SST788JQ | Create logical work-file member (WRKSSNL2) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST787CL, SST788JQ | Zero work-file members (cleanup) | Available (staged in _SUBPROGRAMS) |
| SST787 | SST787CL | Selection screen program | This module |
| MENU16 | SST787CL, SST788JQ | Resolve print job queue from control option 9322 | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | SST787CL | Job message for the submitted job | Available (staged in _SUBPROGRAMS) |
| SST632 | SST787 (Cmd02) | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | SST787 (Cmd04) | Multi-course unit selection | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST787 (CHKSTR + WRTDTA) | School access authority check (active) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST787 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST787 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST787, SST788 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SST787 (INIT) | Current date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | SST787 | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | SST787 | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | SST787 | Run-at date century handling | Available (staged in _SUBPROGRAMS) |
| IDATE | SST787 | Run-at date validity check | Available (staged in _SUBPROGRAMS) |
| ARR004 | SST787 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| DAT508 | SST788 | Current date with century (batch) | Available (staged in _SUBPROGRAMS) |
| SST788JQ | SST787CL | Batch job driver | This module |
| SST788 | SST788JQ | Monthly active/dropout aggregation | This module |
| SST791 | SST788JQ | Class extraction | Not found |
| SST789 | SST788JQ | Report 1 print program | Not found |
| SST790 | SST788JQ | Report 2 print program | Not found |

IBM i commands used (not programs): CHGVAR, MONMSG, SBMJOB, OVRDBF, CLRPFM,
OPNQRYF, OVRPRTF, CLOF, DLTOVR, GOTO/CMDLBL.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SST787FM | SCRN1 | Selection screen (fields, checkboxes, schedule, error line) |

---

## 17. Error Handling

Errors are handled with a compile-time message table (ERR, 25 elements, 60
characters each, shown on DSPF line 21 in red; 22 texts defined in the staged
source) and per-field highlight indicators. Three display-string constants
(DSC,1-3) and one title constant (TTL,1) supply the name-field hints and the
screen title. No errors are raised to the operating system; the user corrects and
retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School base selected does not exist." | Single school not in TBLSTR | WTRNUM (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | WGUSNM (23) |
| ERR,3 | "At least one report must be selected." | No report box marked 'X' | WREP1/WREP2 (28) |
| ERR,4 | "Please use 'X' only" | Declared only; never placed on the error line in the staged source | -- |
| ERR,5 | "Invalid Run at Date entered." | Run-at date missing or invalid | WWRUND (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run-at date in the future | WWRUND (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Date/time pairing violated | WRUNTM (32) / WWRUND (31) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range or before now | WRUNTM (32) |
| ERR,9 | "Commencement month start from must not be blank !" | From month blank | WFRYM (25) |
| ERR,10 | "Commencement month must be in YYYYMM format." | SGM525 rejects From month | WFRYM (25) |
| ERR,11 | "Month as at must not be blank !" | Declared only; the screen has no As At month field (vestigial) | -- |
| ERR,12 | "Month as at must be in YYYYMM format." | Declared only; vestigial | -- |
| ERR,13 | "Month as at must be greater than commencement month." | Declared only; vestigial | -- |
| ERR,14 | "Months difference must not be greater than 13 months." | Normalised (To - From) > 12 (text/behaviour mismatch) | WFRYM/WTOYM (25/27) |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school | WTRNUM (21) |
| ERR,16 | "Commencement month to must not be blank !" | To month blank | WTOYM (27) |
| ERR,17 | "Commencement month to must be in YYYYMM format." | SGM525 rejects To month | WTOYM (27) |
| ERR,18 | "Commencement month to must be >=Commencement month from." | To < From | WFRYM/WTOYM (25/27) |
| ERR,19 | "Month as at must be >= commencement month to." | Declared only; vestigial | -- |
| ERR,20 | "Teacher # is not valid." | Teacher not in STCMST | WTCNUM (29) |
| ERR,21 | "Include inactive teacher flag must be 'Y' or 'N'." | Flag not 'Y' or 'N' | WINACT (26) |
| ERR,22 | "Include inactive tchr must be 'Y' if tchr# is entered." | Teacher number entered with flag 'N' | WINACT (26) |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields). Title:
TTL,1 "Enrolment & Dropout By Teacher". The DAT506 year-range message is written
by DAT506 itself into the error line, not from this table.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows ERR,15. Active in this module (the sales-team/staff SCHUAL chain from the same 240212 change is commented out) |
| All-schools authority | In the screen's selection write, when no school is keyed, the School Master loop calls SGM527 per school and writes only authorised schools to WRKDLC |
| Batch school scope | A counted month is attributed to a teacher only when the teacher's school is in the WRKDLC school set, unless the teacher number was explicitly requested |
| Write authority | Screen program writes only to the per-run work files (WRKDLC, WRKDPT); batch programs write only to WRKDBT/WRKSSN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST787CL]
    CLP --> MBRGET[MBRGET member name]
    CLP --> ADDMBR[ADDMBR add members]
    CLP --> MAIN[SST787 main program]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP --> ZAPMBR[ZAPMBR zero members]
    CLP --> JQ[SST788JQ batch driver, job SST788JQ]
    JQ --> ADDLFMBR[ADDLFMBR logical member]
    JQ --> SST791[SST791 class extraction, not staged]
    JQ --> SST788[SST788 monthly aggregation]
    JQ --> PRT1[SST789 report 1, not staged]
    JQ --> PRT2[SST790 report 2, not staged]
    MAIN --> SST632[SST632 multi-school]
    MAIN --> SST633[SST633 multi-course]
    MAIN --> AUTH[SGM527 school authority]
    MAIN --> UTILS[SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004]
    SST788 --> DATE2[DAT508, DAT507]
    SST788 --> FILES[(SSTMTML2, SGMCLJL1, STCMST, SGMCCU, SGMCCT, WRKDLC, WRKDBT, WRKSSNL2)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SST787CL | 1 |
| 2 | MBRGET, ADDMBR, SST787, MENU16, MSGJOBQ, ZAPMBR, SST788JQ | 2 |
| 3 | SST632, SST633, SGM527, SGM525, DAT505-DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004, ADDLFMBR, SST791, SST788, SST789, SST790 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SST787FM screen file] --> RPG[SST787]
    CLP[SST787CL] --> RPG
    CLP --> CHAIN1[MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR]
    RPG --> TBLSTR[(TBLSTR)]
    RPG --> SGMCCUL1[(SGMCCUL1)]
    RPG --> STCMST[(STCMST)]
    RPG --> MENUPRF[(MENUPRF)]
    RPG --> MENUCTL[(MENUCTL)]
    RPG --> WRKS[(WRKDLC, WRKDPT)]
    RPG --> SST632[SST632]
    RPG --> SST633[SST633]
    RPG --> AUTH[SGM527]
    RPG --> UTILS[SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004]
    CLP --> JQ[SST788JQ]
    JQ --> ADDLFMBR[ADDLFMBR]
    JQ --> SGMCLS[(SGMCLS via OPNQRYF)]
    JQ --> SST791[SST791 not staged]
    JQ --> SST788[SST788]
    JQ --> PRT[SST789, SST790 not staged]
    JQ --> WRKB[(WRKDBT, WRKSSN, WRKSSNL2)]
    SST788 --> FILES[(SSTMTML2, SGMCLJL1, STCMST, SGMCCU, SGMCCT, WRKDLC, WRKDBT)]
    SST788 --> DATE2[DAT508, DAT507]
```

Not staged: SST791, SST789, SST790 and their printer files (SST789RP, SST789R2,
SST790RP), the work file definitions WRKSSN/WRKSSNL2, and the teacher master
definition STCMST. All other dependencies are staged.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III and
  OPM CL. Programs reference database files and other programs by simple name
  without library qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file, single record (SCRN1),
  KEEP/BLINK, command-key routing (Cmd01/02/04/07), per-field highlight
  indicators 21-29, 31/32.
- **Data access:** keyed chains for reference lookups; sequential loops for the
  all-authorised-school and all-course-unit writes in the screen's selection
  write; per-class keyed reads of the movement and assignment files in batch;
  OPNQRYF query views over the class master (filter) and the aggregation file
  (sort).
- **Controller pattern:** two-phase controller (member allocation + interactive ->
  job submission). No authentication phase in the staged source; the school
  authorisation checks live in the screen program.
- **Batch pattern:** per-run multi-member work files (MBRGET/ADDMBR/ADDLFMBR/
  ZAPMBR lifecycle), CLRPFM before each extraction/aggregation, OPNQRYF sorted
  views over WRKSSN for both reports, OVRPRTF page/CPI overrides, independent
  print programs per report.
- **Error model:** screen-level compile-time message table with field
  highlighting; DAT506 writes its own message text into the error line.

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

- Moderate: one screen program with a straightforward validation chain and two
  validation subroutines (CHKSTR, CHKCRU); one batch aggregation RPG (SST788)
  with nested per-class/per-month loops, six subroutines, and a 15-way
  indicator/field mapping in MOVVAL; two CL programs (controller and driver) that
  are mostly linear.

### 23.2 Notable Patterns

- No authentication gate in the controller (no SGM580/GETUSR); consistent with the
  report-family pattern of menu-level access control.
- Unlike the sibling module SST783 (By Comm. Month), the SGM527 school-authority
  check is ACTIVE here, both on screen (CHKSTR) and in the all-schools selection
  write (WRTDTA); the sales-team/staff (SCHUAL) portion of the same 240212 change
  is commented out.
- The class filter "active during the period" (SCLASD <= To date AND SCLAED >=
  From date) is built in the driver with OPNQRYF QRYSLT rather than inside an RPG
  program -- the period bounds are computed in CL (month day 01 / month day 31).
- The multi-select flags are screen-local: they gate validation but are not passed
  to the batch, which works from the work file contents only.
- Per-run member lifecycle (MBRGET -> ADDMBR/ADDLFMBR -> overrides -> ZAPMBR)
  shared between controller and batch driver; the same member name travels as a
  parameter.
- Job queue resolved dynamically via MENU16 option 9322 rather than hard-coded.
- The month-span normalisation (subtract 88 from the raw difference while it
  exceeds 88) is the shared idiom for comparing YYYYMM months across year
  boundaries.
- Date-stamped modification lines (column 1-5 stamps such as 240212, 280406, tlh--)
  mark the modified lines throughout the staged source; the spec character on
  those lines sits in column 6 and the lines are active code (column 7 blank),
  while lines with a '*' in column 7 are true comments.

### 23.3 Missing Documentation

- SST791 (class extraction) not staged: the exact WRKDBT population rules,
  including what end date is written for an open-ended class (which determines
  whether such classes ever pass the dropout gate), is Unable to determine from
  source code.
- SST789, SST790 and printer files SST789RP/SST789R2/SST790RP not staged: report
  column layouts and delivery cannot be documented.
- WRKSSN/WRKSSNL2 definitions not staged: the aggregation record layout is known
  from usage (sort keys, count columns SSN001-SSN035, and the field assignments
  in WRTSSN) but the full definition is not.
- STCMST definition not staged: attribute list inferred from usage (STFNAM/
  STLNAM/STONAM, STCSTR, STQDAT).

### 23.4 Commented-out / Removed Code

- **Sales-team/staff scope check disabled:** the SCHUAL F-spec (line 17) and the
  CHAIN SCHUAL statements in CHKSTR (lines 465-466) and WRTDTA (lines 386-387)
  from the 240212 change are commented out; only the SGM527 check is effective.
- **DSPF TEXT mismatch:** the display file record TEXT reads "Event performance
  reporting selection screen" -- a label carried over from a related report; the
  displayed title is the program-set one (TTL,1).
- **Unused error messages:** ERR,4 ("Please use 'X' only") and the four As At
  month messages ERR,11/12/13/19 are declared but never used by active code
  (leftovers from the sibling "By Comm. Month" module, which HAS an As At month).
- **Message/behaviour mismatch:** ERR,14 reads "13 months" while the enforced
  span limit is a difference greater than 12.
- **Duplicate sort key:** the report 2 OPNQRYF lists the course name key (SSNCSM)
  twice; the intended second key is probably the course unit name.
- **Redundant job-queue lookup:** the batch driver re-resolves the job queue
  (MENU16 option 9322) although the job already runs in that queue; the result is
  not used.
- **Hardcoded job name:** the batch job always runs as SST788JQ regardless of
  report mix.
- **Shared work file header:** the staged WRKDBT definition carries the header
  text "School Debtor Trx File" -- the file is a shared multi-member work file
  reused across modules; the layout written by SST791 is as documented in section
  12.13.
- **Duplicate zeroing:** the INTDTL subroutine zeroes SSN001 and SSN002 twice
  (lines 371-374) -- harmless but a copy/paste artefact.
- **Redundant zeroing in the month rollover:** the tlh-- marked Z-ADD 0 XYM
  (line 87) is immediately overwritten by the Z-ADD WENYM XYM (line 88).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| TBLSTR | Read (screen) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| SGMCCUL1 | Read (screen) | Available | Staged in _SUBPROGRAMS\SGMCCUL1.lf |
| STCMST | Read (screen + batch) | Not found | Definition not staged |
| MENUPRF | Read (screen) | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | Read (screen) | Available | Staged in _SUBPROGRAMS\MENUCTL.pf |
| SCHUAL | (commented-out use) | Available | Staged in _SUBPROGRAMS\SCHUAL.pf |
| SGMCLS | Read (batch, via OPNQRYF) | Available | Staged in _SUBPROGRAMS\SGMCLS.pf |
| SSTMTML2 | Read (batch, by class) | Available | Staged in _SUBPROGRAMS\SSTMTML2.lf over SSTMTM.pf |
| SGMCLJL1 | Read (batch, by class) | Available | Staged in _SUBPROGRAMS\SGMCLJL1.lf (base SGMCLJ not staged) |
| SGMCCU | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMCCU.pf |
| SGMCCT | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMCCT.pf |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS (.pf) |
| WRKDBT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS\WRKDBT.pf (shared multi-member file; header "School Debtor Trx File") |
| WRKSSN | Read-write (per-run member) | Not found | Definition not staged |
| WRKSSNL2 | Read-write (per-run member, logical) | Not found | Definition not staged |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SST787 / SST787CL / SST788 / SST788JQ | This module | This module |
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
| DAT508 | Current date with century (batch) | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Date handling | Available (staged in _SUBPROGRAMS) |
| IDATE | Run-date validity | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SST791 | Class extraction | Not found |
| SST789 | Report 1 print | Not found |
| SST790 | Report 2 print | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST787FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST789RP, SST789R2 (report 1) | Not found (referenced by OVRPRTF in the staged driver) |
| SST790RP (report 2) | Not found (referenced by OVRPRTF in the staged driver) |

### A.5 Summary

15 database/work files: 12 available (TBLSTR, SGMCCUL1, MENUPRF, MENUCTL, SCHUAL,
SGMCLS, SSTMTML2, SGMCLJL1, SGMCCU, SGMCCT, WRKDLC/WRKDPT, WRKDBT), 3 not found
(STCMST, WRKSSN, WRKSSNL2). 26 programs in the call map: 19 available, 4 in this
module (SST787, SST787CL, SST788, SST788JQ), 3 not found (SST791, SST789, SST790).
1 display file (staged). 3 printer files (not staged).

---

## Appendix B: Source Code Listing

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST787CL.CLP | 86 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787CL.CLP |
| SST787.RPG | 570 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787.RPG |
| SST787FM.DSPF | 139 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787FM.DSPF |
| SST788.RPG | 511 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST788.RPG |
| SST788JQ.CLP | 106 | 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST788JQ.CLP |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SST787CL (6 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDPT/WRKDLC members | Available (staged in _SUBPROGRAMS) |
| SST787 | Selection screen (returns selections + cancel code) | This module |
| MENU16 | Resolve print job queue (option 9322) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job message 'SST788JQ' | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero members on cancel | Available (staged in _SUBPROGRAMS) |
| (SBMJOB) | Submit SST788JQ as job SST788JQ | IBM i command |

### D.2 SST787 (12 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (CHKSTR and the all-schools write) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range (own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | YMD/DMY conversion | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Screen date and run-date handling | Available (staged in _SUBPROGRAMS) |
| DAT505 / IDATE | Run-at date validity | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |

### D.3 SST788JQ (8 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Job queue lookup (result unused) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDBT/WRKSSN members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Create WRKSSNL2 logical member | Available (staged in _SUBPROGRAMS) |
| SST791 | Class extraction | Not found |
| SST788 | Monthly active/dropout aggregation | This module |
| SST789 | Report 1 print | Not found |
| SST790 | Report 2 print | Not found |
| ZAPMBR | Zero members at end | Available (staged in _SUBPROGRAMS) |

### D.4 SST788 (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | DMY/YMD conversion | Available (staged in _SUBPROGRAMS) |

*End of SST787 Complete Functional Specification (Business View v2.0)*
