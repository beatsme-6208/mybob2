# SST792 -- Intake & Rejoin Report By Teacher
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
17. [Error Handling](#17-error-hand)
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

The Intake & Rejoin Report By Teacher module (SST792) lets an authorised user select
a commencement-month period (From / To month, YYYYMM), a school, a course unit, and
an optional teacher, and submit a background print job. The batch driver filters the
class master to classes that COMMENCED within the period, extracts the class set
(SST791, not staged), counts the new-intake and rejoin students who started in the
month each class commenced, attributes each class to the teacher assigned on the 15th
of that month (SST793), and prints both reports (there is no report selection). There
is no "as at" month, no span cap, no include-inactive-teacher flag, and no report
checkboxes in this module.

| Property | Value |
|---|---|
| Module Name | Intake & Rejoin Report By Teacher |
| Primary Program | SST792 |
| Controller | SST792CL |
| Screen File | SST792FM (SCRN1) |
| Batch Driver | SST793JQ |
| Batch Aggregation | SST793 (per-class counts); SST791 (class extraction, not staged) |
| Batch Job Name | RET_DRP |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

### 1.1 Source Files Analyzed

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST792CL.CLP | 79 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST792CL.CLP |
| SST792.RPG | 527 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST792.RPG |
| SST792FM.DSPF | 113 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST792FM.DSPF |
| SST793.RPG | 316 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST793.RPG |
| SST793JQ.CLP | 102 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST793JQ.CLP |

Not staged (referenced by the above): SST791 (class extraction), SST796 (detail
print), SST800 (summary print), any printer files (the staged driver contains no
OVRPRTF statements), and the work file definitions WRKSSN, WRKSSNL2, WRKSCN,
WRKSCNL1.

### 1.2 Scope

**In scope:** the selection screen and its validations; the controller's member
allocation and job submission; the batch driver's member creation, class filter,
extraction/aggregation calls, report printing, and cleanup; the per-class
new-intake/rejoin counting rules of SST793 (including the class-commencement-month
window and the 15th-of-month teacher attribution).

**Out of scope:** the report layouts (print programs not staged); the class
extraction detail (SST791 not staged); maintenance of the underlying master data;
the related modules Enrolment & Dropout By Comm. Month (SST783), Dropout Report
(SST972), and Enrolment & Dropout By Active Mth (SST787).

---

## 2. Program Overview

### 2.1 SST792CL -- CL Controller

OPM CL program, 79 lines staged. Responsibilities:

- No authentication call (no SGM580/GETUSR in the staged source).
- Obtain a work-file member name (MBRGET) and create members in WRKDPT and WRKDLC
  (ADDMBR); override both files to the member (lines 31-35).
- CALL SST792 with 6 parameters (From month, To month, teacher number, run-at date,
  run-at time, cancel code); receive the selections back (lines 37-38).
- On "CANCEL  " (8-character compare): zero the two members (ZAPMBR), remove
  overrides (DLTOVR *ALL), end (lines 40-42, 76-78).
- On success: look up menu control option 9322 (CHGVAR + MENU16) to obtain the
  print job queue (&RUNQ); convert the months and teacher number to character form;
  SBMJOB CALL SST793JQ under job name RET_DRP in &RUNQ -- scheduled with
  SCDDATE/SCDTIME when a run-at date was keyed (&XRUNDT non-zero), immediately
  otherwise; raise a job message via MSGJOBQ ('NWI_RJN'); remove overrides and end
  (lines 48-74).

### 2.2 SST792 -- Selection Screen RPG

OPM fixed-format RPG, 527 lines staged. Single display file record SCRN1 (24 x 80,
MSGLOC 24, KEEP/BLINK). File specs: SST792FM (CF), TBLSTR (IF E K), MENUCTL (IF E),
MENUPRF (IF E K), STCMST (IF E K), SGMCCUL1 (IF E K), WRKDPT (UF E K A), WRKDLC
(UF E K A); the SCHUAL F-spec from the 240212 change is commented out.
Responsibilities:

- Resolve the signed-in user profile to an internal user number (MENUPRF); read the
  system control record (MENUCTL) for header/footer; screen date with century
  (INIT subroutine; the From/To month fields are deliberately NOT defaulted).
- Screen title set from constant TTL,1 ('New Intake & Rejoin Report By Teacher');
  blank-field hints from DSC,1 ('(Blank = all)') / DSC,2 ('(Blank = all authorised
  schools)'); multi-selection hint from DSC,3 ('Multi-selected').
- Command keys: Cmd01 Return (cancel), Cmd02 Multi School (SST632), Cmd04 Multi
  Course Unit (SST633), Cmd07 Accept Selections.
- Validation chain on Enter (school, course unit, optional teacher, two months,
  optional run-at date/time). There is no report selection and no
  include-inactive-teacher flag.
- On success write the selection sets to WRKDLC (schools) and WRKDPT (course units)
  (WRTDTA) and return "ACCEPT".

### 2.3 SST792FM -- Display File

One record format (SCRN1), 113 lines staged: header, school field, course unit
field, teacher field, commencement month From/To (line 10), optional run-at
date/time (lines 16-17), one error line (line 21, red), footer, and command-key
help lines (23/24). The DDS record TEXT reads "Event performance reporting
selection screen" -- a label carried over from a sibling module; the displayed title
is the program-set one. See section 14.

### 2.4 SST793 -- Batch Per-Class Aggregation RPG

OPM fixed-format RPG, 316 lines staged. Header comment: "Retrieve Record to Work
File to be able to print retention Report by Course Unit, Comm. Mth, School"
(Janice Tay, 08/02/2006); a 08/06/2011 recompile note (TEECH) records the added
StudentType field on work file WRKDBT. File specs: SSTMTML2 (IF E K), SGMCLJL1
(IF E K), STCMST (IF E K), SGMCCU (IF E K), SGMCCT (IF E K), WRKDLC (IF E K),
WRKDBT (IF E K), WRKSSNL2 (UF E K A). Responsibilities (called by the batch driver
with From month, To month, teacher number):

- Delete any remaining records of the WRKSSNL2 member so a re-run starts clean
  (lines 47-52).
- For each class in the extracted class set (WRKDBT loop, lines 60-124): compute the
  class commencement month window (whole month, day 01 to day 31) and the reference
  date (the 15th of that month, STREND lines 292-305); read the class's student
  movement records (SSTMTML2 by class) and count students who STARTED inside the
  window: entry transaction 11 (New Intake) or 22 (Conversion) -> new intake count;
  entry transaction 12 (Rejoin) -> rejoin count; resolve the teacher assigned on the
  15th (GETCLS, lines 132-171) subject to the school-scope test, and write/update
  one row per store/class/teacher in WRKSSN (WRTSSN, lines 175-223) with the counts
  in SSN001/SSN002 (MOVVAL, lines 310-314).
- The former month-iteration loop (XFRYM DOWLE) is commented out in the staged
  source (line 71): each class is counted exactly once, in its own commencement
  month.
- Subroutines: GETCLS (lines 132-171), WRTSSN (lines 175-223), INTDTL (lines
  227-288), STREND (lines 292-305), MOVVAL (lines 310-314).

### 2.5 SST793JQ -- Batch Job Driver

OPM CL program, 102 lines staged. Parameters: &FRYMC, &TOYMC (character months),
&TCHNC (character teacher number), &MBR1. Responsibilities:

- Re-resolve the job queue (MENU16 option 9322) although the job already runs in
  it; the result (&RUNQ) is not used further (lines 31-34).
- ADDMBR &MBR1 in WRKDBT and WRKSSN; ADDLFMBR &MBR1 in WRKSSNL2 over WRKSSN;
  OVRDBF WRKDBT, WRKSSN (SHARE *YES), WRKSSNL2, WRKDLC (SHARE *YES), WRKDPT
  (lines 36-43).
- Convert the character months and teacher number to packed (MONMSG CPF0818; a
  second, redundant MONMSG follows the teacher conversion); build the From date
  (From month day 01) and To date (To month day 31); build the selection condition
  `(SCLASD *GE <From date>) *AND (SCLASD *LE <To date>)` and open the Class Master
  through an OPNQRYF query view mapping SCLASD (lines 46-66).
- CLRPFM WRKDBT; CALL SST791 PARM(&TCHN) -- extract the class set into WRKDBT
  (reads WRKDLC and WRKDPT per the staged comment); remove the SGMCLS override and
  close it (lines 69-72).
- CLRPFM WRKSSN; CALL SST793 PARM(&FRYM &TOYM &TCHN) -- the per-class aggregation
  (lines 74-75).
- ADDMBR/ADDLFMBR/OVRDBF create the WRKSCN and WRKSCNL1 members (lines 78-81); no
  staged program uses them in between (vestigial).
- OPNQRYF over WRKSSN keyed (SSNSCT)(SSNTCH)(SSNCNM)(SSNUSM) OPNID(WRKSSN2); CALL
  SST800 (no parameters); CLOF (lines 82-85).
- OPNQRYF over WRKSSN keyed (SSNSCT)(SSNTCH)(SSNCMM)(SSNCSM)(SSNUSM)(SSNSTR)
  (SSNCLN) OPNID(WRKSSN1); CALL SST796 PARM(&FRYM &TOYM); CLOF (lines 87-91).
- END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT, WRKSCNL1,
  WRKSCN (lines 93-100).

---

## 3. Functional Specification

### 3.1 SST792CL -- Member Allocation and Program Launch

1. PGM begins with parameters (none at the entry point); no authentication step.
2. MBRGET returns a work-file member name (&MBR1) (line 31).
3. ADDMBR creates &MBR1 in WRKDPT and in WRKDLC; OVRDBF overrides both files to the
   member (lines 32-35).
4. CALL SST792 PARM(&FRYM &TOYM &TCHN &XRUNDT &XRUNTM &CANCOD); SST792 returns the
   selections and a cancel code (lines 37-38).

### 3.2 SST792 -- Mainline Initialisation

1. OPEN/CHAIN/CLOSE MENUCTL for the header/footer (lines 42-44).
2. CHAIN MENUPRF by the signed-in user profile; not found -> internal user number 0
   (lines 46-48).
3. EXSR INIT (line 50; subroutine lines 462-499): DATGET/DATCHG/DATE10 produce the
   screen date with century (SCDATE); DAT507 performs the conversion. The
   Commencement Month From/To fields are NOT defaulted -- the screen opens with both
   blank.
4. Screen title set from TTL,1; DSPF SCRN1 opens in a KEEP/BLINK work-station loop
   (START tag area, line 53).

### 3.3 SST792 -- SCRN1 Command Key Routing

| Key | Action |
|---|---|
| Cmd01 (Return) | Set cancel code "CANCEL  ", end (controller path 3.1 cleanup) |
| Cmd02 (Multi School) | CALL SST632; on multi-select return, clear the single school field, show "Multi-selected", write-protect (indicator 22) |
| Cmd04 (Multi Course Unit) | CALL SST633; same pattern for the course unit field (indicator 24), then UNLCK WRKDPT |
| Cmd07 (Accept Selections) | After the full validation chain passes: run the selection write (WRTDTA), set cancel code "ACCEPT", end (lines 312-317) |
| Enter | Full validation chain; on failure redisplay with error + highlight |

The multi-select flags (MTRNUM/MCRSEU) are local to the screen program: they gate
the single-field validation (indicators 22/24) but are NOT returned to the
controller and are NOT passed to the batch driver -- the batch works from the
contents of WRKDLC/WRKDPT only.

### 3.4 SST792 -- Enter Validation Chain

Executed in order; first failure aborts to the error line:

1. School (line 95, skipped when indicator 22 is on): EXSR CHKSTR (lines 406-440)
   -- CHAIN TBLSTR by the keyed school; not found -> ERR,1 "School base selected
   does not exist.", highlight indicator 21; found -> school name resolved
   (WTRNAM); the sales-team/staff SCHUAL chain from the 240212 change is commented
   out; the SGM527 authority check (internal user number + store) runs; not
   authorised -> ERR,15 "You are not authorised to access this school.", indicator
   21.
2. Course Unit (line 96, skipped when indicator 24 is on): EXSR CHKCRU (lines
   444-458) -- CHAIN SGMCCUL1 by the 8-character name; not found -> ERR,2 "Course
   unit selected does not exist.", indicator 23; found -> description resolved
   (WGUDSC). When blank, the hint '(Blank = all)' is shown.
3. Teacher # (lines 98-113, only when non-zero): CHAIN STCMST; not found ->
   ERR,20 "Teacher # is not valid.", indicator 29; found -> the teacher's full name
   is resolved by ARR004 (STFNAM/STLNAM/STONAM -> WTCNAM). (Unlike the sibling
   module, the teacher's school does not auto-fill the school field and there is no
   inactive-flag rule.)
4. Commencement Month From (lines 115-152): blank -> ERR,9, indicator 25; DAT507
   first-day conversion (YMD -> DMY); SGM525 calendar check -> ERR,10, indicator
   25; DAT506 year range (its own message), indicator 25.
5. Commencement Month To (lines 154-191): blank -> ERR,16, indicator 27; SGM525 ->
   ERR,17, indicator 27; DAT506 year range, indicator 27; To < From -> ERR,18
   "Commencement month to must be >=Commencement month from.", indicators 25/27.
   (There is NO maximum-span check in this module.)
6. Run at Date/Time (lines 204-310, when either is present): date validity (DAT505
   century handling, IDATE, DAT506), not later than today (ERR,6); time pairing
   (ERR,7), time range 00:00:00..23:59:59 and not before now when date is today
   (ERR,8); missing date with a time (ERR,5). DSPF indicators 31/32 highlight the
   fields.

### 3.5 SST792 -- Selection Write (WRTDTA) and Accept

On a fully valid Cmd07 (lines 312-317), WRTDTA (lines 326-402) runs:

- School set into WRKDLC: the single keyed school is inserted by chain-then-write
  (written when the key is not already present); when no school was keyed (and no
  multi-selection made), the School Master is looped and every school for which
  SGM527 (internal user number + store) returns 'Y' is chain-written -- the
  all-schools write IS authority-filtered in this module (active SGM527 lines
  347-351, gate line 352). When a multi-selection was made, the WRKDLC member
  already holds the set chosen in SST632 and is left untouched.
- Course unit set into WRKDPT: the single keyed course unit is resolved through
  SGMCCUL1 and inserted the same way (course unit number in ASNUM, the
  department/class fields zeroed); when no course unit was keyed, EVERY record of
  the SGMCCUL1 lookup is written. A multi-selection is already in the member.
- Cancel code "ACCEPT" returned; program ends.

### 3.6 SST792CL -- Job Submission Chain (on success)

1. CHGVAR &CTLQS 9322; CALL MENU16 resolves the print job queue name into &RUNQ
   (lines 48-52).
2. CHGVAR converts &FRYM/&TOYM to the 6-character &FRYMC/&TOYMC and &TCHN to the
   5-character &TCHNC (lines 55-57).
3. If &XRUNDT = 0: GOTO SCREEN1 -- SBMJOB CALL SST793JQ PARM(&FRYMC &TOYMC &TCHNC
   &MBR1) JOB(RET_DRP) JOBQ(&RUNQ) immediately (lines 59, 70-72).
4. Otherwise: convert &XRUNDT/&XRUNTM to character &XSCHDT/&XSCHTM and SBMJOB with
   SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (lines 60-65).
5. MSGJOBQ 'NWI_RJN' raises the job message on both paths (lines 66, 73).
6. END: DLTOVR *ALL; ENDPGM (line 78).

### 3.7 SST793JQ -- Batch Driver Mainline

1. MENU16 option 9322 re-resolves the job queue (lines 31-34); result unused.
2. ADDMBR/ADDLFMBR create &MBR1 in WRKDBT, WRKSSN, WRKSSNL2; OVRDBF all of them
   plus WRKDLC/WRKDPT (lines 36-43).
3. CHGVAR converts the character months and teacher number to packed with MONMSG
   CPF0818 (lines 46-52; a second redundant MONMSG on line 52).
4. The period bounds are built: &FRDATE = From month day 01, &TODATE = To month
   day 31; &SELCON = `(SCLASD *GE (<From date>)) *AND (SCLASD *LE (<To date>))`
   (lines 53-62). An "As At" date variable (&ASDATE) is declared and copied but
   never set -- vestigial.
5. OVRDBF SGMCLS SHARE(*YES); OPNQRYF FILE((SGMCLS)) QRYSLT(&SELCON)
   MAPFLD((SCLASD 'SGMCLS/SCLASD')) opens the class-commenced-within-period view
   (lines 64-66).
6. CLRPFM WRKDBT; CALL SST791 PARM(&TCHN) -- extract the class set into WRKDBT
   (reads the school set WRKDLC and course set WRKDPT per the staged comment);
   DLTOVR SGMCLS; CLOF (lines 69-72).
7. CLRPFM WRKSSN; CALL SST793 PARM(&FRYM &TOYM &TCHN) (lines 74-75).
8. ADDMBR/OVRDBF create the WRKSCN member and ADDLFMBR/OVRDBF the WRKSCNL1 logical
   member (lines 78-81); neither is used by any staged program afterwards.
9. OPNQRYF over WRKSSN KEYFLD((SSNSCT)(SSNTCH)(SSNCNM)(SSNUSM)) OPNID(WRKSSN2);
   CALL SST800 (no parameters); CLOF (lines 82-85).
10. OPNQRYF over WRKSSN KEYFLD((SSNSCT)(SSNTCH)(SSNCMM)(SSNCSM)(SSNUSM)(SSNSTR)
    (SSNCLN)) OPNID(WRKSSN1); CALL SST796 PARM(&FRYM &TOYM); CLOF (lines 87-91).
11. END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT, WRKSCNL1,
    WRKSCN (lines 93-100).

### 3.8 SST793 -- Per-Class New Intake / Rejoin Aggregation

For the batch run (called with From month, To month, teacher number):

1. Any remaining WRKSSNL2 records are deleted (lines 47-52).
2. INTDTL zeroes the row working fields; the window variables (WXSTRD/WXENDD) are
   zeroed (lines 54-58).
3. Per class in the extracted set (WRKDBT loop, lines 60-124): indicators 21/22 off;
   the class commencement month (WSTYM = class actual start date / 100) and end
   month are computed (lines 64-65); XFRYM is set to the From month and N to 0
   (lines 66-67; vestigial -- the month loop is commented out); STREND (lines
   292-305) sets the window: WSTRD = day 01 of the class commencement month,
   WENDD = day 31 of that month, WDATE = the 15th of that month (day 01 + 14).
4. The counters (WNWICN new intake, WRJNCN rejoin) are zeroed once per class
   (lines 72-73).
5. Student pass (lines 77-112): the class's movement records (SSTMTML2 by class
   number) are read; a record is considered only when its entry transaction (SMTETX)
   is 11 (New Intake), 12 (Rejoin), or 22 (Conversion). A zero end date is
   normalised to 99999999; a start date equal to the end date is skipped; a start
   date after day 31 of the class commencement month is skipped. When the student
   START date falls within day 01..day 31 of the class commencement month (lines
   98-99), the class is flagged as counted (indicator 22): entry 11 or 22 increments
   WNWICN; entry 12 increments WRJNCN.
