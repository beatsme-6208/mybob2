# SST820 -- Retention To Extension By End Mth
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.14 |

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

The Retention To Extension By End Mth module (SST820) lets an authorised user select
a class actual end-month period (From / To month, YYYYMM; the To month opens
defaulted to the current month, the From month is blank), a school, a course unit,
an optional teacher, and at least one of two reports, and submit a background print
job. The batch driver (SST821JQ) filters the class master to classes whose ACTUAL
END date falls within the period, delegates the class/student extraction to SST781
and the aggregation to SST778 (shared SST777-family programs, not staged), prints
the selected report(s) (SST822 for report 1; SST782 plus SST823 for report 2, all
not staged), and cleans up all twelve per-run work-file members. This module was
modified from SST777 on 09/01/2007 (Janice Tay); it is the "end month" view of the
retention-to-extension report family.

| Property | Value |
|---|---|
| Module Name | Retention To Extension By End Mth |
| Primary Program | SST820 |
| Controller | SST820CL |
| Screen File | SST820FM (SCRN1) |
| Batch Driver | SST821JQ |
| Batch Extraction / Aggregation | SST781 / SST778 (shared SST777-family programs, not staged) |
| Batch Job Name | SST821JQ |
| Screen Title (as set by program) | Retention to Extension Course By End Mth |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

### 1.1 Source Files Analyzed

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST820CL.CLP | 81 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST820CL.CLP |
| SST820.RPG | 537 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST820.RPG |
| SST820FM.DSPF | 133 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST820FM.DSPF |
| SST821JQ.CLP | 138 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST821JQ.CLP |

Not staged (referenced by the above): SST781 (class/student extraction), SST778
(aggregation), SST822 (report 1 print), SST782 and SST823 (report 2 print), any
printer files (the staged driver contains no OVRPRTF statements), and the work file
definitions WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN (plus the logical members
WRKDBTL3/WRKPSTL1/WRKSCNL1/WRKEANL4 and the query views WRKSSN1/WRKSSN2/WRKDBT2).

### 1.2 Scope

**In scope:** the selection screen and its validations (including the report
selection and the defaulted To month); the controller's member allocation and job
submission; the batch driver's member creation, class filter, extraction/aggregation
calls, flag-guarded report printing, and cleanup.

**Out of scope:** the report layouts (print programs not staged); the extraction
and aggregation internals (SST781/SST778 not staged); maintenance of the underlying
master data; the sibling retention-to-extension modules of the SST777 family; the
Cmd06 "Search Teacher#" function (key declared on the screen, no handler in the
staged source).

---

## 2. Program Overview

### 2.1 SST820CL -- CL Controller

OPM CL program, 81 lines staged. Header: "CL for SST820 - modify from SST777"
(Janice Tay, 09 Jan 2007). Responsibilities:

- No authentication call (no SGM580/GETUSR in the staged source).
- Obtain a work-file member name (MBRGET) and create members in WRKDPT and WRKDLC
  (ADDMBR); override both files to the member (lines 33-37).
- CALL SST820 with 8 parameters (From month, To month, teacher number, report 1
  flag, report 2 flag, run-at date, run-at time, cancel code); receive the
  selections back (lines 39-40).
- On "CANCEL  " (8-character compare): zero the two members (ZAPMBR), remove
  overrides (DLTOVR *ALL), end (lines 42-44, 78-81). A commented-out `GOTO
  INTERACT` (line 46) is a leftover from the SST777 base.
- On success: look up menu control option 8228 (CHGVAR + MENU16) to obtain the
  print job queue (&RUNQ); convert the months and teacher number to character
  form; SBMJOB CALL SST821JQ under job name SST821JQ in &RUNQ -- scheduled with
  SCDDATE/SCDTIME when a run-at date was keyed (&XRUNDT non-zero), immediately
  otherwise; raise a job message via MSGJOBQ ('SST821JQ'); remove overrides and
  end (lines 50-76).

### 2.2 SST820 -- Selection Screen RPG

OPM fixed-format RPG, 537 lines staged. Single display file record SCRN1 (24 x 80,
MSGLOC 24, KEEP/BLINK). File specs: SST820FM (CF), TBLSTR (IF E K), MENUCTL (IF E),
MENUPRF (IF E K), STCMST (IF E K), SGMCCUL1 (IF E K), WRKDPT (UF E K A), WRKDLC
(UF E K A); the SCHUAL F-spec from the 280212 change (stamped 28022F*) is
commented out. Compile-time constants: TTL 1x40 (title), DSC 4x45 (field hints),
ERR 17x60 (error messages). Responsibilities:

- Resolve the signed-in user profile to an internal user number (MENUPRF); read the
  system control record (MENUCTL) for header/footer; screen date with century
  (INIT subroutine, lines 474-512; the From month is NOT defaulted, but the To
  month IS set to the current month: SYSDAT DIV 100 -> WTOYM, line 510).
- Screen title set from TTL,1 ('Retention to Extension Course By End Mth');
  blank-field hints from DSC,1 ('(Blank = all)') / DSC,2 ('(Blank = all authorised
  schools)'); multi-selection hint from DSC,3 ('Multi-selected'). DSC,4 ('(Blank =
  all teachers)') is declared but no teacher-hint field exists on the screen.
