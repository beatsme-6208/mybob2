# Account Payable Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S648 -- Account Payable Listing
> **Primary Program:** SPM812 (RPG OPM) with CL controller SPM812CL
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC (shared helpers in CTLSRC)
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

## Diagram Files

No rendered images are produced in this markdown build. All diagrams are given
inline as fenced mermaid blocks (process flow, component dependency, ERD). The
diagram index in Section 22 lists the conventional image paths for later
rendering.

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

## 1. Executive Summary

The Account Payable Listing module (SPM812) is a selection screen that schedules
account payable report runs. It does not produce the reports itself: it collects
the run parameters -- three report flags (at least one required), the school
scope (single keyed school, multi-school picker, or blank = all authorised
schools), an optional minimum-record amount, an optional Excel-by-email download
flag, and an optional run-at date/time -- validates them, records the school
scope in a per-run work-file member, and hands the parameters to the controller,
which submits the report program SPM813JQ as batch job AP_RPT (immediately or
scheduled) on the job queue configured in system options question 8228, and
announces the job via the shared message program.

Unlike most modules in this family, the staged controller (SPM812CL) performs no
program-level authorisation (no SGM580, no GETUSR); entry control is at menu
level (Unable to determine from source code). The only user-specific security
check in the module is the per-school access authority check (SGM527) for a
keyed school.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SPM812CL.CLP | CL controller (work-file setup, screen call, job submission, cleanup) | 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812CL.CLP |
| SPM812.RPG | Main RPG program (selection screen, validation, work-file write) | 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812.RPG |
| SPM812FM.DSPF | Display file (record format SCRN1) | 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF |
| WRKDLC.pf / TBLSTR.pf / MENUPRF.pf / MENUCTL.pf / OPTIONS.pf / SCHUAL.pf / GLCNTL.pf | File definitions (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SGM527.rpg / SGM670.rpg / SST632.rpg | Authority, e-mail, and picker programs (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT505.rpg / DAT506.rpg / DATE10.rpg / DAT507.rpg / IDATE.rpg | Date utilities (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| MENU16.rpg / MBRGET.rpg / ADDMBR.clp / ZAPMBR.clp / MSGJOBQ.CLP | Options, member, and message utilities (reference) | 01_SOURCE_FILE\ (staged, various) |

### 1.2 Scope

**In scope:** everything SPM812CL and SPM812 do with the staged sources,
including the work-file setup, the selection screen, the validation chain, the
work-file write on Accept, and the controller's job-submission and cleanup chain.

**Out of scope:** the report program SPM813JQ (the actual AP report job; source
not staged, marked Not found in Appendix A), and the file definitions of MKTSLP,
TBLSTX, SYSEMP, and MBRROLL (used only inside the staged helper programs).

## 2. Program Overview

### 2.1 Entry Point

| Item | Value |
|---|---|
| Menu | Music School Administration -- Account Payable (S648) |
| Menu option | Unable to determine from source code |
| Called program | SPM812CL (CL controller) |
| Authorisation gate | None in the staged controller (no SGM580, no GETUSR) |

### 2.2 SPM812CL (CL, 77 lines)

| Aspect | Detail |
|---|---|
| Lines (staged) | 77 |
| Purpose | Prepare the per-run work-file member, run the selection screen, submit the report job, clean up |
| Phases | 1. Member setup (MBRGET, ADDMBR, OVRDBF) 2. Interactive (CALL SPM812) 3. Post-processing (cancel cleanup OR job submission plus announcement) |
| Key variables | &CANCOD (2), &REP1/&REP2/&DETR/&MTRNUM/&DWNLDD (1 each), &MBR1 (8), &RECAMT (7 2), &RECAMC (7), &XRUNDT/&XRUNTM (6 0), &XSCHDT/&XSCHTM (char 6), &RUNQ (8), &CTLQS/&CTLQAL (OPTIONS parameters) |
| Authorisation | None (no SGM580, no GETUSR) -- BR-001 |
| Job submitted | SPM813JQ as JOB(AP_RPT) on the job queue from options question 8228 |

Flow: PGM (line 12) -> DCLs (13-34) -> CALL MBRGET(&MBR1) (36) -> CALL
ADDMBR('WRKDLC' &MBR1) (37) -> OVRDBF WRKDLC MBR(&MBR1) (38) -> CALL SPM812 with
9 parameters (40-41) -> IF &CANCOD='KA' GOTO END1 (43-45; END1 at line 75
deletes the member via ZAPMBR) -> CHGVAR &CTLQS 8228 (51) -> CALL MENU16 (52-53)
-> &RUNQ=&CTLQAL; &RECAMC=&RECAMT (55-56) -> IF &XRUNDT=0 GOTO SCREEN1 (58) ->
otherwise schedule variables (59-60) and scheduled SBMJOB (61-64) -> CALL
MSGJOBQ 'AP_Rpt' (65/72) -> END: DLTOVR *ALL (76) -> ENDPGM (77). A
commented-out `GOTO INTERACT` remains at line 47.

### 2.3 SPM812 (RPG OPM, 376 lines)

| Aspect | Detail |
|---|---|
| Lines (staged) | 376 |
| Compilation model | OPM, fixed-format RPG III (staged copy is reflowed -- see 23.4) |
| Files | SPM812FMC (E WORKSTN); MENUCTL (IF E, chain key 1); TBLSTR (IF E K); MENUPRF (IF E K); *SCHUAL (IF E K, commented out); WRKDLC (UF E K, update) |
| I-specs | SDS USERID (system area 254-263); DS fields TEMDAT/TEMMM/TEMDD (unused in active code) |
| E-specs | TTL (1,1,40); DSC (1,3,45); ERR (1,10,60) |
| Entry PLIST (9) | WREP1 (1), WREP2 (1), DETR (1), MTRNUM (1), WRUNDT (6 0), WRUNTM (6 0), CANCOD (2), RECAMT (7 2), WDWNLD (1) |
| Subroutines | WRTDTA (248-281), CHKSTR (285-321), INIT (325-358) |
| Tags | START (63), SKIP (232), ENDPGM (241) |
| Returns | CANCOD 'OK' (Accept) or 'KA' (Cmd01); WRUNDT filled with the 6-digit run-at date when given |

Mainline (43-62): OPEN/CHAIN 1/CLOSE MENUCTL (header/footer text; the not-found
indicator is set but not branched on); CHAIN MENUPRF by USERID (found ->
INUSR# = MENUSR; not found -> INUSR# = 0); EXSR INIT. Loop (63-243): TAG START;
EXFMT SCRN1; clear the error line; clear the highlight indicators (SETOF 21 23,
MOVEA to indicators 25 and up); command-key handlers and the validation chain
(Section 3).

### 2.4 SPM812FM (DSPF, 118 lines)

| Aspect | Detail |
|---|---|
| Lines (staged) | 118 |
| Formats | SCRN1 (single record with all selection fields) |
| Attributes | DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT capability (unused), KEEP, BLINK, CF01, CF02, CF07 |
| DDS header TEXT | "Event performance reporting selection screen" -- copy-paste residue, not part of any layout row |
| Compile stamps | 20250811 TAYLH (V7R4M0); older stamps 91/07/10 TRACY (R03M00) and QPGMR (R08M00) |

Screen layout (row/column): 'SPM812' label (1,3); centred system name (1,20);
'Date:' plus system date SCDATE yellow (1,65); 'Time:' plus TIME (2,65); screen
title TITLE (2,20); 'School.....:' (6,10) plus school number WTRNUM (6,23) and
name WTRNAM (6,28); '(X)' marker (8,28); 'Report(s) Include' (8,10) and the
three report flags WREP1 (9,29), WREP2 (10,29), DETR (11,29) with labels at
column 32; 'Additional Criteria for the above - reports:' (13,10); 'Print
Records With Amount >=' (14,10) plus amount RECAMT (14,40) plus '( 0 for all
records )' (14,50); 'To receive data in EXCEL format by- email Y/N ?' (16,10)
plus flag WDWNLD (16,58); 'Run at Date.......:' (18,10) plus WWRUND (18,30,
DD/MM/YYYY) plus hint (18,42); 'Run at Time.......:' (19,10) plus WRUNTM (19,30,
HH:MM:SS) plus hint (19,42); error line ERROR (21,10, red); footer (22,2);
'Cmd 01 = Return' (23,2), 'Cmd 02 = Multi School' (23,26), 'Cmd 07 = Accept
Selections' (23,54).

Highlight indicators: 21 = school number (reverse, protected); 22 = school
number and name write-protected (multi mode); 25 = DETR; 27 = WREP1; 28 = WREP2;
29 = WDWNLD; 31 = WWRUND; 32 = WRUNTM.

## 3. Functional Specification

### 3.1 SPM812CL -- Work File Setup and Program Launch

1. MBRGET returns the next available work-file member name (&MBR1) from the
   member roll.
2. ADDMBR creates that member in the WRKDLC work file (with retry logic per its
   staged source).
3. OVRDBF overrides WRKDLC to the new member for the session; everything the
   screen program (and the SST632 picker it calls) writes to WRKDLC goes to this
   private member.
4. SPM812 is called with the 9-parameter list; it returns the report flags,
   scope flag, 6-digit run-at date, run-at time, the 2-character status, the
   amount, and the download flag.
5. No authorisation call is made at any point (BR-001).

### 3.2 SPM812 -- Mainline Initialisation (before the loop)

1. MENUCTL is opened, chained on key 1 (single control record), and closed; the
   centred system name (CTLCTR) and footer (CTLSCR) land on the screen. The
   not-found indicator is set but not branched on.
2. MENUPRF is chained by the signed-in user profile: found -> internal user
   number = the profile's user number; not found -> internal user number = 0.
   No record is ever written to MENUPRF by this program.
3. EXSR INIT (lines 325-358): school number zeroed, school name set to the hint
   "(Blank = all authorised schools)", scope flag 'N' (blank = all), screen
   title "Account Payable Reports As At"; the system date is retrieved (DATGET),
   converted to century plus year-month-day (DATCHG), fetched with century for
   display (DATE10 -> SCDATE), and converted to YYYYMMDD (DAT507) for the
   before-today comparison.

### 3.3 SPM812 -- SCRN1 Command Key Routing

| Key | Condition | Action |
|---|---|---|
| Cmd01 (Return) | *INKA | Status 'KA', GOTO ENDPGM -- the controller deletes the work-file member and ends; nothing is submitted |
| Cmd02 (Multi School) | *INKB | CALL SST632 with the scope flag; if 'Y' (schools selected): school number blanked, name "Multi-selected", write-protect on, scope 'Y'; otherwise: write-protect off, name "(Blank = all authorised schools)", scope 'N' |
| Enter (no command key) | NKG | GOTO START -- the screen redisplays and the validation chain re-runs |
| Cmd07 (Accept) | KG | EXSR WRTDTA, status 'OK', GOTO ENDPGM -- the controller submits the job |

Every pass through START (lines 64-67): the error line is cleared, highlight
indicators 21 and 23 are cleared, and indicators 25 and up are cleared (MOVEA
'00000000' *IN,25).

### 3.4 SPM812 -- Enter Validation Chain

The validation chain runs on every screen pass, in this order; any failure sets
the error line and the field highlight and returns to START (redisplay):

1. **School (single-school mode only):** N22 EXSR CHKSTR (line 94; skipped while
   write-protected). CHKSTR: school number zero -> name = "(Blank = all
   authorised schools)"; non-zero -> CHAIN TBLSTR: not found -> ERR,1 "School
   selected does not exist." plus highlight 21; found -> name = school master
   name, then CALL SGM527 with the internal user number and school number:
   result not 'Y' -> ERR,2 "You are not authorised to access this school." plus
   highlight 21.
2. **Report flags (lines 97-103):** all three (WREP1, WREP2, DETR) not 'X' ->
   ERR,3 "At least one report must be selected." plus highlights 27, 28, 25.
3. **Download flag (lines 106-111):** neither 'Y' nor 'N' -> ERR,9 "Please enter
   'Y'-Yes or 'N'-No for download data." plus highlight 29.
4. **Email check (warning only, lines 113-121):** if the flag is 'Y', CALL
   SGM670: if the user has no email address, the error line is cleared and set
   to ERR,10 "You do not have email address in employee master." -- NO GOTO
   START; processing continues (BR-010).
5. **Schedule skip (lines 126-131):** if run-at date and run-at time are both
   zero -> GOTO SKIP (immediate run; all schedule checks bypassed).
6. **Date required (lines 135-139):** date zero (time non-zero) -> ERR,5
   "Invalid Run at Date entered." plus highlight 31.
7. **Date validity (lines 141-154):** DAT505 converts the 8-digit DDMMYYYY to
   6-digit DDMMYY plus century; IDATE validates the calendar date (error ->
   ERR,5 plus 31).
8. **Year range (lines 159-167):** DAT506 checks the year range (error ->
   DAT506's own message text moved to the error line, plus 31).
9. **Date not before today (lines 169-191):** DATCHG converts to century plus
   year-month-day; if the century is below the current century, or the same
   century with a lower year-month-day -> ERR,6 "Run at Date cannot be before
   Current Date." plus 31.
10. **Time required (lines 195-199):** time zero while a date is given -> ERR,7
    "Run at Time can only be 0 if the Run at Date is blank." plus 32.
11. **Time range (lines 201-206):** time below 0 or above 235959 -> ERR,8
    "Invalid Run at Time entered." plus 32.
12. **Time components (lines 208-221):** minute = time DIV 100; second = the
    whole time value copied (Z-ADD, no modulo -- the documented anomaly,
    BR-016); either above 59 -> ERR,8 plus 32.
13. **Time not in the past (lines 223-230):** TIME into QTIME; if date = today
    (century and year-month-day equal to the system date) and time < QTIME ->
    ERR,8 plus 32.

### 3.5 SPM812 -- WRTDTA (Work File Write on Accept)

Only in single-school mode (write-protect off, line 250):

- School number non-zero (line 251): scope flag = 'Y' (line 252); work store =
  school number (line 253); CHAIN WRKDLC by store plus zero department (line
  254) -- if the record is absent, write it (line 256; duplicate avoided, since
  the SST632 picker may already have written the school).
- School number zero (lines 260-262): scope flag = 'N' (all authorised schools;
  nothing written).

A commented-out block (lines 264-279, markers tlh--/06046) preserves the
pre-2006 behaviour: a full loop over the School Master (SETLL/READ) with a
per-school SCHUAL chain, writing every store into WRKDLC for the blank-school
case.

### 3.6 SPM812 -- CHKSTR Detail

The key list (INUSR#, STRNUM) is built at the top (lines 287-289, the SCHUAL
key) -- now used only by commented-out code. The active path is: zero school ->
hint name; non-zero -> TBLSTR chain (existence) -> SGM527 (authority). The
pre-2012 path (chain the user-to-school authorisation file after SGM527, lines
311-314) is commented out.

### 3.7 SPM812CL -- Job Submission Chain (after status other than 'KA')

1. CHGVAR &CTLQS 8228; CALL MENU16 (lines 51-53) -> the options record for
   question 8228; &RUNQ = the record's alpha value (the job queue name).
   Missing-option behaviour is not tested in the source (Unable to determine
   from source code).
2. &RECAMC = character form of the amount (line 56).
3. If &XRUNDT = 0 (no schedule): SBMJOB CALL SPM813JQ(&REP1 &REP2 &DETR &MTRNUM
   &MBR1 &RECAMC &DWNLDD) JOB(AP_RPT) JOBQ(&RUNQ) -- immediate (lines 69-71);
   then CALL MSGJOBQ 'AP_Rpt    ' (line 72).
4. Else: &XSCHDT/&XSCHTM = the 6-digit run-at date/time (lines 59-60); the same
   SBMJOB with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) -- scheduled (lines 61-64);
   then CALL MSGJOBQ 'AP_Rpt   ' (line 65).
5. END (line 76): DLTOVR *ALL; ENDPGM (line 77). The work-file member is NOT
   deleted on this path; the member name is passed to SPM813JQ so the job reads
   the selected schools.
6. Cancel path (status 'KA'): END1 (line 75) calls ZAPMBR('WRKDLC  ' &MBR1) to
   delete the member, then the same DLTOVR *ALL / ENDPGM.

## 4. Logical Application Structure

```
SPM812CL (CL controller)
 |-- MBRGET            Next work-file member name         (staged)
 |   `-- [file] MBRROLL (not staged)
 |-- ADDMBR            Create WRKDLC member               (staged)
 |-- OVRDBF            Override WRKDLC to the member
 |-- SPM812            Main screen program (9-parameter contract)
 |-- [only if status = KA]
 |    `-- ZAPMBR       Delete the WRKDLC member           (staged)
 |-- [only if status = OK]
 |    |-- MENU16       Options question 8228 -> job queue (staged)
 |    |    `-- [file] OPTIONS (staged)
 |    |-- SBMJOB       SPM813JQ as JOB(AP_RPT)            (SPM813JQ not staged)
 |    `-- MSGJOBQ      Announce the submitted job         (staged)
 |-- DLTOVR *ALL       Remove all overrides

SPM812 internals
 |-- SCRN1             Single selection screen (CF01/CF02/CF07)
 |-- Cmd01             Return (status KA)
 |-- Cmd02             Multi-school picker (SST632, staged)
 |-- Cmd07             Accept -> WRTDTA -> status OK
 |-- Enter             Validation chain, redisplay
 |-- [files] MENUCTL, MENUPRF, TBLSTR, WRKDLC (SCHUAL F-spec commented out)
 |-- Subroutines
 |    |-- INIT         Title, hint, scope, system date resolution
 |    |-- CHKSTR       School existence (TBLSTR) + authority (SGM527)
 |    `-- WRTDTA       Write the keyed school to WRKDLC
 `-- Validation calls
      |-- SGM670       Email check (warning only)
      |-- DAT505 / IDATE / DAT506 / DATCHG   Date conversion and validity
      `-- DATGET / DATE10 / DAT507           System date resolution

SST632 (picker, staged)     -> TBLSTR, TBLSTX, WRKDLC, SGM527
SGM527 (authority, staged)  -> SCHUAL, MKTSLP, TBLSTX
SGM670 (email, staged)      -> GLCNTL, MENUPRF, SYSEMP
MENU16 (options, staged)    -> OPTIONS
MBRGET (member, staged)     -> MBRROLL
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Account Payable Listing" from the menu. SPM812CL obtains a
   member name (MBRGET), creates a WRKDLC member (ADDMBR), and overrides WRKDLC
   to it. There is no program-level authorisation gate in the staged
   controller.
2. SPM812 resolves the internal user number from MENUPRF, reads the system
   header text, and opens the "Account Payable Reports As At" screen: blank
   school with the hint "(Blank = all authorised schools)", no report marked, no
   schedule.
3. The user sets the school scope (keyed school, Cmd02 multi-school, or blank),
   marks the reports, sets the amount filter and the download flag, and
   optionally the run date/time. Every Enter runs the validation chain; any
   failure highlights the field and redisplays. The SGM670 email check shows a
   warning but does not stop the run.
4. Cmd07 (Accept) writes the keyed school into the work-file member
   (single-school mode only) and returns status 'OK'. The controller resolves
   the job queue (options 8228 via MENU16), submits SPM813JQ as AP_RPT
   (scheduled or immediate), announces it (MSGJOBQ), and removes the overrides;
   the member is retained for the job.
5. Cmd01 (Return) returns status 'KA'; the controller deletes the member and
   ends without submitting anything.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Menu option: Account Payable Listing] --> B[Controller: obtain a work-file member, add it to WRKDLC, override WRKDLC to it]
    B --> C[Screen opens: blank school with all-authorised hint, no report marked, no schedule]
    C --> D{User action}
    D -- Cmd01 Return --> Z1[Status KA: controller deletes the work-file member, removes overrides, ends, nothing submitted]
    D -- Cmd02 Multi School --> P1[SST632 picker: mark one or more authorised schools, selections written to the work-file member]
    P1 -- at least one marked --> P2[School field blanked and write-protected, label Multi-selected, scope multi-selected]
    P1 -- none marked --> P3[School field released, label Blank = all authorised schools, scope blank]
    P2 --> V
    P3 --> V
    V{School field valid}
    V -- multi mode, check skipped --> R
    V -- blank, accepted --> R
    V -- exists in School Master and user authorised --> R
    V -- not in School Master --> E1[Error: School selected does not exist, field highlighted] --> C
    V -- not authorised for school --> E2[Error: not authorised to access this school, field highlighted] --> C
    R{At least one report marked X}
    R -- no --> E3[Error: At least one report must be selected, report fields highlighted] --> C
    R -- yes --> D1{Download flag Y or N}
    D1 -- no --> E4[Error: enter Y or N for download, field highlighted] --> C
    D1 -- yes --> M{Download Y with no email in employee master}
    M -- yes --> W1[Warning shown: no email address, NOT blocking, continue]
    M -- no --> S
    W1 --> S
    S{Run at date and time both blank}
    S -- yes, immediate run --> A1
    S -- date blank, time given --> E5[Error: Invalid Run at Date, date highlighted] --> C
    S -- date given --> S1{Date a valid calendar date, in year range, not before today}
    S1 -- no --> E6[Error on run at date, date highlighted] --> C
    S1 -- yes --> T1{Time given}
    T1 -- no --> E7[Error: time can only be 0 if date is blank, time highlighted] --> C
    T1 -- yes --> T2{Time within range, components 00 to 59, not in the past if today}
    T2 -- no --> E8[Error: Invalid Run at Time, time highlighted] --> C
    T2 -- yes --> A1{Cmd07 Accept pressed}
    A1 -- Enter without accept --> C
    A1 -- yes --> A2[Single school written to work-file member if absent, status OK]
    A2 --> J{Controller: run at date given}
    J -- yes --> J1[SBMJOB SPM813JQ named AP_RPT to configured job queue with schedule date and time]
    J -- no --> J2[SBMJOB SPM813JQ named AP_RPT to configured job queue immediately]
    J1 --> J3[MSGJOBQ announces AP_Rpt, overrides removed]
    J2 --> J3
```

## 6. Decision Logic

### 6.1 Exit vs Accept

Cmd01 sets the status to 'KA' at any time (the controller deletes the work-file
member and ends). Cmd07 is honoured only after the full validation chain has
passed on that pass; it then runs WRTDTA and sets the status to 'OK' (the
controller submits the job).

### 6.2 Multi-School Write Protection

Indicator 22 (set when SST632 returns a selection, line 84) locks the school
number and name fields (write-protect in the DDS), skips the CHKSTR school
validation (N22, line 94), and skips the WRTDTA single-school write (line 250).
It is cleared only by pressing Cmd02 again and returning with no selection
(line 87).

### 6.3 Skip vs Validate Schedule

Both run-at fields zero -> GOTO SKIP (lines 128-131; all schedule checks
bypassed; the job is submitted immediately). Any non-zero value enters the full
date/time chain.

### 6.4 Blocking vs Warning

Every validation in the chain blocks (error line plus highlight plus GOTO
START) EXCEPT the SGM670 email check (lines 113-121), which sets the error line
to ERR,10 and continues. The selection is still accepted and the download flag
still passes to the job.

### 6.5 Date Validity

DAT505 converts the keyed 8-digit DDMMYYYY to 6-digit DDMMYY plus a century
flag; IDATE performs the calendar check; DAT506 performs the year-range check
(writing its own message); DATCHG produces the century plus year-month-day used
for the not-before-today comparison (century first, then year-month-day within
the same century).

### 6.6 Time Validity

Zero (with a date) -> ERR,7. Above 235959 -> ERR,8. Minute = time DIV 100;
second = the WHOLE time value copied (no modulo -- as staged, only time values
000001-000059 can pass the "second above 59" test; the intended rule is HH:MM:SS
with 00-59 components). If the date is today, the time must not be earlier than
the system time (TIME -> QTIME comparison).

## 7. State Transitions

The module has one screen, one write-protect state, and two return statuses.

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Screen initialised | Blank school with hint, scope 'N', title set | Program start | Any user action |
| Single-school mode | School keyed and validated; indicator 22 off | Valid keyed school | Cmd02 with a selection; Cmd01; Cmd07 |
| Multi-school mode | Schools recorded in the member; indicator 22 on, fields locked | Cmd02 returning 'Y' | Cmd02 returning 'N' (releases the fields); Cmd01; Cmd07 |
| Validation failure | Error line set, field highlighted, screen redisplayed | Any failed check (except the email warning) | Next Enter |
| Email warning shown | ERR,10 on the error line, processing continues | Download 'Y' with no email | Next validation outcome overwrites the line |
| Accepted | Status 'OK'; keyed school written to the member (if applicable) | Cmd07 after a clean validation pass | Controller submission completes |
| Cancelled | Status 'KA'; member deleted, no job | Cmd01 at any time | Controller ends |
| Job submitted | AP_RPT queued (scheduled or immediate), announced via MSGJOBQ | Controller post-processing on 'OK' | Batch job runs (out of scope) |

After a failed validation the entered fields remain so the user can correct and
retry; the write-protect state persists until Cmd02 is used again.

## 8. Business Rules

The following is the full Business Rules Wiki (identical to
`SPM812-Business-Rules-Wiki.md`).

---
# Account Payable Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Account
Payable Listing module (SPM812) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user select which account payable reports to run, for which
school(s), with an optional minimum-amount filter, an optional scheduled run date and
time, and an optional email delivery of the data in Excel format. The selection is handed
to a controller that submits the report program (SPM813JQ) as a batch job named AP_RPT.

**DDS screen references:** SCRN1 (single record with all selection fields) -- confirmed
from local read of 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF.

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

The Account Payable Listing module ("Account Payable Reports As At" on screen) is a
selection screen that schedules the account payable report run. It does not print or
produce the reports itself; it collects the run parameters and hands them to a batch job.

The screen shows: the system date and title at the top; a School field (number plus
resolved name, with the hint "Blank = all authorised schools"); three report selection
flags; an "Additional Criteria" section with a minimum record amount; a "To receive data
in EXCEL format by email Y/N?" flag; and a "Run at Date" / "Run at Time" pair for
optional scheduling.

The three reports that can be marked (at least one is required):

| Flag | Screen label |
|---|---|
| Report 1 | 1. Details by School,Base, Course - Unit |
| Report 2 | 2. Summary By School, Item Month |
| Detail Report | 3. Detail by Student with Contact - Information |

School scope: the user can enter a single school number (validated against the School
Master and checked against the user's authorisation), use Cmd02 (Multi School) to open
the multi-school picker (SST632) and mark any number of authorised schools, or leave the
field blank to cover all schools the user is authorised for.

After a successful Accept, the controller submits the report program SPM813JQ as batch
job AP_RPT on the job queue configured in the system options table (question 8228),
either immediately or at the entered date/time, and then announces the job via the shared
message program MSGJOBQ.

| Property | Value |
|---|---|
| Module Name | Account Payable Listing |
| Primary Program | SPM812 |
| Controller | SPM812CL |
| Screen File | SPM812FM (record format SCRN1) |
| Primary Database Files | WRKDLC (selected-schools work file, multi-member) |
| Related Files | TBLSTR (School Master), MENUPRF (User Profile Preferences), MENUCTL (System Control) |
| Business Area | Music School Administration -- Account Payable |

---

## 2. How to Access This Module

This module is accessed from the Account Payable area of the Music School Administration
menu. The exact menu option number is Unable to determine from source code.

**Note:** unlike most modules in this family, the staged controller (SPM812CL) contains
NO program-level authentication call (no SGM580, no GETUSR). Entry control for this
module is therefore applied at the menu level; the exact menu-level control is Unable to
determine from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Account Payable Listing |
| 3 | Select the option |
| 4 | The controller creates a work-file member and opens the selection screen (no program-level auth gate in the staged source) |
| 5 | The "Account Payable Reports As At" screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SPM812-User-Stories.md.

- **US-001:** Open the account payable report selection screen
- **US-002:** Choose the school scope (single, multi, or all authorised)
- **US-003:** Select the reports, amount filter, and email download option
- **US-004:** Schedule the report run for a future date and time
- **US-005:** Accept the selection and have the report job submitted
- **US-006:** Cancel the run and have the temporary work file cleaned up

---

## 4. Business Rules

### BR-001: No Program-Level Entry Gate in the Staged Controller

**Rule:** The controller (SPM812CL) performs no school-user authentication call before
opening the selection screen. The staged source contains no SGM580 or GETUSR call in
either SPM812CL or SPM812.

**Business Impact:**
- Access to this module is controlled by the calling menu (menu-level authorisation).
- The menu-level control mechanism is Unable to determine from source code.
- The only user-specific security check performed is the per-school access authority
  check (BR-006) for a keyed school.

Source: SPM812CL.CLP lines 12-41 (PGM through CALL SPM812 -- no auth call present);
SPM812.RPG lines 43-62 (entry PLIST and mainline -- no auth call present).

---

### BR-002: Signed-In User Profile Resolves to an Internal User Number

**Rule:** On startup the module looks up the signed-in user profile in the User Profile
Preferences file (MENUPRF). If the profile is registered, its user number becomes the
internal user number used for the school access authority check; if the profile is not
registered, the internal user number is 0.

Source: SPM812.RPG lines 36-37 (USERID from system area), 58-60 (CHAIN MENUPRF by USERID;
not found -> internal user number 0; found -> internal user number = user number).

---

### BR-003: Screen Initial Values

**Rule:** When the screen opens: the title line shows "Account Payable Reports As At";
the School number is blank (zero) and the School name shows the hint "(Blank = all
authorised schools)"; the scope flag is "blank = all"; and the system date (with
century) is shown at the top right. The report flags, amount, download flag, and schedule
fields are left as the user will key them.

Source: SPM812.RPG subroutine INIT lines 325-358 (WTRNUM zero, WTRNAM = DSC,2, MTRNUM
'N', TITLE from the TTL constant, system date via DATGET/DATCHG/DATE10/DAT507) and
constants lines 360-365.

---

### BR-004: School Field Is Optional -- Blank Means All Authorised Schools

**Rule:** The School number may be left blank. When blank, the run covers all schools the
user is authorised for; the scope flag is set to "blank = all" and the hint "(Blank = all
authorised schools)" is shown. When a school number is keyed, it must pass the checks in
BR-005 and BR-006.

Source: SPM812.RPG subroutine CHKSTR lines 291-294 (school number zero -> name = DSC,2
hint) and WRTDTA lines 260-262 (school number zero -> scope flag 'N').

---

### BR-005: A Keyed School Must Exist in the School Master

**Rule:** When a school number is keyed (and the screen is not in multi-school mode), it
must exist in the School Master; its full name is then displayed next to the field.

**Business Impact:**
- Fail: "School selected does not exist." is shown and the School field is highlighted.

Source: SPM812.RPG lines 94 (CHKSTR only in non-multi mode), 296-304 (CHAIN TBLSTR; not
found -> ERR,1 + highlight 21, GOTO START; found -> name = school master name).

---

### BR-006: The User Must Be Authorised for the Keyed School

**Rule:** After a keyed school is found in the School Master, the shared school access
authority program SGM527 checks whether the signed-in user's internal user number is
authorised for that school (checking the user access level control and, failing that, the
sales team/staff area assignment where the school is active). If the user is not
authorised, the entry is rejected before anything else is validated.

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown and the School field is highlighted.

Source: SPM812.RPG lines 305-317 (MOVEL blank to the authority result, CALL SGM527 with
internal user number + school number, result not 'Y' -> ERR,2 + highlight 21, GOTO
START) and staged SGM527.rpg lines 55-79 (SCHUAL chain first; then MKTSLP chain-type
area with TBLSTX school-active check).

---

### BR-007: Cmd02 (Multi School) Opens the Multi-School Picker

**Rule:** Pressing Cmd02 (Multi School) opens the multi-school picker program SST632.
That picker lists the schools the user is authorised for and lets the user mark any
number of them with 'X'; its selection is written into the per-run work file (WRKDLC).

If SST632 returns that at least one school was selected:
- the scope flag becomes "multi-selected";
- the School number is cleared to blank and the School name shows "Multi-selected";
- the School fields become write-protected for the rest of the session (the user cannot
  then key a single school);
- the single-school validation (BR-005/BR-006) is skipped while write-protected.

If SST632 returns that nothing was selected:
- the scope flag becomes "blank = all";
- the School fields are released and the hint "(Blank = all authorised schools)" is shown.

Source: SPM812.RPG lines 77-91 (Cmd02: CALL SST632; 'Y' -> WTRNUM 0, WTRNAM blanked then
DSC,3, write-protect indicator 22 on; otherwise indicator 22 off, DSC,2, scope flag
'N'); staged SST632.rpg (picker: authorised-school listing, X marks, Cmd07 writes
selections to WRKDLC and returns 'Y' when any exist, 'N' otherwise; Cmd01 clears the
work file and returns 'N').

---

### BR-008: At Least One Report Must Be Selected

**Rule:** Of the three report flags (Report 1, Report 2, Detail Report), at least one
must be marked 'X'. The flags are passed unchanged to the report job.

**Business Impact:**
- Fail: "At least one report must be selected." is shown and all three report fields are highlighted.

Source: SPM812.RPG lines 97-103 (all three flags not 'X' -> highlights 27, 28, 25,
ERR,3, GOTO START).

---

### BR-009: The Excel Download Flag Must Be Y or N

**Rule:** The "To receive data in EXCEL format by email Y/N?" field must contain 'Y' or
'N' (blank is not accepted). The flag is passed unchanged to the report job.

**Business Impact:**
- Fail: "Please enter 'Y'-Yes or 'N'-No for download data." is shown and the field is highlighted.

Source: SPM812.RPG lines 106-111 (flag not 'Y' and not 'N' -> highlight 29, ERR,9, GOTO START).

---

### BR-010: Email Download Requires an Email Address in the Employee Master (Warning Only)

**Rule:** When the download flag is 'Y', the shared program SGM670 checks whether the
signed-in user has an email address in the employee master (the user is resolved to a
staff number via the User Profile Preferences, the company is taken from the company
control file, and the employee master is checked for a non-blank email). If no email
address is found, the error line is set to "You do not have email address in employee
master."

**Important (finding):** this check is NON-BLOCKING. After showing the message the
program continues with the schedule validation and will still accept the selection; the
download flag 'Y' is passed to the job regardless. Whether the job then delivers or
suppresses the email is Unable to determine from source code (SPM813JQ not staged).

Source: SPM812.RPG lines 113-121 (flag 'Y' -> CALL SGM670; result not 'Y' -> error line
cleared then ERR,10 set; NO GOTO START) and staged SGM670.rpg lines 19-39 (company from
GLCNTL first record, staff number from MENUPRF, SYSEMP chain, email non-blank -> 'Y').

---

### BR-011: Minimum Record Amount Filter Is Optional

**Rule:** The "Print Records With Amount >=" field (two decimals) is optional; 0 (or
blank, which is treated as 0) means all records. The value is passed to the report job,
where it is used to filter records by amount. How the report applies the filter is
Unable to determine from source code (SPM813JQ not staged).

Source: SPM812FM.DSPF lines 99-104 (label, field, "( 0 for all records )"); SPM812CL.CLP
lines 56, 61-62, 69-71 (amount converted to character and passed to SPM813JQ).

---

### BR-012: Run at Date and Time Are Both Optional -- Blank Means Run Now

**Rule:** The Run at Date and Run at Time fields are both optional. If both are blank
(zero), no schedule validation runs and the job is submitted immediately.

Source: SPM812.RPG lines 126-131 (both fields zero -> GOTO SKIP, bypassing all schedule
checks); SPM812CL.CLP lines 58, 69-72 (run at date zero -> immediate SBMJOB without
schedule date/time).

---

### BR-013: Run at Time Cannot Be Given Without a Run at Date

**Rule:** If the Run at Time is filled in but the Run at Date is blank, the entry is
rejected.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the Run at Date field is highlighted.

Source: SPM812.RPG lines 135-139 (date zero while the skip test failed -> highlight 31,
ERR,5, GOTO START).

---

### BR-014: Run at Date Must Be a Valid Calendar Date Within the Allowed Year Range

**Rule:** A non-blank Run at Date (keyed as DDMMYYYY) is converted to a 6-digit date
(DDMMYY plus century) by the shared program DAT505 and then validated as a real
calendar date by the shared program IDATE. A second shared program (DAT506) then checks
the year range; DAT506 writes its own message text into the error line when it rejects
the date.

**Business Impact:**
- Fail (IDATE): "Invalid Run at Date entered." is shown, field highlighted.
- Fail (DAT506): the message supplied by DAT506 is shown, field highlighted.

Source: SPM812.RPG lines 141-154 (DAT505 conversion, IDATE check, error 'Y' -> ERR,5 +
highlight 31) and lines 159-167 (DAT506 year range; error 'Y' -> DAT506 message moved to
error line + highlight 31).

---

### BR-015: Run at Date Must Not Be Before the Current Date

**Rule:** The validated Run at Date is converted to year-month-day (century plus 6-digit
date) and compared with the current system date. A date earlier than today is rejected.
Today and future dates are accepted (a future date schedules the job).

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the Run at Date field is highlighted.

Source: SPM812.RPG lines 169-191 (DATCHG to year-month-day; century less than current
century -> ERR,6; same century and date less than current date -> ERR,6).

---

### BR-016: Run at Time Rules (Range, Components, Not in the Past)

**Rule:** When a Run at Date is given, the Run at Time (keyed as 6 digits, HHMMSS) must:
(a) not be zero -- "Run at Time can only be 0 if the Run at Date is blank.";
(b) not exceed 23:59:59;
(c) have a minute component of 00-59 and a second component of 00-59; and
(d) if the Run at Date is today, not be earlier than the current system time.

**Known anomaly (finding):** the staged source computes the minute component as
(time divided by 100) and the second component as the WHOLE time value copied, with no
modulo. Read literally, condition (c) is only satisfied by time values 000001 to 000059
(i.e. 00:00:01 to 00:00:59); any time whose value is 60 or more is rejected by the
"second component greater than 59" test. The evident intent (consistent with every other
program in this template family) is minute = value 100 to 9999 / 100 remainder 100 and
second = value remainder 100. The live behaviour should be verified before relying on
scheduled times.

**Business Impact:**
- Fail (a): "Run at Time can only be 0 if the Run at Date is blank." (time highlighted)
- Fail (b) or (c): "Invalid Run at Time entered." (time highlighted)
- Fail (d): "Invalid Run at Time entered." (time highlighted)

Source: SPM812.RPG lines 195-199 (zero -> ERR,7), 201-206 (below 0 or above 235959 ->
ERR,8), 208-221 (minute = time DIV 100; second = whole time copied; either above 59 ->
ERR,8), 223-230 (date = today and time below system time -> ERR,8).

---

### BR-017: Accept Writes the Single Selected School into the Work File

**Rule:** On Accept, in single-school mode (not write-protected) with a school keyed, the
module marks the scope flag "multi-selected" (meaning: specific schools are recorded in
the work file) and writes the school into the per-run work file (WRKDLC) if it is not
already present there (the multi-school picker has already written its selections into
the same member). With a blank school, nothing is written and the scope flag stays
"blank = all" -- the job will then cover all schools the user is authorised for (the
filtering happens in the report job, Unable to determine from source code).

Source: SPM812.RPG subroutine WRTDTA lines 248-281 (not write-protected and school not
zero -> scope flag 'Y', work store = school, CHAIN WRKDLC, not found -> write; school
zero -> scope flag 'N') and SPM812CL.CLP lines 36-38 (the member is created and the file
overridden to it before the screen opens).

---

### BR-018: The Controller Submits the Report Job and Announces It

**Rule:** After the screen returns status 'OK', the controller: resolves the target job
queue from the system options table (question number 8228, via the shared program
MENU16, which returns the option's alpha value as the job queue name); converts the
amount to character; and submits the report program SPM813JQ as batch job named AP_RPT
on that queue, passing the three report flags, the scope flag, the work-file member
name, the amount, and the download flag. If a Run at Date was given, the job is
scheduled with that date and time; otherwise it runs immediately. After submission the
controller calls the shared message program MSGJOBQ with the message source 'AP_Rpt' to
announce the job to the user.

The contents of the reports and the internal behaviour of SPM813JQ are Unable to
determine from source code (SPM813JQ not staged). The meaning of options question 8228
is Unable to determine from source code (OPTIONS definition not staged).

Source: SPM812CL.CLP lines 51-73 (CHGVAR 8228, CALL MENU16, RUNQ = alpha value, amount
to character, scheduled or immediate SBMJOB CALL SPM813JQ ... JOB(AP_RPT) JOBQ, CALL
MSGJOBQ 'AP_Rpt'); staged MENU16.rpg (chain OPTIONS by question number, return the five
option fields).

---

### BR-019: Return (Cmd01) Cancels the Run and Cleans Up the Work File

**Rule:** Pressing Cmd01 (Return) at any point sets the status to 'KA' and ends the
screen program. The controller then deletes the temporary work-file member (ZAPMBR),
removes all file overrides, and ends without submitting anything.

Source: SPM812.RPG lines 69-72 (Cmd01 -> status 'KA', GOTO ENDPGM) and SPM812CL.CLP
lines 43-45, 75-77 (status 'KA' -> ZAPMBR on the WRKDLC member; then DLTOVR *ALL, ENDPGM).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Account Payable Listing] --> B[Controller: obtain a work-file member, add it to WRKDLC, override WRKDLC to it]
    B --> C[Screen opens: blank school with all-authorised hint, no report marked, no schedule]
    C --> D{User action}
    D -- Cmd01 Return --> Z1[Status KA: controller deletes the work-file member, removes overrides, ends, nothing submitted]
    D -- Cmd02 Multi School --> P1[SST632 picker: mark one or more authorised schools, selections written to the work-file member]
    P1 -- at least one marked --> P2[School field blanked and write-protected, label Multi-selected, scope multi-selected]
    P1 -- none marked --> P3[School field released, label Blank = all authorised schools, scope blank]
    P2 --> V
    P3 --> V
    V{School field valid}
    V -- multi mode, check skipped --> R
    V -- blank, accepted --> R
    V -- exists in School Master and user authorised --> R
    V -- not in School Master --> E1[Error: School selected does not exist, field highlighted] --> C
    V -- not authorised for school --> E2[Error: not authorised to access this school, field highlighted] --> C
    R{At least one report marked X}
    R -- no --> E3[Error: At least one report must be selected, report fields highlighted] --> C
    R -- yes --> D1{Download flag Y or N}
    D1 -- no --> E4[Error: enter Y or N for download, field highlighted] --> C
    D1 -- yes --> M{Download Y with no email in employee master}
    M -- yes --> W1[Warning shown: no email address, NOT blocking, continue]
    M -- no --> S
    W1 --> S
    S{Run at date and time both blank}
    S -- yes, immediate run --> A1
    S -- date blank, time given --> E5[Error: Invalid Run at Date, date highlighted] --> C
    S -- date given --> S1{Date a valid calendar date, in year range, not before today}
    S1 -- no --> E6[Error on run at date, date highlighted] --> C
    S1 -- yes --> T1{Time given}
    T1 -- no --> E7[Error: time can only be 0 if date is blank, time highlighted] --> C
    T1 -- yes --> T2{Time within range, components 00 to 59, not in the past if today}
    T2 -- no --> E8[Error: Invalid Run at Time, time highlighted] --> C
    T2 -- yes --> A1{Cmd07 Accept pressed}
    A1 -- Enter without accept --> C
    A1 -- yes --> A2[Single school written to work-file member if absent, status OK]
    A2 --> J{Controller: run at date given}
    J -- yes --> J1[SBMJOB SPM813JQ named AP_RPT to configured job queue with schedule date and time]
    J -- no --> J2[SBMJOB SPM813JQ named AP_RPT to configured job queue immediately]
    J1 --> J3[MSGJOBQ announces AP_Rpt, overrides removed]
    J2 --> J3
```

Narrative:

1. The user selects the module from the menu. SPM812CL obtains a new member name from
   the shared member utility, creates a member in the WRKDLC work file, and overrides
   WRKDLC to it. There is no program-level authentication gate in the staged controller.
2. SPM812 opens the "Account Payable Reports As At" screen with a blank school (hint:
   blank = all authorised schools), no reports marked, and no schedule.
3. The user sets the school scope (keyed school, Cmd02 multi-school, or blank), marks
   the reports, sets the amount filter, the email download flag, and optionally the run
   date/time. Every Enter runs the validation chain; any failure highlights the field and
   redisplays the screen.
4. Cmd07 (Accept) writes the single keyed school into the work-file member (when
   applicable) and returns status 'OK'. The controller resolves the job queue (options
   question 8228), submits SPM813JQ as batch job AP_RPT (scheduled or immediate), and
   announces it via MSGJOBQ. Cmd01 (Return) deletes the work-file member and ends.

---

## 6. Validation Rules

| ID | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | School (every Enter, unless multi mode) | Must exist in the School Master | "School selected does not exist." |
| V-002 | School (every Enter, unless multi mode) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Report flags (every Enter) | At least one of the three flags marked 'X' | "At least one report must be selected." |
| V-004 | Download flag (every Enter) | Must be 'Y' or 'N' | "Please enter 'Y'-Yes or 'N'-No for download data." |
| V-005 | Download flag = 'Y' | Email address in employee master (SGM670) | "You do not have email address in employee master." -- WARNING ONLY, not blocking |
| V-006 | Run at Date / Time | If time given, date must be given | "Invalid Run at Date entered." |
| V-007 | Run at Date | Must be a valid calendar date (IDATE) | "Invalid Run at Date entered." |
| V-008 | Run at Date | Must be within the allowed year range (DAT506) | Message supplied by DAT506 |
| V-009 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at Time | Must not be zero when a date is given | "Run at Time can only be 0 if the Run at Date is blank." |
| V-011 | Run at Time | Must be 00:00:00-23:59:59 with minute and second components 00-59 (as staged, see BR-016 anomaly) | "Invalid Run at Time entered." |
| V-012 | Run at Time | If date is today, must not be before the current system time | "Invalid Run at Time entered." |

---

## 7. Data Entities

### Selected-Schools Work File (WRKDLC)

**Purpose:** Multi-member work file holding the schools selected for the run. A member
is created per session by the controller (MBRGET/ADDMBR) and the file is overridden to
it. The multi-school picker (SST632) writes its marked schools there; a single keyed
school is written on Accept (WRTDTA) if not already present. On Cancel the member is
deleted (ZAPMBR); on Accept the member survives so the batch job can read it (the member
name is passed to SPM813JQ). Note the file's DDS name ("Delivery Charge Work File") and
charge fields are legacy from another purpose; only the store field is used here.
Staged at 01_SOURCE_FILE\_SUBPROGRAMS\WRKDLC.pf.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only here; used to validate the keyed
school and display its name. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

### User Profile Preferences (MENUPRF)

**Purpose:** Maps a user profile to an internal user number plus personal menu defaults.
Read-only here; used to resolve the internal user number for the SGM527 authority check.
Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name shown in the screen header and the footer
line. Read-only (single control record). Staged at
01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### System Options (OPTIONS) -- via MENU16

**Purpose:** Table of system questions. Question 8228 supplies the job queue name for
report jobs. Read-only via MENU16. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf; the
meaning of question 8228 is Unable to determine from source code.

### Authority and Reference Files Used by SGM527 / SST632 / SGM670

- **SCHUAL (User Access Level Control):** user number + store number -> access level.
  Read by SGM527 (staged in _SUBPROGRAMS\SCHUAL.pf). The F-spec in SPM812 is commented
  out (legacy residue).
- **MKTSLP (sales team/staff area assignment):** used by SGM527 when no direct SCHUAL
  row exists (chain-type area only, as currently active). Definition not staged:
  Unable to determine from source code.
- **TBLSTX (school business status):** school-active flag checked by SGM527 and by the
  SST632 picker listing. Definition not staged: Unable to determine from source code.
- **SYSEMP (employee master):** email address checked by SGM670. Definition not staged:
  Unable to determine from source code.
- **GLCNTL (company control):** first record supplies the company number used by SGM670.
  Staged at 01_SOURCE_FILE\_SUBPROGRAMS\GLCNTL.pf.
- **MBRROLL (member roll):** work-file member counter used by MBRGET. Definition not
  staged: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM812CL | Controller (work file setup, screen call, job submission) | This module |
| SPM812 | Main screen program | This module |
| SST632 | Multi-school picker (Cmd02); writes selections to WRKDLC | Available (staged in _SUBPROGRAMS\SST632.rpg) |
| SGM527 | School access authority check (keyed school) | Available (staged in _SUBPROGRAMS\SGM527.rpg) |
| SGM670 | Email-address check for Excel download (warning only) | Available (staged in _SUBPROGRAMS\SGM670.rpg) |
| DAT505 | Date conversion (DDMMYYYY to DDMMYY + century) | Available (staged in _SUBPROGRAMS\DAT505.rpg) |
| IDATE | Calendar date validation (JDA shared utility) | Available (staged in _SUBPROGRAMS\IDATE.rpg) |
| DAT506 | Date year-range validation (writes its own message) | Available (staged in _SUBPROGRAMS\DAT506.rpg) |
| DATCHG | Date format conversion (SYS to YMD) | Available (CTLSRC; staged as placeholder in _SUBPROGRAMS) |
| DATGET | Retrieve current system date | Available (CTLSRC; staged as placeholder in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| MBRGET | Obtain next available work-file member name | Available (staged in _SUBPROGRAMS\MBRGET.rpg per README) |
| ADDMBR | Add member to the WRKDLC work file | Available (staged in _SUBPROGRAMS\ADDMBR.clp per README) |
| ZAPMBR | Delete the work-file member on Cancel | Available (staged in _SUBPROGRAMS\ZAPMBR.clp per README) |
| MENU16 | Read system options question 8228 (job queue name) | Available (CTLSRC; staged in 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg) |
| MSGJOBQ | Announce the submitted job to the user | Available (CTLSRC; staged in _SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP) |
| SPM813JQ | The account payable report job itself (submitted in batch) | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| WRKDLC | Update (keyed; multi-member) | Selected schools; member created/overridden per session, deleted on Cancel |
| TBLSTR | Read | School validation and name |
| MENUPRF | Read | User profile to internal user number |
| MENUCTL | Read | Screen header/footer |
| OPTIONS | Read (via MENU16) | Job queue name for question 8228 |
| SCHUAL | Read (via SGM527) | Direct user-to-school access level |
| MKTSLP / TBLSTX | Read (via SGM527, SST632) | Area assignment and school-active status; definitions not staged |
| SYSEMP / GLCNTL | Read (via SGM670) | Employee email and company number |
| MBRROLL | Update (via MBRGET) | Member name counter |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in the staged controller (no SGM580 / GETUSR call); entry control is at the menu level (Unable to determine from source code) |
| Per-school authority | SGM527 checked for the keyed school (error 2); SST632 lists only authorised schools for multi-select; the report job is expected to filter to authorised schools when the scope is "all" (Unable to determine from source code, SPM813JQ not staged) |
| Internal user number | Resolved from MENUPRF at startup; 0 when the profile is unknown |
| Write authority | The screen program writes only to the WRKDLC work file (per-run member); the controller creates/deletes work-file members |
| Failure behaviour | No silent-exit auth gate exists; an unauthorised school entry is rejected on screen with an error message |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 60 characters
each).

| ID | Message Text | When Shown | Highlighted Field |
|---|---|---|---|
| ERR,1 | "School selected does not exist." | Keyed school not found in the School Master | School (indicator 21) |
| ERR,2 | "You are not authorised to access this school." | SGM527 rejects the keyed school | School (indicator 21) |
| ERR,3 | "At least one report must be selected." | None of the three report flags marked 'X' | Report 1, Report 2, Detail Report (27, 28, 25) |
| ERR,5 | "Invalid Run at Date entered." | Date blank while time given; or IDATE rejects the date | Run at Date (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at date earlier than the system date | Run at Date (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Time zero while a date is given | Run at Time (32) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range, bad components, or earlier than now when date is today | Run at Time (32) |
| ERR,9 | "Please enter 'Y'-Yes or 'N'-No for download data." | Download flag neither 'Y' nor 'N' | Download flag (29) |
| ERR,10 | "You do not have email address in employee master." | SGM670 finds no email and download flag is 'Y' | Download flag area (none set -- warning only) |

> **Note:** ERR,4 ("Please use 'X' only") is declared in the array but never assigned in
> the staged source of this program. The DAT506 year-range message is written by DAT506
> itself into the error line, not from this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report program not staged | SPM813JQ (the actual AP report job) is not in staging. What the three reports contain, how the amount filter and the "all schools" scope are applied, and what the Excel email delivery does when no email exists cannot be documented. | BR-011, BR-018, BR-010 |
| No program-level auth gate | SPM812CL performs no SGM580/GETUSR check, unlike the rest of this module family. If the menu-level control is weaker than for other modules, this module may be exposed. Verify the menu option's authorisation on the live system. | BR-001 |
| Email check is a warning, not a block | Selecting 'Y' for the Excel download with no email address shows a message but the selection is still accepted and the job is still submitted with 'Y'. The user may expect the download to be blocked. | BR-010 |
| Run-at-time decomposition anomaly | As staged, the minute/second component checks use the whole time value for the seconds test, so only times 00:00:01 to 00:00:59 can pass with a date. The intended rule (any HH:MM:SS with 00-59 components) differs. Shared template quirk across this program family. Verify live behaviour. | BR-016 |
| Work file repurposed | WRKDLC is named "Delivery Charge Work File" and carries charge fields from another purpose; only the store field is used here. Confusing for maintainers. | BR-017 |
| Options question 8228 undocumented | The job queue used for AP report jobs comes from system options question 8228 via MENU16; the question's description text is not staged. | BR-018 |
| Legacy residue | Commented-out SCHUAL F-spec, commented-out multi-school WRTDTA loop (replaced by the single-school write), unused (INUSR#, STRNUM) key list, declared-but-unused error message ERR,4, and the DDS screen text "Event performance reporting selection screen" (copy-paste residue) all remain in the staged source. | -- |

---

## 12. Considerations for Modernisation

1. **Add the standard entry gate.** Bring SPM812CL in line with the module family by
   adding the school-user authentication call (or document and accept the menu-level
   control).

2. **Make the email check blocking (or make it clearly informational).** Decide whether
   "download = Y with no email" should block the Accept or merely inform; the current
   behaviour is in between.

3. **Fix the time decomposition.** Replace the minute/second extraction with proper
   modulo arithmetic (or native time handling) so scheduled times other than
   00:00:01-00:00:59 work as intended.

4. **Recover or rebuild SPM813JQ.** The report job must be located or rewritten before
   any migration can guarantee identical reporting.

5. **Replace shared date utilities with built-in date handling.** DATGET, DATCHG, DATE10,
   DAT505, DAT506, DAT507, and IDATE can be replaced by native IBM i RPG IV date/time
   types.

6. **Clean up the legacy residue.** Remove the commented-out SCHUAL F-spec, the old
   multi-school WRTDTA loop, the unused key list, the unused error message, and the
   copy-pasted DDS screen text; rename or re-document the WRKDLC repurposing.

7. **Document options question 8228.** The job queue selection is invisible on the
   screen; a configuration reference for question 8228 would help operations.

---

*End of SPM812 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF*
*Business rules traced to local staged source: SPM812.RPG, SPM812CL.CLP, SPM812FM.DSPF, plus staged references TBLSTR.pf, MENUPRF.pf, MENUCTL.pf, WRKDLC.pf, OPTIONS.pf, SCHUAL.pf, GLCNTL.pf, SGM527.rpg, SGM670.rpg, SST632.rpg, DAT505.rpg, DAT506.rpg, MENU16.rpg, MBRGET.rpg, ADDMBR.clp, ZAPMBR.clp, MSGJOBQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 9. User Stories

The following is the full User Stories document (identical to
`SPM812-User-Stories.md`).

---
# Account Payable Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Account Payable
Listing module (SPM812CL/SPM812) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Account Payable Listing |
| Primary Program | SPM812 |
| Controller | SPM812CL |
| Menu | Music School Administration -- Account Payable (option number not confirmed from source) |
| Business Area | Music School Administration -- Account Payable |
| Primary Users | Account payable / finance administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM812CL.CLP, SPM812.RPG, SPM812FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (no program-level auth gate) |
| Epic 2: Choosing the Scope and Criteria | US-002, US-003 | School scope, reports, amount filter, email download |
| Epic 3: Scheduling and Accepting | US-004, US-005 | Optional run date/time, Accept, Cancel |
| Epic 4: Job Submission | US-006 | Controller submission of the AP report batch job |

---

## How to Access This Module

This module is accessed from the Account Payable area of the Music School Administration
menu.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Account Payable | (option number not confirmed from source) | SPM812CL |

---

## Epic 1: Access

---

### US-001 | Open the Account Payable Report Selection Screen

**As a** account payable administration user,
**I want to** open the "Account Payable Reports As At" screen and have a temporary
selection area prepared for my run,
**so that** I can schedule an account payable report run.

**Priority:** P0 -- Must Have | **Confidence:** Medium (no program-level auth gate in
the staged controller; menu-level control not confirmed from source)

#### Acceptance Criteria

- Given I open the module, then the screen shows the title "Account Payable Reports As
  At", the system date at the top right, a blank School field with the hint "(Blank =
  all authorised schools)", the three report flags unmarked, the amount field, the
  download Y/N field, and blank Run at Date / Run at Time fields.
- Given I open the module, then a private work-file member is created and used as the
  scratch area for my selected schools; nothing permanent is written while I am on the
  screen.
- Given the staged controller performs no school-user authentication of its own, then
  entry control relies on the menu level (Unable to determine from source code); the
  system should verify on the live system that the menu option is properly protected.
- Given I am signed in with a user profile that is registered in the user preferences,
  then my internal user number is used for the school access checks that follow; if it
  is not registered, the internal user number is 0.

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

**Screen:** Account Payable Reports As At (SCRN1, 24 rows by 80 columns). Header shows
the program tag 'SPM812', the centred system name, the current date (yellow) and time,
and the screen title. (The DDS screen text "Event performance reporting selection
screen" is copy-paste residue and is not displayed anywhere on the layout.)

---

## Epic 2: Choosing the Scope and Criteria

---

### US-002 | Choose the School Scope for the Run

**As a** account payable administration user,
**I want to** limit the report run to one school I am authorised for, to several schools
via the multi-school picker, or to all my authorised schools by leaving the field blank,
**so that** the report covers exactly the schools I intend.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a school number that exists, then the school's name is displayed next to
  the field and my access authority for that school is checked; if I am not authorised,
  "You are not authorised to access this school." is shown and the field is highlighted.
- Given I key a school number that does not exist, then "School selected does not
  exist." is shown and the field is highlighted.
- Given I leave the school field blank, then the scope is "all authorised schools" and
  the hint "(Blank = all authorised schools)" is shown.
- Given I press Cmd02 (Multi School), then the multi-school picker (SST632) opens
  listing only the schools I am authorised for; I mark the schools I want with 'X' and
  Accept.
- Given the multi-school picker returns with at least one school marked, then the School
  field is blanked, shows "Multi-selected", becomes write-protected for the rest of the
  session, and the marked schools are recorded in my private work-file member.
- Given the multi-school picker returns with nothing marked, then the School field is
  released, shows "(Blank = all authorised schools)", and the scope is "all authorised".
- Given the School field is write-protected (multi mode), then the single-school
  existence/authority checks are skipped.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007

#### User Interface

School field at row 6, column 23 (3-digit number, blank-allowed) with the resolved name
at row 6, column 28 (40 chars). The '(X)' marker is shown at row 8, column 28. Command
labels: 'Cmd 02 = Multi School' at row 23, column 26.

---

### US-003 | Select the Reports and the Additional Criteria

**As a** account payable administration user,
**I want to** choose which of the three account payable reports to run, set a minimum
record amount, and choose whether the data is emailed to me in Excel format,
**so that** the run produces exactly what I need.

**Priority:** P0 -- Must Have | **Confidence:** High (criteria collection); Medium
(how the report job applies them -- SPM813JQ not staged)

#### Acceptance Criteria

- Given I mark at least one of the three report flags with 'X'
  (1. Details by School,Base, Course - Unit; 2. Summary By School, Item Month; 3. Detail
  by Student with Contact - Information), then the selection is accepted; given I mark
  none, then "At least one report must be selected." is shown and all three fields are
  highlighted.
- Given I enter a minimum amount in "Print Records With Amount >=", then only records at
  or above that amount are expected in the reports; given I leave it 0 or blank, then
  all records are included ("0 for all records").
- Given I enter 'Y' or 'N' in the "To receive data in EXCEL format by- email Y/N ?"
  field, then the choice is accepted; given I enter anything else, then "Please enter
  'Y'-Yes or 'N'-No for download data." is shown and the field is highlighted.
- Given I choose 'Y' for the email download but my user has no email address in the
  employee master, then "You do not have email address in employee master." is shown --
  but note this is a WARNING: the selection is still accepted and the job is still
  submitted with 'Y' (the staged source does not block).
- Given I press Accept, then the three report flags, the amount, and the download flag
  are passed to the report job unchanged.

**Business Rules Covered:** BR-008, BR-009, BR-010, BR-011

#### User Interface

Report flags at rows 9, 10, 11 (column 29, one character each) with the labels at
column 32; "Report(s) Include" at row 8, column 10. Additional criteria: label at row
13, amount field at row 14, column 40 (two decimals) with "( 0 for all records )" at
row 14, column 50; download field at row 16, column 58 with the two-line label at row
16, column 10.

---

## Epic 3: Scheduling and Accepting

---

### US-004 | Optionally Schedule the Report Run for a Later Date and Time

**As a** account payable administration user,
**I want to** give a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS), or leave both
blank to run now,
**so that** the report is produced at a time that suits me.

**Priority:** P1 -- Should Have | **Confidence:** Medium (time-component validation has
a known anomaly -- see US-005 note and Known Gaps)

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then no schedule validation runs
  and the job is submitted immediately on Accept.
- Given I give a time but no date, then "Invalid Run at Date entered." is shown and the
  date field is highlighted.
- Given I give a date that is not a real calendar date, then "Invalid Run at Date
  entered." is shown and the date field is highlighted.
- Given I give a date outside the allowed year range, then the message supplied by the
  shared year-range program is shown and the date field is highlighted.
- Given I give a date earlier than today, then "Run at Date cannot be before Current
  Date." is shown and the date field is highlighted; today and future dates are accepted.
- Given I give a date but leave the time zero, then "Run at Time can only be 0 if the
  Run at Date is blank." is shown and the time field is highlighted.
- Given I give a time after 23:59:59, then "Invalid Run at Time entered." is shown and
  the time field is highlighted.
- Given the date is today and the time is earlier than the current system time, then
  "Invalid Run at Time entered." is shown and the time field is highlighted.
- Given the time-component check (minute and second within 00-59): as staged, the whole
  time value is compared against 59 for the "seconds" component, so only times
  00:00:01 to 00:00:59 pass; the intended behaviour (any HH:MM:SS with valid components)
  differs -- verify against the live system.

**Business Rules Covered:** BR-012, BR-013, BR-014, BR-015, BR-016

#### User Interface

"Run at Date.......:" label at row 18, column 10, field at row 18, column 30
(DD/MM/YYYY edit) with the format hint at row 18, column 42; "Run at Time.......:" label
at row 19, column 10, field at row 19, column 30 (HH:MM:SS edit) with the hint at row
19, column 42.

---

### US-005 | Accept the Selection or Cancel the Run

**As a** account payable administration user,
**I want to** Accept my selection to start the report run, or Return to discard it,
**so that** I control whether and when the job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd07 (Accept Selections), then: in
  single-school mode with a school keyed, that school is written into my private
  work-file member (if not already there); the module returns status 'OK' and closes.
- Given I press Cmd07 with any validation failing, then the screen redisplays the
  relevant error (Accept is processed only after the validation chain passes).
- Given I press Cmd01 (Return) at any time, then the module returns status 'KA' and
  closes without recording anything.
- Given the module returned 'KA', then my private work-file member is deleted, all file
  overrides are removed, and no job is submitted.

**Business Rules Covered:** BR-017, BR-019

#### User Interface

Command labels at row 23: 'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Selections' at
column 54. The error line (red) is at row 21.

---

## Epic 4: Job Submission

---

### US-006 | Have the Report Job Submitted and Announced Automatically

**As a** account payable administration user,
**I want to** the accepted selection to be turned into a batch job automatically,
**so that** I do not need any further steps and I am informed the job has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program SPM813JQ is not
staged; report contents and Excel email delivery cannot be documented)

#### Acceptance Criteria

- Given the module returned 'OK', then the controller resolves the target job queue from
  the system options table (question 8228 via the shared options program) and submits
  the report program SPM813JQ as batch job named AP_RPT on that queue, passing the
  report flags, the scope flag, my work-file member name, the amount, and the download
  flag.
- Given I gave a Run at Date, then the job is scheduled for that date and time; given I
  did not, then the job is submitted to run immediately.
- Given the job is submitted, then the controller announces it with the shared message
  program (message source 'AP_Rpt') and removes all file overrides.
- Given the job runs, then it reads my private work-file member to determine the school
  scope (specific schools when recorded; otherwise all authorised schools); the
  member is NOT deleted on the Accept path -- it is retained for the job.
- Given the report contents, the application of the amount filter, the "all authorised
  schools" resolution, and the Excel email delivery: Unable to determine from source
  code (SPM813JQ not staged).

**Business Rules Covered:** BR-018, BR-019, BR-011, BR-010

#### User Interface

None -- the submission happens after the screen closes; the user returns to the menu and
sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SPM813JQ is not in staging; report contents, amount-filter behaviour, all-schools resolution, and Excel email delivery cannot be documented. | US-003, US-006 |
| No program-level auth gate | The staged controller performs no school-user authentication, unlike the rest of the module family; menu-level control must be verified live. | US-001 |
| Email check is not blocking | Choosing 'Y' with no email address shows a warning but the run still proceeds with 'Y'. | US-003 |
| Run-at-time anomaly | As staged, scheduled times only 00:00:01 to 00:00:59 pass the component check; the intended HH:MM:SS behaviour differs. Shared template quirk. | US-004 |
| Work file repurposed | The scratch file is the multi-purpose WRKDLC ("Delivery Charge Work File"); only the store field is used here. | US-005, US-006 |
| Options question 8228 undocumented | The job queue for AP report jobs comes from system options question 8228; its description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Add the standard entry gate** (or document the accepted menu-level control).
2. **Make the email-download check explicitly blocking or informational.**
3. **Fix the time-component validation** (proper modulo; or native time handling).
4. **Recover or rebuild SPM813JQ** before any migration.
5. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505, DAT506,
   DAT507, IDATE) with native IBM i date/time handling.
6. **Clean up the legacy residue** (commented-out files/loops, unused error message,
   copy-pasted DDS text) and re-document the WRKDLC repurposing.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF*

---

## 9A. Embedded ERD (Business View)

The following is the full ERD document (identical to `SPM812-ERD.md`).

---
# Account Payable Reports As At -- ERD

**Module:** S648 -- Account Payable Listing
**Primary Program:** SPM812CL / SPM812

---

## 1. Entity Relationship Diagram

> Placeholder diagram only -- no image is rendered in this markdown build.

```mermaid
erDiagram
    SCHOOL ||--o| SELECTION_WORK_FILE : "selected into on accept"
    SCHOOL ||--o{ SCHOOL_AUTHORIZATION : "grants user access"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_AUTHORIZATION : "checked for user"
    SCHOOL ||--|| SCHOOL_STATUS : "carries active status"
    SCHOOL ||--o{ SALES_STAFF_AREA : "assigned in sales area"
    USER_PROFILE_PREFERENCE ||--o| EMPLOYEE : "resolves staff record"
    COMPANY ||--o{ EMPLOYEE : "employs"

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
    }

    USER_PROFILE_PREFERENCE {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    SCREEN_CONTROL {
        numeric CONTROL_KEY PK
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    SCHOOL_AUTHORIZATION {
        numeric INTERNAL_USER_NO PK
        numeric SCHOOL_NUMBER PK
        string ACCESS_LEVEL
    }

    SALES_STAFF_AREA {
        string USER_REFERENCE PK
        numeric SCHOOL_NUMBER FK
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NUMBER PK
        string ACTIVE_FLAG
    }

    SELECTION_WORK_FILE {
        numeric SCHOOL_NUMBER PK
    }

    EMPLOYEE {
        numeric STAFF_NO PK
        string EMAIL_ADDRESS
    }

    COMPANY {
        numeric COMPANY_NO PK
    }

    MEMBER_ROLL {
        string MEMBER_NAME PK
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in S648 |
|---|---|---|
| SCHOOL | TBLSTR | Keyed by school number. Chained when a single school number is entered to confirm existence and to display the school name. Staged in _SUBPROGRAMS. |
| USER_PROFILE_PREFERENCE | MENUPRF | Chained by user ID at start-up. Supplies the user's internal user number passed to the school authority check; the internal user number is 0 when the user has no record. Staged in _SUBPROGRAMS. |
| SCHOOL_AUTHORIZATION | SCHUAL | Direct user-to-school access level, read by the shared authority program SGM527. In SPM812 itself the F-spec and the chain are commented-out legacy residue. Staged in _SUBPROGRAMS. |
| SALES_STAFF_AREA | MKTSLP | Sales team / staff area assignment used by SGM527 when no direct SCHUAL row exists. Definition not staged: Unable to determine from source code. |
| SCHOOL_STATUS | TBLSTX | School-active flag checked by SGM527 and by the multi-school picker (SST632). Definition not staged: Unable to determine from source code. |
| SELECTION_WORK_FILE | WRKDLC | Temporary member created by the controller before the screen opens. The multi-school picker and the Accept path write selected school numbers here; the member name is passed to the batch report job and the member is deleted on cancel. Legacy file (DDS named "Delivery Charge Work File"); only the store field is used by this module. Staged in _SUBPROGRAMS. |
| SCREEN_CONTROL | MENUCTL | Chained at start-up for the screen header and footer texts (single control record). Staged in _SUBPROGRAMS. |
| SYSTEM_OPTION | OPTIONS | System options table read via MENU16; option 8228 supplies the job queue name for the batch submission. The meaning of option 8228 is Unable to determine from source code. |
| EMPLOYEE | SYSEMP | Employee master; e-mail address checked by SGM670 for the Excel download flag. Definition not staged: Unable to determine from source code. |
| COMPANY | GLCNTL | Company control; the first record supplies the company number used by SGM670. Staged in _SUBPROGRAMS. |
| MEMBER_ROLL | MBRROLL | Work-file member counter used by MBRGET to build the next member name. Definition not staged: Unable to determine from source code. |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| SCHOOL -- SELECTION_WORK_FILE | One-to-zero-or-one | At most one school (the single-school case) is recorded in the temporary work-file member on Accept; multi-school selections are written by the picker into the same member |
| USER_PROFILE_PREFERENCE -- SCHOOL_AUTHORIZATION | One-to-many | Each registered user's internal user number may appear on several school authorisation rows; the check is performed by SGM527 |
| SCHOOL -- SCHOOL_AUTHORIZATION | One-to-many | A school may grant access to several user numbers |
| SCHOOL -- SCHOOL_STATUS | One-to-one | Each school carries an active-status flag |
| SCHOOL -- SALES_STAFF_AREA | One-to-many | A school may appear in several staff area assignments used as the fallback authority path |
| USER_PROFILE_PREFERENCE -- EMPLOYEE | One-to-zero-or-one | The user's staff reference resolves to an employee record for the e-mail check (SGM670) |
| COMPANY -- EMPLOYEE | One-to-many | The company control record scopes the employee master lookup |

---

## 4. Database Design Findings

1. **Only the work file is written.** No master file is updated by this
   module; the sole writes are school rows into the temporary WRKDLC
   member (by the multi-school picker or the Accept path).
2. **WRKDLC is a repurposed file.** Its DDS is named "Delivery Charge
   Work File" and carries charge fields from another purpose; only the
   store field is used here.
3. **Temporary member lifecycle is in the CLP.** The member name comes
   from MBRGET (via the MBRROLL counter), the member is added
   (ADDMBR), the file is overridden to it (OVRDBF), and it is deleted
   on cancel (ZAPMBR). If the job is submitted, the member remains for
   the report job to consume.
4. **SCHUAL appears only in disabled code inside SPM812 and actively
   inside SGM527.** The direct authority row is checked first by
   SGM527; the fallback path uses SALES_STAFF_AREA and SCHOOL_STATUS.
5. **MKTSLP, TBLSTX, SYSEMP and MBRROLL are not staged.** Their record
   layouts cannot be determined from source code available in this
   module.
6. **Job queue target is external configuration.** The value of system
   option 8228 (read via MENU16) determines the batch job queue; it is
   maintained outside this module's source.
7. **No foreign-key enforcement anywhere.** All cross-file consistency
   (school exists, user authorised for school, e-mail present) is
   enforced in application code.


## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School (WTRNUM, every Enter unless multi mode) | Blank accepted (all authorised schools); otherwise must be found by CHAIN on TBLSTR | ERR,1 "School selected does not exist." + highlight 21 |
| V2 | School authority (SGM527) | A keyed school must be one the user is authorised for | ERR,2 "You are not authorised to access this school." + highlight 21 |
| V3 | Report flags (WREP1, WREP2, DETR) | At least one must be 'X' | ERR,3 "At least one report must be selected." + highlights 27, 28, 25 |
| V4 | Download flag (WDWNLD) | Must be 'Y' or 'N' | ERR,9 "Please enter 'Y'-Yes or 'N'-No for download data." + highlight 29 |
| V5 | Download flag = 'Y' | E-mail address in the employee master (SGM670) | ERR,10 "You do not have email address in employee master." -- warning only, no highlight, NOT blocking |
| V6 | Run at Date / Time | If a time is given, a date must be given | ERR,5 "Invalid Run at Date entered." + highlight 31 |
| V7 | Run at Date (WWRUND) | Must be a valid calendar date (IDATE) | ERR,5 "Invalid Run at Date entered." + highlight 31 |
| V8 | Run at Date | Must be within the allowed year range (DAT506) | Message supplied by DAT506 + highlight 31 |
| V9 | Run at Date | Must not be before the current date | ERR,6 "Run at Date cannot be before Current Date." + highlight 31 |
| V10 | Run at Time (WRUNTM) | Must not be zero when a date is given | ERR,7 "Run at Time can only be 0 if the Run at Date is blank." + highlight 32 |
| V11 | Run at Time | Must be within 000000-235959 with minute and second components 00-59 (see anomaly, 23.2) | ERR,8 "Invalid Run at Time entered." + highlight 32 |
| V12 | Run at Time | If the date is today, must not be before the current system time | ERR,8 "Invalid Run at Time entered." + highlight 32 |

## 11. Business Objects

| Object | Kind | Notes |
|---|---|---|
| Selection record | Screen record (SCRN1) | All selection fields: school number/name, three report flags, minimum amount, download flag, run-at date/time |
| Run parameters | Entry PLIST (9 parameters) | The contract between SPM812 and SPM812CL: report flags, scope flag, 6-digit run-at date/time, status, amount, download flag |
| School record | TBLSTR row | Keyed-school existence and name; source of the SST632 picker listing |
| Selected-schools record | WRKDLC row (per-run member) | One row per selected school (store plus zero department); written by SST632 or by WRTDTA |
| User profile record | MENUPRF row | Profile to internal user number (0 when the profile is not registered) |
| System control record | MENUCTL row | Screen header and footer |
| Options record | OPTIONS row 8228 (via MENU16) | Job queue name for the report job |
| Error line | Screen field (SCRN1) | 60-character red line at row 21 |

## 12. Database Analysis

### 12.1 ERD Diagram

See Section 9A (embedded ERD, identical to `SPM812-ERD.md`).

### 12.2 Files Read

| File | Access path | Accesses | Purpose |
|---|---|---|---|
| MENUCTL | IF E DISK | OPEN, CHAIN key 1, CLOSE (lines 54-56) | Screen header and footer |
| MENUPRF | IF E K DISK | CHAIN by USERID (line 58; 97 not found) | Internal user number for authority (0 when not found) |
| TBLSTR | IF E K DISK | CHAIN by store number (line 296) | Keyed-school existence and name |
| OPTIONS | via MENU16 | CHAIN by question number (8228) | Report job queue name |
| SCHUAL | via SGM527 | CHAIN by user number + store number | Direct per-school access row |
| MKTSLP | via SGM527 | SETLL/READ by user number | Fallback: chain-type staff area assignment |
| TBLSTX | via SGM527 and SST632 | CHAIN by store number | School-active flag |
| SYSEMP | via SGM670 | CHAIN by company + staff number | E-mail address for the download check |
| GLCNTL | via SGM670 | READ first record | Company number |
| MBRROLL | via MBRGET | CHAIN plus write/update | Next work-file member name |

### 12.3 Files Written

| File | Access path | Purpose |
|---|---|---|
| WRKDLC | UF E K DISK: CHAIN (99) line 254, WRITE line 256 | Selected schools in the per-run member |
| MBRROLL | via MBRGET (transitive) | Member counter update |

No master file is ever updated by this module; the only direct writes are school
rows into the temporary WRKDLC member (by the multi-school picker or the Accept
path).

## 13. Data Flow

1. SCREEN SDS -> USERID -> CHAIN MENUPRF -> INUSR# (or 0 when not registered).
2. MENUCTL key 1 -> CTLCTR/CTLSCR -> screen header and footer.
3. DATGET -> QDATE (system date); DATCHG -> XCENT/XDATE (century + year-month-day);
   DATE10 -> SCDATE (display date with century); DAT507 -> SYSDAT (YYYYMMDD).
4. User entry on SCRN1 -> WTRNUM, WREP1/WREP2/DETR, RECAMT, WDWNLD, WWRUND,
   WRUNTM.
5. WTRNUM -> CHAIN TBLSTR -> STRNAM (name echo); (INUSR#, WTRNUM) -> SGM527 ->
   OUTCDA (authority result).
6. WDWNLD='Y' -> SGM670 (GLCNTL, MENUPRF, SYSEMP) -> QDWNYN (warning only).
7. WWRUND -> DAT505 -> WRUNDT (6-digit) + WRUNCN (century); -> IDATE (calendar);
   -> DAT506 (year range); -> DATCHG -> SCHCEN/SCHDAT (comparison values).
8. Cmd07: WTRNUM -> WSTORE -> CHAIN/WRITE WRKDLC (per-run member).
9. PLIST -> SPM812CL -> (MENU16/OPTIONS -> &RUNQ; parameters) -> SBMJOB
   SPM813JQ (job AP_RPT, immediate or scheduled); the job reads the WRKDLC
   member (out of scope).
10. MSGJOBQ 'AP_Rpt' -> job-submission announcement to the user.

No printer output is produced by this module (the reports are produced by the
batch job).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (24 x 80)

| Item | Position | Attributes |
|---|---|---|
| 'SPM812' label | 1/3 | constant, white |
| CTLCTR (system name) | 1/20 | REFFLD CTLCTR (MENUCTL), centred |
| 'Date:' / SCDATE | 1/65-1/71 | yellow, 8Y 0, edit '  /  /    ' (YYYY/MM/DD) |
| 'Time:' / TIME | 2/65-2/71 | system time |
| TITLE (screen title) | 2/20 | "Account Payable Reports As At" |
| 'School.....:' | 6/10 | constant |
| WTRNUM (school) | 6/23 | 3Y 0 input, blank allowed, edit Z; reverse + protected on 21; not-display + write-protected on 22 |
| WTRNAM (school name) | 6/28 | 40A output; underlined on 22 |
| '(X)' | 8/28 | constant |
| 'Report(s) Include' | 8/10 | constant |
| '1. Details by School,Base, Course - Unit' / WREP1 | 9/32, 9/29 | label constant; flag 1A input; reverse on 27 |
| '2. Summary By School, Item Month' / WREP2 | 10/32, 10/29 | flag 1A input; reverse on 28 |
| '3. Detail by Student with Contact - Information' / DETR | 11/32, 11/29 | flag 1A input; reverse on 25 |
| 'Additional Criteria for the above - reports:' | 13/10 | constant |
| 'Print Records With Amount >=' / RECAMT / '( 0 for all records )' | 14/10, 14/40, 14/50 | RECAMT 7Y 2 input |
| 'To receive data in EXCEL format by- email Y/N ?' / WDWNLD | 16/10, 16/58 | 1A input; reverse on 29 |
| 'Run at Date.......:' / WWRUND / '(DD/MM/YYYY)' | 18/10, 18/30, 18/42 | 8Y 0 input, blank allowed, edit '  /  /    '; reverse on 31 |
| 'Run at Time.......:' / WRUNTM / '(HH:MM:SS)' | 19/10, 19/30, 19/42 | 6Y 0 input, edit '  :  :  '; reverse on 32 |
| ERROR | 21/10 | 60A output, red |
| CTLSCR (screen name) | 22/2 | REFFLD CTLSCR (MENUCTL) |
| 'Cmd 01 = Return' | 23/2 | constant |
| 'Cmd 02 = Multi School' | 23/26 | constant |
| 'Cmd 07 = Accept Selections' | 23/54 | constant |

### 14.2 Indicator Map

| Indicator | Set by | Effect |
|---|---|---|
| 21 | ERR,1 / ERR,2 paths | WTRNUM reverse + protected |
| 22 | Cmd02 with a selection (line 84) | WTRNUM + WTRNAM write-protected; CHKSTR and the WRTDTA single-school write skipped |
| 23 | SETOF 21 23 (line 66) | Legacy: no field maps to it in the staged DDS |
| 25 / 27 / 28 | ERR,3 path (line 100) | DETR / WREP1 / WREP2 reverse |
| 29 | ERR,9 path (line 108) | WDWNLD reverse |
| 31 | ERR,5 / ERR,6 / DAT506 paths | WWRUND reverse |
| 32 | ERR,7 / ERR,8 paths | WRUNTM reverse |
| 97 | CHAIN MENUPRF not found (line 58) | INUSR# = 0 |
| 99 | CHAIN TBLSTR / WRKDLC not found (lines 296, 254) | ERR,1 / WRKDLC row written |

### 14.3 Command Keys

| Key | DDS | RPG handling |
|---|---|---|
| Cmd01 Return | CF01 | *INKA -> status 'KA' |
| Cmd02 Multi School | CF02 | *INKB -> CALL SST632 |
| Enter | -- | NKG -> validation chain, redisplay |
| Cmd07 Accept Selections | CF07 | KG -> EXSR WRTDTA, status 'OK' |

## 15. Reports

The module itself produces no reports and uses no printer file (the display file
carries the PRINT capability keyword, but no print is performed). The accepted
selections are handed to batch job AP_RPT (program SPM813JQ, source not
staged), which produces up to three report variants:

| Report | Selection flag | Produced by | Job name |
|---|---|---|---|
| 1. Details by School,Base, Course - Unit | WREP1 | SPM813JQ (not staged) | AP_RPT |
| 2. Summary By School, Item Month | WREP2 | SPM813JQ (not staged) | AP_RPT |
| 3. Detail by Student with Contact - Information | DETR | SPM813JQ (not staged) | AP_RPT |

An optional Excel-format download by e-mail (WDWNLD='Y') is expected to be
performed by the job; its mechanism is Unable to determine from source code. The
report layouts and the application of the amount filter (RECAMT) are likewise
Unable to determine from source code (SPM813JQ not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called at | Parameters | Purpose | Availability |
|---|---|---|---|---|
| MBRGET | SPM812CL line 36 | PARM(&MBR1), 8-char member name returned | Next work-file member name | Available (staged _SUBPROGRAMS\MBRGET.rpg per README) |
| ADDMBR | SPM812CL line 37 | PARM('WRKDLC' &MBR1) | Create the work-file member | Available (staged _SUBPROGRAMS\ADDMBR.clp per README) |
| SPM812 | SPM812CL lines 40-41 | 9 parameters (see Appendix D.1) | Selection screen | This module (SCSRC) |
| ZAPMBR | SPM812CL line 75 | PARM('WRKDLC  ' &MBR1) | Delete the member on cancel | Available (staged _SUBPROGRAMS\ZAPMBR.clp per README) |
| MENU16 | SPM812CL lines 52-53 | PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) | Options question 8228 -> job queue name | Available (CTLSRC; staged 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg) |
| SPM813JQ | SPM812CL lines 61-64 and 69-71 (SBMJOB) | 7 parameters (see Appendix D.1) | The AP report job (batch) | Not found |
| MSGJOBQ | SPM812CL lines 65 and 72 | PARM 'AP_Rpt' | Announce the submitted job | Available (CTLSRC; staged _SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP) |
| SST632 | SPM812 line 78 (Cmd02) | PARM *BLANK, PARM MTRNUM (1, returned) | Multi-school picker; writes selections to WRKDLC | Available (staged _SUBPROGRAMS\SST632.rpg) |
| SGM527 | SPM812 lines 306-309 | PARM INUSR# (50), PARM WTRNUM (30), PARM OUTCDA (1, returned) | School access authority | Available (staged _SUBPROGRAMS\SGM527.rpg) |
| SGM670 | SPM812 lines 115-116 | PARM QDWNYN (1, returned) | E-mail-address check | Available (staged _SUBPROGRAMS\SGM670.rpg) |
| DAT505 | SPM812 lines 141-144 | PARM 0 (WRUNCN, 1, out), PARM 0 (WRUNDT, 60, out), PARM WWRUND (80) | DDMMYYYY to 6-digit date plus century | Available (staged _SUBPROGRAMS\DAT505.rpg) |
| IDATE | SPM812 lines 146-149 | PARM WRUNDT, PARM *BLANK (ERRYN, 1, out), PARM 'SYS' (3) | Calendar-date validation | Available (staged _SUBPROGRAMS\IDATE.rpg) |
| DAT506 | SPM812 lines 159-162 | PARM WWRUND, PARM *BLANK (XERROR, 1, out), PARM *BLANK (ERRMSG, 34, out) | Year-range check (writes its own message) | Available (staged _SUBPROGRAMS\DAT506.rpg) |
| DATCHG | SPM812 lines 171-176 and 342-347 | PARM date (60), 'SYS' (3), 'YMD' (3), PARM 0 (60, out), PARM 0 (10, out) | Date format conversion (SYS to YMD) | Available (CTLSRC; staged as placeholder in _SUBPROGRAMS) |
| DATGET | SPM812 lines 336-337 | PARM 0 (QDATE, 60, out) | Current system date | Available (CTLSRC; staged as placeholder in _SUBPROGRAMS) |
| DATE10 | SPM812 lines 349-350 | PARM SCDATE (80, out) | Current date with century | Available (CTLSRC) |
| DAT507 | SPM812 lines 353-357 | PARM SCDATE (80), 'DMY' (3), 'YMD' (3), PARM SYSDAT (80, out) | Date format conversion (DMY to YMD) | Available (CTLSRC) |

No CALLOUTs.

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SPM812FMC | SCRN1 | 24x80, CHGINPDFT(CS), MSGLOC(24), PRINT capability (unused), CF01/CF02/CF07, KEEP, BLINK |
| SST632 picker display file | (not staged) | The multi-school picker has its own display file; the definition is not staged for this module |

## 17. Error Handling

- **ERR message block** (lines 366-376, 10 messages of 60 characters): ERR,1 to
  ERR,10. ERR,4 ("Please use 'X' only") is declared but never assigned in the
  active code. ERR,5 is used for two distinct failures (date blank while a time
  is given; invalid calendar date).
- **DSC message block** (lines 362-365): DSC,1 "(Blank = all)" (declared but not
  assigned in the active code), DSC,2 "(Blank = all authorised schools)"
  (blank-school hint), DSC,3 "Multi-selected" (multi-mode hint).
- **Warning (non-blocking):** the SGM670 e-mail check sets ERR,10 without GOTO
  START (lines 113-121); the error line is cleared first so the message does
  not stack on a previous one.
- **DAT506 message:** on year-range failure, DAT506's own message text (34
  characters) is moved into the error line (line 164), not a message from the
  ERR block.
- **Record-level indicators:** 97 (MENUPRF not found -> internal user number 0),
  99 (TBLSTR not found -> ERR,1; WRKDLC not found -> row written).
- **MENUCTL not-found:** the indicator is set (line 55) but no branch is taken;
  production impact Unable to determine from source code.
- No error subroutine; all handling is inline. The error line is cleared at the
  start of each screen pass (line 65).

## 18. Security

- Entry: no program-level gate in the staged controller (no SGM580, no GETUSR);
  entry control is at menu level (Unable to determine from source code) --
  BR-001.
- Per-school authority: SGM527 checked for a keyed school (ERR,2 on failure);
  the SST632 picker lists only schools the user is authorised for; with a blank
  scope the batch job is expected to limit output to authorised schools (Unable
  to determine from source code, SPM813JQ not staged).
- User resolution: the internal user number comes from MENUPRF (0 when the
  profile is not registered); MENUPRF is never written by this module.
- Writes: only WRKDLC (the per-run member) directly, and MBRROLL transitively
  via MBRGET. No master file is updated.
- Per-run member isolation: each session works on a private WRKDLC member; the
  member is deleted on cancel and retained on accept for the batch job.

## 19. Program Call Hierarchy

```
Menu S648 (Account Payable Listing)
`-- SPM812CL (CL controller)
    |-- MBRGET (work-file member name)
    |   `-- [file] MBRROLL (not staged)
    |-- ADDMBR (create WRKDLC member)
    |-- SPM812 (RPG OPM selection program)
    |   |-- [files] SPM812FMC (display), MENUCTL, MENUPRF, TBLSTR, WRKDLC
    |   |           (*SCHUAL F-spec commented out)
    |   |-- SST632 (multi-school picker, Cmd02)
    |   |   |-- [files] TBLSTR, TBLSTX, WRKDLC
    |   |   `-- SGM527 (per-school authority)
    |   |-- SGM527 (keyed-school authority)
    |   |   `-- [files] SCHUAL, MKTSLP, TBLSTX
    |   |-- SGM670 (e-mail check, warning only)
    |   |   `-- [files] GLCNTL, MENUPRF, SYSEMP
    |   |-- DAT505 / IDATE / DAT506 / DATCHG (date conversion and validity)
    |   `-- DATGET / DATE10 / DAT507 (system date resolution)
    |-- [on cancel] ZAPMBR (delete WRKDLC member)
    |-- [on accept] MENU16 (options 8228 -> job queue)
    |   `-- [file] OPTIONS
    |-- [on accept] SBMJOB SPM813JQ (JOB AP_RPT, immediate or scheduled)
    |   `-- [file] WRKDLC member (read by the job; SPM813JQ not staged)
    `-- MSGJOBQ (announce AP_Rpt)
```

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    MENU[S648 Account Payable Listing menu] --> CLP[SPM812CL controller]
    CLP --> MBRGET[MBRGET member name]
    MBRGET --> MBRROLL[MBRROLL member counter, not staged]
    CLP --> ADDMBR[ADDMBR create member]
    CLP --> SPM812[SPM812 selection program]
    SPM812 --> FM[SPM812FMC display SCRN1]
    SPM812 --> MENUCTL[MENUCTL screen control]
    SPM812 --> MENUPRF[MENUPRF user preference]
    SPM812 --> TBLSTR[TBLSTR school master]
    SPM812 --> WRKDLC[WRKDLC selected-schools work file]
    SPM812 --> SST632[SST632 multi-school picker]
    SST632 --> TBLSTX[TBLSTX school status, not staged]
    SST632 --> WRKDLC
    SPM812 --> SGM527[SGM527 school authority]
    SGM527 --> SCHUAL[SCHUAL access level]
    SGM527 --> MKTSLP[MKTSLP staff area, not staged]
    SGM527 --> TBLSTX
    SPM812 --> SGM670[SGM670 e-mail check]
    SGM670 --> GLCNTL[GLCNTL company control]
    SGM670 --> MENUPRF
    SGM670 --> SYSEMP[SYSEMP employee master, not staged]
    SPM812 --> DATES[DATGET DATE10 DAT505 DAT506 DAT507 DATCHG IDATE]
    CLP --> ZAPMBR[ZAPMBR delete member on cancel]
    CLP --> MENU16[MENU16 options lookup]
    MENU16 --> OPTIONS[OPTIONS system options]
    CLP --> SPM813JQ[SPM813JQ batch job AP_RPT, not staged]
    SPM813JQ --> WRKDLC
    CLP --> MSGJOBQ[MSGJOBQ job announcement]
```

## 21. Logical Architecture

- **Presentation:** a single 24x80 green-screen selection screen (SCRN1) with
  three command keys, a red error line, and per-field reverse-video highlights;
  the multi-school picker (SST632) is a separate sub-screen invoked by Cmd02.
- **Application logic:** start-up initialisation (user resolution, header/footer,
  system date), one screen loop with command-key routing and a 13-step
  validation chain, and three subroutines (INIT, CHKSTR, WRTDTA).
- **Controller pattern:** a per-run CL wrapper providing the private work-file
  member lifecycle (MBRGET/ADDMBR/OVRDBF ... ZAPMBR or hand-off to the job),
  job-queue resolution (MENU16/OPTIONS question 8228), SBMJOB submission
  (immediate or scheduled), and job announcement (MSGJOBQ).
- **Batch:** the actual reporting happens in SPM813JQ (out of scope); it
  consumes the WRKDLC member and the 7-parameter contract.
- **Data:** the per-run work file (WRKDLC member) is the only written artifact;
  reference masters are read-only; authority is two-pass (direct user-to-school
  row, then staff-area fallback with the school-active flag).

## 22. Diagram Index

| Figure | Conventional image path | Status in this build |
|---|---|---|
| Process flow | diagrams/fig1_process_flow.jpg | mermaid inline in Section 5.2 (not rendered) |
| Component dependency | diagrams/fig3_call_hierarchy.jpg | mermaid inline in Section 20 (not rendered) |
| ERD | diagrams/fig4_erd.jpg | mermaid inline in Section 9A (not rendered) |

## 23. Technical Observations

### 23.1 Code Complexity

- SPM812: 376 lines; one main loop, three subroutines (INIT, CHKSTR, WRTDTA),
  three tags (START, SKIP, ENDPGM), roughly 14 decision points (Section 6).
- SPM812CL: 77 lines; linear flow with two branches (cancel path;
  scheduled-vs-immediate submission).
- Indicator set: 21, 22, 23, 25, 27, 28, 29, 31, 32, 97, 99, LR. Indicator 23 is
  set (SETOF 21 23, line 66) but no field in the staged DDS maps to it.

### 23.2 Notable Patterns

- **Time decomposition anomaly (line 209):** the "seconds" work field receives
  the WHOLE 6-digit time value (Z-ADD, no modulo) while the "minutes" field
  (line 208) is the time divided by 100. As staged, only time values 000001 to
  000059 (00:00:01 to 00:00:59) can pass the component check; any time of 00:01
  or more is rejected by the "seconds greater than 59" test. The evident intent
  (consistent with the sibling modules in this template family) is minute =
  100 to 9999 and second = remainder 100. Shared template quirk (see the SEN522
  and SST888 documentation); live behaviour should be verified before relying on
  scheduled times.
- **Warning, not block:** the SGM670 e-mail check (ERR,10) is the only
  non-blocking validation in the chain; 'Y' with no e-mail still submits.
- **Repurposed work file:** WRKDLC is a DDS "Delivery Charge Work File" with
  charge fields from another purpose; only the store field (with department
  zero) is used here.
- **Scope flag duality:** MTRNUM 'N' = blank/all authorised, 'Y' = specific
  schools recorded in the work file (set both by the picker path and by the
  single-keyed-school path in WRTDTA).

### 23.3 Missing Documentation

- SPM813JQ (the report job) is not staged; the report contents, the amount-filter
  behaviour, the all-schools resolution, and the Excel e-mail delivery cannot be
  documented.
- File definitions of MKTSLP, TBLSTX, SYSEMP, MBRROLL are not staged (used only
  inside the staged helper programs).
- The description text of options question 8228 is not staged; only its role
  (job queue name for the AP report job) is provable from the controller.
- The menu option number for S648 is Unable to determine from source code.

### 23.4 Commented-out / removed code and change markers

- **Staged layout quirk:** in the staged copy of SPM812.RPG the specification
  type letter sits at column 6 and column 7 IS the comment column (118
  column-7 '*' lines; 0 column-7 '-' lines). The commented-out content is:
  the SCHUAL F-spec (line 28, marker 11012), the pre-2006 all-schools WRTDTA
  loop (lines 264-279, markers tlh--/06046), the pre-2012 SCHUAL chain branch
  in CHKSTR (lines 311-314), the `GOTO INTERACT` in the CLP (line 47), and the
  DDS header TEXT "Event performance reporting selection screen" (copy-paste
  residue).
- **Change markers in columns 1-5 on ACTIVE lines** (OPM change markers, NOT
  comments): tlh-- and 06046 (multi-school flag work; lines 260-262 active,
  264-279 commented), 11085 (lines 52, 113, 121 -- download/e-mail work), 11012
  (line 28, line 305, line 314 -- SGM527 work), 12012 (lines 291, 295), the
  vertical-bar markers (lines 114-120, 292-294, 306-310, 315-317), and -----
  (line 262).
- **Dead declarations:** DS fields TEMDAT/TEMMM/TEMDD (lines 39-41) are unused
  in active code; the KLIST (INUSR#, STRNUM) at lines 287-289 is used only by
  commented-out code; ERR,4 and DSC,1 are declared but never assigned.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access in this module | Mark |
|---|---|---|
| SPM812FMC | Display file (WORKSTN, E) | Available (SCSRC) -- staged as 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF |
| WRKDLC | UF E K DISK: CHAIN (99), WRITE (WRTDTA) | Available (SCSRC work file) -- staged 01_SOURCE_FILE\_SUBPROGRAMS\WRKDLC.pf |
| MENUCTL | IF E DISK: OPEN, CHAIN key 1, CLOSE | Available (CTLSRC) -- always-available CTLSRC; staged 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| TBLSTR | IF E K DISK: CHAIN by store number | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf; production library not confirmed by staged source) |
| MENUPRF | IF E K DISK: CHAIN by USERID | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf; production library not confirmed by staged source) |
| OPTIONS | via MENU16: CHAIN by question number | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf; production library not confirmed) |
| SCHUAL | via SGM527: CHAIN by user number + store (the SPM812 F-spec for it is commented out) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf; production library not confirmed) |
| GLCNTL | via SGM670: READ first record | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\GLCNTL.pf; production library not confirmed) |
| MKTSLP | via SGM527: SETLL/READ by user number | Not found -- definition not staged (used by SGM527) |
| TBLSTX | via SGM527 and SST632: CHAIN by store number | Not found -- definition not staged (used by SGM527 and SST632) |
| SYSEMP | via SGM670: CHAIN by company + staff number | Not found -- definition not staged (used by SGM670) |
| MBRROLL | via MBRGET: CHAIN plus write/update | Not found -- definition not staged (used by MBRGET) |

### A.2 Programs

| Program | Relationship | Mark |
|---|---|---|
| MBRGET | CALLED by SPM812CL (line 36) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg per README SAVED; production library not confirmed) |
| ADDMBR | CALLED by SPM812CL (line 37) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp per README SAVED; production library not confirmed) |
| SPM812 | CALLED by SPM812CL (lines 40-41) | Available (SCSRC) -- this module |
| ZAPMBR | CALLED by SPM812CL (line 75, cancel path) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp per README SAVED; production library not confirmed) |
| MENU16 | CALLED by SPM812CL (lines 52-53) | Available (CTLSRC); staged 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg |
| SPM813JQ | SUBMITTED by SPM812CL via SBMJOB (lines 61-64, 69-71), job AP_RPT | Not found |
| MSGJOBQ | CALLED by SPM812CL (lines 65, 72) | Available (CTLSRC); staged 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP |
| SST632 | CALLED by SPM812 (line 78, Cmd02) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg; production library not confirmed) |
| SGM527 | CALLED by SPM812 (lines 306-309) -- keyed-school authority | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg; production library not confirmed) |
| SGM670 | CALLED by SPM812 (lines 115-116) -- e-mail check | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SGM670.rpg; production library not confirmed) |
| DAT505 | CALLED by SPM812 (lines 141-144) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg; production library not confirmed) |
| IDATE | CALLED by SPM812 (lines 146-149) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg; production library not confirmed) |
| DAT506 | CALLED by SPM812 (lines 159-162) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg; production library not confirmed) |
| DATCHG | CALLED by SPM812 (lines 171-176, 342-347) | Available (CTLSRC); staged as 3-line placeholder in 01_SOURCE_FILE\_SUBPROGRAMS |
| DATGET | CALLED by SPM812 (lines 336-337) | Available (CTLSRC); staged as 3-line placeholder in 01_SOURCE_FILE\_SUBPROGRAMS |
| DATE10 | CALLED by SPM812 (lines 349-350) | Available (CTLSRC) |
| DAT507 | CALLED by SPM812 (lines 353-357) | Available (CTLSRC) |

Not-found programs list for this module: **SPM813JQ** (the AP report job
submitted by SPM812CL via SBMJOB). Every other program called is staged and
available. Not-found file definitions: MKTSLP, TBLSTX, SYSEMP, MBRROLL (all
used only inside staged helper programs).

### A.3 Display Files

| File | Mark |
|---|---|
| SPM812FMC (SCRN1) | Available (SCSRC) -- staged |
| SST632 picker display file | Not found -- not staged (used by SST632) |

### A.4 Printer Files

None. (SPM812FMC declares PRINT capability; no printer file is used.)

### A.5 Summary

- 1 display file (SPM812FMC/SCRN1); 4 direct disk file access paths in SPM812
  (MENUCTL, TBLSTR, MENUPRF keyed; WRKDLC update) plus 1 commented-out F-spec
  (SCHUAL); 7 further files accessed transitively through staged helpers
  (OPTIONS, SCHUAL, MKTSLP, TBLSTX, SYSEMP, GLCNTL, MBRROLL).
- 17 external program calls: 7 from SPM812CL (MBRGET, ADDMBR, SPM812, ZAPMBR,
  MENU16, SPM813JQ via SBMJOB, MSGJOBQ) and 10 from SPM812 (SST632, SGM527,
  SGM670, DAT505, IDATE, DAT506, DATCHG, DATGET, DATE10, DAT507).
- 1 file written directly (WRKDLC, per-run member); 1 updated transitively
  (MBRROLL via MBRGET). No master file is updated.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| SPM812CL.CLP | 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812CL.CLP | 77 |
| SPM812.RPG | 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812.RPG | 376 |
| SPM812FM.DSPF | 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF | 118 |
| WRKDLC.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\WRKDLC.pf | staged |
| TBLSTR.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf | staged |
| MENUPRF.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf | staged |
| MENUCTL.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf | staged |
| OPTIONS.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf | staged |
| SCHUAL.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf | staged |
| GLCNTL.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\GLCNTL.pf | staged |
| SGM527.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg | staged |
| SGM670.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM670.rpg | staged |
| SST632.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg | staged |
| DAT505.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg | staged |
| DAT506.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg | staged |
| IDATE.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg | staged |
| DATE10.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg | staged |
| DAT507.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg | staged |
| MENU16.rpg (callee) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg | staged |
| MBRGET.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg | staged |
| ADDMBR.clp (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp | staged |
| ZAPMBR.clp (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp | staged |
| MSGJOBQ.CLP (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP | staged |

Line references used throughout this document are to the staged SPM812.RPG,
SPM812CL.CLP, and SPM812FM.DSPF line numbers.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial functional specification (Business View v2, markdown) from staged source; embeds BR wiki, user stories, and ERD (Sections 8, 9, 9A) |

## Appendix D: Program Call Matrix

### D.1 SPM812CL.CLP

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 36 | MBRGET | CALL PGM | PARM(&MBR1) -- 8-char member name returned | &MBR1 used for ADDMBR, OVRDBF, the SBMJOB parameter list, and ZAPMBR |
| 37 | ADDMBR | CALL PGM | PARM('WRKDLC' &MBR1) | member created in WRKDLC (retry logic inside ADDMBR) |
| 40-41 | SPM812 | CALL PGM | PARM(&REP1 &REP2 &DETR &MTRNUM &XRUNDT &XRUNTM &CANCOD &RECAMT &DWNLDD) | &CANCOD 'KA' or 'OK'; the other variables returned from the screen |
| 52-53 | MENU16 | CALL PGM | PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) with &CTLQS = 8228 | &CTLQAL = job queue name for the report job |
| 61-64 | SPM813JQ | SBMJOB (scheduled) | PARM(&REP1 &REP2 &DETR &MTRNUM &MBR1 &RECAMC &DWNLDD) | JOB(AP_RPT) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) |
| 65 | MSGJOBQ | CALL | PARM 'AP_Rpt   ' | announces the scheduled job |
| 69-71 | SPM813JQ | SBMJOB (immediate) | PARM(&REP1 &REP2 &DETR &MTRNUM &MBR1 &RECAMC &DWNLDD) | JOB(AP_RPT) JOBQ(&RUNQ) |
| 72 | MSGJOBQ | CALL PGM | PARM('AP_Rpt    ') | announces the immediate job |
| 75 | ZAPMBR | CALL PGM | PARM('WRKDLC  ' &MBR1) | work-file member deleted (cancel path only) |

No other CALL or SBMJOB statements in SPM812CL.CLP.

### D.2 SPM812.RPG

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 78-79 | SST632 | CALL | PARM *BLANK, PARM MTRNUM (1, returned) | 'Y' -> multi-selected mode (school blanked, write-protect on); else fields released, scope 'N' |
| 115-116 | SGM670 | CALL | PARM QDWNYN (1, returned) | 'Y' -> e-mail present; else ERR,10 warning (NOT blocking) |
| 141-144 | DAT505 | CALL | PARM 0 (WRUNCN, 1, out), PARM 0 (WRUNDT, 60, out), PARM WWRUND (80) | 6-digit run-at date plus century |
| 146-149 | IDATE | CALL | PARM WRUNDT, PARM *BLANK (ERRYN, 1, out), PARM 'SYS' (3) | ERRYN 'Y' -> ERR,5 + highlight 31 |
| 159-162 | DAT506 | CALL | PARM WWRUND, PARM *BLANK (XERROR, 1, out), PARM *BLANK (ERRMSG, 34, out) | XERROR 'Y' -> DAT506 message moved to the error line + highlight 31 |
| 171-176 | DATCHG | CALL | PARM WRUNDT (60), 'SYS' (3), 'YMD' (3), PARM 0 (SCHDAT, 60, out), PARM 0 (SCHCEN, 10, out) | comparison values for the not-before-today check |
| 306-309 | SGM527 | CALL | PARM INUSR# (50), PARM WTRNUM (30), PARM OUTCDA (1, out) | 'Y' ok; else ERR,2 + highlight 21 |
| 336-337 | DATGET | CALL | PARM 0 (QDATE, 60, out) | system date (DDMMYY) |
| 342-347 | DATCHG | CALL | PARM QDATE (60), 'SYS' (3), 'YMD' (3), PARM 0 (XDATE, 60, out), PARM 0 (XCENT, 10, out) | system date as century + year-month-day |
| 349-350 | DATE10 | CALL | PARM SCDATE (80, out) | screen date with century |
| 353-357 | DAT507 | CALL | PARM SCDATE (80), 'DMY' (3), 'YMD' (3), PARM SYSDAT (80, out) | YYYYMMDD work date |

No other CALL or CALLOUT statements in SPM812.RPG.
