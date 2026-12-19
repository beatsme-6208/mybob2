# SST888 -- Active Student Extract And Download
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

The following diagrams are referenced by file name. In this Markdown-only batch they are NOT
rendered: each figure exists in this document (and the companion .md documents) as a
placeholder plus a Mermaid source block, to be rendered separately.

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) | SST888 main process flow | to be rendered separately -- mermaid source in section 5.2 of this doc |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph | to be rendered separately -- mermaid source in section 20 of this doc |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy | to be rendered separately -- mermaid source in section 19 of this doc |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 | Entity relationship diagram | to be rendered separately -- mermaid source in section 9A.2 of this doc |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full content from the Business Rules Wiki)
9. User Stories (full content from the User Stories document)
9A. Embedded ERD (Business View -- full content from the ERD document)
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

The Active Student Extract And Download module (menu name: "Active Student Extract And
Download") lets a user prepare one background extract of the active student population for a
chosen report month, optionally filtered by school and/or course unit, in two report shapes:
a 26-column per-student detail CSV and a summary CSV. The interactive part (SST888CL +
SST888) collects and validates the selection on one screen (SCRN1) and writes the chosen
single school and single course unit into per-run work-file members (WRKDLC/WRKDPT). The
background job (SST889JQ) populates a per-student work file (WRKSSN) via the unstaged
extractor SST890, and for each selected report calls a writer (SST889 for detail; the
unstaged SST115 through the nested sub-job SST889J2 for summary), copies the result to a
stream file, and e-mails it via the unstaged helper SMLFTPC1.

Key characteristics of the staged source:

- **No program-level authentication:** the controller contains no SGM580 or GETUSR call, and
  the sales-team school check (SGM527 over the *SCHUAL staff file, modification 290212) is
  entirely commented out, leaving an empty `OUTCDA IFEQ 'Y'` test and an unreachable error
  (BR-001).
- **Report Month** is pre-filled with the current system month and validated as a real
  YYYYMM within the shared year range; at least one of the two reports must be marked X
  (BR-006 to BR-009).
- **One background job produces both selected reports**, scheduled or immediate; the job
  queue name comes from menu option 9322; completion is announced by MSGJOBQ (BR-016,
  BR-021 to BR-023).
- **Anomalies in the staged source:** (1) the run-at time decomposition uses DIV 100 and a
  whole-value copy with no MOD, so literally read the minutes/seconds checks reject most
  valid times (BR-014 source note; identical in SEN506/SEN522/SEN530); (2) several detail
  CSV columns carry dead values because their lookups are commented out (BR-025); (3) the
  legacy *CGIRX output file is still emitted on every detail run outside per-run member
  isolation (BR-026); (4) keyed query files WRKSSN1/WRKSSN2 are opened and closed but used
  by no staged program (BR-024).
- **Core population and delivery are unstaged:** SST890 (what "active student" means),
  SST115 (summary layout), DEV567/DEV584/DEV568 (CSV/message assembly), and SMLFTPC1
  (e-mail/FTP) are not in the staged source.

### 1.1 Source Files Analyzed

| Member | Type | Lines | Role |
|---|---|---|---|
| SST888CL | CLP | 79 | Controller (member management, submission, notification) |
| SST888 | RPG OPM | 467 | Selection screen SCRN1 (validation, pickers, WRTDTA) |
| SST888FM | DSPF | 113 | SCRN1 display file |
| SST889JQ | CLP | 163 | Background job (work members, routing, stream files, e-mail) |
| SST889J2 | CLP | 118 | Summary sub-job (own members, WRKSSN2, SST115, e-mail) |
| SST889 | RPG OPM | 579 | Detail CSV writer (26 columns; legacy *CGIRX output) |

All six members are staged in `01_SOURCE_FILE\SST888_Active_Student_Extract_Download\`.

### 1.2 Scope

**In scope:** the six staged members above; the staged sub-programs used by them (SST632,
SST633, the shared date utilities, MBRGET/ADDMBR/ZAPMBR, MENU55, and the CTLSRC menu/message
utilities); the staged work-file layouts (WRKDLC, WRKDPT) and master files (TBLSTR, SGMCCUL1,
SGMCCT, SGMBSE, SSTMST, SSTMOV, SGMCLS, SGMCUF, TBLFLD).

**Out of scope (not staged, behaviour Unable to determine from source code):** SST890
(population extraction into WRKSSN), SST115 (summary CSV writer), SST891 (former helper,
call commented out), DEV567/DEV584/DEV568 (stream-file/CSV/message assembly), SMLFTPC1 /
SMLFTPCL (e-mail/FTP delivery), and the file definitions of WRKSSN, WORKFILE, SGPOST1,
STCMST, *CGIRX, and MENUPRF. The internal mechanics of the SST632/SST633 pickers are
documented by their own staged sources.

---

## 2. Program Overview

### 2.1 SST888CL -- CL Controller

A 79-line CLP (created 22 Feb 2010, Janice Tay; modification 201125 "Add Summary report -
allow sel detail/Summary"). Takes no parameters. Responsibilities: obtain a unique member
name (MBRGET) and add/override per-run members WRKDPT and WRKDLC; call SST888 with eight
parameters (&MSTR &MCRSEU &RPYM &XRUNDT &XRUNTM &CANCOD &REP1 &REP2); on cancel, remove the
members and clear overrides; otherwise look up the job queue name from menu option 9322
(MENU16), convert the numeric month to character, submit ONE background job SST889JQ
(scheduled at the run-at date/time when a run-at date was given, otherwise immediate), and
send the MSGJOBQ notification. Contains NO authentication call.

### 2.2 SST888 -- Selection Screen RPG

A 467-line OPM RPG (modification 290212 "Include check for sales team/staff file for user
access stores" -- commented out; 201125 summary). F-specs: SST888FM (CF); TBLSTR, MENUCTL
(UC), MENUPRF, SGMCCT, SGMCCUL1 as IF E K; WRKDPT and WRKDLC as UF E K; the *SCHUAL F-spec
is commented out. Subroutines: CHKSTR (school validation), CHKCRU (course unit validation),
WRTDTA (write selections), INIT (initialisation). Holds an 18-element ERR message array;
eleven elements (1,2,3,4,5,6,7,8,9,10,17) are referenced in live code.

### 2.3 SST888FM -- Display File

A 113-line DSPF, record format SCRN1 (24x80, CHGINPDFT(CS), MSGLOC(24), PRINT, CF01/CF02/
CF04/CF07). The DDS-level TEXT is the stale template string "Event performance reporting
selection screen". Fields: WTRNUM/WTRNAM (school), WGUSNM/WGUDSC (course unit), WRPYM
(report month), WREP1/WREP2 (report marks), WWRUND/WRUNTM (run at date/time), ERROR,
CTLCTR/CTLSCR/SCDATE/TIME/TITLE.

### 2.4 SST889JQ -- Background Job (CLP)

A 163-line CLP (created 22 Feb 2010; history 110311, 210311, 260116, 191223, 100524, 191125
"Add summary extracted file"). Six parameters: &RPYMC &MSTR &MCRSEU &REP1 &REP2 &MBR1.
Adds/overrides per-run members SGPOST1, WORKFILE, and WRKSSN (SHARE(*YES)); re-overrides
WRKDPT/WRKDLC to the controller's member; calls SST890 (unstaged) to populate WRKSSN. If
&REP1='X': opens the WRKSSN1 query file (5 keys), calls SST889, closes it, builds the CSV
and message stream files (DEV567/DEV584/DEV568 + CPYTOIMPF x2), guards on CPF2817, resolves
the e-mail targets via MENU55 (options 0200/0214), calls SMLFTPC1, and removes the WORKFILE
member. If &REP2='X': calls SST889J2. At END: clears all overrides and removes the
SGPOST1, WRKSSN, WRKDPT, and WRKDLC members (the *CGIRX and WORKFILE removals are
commented out).

### 2.5 SST889J2 -- Summary Sub-Job (CLP)

A 118-line CLP (created 19 Nov 2025, Janice Tay). One parameter: &RPYMC. Obtains its OWN
member name (MBRGET &MBR2), adds/overrides SGPOST1 and WORKFILE members, opens the WRKSSN2
query file (6 keys -- adds SSN002 before SSNCLN), calls the unstaged summary writer SST115,
closes it, builds the stream files (DEV567/DEV584/DEV568 + CPYTOIMPF x2), guards on
CPF2817, resolves the targets via MENU55 (0200/0214), calls SMLFTPC1. At END: clears
overrides and removes the SGPOST1 and WORKFILE members.

### 2.6 SST889 -- Detail CSV Writer (RPG)

A 579-line OPM RPG (created 22/02/2010, TAYLH; 29 Oct 2010 occupation added; 26 Jun 2012
course fee added; 310521 gender/race/occupation removed; 191223 entry/exit status, level,
type, TXT to CSV; 100524 tuition fee and class# added; 201125 sort sequence and SSNTX2
ClassType change). Two parameters: WRPYM (month), WTITLE (title, output). F-specs: MENUCTL
(UC); WRKSSN IF E (sequential, no key); STCMST, SSTMST, SGMCLS, SGMCUF, SGMCCUL1, SSTMOV,
SGMBSE, TBLSTR, TBLFLD as IF E K; WORKFILE OF 512; *CGIRX OF 258. E-spec: TTL (title line
"Active Student By Coures,Unit,School For The Month" -- misspelling "Coures" in source).
Subroutines: INIT, PRTDTA (main loop), GETFEE (fee lookup -- dead), CMPHR (hours compute),
INTDTL (per-record initialisation).

---

## 3. Functional Specification

### 3.1 SST888CL -- Controller: Member Creation, Submission, Notification

1. MBRGET &MBR1; ADDMBR + OVRDBF for WRKDPT and WRKDLC to member &MBR1.
2. CALL SST888 with &MSTR, &MCRSEU, &RPYM, &XRUNDT, &XRUNTM, &CANCOD, &REP1, &REP2.
3. If CANCOD = 'CANCEL  ': END1 -- DLTOVR FILE(*ALL), ZAPMBR WRKDLC and WRKDPT, end.
4. CHGVAR &CTLQS = 9322; CALL MENU16; &RUNQ = &CTLQAL (job queue name from menu system).
5. &RPYMC = &RPYM (numeric month to character).
6. If &XRUNDT = 0: GOTO SCREEN1 (immediate). Otherwise convert &XRUNDT/&XRUNTM to character
   and SBMJOB SST889JQ PARM(&RPYMC &MSTR &MCRSEU &REP1 &REP2 &MBR1) JOBQ(&RUNQ)
   SCDDATE/SCDTIME.
7. SCREEN1: SBMJOB SST889JQ (same parameters) JOBQ(&RUNQ) with no schedule.
8. CALL MSGJOBQ 'SST889JQ ' (after either submission); END: DLTOVR FILE(*ALL).

### 3.2 SST888 -- Mainline Initialisation

1. OPEN/CHAIN/CLOSE MENUCTL on key 1 (CTLCTR, CTLSCR, DSC,1..3).
2. Chain MENUPRF on the logged-on user profile (SDS 254-263); on no record INUSR# = 0.
   The retrieved value is used only by the commented-out sales-team check (BR-001).
3. EXSR INIT: build the 8-digit system date (DATE10 + DAT507), set WRPYM = current system
   year-month (SYSDAT DIV 100) as the pre-filled Report Month; DATGET + DATCHG fetch the
   system date and century for later comparison.
4. Screen title TTL,1 = 'Active Student Extract And Download'.

### 3.3 SST888 -- SCRN1 Display and Validation Loop

1. EXFMT SCRN1; on each return: SETOF 2123 (clear field highlights).
2. CF02 (Multi School): CALL SST632 PARM(MTRNUM); if 'Y' -> WTRNUM = 0, SETON 22 (write-
   protect), MOVEL DSC,3 (Multi-selected) to WTRNAM; else SETOF 22, MOVEL DSC,2, MTRNUM =
   'N'.
3. CF04 (Multi Course Unit): CALL SST633 PARM(MCRSEU); if 'Y' -> SETON 24 (write-protect),
   MOVEL DSC,3 to WGUDSC; else SETOF 24, MOVEL DSC,1, MCRSEU = 'N' (UNLCK WRKDPT).
4. Validation (order per section 6.1): CHKSTR when a school is entered and not multi;
   CHKCRU when a unit is entered and not multi; month blank / valid YYYYMM / year range;
   report marks (X only, at least one); run-at date/time pairing, validity, year range,
   not-before-today, time range and same-day past-time check.
5. Any failure: ERROR text set, the offending indicator(s) set, screen redisplayed.

### 3.4 SST888 -- Accept / Cancel

- CF01 (Return): CANCOD = 'CANCEL  '; return to controller (no WRTDTA).
- CF07 (Accept) with all validations passed: EXSR WRTDTA -- if a single store was entered,
  WTRNUM is written (update) to the WRKDLC member under WSTORE; if a single course unit was
  entered, it is resolved via SGMCCUL1 (SGUNUM) and written to the WRKDPT member under ASNUM
  with IDEPT/ISDEPT/ICLAS/ISCLAS zeroed. CANCOD = 'ACCEPT  '; return to controller.

### 3.5 SST889JQ -- Background Job Execution

Per section 2.4. The detail branch and the summary branch are independent IF-blocks; the
CPF2817 guard (no records in file) is placed after the two CPYTOIMPF copies in each branch
and skips the e-mail for that report only. The detail branch removes its own WORKFILE
member (DLTOVR + ZAPMBR) inside the IF-block; the JQ-level END cleanup does NOT remove a
WORKFILE member (commented out).

### 3.6 SST889J2 -- Summary Sub-Job Execution

Per section 2.5. Runs entirely within the SST889JQ job (plain CALL, not a nested SBMJOB).
Uses its own member name (&MBR2) for SGPOST1/WORKFILE so the summary output is isolated
from the detail branch.

### 3.7 SST889 -- Per-Student Detail CSV Writer

1. PARM WRPYM, WTITLE. WRPYMC = WRPYM; WTITLE = TTL,1 + WRPYMC; COMM = ','; QUTE = '"'.
2. EXSR INIT: OPEN/CHAIN/CLOSE MENUCTL; DATE10 + DAT507 build the 8-digit system date
   (SYSDAT); indicator 01 set. (SYSDAT/01 are not referenced further in staged source.)
3. EXSR PRTDTA: SETOF 10; EXSR INTDTL (per-record initialisation); READ WRKSSN (sequential)
   in a DOW loop:
   - First record (N10): EXCPT ADDRC1 (column header row written once to WORKFILE and
     *CGIRX); SETON 10.
   - Per record: EXSR GETFEE (dead -- indicator 68 never set, so ZCFEE/ZTUTF stay 0); copy
     student/class/store identity (ZSTUDN=SSNSNM, ZCLSN=SSNCLN, ZSCH#=SSNSTR); CHAIN TBLSTR
     on SSNSTR (ZTSHRT on match); CHAIN SGMBSE on SSNBNM (ZTBADS on match); blank ZCLVL
     (level copy commented out); dangling N99 copies SGUTYP->ZCTYP and SGUDSC->ZUDSC when
     the SGMBSE chain found a record (fields never loaded -- BR-025); copy ZCRSE=SSNCSM,
     ZCRSEU=SSNUSM, ZTAGEN=SSN001, ZSBDDT=SSNASD, ZSTRDT=SSNCSD, ZENDDT=SSNCED, ZPOST2 =
     first 2 chars of SSNTX1; CHAIN SSTMOV on SSNETX (ZEXT on match; entry-status chain
     commented out); CHAIN SSTMST on SSNSNM (SSGENC/SSOCU into work fields only -- CSV
     columns removed 310521); day/start-time/end-time/teacher block commented out; ZTOTH =
     0 then EXSR CMPHR (ZTOTH = (end - start) minutes DIV 60 H); EXCPT ADDRC2 (detail row
     to WORKFILE and *CGIRX); EXSR INTDTL.
4. No zero-skip eligibility test: every WRKSSN record produces one row; no total row.

---

## 4. Logical Application Structure

| Component | Type | Layer | Responsibility |
|---|---|---|---|
| SST888CL | CLP | Tier 1 -- Controller | Per-run member creation, screen call, job queue lookup (9322), job submission (scheduled/immediate), MSGJOBQ notification, cancel cleanup |
| SST888 | RPG OPM | Tier 2 -- Selection | SCRN1 display, all validations, multi pickers (CF02/CF04), WRTDTA selection writes, accept/cancel code |
| SST888FM | DSPF | Tier 2 -- Display | SCRN1 layout, field highlight indicators, command keys |
| SST632 / SST633 | RPG OPM | Tier 2 -- Pickers (staged sub-programs) | Multi-school / multi-course-unit selection screens |
| SST889JQ | CLP | Tier 3 -- Batch job | Per-run members (SGPOST1/WORKFILE/WRKSSN), SST890 call, detail/summary routing, stream files, CPF2817 guard, e-mail, cleanup |
| SST889J2 | CLP | Tier 3 -- Batch sub-job (nested CALL) | Summary-only members (MBR2), WRKSSN2 query file, SST115 call, stream files, e-mail, cleanup |
| SST889 | RPG OPM | Tier 3 -- Detail writer | 26-column detail CSV to WORKFILE and legacy *CGIRX; master chains (TBLSTR, SGMBSE, SSTMOV, SSTMST); hours compute |
| SST890 | not staged | Tier 3 -- Extractor | Populate WRKSSN with the active student population (defines the extract scope) |
| SST115 | not staged | Tier 3 -- Summary writer | Summary CSV layout and content |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects Active Student Extract And Download from the menu. SST888CL obtains a
   unique member name (MBRGET), creates and overrides per-run members WRKDLC and WRKDPT, and
   calls SST888 with the parameters pre-initialised.
2. SST888 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but only used in the commented-out sales-team check), and initialises the screen
   title "Active Student Extract And Download" and pre-fills the Report Month with the
   current system month.
3. SCRN1 is displayed. The user may: enter a School number or press Cmd02 (Multi School,
   SST632 picker); enter a Course Unit or press Cmd04 (Multi Course Unit, SST633 picker);
   edit the Report Month; mark X in one or both report boxes; optionally give a Run at Date
   and Run at Time.
4. On each screen return the system validates (in order): school exists (if entered and not
   multi); course unit exists and has a course (if entered and not multi); month not blank;
   month is a valid year-month; month within allowed year range; at least one report
   selected and only X used; run-at date/time pairing; run-at date valid and in year range;
   run-at date not before today; run-at time valid and not already past when today.
   - Any failure: the relevant error message is shown and the offending field highlighted;
     the screen is redisplayed.
5. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'CANCEL  '); SST888CL removes
   the WRKDLC/WRKDPT members and ends without submitting anything.
6. **Cmd07 (Accept Selections), all validations passed:** SST888 writes the single store to
   the WRKDLC member and the single course unit to the WRKDPT member (WRTDTA), and returns
   CANCOD = 'ACCEPT  '.
7. SST888CL looks up the target job queue name from menu option value 9322 (MENU16),
   converts the numeric month to character form, then submits ONE background job:
   - Run-at date given: SBMJOB SST889JQ scheduled at the entered date and time.
   - No run-at date: SBMJOB SST889JQ immediately.
8. SST888CL sends the job queue notification (MSGJOBQ, identifier "SST889JQ") and ends.
9. The background job SST889JQ adds/overrides per-run members SGPOST1, WORKFILE, and WRKSSN
   (shared), re-overrides WRKDPT/WRKDLC to the member created by the controller, and calls
   SST890 (not staged) to extract the active student population into WRKSSN.
10. **If the detail report is selected:** SST889JQ opens the WRKSSN1 query file (unused),
    calls SST889 (writes the header row once and one CSV row per WRKSSN record, resolving
    school short name, base name, exit status, hours, etc.), closes the query file, builds
    the CSV and message stream files, and -- if records exist -- e-mails the CSV via
    SMLFTPC1. It then removes and deletes the WORKFILE member for this report.
11. **If the summary report is selected:** SST889JQ calls SST889J2, which creates its own
    per-run members, opens the WRKSSN2 query file (unused), calls SST115 (not staged),
    builds and e-mails the summary CSV, and cleans up its own members.
12. SST889JQ removes all file overrides and deletes the SGPOST1, WRKSSN, WRKDPT, and WRKDLC
    per-run members (the *CGIRX and the summary-path WORKFILE member removals are commented
    out at the END label).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Active Student Extract And Download from menu] --> B[Controller creates per-run WRKDLC and WRKDPT members and calls SST888 SCRN1]
    B --> C[Report Month pre-filled with current system month]
    C --> D[Optional School or Cmd02 Multi School, optional Course Unit or Cmd04 Multi Course Unit, report checkboxes, optional Run at Date and Time]
    D --> E{Cmd01 Return pressed}
    E -- yes --> F[CANCOD = CANCEL, members removed, controller ends, no job submitted]
    E -- no --> G{School and Course Unit valid when entered}
    G -- no --> D
    G -- yes --> H{Month valid: not blank, valid YYYYMM, in year range}
    H -- no --> D
    H -- yes --> I{At least one report marked X, no other marks}
    I -- no --> D
    I -- yes --> J{Run at Date and Time valid when provided}
    J -- no --> D
    J -- yes --> K{Cmd07 Accept pressed}
    K -- no --> D
    K -- yes --> L[Selected store and course unit written to per-run work members]
    L --> M[Controller looks up job queue name from menu option 9322 via MENU16]
    M --> N{Run at Date provided}
    N -- yes --> O[SBMJOB SST889JQ scheduled at entered date and time]
    N -- no --> P[SBMJOB SST889JQ runs immediately on job queue]
    O --> Q[MSGJOBQ notification SST889JQ]
    P --> Q
    Q --> R[Batch SST889JQ creates per-run SGPOST1 WORKFILE WRKSSN members, calls SST890 to populate WRKSSN]
    R --> S{Detail report selected}
    S -- yes --> T[Open WRKSSN1 query file, CALL SST889 writes detail CSV to WORKFILE, close query file]
    T --> U[Build CSV and message stream files, email via SMLFTPC1 if data exists]
    S -- no --> V{Summary report selected}
    V -- yes --> W[CALL SST889J2, own members, WRKSSN2 query file, CALL SST115 writes summary CSV, email if data exists]
    V -- no --> Y[Cleanup]
    U --> V
    W --> Y
    Y --> Z[DLTOVR all, ZAPMBR SGPOST1 WRKSSN WRKDPT WRKDLC, job ends]
```

---

## 6. Decision Logic

### 6.1 SCRN1 Validation Order

| Order | Field / Condition | Check | Failure |
|---|---|---|---|
| 1 | School (entered, not multi) | Exists in TBLSTR (store master) | ERR,1 "School code does not exist." -- *IN21 |
| 2 | Course Unit (entered, not multi) | Exists in SGMCCUL1 (course unit table) | ERR,2 "Course unit does not exist." -- *IN23 |
| 3 | Course Unit (entered, not multi) | The unit's course exists in SGMCCT | ERR,17 "Course code does not exist for course unit selected." -- *IN23 |
| 4 | Report Month | Not zero (blank) | ERR,9 "Report month must not be blank !" -- *IN25 |
| 5 | Report Month | Forms a valid calendar month (SGM525 on the first-day date) | ERR,10 "Report month must be in YYYYMM format." -- *IN25 |
| 6 | Report Month | Within the allowed year range (DAT506) | Validator's own message verbatim -- *IN25 |
| 7 | Report marks | Each box is X or blank | ERR,4 "Please use 'X' only" -- *IN27 and/or *IN28 |
| 8 | Report marks | At least one box is X | ERR,3 "At least one report must be selected." -- *IN27 + *IN28 |
| 9 | Run at pairing | Not (date blank, time given); not (date given, time zero) | ERR,5 (date missing) -- *IN31; ERR,7 (time zero with date) -- *IN32 |
| 10 | Run at Date | Expands to a valid calendar date (DAT505 build + IDATE) | ERR,5 "Invalid Run at Date entered." -- *IN31 |
| 11 | Run at Date | Within the allowed year range (DAT506) | Validator's own message verbatim -- *IN31 |
| 12 | Run at Date | Not earlier than today (DATCHG century/date comparison) | ERR,6 "Run at Date cannot be before Current Date." -- *IN31 |
| 13 | Run at Time | Range 000001-235959 and minutes/seconds each 00-59 (see BR-014 source note on the staged DIV-100/no-MOD decomposition) | ERR,8 "Invalid Run at Time entered." -- *IN32 |
| 14 | Run at Time (same day) | If run-at date is today, later than the current system time | ERR,8 "Invalid Run at Time entered." -- *IN32 |

All validations run on every screen return; highlights (21/23/25/27/28/31/32) are cleared at
the start of each return (SETOF 2123 + per-field SETOF 22/24 for picker modes).

### 6.2 Schedule (Run-at Date / Time) Decision Tree

| Condition | Outcome |
|---|---|
| WWRUND = 0 AND WRUNTM = 0 | GOTO SKIP -- no schedule validation; the job will run immediately |
| WWRUND = 0, WRUNTM <> 0 | ERR,5 (time given without date) -- *IN31 |
| WWRUND <> 0, WRUNTM = 0 | ERR,7 (time zero with date given) -- *IN32 |
| DAT505 builds the 8-digit date (day/month/year + century); IDATE finds it invalid | ERR,5 -- *IN31 |
| DAT506 year-range failure on WWRUND | Validator message into ERROR -- *IN31 |
| DATCHG gives SCHCEN/SCHDAT; run-at earlier than today (century then date compared) | ERR,6 -- *IN31 |
| WRUNTM < 000001 or > 235959, or XMINUT (WRUNTM DIV 100) > 59, or XSECND (copy of whole WRUNTM) > 59 | ERR,8 -- *IN32 (as staged this rejects most valid times -- BR-014 source note) |
| Run-at date is today and WRUNTM < QTIME (current time) | ERR,8 -- *IN32 |
| All pass | Acceptance proceeds (WRTDTA + CANCOD 'ACCEPT  '); controller schedules the job at date/time |

### 6.3 Job Submission (SST888CL)

| Condition | Action |
|---|---|
| CANCOD = 'CANCEL  ' | END1: DLTOVR FILE(*ALL); ZAPMBR WRKDLC; ZAPMBR WRKDPT; end (no job) |
| CANCOD = 'ACCEPT  ' and &XRUNDT = 0 | SCREEN1: SBMJOB SST889JQ PARM(&RPYMC &MSTR &MCRSEU &REP1 &REP2 &MBR1) JOBQ(&RUNQ) -- immediate |
| CANCOD = 'ACCEPT  ' and &XRUNDT <> 0 | SBMJOB SST889JQ (same parameters) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) -- scheduled |
| After either submission | CALL MSGJOBQ 'SST889JQ '; END: DLTOVR FILE(*ALL) |