- Command keys: Cmd01 Return (cancel), Cmd02 Multi School (SST632), Cmd04 Multi
  Course Code (SST633), Cmd07 Accept Selections. Cmd06 (Search Teacher#) is
  declared on the screen (CF06) but has no handler in the staged source.
- Validation chain on Enter (school, course unit, optional teacher, two months with
  To >= From, report selection, optional run-at date/time).
- On success write the selection sets to WRKDLC (schools) and WRKDPT (course units)
  (WRTDTA, lines 339-414) and return "ACCEPT".

### 2.3 SST820FM -- Display File

One record format (SCRN1), 133 lines staged: header, school field, course unit
field, teacher field, class actual end month From/To (line 10, From at column 33,
To at column 45), the "Report(s) Include" box pair (lines 13-14), optional run-at
date/time (lines 18-19), one error line (line 21, blinking high intensity), footer,
and command-key help lines (23/24). The DDS record TEXT reads "Event performance
reporting selection screen" -- a label carried over from a sibling module; the
displayed title is the program-set one. See section 14.

### 2.4 SST821JQ -- Batch Job Driver

OPM CL program, 138 lines staged. Parameters: &FRYMC, &TOYMC (character months),
&TCHNC (character teacher number), &REP1, &REP2 (report flags), &MBR1. This module
has NO staged batch RPG: the extraction (SST781) and aggregation (SST778) are
shared SST777-family programs and are not staged, and the print programs SST822,
SST782 and SST823 are not staged. Responsibilities:

- Re-resolve the job queue (MENU16 option 8228) although the job already runs in
  it; the result (&RUNQ) is not used further (lines 32-35).
- ADDMBR &MBR1 in six files: WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN;
  OVRDBF all of them plus the two selection files WRKDLC and WRKDPT (the driver
  must re-establish the selection-file overrides because OVRDBF does not carry
  into the submitted job) -- WRKSSN and WRKEAN with SHARE(*YES) (lines 37-50).
- Convert the character months and teacher number to packed (a MONMSG CPF0818
  follows only the To-month conversion); build the From date (From month day 01)
  and end date (To month day 31); build the selection condition
  `(SCLAED *GE <From date>) *AND (SCLAED *LE <end date>)` and open the Class
  Master through an OPNQRYF query view mapping SCLASD (lines 53-70).
- CLRPFM WRKDBT/WRKDBA/WRKSSN; CALL SST781 PARM(&TCHN) -- extract the class/student
  set (per the staged comment, reading WRKDLC and WRKDPT); remove the SGMCLS
  override and close it; CALL SST778 -- the aggregation (lines 74-80).
- Report 1 (if &REP1 = 'X'): OPNQRYF over WRKSSN keyed (SSNSCT)(SSNTCH)(SSNCMM)
  (SSNUSM)(SSNSTR)(SSNCLN) OPNID(WRKSSN1); CALL SST822 PARM(&FRYM &TOYM); CLOF
  (lines 85-93).
- Report 2 (if &REP2 = 'X'): CLRPFM WRKDBT; ADDLFMBR + OVRDBF create/override the
  four logical members WRKDBTL3, WRKPSTL1, WRKSCNL1, WRKEANL4; OPNQRYF over
  WRKSSN keyed (SSNSCT)(SSNTCH)(SSNCMM)(SSNCNM)(SSNUSM)(SSNSTR)(SSNCLN) OPNID
  (WRKSSN2); CALL SST782 (no parameters); CLOF; OVRDBF WRKDBT SHARE(*YES); OPNQRYF
  over WRKDBT keyed (WGBNUM)(WCJTCH)(WFYYMM)(WTYYMM)(WITEMN)(WTRNUM)(WCLNUM)
  (WSNUMB) OPNID(WRKDBT2); CALL SST823 PARM(&FRYM &TOYM); CLOF (lines 98-122).
- END: DLTOVR *ALL; ZAPMBR x12 (WRKSSN, WRKDBTL3, WRKDBT, WRKPSTL1, WRKPST,
  WRKEANL4, WRKEAN, WRKDBA, WRKDLC, WRKDPT, WRKSCNL1, WRKSCN) (lines 124-136).

---

## 3. Functional Specification

### 3.1 SST820CL -- Member Allocation and Program Launch

1. PGM begins with no parameters; no authentication step.
2. MBRGET returns a work-file member name (&MBR1) (line 33).
3. ADDMBR creates &MBR1 in WRKDPT and in WRKDLC; OVRDBF overrides both files to
   the member (lines 34-37).
4. CALL SST820 PARM(&FRYM &TOYM &TCHN &REP1 &REP2 &XRUNDT &XRUNTM &CANCOD); SST820
   returns the selections (including the report flags) and a cancel code
   (lines 39-40).

### 3.2 SST820 -- Mainline Initialisation

1. OPEN/CHAIN/CLOSE MENUCTL for the header/footer (lines 44-46).
2. CHAIN MENUPRF by the signed-in user profile; found -> internal user number
   (INUSR#), not found -> 0 (lines 48-50).
3. EXSR INIT (line 52; subroutine lines 474-512): zero the working fields; screen
   title from TTL,1; field hints from DSC,1 (course unit) and DSC,2 (school);
   DATGET + DATCHG produce the system date with century; DATE10 sets the screen
   date (SCDATE); DAT507 converts DMY to YMD and the To month is set to the current
   month (SYSDAT DIV 100 -> WTOYM, line 510). The From month is NOT defaulted --
   the screen opens with it blank.
4. DSPF SCRN1 opens in a KEEP/BLINK work-station loop (START tag, line 54; EXFMT
   line 55); the error line is blanked and all highlight indicators are off on each
   pass (lines 56-58).

### 3.3 SST820 -- SCRN1 Command Key Routing

| Key | Action |
|---|---|
| Cmd01 (Return, *INKA) | Set cancel code "CANCEL  ", end (controller path 3.1 cleanup) |
| Cmd02 (Multi School, *INKB) | CALL SST632; on multi-select return ('Y'): zero the school field, write-protect (indicator 22), show "Multi-selected"; on no selection show the blank hint (lines 66-80) |
| Cmd04 (Multi Course Code, *INKD) | CALL SST633; same pattern for the course unit field (indicator 24), then UNLCK WRKDPT (lines 82-95) |
| Cmd07 (Accept Selections, *INKG) | After the full validation chain passes: run the selection write (WRTDTA), set cancel code "ACCEPT  ", end (lines 325-330) |
| Cmd06 (Search Teacher#, *INKF) | Declared on the screen (CF06, help line 23) but has NO handler in the staged source -- dead key |
| Enter | Full validation chain; on failure redisplay with error + highlight |

The multi-select flags (MTRNUM/MCRSEU) are local to the screen program: they gate
the single-field validation and the selection write (indicators 22/24) but are NOT
returned to the controller -- the batch works from the contents of
WRKDLC/WRKDPT only.

### 3.4 SST820 -- Enter Validation Chain

Executed in order; first failure aborts to the START tag (redisplay):

1. School (line 97, skipped when indicator 22 is on): EXSR CHKSTR (lines 418-452)
   -- CHAIN TBLSTR by the keyed school; not found -> ERR,1 "School Base selected
   does not exist.", highlight indicator 21; found -> school name resolved
   (WTRNAM); the SCHUAL chain from the 280212 change (line 436) is commented out;
   the SGM527 authority check (internal user number + store, active lines 439-442)
   runs; not authorised -> ERR,15 "You are not authorised to access this school.",
   indicator 21 (gate line 443).
2. Course Unit (line 98, skipped when indicator 24 is on): EXSR CHKCRU (lines
   456-470) -- CHAIN SGMCCUL1 by the 8-character name; not found -> ERR,2 "Course
   unit selected does not exist.", indicator 23; found -> description resolved
   (WGUDSC). When blank, the hint '(Blank = all)' is shown.
3. Teacher # (lines 100-115, only when non-zero): CHAIN STCMST; not found ->
   ERR,16 "Teacher # is not valid.", indicator 30; found -> the teacher's full
   name is resolved by ARR004 (STFNAM/STLNAM/STONAM -> WTCNAM).
4. Class Actual End Month From (lines 117-154): blank -> ERR,9, indicator 25;
   DAT507 first-day conversion (YMD -> DMY); SGM525 calendar check -> ERR,10
   (note the staged typo "actul"), indicator 25; DAT506 year range (its own
   message), indicator 25.
5. Class Actual End Month To (lines 156-193): blank -> ERR,11, indicator 26;
   SGM525 -> ERR,12, indicator 26; DAT506 year range, indicator 26. (The field
   opens defaulted to the current month, so the blank check is normally only
   reached after the user blanks it.)
6. To >= From (lines 195-199): To < From -> ERR,13 "Actual end month to must be
   >=Actual end month from.", indicators 25+26. (There is NO maximum-span check:
   ERR,14, the "12 months" message, is declared but never used.)
7. Report selection (lines 202-210): neither WREP1 nor WREP2 equals 'X' -> ERR,3
   "At least one report must be selected.", indicators 27+28; otherwise the
   highlight is cleared.
8. Run at Date/Time (lines 217-323, skipped when both are zero): date missing with
   a time (ERR,5); date validity (DAT505 century handling, IDATE) (ERR,5); year
   range (DAT506, its own message); not later than today (ERR,6); time non-zero
   (ERR,7), time range 00:00:00..23:59:59 (ERR,8), and not before now when the
   date is today (ERR,8, QTIME comparison lines 314-321). DSPF indicators 31/32
   highlight the fields; the SKIP tag (line 323) is jumped to when no schedule was
   entered.

### 3.5 SST820 -- Selection Write (WRTDTA) and Accept

On a fully valid Cmd07 (lines 325-330), WRTDTA (lines 339-414) runs:

- School set into WRKDLC (skipped when the multi-select indicator 22 is on): the
  single keyed school is inserted by chain-then-write (written when the key is not
  already present, lines 343-350); when no school was keyed (lines 352-373), the
  School Master is looped (SETLL/READ TBLSTR) and every school for which SGM527
  (internal user number + store) returns 'Y' is chain-written (active SGM527 lines
  359-363, gate line 364; the SCHUAL chain from the 280212 change, line 357, is
  commented out) -- the all-schools write IS authority-filtered in this module.
- Course unit set into WRKDPT (skipped when the multi-select indicator 24 is on):
  the single keyed course unit is resolved through SGMCCUL1 and inserted the same
  way (course unit number in ASNUM, the department/class fields zeroed, lines
  381-393); when no course unit was keyed (lines 395-411), EVERY record of the
  SGMCCUL1 lookup is written.
- Cancel code "ACCEPT  " returned; program ends (lines 328-329).

### 3.6 SST820CL -- Job Submission Chain (on success)

1. CHGVAR &CTLQS 8228; CALL MENU16 resolves the print job queue name into &RUNQ
   (lines 50-54).
2. CHGVAR converts &FRYM/&TOYM to the 6-character &FRYMC/&TOYMC and &TCHN to the
   5-character &TCHNC (lines 57-59).
3. If &XRUNDT <> 0: convert &XRUNDT/&XRUNTM to character &XSCHDT/&XSCHTM and
   SBMJOB CALL SST821JQ PARM(&FRYMC &TOYMC &TCHNC &REP1 &REP2 &MBR1) JOB(SST821JQ)
   JOBQ(&RUNQ) with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (lines 61-67).
4. If &XRUNDT = 0: GOTO SCREEN1 -- the same SBMJOB without the schedule (lines
   72-74).
5. MSGJOBQ 'SST821JQ' raises the job message on both paths (lines 68, 75).
6. END: DLTOVR *ALL; ENDPGM (lines 80-81).

### 3.7 SST821JQ -- Batch Driver Mainline

1. MENU16 option 8228 re-resolves the job queue (lines 32-35); result unused.
2. ADDMBR creates &MBR1 in WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN; OVRDBF
   all of them plus WRKDLC and WRKDPT (re-establishing the selection-file
   overrides in the new job; WRKSSN/WRKEAN with SHARE(*YES)) (lines 37-50).
3. CHGVAR converts the character months and teacher number to packed; a MONMSG
   CPF0818 follows the To-month conversion (lines 53-57).
4. The period bounds are built: &FRDATE = From month day 01, &ENDATE = To month
   day 31; &SELCON = `(SCLAED *GE (<From date>)) *AND (SCLAED *LE (<end date>))`
   (lines 58-66) -- classes that ACTUALLY ENDED within the period.
5. OVRDBF SGMCLS SHARE(*YES); OPNQRYF FILE((SGMCLS)) QRYSLT(&SELCON)
   MAPFLD((SCLASD 'SGMCLS/SCLASD')) opens the ended-within-period class view
   (lines 68-70).
6. CLRPFM WRKDBT/WRKDBA/WRKSSN; CALL SST781 PARM(&TCHN) -- extract the
   class/student set (per the staged comment, reading WRKDLC and WRKDPT); DLTOVR
   SGMCLS; CLOF (lines 74-79). [SST781 not staged.]
7. CALL SST778 (no parameters) -- the aggregation into WRKSSN (line 80).
   [SST778 not staged.]
8. Report 1, guarded by `IF &REP1 = 'X'` (lines 85-93): OPNQRYF over WRKSSN
   KEYFLD((SSNSCT)(SSNTCH)(SSNCMM)(SSNUSM)(SSNSTR)(SSNCLN)) OPNID(WRKSSN1);
   CALL SST822 PARM(&FRYM &TOYM); CLOF. [SST822 not staged.]
9. Report 2, guarded by `IF &REP2 = 'X'` (lines 98-122): CLRPFM WRKDBT; ADDLFMBR
   + OVRDBF create/override WRKDBTL3 (over WRKDBT), WRKPSTL1 (over WRKPST),
   WRKSCNL1 (over WRKSCN), WRKEANL4 (over WRKEAN, SHARE(*YES)); OPNQRYF over
   WRKSSN KEYFLD((SSNSCT)(SSNTCH)(SSNCMM)(SSNCNM)(SSNUSM)(SSNSTR)(SSNCLN)) OPNID
   (WRKSSN2); CALL SST782; CLOF; OVRDBF WRKDBT SHARE(*YES); OPNQRYF over WRKDBT
   KEYFLD((WGBNUM)(WCJTCH)(WFYYMM)(WTYYMM)(WITEMN)(WTRNUM)(WCLNUM)(WSNUMB)) OPNID
   (WRKDBT2); CALL SST823 PARM(&FRYM &TOYM); CLOF. [SST782/SST823 not staged.]
10. END: DLTOVR *ALL; ZAPMBR x12 (lines 124-136).

---

## 4. Logical Application Structure

```
SST820CL (CL controller)
 |-- MBRGET             Work-file member name
 |-- ADDMBR             Create WRKDPT / WRKDLC members
 |-- OVRDBF             Override WRKDPT / WRKDLC to the member
 |-- SST820             Selection screen (8 params, returns cancel code)
 |-- [only on success]
 |    |-- MENU16         Resolve print job queue (option 8228)
 |    |-- SBMJOB         Submit SST821JQ as job SST821JQ (optionally scheduled)
 |    |-- MSGJOBQ        Job message 'SST821JQ'
 |-- [on CANCEL]
 |    |-- ZAPMBR WRKDLC / WRKDPT
 |-- END: DLTOVR *ALL

SST821JQ (batch driver, submitted job)
 |-- MENU16             Re-resolve job queue (result unused)
 |-- ADDMBR x6 / OVRDBF x8   Create WRKDBT/WRKDBA/WRKSSN/WRKPST/WRKSCN/WRKEAN, re-override WRKDLC/WRKDPT
 |-- OVRDBF SGMCLS; OPNQRYF where class actual end date within period (SCLAED bounds)
 |-- CLRPFM x3; CALL SST781 PARM(&TCHN)                 [Not staged]
 |-- CALL SST778                                          [Not staged]
 |-- [if report 1] OPNQRYF (SSNSCT SSNTCH SSNCMM SSNUSM SSNSTR SSNCLN); CALL SST822 PARM(&FRYM &TOYM)
 |-- [if report 2] ADDLFMBR/OVRDBF x4; OPNQRYF WRKSSN -> WRKSSN2 + CALL SST782;
 |                 OVRDBF WRKDBT; OPNQRYF WRKDBT -> WRKDBT2 + CALL SST823 PARM(&FRYM &TOYM)
 |-- END: DLTOVR *ALL; ZAPMBR x12

SST820 internals
 |-- SCRN1              Selection screen (single record, KEEP/BLINK)
 |-- Cmd01              Cancel
 |-- Cmd02              Multi school (SST632)
 |-- Cmd04              Multi course code (SST633)
 |-- Cmd07              Accept -> WRTDTA -> "ACCEPT  "
 |-- Cmd06              Search Teacher# -- declared, no handler (dead key)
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
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module; SST820CL allocates per-run members (WRKDPT, WRKDLC)
   and opens the selection screen. The To month opens defaulted to the current
   month; the From month is blank.
2. The user narrows the selection (school via Cmd02 or single value, course unit
   via Cmd04 or single value, optional teacher, end months From/To, at least one
   report box, optional run-at date-time). Every Enter re-runs the full
   validation chain.
3. Cmd07 (Accept) writes the school set (single school, or all authorised schools)
   and the course set (single unit, or all units) to WRKDLC/WRKDPT and returns
   success with the report flags; the controller resolves the job queue (menu
   option 8228) and submits SST821JQ under job name SST821JQ (immediately or
   scheduled).
4. In batch, the driver filters the class master to classes that actually ENDED
   within the period, clears and extracts the class/student sets (SST781, not
   staged), runs the shared aggregation (SST778, not staged), prints each selected
   report (report 1: SST822; report 2: SST782 then SST823, all not staged), and
   cleans up all twelve per-run members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Retention To Extension By End Mth] --> B[SST820CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST820]
    B --> C[SST820: resolve user number, open SCRN1 with From month blank and To month defaulted to current]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Code --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists and authorised, course unit exists, teacher valid, To not before From, at least one report?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Run at date/time valid, not in future?}
    J -- no --> I
    J -- yes --> K[Write selections: schools to WRKDLC, course units to WRKDPT, return ACCEPT plus report flags]
    K --> L[Controller: look up job queue via MENU16 option 8228]
    L --> M{Run at date entered?}
    M -- yes --> N[SBMJOB SST821JQ scheduled at given date/time]
    M -- no --> O[SBMJOB SST821JQ immediately, job name SST821JQ]
    N --> P[SST821JQ: create six batch members, re-override selection files, OPNQRYF SGMCLS where class actual end date within period]
    O --> P
    P --> Q[SST781: extract class and student sets to WRKDBT and companions using teacher, school and course sets]
    Q --> R[SST778: aggregate into WRKSSN]
    R --> S{Report 1 marked X?}
    S -- yes --> T[Build view WRKSSN1, call SST822 with From and To months]
    S -- no --> U{Report 2 marked X?}
    T --> U
    U -- yes --> V[Create four logical members, build views WRKSSN2 and WRKDBT2, call SST782 then SST823]
    U -- no --> W[Cleanup: remove overrides, zero all twelve per-run members]
    V --> W
```

---

## 6. Decision Logic

### 6.1 Single vs Multi Selection

Each of school and course unit has two modes: a single keyed value (validated and
used directly) or a multi-selection via SST632/SST633 (field cleared/blanked, shown
as "Multi-selected", write-protected; the set lives in the per-run work files).
The multi-select flags (MTRNUM/MCRSEU) gate the screen validation (indicators
22/24) and the selection write only; they are not returned to the controller and
not passed to the batch driver; the batch works from the work file contents.

### 6.2 All-Authorised vs Keyed Selection

When no school is keyed (and no multi-selection made), the screen's selection write
loops the School Master and inserts every school for which SGM527 authorises the
signed-in user -- the all-schools set is authority-filtered. When no course unit is
keyed, the FULL course unit register (SGMCCUL1) is written -- the course dimension
is not authority-filtered in this module.

### 6.3 Teacher vs No Teacher

When a teacher number is entered it must exist (STCMST) and is displayed by name
(ARR004). The teacher number is passed to the controller and, from there, as the
single parameter of the batch extraction (SST781 PARM(&TCHN)); the counting effect
of the requested teacher is in SST781 (not staged) and is Unable to determine from
source code. There is no include-inactive-teacher flag in this module.

### 6.4 Month Pair Decision and the Defaulted To Month

Two months interact: both mandatory (the To month is defaulted to the current month
on open, the From month is not) and To >= From. Unlike some sibling modules there
is NO maximum-span check: ERR,14 (the "12 months" message) is declared but never
used. The period selects classes by their ACTUAL END date (SCLAED), which
distinguishes this "By End Mth" module from the commencement-month siblings.

### 6.5 Report Mix

The user marks at least one of two report boxes ('X'); both may be marked. Each
batch print section is guarded by its flag (`IF &REP1 = 'X'` / `IF &REP2 = 'X'`),
so a run produces exactly the requested reports. Report 1 reads a sorted view of
the aggregation file (WRKSSN1); report 2 reads a sorted view of the aggregation
file (WRKSSN2) for its first part (SST782) and a sorted view of the class
extraction file (WRKDBT2) for its second part (SST823).

### 6.6 Immediate vs Scheduled Submission

The presence of a Run at Date (with its time) switches SBMJOB from immediate to
SCDDATE/SCDTIME-scheduled. Both paths use the same job name (SST821JQ) and queue,
and both post the 'SST821JQ' job message.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Screen open | SCRN1 displayed, From month blank, To month = current | Program start | Any user action |
| Multi-school mode | School field write-protected, set in work file | SST632 returns multi-select | Return to menu |
| Multi-course mode | Course unit field write-protected, set in work file | SST633 returns multi-select | Return to menu |
| Validation failure | Error line set, field highlighted | Any failed Enter check | Next user action |
| Selection written | WRKDLC/WRKDPT populated, success code + report flags returned | Valid Cmd07 | Controller submission |
| Cancelled | Cancel code "CANCEL  ", no job | Cmd01 | Controller cleanup |
| Job running (batch) | SST821JQ executing the batch driver | SBMJOB | Job completion + cleanup |

---

## 8. Business Rules

The full Business Rules content of the companion document
(SST820-Business-Rules-Wiki.md, section "4. Business Rules") is embedded below.
Rules are numbered BR-001 through BR-019; each carries its Source evidence line.
## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST820CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object
authority. The screen program resolves the signed-in user profile to an internal
user number (MENUPRF) used for the school authorization checks (SGM527), and reads
the system control record (MENUCTL) for the screen header/footer.

Source: SST820CL.CLP (no SGM580/GETUSR statements); SST820.RPG lines 44-50
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a unique member name
(MBRGET) and adds that member to the school-selection work file (WRKDLC) and the
course-selection work file (WRKDPT), then overrides both files to that member for
the rest of the interactive session and the batch run. The same member name is
passed to the batch job.

Source: SST820CL.CLP lines 33-37 (MBRGET, ADDMBR WRKDPT/WRKDLC, OVRDBF x2).

### BR-003: Multi-School and Multi-Course Selection Are Supported

**Rule:** Cmd02 (Multi School) opens SST632 and Cmd04 (Multi Course Code) opens
SST633. When a multi-selection is returned, the corresponding single-entry field is
zeroed (school) or left blank (course unit), write-protected, and labelled
"Multi-selected"; when nothing was selected the field shows the default hint
"(Blank = all authorised schools)" / "(Blank = all)".

Source: SST820.RPG lines 66-80 (Cmd02 -> SST632, indicator 22, DSC,2/DSC,3),
lines 82-95 (Cmd04 -> SST633, indicator 24, DSC,1/DSC,3, UNLCK WRKDPT).

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is keyed, it must exist in the school master
(TBLSTR) and the user must be authorised for it (SGM527 check on the internal user
number and the store). Failure to exist shows "School Base selected does not
exist."; failure of authorization shows "You are not authorised to access this
school."

Source: SST820.RPG CHKSTR lines 418-452 (CHAINTBLSTR -> ERR,1; active SGM527 call
lines 438-442 with OUTCDA gate line 443; ERR,15 lines 444-449).

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit name is keyed, it must exist in the course unit
lookup (SGMCCUL1); on success the unit description is displayed. Failure shows
"Course unit selected does not exist."

Source: SST820.RPG CHKCRU lines 456-470 (CHAIN SGMCCUL1 -> ERR,2; SGUDSC displayed).

### BR-006: Teacher Number Is Optional and Must Exist

**Rule:** The teacher number is optional. When entered, the teacher must exist in
the teacher master (STCMST); the teacher's full name (ARR004) is displayed. When
entered, the teacher number is passed to the batch (the extraction program SST781
receives it; the counting effect is Unable to determine from source code, SST781 not
staged). There is no include-inactive-teacher flag in this module.

Source: SST820.RPG lines 100-115 (CHAIN STCMST -> ERR,16; ARR004 name resolution);
SST820CL.CLP lines 39-40 (teacher parameter to SST820); SST821JQ.CLP line 77
(CALL SST781 PARM(&TCHN)).

### BR-007: Class Actual End Month From Is Mandatory; To Defaults to the Current Month

**Rule:** The From month must be entered (the screen opens with it blank). The To
month is NOT defaulted to blank: on open it is set to the current month (system
date / 100). Each entered month must be a valid YYYYMM calendar month (SGM525) and
within the allowed year range (DAT506, which supplies its own message).

Source: SST820.RPG INIT lines 474-512 (line 510: SYSDAT DIV 100 WTOYM); From
validation lines 117-154 (ERR,9, SGM525 -> ERR,10, DAT506); To validation lines
156-193 (ERR,11, SGM525 -> ERR,12, DAT506).

### BR-008: End Month To Must Be Greater Than or Equal to End Month From

**Rule:** The To month must not precede the From month. There is NO maximum-span
check in this module (the "12 months" message is declared but never used).

Source: SST820.RPG lines 195-199 (WTOYM < WFRYM -> ERR,13, indicators 25/26);
ERR,14 declared (line 535) but no active statement references it.

### BR-009: At Least One Report Must Be Selected

**Rule:** The user must mark at least one of the two report boxes ('X'); both may be
marked. Neither marked shows "At least one report must be selected." and highlights
both boxes. The flags are returned to the controller and passed to the batch driver,
which guards each print section with its flag.

Source: SST820.RPG lines 202-210 (WREP1/WREP2 test, ERR,3, indicators 27/28);
SST820CL.CLP lines 39-40, 64-65; SST821JQ.CLP lines 85, 98 (IF &REP1 = 'X' / IF
&REP2 = 'X').

### BR-010: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** Run at Date and Run at Time are optional together. When either is given:
the date must be a valid date within the allowed year range and not later than the
current date; the time must be non-zero, within 00:00:00 to 23:59:59, and not before
the current time when the date is today.

Source: SST820.RPG lines 217-323 (skip when both zero; ERR,5/6 date; ERR,7/8 time;
QTIME comparison lines 314-321).

### BR-011: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** On Cmd07 (Accept), the screen writes the effective selections: the school
set to WRKDLC (the single keyed school, or every school in the school master for
which SGM527 authorizes the user when the field is blank), and the course-unit set
to WRKDPT (the single keyed unit, or every unit in the lookup when the field is
blank). When a multi-selection was made, the corresponding work file is left to the
multi-select program (the screen does not rewrite it).

Source: SST820.RPG WRTDTA lines 339-414 (single school 343-350; all-authorised loop
352-373 with active SGM527 lines 359-363 and gate line 364; single unit 381-393;
full register 395-411).

### BR-012: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Cmd01 (Return) returns the cancel code to the controller; the controller
zeros the per-run WRKDLC and WRKDPT members and removes all file overrides. No
report job is submitted.

Source: SST820.RPG lines 60-63 ('CANCEL  '); SST820CL.CLP lines 42-44 (GOTO END1),
lines 78-80 (ZAPMBR WRKDLC/WRKDPT, DLTOVR *ALL).

### BR-013: The Batch Job Runs Under Job Name SST821JQ in the Job Queue from Menu Option 8228

**Rule:** On accept, the controller resolves the print job queue name from control
option 8228 (MENU16) and submits SST821JQ with the month/teacher/report/member
parameters as job SST821JQ -- immediately, or scheduled at the run-at date/time
when given -- and then posts the job message 'SST821JQ' (MSGJOBQ).

Source: SST820CL.CLP lines 50-54 (MENU16 8228), lines 61-68 (scheduled SBMJOB,
MSGJOBQ 'SST821JQ'), lines 72-75 (immediate SBMJOB JOB(SST821JQ), MSGJOBQ
'SST821JQ').

### BR-014: The Batch Class Filter Is "Class Actual End Date Within the Period"

**Rule:** The batch driver builds a query view over the class master (SGMCLS)
restricted to classes whose actual END date (SCLAED) falls between day 01 of the
From month and day 31 of the To month. This is the module's period bound: classes
are included because they ENDED in the period.

Source: SST821JQ.CLP lines 58-61 (FRDATE = From*100+01, ENDATE = To*100+31),
lines 64-66 (SELCON on SCLAED), lines 68-70 (OVRDBF SGMCLS, OPNQRYF QRYSLT,
MAPFLD SCLASD).

### BR-015: Class and Student Extraction Is Delegated to SST781 (Not Staged)

**Rule:** Before aggregation, the driver clears the class work files (WRKDBT,
WRKDBA, WRKSSN) and calls SST781 with the teacher number. Per the staged comment,
SST781 reads the per-run school set (WRKDLC) and course set (WRKDPT) and the
OPNQRYF view of the class master, and populates the extraction work files. The
student-level extraction rows follow the staged WRKDBT layout (store, class,
teacher, student number, course base, item from/to months, course unit). The exact
population rules and the contents of the companion work files (WRKDBA, WRKPST,
WRKSCN, WRKEAN) are Unable to determine from source code (SST781 not staged).

Source: SST821JQ.CLP lines 74-77 (CLRPFM WRKDBT/WRKDBA/WRKSSN, CALL SST781
PARM(&TCHN)); 01_SOURCE_FILE\_SUBPROGRAMS\WRKDBT.pf (staged layout "School Debtor
Trx File").

### BR-016: Aggregation Is Delegated to SST778 (Not Staged)

**Rule:** After extraction, the driver calls SST778 (no parameters) to perform the
retention-to-extension aggregation into the per-run WRKSSN member (rows carry the
SSN* fields used as the report sort keys). The counting logic itself is Unable to
determine from source code (SST778 not staged; it is the shared SST777-family
aggregation).

Source: SST821JQ.CLP line 80 (CALL SST778); SST820CL.CLP line 5 (header note:
"modify from SST777").

### BR-017: Report 1 (Details) Prints the Detail Rows

**Rule:** When report 1 is marked, the driver builds a sorted query view over the
aggregation file by school (SSNSCT), teacher (SSNTCH), class commencement month
(SSNCMM), course unit name (SSNUSM), store (SSNSTR), and class (SSNCLN), and calls
the detail print program SST822, passing the From and To months. The physical
printer file and layout: Unable to determine from source code (SST822 and its
printer file are not staged; the staged driver contains no OVRPRTF statements).

Source: SST821JQ.CLP lines 85-93 (IF &REP1 = 'X': OPNQRYF WRKSSN keys, OPNID
WRKSSN1, CALL SST822 PARM(&FRYM &TOYM)); no OVRPRTF in staged driver.

### BR-018: Report 2 (Summary by School Base, Teacher) Prints in Two Parts

**Rule:** When report 2 is marked, the driver: re-clears the class work file
(WRKDBT), creates and overrides the logical members WRKDBTL3 (over WRKDBT),
WRKPSTL1 (over WRKPST), WRKSCNL1 (over WRKSCN), WRKEANL4 (over WRKEAN); builds a
sorted query view over the aggregation file by school, teacher, class commencement
month, course number (SSNCNM), course unit name, store, and class (OPNID WRKSSN2)
and calls SST782 (no parameters); then builds a second sorted query view over the
class work file WRKDBT by course base (WGBNUM), teacher (WCJTCH), item from month
(WFYYMM), item to month (WTYYMM), course unit (WITEMN), store (WTRNUM), class
(WCLNUM), and student number (WSNUMB) (OPNID WRKDBT2) and calls SST823, passing
the From and To months. The physical printer files and layouts: Unable to determine
from source code (SST782/SST823 and their printer files are not staged).

Source: SST821JQ.CLP lines 98-122 (IF &REP2 = 'X': CLRPFM WRKDBT; ADDLFMBR/OVRDBF
x4; OPNQRYF WRKSSN -> WRKSSN2 + CALL SST782; OVRDBF WRKDBT SHARE(*YES); OPNQRYF
WRKDBT -> WRKDBT2 + CALL SST823 PARM(&FRYM &TOYM)).

### BR-019: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch job the driver removes all overrides and zeros
the per-run members: WRKSSN, WRKDBTL3, WRKDBT, WRKPSTL1, WRKPST, WRKEANL4, WRKEAN,
WRKDBA, WRKDLC, WRKDPT, WRKSCNL1, and WRKSCN.

Source: SST821JQ.CLP lines 124-136 (DLTOVR *ALL; ZAPMBR x12).

---


---

## 9. User Stories

The full content of the companion document (SST820-User-Stories.md) is embedded below.


**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Retention To
Extension By End Mth module (SST820CL/SST820/SST821JQ) from the perspective of the
people who use it. Stories are written in plain business language, grouped by theme,
so that business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Retention To Extension By End Mth |
| Primary Program | SST820 |
| Controller | SST820CL |
| Screen File | SST820FM (SCRN1) |
| Batch Driver | SST821JQ (job name SST821JQ) |
| Batch Extraction / Aggregation | SST781 (extraction) / SST778 (aggregation), shared SST777-family programs, not staged |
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
| Reporter | An authorised staff user who runs the retention-to-extension reports (details and summary by school base and teacher) for management review |
| System (batch) | The unattended batch job that selects the classes ending within the period, extracts and aggregates the data, and prints the selected report(s) |

---

## 2. Theme A -- Making the Selection

### US-001: Select the class end-month period, school, course unit, teacher, and reports

**As a** Reporter
**I want to** choose the class actual end-month period (From and To, YYYYMM), a
school, a course unit, an optional teacher, and at least one of the two reports
**so that** the batch job produces exactly the retention-to-extension view I need.

**Acceptance criteria:**

1. When I open the screen, the Class Actual End Month From field is blank (no
   default); I must enter it. The Class Actual End Month To field opens pre-filled
   with the current month, which I may keep or change.
2. I may leave the School field blank; the label then shows "(Blank = all
   authorised schools)".
3. I may leave the Course Unit field blank; the label then shows "(Blank = all)".
4. I may enter a Teacher # (optional). If I do, the teacher must exist, and the
   report run is passed that teacher number for the batch extraction.
5. Under "Report(s) Include" I must mark at least one of the two boxes with 'X':
   "1. Details report" and "2. Summary report by School Base, Teacher". Marking
   neither shows "At least one report must be selected." and highlights both boxes.
6. Every change I make re-validates the screen and displays the resolved school
   name, course unit description, and teacher name next to the fields I have keyed.
7. I cannot proceed until all entered values are valid.

### US-002: Multi-select schools and course units

**As a** Reporter
**I want to** pick several schools (Cmd02) and several course codes (Cmd04) in one
go
**so that** one report run covers a group of schools or course units instead of one
at a time.

**Acceptance criteria:**

1. Cmd02 opens a school multi-selection screen; after I confirm a set of schools,
   the single school field is cleared, shown as protected, and labelled
   "Multi-selected".
2. Cmd04 opens a course code multi-selection screen with the same single-field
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
5. A blank Class Actual End Month From shows "Class actual end month from must not
   be blank !"; an invalid From month shows the YYYYMM format message; the same
   applies to the To month.
6. If the To month is earlier than the From month, the screen shows "Actual end
   month to must be >=Actual end month from." with both month fields highlighted.
7. If I mark no report box, the screen shows "At least one report must be selected."
   with both report boxes highlighted.
8. An invalid run-at date shows "Invalid Run at Date entered." or "Run at Date
   cannot be before Current Date."; an invalid run-at time shows the run-at time
   message (the time can only be 0 if the run-at date is blank; the time must be
   valid and not before now when the date is today).
9. Errors appear on the dedicated red error line at the bottom of the screen; the
   screen does not close and my other entries are preserved.

---

## 4. Theme C -- Job Submission

### US-004: Submit the report job (immediately or scheduled)

**As a** Reporter
**I want to** accept my selections (Cmd07) and have the report job submitted right
away, or scheduled for a later date and time
**so that** I can plan the run to suit the day's workload or a known output window.

**Acceptance criteria:**

1. When I press Cmd07 with valid selections, the school and course sets are written
   to the per-run work files and my selections (including the report boxes) are
   passed to the batch job.
2. If I did not enter a Run at Date, the job is submitted to the print job queue
   immediately under the job name SST821JQ.
3. If I entered a valid Run at Date (and time), the job is scheduled for that
   moment in the same print job queue.
4. The job queue used is the one configured in the system control option (menu
   option 8228) -- I do not need to know queue names.
5. A job message ('SST821JQ') is posted to my job so I can see that the report job
   was submitted.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the details and summary reports by school base and teacher

**As a** Reporter
**I want to** receive only the report(s) I marked, covering the classes that
ACTUALLY ENDED within my selected end-month period
**so that** I can review the retention-to-extension position by school and teacher.

**Acceptance criteria:**

1. The batch covers classes whose actual end date falls between day 01 of the From
   month and day 31 of the To month; classes that started in the period but have
   not ended are out of scope for this report.
2. When "1. Details report" is marked, the detail report is produced, sorted by
   school, teacher, class commencement month, course unit, store, and class.
3. When "2. Summary report by School Base, Teacher" is marked, the summary report
   is produced, sorted by school, teacher, and course.
4. When both are marked, both reports are produced in one run.
5. The exact column layouts of the reports: Unable to determine from source code
   (the print programs SST822, SST782 and SST823 are not staged).

### US-006: Know that only my authorised schools are processed

**As a** Reporter
**I want to** be limited to the schools I am authorised for
**so that** I cannot accidentally run a report covering schools outside my area.

**Acceptance criteria:**

1. If I key a single school I am not authorised for, the run is rejected on screen
   with "You are not authorised to access this school."
2. If I leave the school blank, the run covers every school I am authorised for
   (not every school in the system).
3. The batch works only from the school set built on screen, so the same limit
   applies in batch.

---

## 6. Theme E -- Cancellation and Cleanup

### US-007: Cancel my selection without side effects

**As a** Reporter
**I want to** press Cmd01 (Return) at any point to cancel
**so that** no report job is submitted and no working data is left behind.

**Acceptance criteria:**

1. Cmd01 returns to the caller without submitting any job.
2. The per-run selection work-file members are zeroed and all file overrides are
   removed, so a later run starts from a clean state.

### US-008: Batch run leaves no residue

**As a** System (batch) user
**I want to** have the batch job clean up all of its per-run working files when it
finishes
**so that** repeated runs never reuse stale data from a previous run.

**Acceptance criteria:**

1. At the end of the batch job, all file overrides are removed.
2. Every per-run work-file member created by the run is zeroed: the aggregation,
   class, student-position, class-list, end, school and course set members,
   including their logical members (12 members in total).
3. If I run the same selection again, the run is based only on current data.

---

## 7. Out of Scope

- The report column layouts, page breaks, and print destination (print programs
  SST822, SST782, SST823 and their printer files are not staged).
- The exact class/student extraction rules and the aggregation counting rules
  (SST781 and SST778 are shared SST777-family programs and are not staged).
- Maintenance of master data (schools, course units, teachers, classes, enrolment
  movements).
- The sibling retention-to-extension modules of the SST777 family (e.g. the
  commencement-month view).
- The Cmd06 "Search Teacher#" function: the key is declared on the screen but has
  no handler in the staged source (dead button).

---

## 9A. Embedded ERD (Business View)

The full content of the companion document (SST820-ERD.md) is embedded below.


> **Module:** Retention To Extension By End Mth (SST820CL / SST820 / SST821JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCUL1, STCMST, MENUPRF, MENUCTL, SCHUAL, SGMCLS, WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN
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

Six reference/authorisation files, two selection work files, and five extraction/
aggregation work files are involved in the SST820 module. The batch filters the
**Class Master** to classes whose ACTUAL END date (SCLAED) falls between day 01 of
the From month and day 31 of the To month, then delegates the class/student
extraction to SST781 (not staged) into the **Class Extraction** (WRKDBT) and its
companion set (WRKDBA, WRKPST, WRKSCN, WRKEAN), and delegates the
retention-to-extension aggregation to SST778 (not staged) into the **Aggregation
Work** file (WRKSSN). The staged WRKDBT layout is a student-level record (store,
class, teacher, student number, course base, item from/to months, course unit),
consistent with a per-student extraction. The print programs read the
aggregation file (and, for the second part of report 2, the class extraction file)
through sorted OPNQRYF views built by the driver. The **School Selection** (WRKDLC)
and **Course Selection** (WRKDPT) work files carry the user's selection (or, when
blank, the all-authorised-schools / all-course-units set) between the screen
program and the batch.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in the all-authorised-schools write |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; looped for the all-units write |
| Teacher Master | STCMST | Read (screen) | Keyed-teacher validation and name resolution (ARR004) |
| User Profile Preference | MENUPRF | Read (screen) | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read (screen) | Screen header/footer text |
| School Authorization | SCHUAL | (commented-out use) | Sales team/staff store scope (280212 change); not effective in staged source |
| Class Master | SGMCLS | Read (batch) | OPNQRYF filter: class actual END date between From date 01 and To date 31 |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or all-authorised) schools for the run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or all) course units for the run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class/student set (staged student-level layout); re-read for the report 2 part 2 view |
| Companion Extraction Set | WRKDBA | Read-write (per-run member) | Companion work file of the extraction; populated by SST781 (not staged) |
| Aggregation Work | WRKSSN | Read-write (per-run member) | Aggregation rows written by SST778 (not staged); sorted keys SSNSCT/SSNTCH/SSNCMM/SSNCNM/SSNUSM/SSNSTR/SSNCLN used by the driver |
| Position Work | WRKPST | Read-write (per-run member) | Work file of the SST778 family; purpose Unable to determine from source code (not staged) |
| Class List Work | WRKSCN | Read-write (per-run member) | Work file of the SST778 family; purpose Unable to determine from source code (not staged) |
| End Work | WRKEAN | Read-write (per-run member) | Work file of the SST778 family; purpose Unable to determine from source code (not staged) |
| Logical Members | WRKDBTL3 / WRKPSTL1 / WRKSCNL1 / WRKEANL4 | Read (per-run member, logical) | Logical members over the four work files, created for the report 2 print programs |
| Query Views | WRKSSN1 / WRKSSN2 / WRKDBT2 | Read (run time) | OPNQRYF views: detail (report 1), summary (report 2 part 1), student detail (report 2 part 2) |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_UNIT_LOOKUP }o--o{ CLASS_EXTRACTION : "course unit of extracted rows"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_MASTER ||--o{ COMPANION_EXTRACT : "companion set"
    CLASS_EXTRACTION ||--o{ AGGREGATION_WORK : "aggregated into"
    TEACHER_MASTER ||--o{ CLASS_EXTRACTION : "teacher of rows"
    AGGREGATION_WORK ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    CLASS_EXTRACTION ||--o{ EXTRACTION_VIEW : "viewed sorted as"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_SELECTION : "authorises schools"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_LOOKUP : "references"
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

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** teacher number (key), STFNAM/STLNAM/STONAM
(name parts used by ARR004). Definition not staged.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used by the SGM527 school authorization checks. Staged definition: MENUPRF.pf.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Staged
definition: MENUCTL.pf.

### SCHOOL_AUTHORIZATION (physical file SCHUAL)

**Business Purpose:** Sales team/staff store-scope table introduced by the 280212
change. The F-spec and the chain statements referencing it are COMMENTED OUT in the
staged source, so the effective school scope is set by SGM527 alone. Staged
definition: SCHUAL.pf.

### CLASS_MASTER (physical file SGMCLS)

**Business Purpose:** Register of classes. The batch filters it with
`(SCLAED *GE <From date 01>) *AND (SCLAED *LE <To date 31>)` -- classes that
ACTUALLY ENDED within the period (the module's period bound). Staged definition:
SGMCLS.pf.

**Attributes proven by staged usage:** SCLAED (class actual end date, used in the
filter), SCLASD (class actual commencement date, mapped into the query view for the
extraction program). The rest of the record is processed by SST781 (not staged).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run member carrying the selected school set: the single
keyed school, the multi-selected set (SST632), or, when blank, the looped set of
all schools authorised for the user (SGM527). Staged definition: WRKDLC.pf.
Read by the batch extraction (SST781, not staged).

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run member carrying the selected course-unit set: the
single keyed unit (resolved through SGMCCUL1), the multi-selected set (SST633), or,
when blank, the full course-unit register. Staged definition: WRKDPT.pf. Read by
the batch extraction (SST781, not staged).

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run member carrying the extracted class/student set. The
staged layout (shared multi-member file, member header "School Debtor Trx File") is
student-level: one record per store/class/teacher/student. Re-read by the driver
for the report 2 part 2 view (WRKDBT2). Staged definition: WRKDBT.pf.

**Attributes proven by staged layout and usage:** WTRNUM (store number), WCLNUM
(class number), WCJTCH (teacher number), WSNUMB (student number), WSMCSD (student
start date), WSMCED (student end date), WSTELH/WSTELF (home/office tel number),
WITEMN (payment item code; carried as the course-unit dimension in the driver's
sort), WGBNUM (course base number), WFYYMM (item YYYYMM from), WTYYMM (item YYYYMM
to), WITAMT/WITGST/WAINVA (item amount/GST/term advance invoice), W00AMT..W181MT
(aged amount bands), WSTYPE (student type); key WCLNUM + WSNUMB + WSTYPE. The exact population rules are written by SST781 (not
staged).

### COMPANION_EXTRACT (physical file WRKDBA)

**Business Purpose:** Companion work file of the extraction set; cleared (CLRPFM)
and zeroed by the driver, populated/consumed by SST781/SST778. Definition not
staged; contents Unable to determine from source code.

### AGGREGATION_WORK (physical file WRKSSN)

**Business Purpose:** Aggregation rows written by SST778 (not staged); the rows are
sorted by the driver into two OPNQRYF views for the two report parts.

**Attributes proven by staged usage (sort keys only):** SSNSCT (school), SSNTCH
(teacher), SSNCMM (class commencement month), SSNCNM (course number), SSNUSM (course
unit name), SSNSTR (store), SSNCLN (class number). Full record layout not staged.

### POSITION_WORK (physical file WRKPST)

**Business Purpose:** Work file of the SST778 family; cleared (CLRPFM) and zeroed
by the driver, with a logical member (WRKPSTL1) created for the report 2 print
programs. Definition not staged; contents Unable to determine from source code.

### CLASS_LIST_WORK (physical file WRKSCN)

**Business Purpose:** Work file of the SST778 family; created and zeroed by the
driver, with a logical member (WRKSCNL1) created for the report 2 print programs.
Definition not staged; contents Unable to determine from source code.

### END_WORK (physical file WRKEAN)

**Business Purpose:** Work file of the SST778 family; created and zeroed by the
driver, with a logical member (WRKEANL4) created for the report 2 print programs.
Definition not staged; contents Unable to determine from source code.

### LOGICAL_MEMBERS (WRKDBTL3 / WRKPSTL1 / WRKSCNL1 / WRKEANL4)

**Business Purpose:** Logical members over the four per-run work files, created by
the driver (ADDLFMBR) immediately before report 2 is printed; the print programs
SST782/SST823 read the ordered data through them. Definitions not staged.

### QUERY_VIEWS (WRKSSN1 / WRKSSN2 / WRKDBT2)

**Business Purpose:** OPNQRYF views built at run time for the print programs:
WRKSSN1 over the aggregation file keyed (SSNSCT)(SSNTCH)(SSNCMM)(SSNUSM)(SSNSTR)
(SSNCLN) for the detail report (report 1); WRKSSN2 over the aggregation file keyed
(SSNSCT)(SSNTCH)(SSNCMM)(SSNCNM)(SSNUSM)(SSNSTR)(SSNCLN) for the summary report
(report 2 part 1); WRKDBT2 over the class extraction file keyed (WGBNUM)(WCJTCH)
(WFYYMM)(WTYYMM)(WITEMN)(WTRNUM)(WCLNUM)(WSNUMB) for report 2 part 2.

---

## 4. Relationship Descriptions

- **SCHOOL_MASTER hosts CLASS_MASTER:** each class belongs to one school (store);
  the batch's per-run school set (WRKDLC) is built from schools the user is
  authorised for.
- **COURSE_UNIT_LOOKUP references CLASS_EXTRACTION:** the extracted rows carry the
  course unit number (WITEMN) resolved from the course-unit selection (WRKDPT).
- **CLASS_MASTER is extracted into CLASS_EXTRACTION:** the OPNQRYF view over
  SGMCLS (class actual end date within the period) is the input of SST781, which
  writes the per-run WRKDBT member.
- **CLASS_EXTRACTION is aggregated into AGGREGATION_WORK:** SST778 (not staged)
  reads the extraction set and writes the aggregation rows consumed by the reports.
- **TEACHER_MASTER is referenced by CLASS_EXTRACTION:** the extracted rows carry
  the teacher number (WCJTCH); when a teacher was requested on screen it is passed
  to the extraction as a parameter.
- **AGGREGATION_WORK is viewed sorted as QUERY_VIEWS:** two OPNQRYF orderings feed
  the two report parts; **CLASS_EXTRACTION is viewed sorted as WRKDBT2** for the
  second part of report 2.
- **USER_PROFILE_PREFERENCE authorises SCHOOL_SELECTION:** the internal user number
  drives the SGM527 checks that build/validate the school set.

---

## 5. Key Design Notes

- The module's period bound is the class ACTUAL END date (SCLAED), not the
  commencement date -- this distinguishes the "By End Mth" variant from the
  commencement-month sibling modules.
- The driver's only direct data logic is the OPNQRYF filter; extraction (SST781)
  and aggregation (SST778) are shared SST777-family programs and are not staged, so
  the entity relationships inside the batch are documented only as far as the
  driver's file operations prove them.
- WRKDBT is a shared multi-member work file; its staged layout is exactly the
  student-level layout used by this module (the 08/06/2011 note records an added
  StudentType field).
- Per-run members are created, cleared, and zeroed in the driver (ADDMBR/CLRPFM/
  ZAPMBR lifecycle); nothing persists between runs.

---

## 6. Known Gaps and Migration Notes

- **Core batch not staged:** SST781 (extraction), SST778 (aggregation), SST822
  (report 1), SST782/SST823 (report 2) are not staged; the counting rules and the
  roles of WRKDBA/WRKPST/WRKSCN/WRKEAN are Unable to determine from source code.
- **File definitions not staged:** STCMST, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN
  (and the four logical members / three query views) have no staged definitions;
  attributes are documented from usage (sort keys and driver operations) only.
- **No printer files referenced:** the staged driver contains no OVRPRTF
  statements; print destinations are Unable to determine from source code.
- **Shared files and programs:** WRKDBT/WRKSSN and the SST777-family programs are
  shared with sibling modules; changes in one module affect all.
- Migration note: replace the per-run multi-member work files with a transaction
  scope keyed by job id, and make the OPNQRYF views explicit queries so the
  ordering of the report data is visible and testable.

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School Base (when single value) | Must exist in the School Master (TBLSTR) | "School Base selected does not exist." |
| V-002 | School Base (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Course Unit (when single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-004 | Teacher # (when entered) | Must exist in the Teacher Master (STCMST) | "Teacher # is not valid." |
| V-005 | Class Actual End Month From | Must not be blank | "Class actual end month from must not be blank !" |
| V-006 | Class Actual End Month From | Valid YYYYMM calendar month (SGM525) | "Class actul end month from must be in YYYYMM format." (staged typo) |
| V-007 | Class Actual End Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | Class Actual End Month To (defaulted to current) | Must not be blank | "Class actual end month to must not be blank !" |
| V-009 | Class Actual End Month To | Valid YYYYMM calendar month (SGM525) | "Class actual end month to must be in YYYYMM format." |
| V-010 | Class Actual End Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | End Month To vs End Month From | To must be >= From (no span cap in this module) | "Actual end month to must be >=Actual end month from." |
| V-012 | Report boxes | At least one must be 'X' | "At least one report must be selected." |
| V-013 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-014 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search Criteria | End months From/To, school, course unit, optional teacher #, report flags, optional run-at date/time | Entered on the screen; drives the batch run |
| Per-Run Member | The member name obtained from MBRGET and created in the work files | Allocated at CLP start (WRKDPT/WRKDLC) and batch start (WRKDBT/WRKDBA/WRKSSN/WRKPST/WRKSCN/WRKEAN + 4 logical); zeroed at end/cancel |
| School Set | The WRKDLC member contents (single school, multi-set, or all-authorised loop) | Written on Accept (screen); read by SST781 in batch |
| Course Set | The WRKDPT member contents (single unit, multi-set, or full register) | Written on Accept (screen); read by SST781 in batch |
| Extraction Set | The WRKDBT member (student-level layout) and companion members written by SST781 | Created in batch; input to SST778 and the report 2 part 2 view |
| Aggregation Set | The WRKSSN member contents written by SST778 | Created in batch; consumed by the print programs |
| Sorted Views | OPNQRYF views WRKSSN1 (report 1), WRKSSN2 (report 2 part 1), WRKDBT2 (report 2 part 2) | Created immediately before each print call; closed after |
| Job Submission | SBMJOB of SST821JQ (immediate or scheduled) | Created on Accept; runs in the print job queue as job SST821JQ |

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
validation; name parts (STFNAM/STLNAM/STONAM) resolved via ARR004 on screen. The
batch receives the teacher number as a parameter to SST781; further use of the
teacher master in batch is inside SST781 (not staged).

### 12.4 MENUPRF -- User Profile Preferences

Staged definition (MENUPRF.pf). Used: chain by the signed-in user profile (screen);
internal user number (MENUSR) used by the SGM527 school-authorization checks; 0
when the profile is unknown.

### 12.5 MENUCTL -- System Control

Staged definition (MENUCTL.pf). Used: screen header (CTLCTR) and footer (CTLSCR)
text; read-only.

### 12.6 SCHUAL -- School Authorization

Staged definition (SCHUAL.pf). The F-spec and the chain statements referencing it
(280212 change, stamped 28022) are COMMENTED OUT in the staged source; the
effective school scope is set by SGM527 alone. No active read in this module.

### 12.7 SGMCLS -- Class Master

Staged definition (SGMCLS.pf). Used in batch: opened through an OPNQRYF query view
on the condition `(SCLAED *GE <From date 01>) *AND (SCLAED *LE <end date 31>)`
(classes that actually ended within the period), mapping SCLASD into the view for
the extraction program.

### 12.8 WRKDLC / WRKDPT -- School and Course Selection

Staged definitions (WRKDLC.pf, WRKDPT.pf). Multi-member work files; the per-run
member carries the selected (or derived) school set and course-unit set between the
screen and the batch programs. Re-overridden by the batch driver (OVRDBF does not
carry into the submitted job).

### 12.9 WRKDBT -- Class/Student Extraction

Staged definition (WRKDBT.pf, shared multi-member file; the staged member's header
reads "School Debtor Trx File"). In this module's per-run member the staged layout
is student-level: WTRNUM (store), WCLNUM (class), WCJTCH (teacher), WSNUMB
(student), WSMCSD/WSMCED (student start/end dates), WSTELH/WSTELF (home/office
tel), WITEMN (payment item code / course unit dimension), WGBNUM (course base),
WFYYMM/WTYYMM (item from/to months), WITAMT/WITGST/WAINVA, W00AMT..W181MT (aged
amount bands), WSTYPE (student type); key WCLNUM + WSNUMB + WSTYPE. The exact
population is done by SST781 (not staged). Re-read in batch for the report 2 part
2 view (WRKDBT2) ordered by (WGBNUM)(WCJTCH)(WFYYMM)(WTYYMM)(WITEMN)(WTRNUM)
(WCLNUM)(WSNUMB).

### 12.10 WRKDBA / WRKSSN / WRKPST / WRKSCN / WRKEAN -- Batch Work Files

Definitions not staged. WRKSSN holds the aggregation rows written by SST778; the
driver orders it by (SSNSCT)(SSNTCH)(SSNCMM)(SSNUSM)(SSNSTR)(SSNCLN) for report 1
(WRKSSN1) and by (SSNSCT)(SSNTCH)(SSNCMM)(SSNCNM)(SSNUSM)(SSNSTR)(SSNCLN) for
report 2 part 1 (WRKSSN2). WRKDBA, WRKPST, WRKSCN and WRKEAN are companion work
files of the shared SST777 family; four logical members (WRKDBTL3, WRKPSTL1,
WRKSCNL1, WRKEANL4) are created for the report 2 print programs. All are cleared,
created, overridden, and zeroed by the driver; their contents are produced and
consumed by SST781/SST778/SST782/SST823, none of which is staged. Purpose and
layout: Unable to determine from source code.

### 12.11 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_UNIT_LOOKUP }o--o{ CLASS_EXTRACTION : "course unit of extracted rows"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_MASTER ||--o{ COMPANION_EXTRACT : "companion set"
    CLASS_EXTRACTION ||--o{ AGGREGATION_WORK : "aggregated into"
    TEACHER_MASTER ||--o{ CLASS_EXTRACTION : "teacher of rows"
    AGGREGATION_WORK ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    CLASS_EXTRACTION ||--o{ EXTRACTION_VIEW : "viewed sorted as"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_SELECTION : "authorises schools"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_LOOKUP : "references"
    CLASS_EXTRACTION }o--o{ CLASS_MASTER : "references"
```

The full entity overview, per-entity definitions, and relationship descriptions
are in section 9A (Embedded ERD).

---

## 13. Data Flow

```
User entry (SCRN1)
  |  School, Course Unit, Teacher #, End Month From (blank)/To (defaulted current),
  |  report boxes (at least one X), optional Run at Date/Time
  v
SST820 validation chain
  |-- read: MENUPRF (user profile -> internal user number)
  |-- read: MENUCTL (header/footer)
  |-- call: DATGET / DATCHG / DATE10 (screen date; To month defaulted)   [INIT]
  |-- read: TBLSTR (school existence + name) + call SGM527 (authority) [CHKSTR]
  |-- read: SGMCCUL1 (course unit existence + description)         [CHKCRU]
  |-- read: STCMST (teacher existence + name) + call ARR004
  |-- call: SGM525 / DAT506 / DAT507 (month validity, year range, conversion)
  |-- call: DAT505 / IDATE / DATCHG (run-at date validity and conversion)
  v
Cmd07 Accept
  |-- WRTDTA: write school set to WRKDLC (single, multi, or all-authorised loop)
  |-- WRTDTA: write course set to WRKDPT (single, multi, or full register)
  |-- return success code plus report flags to the controller
  v
SST820CL
  |-- MENU16 option 8228 -> print job queue
  |-- SBMJOB SST821JQ as job SST821JQ (immediate or SCDDATE/SCDTIME)
  |-- MSGJOBQ 'SST821JQ'
  v
SST821JQ (batch)
  |-- ADDMBR x6 (WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN); OVRDBF x8 (incl. WRKDLC/WRKDPT)
  |-- OVRDBF SGMCLS; OPNQRYF where (SCLAED >= From 01) AND (SCLAED <= end 31)
  |-- CLRPFM WRKDBT/WRKDBA/WRKSSN; CALL SST781 PARM(&TCHN)  [not staged]
  |      (reads WRKDLC school set, WRKDPT course set; writes extraction set)
  |-- CALL SST778 (aggregation into WRKSSN)                 [not staged]
  |-- [report 1 X] OPNQRYF (SSNSCT SSNTCH SSNCMM SSNUSM SSNSTR SSNCLN) -> WRKSSN1; CALL SST822
  |-- [report 2 X] ADDLFMBR/OVRDBF x4; OPNQRYF (SSNSCT SSNTCH SSNCMM SSNCNM SSNUSM SSNSTR SSNCLN) -> WRKSSN2; CALL SST782
  |                OVRDBF WRKDBT; OPNQRYF (WGBNUM WCJTCH WFYYMM WTYYMM WITEMN WTRNUM WCLNUM WSNUMB) -> WRKDBT2; CALL SST823
  |-- END: DLTOVR *ALL; ZAPMBR x12
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SST820FM)

Display file: 24 x 80, *DS3, CHGINPDFT(CS), MSGLOC(24), KEEP, BLINK, PRINT;
command formats CF01, CF02, CF04, CF06, CF07. The DDS record TEXT reads "Event
performance reporting selection screen" (carried over from a sibling module); the
displayed title is program-set.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SST820' | Text | Program id |
| 1,20 | CTLCTR (40A, reverse) | Output | Centred system name (System Control) |
| 1,65-71 | 'Date:' + SCDATE (8Y, underlined yellow, '  /  /    ') | Output | Today's date with century |
| 2,20 | TITLE (40A, reverse) | Output | Screen title; set by the program from TTL,1 ('Retention to Extension Course By End Mth') |
| 2,65-71 | 'Time:' + TIME (colon edit, underlined yellow) | Output | Current time |
| 4,3 | 'School Base:' label | Text | School prompt |
| 4,16 | WTRNUM (3Y 0, Z edit) | Input | Single school number; highlight/protect indicator 21; write-protected (N22) when multi-selected; hint '(Blank = all authorised schools)' when blank |
| 4,21 | WTRNAM (40A, pink) | Output | Resolved school name or blank hint |
| 6,3 | 'Course Unit:' label | Text | Course unit prompt |
| 6,16 | WGUSNM (8A) | Input | Single course unit name; highlight/protect indicators 23/24; write-protected (N24) when multi-selected; hint '(Blank = all)' when blank |
| 6,26 | WGUDSC (40A, yellow) | Output | Resolved course unit description or blank hint |
| 8,3 | 'Teacher #..:' label | Text | Teacher prompt |
| 8,16 | WTCNUM (5Y 0, EDT4) | Input | Optional teacher number; highlight/protect indicator 30 |
| 8,26 | WTCNAM (40A, blue) | Output | Resolved teacher name (ARR004) |
| 10,3 | 'Class Actual End Month From:' label | Text | Period prompt |
| 10,33 | WFRYM (6Y 0, EDT4) | Input | From month YYYYMM; highlight/protect indicator 25 (no default -- opens blank) |
| 10,41 | 'To' label | Text | -- |
| 10,45 | WTOYM (6Y 0, EDT4) | Input | To month YYYYMM; highlight/protect indicator 26 (defaulted to the current month on open) |
| 10,52 | '(YYYYMM)' | Text | Format hint |
| 13,3 | 'Report(s) Include' | Text | Report prompt |
| 13,21 | '(X)' | Text | Marker prompt |
| 13,26 | WREP1 (1A) | Input | Report 1 flag; highlight/protect indicator 27 |
| 13,29 | '1. Details report' | Text | Report 1 label |
| 14,26 | WREP2 (1A) | Input | Report 2 flag; highlight/protect indicator 28 |
| 14,29 | '2. Summary report by School Base, Teacher' | Text | Report 2 label |
| 18,10 | 'Run at Date.......:' label | Text | Schedule prompt |
| 18,30 | WWRUND (8Y 0, '  /  /    ') | Input | Run-at date DD/MM/YYYY; highlight/protect indicator 31 |
| 18,42 | '(DD/MM/YYYY)' | Text | Format hint |
| 19,10 | 'Run at Time.......:' label | Text | Schedule prompt |
| 19,30 | WRUNTM (6Y 0, '  :  :  ') | Input | Run-at time HH:MM:SS; highlight/protect indicator 32 |
| 19,42 | '(HH:MM:SS)' | Text | Format hint |
| 21,10 | ERROR (60A, blinking high intensity) | Output | Validation error message |
| 22,2 | CTLSCR (78A) | Output | Screen footer (System Control) |
| 23,2 | 'Cmd 01 = Return' | Text | Exit |
| 23,25 | 'Cmd 02 = Multi School' | Text | Multi-school selection |
| 23,54 | 'Cmd 07 = Accept Selections' / 'Cmd 06 = Search Teacher#' | Text | Both DDS text lines are defined at 23,54; Cmd06 has no handler in the staged source (dead key) |
| 24,25 | 'Cmd 04 = Multi Course Code' | Text | Multi-course selection |

Field highlighting on error: school (21), school-multi (22), course unit (23/24),
teacher (30), From month (25), To month (26), report boxes (27/28), run-at date
(31), run-at time (32) -- reverse video with protection.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| 1. Details report | User marks 'X' on the report 1 box | SST822 print program (not staged) reading the WRKSSN query view WRKSSN1 ordered by school (SSNSCT), teacher, class commencement month, course unit name, store, class; the driver passes the From and To months | Detail rows of the retention-to-extension aggregation. Exact layout: Unable to determine from source code (SST822 not staged) |
| 2. Summary report by School Base, Teacher | User marks 'X' on the report 2 box | Part 1: SST782 (not staged) reading WRKSSN view WRKSSN2 ordered by school, teacher, class commencement month, course number, course unit name, store, class. Part 2: SST823 (not staged) reading the WRKDBT view WRKDBT2 ordered by course base, teacher, item from month, item to month, course unit, store, class, student; the driver passes the From and To months | Summary by school base and teacher, followed by a student-level detail part. Exact layouts: Unable to determine from source code (SST782/SST823 not staged) |

The staged batch driver contains NO OVRPRTF statements; the physical printer files
and their delivery destination are Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST820CL | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST820CL, SST821JQ | Create work-file members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | SST821JQ | Create logical work-file members | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST820CL, SST821JQ | Zero work-file members (cleanup) | Available (staged in _SUBPROGRAMS) |
| MENU16 | SST820CL, SST821JQ | Resolve print job queue from control option 8228 | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | SST820CL | Job message 'SST821JQ' | Available (staged in _SUBPROGRAMS) |
| SST632 | SST820 (Cmd02) | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | SST820 (Cmd04) | Multi-course (code) selection | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST820 (CHKSTR + WRTDTA) | School access authority check (active) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST820 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST820 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST820 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SST820 (INIT) | Current date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | SST820 (INIT) | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | SST820 (INIT) | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | SST820 | Run-at date century handling | Available (staged in _SUBPROGRAMS) |
| IDATE | SST820 | Run-at date validity check | Available (staged in _SUBPROGRAMS) |
| ARR004 | SST820 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SST821JQ | SST820CL | Batch job driver | This module |
| SST781 | SST821JQ | Class/student extraction (shared SST777 family) | Not found |
| SST778 | SST821JQ | Aggregation (shared SST777 family) | Not found |
| SST822 | SST821JQ | Report 1 (details) print program | Not found |
| SST782 | SST821JQ | Report 2 part 1 print program | Not found |
| SST823 | SST821JQ | Report 2 part 2 print program | Not found |

IBM i commands used (not programs): CHGVAR, MONMSG, SBMJOB, OVRDBF, CLRPFM,
OPNQRYF, CLOF, DLTOVR, GOTO/CMDLBL.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SST820FM | SCRN1 | Selection screen (fields, schedule, report boxes, error line) |

---

## 17. Error Handling

Errors are handled with a compile-time message table (ERR, 17 elements, 60
characters each, shown on DSPF line 21 blinking high intensity) and per-field
highlight indicators. Four display-string constants (DSC,1-4) and one title
constant (TTL,1) supply the name-field hints and the screen title. No errors are
raised to the operating system; the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School Base selected does not exist." | Single school not in TBLSTR | WTRNUM (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | WGUSNM (23) |
| ERR,3 | "At least one report must be selected." | Neither report box marked 'X' | WREP1/WREP2 (27/28) |
| ERR,4 | "Please use 'X' only" | Declared only; never placed on the error line in the staged source | -- |
| ERR,5 | "Invalid Run at Date entered." | Run-at date missing or invalid | WWRUND (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run-at date in the future | WWRUND (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Date/time pairing violated | WRUNTM (32) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range or before now | WRUNTM (32) |
| ERR,9 | "Class actual end month from must not be blank !" | From month blank | WFRYM (25) |
| ERR,10 | "Class actul end month from must be in YYYYMM format." (staged typo) | SGM525 rejects From month | WFRYM (25) |
| ERR,11 | "Class actual end month to must not be blank !" | To month blank | WTOYM (26) |
| ERR,12 | "Class actual end month to must be in YYYYMM format." | SGM525 rejects To month | WTOYM (26) |
| ERR,13 | "Actual end month to must be >=Actual end month from." | To < From | WFRYM/WTOYM (25/26) |
| ERR,14 | "Months difference must not be greater than 12 months." | Declared only; no span check exists in this module | -- |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school | WTRNUM (21) |
| ERR,16 | "Teacher # is not valid." | Teacher not in STCMST | WTCNUM (30) |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields), DSC,4
"(Blank = all teachers)" (declared; no teacher-hint field exists on the staged
screen). Title: TTL,1 "Retention to Extension Course By End Mth". The DAT506
year-range message is written by DAT506 itself into the error line, not from this
table.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows ERR,15. Active in this module (the SCHUAL chain from the 280212 change is commented out) |
| All-schools authority | In the screen's selection write, when no school is keyed, the School Master loop calls SGM527 per school and writes only authorised schools to WRKDLC |
| Batch school scope | The batch works from the per-run school set (WRKDLC) built on screen; further scope rules live in the not-staged extraction program (SST781) |
| Write authority | Screen program writes only to the per-run work files (WRKDLC, WRKDPT); batch programs write only to the per-run work files and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST820CL]
    CLP --> MBRGET[MBRGET member name]
    CLP --> ADDMBR[ADDMBR add members]
    CLP --> MAIN[SST820 main program]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP --> ZAPMBR[ZAPMBR zero members]
    CLP --> JQ[SST821JQ batch driver, job SST821JQ]
    JQ --> ADDLFMBR[ADDLFMBR logical members]
    JQ --> SST781[SST781 extraction, not staged]
    JQ --> SST778[SST778 aggregation, not staged]
    JQ --> PRT1[SST822 report 1 print, not staged]
    JQ --> PRT2[SST782 report 2 part 1 print, not staged]
    JQ --> PRT3[SST823 report 2 part 2 print, not staged]
    MAIN --> SST632[SST632 multi-school]
    MAIN --> SST633[SST633 multi-course]
    MAIN --> AUTH[SGM527 school authority]
    MAIN --> UTILS[SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SST820CL | 1 |
| 2 | MBRGET, ADDMBR, SST820, MENU16, MSGJOBQ, ZAPMBR, SST821JQ | 2 |
| 3 | SST632, SST633, SGM527, SGM525, DAT505-DAT507, DATE10, DATGET, DATCHG, IDATE, ARR004, ADDLFMBR, SST781, SST778, SST822, SST782, SST823 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SST820FM screen file] --> RPG[SST820]
    CLP[SST820CL] --> RPG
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
    CLP --> JQ[SST821JQ]
    JQ --> ADDLFMBR[ADDLFMBR]
    JQ --> SGMCLS[(SGMCLS via OPNQRYF)]
    JQ --> SST781[SST781 not staged]
    JQ --> SST778[SST778 not staged]
    JQ --> PRT[SST822, SST782, SST823 not staged]
    JQ --> WRKB[(WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN)]
```

Not staged: SST781, SST778, SST822, SST782, SST823, any printer files (no OVRPRTF
in the staged driver), and the work file definitions WRKDBA/WRKSSN/WRKPST/WRKSCN/
WRKEAN (plus the logical members and query views). All other dependencies are
staged.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III and
  OPM CL. Programs reference database files and other programs by simple name
  without library qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file, single record (SCRN1),
  KEEP/BLINK, command-key routing (Cmd01/02/04/07; Cmd06 declared but unhandled),
  per-field highlight indicators 21-28, 30, 31/32.
- **Data access:** keyed chains for reference lookups; sequential loops for the
  all-authorised-school and all-course-unit writes in the screen's selection write;
  OPNQRYF query views over the class master (filter) and the batch work files
  (three sorted views for the two report parts).
- **Controller pattern:** two-phase controller (member allocation + interactive ->
  job submission). No authentication phase in the staged source; the school
  authorisation checks live in the screen program.
- **Batch pattern:** per-run multi-member work files (MBRGET/ADDMBR/ADDLFMBR/
  ZAPMBR lifecycle), CLRPFM before extraction and again before report 2,
  flag-guarded print sections (IF &REP1 = 'X' / IF &REP2 = 'X'), independent print
  programs per report part, no OVRPRTF overrides in the staged driver.
- **Error model:** screen-level compile-time message table with field
  highlighting; DAT506 writes its own message text into the error line.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain, submission, and batch chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to batch and leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A / 12.11 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low in the staged set: one screen program with a straightforward validation chain
  and two validation subroutines (CHKSTR, CHKCRU), and two linear CL programs
  (controller and driver). The analytical bulk (extraction, aggregation, printing)
  lives in not-staged shared programs.

### 23.2 Notable Patterns

- No authentication gate in the controller (no SGM580/GETUSR); consistent with the
  report-family pattern of menu-level access control.
- The SGM527 school-authority check is ACTIVE on screen, both in CHKSTR and in the
  all-schools selection write (WRTDTA); the sales-team/staff (SCHUAL) portion of
  the same 280212 change is commented out -- identical to the sibling modules.
- The class filter "actually ended within the period" (SCLAED >= From 01 AND SCLAED
  <= end 31) is built in the driver with OPNQRYF QRYSLT rather than inside an RPG
  program -- the period bounds are computed in CL (month day 01 / month day 31).
- The module was modified from SST777 (09/01/2007, Janice Tay); the shared batch
  programs (SST781/SST778) and the report 2 part 1 print program (SST782) are
  SST777-family programs, so changes there affect the whole family.
- The driver re-overrides the selection files (WRKDLC/WRKDPT) because OVRDBF does
  not carry into the submitted job; WRKSSN/WRKEAN are overridden with SHARE(*YES)
  so the print programs can read them.
- Report 2 re-clears the class extraction file (CLRPFM WRKDBT) before creating its
  logical members; if SST781 wrote rows into that member, this clear is required
  for the report 2 part 2 view to be consistent -- the exact interaction lives in
  the not-staged programs.

### 23.3 Missing Documentation

- SST781, SST778, SST822, SST782, SST823 not staged: the extraction population
  rules, the aggregation counting rules, report column layouts, page breaks, and
  delivery cannot be documented; the staged driver has no OVRPRTF statements.
- WRKDBA/WRKSSN/WRKPST/WRKSCN/WRKEAN and the four logical members / three query
  views not staged: record layouts are known only from usage (sort keys in the
  driver).
- STCMST definition not staged: attribute list inferred from usage (STFNAM/
  STLNAM/STONAM).
- Local working fields of SST820 (XYYMM, ZYYMM, ERRFDT, XCENT, XDATE, SCHCEN,
  SCHDAT, WRUNCN, WRUNDT, XMINUT, XSECND, ERRYN, XERROR, ERRMSG, OUTCDA, KEYSTR,
  WSTORE, ASNUM, IDEPT, ISDEPT, ICLAS, ISCLAS, in addition to the I-spec working
  areas TEMDAT, TEMMM and TEMDD)
  are used but their D-spec declarations are not present in the staged copy; the
  declaration location is Unable to determine from source code.

### 23.4 Commented-out / Removed Code

- **Sales-team/staff scope check disabled:** the SCHUAL F-spec (line 17, stamped
  28022F*) and the CHAIN SCHUAL statements in CHKSTR (line 436) and WRTDTA (line
  357) from the 280212 change are commented out; only the SGM527 check is
  effective.
- **DSPF TEXT mismatch:** the display file record TEXT reads "Event performance
  reporting selection screen" -- a label carried over from a related report; the
  displayed title is the program-set one (TTL,1).
- **Dead command key:** Cmd06 "Search Teacher#" is declared on the screen (CF06,
  help text at 23,54) but has no handler in the staged RPG; the key does nothing.
  Both the Cmd07 and Cmd06 help texts are defined at the same screen position
  (23,54).
- **Unused error message:** ERR,14 ("Months difference must not be greater than 12
  months.") is declared but never used by active code (no span check exists).
  ERR,4 ("Please use 'X' only") is also declared but never placed on the error
  line.
- **Unused display string:** DSC,4 "(Blank = all teachers)" is declared but no
  teacher-hint field exists on the staged screen.
- **Staged typo:** ERR,10 reads "Class actul end month from must be in YYYYMM
  format." ("actul").
- **Vestigial CLP line:** `/* GOTO INTERACT */` (line 46 of SST820CL) is a
  commented-out branch leftover from the SST777 base.
- **Inconsistent MSGJOBQ call style:** the scheduled path uses the literal form
  (CALL MSGJOBQ 'SST821JQ ') while the immediate path uses CALL PGM(MSGJOBQ)
  PARM('SST821JQ  ').
- **Redundant job-queue lookup:** the batch driver re-resolves the job queue
  (MENU16 option 8228) although the job already runs in that queue; the result is
  not used.
- **Shared job name:** the batch job always runs as SST821JQ (named after the
  driver program).
- **Shared work file header:** the staged WRKDBT definition carries the header text
  "School Debtor Trx File" -- the file is a shared multi-member work file reused
  across modules.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| TBLSTR | Read (screen) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| SGMCCUL1 | Read (screen) | Available | Staged in _SUBPROGRAMS\SGMCCUL1.lf |
| STCMST | Read (screen) | Not found | Definition not staged |
| MENUPRF | Read (screen) | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | Read (screen) | Available | Staged in _SUBPROGRAMS\MENUCTL.pf |
| SCHUAL | (commented-out use) | Available | Staged in _SUBPROGRAMS\SCHUAL.pf |
| SGMCLS | Read (batch, via OPNQRYF) | Available | Staged in _SUBPROGRAMS\SGMCLS.pf |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS (.pf) |
| WRKDBT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS\WRKDBT.pf (shared multi-member file; staged member header "School Debtor Trx File") |
| WRKDBA | Read-write (per-run member) | Not found | Definition not staged; produced/consumed by not-staged SST781/SST778 |
| WRKSSN | Read-write (per-run member) | Not found | Definition not staged; produced by SST778, read by SST822/SST782 |
| WRKPST | Read-write (per-run member) | Not found | Definition not staged; logical member WRKPSTL1 created for report 2 |
| WRKSCN | Read-write (per-run member) | Not found | Definition not staged; logical member WRKSCNL1 created for report 2 |
| WRKEAN | Read-write (per-run member) | Not found | Definition not staged; logical member WRKEANL4 created for report 2 |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SST820 / SST820CL / SST821JQ | This module | This module |
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add work-file member | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Add logical work-file member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero work-file member | Available (staged in _SUBPROGRAMS) |
| MENU16 | Job queue lookup (option 8228) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job message | Available (staged in _SUBPROGRAMS) |
| SST632 | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course (code) selection | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (active) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| DAT505 / DAT506 / DAT507 | Date handling | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Date handling | Available (staged in _SUBPROGRAMS) |
| IDATE | Run-date validity | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SST781 | Class/student extraction (shared SST777 family) | Not found |
| SST778 | Aggregation (shared SST777 family) | Not found |
| SST822 | Report 1 (details) print | Not found |
| SST782 | Report 2 part 1 print (SST777 family) | Not found |
| SST823 | Report 2 part 2 print | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST820FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (report 1) | Unable to determine from source code -- no printer file is referenced in the staged driver (no OVRPRTF statements) |
| (report 2 part 1 / part 2) | Unable to determine from source code -- as above |

### A.5 Summary

15 database/work file entries: 9 available (TBLSTR, SGMCCUL1, MENUPRF, MENUCTL,
SCHUAL, SGMCLS, WRKDLC, WRKDPT, WRKDBT), 6 not found (STCMST, WRKDBA, WRKSSN,
WRKPST, WRKSCN, WRKEAN). 23 programs in the call map: 18 available, 3 in this
module (SST820, SST820CL, SST821JQ), 5 not found (SST781, SST778, SST822, SST782,
SST823). 1 display file (staged). Printer files: not referenced in the staged
driver.

---

## Appendix B: Source Code Listing

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST820CL.CLP | 81 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST820CL.CLP |
| SST820.RPG | 537 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST820.RPG |
| SST820FM.DSPF | 133 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST820FM.DSPF |
| SST821JQ.CLP | 138 | 01_SOURCE_FILE\SST820_Retention_To_Extension_By_End_Mth\SST821JQ.CLP |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SST820CL (6 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDPT/WRKDLC members | Available (staged in _SUBPROGRAMS) |
| SST820 | Selection screen (returns selections, report flags, cancel code) | This module |
| MENU16 | Resolve print job queue (option 8228) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job message 'SST821JQ' | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero members on cancel | Available (staged in _SUBPROGRAMS) |
| (SBMJOB) | Submit SST821JQ as job SST821JQ | IBM i command |

### D.2 SST820 (12 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course (code) selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (CHKSTR and the all-schools write) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range (own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | YMD/DMY conversion | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Screen date and run-date handling | Available (staged in _SUBPROGRAMS) |
| DAT505 / IDATE | Run-at date validity | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |

### D.3 SST821JQ (8 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Job queue lookup (result unused) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create the six batch work members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Create the four logical members (report 2) | Available (staged in _SUBPROGRAMS) |
| SST781 | Class/student extraction (receives teacher number) | Not found |
| SST778 | Aggregation into WRKSSN | Not found |
| SST822 | Report 1 (details) print (receives From/To months) | Not found |
| SST782 | Report 2 part 1 print | Not found |
| SST823 | Report 2 part 2 print (receives From/To months) | Not found |
| ZAPMBR | Zero members at end (x12) | Available (staged in _SUBPROGRAMS) |

*End of SST820 Complete Functional Specification (Business View v2.0)*