6. Teacher attribution and row write (lines 113-117, only when the class was
   counted): GETCLS (lines 132-171) reads the class's teacher assignments
   (SGMCLJL1 by class); an assignment is accepted when its range covers the 15th of
   the class commencement month (start <= 15th <= end, not zero-length). When a
   teacher number was requested, only the assignment to that teacher is accepted
   (no master chain); otherwise the teacher must exist in STCMST and the teacher's
   school (STCSTR) must be in the school set (WRKDLC); if no assignment is accepted
   the class's counts are NOT written (no row, no warning).
7. Row write (WRTSSN, lines 175-223): the row is keyed by store, class number, and
   teacher (KEY1 = WTRNUM + QCLNUM + ZCJTCH); on update the assignment fields and
   counts are refreshed. On insert the row carries: store (SSNSTR = WTRNUM), class
   number (SSNCLN, and SSNTX1 as text), class commencement month (SSNCMM = class
   actual start date / 100) and start date (SSNASD), the course unit (SGMCCU by
   course unit number: SSNUNM/SSNCNM/SSNUSM) and the course (SGMCCT by course code:
   SSNBNM/SSNSBS/SSNCAT, SSNSCT = teacher's school, SSNCSM), and the teacher
   (SSNTCH) with the accepted assignment's start date (SSNSSD), teacher id (SSNSTH)
   and day part (SSNDAY).
8. Count placement (MOVVAL, lines 310-314): SSN001 = new intake count, SSN002 =
   rejoin count. The remaining count fields of the row layout (SSN003-SSN036) are
   zeroed by INTDTL and unused in this module.
9. Per class: INTDTL re-initialises the working fields before the next class
   (line 122).

---

## 4. Logical Application Structure

```
SST792CL (CL controller)
 |-- MBRGET             Work-file member name
 |-- ADDMBR             Create WRKDPT / WRKDLC members
 |-- OVRDBF             Override WRKDPT / WRKDLC to the member
 |-- SST792             Selection screen (6 params, returns cancel code)
 |-- [only on success]
 |    |-- MENU16         Resolve print job queue (option 9322)
 |    |-- SBMJOB         Submit SST793JQ as job RET_DRP (optionally scheduled)
 |    |-- MSGJOBQ        Job message 'NWI_RJN'
 |-- [on CANCEL]
 |    |-- ZAPMBR WRKDLC / WRKDPT
 |-- END: DLTOVR *ALL

SST793JQ (batch driver, submitted job)
 |-- MENU16             Re-resolve job queue (result unused)
 |-- ADDMBR / ADDLFMBR  Create WRKDBT / WRKSSN / WRKSSNL2 members
 |-- OVRDBF             Override all five work files to the member
 |-- OVRDBF SGMCLS; OPNQRYF where class commenced within period (SCLASD bounds)
 |-- CLRPFM WRKDBT; CALL SST791 PARM(&TCHN)                    [Not staged]
 |-- CLRPFM WRKSSN; CALL SST793 PARM(&FRYM &TOYM &TCHN)
 |-- ADDMBR / ADDLFMBR / OVRDBF WRKSCN / WRKSCNL1  (vestigial, unused)
 |-- OPNQRYF (SSNSCT SSNTCH SSNCNM SSNUSM); CALL SST800        [Not staged]
 |-- OPNQRYF (SSNSCT SSNTCH SSNCMM SSNCSM SSNUSM SSNSTR SSNCLN); CALL SST796 PARM(&FRYM &TOYM)  [Not staged]
 |-- END: DLTOVR *ALL; ZAPMBR x7

SST792 internals
 |-- SCRN1              Selection screen (single record, KEEP/BLINK)
 |-- Cmd01              Cancel
 |-- Cmd02              Multi school (SST632)
 |-- Cmd04              Multi course unit (SST633)
 |-- Cmd07              Accept -> WRTDTA -> "ACCEPT"
 |-- Enter              Validation chain
 |-- Validation references
 |    |-- TBLSTR        School master (existence + name)
 |    |-- SGM527        School authority (active; SCHUAL use commented out)
 |    |-- STCMST        Teacher master (existence + name)
 |    |-- SGMCCUL1      Course unit lookup (existence + description + unit number)
 |    |-- SGM525 / DAT506 / DAT507   Month validity / year range / conversion
 |    |-- DAT505 / IDATE / DATCHG    Run-at date validity and conversion
 |    |-- DATE10 / DATGET            Current date with century (INIT)
 |-- WRTDTA             Write school set (WRKDLC) and course set (WRKDPT)
 |    + all-authorised-schools loop (TBLSTR + SGM527) when school blank
 |    + all-course-units loop (SGMCCUL1) when course blank

SST793 internals
 |-- WRKDBT             Extracted class set (per-run member)
 |-- WRKDLC             School set (school-scope test for teachers)
 |-- SSTMTML2           Student class movement (intake/rejoin counting)
 |-- SGMCLJL1           Class teacher assignment (GETCLS)
 |-- STCMST             Teacher master (existence, school)
 |-- SGMCCU / SGMCCT    Course unit + course code (row content)
 |-- WRKSSNL2           Aggregation rows (per-run member, logical)
 |-- Subroutines        GETCLS, WRTSSN, INTDTL, STREND, MOVVAL
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module; SST792CL allocates per-run members (WRKDPT, WRKDLC)
   and opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, optional teacher, commencement months From/To -- both
   mandatory, no default, optional run-at date-time). There are no report
   checkboxes: both reports always run. Every Enter re-runs the full validation
   chain.
3. Cmd07 (Accept) writes the school set (single school, or all authorised schools)
   and the course set (single unit, or all units) to WRKDLC/WRKDPT and returns
   success; the controller resolves the job queue (menu option 9322) and submits
   SST793JQ under job name RET_DRP (immediately or scheduled).
4. In batch, the driver filters the class master to classes that commenced within
   the period, extracts the class set (SST791, not staged), aggregates the per-class
   new-intake/rejoin counts and attributes each class to its teacher (SST793),
   prints both reports, and cleans up all members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Intake and Rejoin Report By Teacher] --> B[SST792CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST792]
    B --> C[SST792: resolve user number, open SCRN1 with months blank]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists and authorised, course unit exists, teacher valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid and To not before From?}
    J -- no --> I
    J -- yes --> K{Run at date/time valid, not in future?}
    K -- no --> I
    K -- yes --> L[Write selections: schools to WRKDLC, course units to WRKDPT, return ACCEPT]
    L --> M[Controller: look up job queue via MENU16 option 9322]
    M --> N{Run at date entered?}
    N -- yes --> O[SBMJOB SST793JQ scheduled at given date/time]
    N -- no --> P[SBMJOB SST793JQ immediately, job name RET_DRP]
    O --> Q[SST793JQ: create batch members, OPNQRYF SGMCLS where class commenced within period]
    P --> Q
    Q --> R[SST791: extract class set to WRKDBT using teacher, school and course sets]
    R --> S[SST793: per class, count new intake and rejoin students who started in the class commencement month, attribute teacher from the 15th, write WRKSSN]
    S --> T[Sort WRKSSN by school, teacher, course number, unit; call SST800 summary]
    T --> U[Sort WRKSSN by school, teacher, class mth, course, unit, store, class; call SST796 detail with From and To months]
    U --> V[Cleanup: remove overrides, zero all seven work members]
```

---

## 6. Decision Logic

### 6.1 Single vs Multi Selection

Each of school and course unit has two modes: a single keyed value (validated and
used directly) or a multi-selection via SST632/SST633 (field cleared, shown as
"Multi-selected", write-protected; the set lives in the per-run work files). The
multi-select flags (MTRNUM/MCRSEU) gate the screen validation (indicators 22/24)
only; they are not returned to the controller and not passed to the batch driver;
the batch works from the work file contents.

### 6.2 All-Authorised vs Keyed Selection

When no school is keyed (and no multi-selection made), the screen's selection write
loops the School Master and inserts every school for which SGM527 authorises the
signed-in user -- the all-schools set is authority-filtered. When no course unit is
keyed, the FULL course unit register (SGMCCUL1) is written -- the course dimension
is not authority-filtered in this module.

### 6.3 Teacher vs No Teacher

When a teacher number is entered it must exist (STCMST) and is displayed by name
(ARR004). In batch, a requested teacher is attributed directly (SCJTCH = requested
number, no master chain, school scope bypassed); otherwise the assignment's teacher
must exist in STCMST and the teacher's school must be in the school set (WRKDLC),
or the class's counts are dropped. There is no include-inactive-teacher flag in
this module.

### 6.4 Month Pair Decision

Two months interact: both mandatory (no default) and To >= From. Unlike the sibling
enrolment/dropout modules there is NO maximum-span check: an arbitrary span is
accepted. There is no As At month in this module (the As At error messages and the
driver's As At date variable are vestigial).

### 6.5 Report Mix

There is no report selection: both reports (SST796 detail, SST800 summary) are
always produced. The class filter, extraction, and aggregation are not gated by any
flag. Both reports read sorted OPNQRYF views over WRKSSN (WRKSSN1 detail, WRKSSN2
summary); the detail call carries the From/To months as parameters.

### 6.6 Immediate vs Scheduled Submission

The presence of a Run at Date (with its time) switches SBMJOB from immediate to
SCDDATE/SCDTIME-scheduled. Both paths use the same job name (RET_DRP) and queue, and
both post the 'NWI_RJN' job message.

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
| Job running (batch) | SST793JQ executing the batch driver | SBMJOB | Job completion + cleanup |

---

## 8. Business Rules

The full Business Rules content of the companion document
(SST792-Business-Rules-Wiki.md, section "4. Business Rules") is embedded below.
Rules are numbered BR-001 through BR-021; each carries its Source evidence line.
## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST792CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program resolves the signed-in user profile to an internal user number
(MENUPRF) used for the school authorization checks (SGM527), and reads the system
control record (MENUCTL) for the screen header/footer.

Source: SST792CL.CLP (no SGM580/GETUSR statements); SST792.RPG lines 42-48
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a unique member name
(MBRGET) and adds that member to the school-selection work file (WRKDLC) and the
course-selection work file (WRKDPT), then overrides both files to that member for the
rest of the interactive session and the batch run. The same member name is passed to
the batch job.

Source: SST792CL.CLP lines 31-35 (MBRGET, ADDMBR WRKDPT/WRKDLC, OVRDBF x2).

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens SST632 and Cmd04 (Multi Course Unit) opens
SST633. When a multi-selection is returned, the corresponding single-entry field is
zeroed (school) or left blank (course unit), write-protected, and labelled
"Multi-selected"; when nothing was selected the field shows the default hint
"(Blank = all authorised schools)" / "(Blank = all)".

Source: SST792.RPG lines 64-78 (Cmd02 -> SST632, indicator 22, DSC,2/DSC,3),
lines 80-93 (Cmd04 -> SST633, indicator 24, DSC,1/DSC,3, UNLCK WRKDPT).

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is keyed, it must exist in the school master
(TBLSTR) and the user must be authorised for it (SGM527 check on the internal user
number and the store). Failure to exist shows "School base selected does not
exist."; failure of authorization shows "You are not authorised to access this
school."

Source: SST792.RPG CHKSTR lines 406-440 (CHAINTBLSTR -> ERR,1; active SGM527 call
lines 426-430 with OUTCDA gate line 431; ERR,15 lines 433-437).

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit name is keyed, it must exist in the course unit
lookup (SGMCCUL1); on success the unit description is displayed. Failure shows
"Course unit selected does not exist."

Source: SST792.RPG CHKCRU lines 444-458 (CHAIN SGMCCUL1 -> ERR,2; SGUDSC displayed).

### BR-006: Teacher Number Is Optional and Must Exist

**Rule:** The teacher number is optional. When entered, the teacher must exist in
the teacher master (STCMST); the teacher's full name (ARR004) is displayed. When
entered, the batch counting is restricted to that teacher (see BR-017). There is no
include-inactive-teacher flag in this module.

Source: SST792.RPG lines 98-113 (CHAIN STCMST -> ERR,20; ARR004 name resolution);
screen has no inactive-flag field (SST792FM.DSPF, no such field).

### BR-007: Commencement Month From and To Are Mandatory and Validated

**Rule:** Both months must be entered (no default is set; the screen opens blank).
Each must be a valid YYYYMM calendar month (SGM525) and within the allowed year range
(DAT506, which supplies its own message).

Source: SST792.RPG lines 115-152 (From: ERR,9, SGM525 -> ERR,10, DAT506) and
lines 154-191 (To: ERR,16, SGM525 -> ERR,17, DAT506); INIT lines 462-499 (no month
defaulting).

### BR-008: Month To Must Be Greater Than or Equal to Month From

**Rule:** The To month must not precede the From month. Unlike the sibling
enrolment/dropout modules, there is NO maximum-span check in this module (the
"13 months" message is declared but never used).

Source: SST792.RPG lines 193-197 (WTOYM < WFRYM -> ERR,18); ERR,14 declared in the
message table (line 521) but no active statement references it.

### BR-009: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** Run at Date and Run at Time are optional together. When either is given:
the date must be a valid date within the allowed year range and not later than the
current date; the time must be non-zero, within 00:00:00 to 23:59:59, and not before
the current time when the date is today.

Source: SST792.RPG lines 204-310 (skip when both zero; ERR,5/6 date; ERR,7/8 time;
QTIME comparison lines 301-308).

### BR-010: There Is No Report Selection -- Both Reports Always Run

**Rule:** The screen has no report checkboxes and the controller has no report
parameters: the batch driver unconditionally produces both reports (detail SST796 and
summary SST800). The "At least one report must be selected." message is declared but
never used.

Source: SST792FM.DSPF (no report fields); SST792CL.CLP (no report parameters,
lines 37-38); SST793JQ.CLP lines 82-91 (both print calls unconditional);
SST792.RPG ERR,3/ERR,4 declared (lines 510-511) but unused by active code.

### BR-011: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** On Cmd07 (Accept), the screen writes the effective selections: the school
set to WRKDLC (the single keyed school, or every school in the school master for
which SGM527 authorizes the user when the field is blank), and the course-unit set to
WRKDPT (the single keyed unit, or every unit in the lookup when the field is blank).
When a multi-selection was made, the corresponding work file is left to the
multi-select program (the screen does not rewrite it).

Source: SST792.RPG WRTDTA lines 326-402 (single school 330-337; all-authorised loop
339-361 with active SGM527 lines 347-351 and gate line 352; single unit 369-381;
full register 383-399).

### BR-012: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Cmd01 (Return) returns the cancel code to the controller; the controller
zeros the per-run WRKDLC and WRKDPT members and removes all file overrides. No
report job is submitted.

Source: SST792.RPG lines 58-61 ('CANCEL  '); SST792CL.CLP lines 40-42 (GOTO END1),
lines 76-78 (ZAPMBR WRKDLC/WRKDPT, DLTOVR *ALL).

### BR-013: The Batch Job Runs Under Job Name RET_DRP in the Job Queue from Menu Option 9322

**Rule:** On accept, the controller resolves the print job queue name from control
option 9322 (MENU16) and submits SST793JQ with the month/teacher/member parameters
as job RET_DRP -- immediately, or scheduled at the run-at date/time when given -- and
then posts the job message 'NWI_RJN' (MSGJOBQ).

Source: SST792CL.CLP lines 48-52 (MENU16 9322), lines 59-66 (scheduled SBMJOB,
MSGJOBQ 'NWI_RJN'), lines 70-73 (immediate SBMJOB JOB(RET_DRP), MSGJOBQ 'NWI_RJN').

### BR-014: The Batch Class Filter Is "Classes That Commenced Within the Period"

**Rule:** The batch driver builds a query view over the class master (SGMCLS)
restricted to classes whose actual commencement date (SCLASD) falls between day 01
of the From month and day 31 of the To month. This is the module's period bound:
classes are included because they COMMENCED in the period (unlike the sibling
module's "active during the period" predicate).

Source: SST793JQ.CLP lines 53-56 (FRDATE = From*100+01, TODATE = To*100+31),
lines 60-62 (SELCON), lines 64-66 (OVRDBF SGMCLS, OPNQRYF QRYSLT, MAPFLD SCLASD).

### BR-015: New Intake Is Counted Per Class in the Class Commencement Month

**Rule:** For each extracted class, the window is the whole month of the class's
actual commencement date (day 01 to day 31). Students are read from the student class
movement file (SSTMTML2) by class. A student is counted as NEW INTAKE when their
entry transaction is New Intake (11) or Conversion (22) and their student start date
falls within that window. Students whose end date equals their start date are
skipped. An open-ended end date (zero) is normalised to 99999999.

Source: SST793.RPG STREND lines 292-305 (WSTRD = commencement month day 01,
WENDD = day 31); student loop lines 77-112 (entry-transaction filter lines 80-84;
SSMCED zero -> 99999999 lines 85-87; same-day skip lines 88-90; window test
lines 98-99; intake increment lines 102-105).

### BR-016: Rejoin Is Counted Per Class in the Class Commencement Month

**Rule:** In the same per-class pass, a student is counted as REJOIN when their entry
transaction is Rejoin (12) and their student start date falls within the class
commencement-month window. Both counts are stored in the aggregation row as
SSN001 (new intake) and SSN002 (rejoin); the remaining 34 count fields of the row
layout are zeroed and unused in this module.

Source: SST793.RPG lines 106-108 (SMTETX = 12 -> WRJNCN increment); MOVVAL lines
310-314 (SSN001 = WNWICN, SSN002 = WRJNCN); INTDTL lines 227-288 (SSN001-SSN036
zeroed).

### BR-017: The Teacher of Record Is the One Assigned on the 15th of the Class Commencement Month

**Rule:** The class is attributed to the teacher whose assignment (SGMCLJL1) covers
the 15th of the class commencement month (assignment start <= day 15 <= assignment
end, and the assignment is not zero-length). When a teacher number was requested on
screen, the assignment must be to that teacher (school scope is bypassed). When no
teacher was requested, the teacher's own school must be one of the selected
authorised schools (WRKDLC). If no qualifying assignment is found, the class's
counts are not written at all (the row is silently dropped). The aggregation row is
keyed by store, class number, and teacher.

Source: SST793.RPG GETCLS lines 132-171 (WDATE = day 15 set in STREND line 301-302;
coverage test lines 139-143; requested-teacher match lines 144-150; school-scope
test lines 151-161; ENDSUB lines 165-170); WRTSSN lines 175-223 (KEY1 = WTRNUM +
class + teacher; row written only under indicator 52, line 115).

### BR-018: Report 1 (Detail) Prints Per-Class Intake & Rejoin

**Rule:** After aggregation, the batch driver builds a sorted query view over the
aggregation file by school, teacher, class commencement month, course name, course
unit name, store, and class number, and calls the detail print program SST796,
passing the From and To months. The physical printer file and layout: Unable to
determine from source code (SST796 and its printer file are not staged; the staged
driver contains no OVRPRTF statements).

Source: SST793JQ.CLP lines 87-91 (OPNQRYF WRKSSN keys SSNSCT/SSNTCH/SSNCMM/SSNCSM/
SSNUSM/SSNSTR/SSNCLN, OPNID WRKSSN1, CALL SST796 PARM(&FRYM &TOYM)); no OVRPRTF in
staged driver.

### BR-019: Report 2 (Summary) Prints By Teacher and Course

**Rule:** The driver also builds a second sorted query view over the aggregation file
by school, teacher, course number, and course unit name, and calls the summary print
program SST800 (no parameters). The physical printer file and layout: Unable to
determine from source code (SST800 and its printer file are not staged).

Source: SST793JQ.CLP lines 82-85 (OPNQRYF WRKSSN keys SSNSCT/SSNTCH/SSNCNM/SSNUSM,
OPNID WRKSSN2, CALL SST800); no OVRPRTF in staged driver.

### BR-020: Class Extraction Is Delegated to SST791 (Not Staged)

**Rule:** The class set in the per-run class work file (WRKDBT) is produced by
program SST791, called by the driver with the teacher number, reading the per-run
school set (WRKDLC) and course set (WRKDPT) and the OPNQRYF view of the class
master. The exact WRKDBT population rules (including which fields such as the
assignment reference date are written) are Unable to determine from source code
(SST791 not staged).

Source: SST793JQ.CLP lines 69-72 (CLRPFM WRKDBT, CALL SST791 PARM(&TCHN), DLTOVR
SGMCLS, CLOF); SST791 not in staged source.

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch job the driver removes all overrides and zeros the
per-run members: WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT, WRKSCNL1, and WRKSCN.

Source: SST793JQ.CLP lines 93-100 (DLTOVR *ALL; ZAPMBR x7).

---


---

## 9. User Stories

The full content of the companion document (SST792-User-Stories.md) is embedded below.


**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Intake & Rejoin
Report By Teacher module (SST792CL/SST792/SST793/SST793JQ) from the perspective of
the people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review them
without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Intake & Rejoin Report By Teacher |
| Primary Program | SST792 |
| Controller | SST792CL |
| Screen File | SST792FM (SCRN1) |
| Batch Driver | SST793JQ (job name RET_DRP) |
| Batch Aggregation | SST793 (per-class intake/rejoin counts); SST791 (class extraction, not staged) |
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
| Reporter | An authorised staff user who runs new-intake and rejoin reports by teacher and course for management review |
| System (batch) | The unattended batch job that extracts the class set, counts new-intake and rejoin students per class commencement month, and prints both reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the commencement-month period, school, course unit, and teacher

**As a** Reporter
**I want to** choose the commencement-month period (From and To, YYYYMM), a school,
a course unit, and an optional teacher
**so that** the batch job produces exactly the intake/rejoin view I need.

**Acceptance criteria:**

1. When I open the screen, the Commencement Month From and Commencement Month To
   fields are blank (no default); I must enter both.
2. I may leave the School field blank; the label then shows "(Blank = all
   authorised schools)".
3. I may leave the Course Unit field blank; the label then shows "(Blank = all)".
4. I may enter a Teacher # (optional). If I do, the teacher must exist, and the
   report is restricted to that teacher.
5. There is no report selection: both reports (detail and summary) always run.
6. Every change I make re-validates the screen and displays the resolved school
   name, course unit description, and teacher name next to the fields I have keyed.
7. I cannot proceed until all entered values are valid.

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
   this school." with the school field highlighted.
3. A course unit that does not exist shows "Course unit selected does not exist."
   with the course unit field highlighted.
4. A teacher number that does not exist shows "Teacher # is not valid." with the
   teacher field highlighted.
5. A blank From month shows "Commencement month start from must not be blank !"; a
   non-YYYYMM value shows "Commencement month must be in YYYYMM format."; an out-of-
   range year shows the year-range message supplied by the date utility.
6. The To month is validated the same way (its own "must not be blank !", "must be
   in YYYYMM format." messages).
7. A To month before the From month shows "Commencement month to must be >=
   Commencement month from." with both month fields highlighted.
8. When I enter a Run at Date/Time, an invalid or future date shows "Invalid Run at
   Date entered." or "Run at Date cannot be before Current Date."; a time of zero
   with a date set shows "Run at Time can only be 0 if the Run at Date is blank.";
   an out-of-range time shows "Invalid Run at Time entered."
9. All error messages appear on the red error line near the bottom of the screen;
   the screen is not closed and I can correct and retry.

---

## 4. Theme C -- Job Submission

### US-004: Submit the report job (immediately or scheduled)

**As a** Reporter
**I want to** either run the report now or schedule it for a later date and time
**so that** I can produce reports for a future point in time without re-entering
the selections.

**Acceptance criteria:**

1. Leaving Run at Date and Run at Time both blank submits the job immediately to the
   print job queue.
2. Entering a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) submits the job
   to the same queue scheduled at that date and time.
3. After submission I see a job message ('NWI_RJN') confirming the submission.
4. The job always runs under the job name RET_DRP in the print job queue configured
   by menu option 9322.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the intake & rejoin reports by teacher and by course

**As a** Reporter
**I want to** receive a detail report per class and a summary report by teacher and
course
**so that** I can review new intake and rejoin students from classes that
commenced in my selected period.

**Acceptance criteria:**

1. Only classes that commenced (actual commencement date within the From..To period)
   are included.
2. For each such class, students who started in the month the class commenced are
   counted: new intakes (new or converted entries) in one count and rejoins in
   another count.
3. Each class is attributed to the teacher assigned to the class on the 15th of the
   class commencement month.
4. The detail report is ordered by school, teacher, class commencement month,
   course name, course unit name, store, and class.
5. The summary report is ordered by school, teacher, course number, and course unit
   name.
6. Both reports are always produced (there is no selection); the detail report
   carries the From and To months with it.
7. The exact column layout and page format of the printed pages: Unable to
   determine from source code (print programs not staged).

### US-006: Know that only my authorised schools are processed

**As a** Reporter
**I want to** be sure that the report only covers schools I am authorised for
**so that** I do not see other schools' student data.

**Acceptance criteria:**

1. If I key a single school, it must be one I am authorised for; otherwise the
   screen rejects it.
2. If I leave the school blank, only the schools I am authorised for are written to
   the per-run selection and processed.
3. In batch, a class is reported under a teacher only when that teacher's school is
   among the selected schools (unless I explicitly requested that teacher).

---

## 6. Theme E -- Cancellation and Cleanup

### US-007: Cancel my selection without side effects

**As a** Reporter
**I want to** press Cmd01 (Return) to abandon my selection
**so that** nothing is submitted and no temporary data is left behind.

**Acceptance criteria:**

1. Cmd01 closes the screen without submitting any job.
2. The per-run selection members allocated for my session are zeroed and the file
   overrides are removed.

### US-008: Batch run leaves no residue

**As a** system administrator
**I want to** have the batch job remove all of its per-run members when it finishes
**so that** repeated runs do not accumulate stale data.

**Acceptance criteria:**

1. At the end of the batch job, all per-run members (class set, aggregation rows and
   its view, school and course selections, and the residual WRKSCN members) are
   zeroed.
2. All file overrides set by the batch job are removed.
3. Each run starts from an empty class set and aggregation file (cleared before
   extraction and aggregation).

---

## 7. Out of Scope

- The internal layout of the printed reports (print programs SST796/SST800 and their
  printer files are not staged).
- The class-extraction rules inside SST791 (program not staged).
- Multi-select screen behaviour inside SST632/SST633 (shared programs, documented
  only at the interface level here).
- Any on-screen "as at" month or report selection: these do not exist in this
  module.

---

## 9A. Embedded ERD (Business View)

The full content of the companion document (SST792-ERD.md) is embedded below.


> **Module:** Intake & Rejoin Report By Teacher (SST792CL / SST792 / SST793 / SST793JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SGMCCU, SGMCCT, STCMST, MENUPRF, MENUCTL, SCHUAL, SGMCLS, SSTMTML2, SGMCLJL1, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1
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

Eleven reference/authorisation files and seven per-run work files are accessed by the
SST792 module. The batch first filters the **Class Master** to classes that
COMMENCED (actual commencement date within) the selected From..To period, extracts the
matching class set into a **Class Extraction** work file (SST791, not staged), and
then the aggregation program counts, for each class, the students who STARTED in the
month the class commenced: new intakes (New Intake / Conversion entry transactions)
and rejoins (Rejoin entry transaction). Each class is attributed to the **Class
Teacher Assignment** effective on the 15th of the class commencement month (and, when
no teacher was requested, the teacher's school must be in the selected school set).
The results go to the **Aggregation Work** file (counts in SSN001/SSN002), which the
print programs read through two sorted OPNQRYF views. The **School Selection**
(WRKDLC) and **Course Selection** (WRKDPT) work files carry the user's selection (or,
when blank, the all-authorised-schools / all-course-units set) between the screen
program and the batch. Two further per-run members (WRKSCN/WRKSCNL1) are created and
zeroed by the driver but never used by any staged program in between.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in the all-authorised-schools write |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; looped for the all-units write |
| Course Unit Register | SGMCCU | Read (batch) | Resolve unit number, course code, and unit name for output rows |
| Course Code | SGMCCT | Read (batch) | Resolve base number, sub-base, category, course name for output rows |
| Teacher Master | STCMST | Read | Keyed-teacher validation (screen); name parts (ARR004); teacher's school (STCSTR) for the batch school-scope test |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| School Authorization | SCHUAL | (commented-out use) | Sales team/staff store scope (240212 change); not effective in staged source |
| Class Master | SGMCLS | Read (batch) | OPNQRYF filter: class actual commencement date between From date 01 and To date 31 |
| Student Class Movement | SSTMTML2 | Read (batch, by class) | Per-student class enrolment records (start/end dates, entry transaction) |
| Class Teacher Assignment | SGMCLJL1 | Read (batch, by class) | Teacher in charge per date range; the assignment covering the 15th of the class commencement month attributes the class |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or all-authorised) schools for the run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or all) course units for the run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set (store, class number, class start/end dates, course unit number, assignment reference date) |
| Aggregation Work | WRKSSN | Read-write (per-run member) | One row per store/class/teacher with new-intake (SSN001) and rejoin (SSN002) counts plus course descriptors |
| Aggregation View | WRKSSNL2 | Read (per-run member, logical) | Logical member of WRKSSN used for the read/write in the aggregation program |
| Residual Work Files | WRKSCN / WRKSCNL1 | Created and zeroed only | Created/overridden by the batch driver and zeroed at end; no staged read/write in between (vestigial) |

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
batch to resolve the unit number (SGUNUM), the course code (SGCNUM), and the unit
name (SGUSNM) carried on the aggregation rows. Staged definition: SGMCCU.pf.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes; read in batch to resolve base number
(SGBNUM), sub-base (SGBSBS), category (SGBCAT), and course name (SGCSNM) for the
output rows. Staged definition: SGMCCT.pf.

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** teacher number (key), STFNAM/STLNAM/STONAM
(name parts used by ARR004), STCSTR (teacher's school, used for the batch
school-scope test and carried to the aggregation row). Definition not staged.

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
`(SCLASD *GE <From date 01>) *AND (SCLASD *LE <To date 31>)` -- classes that
commenced within the period. Staged definition: SGMCLS.pf.

**Attributes proven by staged usage:** SCLASD (class actual commencement date, used
in the filter and mapped into the query view). The rest of the record is processed by
SST791 (not staged).

### STUDENT_CLASS_MOVEMENT (physical file SSTMTML2, logical over SSTMTM.pf)

**Business Purpose:** One record per student per class; the enrolment start and the
entry transaction are what the aggregation counts.

**Attributes proven by staged usage:** SSMCSD (student start date; must fall inside
the class commencement month to be counted), SSMCED (student end date; zero = still
enrolled, normalised to 99999999; equal to start date = record skipped), SMTETX
(entry transaction: 11 = New Intake, 12 = Rejoin, 22 = Conversion; other values are
not counted). Staged definition: SSTMTML2.lf over SSTMTM.pf.

### CLASS_TEACHER_ASSIGNMENT (physical file SGMCLJL1, logical over SGMCLJ)

**Business Purpose:** Teacher assigned to a class over a date range; the assignment
covering the 15th of the class commencement month attributes the class. Staged
definition: SGMCLJL1.lf (base file SGMCLJ not staged).

**Attributes proven by staged usage:** SCJSDT (assignment start date), SCJEDT
(assignment end date), SCJTCH (assigned teacher number, carried to SSNTCH), SCJSTI
(teacher id, carried to SSNSTH), SCJDAY (day part, carried to SSNDAY).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run member holding the effective school set (the single
keyed school, or, when the field was blank, every school the user is authorised
for). Written by the screen on accept; read by the class extractor (SST791) and by
the aggregation program's teacher school-scope test. Staged definition: WRKDLC.pf.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run member holding the effective course-unit set (the
single keyed unit, or every unit in the lookup when the field was blank). Written by
the screen on accept; read by the class extractor (SST791). Staged definition:
WRKDPT.pf.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run member holding the extracted class set for the run.
Written by SST791 (not staged); read by the aggregation program. The staged WRKDBT
definition is the shared multi-member file whose member layout header reads "School
Debtor Trx File"; the layout for this module's member is as used by SST793.