&RUNQ is resolved before the branch: &CTLQS = 9322 -> MENU16 -> &RUNQ = &CTLQAL.

### 6.4 Batch Routing (SST889JQ)

| Condition | Action |
|---|---|
| Job start | ADDMBR + OVRDBF: SGPOST1, WORKFILE, WRKSSN (SHARE(*YES)); OVRDBF WRKDPT, WRKDLC to &MBR1 |
| (always) | &RPYM = &RPYMC; CALL SST890 PARM(&MSTR &MCRSEU &RPYM) -- populate WRKSSN |
| &REP1 = 'X' | OPNQRYF WRKSSN1 (5 keys); CALL SST889 PARM(&RPYM &TITLE); CLOF; DEV567/DEV584/DEV568 x2; CPYTOIMPF SGPOST1->message file (CRLF), WORKFILE->CSV file (PC-ASCII, LF); MONMSG CPF2817 -> END; MENU55 0200/0214; SMLFTPC1; DLTOVR WORKFILE; ZAPMBR WORKFILE &MBR1 |
| &REP2 = 'X' | CALL SST889J2 PARM(&RPYMC) |
| END | DLTOVR FILE(*ALL); ZAPMBR SGPOST1, WRKSSN, WRKDPT, WRKDLC (*CGIRX and WORKFILE removals commented out) |

### 6.5 Writer Row Logic (SST889)

| Condition | Action |
|---|---|
| WRKSSN member has no records | No header row, no detail rows (the header is written only on the first record read); the job's CPF2817 guard then skips the e-mail for this report |
| First record read | EXCPT ADDRC1: 26-column header row written once to WORKFILE and *CGIRX; indicator 10 set |
| Every record | Per-field copies and chains (TBLSTR, SGMBSE, SSTMOV exit status, SSTMST); GETFEE (dead); CMPHR (No. Of Hrs); EXCPT ADDRC2: 26-column detail row to WORKFILE and *CGIRX; INTDTL re-initialises work fields |
| (any record) | No zero-eligibility test: every record produces a row; no total row; no skip |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Screen displayed (SCRN1) | Cmd01 (Return, *INKA) | Cancelled -- CANCOD 'CANCEL  '; controller removes WRKDLC/WRKDPT members; no job submitted |
| Screen displayed (SCRN1) | Cmd02 (Multi School) | SST632 picker opens; on return the School field is write-protected showing "Multi-selected" (or restored to "(Blank = all authorised schools)"); screen redisplayed |
| Screen displayed (SCRN1) | Cmd04 (Multi Course Unit) | SST633 picker opens; same pattern for the Course Unit field; screen redisplayed |
| Screen displayed (SCRN1) | Any return with a validation failure | Screen redisplayed with ERROR text and the offending field highlight(s) |
| Screen displayed (SCRN1) | Cmd07 (Accept, *INKG), all validations passed | WRTDTA writes the single store / single course unit; CANCOD 'ACCEPT  ' |
| Controller after accept | &XRUNDT = 0 | Immediate SBMJOB SST889JQ on the menu-configured queue |
| Controller after accept | &XRUNDT <> 0 | Scheduled SBMJOB SST889JQ (SCDDATE/SCDTIME) |
| Job submitted | (always) | MSGJOBQ notification 'SST889JQ '; controller ends (DLTOVR FILE(*ALL)) |
| Batch start (SST889JQ) | Per-run members ready | SST890 populates WRKSSN |
| Batch after SST890 | &REP1 = 'X' | Detail branch: WRKSSN1 query file, SST889 writes rows, stream files, e-mail if data present, WORKFILE member removed |
| Batch after SST890 | &REP2 = 'X' | Summary branch: CALL SST889J2 (own members, WRKSSN2, SST115, stream files, e-mail if data present) |
| Either branch | MONMSG CPF2817 (no records in file) | E-mail skipped for that report; flow continues to the other branch (if selected) or END cleanup |
| END (JQ / J2) | -- | DLTOVR FILE(*ALL); ZAPMBR of the per-run members; job ends |

---

## 8. Business Rules

The full Business Rules content below is embedded verbatim from
`SST888-Business-Rules-Wiki.md` (section 4). All 26 rules are reproduced in full.

### BR-001: No Program-Level Authentication; the Sales-Team School Check Is Disabled

**Rule:** The staged controller (SST888CL) and main program (SST888) contain no SGM580 school
user authentication call and no GETUSR group check. A former check (modification 290212,
"Include check for sales team/staff file for user access stores") called SGM527 with the
user number and selected store to test the *SCHUAL staff file; in the staged source that call
and its *SCHUAL chain are commented out, leaving an empty `OUTCDA IFEQ 'Y'` test. The error
"You are not authorised to access this school." (ERR,16) is therefore not reachable in the
staged source.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SST888CL can
  extract for ANY school -- there is no school-scoping restriction in the staged source.
- The empty OUTCDA test means the initial (unknown) value of OUTCDA decides the branch;
  since the check is commented out, whether ERR,16 can ever be shown is Unable to determine
  from source code.

**Source:** SST888CL (no SGM580/GETUSR call anywhere in the 79 lines); SST888 lines 355-368
(the SGM527 call and *SCHUAL chain commented out; live `OUTCDA IFEQ 'Y'` with commented body);
ERR,16 defined in the ERR array.

---

### BR-002: A Single School, If Given, Must Exist in the Store Master

**Rule:** If the user enters a school number (and did not use the multi-school picker), the
number must exist in the TBLSTR store master; if it does, the store name is displayed next to
the field. A blank school means "all authorised schools" (the DSC,2 description).

**Business Impact:**
- Fail: "School code does not exist." is shown and the school field is highlighted.
- The validated store is written to the per-run selection work file (see BR-015).

**Source:** SST888 CHKSTR subroutine lines 337-371 (WTRNUM CHAINTBLSTR 99 -> ERR,1,
indicator 21; on match WTRNAM = STRNAM); DSC,2 text "(Blank = all authorised schools)".

---

### BR-003: Multi-School Selection via the Picker Screen

**Rule:** Pressing Cmd02 (Multi School) opens the SST632 multi-school picker and returns a
flag (MTRNUM). If multi-store is selected, the School field is write-protected, cleared, and
showing "Multi-selected"; otherwise the field returns to the single-entry mode showing
"(Blank = all authorised schools)".

**Business Impact:**
- The picker (SST632) is the only way to select more than one school; when it is used, the
  single school number on the screen is ignored (set to zero) and the extract is unfiltered
  by school at this level (the picker's own selection list is used by the unstaged extractor).
- The exact selection mechanics of SST632 are documented by its own staged source
  (_SUBPROGRAMS\SST632.rpg).

**Source:** SST888 lines 72-86 (*INKB -> CALL SST632 PARM MTRNUM; 'Y' -> WTRNUM=0, SETON 22
write-protect, MOVEL DSC,3 WTRNAM; else SETOF 22, MOVEL DSC,2, MTRNUM='N'); SST632 staged in
_SUBPROGRAMS.

---

### BR-004: A Single Course Unit, If Given, Must Exist and Must Have a Course

**Rule:** If the user enters a course unit number (and did not use the multi-course-unit
picker), the unit must exist in the course unit table (SGMCCUL1) and the unit's course number
must exist in the course master (SGMCCT). If it does, the unit description is displayed next
to the field. A blank course unit means "all" (the DSC,1 description).

**Business Impact:**
- Fail (unit missing): "Course unit does not exist." with the course-unit field highlighted.
- Fail (unit's course missing): "Course code does not exist for course unit selected." with
  the course-unit field highlighted.

**Source:** SST888 CHKCRU subroutine lines 375-399 (WGUSNM CHAINSGMCCUL1 99 -> ERR,2,
indicator 23; SGCNUM CHAINSGMCCT 91 -> ERR,17, indicator 23; on match WGUDSC = SGUDSC).

---

### BR-005: Multi Course Unit Selection via the Picker Screen

**Rule:** Pressing Cmd04 (Multi Course Unit) opens the SST633 multi-course-unit picker and
returns a flag (MCRSEU). If multi-course-unit is selected, the Course Unit field is
write-protected, cleared, and showing "Multi-selected"; otherwise the field returns to the
single-entry mode showing "(Blank = all)".

**Business Impact:**
- The picker (SST633) is the only way to select more than one course unit; the single unit
  number on the screen is ignored when the picker is used.

**Source:** SST888 lines 88-101 (*INKD -> CALL SST633 PARM MCRSEU; 'Y' -> SETON 24 write-
protect, MOVEL DSC,3 WGUDSC; else SETOF 24, MOVEL DSC,1, MCRSEU='N'); SST633 staged in
_SUBPROGRAMS.

---

### BR-006: Report Month Is Mandatory and Pre-Filled With the Current System Month

**Rule:** The Report Month field is pre-filled at startup with the current system month
(year-month). It must not be zero (blank) when the user accepts.

**Business Impact:**
- The user sees the current month by default and can edit it.
- Fail: "Report month must not be blank !" is shown and the month field is highlighted.

**Source:** SST888 INIT lines 434-440 (SYSDAT built from DATE10/DAT507; WRPYM = SYSDAT DIV
100); validation lines 106-110 (WRPYM IFEQ *ZERO -> ERR,9, indicator 25).

---

### BR-007: Report Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is
  highlighted.

**Source:** SST888 lines 111-133 (WRPYM -> TEMMM/TEMDD=01, XYYMM YMD->DMY via DAT507, SGM525
validity check -> ERR,10, indicator 25).

---

### BR-008: Report Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year range
validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim and the month
  field is highlighted.

**Source:** SST888 lines 135-143 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 25, GOTO
START; ERROR text comes back from DAT506).

---

### BR-009: At Least One Report Must Be Selected, and Only 'X' Is a Valid Mark

**Rule:** The user must mark at least one of the two reports with the letter X: "1. Details
By Course, Course Unit, School" (WREP1) and/or "2. Summary By Course Unit, School" (WREP2).
Any value other than X or blank in either box is refused.

**Business Impact:**
- Fail (neither marked): "At least one report must be selected." -- both report fields
  highlighted.
- Fail (invalid mark): "Please use 'X' only" -- the offending report field highlighted.

**Source:** SST888 lines 146-163 (WREP1/WREP2 not in X and space -> ERR,4, indicator 27/28;
both blank -> ERR,3, indicators 27 and 28).

---

### BR-010: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (date given, time zero): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (time given, date blank): "Invalid Run at Date entered."
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SST888 lines 169-180 (WWRUND=0 AND WRUNTM=0 -> GOTO SKIP; WWRUND=0 with time ->
ERR,5) and lines 238-242 (WRUNTM=0 -> ERR,7).

---

### BR-011: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The
system builds the 8-digit date from the entered day-month-year and century, then checks it
with the shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SST888 lines 182-198 (DAT505 builds WRUNDT, IDATE validates -> ERR,5, indicator
31).

---

### BR-012: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is
  highlighted.

**Source:** SST888 lines 202-210 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into ERROR,
indicator 31).

---

### BR-013: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is
  highlighted.

**Source:** SST888 lines 212-234 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE
-> ERR,6, indicator 31).

---

### BR-014: Run-at Time Must Be a Valid, Not-Yet-Passed Time

**Rule:** The run-at time must be a whole value between 000001 and 235959 (hours, minutes,
seconds each valid). If the run-at date is today, the run-at time must also be later than the
current system time.

**Business Impact:**
- Fail (zero time with a date given): "Run at Time can only be 0 if the Run at Date is
  blank."
- Fail (out of range, or minutes or seconds above 59, or same-day time already past):
  "Invalid Run at Time entered."

**Source:** SST888 lines 238-274 (WRUNTM range 0-235959; XMINUT = WRUNTM DIV 100 and XSECND
= copy of whole WRUNTM each checked IFGT 59 -- see the source note below; same-day check
WRUNTM ANDLT QTIME -> ERR,8, indicator 32).