**Attributes proven by staged usage (SST793):** WTRNUM (store, carried to SSNSTR),
WCLNUM (class number, key into the movement and assignment files, carried to
SSNCLN/SSNTX1), WSMCSD (class actual start date; its month is the counting window,
carried to SSNCMM/SSNASD), WSMCED (class actual end date; month computed but not
used by active code), WITEMN (course unit number, resolved via SGMCCU/SGMCCT),
WDATE (assignment reference date, set by the program to the 15th of the class
commencement month and used by the assignment lookup).

### AGGREGATION_WORK (physical file WRKSSN)

**Business Purpose:** One row per store/class/teacher carrying the counts and the
descriptors for the two reports.

**Attributes proven by staged usage:** key fields WTRNUM (store), QCLNUM (class
number), teacher number (ZCJTCH); SSNSTR (store), SSNCLN (class number), SSNTX1
(class number as text), SSNTCH (teacher number), SSNSCT (teacher's school, from
STCMST), SSNCMM (class commencement YYYYMM), SSNASD (class actual start date),
SSNSSD (assignment start date), SSNSTH (assignment teacher id), SSNDAY (assignment
day part), SSNUNM (unit number), SSNCNM (course code), SSNUSM (unit name), SSNBNM
(course base number), SSNSBS (sub-base), SSNCAT (category), SSNCSM (course name);
count fields SSN001 (new intake count), SSN002 (rejoin count); SSN003-SSN036 are
zeroed and unused in this module. Definition not staged.

### AGGREGATION_VIEW (physical file WRKSSNL2)

**Business Purpose:** Logical member over WRKSSN used for the keyed read/write in
the aggregation program. The two print views (WRKSSN1/WRKSSN2) are OPNQRYF query
views created by the driver over WRKSSN (not members). Definition not staged.

### RESIDUAL_WORK_FILES (physical files WRKSCN, WRKSCNL1)

**Business Purpose:** None evident in the staged source: the batch driver creates
and overrides these members and zeroes them at end, but no staged program reads or
writes them in between (leftover from an earlier design). Definitions not staged.

---

## 4. Relationship Descriptions

- **SCHOOL_MASTER hosts CLASS_MASTER:** a class belongs to a school/store; the
  aggregation row carries the class store (SSNSTR) and the sorting by school uses
  the teacher's school (SSNSCT).
- **COURSE_CODE codes the COURSE_UNIT_REGISTER:** each course unit has one course
  code (SGCNUM); the batch chains SGMCCU by WITEMN then SGMCCT by SGCNUM to resolve
  the descriptors.
- **COURSE_UNIT_REGISTER is offered in CLASS_MASTER:** a class offers a course unit
  (WITEMN in the extraction).
- **CLASS_MASTER is extracted into CLASS_EXTRACTION:** the OPNQRYF-filtered class set
  is written to the per-run WRKDBT member by SST791.