**Source note (time decomposition):** the staged code has no MOD (remainder) operation:
XMINUT receives `WRUNTM DIV 100` (the hour-minute part) and XSECND receives a copy of the
whole 6-digit time. Literally read, the two `IFGT 59` tests reject any run-at time other
than 000001-000059 (00:00:01-00:00:59). The intended behaviour is evident from the variable
names and message text ("hours, minutes, seconds each valid"); the identical pattern exists
in SEN506, SEN522, and SEN530. Whether the staged source is a truncation of the original JDA
check is Unable to determine from source code.

---

### BR-015: The Selected School and Course Unit Are Written to Per-Run Work Files

**Rule:** The selection work members are created while the user is still on the screen: the
controller obtains a unique member name (MBRGET) and adds/overrides members WRKDLC (selected
store) and WRKDPT (selected course unit). On acceptance, if a single store was entered it is
written (update) to the WRKDLC member under Billing Store = the store number; if a single
course unit was entered it is resolved via the course unit table and written to the WRKDPT
member under the unit's number (with department/sub-department/class/sub-class keys zeroed).
If the user cancels, the controller removes the members (ZAPMBR) and clears the overrides.

**Business Impact:**
- The per-run selection is carried into the background job by the member name (passed as a
  parameter), so concurrent users do not interfere with each other.
- In multi-select mode the single-entry values are NOT written (the picker's own list is
  authoritative -- consumed by the unstaged extractor).

**Source:** SST888CL lines 34-38 (MBRGET, ADDMBR/OVRDBF WRKDPT + WRKDLC), 75-77 (cancel
cleanup); SST888 WRTDTA subroutine lines 292-333 (WSTORE/WRKDLC and ASNUM/WRKDPT writes);
WRKDLC/WRKDPT definitions staged in _SUBPROGRAMS.

---

### BR-016: A Single Background Job Produces Both Selected Reports

**Rule:** The controller submits exactly one background job (SST889JQ) for a given request,
passing the month, the multi-store/multi-course-unit flags, the two report flags, and the
work member name. Inside the job, the detail report (flag 1) is produced by SST889 and the
summary report (flag 2) is produced by a nested call to SST889J2, which in turn calls the
unstaged summary writer SST115.

**Business Impact:**
- The user sees a single job name (SST889JQ) in the job queue; one or two CSVs are produced
  depending on the checkboxes.

**Source:** SST888CL lines 59-73 (single SBMJOB SST889JQ with &RPYMC &MSTR &MCRSEU &REP1
&REP2 &MBR1); SST889JQ lines 69-153 (IF &REP1 = 'X' ... CALL SST889; IF &REP2 = 'X' ...
CALL SST889J2).

---

### BR-017: The Detail Extract Is Built From a Per-Run Student Work File

**Rule:** Before the detail report runs, the job calls SST890 (not staged) with the
multi-store flag, multi-course-unit flag, and report month -- presumably to extract the
active student population into the per-run WRKSSN member. The writer (SST889) then reads the
WRKSSN member record by record: the CSV header row is written once before the first record,
and one detail row is written per record. There is no zero-skip eligibility test: every
record in the work file produces a row.

**Business Impact:**
- What "active student" means (filters by report month, school, course unit, and status) is
  implemented in SST890, which is not staged -- the population definition is Unable to
  determine from source code from this module's staged sources.