- **CLASS_MASTER has CLASS_TEACHER_ASSIGNMENT records:** assignments are keyed by
  class and span a date range; the aggregation uses the one covering the 15th of the
  class commencement month.
- **TEACHER_MASTER teaches via CLASS_TEACHER_ASSIGNMENT:** the assigned teacher
  (SCJTCH) is matched to STCMST; the teacher's school (STCSTR) drives the scope test
  and the row's school field.
- **CLASS_MASTER has STUDENT_CLASS_MOVEMENT records:** one record per student
  enrolment in the class, keyed by class for the SETLL/READ.
- **STUDENT_CLASS_MOVEMENT is counted into AGGREGATION_WORK:** students who started
  in the class commencement month with entry transaction 11/22 increment SSN001;
  entry transaction 12 increments SSN002.
- **CLASS_TEACHER_ASSIGNMENT attributes counts to AGGREGATION_WORK:** the covering
  assignment supplies the teacher and the assignment descriptors on the row.
- **AGGREGATION_WORK is viewed sorted as AGGREGATION_VIEW / query views:** the
  aggregation program reads/writes WRKSSNL2; the driver sorts WRKSSN into WRKSSN1
  (detail) and WRKSSN2 (summary) for the print programs.
- **USER_PROFILE_PREFERENCE authorises SCHOOL_SELECTION:** the internal user number
  from MENUPRF drives the SGM527 checks that decide which schools enter the
  selection.
- **SCHOOL_SELECTION references SCHOOL_MASTER; COURSE_SELECTION references
  COURSE_UNIT_REGISTER:** the selection members hold stores (STRNUM) and course unit
  numbers (SGUNUM).
- **CLASS_EXTRACTION references CLASS_MASTER:** the extraction rows carry class
  numbers and the class commencement date.

---

## 5. Key Design Notes

- **Period bound is class commencement, not activity:** the driver's OPNQRYF
  predicate selects classes whose actual commencement date (SCLASD) falls inside
  day 01 of the From month to day 31 of the To month. This differs from the sibling
  "active during the period" predicate used by the Enrolment & Dropout By Active Mth
  module.
- **One counting window per class:** the aggregation window is the whole month of the
  class's actual start date (day 01 to day 31); the former month-iteration loop in
  SST793 is commented out, so each class is counted exactly once per run and only
  SSN001/SSN002 are populated.
- **Teacher attribution date:** the class teacher is resolved as of the 15th of the
  class commencement month (the program computes day 01 + 14). A zero-length
  assignment (start = end) never matches.
- **School scope in batch:** unless a teacher number was requested, the teacher's
  own school must be in the per-run school set (WRKDLC); otherwise the class's
  counts are dropped without a row.
- **Row key:** store + class number + teacher; an existing row for that key is
  updated, otherwise a new row is written. The count fields are assigned (not
  added) to the new intake/rejoin counts.
- **Per-run isolation:** every file touched in batch is a per-run member (MBRGET /
  ADDMBR / ADDLFMBR lifecycle, ZAPMBR at end); the same member name travels from the
  controller to the batch job as a parameter.

---

## 6. Known Gaps and Migration Notes