- The CSV month label is the report month as entered ("Active Student By Coures,Unit,School
  For The Month <YM>" -- note the misspelling "Coures" in the source title).

**Source:** SST889JQ line 65 (CALL SST890 PARM(&MSTR &MCRSEU &RPYM)); SST889 lines 111-211
(READ WRKSSN loop; N10 -> EXCPT ADDRC1 header; per-record EXCPT ADDRC2); line 71 (WTITLE =
TTL,1 + WRPYMC); SST890 not staged.

---

### BR-018: The Summary Extract Uses a Second Writer and Its Own Work Members

**Rule:** If the summary report is selected, SST889JQ calls SST889J2 with the report month.
SST889J2 obtains its OWN unique member name (MBRGET), creates per-run SGPOST1 and WORKFILE
members, opens its own query file over WRKSSN (WRKSSN2, a different key from the detail
query file), calls the unstaged summary writer SST115, builds and e-mails its CSV, and then
cleans up its own members.

**Business Impact:**
- The summary CSV layout and the meaning of the summary key fields (including SSN002, which
  appears only in the summary sort key) are defined in SST115, which is not staged -- Unable
  to determine from source code.
- The detail and summary e-mails are separate deliveries (separate files, separate target
  lookups).

**Source:** SST889JQ lines 151-153 (IF &REP2 = 'X' CALL SST889J2 PARM(&RPYMC)); SST889J2
lines 41-117 (MBRGET &MBR2; ADDMBR/OVRDBF SGPOST1+WORKFILE; OPNQRYF WRKSSN2; CALL SST115;
CPYTOIMPF x2; MENU55; SMLFTPC1; cleanup). SST115 not staged.

---

### BR-019: No E-Mail Is Sent When There Is No Data

**Rule:** After the CSV and message stream files are copied for a report, the job checks for
the message ID CPF2817 ("No records in file"). If it occurs, that report's e-mail delivery is
skipped entirely (both the detail branch and the summary branch have the guard).

**Business Impact:**
- When a report produces no records, no e-mail is sent for that report; processing continues
  to the other report (if selected) and then to cleanup.

**Source:** SST889JQ line 114 (detail branch); SST889J2 line 86 (summary branch); both
MONMSG MSGID(CPF2817) EXEC(GOTO END of the respective program).

---

### BR-020: Each E-Mailed CSV Is Sent via FTP to a Configured Recipient

**Rule:** For each report, the job copies the per-run WORKFILE member to a stream file as a
PC-ASCII, LF-delimited fixed-length CSV, and copies the SGPOST1 member to a stream file as a
CRLF message file. It then looks up two target values from the menu system (option 200 for
the message target, option 214 for the attachment target) via MENU55, and calls SMLFTPC1 to
FTP the CSV attachment to the configured e-mail destination. The menu comment says "option#
200 & 201" but the code reads 0200 and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- SMLFTPC1, the MENU55 targets' meaning, and the exact e-mail mechanics are Unable to
  determine from source code (SMLFTPC1 and the target semantics are not staged).

**Source:** SST889JQ lines 84-112 and 124-146 (detail branch); SST889J2 lines 63-84 and
93-112 (summary branch).

---

### BR-021: The Job Queue Name Comes from the Menu System (Option 9322)

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 9322 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. Note
  this option value (9322) differs from the 8228 used by the enrolment download modules. If
  the menu option value 9322 is missing or empty, the job queue resolution behaviour
  depends on MENU16 -- Unable to determine from source code.

**Source:** SST888CL lines 51-55 (CHGVAR &CTLQS VALUE(9322); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-022: Scheduled vs Immediate Submission

**Rule:** If a run-at date was entered, the job is submitted scheduled at that date and time
(SCDDATE/SCDTIME converted to character form). If no run-at date was entered, the controller
branches to an immediate submission with no schedule.

**Business Impact:**
- Scheduled runs do not start until the given date and time; the user can log off immediately
  after accepting.

**Source:** SST888CL lines 59-67 (IF &XRUNDT *EQ 0 -> GOTO SCREEN1; else SBMJOB with
SCDDATE/SCDTIME) and lines 69-73 (SCREEN1: SBMJOB without schedule).

---

### BR-023: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SST889JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the extract job completes.

**Source:** SST888CL line 65 and line 72 (CALL MSGJOBQ 'SST889JQ ').

---

### BR-024: Keyed Query Files Over the Student Work File Are Opened but Not Used by the Writers

**Rule:** For the detail report, SST889JQ opens a query file (WRKSSN1) over the per-run
WRKSSN member keyed on Course + Course Unit + Store + Class Type + Class Number
(SSNCSM + SSNUSM + SSNSTR + SSNTX2 + SSNCLN) before calling SST889, and closes it
afterwards. For the summary report, SST889J2 opens WRKSSN2 keyed on the same five fields
with one additional field inserted before Class Number -- SSN002 -- so the summary key is
Course + Course Unit + Store + Class Type + SSN002 + Class Number
(SSNCSM + SSNUSM + SSNSTR + SSNTX2 + SSN002 + SSNCLN). The business meaning of the field
SSN002 is Unable to determine from source code. However, both writers declare WRKSSN as a
plain sequential input file and never reference the query file names; the query files are
therefore opened and closed but not used by any staged program in this module.

**Business Impact:**
- No observable business effect in the staged source. The sort keys indicate the INTENDED
  CSV ordering (detail: by course, unit, school, class type, class; summary: by course, unit,
  school, class type, SSN002, class); the actual staged order is the physical order of the
  WRKSSN member produced by SST890. The purpose of the query files is Unable to determine
  from source code (leftover design or an unstaged consumer).
- During job execution temporary query files named WRKSSN1/WRKSSN2 exist on the system.

**Source:** SST889JQ lines 71-74 (OPNQRYF WRKSSN1 ... CALL SST889 ... CLOF); SST889J2 lines
51-54 (OPNQRYF WRKSSN2 ... CALL SST115 ... CLOF); SST889 line 27 (F-spec: FWRKSSN IF E DISK
-- no key, no reference to WRKSSN1).

---

### BR-025: Several Detail CSV Columns Carry Dead Values in the Staged Source

**Rule:** Because several lookups were commented out over the module's life, the staged
detail writer (SST889) produces the following fixed/blank values in the 26-column detail
CSV: Crse Fee and Tuition Fee are always 0 -- the course fee table lookup (SGMCUF) that
would set them is entirely commented out and its gate indicator (68) is never set; Level is
always blank -- it is blanked on every record and the course unit level copy was commented
out; Entry Sts is always blank -- the entry status lookup was commented out (only Exit Sts
is populated from the movement table); Day, StrTime, EndTime, Tchr#, Teacher Name, and Tchr
JDate are always blank/zero -- the per-record assignments that would fill them (the day and
start/end-time copies, and the STCMST teacher-name lookup) are all commented out. The Type
and Unit Description columns are also effectively blank: their only assignment is a dangling
N99 copy of the course unit table fields (SGUTYP / SGUDSC) that runs when the BASE master
chain finds a record, but the course unit chain that would load those fields was commented
out, so the copied value is blank in practice -- see Technical Observations. The
live-valued columns are: Student#, Sch (on store match), Base (on base match), Course,
CrseUnit, Str Date, End Date, Exit Sts (on movement match), BirthDate, Age, Postal, Class#,
Sch#, and No. Of Hrs (computed).

**Business Impact:**
- A recipient of the detail CSV today receives rows in which those columns are
  predictably empty or zero. If the business still expects fees, times, or teacher names,
  the commented-out lookups must be restored.
- "No. Of Hrs" is live but is computed by truncating (end time - start time) to whole
  hours (the minutes are discarded), so it is a coarse measure.

**Source:** SST889 O-spec lines 463-574 (26 live header/detail columns); GETFEE subroutine
lines 215-277 (indicator 68 never set in live code; lookups commented out); lines 147-152
(ZCLVL blanked, level copy commented out, dangling N99 copies of SGUTYP/SGUDSC after the
SGMBSE chain); lines 163-166 (entry status commented out, exit status live); lines 127-128
(Class# and Sch# copies live); lines 203-204 and CMPHR lines 282-306 (No. Of Hrs
computation, DIV 60 H truncation); INTDTL lines 310-347 (per-record initialisation);
commented blocks lines 186-202 (day/teacher) and 222-266 (fee tables).

---

### BR-026: The Legacy *CGIRX Output File Is Still Declared

**Rule:** The detail writer still declares the legacy *CGIRX file (258-byte records) as an
output file in its F-spec, and its O-spec still emits each row to *CGIRX as well as to
WORKFILE. The background job's member management for *CGIRX (ADDMBR, OVRDBF, ZAPMBR) is
commented out, so SST889 writes to the BASE *CGIRX file (whatever member the environment
resolves) on every detail run.

**Business Impact:**
- Every detail run appends/overwrites data in the legacy *CGIRX file outside per-run member
  isolation -- a side effect that is invisible in the menu flow and a migration hazard.
- Whether the live *CGIRX O-spec is intentional is Unable to determine from source code.

**Source:** SST889 lines 37-38 (F-specs: WORKFILE OF 512 and *CGIRX OF 258), 349-350 and
463-464 (O-spec emits to both WORKFILE and *CGIRX for ADDRC1/ADDRC2); SST889JQ lines 53-54
and 158-159 (ADDMBR/OVRDBF *CGIRX and ZAPMBR *CGIRX commented out).

---

## 9. User Stories

The full User Stories content below is embedded from `SST888-User-Stories.md`. All 5 stories
are reproduced in full.

### US-001: Open the Module and Scope It to My Schools

**As a** school administration user,
**I want to** open the Active Student Extract And Download module from the menu and scope the
extract to the school(s) I am interested in -- either a single school number or several via
the multi-school picker,
**so that** the extract covers only the schools I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have a user profile that can reach the Active Student Extract And Download menu
  option, when I select the option, then the selection screen (SCRN1) opens immediately --
  no authentication screen, no access-level prompt (the staged source performs no SGM580 or
  GETUSR check).
- Given I have no authority to run the module, when I select the menu option, then access is
  denied by the menu or by IBM i object authority (the module source performs no check of its
  own).
- Given the screen is open, when I look at it, then the Report Month is already filled in
  with the current system month and I see the school, course unit, two report checkboxes, and
  optional run-at date/time fields.
- Given I type a single school number that exists in the store master and return the screen,
  then the store name is displayed next to the School field.
- Given I type a single school number that does not exist in the store master and return the
  screen, then the system shows "School code does not exist." and highlights the School field.
- Given I press Cmd02 (Multi School), then the multi-school picker opens; if I select one or
  more stores, the School field is write-protected and shows "Multi-selected".
- Given I did NOT use the multi-school picker and leave the School field blank, then the
  extract is unfiltered by school at this level (the field text reads "(Blank = all
  authorised schools)").
- Given the sales-team school check, when I inspect the staged source, then it is commented
  out (BR-001): any user who can reach the menu and run the program can extract for ANY
  school -- there is no per-store restriction in force.

**Business Rules Covered:** BR-001 (no program-level auth; sales-team check disabled),
BR-002 (single school must exist), BR-003 (multi-school picker)

#### User Interface

**Screen:** SCRN1 (SST888FM; green-screen identifier 'SST888' at row 1 col 3; title
'Active Student Extract And Download' at row 2). The School field is at row 4 col 18 (3
digits); the store name displays at col 23. Cmd02 (Multi School) is the picker key; when
multi-selected the field is write-protected. Cmd01 returns to the menu without submitting
anything (the controller removes the per-run selection members).

---

### US-002: Filter by Course Unit and Choose the Report Month

**As a** school administration user,
**I want to** optionally narrow the extract to a course unit (single or several) and to choose
which month's data to extract, with the system rejecting impossible combinations,
**so that** the extract covers exactly the population and period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a single course unit number that exists and whose course exists, when I return
  the screen, then the unit description is displayed next to the Course Unit field.
- Given I type a course unit number that does not exist, when I return the screen, then the
  system shows "Course unit does not exist." and highlights the Course Unit field.
- Given I type a course unit that exists but whose course is not in the course master, when
  I return the screen, then the system shows "Course code does not exist for course unit
  selected." and highlights the Course Unit field.
- Given I press Cmd04 (Multi Course Unit), then the multi-course-unit picker opens; if I
  select one or more units, the Course Unit field is write-protected and shows
  "Multi-selected".
- Given I leave the Report Month blank, when I return the screen, then the system shows
  "Report month must not be blank !" and highlights the month field.
- Given I type a value that is not a real month (for example 202613), when I return the
  screen, then the system shows "Report month must be in YYYYMM format." and highlights the
  month field.
- Given I type a month outside the allowed year range, when I return the screen, then the
  system shows the range error message and highlights the month field.
- Given I leave both report checkboxes unmarked, when I return the screen, then the system
  shows "At least one report must be selected." and highlights both report fields.
- Given I type something other than X (or blank) in a report box, when I return the screen,
  then the system shows "Please use 'X' only" and highlights that report field.
- Given I mark X in at least one report box (1. Details By Course, Course Unit, School and/or
  2. Summary By Course Unit, School) and everything else is valid, then no report-selection
  error is shown.

**Business Rules Covered:** BR-004 (single course unit must exist and have a course), BR-005
(multi course-unit picker), BR-006 (month mandatory, pre-filled), BR-007 (valid year-month),
BR-008 (year range), BR-009 (at least one report, X only)

#### User Interface

**Screen:** SCRN1. The Course Unit field is at row 6 col 18 (8 characters); the unit
description displays at col 28. The Report Month field is at row 8 col 18 (6 digits, YYYYMM)
and opens pre-filled with the current system month. The two report checkboxes are at row 11
(Details) and row 12 (Summary), col 22, each one character; the labels are to their right.
The offending field is highlighted when a validation fails.

---

### US-003: Schedule the Extract for Later

**As a** school administration user,
**I want to** optionally specify a run-at date and time for the extract job, with the system
checking the values are real and not in the past,
**so that** I can prepare the request now and have the extract run automatically later.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then the job is submitted to run
  immediately.
- Given I enter a Run at Date but leave the Run at Time zero, when I return the screen, then
  the system shows "Run at Time can only be 0 if the Run at Date is blank."
- Given I enter a Run at Time but leave the Run at Date blank, when I return the screen, then
  the system shows "Invalid Run at Date entered."
- Given I enter an impossible date (for example 31/02), when I return the screen, then the
  system shows "Invalid Run at Date entered." and highlights the date field.
- Given I enter a date before today, when I return the screen, then the system shows
  "Run at Date cannot be before Current Date." and highlights the date field.
- Given I enter a date outside the allowed year range, when I return the screen, then the
  system shows the range error message and highlights the date field.
- Given I enter a time with minutes or seconds above 59, when I return the screen, then the
  system shows "Invalid Run at Time entered." (Note: as staged, the minutes/seconds checks are
  anomalous and would reject most run-at times -- see BR-014 source note.)
- Given I choose today as the run-at date but a time that has already passed, when I return
  the screen, then the system shows "Invalid Run at Time entered." and highlights the time
  field.
- Given I enter a valid future date and time, then the background job is scheduled to start at
  that date and time.

**Business Rules Covered:** BR-010 (date/time pairing), BR-011 (valid date), BR-012 (year
range), BR-013 (not before today), BR-014 (valid, not-yet-past time), BR-022 (scheduled or
immediate submission)

#### User Interface

**Screen:** SCRN1. Run at Date is at row 16 col 23 (DD/MM/YYYY); Run at Time is at row 18
col 23 (HH:MM:SS). Both are optional. The offending field is highlighted when its validation
fails.

---

### US-004: Have the Detail and/or Summary CSV E-Mailed to Me

**As a** school administration user,
**I want to** select the detail report and/or the summary report and have each CSV assembled
for my chosen scope and month and e-mailed once the job finishes,
**so that** I receive the data without manual file handling.

**Priority:** P0 -- Must Have | **Confidence:** Medium (extractor and email helpers not staged)

#### Acceptance Criteria

- Given I mark the Details report, then the job builds a per-student detail CSV with 26
  columns: Student#, Sch, Base, Course, CrseUnit, Level, Type, Crse Fee, Str Date, Entry
  Sts, End Date, Exit Sts, BirthDate, Age, Postal, Day, StrTime, EndTime, Tchr#, Teacher
  Name, Tchr JDate, Class#, No. Of Hrs, Tuition Fee, Unit Description, and Sch#.
- Given I mark the Summary report, then the job also builds a summary CSV (layout defined by
  the unstaged writer SST115 -- Unable to determine from source code).
- Given a report is selected, then one background job (SST889JQ) is submitted that produces
  the selected report(s); the detail report is written by SST889 and the summary report by a
  nested call to SST889J2.
- Given the detail report runs, then one CSV row is produced per record in the per-run student
  work file (there is no zero-skip test; every extracted student produces a row).
- Given the extracted student's school exists in the store master, then the "Sch" column shows
  the store short name; given the base exists in the base master, then the "Base" column shows
  the base name; given the exit status exists in the movement table, then the "Exit Sts"
  column shows the status text.
- Given I receive the detail CSV today, then several columns are predictably blank or zero
  (Level, Type, Crse Fee, Tuition Fee, Entry Sts, Day, StrTime, EndTime, Tchr#, Teacher
  Name, Tchr JDate, Unit Description) because the lookups that fill them are commented out
  (BR-025); the live-valued columns are Student#, Sch, Base, Course, CrseUnit, Str Date, End
  Date, Exit Sts, BirthDate, Age, Postal, Class#, Sch#, and No. Of Hrs (computed from the
  class start/end times, truncated to whole hours).
- Given a report produces no records, then no e-mail is sent for that report and processing
  moves on (or ends) -- the no-data guard (CPF2817) skips delivery for that report.
- Given records are produced, then the CSV is e-mailed as an attachment to a recipient resolved
  from menu configuration (options 200/214). The exact e-mail mechanics are Unable to
  determine from source code (SMLFTPC1 is not staged).
- Given I select both reports, then I receive two separate e-mails (one per report).

**Business Rules Covered:** BR-015 (selections written to per-run work files), BR-016 (single
background job, both reports), BR-017 (detail built from per-run student work file), BR-018
(summary uses a second writer), BR-019 (no e-mail when no data), BR-020 (CSV e-mailed via
configured target), BR-024 (unused keyed query files), BR-025 (dead detail CSV columns),
BR-026 (legacy *CGIRX output)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07. The
CSV(s) arrive as e-mail attachment(s).

---

### US-005: Be Notified When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background extract job completes,
**so that** I know the extract has finished and whether e-mail(s) were expected.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a valid selection, then ONE background job (named SST889JQ) is
  submitted.
- Given the job is submitted, then a job queue notification message identifying the job as
  "SST889JQ" is sent for me when the job completes.
- Given the target job queue name is maintained in the menu system (option value 9322), then
  the job is placed on that queue without any change to this module. Note this option value
  (9322) differs from the enrolment-download modules, which use 8228.
- Given a run-at date was entered, then the job does not start until that date and time; given
  no run-at date, then the job starts immediately.

**Business Rules Covered:** BR-021 (job queue from menu option 9322), BR-022 (scheduled or
immediate submission), BR-023 (completion notification)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07. The
completion message arrives on the user's job queue.

---

## 9A. Embedded ERD (Business View)

The full ERD content below is embedded from `SST888-ERD.md`. It is reproduced in full:
Entity Overview, the Figure 4 mermaid erDiagram, all Entity Definitions, Relationship
Descriptions, Key Design Notes, and Known Gaps and Migration Notes.

> **Module:** Active Student Extract And Download (SST888CL / SST888 / SST889JQ / SST889J2 / SST889)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SST888FM (DSPF), MENUCTL, MENUPRF, TBLSTR, SGMCCUL1, SGMCCT, SGMBSE, SSTMST, STCMST, SSTMOV, WRKSSN, WRKSSN1/WRKSSN2 (query files), WRKDLC, WRKDPT, WORKFILE, SGPOST1, *CGIRX
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

The interactive part of this module touches control/preference files and two per-run
selection work files (the chosen store and the chosen course unit). The business data flow
lives in the background job: the per-student population is extracted into a per-run work file
(by the unstaged SST890), the detail writer (SST889) resolves names/statuses from several
master tables and writes CSV rows, and the summary writer (the unstaged SST115) produces a
second CSV.

| Business Entity | Physical File | Key | Role in this module | Staged? |
|---|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used to chain User Preference | System |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a 5-digit user number is retrieved but used only in the commented-out sales-team check (BR-001) | CTLSRC (def not staged) |
| System Control | MENUCTL | control key 1 | Screen descriptions (DSC) and footer shown on SCRN1 | CTLSRC |
| Store | TBLSTR | Store Number (STRNUM) | Validates a single school entry (SST888) and resolves the store short name in the CSV (SST889) | Staged (_SUBPROGRAMS) |
| Course Unit | SGMCCUL1 | Course Unit Number | Validates a single course-unit entry and shows its description (SST888); the level/type/description copy in SST889 is commented out | Staged (_SUBPROGRAMS, LF) |
| Course | SGMCCT | Course Number (SGCNUM) | Confirms the selected course unit's course exists (SST888) | Staged (_SUBPROGRAMS) |
| Base | SGMBSE | Base Number | Resolves the base name shown in the CSV "Base" column (SST889) | Staged (_SUBPROGRAMS) |
| Student Master | SSTMST | Student Number (SSNUMB) | Chained by student number to fetch gender and occupation (SST889); both CSV columns removed in 310521 | Staged (_SUBPROGRAMS) |
| Staff/Teacher Master | STCMST | (teacher-number field) | Chained (commented out only) for teacher name/join-date (SST889) | Not staged |
| Student Movement | SSTMOV | Exit Status Code | Resolves the exit status text shown in the CSV "Exit Sts" column (SST889) | Staged (_SUBPROGRAMS) |
| Active Student Extract Record | WRKSSN (per-run member) | (per SST890; query-file keys use SSNCSM/SSNUSM/SSNSTR/SSNTX2/SSNCLN and SSN002) | Per-student extract; populated by the unstaged SST890 and read by the writers | Not staged |
| School Selection | WRKDLC (per-run member) | Billing Store (WSTORE) | Carries the selected single store into the job | Staged (_SUBPROGRAMS; layout is "Delivery Charge Work File") |
| Course Unit Selection | WRKDPT (per-run member) | ASNUM (+ dept/sub-dept/class/sub-class) | Carries the selected single course unit into the job | Staged (_SUBPROGRAMS; layout is "Vendor/Dept/Sub Dept as Key") |
| Extract CSV Output | WORKFILE (per-run member) | -- (512-byte fixed records, sequential) | CSV rows written by SST889 (detail) / SST115 (summary); copied to a stream file and e-mailed | Not staged |
| Download Message | SGPOST1 (per-run member) | -- (not staged) | E-mail message body; copied to a stream file; populator not staged | Not staged |
| Legacy Report File | *CGIRX (base file) | -- (258-byte fixed records) | Legacy output still emitted by SST889; member management commented out (BR-026) | Not staged |
| Work File Query | WRKSSN1 / WRKSSN2 (OPNQRYF) | detail: 5 fields; summary: 6 fields (adds SSN002) | Opened and closed by the jobs around the writer calls; unused by any staged program (BR-024) | Runtime-generated |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves. WRKSSN, WORKFILE,
> SGPOST1, and *CGIRX are not staged as definitions; their attributes are inferred from
> usage in SST889/SST889JQ/SST889J2 and the CPYTOIMPF/O-spec parameters.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string UserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenFooter
    }
    STORE {
        string StoreNumber PK
        string StoreName
        string StoreShortName
    }
    COURSE_UNIT {
        string CourseUnitNumber PK
        string CourseNumber FK
        string UnitDescription
    }
    COURSE {
        string CourseNumber PK
    }
    BASE {
        string BaseNumber PK
        string BaseName
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string GenderCode
        string OccupationCode
    }
    STUDENT_MOVEMENT {
        string ExitStatusCode PK
        string MovementStatus
    }
    ACTIVE_STUDENT_EXTRACT {
        string StudentNumber
        string Course
        string CourseUnit
        string Store
        string StoreBaseNumber
        string Age
        string ExitStatusCode
    }
    EXTRACT_CSV_OUTPUT {
        string CsvRow512 "fixed 512-byte records"
    }
    SCHOOL_SELECTION {
        string SelectedStore "Billing Store"
    }
    COURSE_UNIT_SELECTION {
        string SelectedUnitNumber
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
    COURSE_UNIT ||--o| COURSE : "references its course"
    STORE ||--o{ ACTIVE_STUDENT_EXTRACT : "has zero or more extracted students"
    BASE ||--o{ ACTIVE_STUDENT_EXTRACT : "has zero or more extracted students"
    STUDENT_MASTER ||--o{ ACTIVE_STUDENT_EXTRACT : "holds demographics for extracted students"
    STUDENT_MOVEMENT ||--o{ ACTIVE_STUDENT_EXTRACT : "provides the exit status text"
    ACTIVE_STUDENT_EXTRACT }o--|| EXTRACT_CSV_OUTPUT : "each detail record becomes one CSV row"
```

> **Rendering note:** The Staff/Teacher Master (STCMST), the Download Message (SGPOST1), the
> Legacy Report File (*CGIRX), and the Work File Query files (WRKSSN1/WRKSSN2) have no
> provable relationship to the other entities from the staged source and are therefore
> described in the entity definitions and design notes rather than drawn in the diagram.

### 9A.3 Entity Definitions

#### 9A.3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SST888 reads the
profile name (SDS columns 254-263) to chain the User Preference record. No business
attributes are stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

#### 9A.3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SST888 chains it by user profile
name at startup and retrieves a 5-digit user number (INUSR# = MENUSR when found, 0 when not).
The retrieved value is used only by the commented-out sales-team access check (BR-001); the
staged source never uses it otherwise. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| User Number | Numeric 5,0 (MENUSR, from source usage) | Retrieved at startup; only referenced by the commented-out SGM527 check |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Screen descriptions and footer text for SCRN1. Opened, chained on key 1, and
closed at startup of both SST888 (interactive) and SST889 (batch writer). Source library:
BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char 40 (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Description 1 | (DSC,1) | "(Blank = all)" -- course-unit field text |
| Screen Description 2 | (DSC,2) | "(Blank = all authorised schools)" -- school field text |
| Screen Description 3 | (DSC,3) | "Multi-selected" -- shown when a picker is used |
| Screen Title Footer | Char 78 (CTLSCR) | Bottom-of-screen footer on SCRN1 |

#### 9A.3.4 Store (TBLSTR)

**Purpose:** The store master. SST888 chains it on the entered school number to validate the
school (ERR,1 if missing) and to display the store name; SST889 chains it on the extract
record's store field to resolve the store short name for the CSV "Sch" column. Source
library: BIBASSRC/MMSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Store Number | (STRNUM, key) | 3-digit store code; chain key from the screen (WTRNUM) and from WRKSSN.SSNSTR |
| Store Name | (STRNAM) | Displayed next to the School field on SCRN1 |
| Store Short Name | (STSHRT) | Shown in the detail CSV "Sch" column |

#### 9A.3.5 Course Unit (SGMCCUL1)

**Purpose:** The course unit table. SST888 chains it on the entered course-unit number to
validate the unit (ERR,2 if missing), display its description (SGUDSC), and to confirm the
unit's course number exists in the course master (ERR,17 if not). In SST889 the same chain is
commented out; only dangling N99 references to SGUTYP/SGUDSC remain (so the CSV Level/Type/
description are not populated from it). Source library: BIBASSRC/SCSRC (staged as a logical
file in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Course Unit Number | (chain key, from WGUSNM) | Unit code entered on SCRN1 |
| Unit Number (SGUNUM) | (numeric) | Written to the WRKDPT selection file (ASNUM) |
| Course Number (SGCNUM) | (numeric) | The unit's course; validated against the course master |
| Unit Description (SGUDSC) | Char 40 | Displayed next to the Course Unit field |
| Level (SGULVL) | Char 2 | (copy to CSV commented out in SST889) |
| Type (SGUTYP) | Char 1 | (referenced by a dangling N99 in SST889) |

#### 9A.3.6 Course (SGMCCT)

**Purpose:** The course master. SST888 chains it on the selected course unit's course number
to confirm the course exists (ERR,17 "Course code does not exist for course unit selected."
if missing). Source library: BIBASSRC/SCSRC (staged in _SUBPROGRAMS; UNIQUE key SGCNUM 6,0).
Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Course Number | Numeric 6,0 (SGCNUM, UNIQUE key) | Chain key from the course unit (SGCNUM) |

#### 9A.3.7 Base (SGMBSE)

**Purpose:** The base master. SST889 chains it on the extract record's base number (SSNBNM)
to resolve the base name shown in the CSV "Base" column (ZTBADS). Source library:
BIBASSRC/SCSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Base Number | (chain key, from SSNBNM) | Base code |
| Base Name | (SGBSNM) | 8-char base name shown in the CSV "Base" column |

#### 9A.3.8 Student Master (SSTMST)

**Purpose:** The student master, keyed by Student Number. SST889 chains it on the extract
record's student number (WRKSSN.SSNSNM -> SSTMST.SSNUMB) to fetch the gender code and
occupation code. Both CSV columns were removed in modification 310521, but the fields are
still fetched into work fields (ZTGENC, ZSOCCU) that are no longer written to the CSV. Source
library: BIBASSRC/SCSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Student Number | Numeric 8,0 (SSNUMB, key) | Chain key from WRKSSN.SSNSNM |
| Gender Code | Char 1 (SSGENC) | Fetched to ZTGENC; CSV column removed (310521) |
| Occupation Code | Char 3 (SSOCU) | Fetched to ZSOCCU; CSV column removed (310521) |

#### 9A.3.9 Staff/Teacher Master (STCMST)

**Purpose:** A master file chained, in commented-out code only, on a teacher-number field
(WRKSSN.SSNTCH) to fetch a teacher's name (STFNAM/STLNAM/STONAM, built via ARR004) and join
date (STJDAT) for the detail CSV "Teacher Name"/"Tchr JDate" columns. The chain is commented
out in the staged source, so those columns are never populated. Definition not staged; the
file name's business meaning is inferred from the STxxx name fields and is Unable to
determine from source code whether it is a staff or course-teacher table.

| Field | Type | Business meaning |
|---|---|---|
| (teacher-number key) | (from SSNTCH) | Chain key in the commented-out teacher block |
| Teacher First/Middle/Other Name | (STFNAM/STLNAM/STONAM) | Built into a name via ARR004 (commented) |
| Teacher Join Date | (STJDAT) | (commented) |

#### 9A.3.10 Student Movement (SSTMOV)

**Purpose:** The movement/exit-status table. SST889 chains it on the extract record's exit
status code (SSNETX) to resolve the status text shown in the CSV "Exit Sts" column (ZEXT).
The entry-status chain (by SSNXTX) is commented out, so the "Entry Sts" column is blank.
Source library: BIBASSRC/SCSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Exit Status Code | (chain key, from SSNETX) | Exit status on the extract record |
| Movement Status | Char 3 (SMVSNM) | Shown in the CSV "Exit Sts" column |

#### 9A.3.11 Active Student Extract Record (WRKSSN, per-run member)

**Purpose:** The per-run work file holding one record per active student. SST889JQ creates a
per-run member and overrides WRKSSN to it (shared access); the unstaged SST890 is presumed to
populate it; SST889 (detail) and SST115 (summary) read it. Definition NOT staged -- field
meanings are inferred from usage in SST889 and the OPNQRYF keys.

| Business Field (inferred) | Physical Field | Description |
|---|---|---|
| Student Number | SSNSNM | CSV "Student#"; chain key to the student master |
| Course | SSNCSM | CSV "Course"; first query-file key field |
| Course Unit | SSNUSM | CSV "CrseUnit"; second key field |
| Store | SSNSTR | Chained to the store master; third key field |
| Class Type | SSNTX2 | Fourth key field (replaced the old postal field per 201125) |
| (unnamed field) | SSN002 | Summary-only key field; meaning Unable to determine from source code |
| Class Number | SSNCLN | CSV "Class#" column (live copy); last key field |
| Store Base Number | SSNBNM | Chained to the base master |
| Age | SSN001 | CSV "Age" column |
| Birth Date | SSNASD | CSV "BirthDate" column |
| Course Start Date | SSNCSD | CSV "Str Date" column |
| Course End Date | SSNCED | CSV "End Date" column |
| Exit Status Code | SSNETX | Chained to the movement table (exit status) |
| Postal | SSNTX1 | First 2 characters shown in the CSV "Postal" column |
| Class Start Time | SSNSTH | Feeds the computed "No. Of Hrs" (CMPHR); the direct "StrTime" copy is commented out |
| Class End Time | SSNETH | Feeds the computed "No. Of Hrs" (CMPHR); the direct "EndTime" copy is commented out |
| Day Code | SSNDAY | (CSV assignment commented out) |

#### 9A.3.12 School Selection (WRKDLC, per-run member)

**Purpose:** Per-run selection work file: when a single store is chosen, its number is written
under Billing Store (WSTORE). SST888CL creates the member during the interactive run; SST888
writes it on acceptance (WRTDTA); SST889JQ re-overrides and later removes it. Physical file:
WRKDLC (staged in _SUBPROGRAMS; staged layout is the "Delivery Charge Work File" -- repurposed
here).

| Field | Type | Business meaning |
|---|---|---|
| Selected Store | Numeric 3,0 (WSTORE, key) | The chosen single school number |

#### 9A.3.13 Course Unit Selection (WRKDPT, per-run member)

**Purpose:** Per-run selection work file: when a single course unit is chosen, its unit number
is written under ASNUM with the department/sub-department/class/sub-class keys zeroed. SST888
resolves the unit via the course unit table and writes it (WRTDTA). Physical file: WRKDPT
(staged in _SUBPROGRAMS; staged layout is "Vendor/Dept/Sub Dept as Key").

| Field | Type | Business meaning |
|---|---|---|
| Selected Unit Number | (ASNUM, key) | From the course unit table's unit number (SGUNUM) |
| Department / Sub-Dept / Class / Sub-Class | (IDEPT, ISDEPT, ICLAS, ISCLAS) | Written zero |

#### 9A.3.14 Extract CSV Output (WORKFILE, per-run member)

**Purpose:** The per-run output work file (512-byte fixed records). SST889 writes the detail
CSV rows (one header row plus one row per extracted student); SST115 writes the summary rows.
The job copies the member to a stream file (PC-ASCII, LF-delimited) which is e-mailed as an
attachment. Definition not staged; the detail layout is defined by the O-spec of SST889.

| Field | Type | Business meaning |
|---|---|---|
| CSV Row | Char 512 (fixed) | Quoted, comma-separated columns (26 detail columns per BR-017/BR-025) |

#### 9A.3.15 Download Message (SGPOST1, per-run member)

**Purpose:** Per-run work file holding the e-mail message body. The jobs create and override a
per-run member and copy it to a stream file (CRLF-delimited). Who populates it is Unable to
determine from source code (not written by SST889; presumably SST890 or an unstaged helper).
Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Message Body | (not available) | Text copied to the e-mail message stream file; layout Unable to determine from source code |

#### 9A.3.16 Legacy Report File (*CGIRX)

**Purpose:** A legacy 258-byte fixed output file still declared by SST889 (F-spec + O-spec);
the writer emits every detail row to it in addition to WORKFILE. Member management (ADDMBR/
OVRDBF/ZAPMBR) is commented out in the job, so the BASE file is written directly on every
detail run. Definition not staged; see BR-026.

| Field | Type | Business meaning |
|---|---|---|
| (legacy row) | Char 258 (fixed) | Layout per the SST889 O-spec (external relative to WORKFILE); not a per-run member |

### 9A.4 Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SST888 chains User Preference on the logged-on user profile. If no record exists, the retrieved user number is set to zero. |
| R-002 | System Control | (selection screen / writer) | MENUCTL -> SCRN1 / SST889 | One-to-one, read-only | Confirmed | SST888 and SST889 chain the single System Control record and display its centred name, descriptions, and footer. |
| R-003 | Course Unit | Course | SGMCCUL1 -> SGMCCT | One-to-zero-or-one, application-enforced (chain by course number) | Confirmed | SST888 chains the course master on the selected unit's course number to confirm it exists (ERR,17 if missing). |
| R-004 | Store | Active Student Extract Record | TBLSTR <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by store) | Confirmed (usage) | SST889 chains the store master on each extract record's store field (SSNSTR) to resolve the short name. |
| R-005 | Base | Active Student Extract Record | SGMBSE <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by base number) | Confirmed (usage) | SST889 chains the base master on each extract record's base number (SSNBNM) to resolve the base name. |
| R-006 | Student Master | Active Student Extract Record | SSTMST <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by student number) | Confirmed (usage) | SST889 chains the student master on each extract record's student number (SSNSNM -> SSNUMB) to fetch gender/occupation. |
| R-007 | Student Movement | Active Student Extract Record | SSTMOV <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by exit status) | Confirmed (usage) | SST889 chains the movement table on each extract record's exit status (SSNETX) to resolve the exit-status text. |
| R-008 | Active Student Extract Record | Extract CSV Output | WRKSSN (per-run member) -> WORKFILE (per-run member) | Many-to-one (each detail record produces one CSV row) | Confirmed (usage) | SST889 writes one detail row per WRKSSN record, plus a shared header row. There is no zero-skip test. |
| R-009 | School Selection / Course Unit Selection | background job scope | WRKDLC / WRKDPT (per-run members) | One-to-one per run | Confirmed | The chosen single store and course unit are written to per-run members and carried into the job by member name (passed as a parameter). |
| R-010 | Extract CSV Output | Download Message | WORKFILE <-> SGPOST1 | -- | Unable to determine | Both feed the e-mail (attachment and body), but no field-level relationship is provable from the staged source. |
| R-011 | Work File Query | Active Student Extract Record | WRKSSN1 / WRKSSN2 over WRKSSN (per-run member) | Query file view over the work file | Confirmed (unused) | SST889JQ opens WRKSSN1 (5 keys) and SST889J2 opens WRKSSN2 (6 keys, adds SSN002) around the writer calls and closes them after; no staged program performs a keyed read through them (BR-024). |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Per-run work members isolate concurrent runs | SST888CL creates WRKDLC/WRKDPT members during the interactive run; SST889JQ creates SGPOST1/WORKFILE/WRKSSN members for the job and re-overrides WRKDLC/WRKDPT. All overrides are cleared (DLTOVR FILE(*ALL)) and the members removed (ZAPMBR) at the end. The JQ-level WORKFILE removal is commented out (see BR-026 note below); the detail branch removes its own WORKFILE member. |
| WRKDLC/WRKDPT are repurposed layouts | WRKDLC is the "Delivery Charge Work File" and WRKDPT is the "Vendor/Dept/Sub Dept as Key" layout; this module reuses a single key field of each to carry the selected store / course unit. |
| No locking in the interactive part | SST888 performs no update on any business file; it chains the masters read-only. WRKDLC/WRKDPT per-run members are the only files it writes (UNLCK used after the multi-school picker). |
| WRKSSN1/WRKSSN2 query files unused by staged programs | Both are opened and closed every run but no staged program reads through them (the writers read WRKSSN sequentially). The keys indicate the intended sort order; the purpose of the query files is Unable to determine from source code. |
| MENUPRF user number unused | The retrieved 5-digit user number is referenced only by the commented-out SGM527 sales-team check. |
| Legacy *CGIRX written every detail run | SST889 still emits each detail row to the base *CGIRX file (member management commented out), a side effect outside per-run isolation (BR-026). |
| File definitions missing from staging | MENUPRF, WRKSSN, WORKFILE, SGPOST1, STCMST, and *CGIRX definitions are not staged; TBLSTR, SGMCCUL1, SGMCCT, SGMBSE, SSTMST, SSTMOV, WRKDLC, WRKDPT, SGMCLS, and SGMCUF definitions are staged in _SUBPROGRAMS. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| WRKSSN populator not staged | SST890 fills the per-run WRKSSN member (defines "active student" for the month/school/unit); it is not staged. | The source data and population filters for every CSV value cannot be confirmed |
| Summary writer not staged | SST115 writes the summary CSV and uses its own WRKSSN2 key (adds SSN002); it is not staged. | The summary CSV layout and the meaning of SSN002 are Unable to determine from source code |
| Email / CSV helpers not staged | DEV567, DEV584, DEV568, SMLFTPC1 are absent; recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour is Unable to determine from source code |
| WORKFILE / SGPOST1 / STCMST / *CGIRX definitions not staged | Only the SST889 O-spec (512-byte detail rows, 258-byte *CGIRX rows) and the CPYTOIMPF parameters prove the output shape. | ERD attributes for the output/message/legacy files are limited to what usage proves |
| Dead detail CSV columns | Several detail columns (Level, Type, Crse Fee, Tuition Fee, Entry Sts, Day, StrTime, EndTime, Tchr#, Teacher Name, Tchr JDate, Unit Description) are blank/zero because their lookups are commented out (BR-025). | Migration must decide to restore the lookups or drop the columns |
| Unused keyed query files | WRKSSN1/WRKSSN2 are opened and closed every run but no staged program uses them (BR-024). | Migration should decide whether the keyed access is intended or remove it |
| Legacy *CGIRX output | The base file is written on every detail run outside per-run isolation (BR-026). | A storage/side-effect hazard for migration |
| No database-level integrity | As with the rest of this system, all relationships are application-enforced only. | Migration must re-implement any checks in the target |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School (accept) | Must exist in the store master (when entered and not multi-selected) | "School code does not exist." -- school highlighted |
| V-002 | SCRN1 | Course Unit (accept) | Must exist in the course unit table (when entered and not multi-selected) | "Course unit does not exist." -- course unit highlighted |
| V-003 | SCRN1 | Course Unit (accept) | The unit's course must exist in the course master | "Course code does not exist for course unit selected." -- course unit highlighted |
| V-004 | SCRN1 | Report Month (accept) | Must not be blank (zero) -- pre-filled with current month | "Report month must not be blank !" -- month highlighted |
| V-005 | SCRN1 | Report Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-006 | SCRN1 | Report Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-007 | SCRN1 | Report checkboxes | At least one report must be marked; only X or blank is a valid mark | "At least one report must be selected." / "Please use 'X' only" -- report field(s) highlighted |
| V-008 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-009 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-010 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-011 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-012 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 (see BR-014 source note) | "Invalid Run at Time entered." -- time highlighted |
| V-013 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until
the user either cancels (Cmd01) or presses Cmd07 with everything valid.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Download Selection | The user's request: scope (school, course unit), report month, report marks, optional schedule | WTRNUM, WGUSNM, WRPYM, WREP1, WREP2, WWRUND, WRUNTM, MTRNUM, MCRSEU | SST888FM (SCRN1) | Validated by SST888; carried to SST888CL as parameters; single store/unit written to WRKDLC/WRKDPT |
| System Control | Screen descriptions and footer | CTLCTR, CTLSCR, DSC,1..3 | MENUCTL | Chained at startup (SST888 screen; SST889 writer init) |
| User Preference | Per-profile settings including a user number | 5-digit user number (key = profile) | MENUPRF | Chained at startup (SST888); result used only by the commented-out sales-team check |
| Store | Store master record | STRNUM, STRNAM, STSHRT | TBLSTR | Chained by SST888 (validation) and SST889 (CSV "Sch") |
| Course Unit | Course unit table record | unit number, SGCNUM, SGUDSC, SGULVL, SGUTYP | SGMCCUL1 | Chained by SST888 (validation); chain in SST889 commented out |
| Course | Course master record | SGCNUM | SGMCCT | Chained by SST888 (course existence check) |
| Base | Base master record | base number, SGBSNM | SGMBSE | Chained by SST889 (CSV "Base") |
| Student Master | Per-student demographics | SSNUMB, SSGENC, SSOCCU | SSTMST | Chained by SST889 (work fields only; CSV columns removed 310521) |
| Student Movement | Exit status text | exit status code, SMVSNM | SSTMOV | Chained by SST889 (CSV "Exit Sts") |
| Active Student Extract Record | One record per extracted student (17+ physical fields) | SSNSNM, SSNCSM, SSNUSM, SSNSTR, SSNTX2, SSN002, SSNCLN, SSNBNM, SSN001, SSNASD, SSNCSD, SSNCED, SSNETX, SSNTX1, SSNSTH, SSNETH, SSNDAY | WRKSSN (per-run member) | Populated by SST890 (not staged); scanned sequentially by SST889/SST115 |
| School Selection / Course Unit Selection | Per-run single-selection carriers | WSTORE / ASNUM (+ zeroed dept keys) | WRKDLC / WRKDPT (per-run members) | Written by SST888 (WRTDTA); consumed by the unstaged extractor |
| Detail CSV Output | 26-column detail rows | per section 15 | WORKFILE (per-run member) + *CGIRX (base file) | Written by SST889; copied and e-mailed by SST889JQ |
| Summary CSV Output | Summary rows | (SST115 layout) | WORKFILE (per-run member) | Written by SST115 (not staged); copied and e-mailed by SST889J2 |
| Download Message | E-mail message body | (not available) | SGPOST1 (per-run member) | Copied by the jobs; populated by an unstaged program |

---

## 12. Database Analysis

### 12.1 SST888FM -- Display File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Screen Identifier | (literal) | -- | -- | 'SST888' at row 1 col 3, WHITE |
| System Name Centred | CTLCTR | Char 40 | -- | Row 1 col 20, Reverse Image WHITE, from MENUCTL |
| System Date (with century) | SCDATE | Numeric 8,0 | -- | Row 1 col 71, EDTWRD('  /  /    '), YELLOW underline |
| Current Time | TIME | -- | -- | Row 2 col 71, HIGHLIGHT YELLOW underline |
| Screen Title | TITLE | Char 40 | -- | Row 2 col 20, Reverse Image WHITE ('Active Student Extract And Download' from TTL,1) |
| School | WTRNUM | Numeric 3,0 | -- | Row 4 col 18, EDTCDE(Z); *IN21 RI+cursor; *IN22 ND+position (multi mode); N22 underline |
| School Name | WTRNAM | Char 40 | -- | Row 4 col 23, output; N22 underline; holds store name or DSC text |
| Course Unit | WGUSNM | Char 8 | -- | Row 6 col 18; *IN23 RI+cursor; *IN24 ND+position (multi mode); N24 underline |
| Unit Description | WGUDSC | Char 40 | -- | Row 6 col 28, YELLOW; holds unit description or DSC text |
| Report Month | WRPYM | Numeric 6,0 | -- | Row 8 col 18, EDTCDE(4); *IN25 RI+cursor+underline |
| Report Mark 1 (Details) | WREP1 | Char 1 | -- | Row 11 col 22, underline; *IN27 RI+cursor; label '1. Details By Course, Course Unit, School' at row 11 col 25 (GREEN) |
| Report Mark 2 (Summary) | WREP2 | Char 1 | -- | Row 12 col 22, underline; *IN28 RI+cursor; label '2. Summary By Course Unit, School' at row 12 col 25 (GREEN) |
| Run at Date | WWRUND | Numeric 8,0 | -- | Row 16 col 23, EDTWRD('  /  /    '); *IN31 RI+underline+cursor |
| Run at Time | WRUNTM | Numeric 6,0 | -- | Row 18 col 23, EDTWRD('  :  :  '); *IN32 RI+underline+cursor |
| Error Message | ERROR | Char 60 | -- | Row 21 col 10, HIGHLIGHT RED (file-level MSGLOC(24)) |
| Screen Footer | CTLSCR | Char 78 | -- | Row 22 col 2, WHITE, from MENUCTL |

### 12.2 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Char 40 | key 1 (single record) | Screen top-of-page centred name |
| Screen Footer | CTLSCR | Char 78 | -- | Screen bottom-of-page footer |
| Screen Descriptions | DSC,1 / DSC,2 / DSC,3 | Char | -- | "(Blank = all)" / "(Blank = all authorised schools)" / "Multi-selected" |

### 12.3 MENUPRF -- User Preference File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile Name | (key) | Char | key 1 | Chain key -- logged-on IBM i user profile |
| User Number | (5 digits from source usage) | Numeric 5,0 | -- | Retrieved at startup (INUSR#); used only by the commented-out SGM527 check. File definition not staged -- field name inferred from usage only. |

### 12.4 TBLSTR -- Store Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | (STRNUM) | Numeric 3,0 | key | Chain key from WTRNUM (SST888) and SSNSTR (SST889) |
| Store Name | (STRNAM) | Char 30 | -- | Displayed on SCRN1 (WTRNAM) |
| Store Short Name | (STSHRT) | Char 8 | -- | CSV "Sch" column (ZTSHRT) |

(Definition staged in `_SUBPROGRAMS`; source library BIBASSRC/MMSRC.)

### 12.5 SGMCCUL1 -- Course Unit Table

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (chain key, from WGUSNM) | Char 8 | key (logical file) | Unit code |
| Unit Number | SGUNUM | (numeric) | -- | Written to WRKDPT.ASNUM (WRTDTA) |
| Course Number | SGCNUM | (numeric) | -- | Validated against SGMCCT (ERR,17) |
| Unit Description | SGUDSC | Char 40 | -- | Displayed on SCRN1; dangling N99 copy in SST889 |
| Level / Type | SGULVL / SGUTYP | Char 2 / Char 1 | -- | Dangling N99 copies in SST889 (never loaded) |

(Staged as a logical file in `_SUBPROGRAMS`.)

### 12.6 SGMCCT -- Course Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Numeric 6,0 | UNIQUE key | Chain key from the course unit (SGCNUM) |

(Definition staged in `_SUBPROGRAMS`, "Course Master File".)

### 12.7 SGMBSE -- Base Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (chain key, from SSNBNM) | -- | key | Base code on the extract record |
| Base Name | SGBSNM | Char 8 | -- | CSV "Base" column (ZTBADS) |

(Definition staged in `_SUBPROGRAMS`.)

### 12.8 SSTMST -- Student Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | SSNUMB | Numeric 8,0 | key | Chain key from WRKSSN.SSNSNM |
| Gender Code | SSGENC | Char 1 | -- | Fetched to ZTGENC; CSV column removed (310521) |
| Occupation Code | SSOCCU | Char 3 | -- | Fetched to ZSOCCU; CSV column removed (310521) |

(Definition staged in `_SUBPROGRAMS`.)

### 12.9 SSTMOV -- Student Movement File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exit Status Code | (chain key, from SSNETX) | -- | key | Exit status on the extract record |
| Movement Status | SMVSNM | Char 3 | -- | CSV "Exit Sts" column (ZEXT) |

(Definition staged in `_SUBPROGRAMS`. The entry-status chain (SSNXTX) is commented out.)

### 12.10 WRKSSN -- Active Student Extract Work File

| Business Field Name (inferred) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (17+ fields per 9A.3.11) | SSNSNM, SSNCSM, SSNUSM, SSNSTR, SSNTX2, SSN002, SSNCLN, SSNBNM, SSN001, SSNASD, SSNCSD, SSNCED, SSNETX, SSNTX1, SSNSTH, SSNETH, SSNDAY | (mixed) | (per SST890) | Per-run member; SHARE(*YES) in the job; populated by SST890 (not staged); definition not staged |

### 12.11 WRKDLC / WRKDPT -- Selection Work Files

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Selected Store | WSTORE | Numeric 3,0 | WRKDLC key | WRKDLC staged layout is "Delivery Charge Work File" -- repurposed |
| Selected Unit Number | ASNUM | (numeric) | WRKDPT key | WRKDPT staged layout is "Vendor/Dept/Sub Dept as Key" -- repurposed |
| Department / Sub-Dept / Class / Sub-Class | IDEPT, ISDEPT, ICLAS, ISCLAS | -- | WRKDPT key | Written zero by WRTDTA |

(Both definitions staged in `_SUBPROGRAMS`; per-run members created by SST888CL.)

### 12.12 WORKFILE / SGPOST1 / WRKSSN1 / WRKSSN2 / *CGIRX

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| CSV Row | (whole record) | Char 512 fixed | -- | WORKFILE (per-run member); written by SST889 (detail) / SST115 (summary); layout per the SST889 O-spec; definition not staged |
| Message Body | (whole record) | -- | -- | SGPOST1 (per-run member); definition not staged; contents Unable to determine from source code |
| (query file) | SSNCSM+SSNUSM+SSNSTR+SSNTX2+SSNCLN | -- | keyed (OPNQRYF) | WRKSSN1; opened/closed by SST889JQ; unused by staged programs (BR-024) |
| (query file) | SSNCSM+SSNUSM+SSNSTR+SSNTX2+SSN002+SSNCLN | -- | keyed (OPNQRYF) | WRKSSN2; opened/closed by SST889J2; unused by staged programs (BR-024) |
| (legacy row) | (whole record) | Char 258 fixed | -- | *CGIRX (base file, not a per-run member); still emitted by SST889 (BR-026); definition not staged |

### 12.13 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, definitions, relationships, design notes) is embedded in
section 9A above and reproduced there in full; the mermaid erDiagram source is in section
9A.2.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Controller start | None | SST888CL initialises parameters; MBRGET; ADDMBR/OVRDBF WRKDPT+WRKDLC | Per-run selection members; parameters to SST888 |
| SST888 init | User profile (*USRID), system clock | MENUCTL chain; MENUPRF chain; INIT (DATE10/DATGET/DATCHG/DAT507); WRPYM = current year-month | Screen title, header/footer, pre-filled month |
| SCRN1 display | (none) | EXFMT SCRN1 | User enters scope, month, report marks, optional schedule |
| Picker (optional) | Cmd02 / Cmd04 | CALL SST632 / SST633 | MTRNUM / MCRSEU multi-select flags |
| Validation | WTRNUM, WGUSNM, WRPYM, WREP1, WREP2, WWRUND, WRUNTM | CHKSTR (TBLSTR); CHKCRU (SGMCCUL1 + SGMCCT); SGM525/DAT506 (month); DAT505/IDATE/DAT506/DATCHG (schedule) | Errors + highlights, or pass |
| Accept | Valid selection | WRTDTA: WRKDLC.WSTORE = store; WRKDPT.ASNUM = unit (dept keys zero) | CANCOD 'ACCEPT  '; selections in per-run members |
| Queue lookup | Menu option value 9322 | MENU16 | Job queue name (&RUNQ) |
| Job submission | Month (char), scope flags, report flags, member name | SBMJOB SST889JQ (scheduled or immediate) | Background job on the menu queue |
| Notification | Job identifier 'SST889JQ' | MSGJOBQ | Job queue message to the user |
| Job work members | &MBR1 | ADDMBR + OVRDBF SGPOST1/WORKFILE/WRKSSN; OVRDBF WRKDPT/WRKDLC | Per-run output + extract members |
| Population extraction | &MSTR, &MCRSEU, &RPYM | SST890 (Not found) | Per-run WRKSSN member filled |
| Detail CSV write | Per-run WRKSSN member, &RPYM, &TITLE, TBLSTR, SGMBSE, SSTMOV, SSTMST, MENUCTL | SST889 sequential scan + chains + compute + write | Per-run WORKFILE member (26-column rows); title string; *CGIRX legacy rows |
| Stream files (detail) | Per-run members, title | DEV567/DEV584/DEV568 (Not found) + CPYTOIMPF x2 | CSV stream file (PC-ASCII, LF); message stream file (CRLF) |
| E-mail (conditional, detail) | Stream files, MENU55 targets 200/214 | SMLFTPC1 (Not found) | E-mail with CSV attachment (skipped on CPF2817) |
| Summary branch | &RPYMC | SST889J2: own members (MBR2), OPNQRYF WRKSSN2, SST115 (Not found), stream files, e-mail | Second CSV e-mail (skipped on CPF2817) |
| Cleanup | Member name(s) | DLTOVR FILE(*ALL); ZAPMBR SGPOST1/WRKSSN/WRKDPT/WRKDLC (JQ); ZAPMBR SGPOST1/WORKFILE (J2) | Overrides cleared; per-run members removed |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Active Student Extract And Download Selection (SST888FM, record format: SCRN1)

**Screen identifier:** `SST888` (row 1, col 3, WHITE)
**Title:** `Active Student Extract And Download` (row 2, col 20, Reverse Image WHITE; from
SST888 TTL,1)
**Screen size:** 24 rows x 80 columns, DS3
**File keywords:** CHGINPDFT(CS), MSGLOC(24), PRINT, CF01, CF02, CF04, CF07
**SCRN1 keywords:** KEEP, BLINK
**DDS-level TEXT (stale):** 'Event performance reporting selection screen' -- a carried-over
description; the actual screen is the active student extract selection screen.

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'SST888' | Literal | Program identifier, WHITE |
| 1 | 20 | CTLCTR (40A) | Output | System name centred, Reverse Image WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | EDTWRD('  /  /    '), YELLOW underline |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | HIGHLIGHT YELLOW underline |
| 2 | 20 | TITLE (40A) | Output | Screen title, Reverse Image WHITE |
| 4 | 3 | 'School......:' | Literal | WHITE |
| 4 | 18 | WTRNUM (3Y,0) | Input/Output | EDTCDE(Z); *IN21: RI+cursor; *IN22: ND+position; N22: underline |
| 4 | 23 | WTRNAM (40A) | Output | Store name or DSC text; N22: underline |
| 6 | 3 | 'Course Unit.:' | Literal | WHITE |
| 6 | 18 | WGUSNM (8A) | Input/Output | *IN23: RI+cursor; *IN24: ND+position; N24: underline |
| 6 | 28 | WGUDSC (40A) | Output | YELLOW; unit description or DSC text |
| 8 | 3 | 'Report Month:' | Literal | WHITE |
| 8 | 18 | WRPYM (6Y,0) | Input/Output | EDTCDE(4); *IN25: RI+cursor+underline |
| 8 | 25 | '(YYYYMM)' | Literal | WHITE |
| 10 | 3 | 'Report(s) Include:' | Literal | WHITE |
| 11 | 22 | WREP1 (1A) | Input/Output | Underline; *IN27: RI+cursor |
| 11 | 25 | '1. Details By Course, Course Unit, School' | Literal | GREEN |
| 12 | 22 | WREP2 (1A) | Input/Output | Underline; *IN28: RI+cursor |
| 12 | 25 | '2. Summary By Course Unit, School' | Literal | GREEN |
| 16 | 3 | 'Run at Date.......:' | Literal | WHITE |
| 16 | 23 | WWRUND (8Y,0) | Input/Output | EDTWRD('  /  /    '); *IN31: RI+underline+cursor |
| 16 | 35 | '(DD/MM/YYYY)' | Literal | WHITE |
| 18 | 3 | 'Run at Time.......:' | Literal | WHITE |
| 18 | 23 | WRUNTM (6Y,0) | Input/Output | EDTWRD('  :  :  '); *IN32: RI+underline+cursor |
| 18 | 35 | '(HH:MM:SS)' | Literal | WHITE |
| 21 | 10 | ERROR (60A) | Output | HIGHLIGHT RED |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer from MENUCTL, WHITE |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 26 | 'Cmd 04 = Multi Course Unit' | Literal | WHITE |
| 23 | 54 | 'Cmd 07 = Accept Selections' | Literal | PINK |
| 24 | 2 | 'Cmd 02 = Multi School' | Literal | WHITE |

#### SCRN1 Command Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | *INKA | Return to menu -- CANCOD 'CANCEL  '; no job submitted (controller removes members) |
| CF02 | *INKB | Multi School -- CALL SST632 PARM(MTRNUM); write-protect/show "Multi-selected" when used |
| CF04 | *INKD | Multi Course Unit -- CALL SST633 PARM(MCRSEU); write-protect/show "Multi-selected" when used |
| CF07 | *INKG | Accept Selections -- all validations pass -> WRTDTA + CANCOD 'ACCEPT  '; job submitted by SST888CL |

#### SCRN1 Error Highlights

| Indicator | Field Highlighted | Triggered by |
|---|---|---|
| *IN21 | WTRNUM (School) | ERR,1 (school not in store master) |
| *IN22 | WTRNUM (hidden + position), WTRNAM (underline) | Multi-school picker mode (not an error) |
| *IN23 | WGUSNM (Course Unit) | ERR,2 / ERR,17 |
| *IN24 | WGUSNM (hidden + position) | Multi-course-unit picker mode (not an error) |
| *IN25 | WRPYM (Report Month) | ERR,9 / ERR,10 / DAT506 month year-range failure |
| *IN27 | WREP1 (Details report) | ERR,4 (invalid mark) / ERR,3 (neither selected) |
| *IN28 | WREP2 (Summary report) | ERR,4 / ERR,3 |
| *IN31 | WWRUND (Run at Date) | ERR,5 (incl. time-without-date pairing) / ERR,6 / DAT506 date year-range failure |
| *IN32 | WRUNTM (Run at Time) | ERR,7 (zero time with date) / ERR,8 (range, min/sec, same-day past) |

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Per-Student Detail CSV | SST889 (written), SST889JQ (e-mailed) | When WREP1 = 'X' | Background CSV e-mailed as attachment | 512-byte fixed rows; 26 columns; one header row + one row per WRKSSN record; also emitted to legacy *CGIRX (258-byte rows) |
| Summary CSV | SST115 (written, not staged), SST889J2 (e-mailed) | When WREP2 = 'X' | Background CSV e-mailed as attachment | Layout and content Unable to determine from source code (SST115 not staged); WRKSSN2 sort key adds SSN002 |

Detail CSV column layout (from the SST889 O-spec ADDRC1 header / ADDRC2 detail rows, 26
columns, quoted comma-separated):

| # | Column (header, position) | Detail-row source (position) |
|---|---|---|
| 1 | Student# (col 10) | ZSTUDN (col 9) = WRKSSN.SSNSNM |
| 2 | Sch (col 17) | ZTSHRT (col 21) = TBLSTR store short name on store match; blank otherwise |
| 3 | Base (col 26) | ZTBADS (col 33) = SGMBSE base name on base match; blank otherwise |
| 4 | Course (col 36) | ZCRSE (col 45) = WRKSSN.SSNCSM |
| 5 | CrseUnit (col 48) | ZCRSEU (col 57) = WRKSSN.SSNUSM |
| 6 | Level (col 57) | ZCLVL (col 63) = always blank (blanks every record; level copy commented out) |
| 7 | Type (col 65) | ZCTYP (col 68) = SGUTYP via dangling N99 (never loaded -- effectively blank; BR-025) |
| 8 | Crse Fee (col 77) | ZCFEE P (col 80) = always 0 (GETFEE gate indicator 68 never set) |
| 9 | Str Date (col 90) | ZSTRDTP (col 93) = WRKSSN.SSNCSD (course start date) |
| 10 | Entry Sts (col 103) | ZENT (col 100) = always blank (entry-status chain commented out) |
| 11 | End Date (col 116) | ZENDDTP (col 113) = WRKSSN.SSNCED (course end date) |
| 12 | Exit Sts (col 129) | ZEXT (col 120) = SSTMOV status text on exit-status match; blank otherwise |
| 13 | BirthDate (col 142) | ZSBDDTP (col 133) = WRKSSN.SSNASD |
| 14 | Age (col 150) | ZTAGENP (col 144) = WRKSSN.SSN001 |
| 15 | Postal (col 160) | ZPOST2 (col 151) = first 2 characters of WRKSSN.SSNTX1 |
| 16 | Day (col 167) | ZDAY (col 156) = always blank (day copy commented out) |
| 17 | StrTime (col 179) | ZSTRH P (col 165) = 0/blank (copy commented out; initialisation also commented) |
| 18 | EndTime (col 190) | ZENDH P (col 174) = 0/blank (copy commented out) |
| 19 | Tchr# (col 200) | ZTCHR P (col 183) = 0 (teacher block commented out) |
| 20 | Teacher Name (col 217) | ZTCHM (col 228) = always blank (STCMST lookup commented out) |
| 21 | Tchr JDate (col 232) | ZJTDT P (col 241) = 0 (teacher block commented out) |
| 22 | Class# (col 258) | ZCLSN P (col 259) = WRKSSN.SSNCLN (live copy) |
| 23 | No. Of Hrs (col 272) | ZTOTH P (col 267) = CMPHR: (end time - start time) in minutes, DIV 60 H (whole hours, truncated) |
| 24 | Tuition Fee (col 287) | ZTUTF P (col 279) = always 0 (GETFEE gate indicator 68 never set) |
| 25 | Unit Description (col 307) | ZUDSC (col 323) = SGUDSC via dangling N99 (never loaded -- effectively blank; BR-025) |
| 26 | Sch# (col 315) | ZSCH# P (col 330) = WRKSSN.SSNSTR (live copy) |

Commented-out header columns (not emitted): 'Gender' (col 99), 'Race' (col 130),
'P/NP/Sat/Sun' (col 248), 'Occ' (col 213), 'Occupation' (col 244).

Row types: one column-header row (ADDRC1, written once before the first record), then one
detail row (ADDRC2) per WRKSSN record. No title row inside the CSV (the WTITLE string
"Active Student By Coures,Unit,School For The Month <YM>" -- note the misspelling "Coures"
-- is passed back to the job for stream-file naming and e-mail text via DEV567/DEV584), and
no total row. Both ADDRC1 and ADDRC2 emit to WORKFILE and *CGIRX. No printer file (PRTF)
members are staged; delivery is by e-mail attachment.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SST888 | SST888CL | Selection screen (8 parameters) | Available (staged in this module folder) |
| SST889JQ | SST888CL (SBMJOB) | Background extract job (6 parameters) | Available (staged in this module folder) |
| SST889J2 | SST889JQ | Summary report sub-job (1 parameter) | Available (staged in this module folder) |
| SST889 | SST889JQ | Detail CSV writer (2 parameters) | Available (staged in this module folder) |
| SST890 | SST889JQ | Populate WRKSSN with the active student population | Not found |
| SST115 | SST889J2 | Summary CSV writer | Not found |
| SST632 | SST888 (CF02) | Multi-school picker screen | Available (staged in _SUBPROGRAMS) |
| SST633 | SST888 (CF04) | Multi-course-unit picker screen | Available (staged in _SUBPROGRAMS) |
| SST891 | SST889JQ (call commented out) | Former CSV preparation helper | Not found (call commented out) |
| SGM527 | SST888 (call commented out) | Sales-team school access check | Available (staged in _SUBPROGRAMS) -- NOT called |
| DEV567 | SST889JQ, SST889J2 | Build/prepare CSV | Not found |
| DEV584 | SST889JQ, SST889J2 | Retrieve e-mail/message text | Not found |
| DEV568 | SST889JQ, SST889J2 (x2 each) | Build document/stream-file names | Not found |
| SMLFTPC1 | SST889JQ, SST889J2 | FTP CSV attachment to e-mail destination | Not found |
| SMLFTPCL | SST889JQ (call commented out) | Former FTP helper | Not found (call commented out) |
| MBRGET | SST888CL, SST889J2 | Get next available work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST888CL (x2), SST889JQ (x3), SST889J2 (x2) | Add per-run member to work file | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST888CL (x2), SST889JQ (x4 live + x2 commented), SST889J2 (x2) | Remove per-run work member | Available (staged in _SUBPROGRAMS) |
| MENU16 | SST888CL | Menu option value lookup (job queue name, option 9322) | Available (CTLSRC) |
| MENU55 | SST889JQ (x2), SST889J2 (x2) | Menu option value lookup (e-mail targets, options 200/214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | SST888CL (x2 call sites) | Job queue completion notification | Available (CTLSRC) |
| DATE10 | SST888 (INIT), SST889 (INIT) | Retrieve current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST888, SST889 | Date format conversion (YMD<->DMY) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST888 | Date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST888 (x2) | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT505 | SST888 | Build 8-digit date from day-month-year + century | Available (staged in _SUBPROGRAMS) |
| IDATE | SST888 | Date validity utility (run-at date) | Available (staged in _SUBPROGRAMS) |
| DATCHG | SST888 (x2) | Date format conversion (SYS->YMD) | Available (staged in _SUBPROGRAMS) |
| DATGET | SST888 (INIT) | Retrieve system date (6-digit) | Available (staged in _SUBPROGRAMS) |
| ARR004 | SST889 (call commented out) | Build a name from parts | Available (staged in _SUBPROGRAMS) -- NOT called |

### 16.2 Display Files

| File | Library | Program | Purpose |
|---|---|---|---|
| SST888FM | BIBASSRC/SCSRC | SST888 | SCRN1 selection screen |
| SST632FM | staged in _SUBPROGRAMS | SST632 | Multi-school picker |
| SST633FM | staged in _SUBPROGRAMS | SST633 | Multi-course-unit picker |

### 16.3 External E-Mail / FTP Interface

The e-mail delivery is performed by SMLFTPC1 (Not found) using targets resolved at runtime
from menu options 0200 (message target) and 0214 (attachment target) via MENU55 in both
SST889JQ and SST889J2. The actual e-mail/FTP mechanism, address format, and failure
handling are Unable to determine from source code. The CSV stream file is PC-ASCII,
LF-delimited, fixed length; the message stream file is CRLF-delimited, fixed length.

---

## 17. Error Handling

All error messages are stored in a compile-time ERR array in SST888 (18 elements, 60
characters each, starting at element 1) and displayed in the ERROR field (row 21, columns
10-69, HIGHLIGHT RED).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School code does not exist." | A single school number is entered that is not in the store master | School (*IN21) |
| ERR,2 | "Course unit does not exist." | A single course unit is entered that is not in the course unit table | Course Unit (*IN23) |
| ERR,3 | "At least one report must be selected." | Neither report box is marked X | Both report fields (*IN27 + *IN28) |
| ERR,4 | "Please use 'X' only" | A report box contains a value other than X or blank | Offending report field (*IN27 or *IN28) |
| ERR,5 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date (*IN31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date (*IN31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time (*IN32) |
| ERR,8 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds checks, or already past when date is today | Run at Time (*IN32) |
| ERR,9 | "Report month must not be blank !" | Report Month is zero when the screen is returned | Report Month (*IN25) |
| ERR,10 | "Report month must be in YYYYMM format." | Report Month does not form a valid month | Report Month (*IN25) |
| ERR,11 | "Start time must be entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,12 | "Invalid start time entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,13 | "End time must be entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,14 | "Invalid end time entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,15 | "End time must be > start time." | Defined but never referenced in the staged C-spec | (none) |
| ERR,16 | "You are not authorised to access this school." | Defined; the SGM527 access check that would display it is commented out (BR-001) | School (per the commented code) |
| ERR,17 | "Course code does not exist for course unit selected." | The selected unit's course is not in the course master | Course Unit (*IN23) |
| ERR,18 | "Day code does not exist." | Defined but never referenced in the staged C-spec | (none) |

DAT506 failures (month year range, run-at date year range) do not use the local ERR array:
the validator returns its own message (up to 34 characters) which is copied verbatim into
the ERROR field.

**Background job error handling:** SST889JQ and SST889J2 each have exactly one explicit
guard -- MONMSG MSGID(CPF2817) (no records in file) jumps to END and skips the e-mail for
that report. There is no MONITOR/BEGMON around any CALL: if SST890, SST889, SST115, a DEV
helper, or SMLFTPC1 terminates abnormally, the remaining statements (including the
DLTOVR/ZAPMBR cleanup) do not run. SST889 itself has no error handling. Detailed failure
behaviour of the unstaged programs is Unable to determine from source code.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | NONE in staged source -- SST888CL contains no SGM580 or GETUSR call, and the sales-team school check (SGM527 over *SCHUAL, modification 290212) is entirely commented out (BR-001) | Access is enforced by the calling menu and IBM i object authority only |
| School scoping | None active -- the *SCHUAL staff-file check that would restrict a user to authorised schools is commented out; ERR,16 ("You are not authorised to access this school.") is unreachable in the staged source | A modernisation should restore the check or enforce it at the menu layer |
| Email-address gate | None in this module (unlike the enrolment download modules) | No SGM670 call anywhere in the staged source |
| Record locking | No locking of business records -- SST888 chains the masters read-only and writes only the per-run WRKDLC/WRKDPT selection members (UNLCK used after the multi-school picker) | Job runs are isolated by per-run member names |
| File overrides | SST888CL creates per-run WRKDLC/WRKDPT members and clears all overrides (DLTOVR FILE(*ALL)) and removes the members at the end; SST889JQ creates SGPOST1/WORKFILE/WRKSSN (SHARE(*YES)) members and clears/removed them at END (the *CGIRX and summary-path WORKFILE removals are commented out) | The legacy *CGIRX BASE file is written by SST889 outside member isolation (BR-026) |
| Job queue | Target queue name from menu option value 9322 (MENU16) | Configuration, not code; differs from the 8228 used by the enrolment download modules |
| E-mail targets | From menu options 0200/0214 (MENU55) | Configuration, not code; invisible to the user |

---

## 19. Program Call Hierarchy

### Call Hierarchy Diagram

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CL[SST888CL controller]
    CL --> SST888[SST888 selection screen SCRN1]
    CL --> M16[MENU16 job queue lookup option 9322]
    CL --> JOBQ[SBMJOB SST889JQ to menu-configured job queue]
    CL --> MJ[MSGJOBQ notification SST889JQ]
    SST888 --> P632[SST632 multi-school picker Cmd02]
    SST888 --> P633[SST633 multi-course-unit picker Cmd04]
    SST888 --> D507a[DAT507 date format]
    SST888 --> S525[SGM525 month validity]
    SST888 --> D506a[DAT506 year range]
    SST888 --> D505[DAT505 build run-at date]
    SST888 --> IDATE[IDATE date validity]
    SST888 --> DCHG[DATCHG date conversion]
    SST888 --> DGET[DATGET system date]
    JOBQ --> JQ[SST889JQ background job]
    JQ --> MBR[MBRGET ADDMBR ZAPMBR work member management]
    JQ --> QRY1[OPNQRYF WRKSSN1 query file opened and closed]
    JQ --> S890[SST890 population extract -- not staged]
    JQ --> S889[SST889 detail CSV writer]
    JQ --> DEV[DEV567 DEV584 DEV568 stream file build -- not staged]
    JQ --> M55[MENU55 options 200 and 214]
    JQ --> SMTP[SMLFTPC1 email delivery -- not staged]
    JQ --> J2[SST889J2 summary sub-job when report 2 selected]
    J2 --> QRY2[OPNQRYF WRKSSN2 query file opened and closed]
    J2 --> S115[SST115 summary CSV writer -- not staged]
    J2 --> SMTP2[SMLFTPC1 email delivery -- not staged]
    S889 --> MENCT[MENUCTL system control CTLSRC]
    S889 --> TBLSTR[TBLSTR store master lookup]
    S889 --> MBSE[SGMBSE base master lookup]
    S889 --> MOV[SSTMOV exit status lookup]
    S889 --> SMST[SSTMST student master lookup]
    S889 --> D10[DATE10 date with century]
    S889 --> D507b[DAT507 date format]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| (menu) | SST888CL | Module entry | Menu selection |
| SST888CL | MBRGET / ADDMBR / ZAPMBR | Per-run WRKDLC/WRKDPT member management | Controller start and end |
| SST888CL | SST888 | Selection screen with validation (8 parameters) | Program entry |
| SST888 | SST632 | Multi-school picker | Cmd02 (CF02) |
| SST888 | SST633 | Multi-course-unit picker | Cmd04 (CF04) |
| SST888 | DATE10 / DAT507 / DATGET / DATCHG | System date with century and conversion | INIT (once) |
| SST888 | SGM525 / DAT507 / DAT506 | Month validity, first-day build, year range | Each SCRN1 return |
| SST888 | DAT505 / IDATE / DAT506 / DATCHG | Run-at date build, validity, year range, today comparison | Each SCRN1 return (when a date is given) |
| SST888 | TBLSTR / SGMCCUL1 / SGMCCT (CHAIN) | School, course unit, and course existence checks | Each SCRN1 return (when entered, not multi) |
| SST888 | WRKDLC / WRKDPT (update) | Write selected store / course unit | Cmd07 accept (WRTDTA) |
| SST888CL | MENU16 | Job queue name (option 9322) | After CANCOD = 'ACCEPT  ' |
| SST888CL | SBMJOB SST889JQ | Background job (scheduled or immediate) | After CANCOD = 'ACCEPT  ' |
| SST888CL | MSGJOBQ | Completion notification ('SST889JQ') | After SBMJOB |
| SST889JQ | MBRGET (no -- reuses &MBR1) / ADDMBR / ZAPMBR / OVRDBF | Per-run SGPOST1/WORKFILE/WRKSSN member management | Job start and end |
| SST889JQ | SST890 | Populate per-run WRKSSN member (Not found) | After work members created |
| SST889JQ | OPNQRYF / CLOF | WRKSSN1 query file open/close | Around the SST889 call (detail only) |
| SST889JQ | SST889 | Write 26-column detail CSV rows | Detail report selected |
| SST889JQ | DEV567 / DEV584 / DEV568 | Stream-file name/build helpers | After SST889 (detail) |
| SST889JQ | MENU55 | E-mail targets (options 0200, 0214) | After stream files built (data present) |
| SST889JQ | SMLFTPC1 | E-mail delivery with CSV attachment | After MENU55 lookups (data present) |
| SST889JQ | SST889J2 | Summary report sub-job | Summary report selected |
| SST889J2 | MBRGET / ADDMBR / ZAPMBR / OVRDBF | Its own per-run SGPOST1/WORKFILE members | Sub-job start and end |
| SST889J2 | OPNQRYF / CLOF | WRKSSN2 query file open/close | Around the SST115 call |
| SST889J2 | SST115 | Write summary CSV rows (Not found) | Sub-job body |
| SST889J2 | DEV567 / DEV584 / DEV568 | Stream-file name/build helpers | After SST115 |
| SST889J2 | MENU55 / SMLFTPC1 | E-mail targets and delivery | After stream files built (data present) |
| SST889 | TBLSTR / SGMBSE / SSTMOV / SSTMST (CHAIN) | Store short name, base name, exit status, demographics | Each WRKSSN record |
| SST889 | DATE10 / DAT507 / MENUCTL | System date; system control record | Writer init (once) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SST888CL[SST888CL CLP controller] --> SST888[SST888 RPG]
    SST888 --> SST888FM[SST888FM DSPF SCRN1]
    SST888 --> MENUCTL[MENUCTL system control CTLSRC]
    SST888 --> MENUPRF[MENUPRF user preference CTLSRC]
    SST888 --> P632[SST632 multi-school picker staged]
    SST888 --> P633[SST633 multi-course-unit picker staged]
    SST888 --> UTILS[Shared date utilities DATGET DATCHG DAT505 DAT506 DAT507 SGM525 IDATE]
    SST888 --> WMSEL[WRKDLC and WRKDPT per-run selection members]
    SST888CL --> MENU16[MENU16 CTLSRC]
    SST888CL --> MSGJOBQ[MSGJOBQ CTLSRC]
    SST888CL -. submits job .-> SST889JQ[SST889JQ CLP batch job]
    SST889JQ --> WM[MBRGET ADDMBR ZAPMBR work member helpers]
    SST889JQ -. calls .-> SST890[SST890 population extract not staged]
    SST889JQ --> QRY[OPNQRYF WRKSSN1 and WRKSSN2 query files]
    SST889JQ --> SST889[SST889 RPG detail CSV writer]
    SST889JQ -. calls .-> DEV[DEV567 DEV584 DEV568 not staged]
    SST889JQ --> MENU55[MENU55 option lookup]
    SST889JQ -. calls .-> SML[SMLFTPC1 email helper not staged]
    SST889JQ --> SST889J2[SST889J2 CLP summary sub-job]
    SST889J2 -. calls .-> SST115[SST115 summary writer not staged]
    SST889J2 -. calls .-> SML2[SMLFTPC1 email helper not staged]
    SST889 --> TBLSTR[TBLSTR store master]
    SST889 --> MBSE[SGMBSE base master]
    SST889 --> MOV[SSTMOV movement table]
    SST889 --> SMST[SSTMST student master]
    SST889 --> WRKSSN[WRKSSN work file per-run member]
    SST889 --> WORKFILE[WORKFILE work file per-run member]
    SST889 --> CGIRX[*CGIRX legacy base file]
    SST889JQ --> SGPOST1[SGPOST1 work file per-run member not staged]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SST888CL | CLP | Controller | Available (staged) |
| SST888 | RPG OPM | Selection screen | Available (staged) |
| SST888FM | DSPF | SCRN1 display file | Available (staged) |
| SST889JQ | CLP | Background job | Available (staged) |
| SST889J2 | CLP | Summary sub-job | Available (staged) |
| SST889 | RPG OPM | 26-column detail CSV writer | Available (staged) |
| SST890 | CLP/RPG (presumed) | Population extract into WRKSSN | Not found |
| SST115 | CLP/RPG (presumed) | Summary CSV writer | Not found |
| SST891 | CLP/RPG (presumed) | Former CSV helper (call commented out) | Not found |
| SST632 | RPG OPM | Multi-school picker | Available (staged in _SUBPROGRAMS) |
| SST633 | RPG OPM | Multi-course-unit picker | Available (staged in _SUBPROGRAMS) |
| DEV567 | CLP/RPG (presumed) | CSV stream-file build | Not found |
| DEV584 | CLP/RPG (presumed) | E-mail/message text | Not found |
| DEV568 | CLP/RPG (presumed) | Document/stream-file names | Not found |
| SMLFTPC1 | CLP/RPG (presumed) | E-mail/FTP delivery | Not found |
| SMLFTPCL | CLP/RPG (presumed) | Former FTP helper (call commented out) | Not found |
| WRKSSN | PF (work file, multi-member) | Active student extract (per-run member) | Not found (definition not staged) |
| WRKSSN1 / WRKSSN2 | query files (OPNQRYF) | Keyed views over WRKSSN | Runtime-generated; unused by staged programs |
| WORKFILE | PF (work file, multi-member) | CSV output | Not found (definition not staged; layout per SST889 O-spec) |
| SGPOST1 | PF (work file, multi-member) | E-mail message body | Not found |
| *CGIRX | PF (base file) | Legacy 258-byte report output | Not found (definition not staged) |
| WRKDLC | PF (work file, multi-member) | Selected store (per-run member) | Available (staged in _SUBPROGRAMS; "Delivery Charge Work File" layout, repurposed) |
| WRKDPT | PF (work file, multi-member) | Selected course unit (per-run member) | Available (staged in _SUBPROGRAMS; "Vendor/Dept/Sub Dept as Key" layout, repurposed) |
| TBLSTR | PF (MMSRC) | Store master | Available (staged in _SUBPROGRAMS) |
| SGMCCUL1 | LF (SCSRC) | Course unit table | Available (staged in _SUBPROGRAMS, logical file) |
| SGMCCT | PF (SCSRC) | Course master | Available (staged in _SUBPROGRAMS) |
| SGMBSE | PF (SCSRC) | Base master | Available (staged in _SUBPROGRAMS) |
| SSTMST | PF (SCSRC) | Student master | Available (staged in _SUBPROGRAMS) |
| SSTMOV | PF (SCSRC) | Movement/exit-status table | Available (staged in _SUBPROGRAMS) |
| STCMST | PF (SCSRC) | Staff/teacher master | Not found (staged SCSRC listing absent from this batch) |
| MENUCTL | PF (CTLSRC) | System control | Available (CTLSRC) |
| MENUPRF | PF (CTLSRC) | User preference | Available (CTLSRC) -- definition not staged |
| MENU16 | CTLSRC utility | Menu option value lookup | Available (CTLSRC) |
| MENU55 | utility | Menu option value lookup (e-mail targets) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | CTLSRC utility | Job queue notification | Available (CTLSRC) |
| MBRGET / ADDMBR / ZAPMBR | utilities | Work-file member management | Available (staged in _SUBPROGRAMS) |
| DATE10 | CTLSRC utility | Date with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | CTLSRC utility | Date build | Available (staged in _SUBPROGRAMS) |
| DAT506 | CTLSRC utility | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DATGET | CTLSRC utility | System date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DATCHG | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| IDATE | CTLSRC utility | Date validity | Available (staged in _SUBPROGRAMS) |
| SGM525 | utility | Month (DDMMYYYY) validity | Available (staged in _SUBPROGRAMS) |
| SGM527 | utility | Sales-team school check | Available (staged in _SUBPROGRAMS) -- NOT called (commented out) |
| ARR004 | utility | Name build | Available (staged in _SUBPROGRAMS) -- NOT called (commented out) |
| TBLFLD / SGMCLS / SGMCUF | PF (SCSRC) | Tables declared in SST889 F-specs | Available (staged in _SUBPROGRAMS) -- chained only in commented code |

---

## 21. Logical Architecture

SST888CL/SST888 follows the standard JDA two-tier architecture common to the Yamaha Music
(Asia) system, with a third batch tier and a nested batch sub-job:

**Tier 1 -- Controller (CLP):** SST888CL handles per-run selection member creation,
parameter hand-off, job queue resolution, job submission, and notification only. It performs
NO authentication and contains no business logic beyond the submission decision (scheduled
vs immediate).

**Tier 2 -- Selection Program (OPM RPG):** SST888 contains all screen logic and validation.
It is a monolithic OPM RPG program with four subroutines (INIT, CHKSTR, CHKCRU, WRTDTA). It
touches only control/preference files (MENUCTL, MENUPRF, *USRID) and the read-only masters
(TBLSTR, SGMCCUL1, SGMCCT); its only writes are the per-run WRKDLC/WRKDPT selection
members. The sales-team access check (SGM527/*SCHUAL) exists in commented-out form only.

**Tier 3 -- Batch Job (CLP) + Writers (OPM RPG):** SST889JQ is the batch orchestrator: it
manages per-run work-file members (SGPOST1, WORKFILE, WRKSSN) and the WRKSSN1 query file,
delegates population extraction to SST890 (unstaged), writes the detail CSV through SST889,
and delegates the summary report to SST889J2, which in turn manages its own members (MBR2),
the WRKSSN2 query file, and delegates writing to SST115 (unstaged). SST889 is the only
staged program that touches business-adjacent data: it reads the per-run WRKSSN member,
chains TBLSTR/SGMBSE/SSTMOV/SSTMST for names and statuses, computes No. Of Hrs, and writes
the per-run WORKFILE member (and the legacy base *CGIRX file). The population extraction,
the summary layout, and all e-mail mechanics live in unstaged programs.

**Shared Utilities:** MENU16, MENU55, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR, the SST632/SST633
pickers, and eight shared date utilities (DATE10, DATGET, DATCHG, DAT505, DAT506, DAT507,
IDATE, SGM525) are called dynamically.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | SST888 main process flow (mermaid in 5.2) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph (mermaid in 20) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy (mermaid in 19) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 | Entity relationship diagram (mermaid in 9A.2) |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total SST888CL lines | 79 (CLP) |
| Total SST888 lines | 467 (OPM RPG) |
| Total SST888FM lines | 113 (DSPF) |
| Total SST889 lines | 579 (OPM RPG) |
| Total SST889JQ lines | 163 (CLP) |
| Total SST889J2 lines | 118 (CLP) |
| Subroutines in SST888 | 4 (INIT, CHKSTR, CHKCRU, WRTDTA) |
| Subroutines in SST889 | 4 (INIT, PRTDTA, GETFEE, CMPHR) + INTDTL (initialisation) |
| External program calls in SST888 | 11 distinct (SST632, SST633, DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG, DATGET, DATE10; SGM527 commented out) |
| External program calls in SST888CL | 3 (SST888, MENU16, MSGJOBQ) + MBRGET/ADDMBR/ZAPMBR + SBMJOB SST889JQ |
| External program calls in SST889JQ | 9 distinct (SST890, SST889, SST889J2, DEV567, DEV584, DEV568, MENU55, SMLFTPC1, MBRGET/ADDMBR/ZAPMBR group) + 2 CPYTOIMPF + OPNQRYF/CLOF |
| External program calls in SST889J2 | 8 distinct (SST115, DEV567, DEV584, DEV568, MENU55, SMLFTPC1, MBRGET, ADDMBR/ZAPMBR) + 2 CPYTOIMPF + OPNQRYF/CLOF |
| External program calls in SST889 | 2 (DATE10, DAT507) + ARR004 (commented out) |
| Files accessed | SST888FM, MENUCTL, MENUPRF, *USRID, TBLSTR, SGMCCUL1, SGMCCT, WRKDLC, WRKDPT (interactive); MENUCTL, WRKSSN, TBLSTR, SGMBSE, SSTMST, SSTMOV, STCMST (commented), SGMCLS, SGMCUF, SGMCCUL1 (commented), TBLFLD, WORKFILE, *CGIRX (batch) |
| Error messages | 18 defined, 11 reachable (1,2,3,4,5,6,7,8,9,10,17); ERR,16 unreachable (commented check) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns and Defects

| Pattern / Defect | Detail |
|---|---|
| **ANOMALY -- run-at time decomposition** | `XMINUT = WRUNTM DIV 100` and `XSECND = Z-ADD WRUNTM XSECND` (a copy of the whole time; no MOD operation). Literally read, the two `IFGT 59` tests reject every run-at time other than 000001-000059. The identical pattern exists in SEN506, SEN522, and SEN530; the intended behaviour (per variable names and message text) is "minutes and seconds each 00-59". Whether the staged source is a truncation of the original JDA check is Unable to determine from source code. |
| No authentication (unlike the SGM672CL/IU family) | The controller has no SGM580/GETUSR call; the former SGM527/*SCHUAL sales-team school check (modification 290212) is commented out, leaving an empty `OUTCDA IFEQ 'Y'` test and making ERR,16 unreachable (BR-001). Any user who can run the program can extract for any school. |
| Dead detail CSV columns | 12 of the 26 detail columns carry blank/zero values in the staged source: Level, Type, Crse Fee, Tuition Fee, Entry Sts, Day, StrTime, EndTime, Tchr#, Teacher Name, Tchr JDate, and Unit Description (BR-025). Crse Fee/Tuition Fee are 0 because the GETFEE gate indicator (68) is never set in live code; Type and Unit Description are copied via a dangling N99 that now refers to the SGMBSE chain -- the N99 runs when the base chain SUCCEEDS, but the course-unit chain that would load SGUTYP/SGUDSC is commented out, so the copied values are blank. |
| Dangling N99 direction | The BR-level finding: after the course-unit chain was commented out, the `N99` indicator left on the chain line is re-used by the following SGMBSE base chain, so the "copy type/description" lines are gated on base-master success rather than course-unit success. The visible effect is unchanged (blank values), but the logic no longer means what it originally meant. |
| Unused query files (WRKSSN1/WRKSSN2) | SST889JQ opens WRKSSN1 (5 keys) and SST889J2 opens WRKSSN2 (6 keys, adds SSN002) around the writer calls, but both writers read WRKSSN sequentially and no staged program references the query files. Purpose is Unable to determine from source code (leftover design or an unstaged consumer) (BR-024). |
| Legacy *CGIRX written every detail run | SST889's F-spec and O-spec still emit every detail row to the base *CGIRX file (258-byte records); the job's ADDMBR/OVRDBF/ZAPMBR for *CGIRX are commented out, so the base file is written outside per-run member isolation (BR-026). |
| Repurposed work-file layouts | WRKDLC (staged layout "Delivery Charge Work File") and WRKDPT (staged layout "Vendor/Dept/Sub Dept as Key") are used here purely as per-run selection carriers (one key field each). The staged definitions' meanings do not apply in this module. |
| Partial WORKFILE cleanup | The detail branch removes its own WORKFILE member (DLTOVR + ZAPMBR) inside the IF-block, but the JQ-level END removal of WORKFILE is commented out -- so after a summary-only run, the JQ's WORKFILE member is left in place (the summary sub-job SST889J2 removes its own MBR2 WORKFILE member). |
| Unused user-number retrieval | MENUPRF is chained and a 5-digit user number is retrieved, but it is referenced only by the commented-out SGM527 check (BR-001). |
| Stale E-spec title | TTL,1 still reads "Active Student By Coures,Unit,School For The Month" -- the misspelling "Coures" is in the source. This string becomes the CSV title / e-mail text. |
| Stale DDS TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- carried over from the screen template's origin. |
| Stale menu comment in the jobs | The comment above the MENU55 lookups says "to get optione# 200 & 201" (sic); the code actually reads options 0200 and 0214. |
| No error handling in batch | No MONITOR/BEGMON around the CALLED programs; an abnormal end skips the END cleanup (DLTOVR/ZAPMBR). The CPF2817 guard is the only explicit message check in each job. |
| SGMCLS/SGMCUF/TBLFLD declared but unused in live code | SST889 declares these files, but every live CHAIN to them is commented out (fee lookups); they are dead F-specs. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SST890 | Not staged -- the "active student" population definition (filters on month, school, course unit, status) and the WRKSSN field population are Unable to determine from source code. |
| SST115 | Not staged -- the summary CSV layout, its use of SSN002, and its row content are Unable to determine from source code. |
| SST891 | Not staged -- former helper; its call in SST889JQ is commented out. |
| DEV567, DEV584, DEV568 | Not staged -- stream-file naming/build and e-mail/message text mechanics are Unable to determine from source code. |
| SMLFTPC1 / SMLFTPCL | Not staged -- e-mail/FTP delivery, address handling, and failure behaviour are Unable to determine from source code. |
| WRKSSN, WORKFILE, SGPOST1, *CGIRX, STCMST, MENUPRF (file definitions) | Not staged -- only the SST889 O-spec (512-byte detail rows, 258-byte *CGIRX rows) and the CPYTOIMPF parameters prove the output shape; WRKSSN field meanings are inferred from usage. |
| WRKSSN1 / WRKSSN2 (query files) | Runtime-generated by OPNQRYF; no definition to stage; unused by staged programs (BR-024). |
| MENU16 / MSGJOBQ | Available (CTLSRC) per the shared-utility inventory; not staged in this batch's source folder. Handling of a missing menu option value (9322) is Unable to determine from source code. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| SST888CL line 47 | `GOTO INTERACT` commented out -- a legacy branch no longer used. |
| SST888 lines 355-368 | The SGM527 sales-team check and *SCHUAL chain are commented out (modification 290212 left as comment); the live `OUTCDA IFEQ 'Y'` test has an empty body; ERR,16 unreachable (BR-001). |
| SST889 lines 134-146 | Race lookup via TBLF04/SNTX2 (CSV "Race"/"P/NP/Sat/Sun" columns) commented out (310521 removals). |
| SST889 lines 147-150 | Level copy from SGMCCUL1 (SGULVL) commented out; ZCLVL blanked on every record instead. |
| SST889 lines 186-202 | Day, start-time, end-time, teacher-number copies and the STCMST/ARR004 teacher-name and join-date block commented out (310521). |
| SST889 lines 222-266 (GETFEE body) | The entire SGMCUF course-fee table lookup is commented out; indicator 68 is never set, so Crse Fee and Tuition Fee are always 0 (BR-025). |
| SST889 lines 163-166 | Entry-status chain (SSTMOV by SSNXTX) commented out; only the exit-status chain is live. |
| SST889JQ lines 53-54, 77, 106-108, 142, 158-159 | ADDMBR/OVRDBF *CGIRX, CALL SST891, the *CGIRX CPYTOIMPF, CALL SMLFTPCL, and the *CGIRX/WORKFILE ZAPMBR statements are all commented out. |
| SST889FM / DSPF | %%TS history stamps (20251120 092704 TAYLH REL-V7R4M0 5770-WDS; earlier 91/07/10 TRACY REL-R03M00, QPGMR REL-R08M00) -- template provenance of the screen. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SST888FM | BIBASSRC/SCSRC | DSPF | SCRN1 selection screen | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System control (screen header/footer) | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | PF | User preference (chained; result used only by the commented-out check) | Available (CTLSRC) -- definition not staged |
| TBLSTR | BIBASSRC/MMSRC | PF | Store master (validation + CSV "Sch") | Available (staged in _SUBPROGRAMS) |
| SGMCCUL1 | BIBASSRC/SCSRC | LF | Course unit table (validation; CSV copies commented) | Available (staged in _SUBPROGRAMS, logical file) |
| SGMCCT | BIBASSRC/SCSRC | PF | Course master (course existence check) | Available (staged in _SUBPROGRAMS) |
| SGMBSE | BIBASSRC/SCSRC | PF | Base master (CSV "Base") | Available (staged in _SUBPROGRAMS) |
| SSTMST | BIBASSRC/SCSRC | PF | Student master (gender/occupation, CSV columns removed) | Available (staged in _SUBPROGRAMS) |
| SSTMOV | BIBASSRC/SCSRC | PF | Movement/exit-status table (CSV "Exit Sts") | Available (staged in _SUBPROGRAMS) |
| SGMCUF | BIBASSRC/SCSRC | PF | Course fee table (chained only in commented code) | Available (staged in _SUBPROGRAMS) -- not used in live code |
| SGMCLS | BIBASSRC/SCSRC | PF | Declared in SST889 F-spec; no live reference | Available (staged in _SUBPROGRAMS) -- not used in live code |
| TBLFLD | BIBASSRC | PF | Declared in SST889 F-spec; race lookup commented out | Available (staged in _SUBPROGRAMS) -- not used in live code |
| STCMST | BIBASSRC/SCSRC | PF | Staff/teacher master (commented lookup only) | Not found (listing absent from staged source) |
| WRKSSN | not staged | PF (work file, multi-member) | Active student extract (per-run member) | Not found |
| WRKSSN1 / WRKSSN2 | runtime (OPNQRYF) | query files | Keyed views over the per-run WRKSSN member | Runtime-generated -- unused by staged programs (BR-024) |
| WORKFILE | not staged | PF (work file, multi-member) | CSV output (per-run member) | Not found |
| SGPOST1 | not staged | PF (work file, multi-member) | E-mail message body (per-run member) | Not found |
| WRKDLC | staged in _SUBPROGRAMS | PF (work file, multi-member) | Selected store (per-run member) | Available (staged) -- "Delivery Charge Work File" layout, repurposed |
| WRKDPT | staged in _SUBPROGRAMS | PF (work file, multi-member) | Selected course unit (per-run member) | Available (staged) -- "Vendor/Dept/Sub Dept as Key" layout, repurposed |
| *CGIRX | not staged | PF (base file) | Legacy 258-byte report output (BR-026) | Not found |
| *USRID | QSYS | pseudo file | Logged-on user profile | Available (system) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SST888CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SST888 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| SST889JQ | BIBASSRC/SCSRC | CLP | Background job | Available |
| SST889J2 | BIBASSRC/SCSRC | CLP | Summary sub-job | Available |
| SST889 | BIBASSRC/SCSRC | RPG OPM | 26-column detail CSV writer | Available |
| SST890 | -- | -- | Population extract into WRKSSN | Not found |
| SST115 | -- | -- | Summary CSV writer | Not found |
| SST891 | -- | -- | Former CSV helper (call commented out) | Not found (call commented out) |
| SST632 | staged in _SUBPROGRAMS | RPG OPM | Multi-school picker | Available (staged in _SUBPROGRAMS) |
| SST633 | staged in _SUBPROGRAMS | RPG OPM | Multi-course-unit picker | Available (staged in _SUBPROGRAMS) |
| DEV567 | -- | -- | CSV stream-file build | Not found |
| DEV584 | -- | -- | E-mail/message text | Not found |
| DEV568 | -- | -- | Document/stream-file names | Not found |
| SMLFTPC1 | -- | -- | E-mail/FTP delivery | Not found |
| SMLFTPCL | -- | -- | Former FTP helper | Not found (call commented out) |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Menu option value lookup (9322) | Available (CTLSRC) |
| MENU55 | staged in _SUBPROGRAMS | RPG OPM | Menu option value lookup (0200, 0214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job queue notification | Available (CTLSRC) |
| MBRGET | staged in _SUBPROGRAMS | RPG OPM | Next work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | staged in _SUBPROGRAMS | CLP | Add work-file member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | staged in _SUBPROGRAMS | CLP | Remove work-file member | Available (staged in _SUBPROGRAMS) |
| DATE10 | BIBASSRC/CTLSRC | CLP | Date with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | BIBASSRC/CTLSRC | RPG OPM | Date build (YYMMDD/DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | BIBASSRC/CTLSRC | RPG OPM | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DATGET | BIBASSRC/CTLSRC | CLP | System date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DATCHG | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| IDATE | BIBASSRC/CTLSRC | RPG OPM | Date validity | Available (staged in _SUBPROGRAMS) |
| SGM525 | BIBASSRC | RPG OPM | DDMMYYYY validity | Available (staged in _SUBPROGRAMS) |
| SGM527 | BIBASSRC | RPG OPM | Sales-team school check | Available (staged in _SUBPROGRAMS) -- NOT called (commented out, BR-001) |
| ARR004 | BIBASSRC | CLP/RPG | Name build | Available (staged in _SUBPROGRAMS) -- NOT called (commented out) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SST888FM | BIBASSRC/SCSRC | SST888 | Available |
| SST632FM | staged in _SUBPROGRAMS | SST632 | Available (staged) |
| SST633FM | staged in _SUBPROGRAMS | SST633 | Available (staged) |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (none staged) | -- | -- | No PRTF members staged for this module; output is a CSV e-mailed as an attachment (delivery helper not staged). The legacy *CGIRX file is a physical file, not a printer file. |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 14 (+1 system pseudo +2 runtime query files) | 5 (STCMST, WRKSSN, WORKFILE, SGPOST1, *CGIRX) | 19 |
| Programs | 23 | 8 (SST890, SST115, SST891, DEV567, DEV584, DEV568, SMLFTPC1, SMLFTPCL) | 31 |
| Display Files | 3 | 0 | 3 |
| Printer Files | 0 | 0 (none expected in staged scope) | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| SST888CL | CLP | 79 | 201125 (Add Summary report) | TAYLH (Janice Tay) | Controller; created 22 Feb 2010 |
| SST888 | RPG OPM | 467 | 290212 (sales-team check -- commented out) | TAYLH | Selection screen; created 22 Feb 2010 |
| SST888FM | DSPF | 113 | 20251120 092704 | TAYLH | SCRN1; %%TS stamp REL-V7R4M0 5770-WDS; earlier 91/07/10 TRACY REL-R03M00 |
| SST889JQ | CLP | 163 | 191125 (Add summary extracted file) | TAYLH | Background job; created 22 Feb 2010; mods 110311/210311/260116/191223/100524 |
| SST889J2 | CLP | 118 | 19 Nov 2025 | Janice Tay | Summary sub-job (newest member) |
| SST889 | RPG OPM | 579 | 201125 (sort seq; SSNTX2 to ClassType) | TAYLH | Detail CSV writer; created 22/02/2010; mods 29 Oct 2010, 26 Jun 2012, 310521, 191223, 100524 |

Full text of all six members is in the staged source folder:
`01_SOURCE_FILE\SST888_Active_Student_Extract_Download\`.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation of the BR wiki, User Stories, and ERD from local staged source files in `01_SOURCE_FILE\SST888_Active_Student_Extract_Download\` |
| 1.1 | December 2026 | Companion documents corrected (26-column detail CSV O-spec, dangling-N99 direction, live Class#/No. Of Hrs/Sch# columns); Functional Specification completed by takeover subagent; sections 8 (full BR), 9 (full US), and 9A (full ERD) embedded from the corrected companion documents |

---

## Appendix D: Program Call Matrix

### D.1 SST888CL (3 called programs + 1 SBMJOB + member management)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | MBRGET | &MBR1 | Unique per-run member name |
| 2 | ADDMBR / OVRDBF | 'WRKDPT'/'WRKDLC', &MBR1 (x2) | Add and override per-run selection members |
| 3 | SST888 | &MSTR, &MCRSEU, &RPYM, &XRUNDT, &XRUNTM, &CANCOD, &REP1, &REP2 | Selection screen with validation |
| 4 | MENU16 | &CTLQS(9322), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Job queue name lookup |
| 5 | SBMJOB SST889JQ | CALL PGM(SST889JQ) PARM(&RPYMC &MSTR &MCRSEU &REP1 &REP2 &MBR1) JOB(SST889JQ) JOBQ(&RUNQ) optional SCDDATE/SCDTIME | Background extract job (scheduled or immediate) |
| 6 | MSGJOBQ | 'SST889JQ ' | Job queue completion notification |
| 7 | DLTOVR / ZAPMBR | FILE(*ALL); 'WRKDLC '/'WRKDPT ' &MBR1 (cancel path: END1) | Cleanup |

### D.2 SST888 (11 external calls, distinct programs in live code)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | MENUCTL (OPEN/CHAIN/CLOSE) | key 1 | Screen descriptions and footer |
| Mainline | MENUPRF (CHAIN) | IBM i user profile | User number (used only by the commented-out SGM527 check) |
| INIT | DATE10 | SCDATE | System date with century |
| INIT | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT | 8-digit system date |
| INIT | DATGET / DATCHG | QDATE, 'SYS', 'YMD', XDATE, XCENT | System date and century |
| Cmd02 | SST632 | MTRNUM | Multi-school picker |
| Cmd04 | SST633 | MCRSEU | Multi-course-unit picker |
| CHKSTR | TBLSTR (CHAIN) | WTRNUM | School existence; store name |
| CHKCRU | SGMCCUL1 (CHAIN) | WGUSNM | Course unit existence; description |
| CHKCRU | SGMCCT (CHAIN) | SGCNUM | Course existence (ERR,17) |
| Validation | DAT507 / SGM525 | XYYMM, 'YMD', 'DMY', ZYYMM, ERRFDT | Month validity |
| Validation | DAT506 | ZYYMM or WWRUND, ERRFDT/XERROR | Year range (month and run-at date) |
| Validation | DAT505 / IDATE / DATCHG | 0, 0, WWRUND -> WRUNDT; WRUNDT, ERRYN, 'SYS' | Run-at date build, validity, today comparison |
| (commented) | SGM527 / *SCHUAL (CHAIN) | INUSR#, WTRNUM / KEYSTR | Sales-team school check (BR-001 -- NOT called) |
| WRTDTA | WRKDLC / WRKDPT (UPDATE) | WSTORE / ASNUM (+ zeroed keys) | Write selected store / course unit |

### D.3 SST889JQ (9 called programs + 2 CPYTOIMPF + 1 OPNQRYF)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | ADDMBR / OVRDBF | 'SGPOST1', 'WORKFILE', 'WRKSSN' &MBR1 (x3, WRKSSN SHARE(*YES)); WRKDPT/WRKDLC to &MBR1 | Per-run members |
| 2 | SST890 | &MSTR, &MCRSEU, &RPYM | Populate per-run WRKSSN member (Not found) |
| 3 | OPNQRYF | FILE((WRKSSN)) KEYFLD((SSNCSM)(SSNUSM)(SSNSTR)(SSNTX2)(SSNCLN)) OPNID(WRKSSN1) | Keyed query file (unused by staged programs) |
| 4 | SST889 | &RPYM, &TITLE | Write 26-column detail CSV rows |
| 5 | CLOF | OPNID(WRKSSN1) | Close the query file |
| 6 | DEV567 | &TITLE, 'CSV', &MBR1 | CSV stream-file build (Not found) |
| 7 | DEV584 | &TITLE, 'CSV', &MBR1, &EMAIL, &MSGTX1, &MSGTX2 | E-mail/message text (Not found) |
| 8 | DEV568 | &FNAM(&MBR1), 'MSG', &DOC, 36 | Message stream-file name (Not found) |
| 9 | CPYTOIMPF | SGPOST1 &MBR1 -> &XDOCM1, MBROPT(*ADD), RCDDLM(*CRLF), DTAFMT(*FIXED) | Message stream file |
| 10 | DEV568 | &FNAM(&MBR1), 'CSV', &DOC, 37 | CSV stream-file name (Not found) |
| 11 | CPYTOIMPF | WORKFILE &MBR1 -> &XDOCMT, STMFCODPAG(*PCASCII), RCDDLM(*LF), DTAFMT(*FIXED) | CSV stream file |
| 12 | MONMSG | MSGID(CPF2817) | No-records guard -- skip e-mail, GOTO END |
| 13 | MENU55 | &CTLQS(0200)/&CTLQS(0214) -> &CTLQAL | E-mail message / attachment targets |
| 14 | SMLFTPC1 | &MSGFIL, &MSGTAR, 'CSV', &ATTFIL, &ATTTAR | E-mail delivery (Not found) |
| 15 | DLTOVR / ZAPMBR | WORKFILE; 'WORKFILE' &MBR1 | Remove the detail branch's WORKFILE member |
| 16 | SST889J2 | &RPYMC | Summary sub-job (when &REP2 = 'X') |
| 17 | DLTOVR / ZAPMBR | FILE(*ALL); SGPOST1, WRKSSN, WRKDPT, WRKDLC &MBR1 (END) | Cleanup (*CGIRX and WORKFILE removals commented out) |

### D.4 SST889J2 (8 called programs + 2 CPYTOIMPF + 1 OPNQRYF)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | MBRGET | &MBR2 | Its own unique member name |
| 2 | ADDMBR / OVRDBF | 'SGPOST1', 'WORKFILE' &MBR2 (x2) | Per-run members (isolated from the detail branch) |
| 3 | OPNQRYF | FILE((WRKSSN)) KEYFLD((SSNCSM)(SSNUSM)(SSNSTR)(SSNTX2)(SSN002)(SSNCLN)) OPNID(WRKSSN2) | Keyed query file (unused by staged programs) |
| 4 | SST115 | &RPYM, &TITLE | Write summary CSV rows (Not found) |
| 5 | CLOF | OPNID(WRKSSN2) | Close the query file |
| 6 | DEV567 / DEV584 / DEV568 x2 | as in SST889JQ | Stream-file build and names (Not found) |
| 7 | CPYTOIMPF x2 | SGPOST1 &MBR2 -> &XDOCM1 (CRLF); WORKFILE &MBR2 -> &XDOCMT (PC-ASCII, LF) | Message and CSV stream files |
| 8 | MONMSG | MSGID(CPF2817) | No-records guard -- skip e-mail, GOTO END |
| 9 | MENU55 / SMLFTPC1 | 0200/0214; &MSGFIL, &MSGTAR, 'CSV', &ATTFIL, &ATTTAR | Targets and delivery (Not found) |
| 10 | DLTOVR / ZAPMBR | FILE(*ALL); SGPOST1, WORKFILE &MBR2 (END) | Cleanup |

### D.5 SST889 (2 called programs + 1 commented)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| INIT | MENUCTL (OPEN/CHAIN/CLOSE) | key 1 | System control record |
| INIT | DATE10 | SCDATE | System date with century |
| INIT | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT | 8-digit system date |
| PRTDTA | TBLSTR (CHAIN) | SSNSTR | Store short name (CSV "Sch") |
| PRTDTA | SGMBSE (CHAIN) | SSNBNM | Base name (CSV "Base") |
| PRTDTA | SSTMOV (CHAIN) | SSNETX | Exit status text (CSV "Exit Sts") |
| PRTDTA | SSTMST (CHAIN) | SSNSNM | Gender/occupation (work fields only; CSV columns removed 310521) |
| PRTDTA | (GETFEE -- dead) | (SGMCUF lookup commented; indicator 68 never set) | Crse Fee / Tuition Fee always 0 (BR-025) |
| PRTDTA | (CMPHR) | SSNSTH, SSNETH | No. Of Hrs = (end - start) minutes DIV 60 H |
| (commented) | STCMST (CHAIN) / ARR004 | SSNTCH; STFNAM/STLNAM/STONAM | Teacher name/join-date -- NOT called (310521) |

### D.6 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree (staged) | 6 (SST888CL, SST888, SST888FM, SST889, SST889JQ, SST889J2) |
| Programs called, available | 23 (module programs + pickers + work-file helpers + menu/message + date utilities + 2 commented-only callers) |
| Programs called, not found | 8 (SST890, SST115, SST891, DEV567, DEV584, DEV568, SMLFTPC1, SMLFTPCL) |
| Total database files referenced | 19 (see A.1) + 2 runtime query files + *USRID |
| Total display files | 3 (SST888FM + 2 picker screens) |
| Total printer files | 0 staged |

---

*End of SST888 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SST888_Active_Student_Extract_Download\*
*Document standard: Business View v2 | December 2026*