- **Definitions not staged:** STCMST, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1 (and the
  base files SGMCLJ, SSTMTM's base is staged as SSTMTM.pf). Their record layouts are
  known only from usage in the staged programs.
- **WRKDBT is shared:** the staged WRKDBT.pf shows the "School Debtor Trx File"
  member layout; the module's own member layout (written by SST791, not staged) is
  documented from SST793's usage.
- **SST791 not staged:** the exact class-selection rules between the OPNQRYF-filtered
  class master and the WRKDBT rows (including which fields are copied) cannot be
  documented.
- **Print side not staged:** SST796, SST800, and any printer files are absent; the
  staged driver contains no OVRPRTF statements, so page formats and destinations
  cannot be documented.
- **Vestigial members:** WRKSCN/WRKSCNL1 are created and zeroed but never used by any
  staged program; the aggregation layout's SSN003-SSN036 count fields are zeroed and
  unused.
- **Migration note:** the per-run multi-member work-file pattern and the silent-drop
  of unattributed classes should be replaced by an explicit, queryable store and an
  exception report in any modernisation.

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School Base (when single value) | Must exist in the School Master (TBLSTR) | "School base selected does not exist." |
| V-002 | School Base (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Course Unit (when single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-004 | Teacher # (when entered) | Must exist in the Teacher Master (STCMST) | "Teacher # is not valid." |
| V-005 | Commencement Month From | Must not be blank | "Commencement month start from must not be blank !" |
| V-006 | Commencement Month From | Valid YYYYMM calendar month (SGM525) | "Commencement month must be in YYYYMM format." |
| V-007 | Commencement Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | Commencement Month To | Must not be blank | "Commencement month to must not be blank !" |
| V-009 | Commencement Month To | Valid YYYYMM calendar month (SGM525) | "Commencement month to must be in YYYYMM format." |
| V-010 | Commencement Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | Month To vs Month From | To must be >= From (no span cap in this module) | "Commencement month to must be >=Commencement month from." |
| V-012 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-013 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search Criteria | Commencement months From/To, school, course unit, optional teacher #, optional run-at date/time | Entered on the screen; drives the batch run |
| Per-Run Member | The member name obtained from MBRGET and created in the work files | Allocated at CLP start (WRKDPT/WRKDLC) and batch start (WRKDBT/WRKSSN/WRKSSNL2/WRKSCN/WRKSCNL1); zeroed at end/cancel |
| School Set | The WRKDLC member contents (single school, multi-set, or all-authorised loop) | Written on Accept (screen); read by SST791 and by the teacher-scope test in SST793 |
| Course Set | The WRKDPT member contents (single unit, multi-set, or full register) | Written on Accept (screen); read by SST791 |
| Class Set | The WRKDBT member contents written by SST791 (classes that commenced within the period) | Created in batch; input to the aggregation |
| Aggregation Set | The WRKSSN member contents written by SST793 (one row per store/class/teacher with the intake/rejoin counts) | Created in batch; consumed by the print programs |
| Sorted Views | OPNQRYF views WRKSSN1 (detail) and WRKSSN2 (summary) over WRKSSN | Created immediately before each print call; closed after |
| Job Submission | SBMJOB of SST793JQ (immediate or scheduled) | Created on Accept; runs in the print job queue as job RET_DRP |

---

## 12. Database Analysis

### 12.1 TBLSTR -- School Master

Staged definition (TBLSTR.pf). Used: chain by store number for single-school
validation and name (STRNAM) in the screen program; sequential loop in the screen's
selection write (WRTDTA) to build the all-authorised-schools set, with SGM527
applied per school.

### 12.2 SGMCCUL1 -- Course Unit Lookup

Staged definition (SGMCCUL1.lf). Used: keyed by the 8-character course unit name
for screen validation; SGUDSC (description) and SGUNUM (course unit number)
resolved on screen; the full register is looped in WRTDTA when no course unit was
keyed, writing every unit to the course selection.

### 12.3 STCMST -- Teacher Master

Definition not staged. Used: chain by teacher number for the keyed-teacher
validation and name parts (STFNAM/STLNAM/STONAM) via ARR004 on screen; in batch the
assigned teacher is chained (existence) and STCSTR (teacher's school) drives the
school-scope test and the row's school field (SSNSCT).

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
on the condition `(SCLASD *GE <From date 01>) *AND (SCLASD *LE <To date 31>)`
(classes that commenced within the period), mapping SCLASD into the view for the
extractor.

### 12.8 SSTMTML2 -- Student Class Movement

Staged definition (SSTMTML2.lf over SSTMTM.pf). Used in batch: read by class number
(SETLL/READ) for the intake/rejoin counting. Fields in use: SSMCSD (student start
date; must fall in the class commencement month), SSMCED (student end date; zero =
still enrolled, normalised to 99999999; equal to start date = skipped), SMTETX
(entry transaction: 11 = New Intake, 12 = Rejoin, 22 = Conversion; other values not
counted).

### 12.9 SGMCLJL1 -- Class Teacher Assignment

Staged definition (SGMCLJL1.lf; the base file SGMCLJ is not staged). Used in batch:
read by class number to find the assignment covering the 15th of the class
commencement month. Fields in use: SCJSDT (assignment start date), SCJEDT
(assignment end date), SCJTCH (assigned teacher number), SCJSTI (teacher id carried
to SSNSTH), SCJDAY (day part carried to SSNDAY).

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
member carries the selected (or derived) school set and course-unit set between the
screen and the batch programs.

### 12.13 WRKDBT -- Class Extraction

Staged definition (WRKDBT.pf, shared multi-member file; the staged member's header
reads "School Debtor Trx File"). In this module's per-run member, as used by
SST793: store WTRNUM, class number WCLNUM, class actual start date WSMCSD (its
month is the counting window), class actual end date WSMCED, course unit number
WITEMN, and WDATE (assignment reference date, set by SST793 to the 15th of the
class commencement month). The 08/06/2011 recompile note records an added
StudentType field on the file. The exact population of the member is done by
SST791 (not staged).

### 12.14 WRKSSN / WRKSSNL2 -- Aggregation Rows and Logical Member

Definitions not staged. WRKSSN holds one aggregation row per store/class/teacher
keyed by WTRNUM, QCLNUM, and the teacher number, with the new-intake count
(SSN001), the rejoin count (SSN002), 34 further zeroed count fields (SSN003-
SSN036), and the descriptive fields documented in section 3.8. WRKSSNL2 is the
logical file (per-run member) over WRKSSN used for the keyed read/write in SST793;
the OPNQRYF query views (WRKSSN1/WRKSSN2) additionally order by the per-report key
fields.

### 12.15 WRKSCN / WRKSCNL1 -- Residual Work Files

Definitions not staged. The batch driver creates and overrides these members
(ADDMBR/ADDLFMBR) and zeroes them at end, but no staged program reads or writes
them in between -- vestigial. Purpose: Unable to determine from source code.

### 12.16 ERD Diagram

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
  |  School, Course Unit, Teacher #, Commencement Month From/To,
  |  optional Run at Date/Time
  v
SST792 validation chain
  |-- read: MENUPRF (user profile -> internal user number)
  |-- read: MENUCTL (header/footer)
  |-- call: DATGET / DATCHG / DATE10 (screen date with century)     [INIT]
  |-- read: TBLSTR (school existence + name) + call SGM527 (authority) [CHKSTR]
  |-- read: SGMCCUL1 (course unit existence + description)         [CHKCRU]
  |-- read: STCMST (teacher existence + name) + call ARR004
  |-- call: SGM525 / DAT506 / DAT507 (month validity, year range, conversion)
  |-- call: DAT505 / IDATE / DATCHG (run-at date validity and conversion)
  v
Cmd07 Accept
  |-- WRTDTA: write school set to WRKDLC (single, multi, or all-authorised loop)
  |-- WRTDTA: write course set to WRKDPT (single, multi, or full register)
  |-- return success code to the controller
  v
SST792CL
  |-- MENU16 option 9322 -> print job queue
  |-- SBMJOB SST793JQ as job RET_DRP (immediate or SCDDATE/SCDTIME)
  |-- MSGJOBQ 'NWI_RJN'
  v
SST793JQ (batch)
  |-- ADDMBR/ADDLFMBR: WRKDBT, WRKSSN, WRKSSNL2 (+ vestigial WRKSCN/WRKSCNL1); overrides
  |-- OVRDBF SGMCLS; OPNQRYF where (SCLASD >= From 01) AND (SCLASD <= To 31)
  |-- CLRPFM WRKDBT; CALL SST791 PARM(&TCHN)  [not staged]
  |      (reads WRKDLC school set, WRKDPT course set; writes WRKDBT class set)
  |-- CLRPFM WRKSSN; CALL SST793 PARM(&FRYM &TOYM &TCHN)
  |      |-- delete residual WRKSSNL2 records
  |      |-- per class in WRKDBT:
  |      |      window = whole class commencement month (day 01..day 31), ref date = 15th
  |      |      read SSTMTML2 by class -> new intake (SMTETX 11/22, start in window)
  |      |      read SSTMTML2 by class -> rejoin (SMTETX 12, start in window)
  |      |      resolve teacher (SGMCLJL1 + STCMST + WRKDLC scope) -> WRTSSN
  |      |-- write/update WRKSSN rows (counts in SSN001 intake / SSN002 rejoin)
  |-- ADDMBR/ADDLFMBR/OVRDBF WRKSCN/WRKSCNL1 (vestigial)
  |-- OPNQRYF (SSNSCT SSNTCH SSNCNM SSNUSM) OPNID(WRKSSN2); CALL SST800
  |-- OPNQRYF (SSNSCT SSNTCH SSNCMM SSNCSM SSNUSM SSNSTR SSNCLN) OPNID(WRKSSN1); CALL SST796 PARM(&FRYM &TOYM)
  |-- END: DLTOVR *ALL; ZAPMBR x7
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SST792FM)

Display file: 24 x 80, *DS3, CHGINPDFT(CS), MSGLOC(24), KEEP, BLINK, PRINT;
command formats CF01, CF02, CF04, CF07. The DDS record TEXT reads "Event
performance reporting selection screen" (carried over from a sibling module); the
displayed title is program-set.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SST792' | Text | Program id |
| 1,20 | CTLCTR (40A, reverse) | Output | Centred system name (System Control) |
| 1,65-71 | 'Date:' + SCDATE (8Y, underlined yellow, '  /  /    ') | Output | Today's date with century |
| 2,20 | TITLE (40A, reverse) | Output | Screen title; set by the program from TTL,1 ('New Intake & Rejoin Report By Teacher') |
| 2,65-71 | 'Time:' + TIME (colon edit, underlined yellow) | Output | Current time |
| 4,3 | 'School Base:' label | Text | School prompt |
| 4,16 | WTRNUM (3Y 0, Z edit) | Input | Single school number; highlight/protect indicator 21; write-protected (N22) when multi-selected; hint '(Blank = all authorised schools)' when blank |
| 4,21 | WTRNAM (40A, pink) | Output | Resolved school name or blank hint |
| 6,3 | 'Course Unit:' label | Text | Course unit prompt |
| 6,16 | WGUSNM (8A) | Input | Single course unit name; highlight/protect indicators 23/24; write-protected (N24) when multi-selected; hint '(Blank = all)' when blank |
| 6,26 | WGUDSC (40A, yellow) | Output | Resolved course unit description or blank hint |
| 8,3 | 'Teacher #..:' label | Text | Teacher prompt |
| 8,16 | WTCNUM (5Y 0, EDT4) | Input | Optional teacher number; highlight/protect indicator 29 |
| 8,26 | WTCNAM (40A, blue) | Output | Resolved teacher name (ARR004) |
| 10,3 | 'Commencement Month From :' label | Text | Period prompt |
| 10,29 | WFRYM (6Y 0, EDT4) | Input | From month YYYYMM; highlight/protect indicator 25 (no default -- opens blank) |
| 10,36 | 'To' label | Text | -- |
| 10,39 | WTOYM (6Y 0, EDT4) | Input | To month YYYYMM; highlight/protect indicator 27 (no default -- opens blank) |
| 10,47 | '(YYYYMM)' | Text | Format hint |
| 16,10 | 'Run at Date.......:' label | Text | Schedule prompt |
| 16,30 | WWRUND (8Y 0, '  /  /    ') | Input | Run-at date DD/MM/YYYY; highlight/protect indicator 31 |
| 16,42 | '(DD/MM/YYYY)' | Text | Format hint |
| 17,10 | 'Run at Time.......:' label | Text | Schedule prompt |
| 17,30 | WRUNTM (6Y 0, '  :  :  ') | Input | Run-at time HH:MM:SS; highlight/protect indicator 32 |
| 17,42 | '(HH:MM:SS)' | Text | Format hint |
| 21,10 | ERROR (60A, red, high intensity) | Output | Validation error message |
| 22,2 | CTLSCR (78A) | Output | Screen footer (System Control) |
| 23,2 | 'Cmd 01 = Return' | Text | Exit |
| 23,26 | 'Cmd 02 = Multi School' | Text | Multi-school selection |
| 23,54 | 'Cmd 07 = Accept Selections' | Text | Accept |
| 24,26 | 'Cmd 04 = Multi Course Unit' | Text | Multi-course selection |

Field highlighting on error: school (21), school-multi (22), course unit (23/24),
teacher (29), From month (25), To month (27), run-at date (31), run-at time (32)
-- reverse video with protection.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| 1. Detail (per class) | Always (no selection) | SST796 print program (not staged) reading the WRKSSN query view ordered by school (SSNSCT), teacher, class commencement month, course name, course unit name, store, class; the driver passes the From and To months | New intake and rejoin counts per class. Exact layout: Unable to determine from source code (SST796 not staged) |
| 2. Summary (by teacher, course) | Always (no selection) | SST800 print program (not staged) reading the WRKSSN query view ordered by school (SSNSCT), teacher, course number, course unit name | Summary of new intake and rejoin counts by teacher and course. Exact layout: Unable to determine from source code (SST800 not staged) |

The staged batch driver contains NO OVRPRTF statements; the physical printer files
and their delivery destination are Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST792CL | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST792CL, SST793JQ | Create work-file members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | SST793JQ | Create logical work-file members | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST792CL, SST793JQ | Zero work-file members (cleanup) | Available (staged in _SUBPROGRAMS) |
| MENU16 | SST792CL, SST793JQ | Resolve print job queue from control option 9322 | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | SST792CL | Job message 'NWI_RJN' | Available (staged in _SUBPROGRAMS) |
| SST632 | SST792 (Cmd02) | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | SST792 (Cmd04) | Multi-course unit selection | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST792 (CHKSTR + WRTDTA) | School access authority check (active) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST792 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST792 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST792 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SST792 (INIT) | Current date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | SST792 (INIT) | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | SST792 (INIT) | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | SST792 | Run-at date century handling | Available (staged in _SUBPROGRAMS) |
| IDATE | SST792 | Run-at date validity check | Available (staged in _SUBPROGRAMS) |
| ARR004 | SST792 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SST793JQ | SST792CL | Batch job driver | This module |
| SST793 | SST793JQ | Per-class intake/rejoin aggregation | This module |
| SST791 | SST793JQ | Class extraction | Not found |
| SST796 | SST793JQ | Detail print program | Not found |
| SST800 | SST793JQ | Summary print program | Not found |

IBM i commands used (not programs): CHGVAR, MONMSG, SBMJOB, OVRDBF, CLRPFM,
OPNQRYF, CLOF, DLTOVR, GOTO/CMDLBL.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SST792FM | SCRN1 | Selection screen (fields, schedule, error line) |

---

## 17. Error Handling

Errors are handled with a compile-time message table (ERR, 20 elements, 60
characters each, shown on DSPF line 21 in red) and per-field highlight indicators.
Three display-string constants (DSC,1-3) and one title constant (TTL,1) supply the
name-field hints and the screen title. No errors are raised to the operating
system; the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School base selected does not exist." | Single school not in TBLSTR | WTRNUM (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | WGUSNM (23) |
| ERR,3 | "At least one report must be selected." | Declared only; no report selection exists in this module (vestigial) | -- |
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
| ERR,14 | "Months difference must not be greater than 13 months." | Declared only; no span check exists in this module | -- |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school | WTRNUM (21) |
| ERR,16 | "Commencement month to must not be blank !" | To month blank | WTOYM (27) |
| ERR,17 | "Commencement month to must be in YYYYMM format." | SGM525 rejects To month | WTOYM (27) |
| ERR,18 | "Commencement month to must be >=Commencement month from." | To < From | WFRYM/WTOYM (25/27) |
| ERR,19 | "Month as at must be >= commencement month to." | Declared only; vestigial | -- |
| ERR,20 | "Teacher # is not valid." | Teacher not in STCMST | WTCNUM (29) |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields). Title:
TTL,1 "New Intake & Rejoin Report By Teacher". The DAT506 year-range message is
written by DAT506 itself into the error line, not from this table.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows ERR,15. Active in this module (the sales-team/staff SCHUAL chain from the same 240212 change is commented out) |
| All-schools authority | In the screen's selection write, when no school is keyed, the School Master loop calls SGM527 per school and writes only authorised schools to WRKDLC |
| Batch school scope | A class is attributed to a teacher only when the teacher's school is in the WRKDLC school set, unless the teacher number was explicitly requested |
| Write authority | Screen program writes only to the per-run work files (WRKDLC, WRKDPT); batch programs write only to WRKDBT/WRKSSN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST792CL]
    CLP --> MBRGET[MBRGET member name]
    CLP --> ADDMBR[ADDMBR add members]
    CLP --> MAIN[SST792 main program]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP --> ZAPMBR[ZAPMBR zero members]
    CLP --> JQ[SST793JQ batch driver, job RET_DRP]
    JQ --> ADDLFMBR[ADDLFMBR logical members]
    JQ --> SST791[SST791 class extraction, not staged]
    JQ --> SST793[SST793 per-class aggregation]
    JQ --> PRT1[SST796 detail print, not staged]
    JQ --> PRT2[SST800 summary print, not staged]
    MAIN --> SST632[SST632 multi-school]
    MAIN --> SST633[SST633 multi-course]
    MAIN --> AUTH[SGM527 school authority]
    MAIN --> UTILS[SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004]
    SST793 --> FILES[(SSTMTML2, SGMCLJL1, STCMST, SGMCCU, SGMCCT, WRKDLC, WRKDBT, WRKSSNL2)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SST792CL | 1 |
| 2 | MBRGET, ADDMBR, SST792, MENU16, MSGJOBQ, ZAPMBR, SST793JQ | 2 |
| 3 | SST632, SST633, SGM527, SGM525, DAT505-DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004, ADDLFMBR, SST791, SST793, SST796, SST800 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SST792FM screen file] --> RPG[SST792]
    CLP[SST792CL] --> RPG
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
    CLP --> JQ[SST793JQ]
    JQ --> ADDLFMBR[ADDLFMBR]
    JQ --> SGMCLS[(SGMCLS via OPNQRYF)]
    JQ --> SST791[SST791 not staged]
    JQ --> SST793[SST793]
    JQ --> PRT[SST796, SST800 not staged]
    JQ --> WRKB[(WRKDBT, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1)]
    SST793 --> FILES[(SSTMTML2, SGMCLJL1, STCMST, SGMCCU, SGMCCT, WRKDLC, WRKDBT)]
```

Not staged: SST791, SST796, SST800, any printer files (no OVRPRTF in the staged
driver), the work file definitions WRKSSN/WRKSSNL2/WRKSCN/WRKSCNL1, and the
teacher master definition STCMST. All other dependencies are staged.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III and
  OPM CL. Programs reference database files and other programs by simple name
  without library qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file, single record (SCRN1),
  KEEP/BLINK, command-key routing (Cmd01/02/04/07), per-field highlight
  indicators 21-25, 27, 29, 31/32.
- **Data access:** keyed chains for reference lookups; sequential loops for the
  all-authorised-school and all-course-unit writes in the screen's selection
  write; per-class keyed reads of the movement and assignment files in batch;
  OPNQRYF query views over the class master (filter) and the aggregation file
  (sort, two views).
- **Controller pattern:** two-phase controller (member allocation + interactive ->
  job submission). No authentication phase in the staged source; the school
  authorisation checks live in the screen program.
- **Batch pattern:** per-run multi-member work files (MBRGET/ADDMBR/ADDLFMBR/
  ZAPMBR lifecycle), CLRPFM before each extraction/aggregation, OPNQRYF sorted
  views over WRKSSN for both reports, independent print programs per report, no
  OVRPRTF overrides in the staged driver.
- **Error model:** screen-level compile-time message table with field
  highlighting; DAT506 writes its own message text into the error line.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain, submission, and batch chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to batch and leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A / 12.16 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low to moderate: one screen program with a straightforward validation chain and
  two validation subroutines (CHKSTR, CHKCRU); one batch aggregation RPG (SST793)
  with a single per-class loop, five subroutines, and a two-value count mapping in
  MOVVAL; two CL programs (controller and driver) that are mostly linear.

### 23.2 Notable Patterns

- No authentication gate in the controller (no SGM580/GETUSR); consistent with the
  report-family pattern of menu-level access control.
- The SGM527 school-authority check is ACTIVE on screen, both in CHKSTR and in the
  all-schools selection write (WRTDTA); the sales-team/staff (SCHUAL) portion of the
  same 240212 change is commented out -- identical to the sibling SST787 module.
- The class filter "commenced within the period" (SCLASD >= From 01 AND SCLASD <=
  To 31) is built in the driver with OPNQRYF QRYSLT rather than inside an RPG
  program -- the period bounds are computed in CL (month day 01 / month day 31).
- The former per-month loop in SST793 (XFRYM DOWLE, with the STREND re-call and
  ENDDO) is commented out (lines 71, 119-120); the module now counts each class
  exactly once, in its own commencement month.
- The counts are ASSIGNED (not added) to SSN001/SSN002; with one pass per class this
  is correct, but a re-run of the same member without CLRPFM would overwrite rather
  than accumulate.
- Classes with no qualifying teacher assignment (or outside the selected schools)
  are silently dropped -- no row, no warning, no exception output.
- Job queue resolved dynamically via MENU16 option 9322 rather than hard-coded.
- Date-stamped modification lines (column 1-5 stamps such as 240212, 22116) mark
  the modified lines throughout the staged source; the spec character on those lines
  sits in column 6 and the lines are active code (column 7 blank), while lines with
  a '*' in column 7 are true comments.

### 23.3 Missing Documentation

- SST791 (class extraction) not staged: the exact WRKDBT population rules and which
  fields of the filtered class master are copied are Unable to determine from
  source code.
- SST796, SST800 and any printer files not staged: report column layouts, page
  breaks, and delivery cannot be documented; the staged driver has no OVRPRTF
  statements.
- WRKSSN/WRKSSNL2/WRKSCN/WRKSCNL1 definitions not staged: the aggregation record
  layout is known from usage (sort keys, count fields SSN001-SSN036, and the field
  assignments in WRTSSN) but the full definitions are not.
- STCMST definition not staged: attribute list inferred from usage (STFNAM/
  STLNAM/STONAM, STCSTR).
- Local working fields of SST793 (WSTRD, WENDD, WXSTRD, WXENDD, N, WSTYM, WENYM,
  WNWICN, WRJNCN, ZCJTCH, ZTCSTR, KEY1) are used but their D-spec declarations are
  not present in the staged copy; the declaration location is Unable to determine
  from source code.

### 23.4 Commented-out / Removed Code

- **Sales-team/staff scope check disabled:** the SCHUAL F-spec (line 17) and the
  CHAIN SCHUAL statements in CHKSTR (line 424) and WRTDTA (line 345) from the
  240212 change are commented out; only the SGM527 check is effective.
- **Month loop removed:** the XFRYM DOWLE loop and its closing STREND/ENDDO in
  SST793 (lines 71, 119-120) are commented out; the extra window condition SSMCED
  IFGE WSTRD (line 97) is commented out as well.
- **DSPF TEXT mismatch:** the display file record TEXT reads "Event performance
  reporting selection screen" -- a label carried over from a related report; the
  displayed title is the program-set one (TTL,1).
- **Unused error messages:** ERR,3/ERR,4 (report selection), ERR,11/12/13/19 (As At
  month), and ERR,14 (13-month span cap) are declared but never used by active code
  (leftovers from sibling modules that have those features).
- **Vestigial driver variables:** &ASDATE/&ASDATC are declared and copied but never
  set (As At leftover); a second MONMSG CPF0818 (line 52) follows the teacher
  conversion with no preceding CHGVAR.
- **Vestigial batch members:** WRKSCN/WRKSCNL1 are created, overridden, and zeroed
  but never used by any staged program in between.
- **Vestigial aggregation columns:** SSN003-SSN036 are zeroed by INTDTL but never
  written; WENYM (class end month) is computed but not used by active code;
  XFRYM/N/WXSTRD/WXENDD remain from the removed month loop.
- **Redundant job-queue lookup:** the batch driver re-resolves the job queue
  (MENU16 option 9322) although the job already runs in that queue; the result is
  not used.
- **Shared job name:** the batch job always runs as RET_DRP, a name also used by the
  sibling Enrolment & Dropout By Comm. Month module; concurrent runs of the two
  modules share the job name.
- **Shared work file header:** the staged WRKDBT definition carries the header text
  "School Debtor Trx File" -- the file is a shared multi-member work file reused
  across modules.
- **Inconsistent MSGJOBQ call style:** the scheduled path uses the literal form
  (CALL MSGJOBQ 'NWI_RJN  ') while the immediate path uses CALL PGM(MSGJOBQ)
  PARM('NWI_RJN   ').
- **08/06/2011 recompile note:** the SST793 header records a recompile due to the
  added StudentType field on WRKDBT.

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
| WRKDBT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS\WRKDBT.pf (shared multi-member file; staged member header "School Debtor Trx File") |
| WRKSSN | Read-write (per-run member) | Not found | Definition not staged |
| WRKSSNL2 | Read-write (per-run member, logical) | Not found | Definition not staged |
| WRKSCN / WRKSCNL1 | Created/zeroed only (batch) | Not found | Definitions not staged; vestigial in the staged driver |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SST792 / SST792CL / SST793 / SST793JQ | This module | This module |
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
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SST791 | Class extraction | Not found |
| SST796 | Detail print | Not found |
| SST800 | Summary print | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST792FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (detail report) | Unable to determine from source code -- no printer file is referenced in the staged driver (no OVRPRTF statements) |
| (summary report) | Unable to determine from source code -- as above |

### A.5 Summary

16 database/work file entries: 11 available (TBLSTR, SGMCCUL1, MENUPRF, MENUCTL,
SCHUAL, SGMCLS, SSTMTML2, SGMCLJL1, SGMCCU, SGMCCT, WRKDLC/WRKDPT, WRKDBT), 5 not
found (STCMST, WRKSSN, WRKSSNL2, WRKSCN/WRKSCNL1). 25 programs in the call map: 18
available, 4 in this module (SST792, SST792CL, SST793, SST793JQ), 3 not found
(SST791, SST796, SST800). 1 display file (staged). Printer files: not referenced in
the staged driver.

---

## Appendix B: Source Code Listing

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST792CL.CLP | 79 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST792CL.CLP |
| SST792.RPG | 527 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST792.RPG |
| SST792FM.DSPF | 113 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST792FM.DSPF |
| SST793.RPG | 316 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST793.RPG |
| SST793JQ.CLP | 102 | 01_SOURCE_FILE\SST792_Intake_Rejoin_Report_By_Teacher\SST793JQ.CLP |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SST792CL (6 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDPT/WRKDLC members | Available (staged in _SUBPROGRAMS) |
| SST792 | Selection screen (returns selections + cancel code) | This module |
| MENU16 | Resolve print job queue (option 9322) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job message 'NWI_RJN' | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero members on cancel | Available (staged in _SUBPROGRAMS) |
| (SBMJOB) | Submit SST793JQ as job RET_DRP | IBM i command |

### D.2 SST792 (12 called programs)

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

### D.3 SST793JQ (8 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Job queue lookup (result unused) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDBT/WRKSSN/WRKSCN members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Create WRKSSNL2/WRKSCNL1 logical members | Available (staged in _SUBPROGRAMS) |
| SST791 | Class extraction | Not found |
| SST793 | Per-class intake/rejoin aggregation | This module |
| SST796 | Detail print (receives From/To months) | Not found |
| SST800 | Summary print | Not found |
| ZAPMBR | Zero members at end | Available (staged in _SUBPROGRAMS) |

### D.4 SST793 (no called programs)

SST793 performs no program calls; all of its work is file I/O (SSTMTML2,
SGMCLJL1, STCMST, SGMCCU, SGMCCT, WRKDLC, WRKDBT, WRKSSNL2) inside its five
subroutines.

*End of SST792 Complete Functional Specification (Business View v2.0)*
