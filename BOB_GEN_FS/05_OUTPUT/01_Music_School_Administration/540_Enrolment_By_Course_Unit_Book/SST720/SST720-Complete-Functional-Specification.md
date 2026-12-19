# SST720 -- Enrolment By Course Unit Book
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also in BR wiki section 5) |
| fig2 Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and Section 12.x |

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

### 1.1 Source Files Analyzed

| File | Type | Role |
|---|---|---|
| SST720CL.CLP | CL | Menu entry controller (work file setup, submits the batch job) -- THIS module |
| SST720.RPG | OPM RPG | Selection screen program (school / course / month / run date / run time, multi-select, validation) |
| SST720FM.DSPF | DDS display file | Selection screen (single record SCRN1) |
| SST721JQ.CLP | CL | Batch job controller (detail work file setup, report overrides, calls SST721, SFC767, SST722) |
| SST721.RPG | OPM RPG | Detail build program (per-book-month rows to WRKDBT) |
| WRKDBT.pf | DDS physical file | Detail work file definition (staged shared utility; texted "School Debtor Trx File") |
| WRKDLC.pf / WRKDPT.pf | DDS physical file | Selection work file definitions (staged shared utilities) |

RPG/CLP/DDS module files staged in
`01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book\`. NOT staged: SST722,
SFC767 (report programs), SST722RP/SST722R2 (PRTFs), SFCSTR (licensee store
file), SFC766 (multi-store sub-screen), WRKDBTL4 (source file).

### 1.2 Scope

This document covers the **Enrolment By Course Unit Book** menu entry (S540):
the selection screen (SST720/SST720CL) and the batch report job it submits
(SST721JQ/SST721/SFC767/SST722). Out of scope: the report programs SST722 and
SFC767 and their PRTF definitions (sources not staged, documented from the call
sites only); the multi-select sub-screens' internal logic (SFC766 not staged;
SST640 staged as a shared utility); the debtor module that shares the WRKDBT
definition.

## 2. Program Overview

### 2.1 SST720CL.CLP (menu entry controller, 71 lines)
Header: 16 Jul 2004, Janice Tay. Steps: CALL MBRGET(&MBR1) to generate the
per-run work member name; CALL ADDMBR to add member &MBR1 to WRKDPT and
WRKDLC; OVRDBF both files to MBR(&MBR1) (lines 27-31); CALL SST720 with
(&RPYM, &XRUNDT, &XRUNTM, &CANCOD) (lines 33-34). If the returned cancel code
is 'CANCEL  ' it jumps to END1: DLTOVR FILE(*ALL) + ZAPMBR WRKDLC/WRKDPT
&MBR1 (lines 68-70). Otherwise: MENU16 with option value 8228 resolves the job
queue into &CTLQAL -> &RUNQ (lines 44-48); &RPYMC = &RPYM; if &XRUNDT = 0 the
job is submitted unscheduled (SCREEN1, lines 63-66), else with SCDDATE/SCDTIME
(lines 53-59). Both paths end with MSGJOBQ 'SST721JQ'. No authority call (no
SGM580, no GETUSR). Note: line 59 uses the form `CALL MSGJOBQ 'SST721JQ'`
(literal without PARM()); the immediate path uses the standard PARM() form.

### 2.2 SST720.RPG (selection screen, 479 lines)
"Enrolment By Course Unit Books" (title text line 465). Written 16 Jul 2004 by
Janice Tay; changes: 23/2/2012 include check for sales team/staff file for user
access stores; 30/4/2014 add Licensee store (and replace SST632 with SFC766);
08/3/2018 change licensee id check (remove SFLINO <= 5 restriction).
F-specs: SST720FM (CF WORKSTN), TBLSTR (K), SFCSTR (K, 30044), MENUCTL,
MENUPRF (K), SCHUAL (COMMENTED, 24022), SGMCCTL1 (K), WRKDPT (UPDATE), WRKDLC
(UPDATE). E-spec: TTL 1,1-40 (title), DSC 1,3-45 (3 label lines), ERR 1,10-60.
Entry parameters: WRPYM (60 report YM), WRUNDT (60 run date), WRUNTM (run
time), CANCOD (8).
Main routine: MENUCTL chain (lines 46-48), MENUPRF chain for INUSR#
(lines 50-52), INIT (lines 423-462), EXFMT loop (lines 56-262) with Cmd 01
return (62-64), Cmd 02 multi-school via SFC766 (66-84, SST632 call commented
at 69), Cmd 04 multi-course via SST640 (86-100), CHKSTR (366-401), CHKCSE
(405-419), month validation (105-142), run date/time validation (144-255),
Cmd 07 -> WRTDTA (271-362) + CANCOD 'ACCEPT  '.

### 2.3 SST720FM.DSPF (display file, 100 lines)
24x80 screen, CHGINPDFT(CS), MSGLOC(24), PRINT, CF01/CF02/CF04/CF07, single
record SCRN1 (record text "Event performance reporting selection screen" --
stale label). KEEP, BLINK. Header: "SST720" (line 1), system name (CTLCTR,
reverse video), "Date.:" (SCDATE), "Time.:". Line 2: TITLE (from the RPG TTL
table = "Enrolment By Course Unit Books", reverse video). Body: "School.......:"
with WTRNAM (name, line 5) and WTRNUM (3-digit, line 5, underline when
write-protected, indicator 21 error highlight); "Course Code..:" with WGCSNM
(8-char, line 7) and WGCDSC (description, line 7); "Report Month.:" with WRPYM
(6-digit, line 9, "(YYYYMM)"); "Run at Date.......:" (WWRUND, DD/MM/YYYY, line
12); "Run at Time.......:" (WRUNTM, HH:MM:SS, line 13); note text lines 15-16
("Note: For Licensee School selected- by Cmd 02 = Multi School"). Error line
(ERROR, 60, line 21), command text (CTLSCR, line 22), "Cmd 01 = Return" /
"Cmd 02 = Multi School" / "Cmd 07 = Accept Selections" (line 23) and "Cmd 04 =
Multi Course Code" (line 24).

### 2.4 SST721JQ.CLP (batch job controller, 53 lines)
Header: 11/04/2012 change report page width from 132 to 180; 02/05/2014 remove
franchisee batch program (SFC627). Parameters: &YYMMC (month), &MBR1 (work
member name). Steps: MENU16 option 8228 -> job queue (lines 23-26); OVRDBF
WRKDLC/WRKDPT MBR(&MBR1) (lines 29-30); CALL ADDMBR WRKDBT &MBR1; CALL
ADDLFMBR WRKDBTL4 'WRKDBT' &MBR1 (lines 31-32); OVRDBF WRKDBT/WRKDBTL4
&MBR1 (lines 33-34); &YYMM = &YYMMC; CLRPFM WRKDBT (line 37); OVRPRTF
SST722RP and SST722R2 PAGESIZE(*N 180) CPI(12) (lines 38-41); CALL SST721
(&YYMM); CALL SFC767 (&YYMM); CALL SST722 (&YYMM) (lines 43-47 area); END:
DLTOVR FILE(*ALL) + ZAPMBR x4 (WRKDBTL4, WRKDBT, WRKDLC, WRKDPT) (lines 48-53).

### 2.5 SST721.RPG (detail build program, 373 lines)
"Retrieve Record to Work File to be able to print Student Enrolment
Statistics", created 20/07/2004 by Janice Tay. Changes: 26/08/2004 remove the
direct-print report (O-spec commented out); 07/2011 TeeCH add unit print flag
(SGURPT); 08/06/2011 TEECH recompile for StudentType added to WRKDBT; 25/085
stamp (25/08/2005) on the class-number/student-number row fields.
F-specs: SSTMTML2 (K), SGMCLSL3 (K), SGMCCUL2 (K), SGMCCT (K), SGMCUX (K),
SGMCLJ (K), SGMCLJL1 (K, KRENAME WGMCLJL1), WRKDPT (K), WRKDLC (K), WRKDBT
(OUTPUT, A). The former direct-print report F-spec (line 45, 132 columns to
LPRINTER) and L-spec (line 46) and the O-specs (lines 347-372) are commented
out ("260804 Remove report"). E-spec: SDT/EDT 30 x 8-digit date arrays, BKC 30
x 3-char book code array.
Entry parameter: PYYMM (report month, 6 numeric).
Window computation (lines 66-76): WSTRD = PYYMM x 100 + 1 (day 01), WSTR15 =
+14, WSTR28 = +27, WENDD = +30 (numeric offsets, approximate month end).
Main loops (lines 90-197): SETLL WRKDLC *LOVAL -> per store: SETLL WRKDPT
*LOVAL -> per course base (ASNUM): SETLL SGMCCUL2 by ASNUM -> per unit
(SGUNUM): skip if SGMCCT miss (line 99-100), SGMCUX miss (103-104), or
SGURPT <> 'Y' (108-112); KCUSTR (SGUNUM + WSTORE) SETLL SGMCLSL3 -> per class:
INIVAR; active-student check (119-132, ind 72); CUBOOK (220-317); teacher
count (134-158, SGMCLJ + SGMCLJL1); student rows (162-187) with ADDCNT
(205-216). Subroutines: ADDCNT, CUBOOK, INIVAR (321-344, resets all WRKDBT
fields including the zeroed financial fields).

### 2.6 Work file definitions (staged shared utilities)
WRKDBT (record RWRKDBT, text "School Debtor Trx File"): WTRNUM (3 Store
Number), WCLNUM (8 Class Number), WCJTCH (5 Teacher Number), WSNUMB (8 Student
Number), WSMCSD/WSMCED (8 student start/end dates), WSTELH/WSTELF (20 tel
fields), WITEMN (6 Payment Item Code), WGBNUM (3 Course Base Number),
WFYYMM/WTYYMM (6 item year-month from/to), WITAMT/WITGST (9 2 amounts) plus
further zeroed financial fields. WRKDLC (WSTORE, WDEPT) and WRKDPT (ASNUM,
IDEPT, ISDEPT, ICLAS, ISCLAS) definitions staged in _SUBPROGRAMS.

## 3. Functional Specification

### 3.1 Controller setup (SST720CL)
MBRGET generates the run member name; members are added to and the files
overridden to that member for WRKDLC and WRKDLC's twin WRKDPT; the screen
program is called; on cancel the overrides are released and the members
removed; on accept the job is submitted (section 3.4).

### 3.2 Selection screen (SST720)
The screen shows the defaulted month (system YM) and blank school/course/run
fields. Command functions:
- Cmd 01 Return: CANCOD = 'CANCEL  ', end.
- Cmd 02 Multi School: CALL SFC766 (SST632 commented out 30/04/2014) returning
  MTRNUM; 'Y' -> blank + write-protect the school field (ind 22), label
  "Multi-selected"; else label "(Blank = all authorised schools)".
- Cmd 04 Multi Course Code: CALL SST640 returning MCRSCD; 'Y' -> blank +
  write-protect the course field (ind 24), label "Multi-selected"; else label
  "(Blank = all)"; UNLCK WRKDPT.
- Cmd 07 Accept Selections: validate (3.3), then WRTDTA (3.5) and CANCOD =
  'ACCEPT  '.

### 3.3 Validation (SST720, on Cmd 07)
1. If not write-protected: CHKSTR -- entered school must exist in TBLSTR
   (ERR,1) and must pass SGM527 (ERR,9); valid school name shown.
2. If not write-protected: CHKCSE -- entered course must exist in SGMCCTL1
   (ERR,2); course description shown.
3. Month: not blank (ERR,7); day-01 date format via SGM525 (ERR,8); DAT506
   year range (its error text). No not-future-month check.
4. Run date/time pair: both zero -> skip; date blank/invalid (ERR,3, DAT505 +
   IDATE); DAT506 year range (its text); date before today (ERR,4); time zero
   (ERR,5); time out of range 000000-235959 / min or sec > 59 (ERR,6); time in
   the past when the date is today (ERR,6).

### 3.4 Job submission (SST720CL)
MENU16 resolves the job queue for option 8228. SBMJOB submits CALL PGM
(SST721JQ) PARM(&RPYMC, &MBR1), job name SST721JQ, on the resolved job queue;
SCDDATE/SCDTIME are added when a run date was entered. MSGJOBQ 'SST721JQ'
displays the job status.

### 3.5 Work file fill (SST720 WRTDTA, on Cmd 07)
- Stores (WRKDLC), only when the multi-school flag is off: a specific entered
  school is written as one row; with blank school, every TBLSTR school that
  passes SGM527 for the running user is written (per-school SGM527 call live;
  the SCHUAL gate commented out 24/02/2012). Then (single-entry mode only) the
  licensee stores are walked (QFLINO = 30, SETLL SFCSTR, sequential READ) and
  any not already present are added (WDEPT = store line, WSTORE = location);
  the 08/03/2018 change removed the SFLINO <= 5 restriction.
- Courses (WRKDPT), only when the multi-course flag is off: an entered course
  is chained to SGMCCTL1 and one row is written for its base (ASNUM = SGCNUM,
  filters zero); with blank course, every SGMCCTL1 course is walked and a row
  written per base not already present.
- When a multi-select flag is set, that part of the fill is skipped because the
  sub-screen already wrote the rows.

### 3.6 Batch processing (SST721JQ + SST721)
- Job setup per section 2.4 (work member overrides, detail file member
  creation and clearing, report overrides to 180 columns).
- SST721 window computation (section 2.5), then the nested walk:
  - per store (WRKDLC) x course base (WRKDPT) x unit (SGMCCUL2): skip gates
    (SGMCCT miss, SGMCUX miss, SGURPT <> 'Y');
  - per class (SGMCLSL3 by unit + store): skip unless at least one student is
    active in the window (student start <= WENDD AND (end > WSTR15 OR end =
    0));
  - CUBOOK: derive the class's book periods into the 30-position SDT/EDT/BKC
    arrays (monthly: from class start with the unit book code; multi-month:
    from class start to the last day of class-start year-month + book length
    - 1, with month rollover; open periods marked 99999999);
  - teacher count: main teacher (SGMCLJ) whose period overlaps the window
    (open-ended end handled separately) plus each additional teacher
    (SGMCLJL1) for the class;
  - per active student: fill the row (store, class, teacher count, student
    number, student start/end, base, unit, item id; since 25/08/2005 the class
    number in WITAMT and the student number in WSNUMB/WSTELF) and ADDCNT
    writes one WRKDBT row per book period whose span contains WSTR28 (day 28
    of the report month), with that period's book code.
- SST721JQ then calls SFC767 and SST722 with the month; both print from
  WRKDBT (sources not staged); cleanup per section 2.4.

## 4. Logical Application Structure

- Menu (S540) -> SST720CL (work member setup) -> SST720 (screen) -> on accept:
  WRTDTA fills WRKDLC/WRKDPT -> SBMJOB SST721JQ.
- SST721JQ -> ADDMBR/ADDLFMBR/OVRDBF (detail) -> CLRPFM -> OVRPRTF -> SST721
  (build) -> SFC767 (report) -> SST722 (report) -> DLTOVR + ZAPMBR x4.
- SST720 calls: SFC766 (stores), SST640 (courses), SGM527 (school authority);
  SCHUAL chain commented out (24/02/2012).
- SST721 reads: WRKDLC, WRKDPT, SGMCCUL2, SGMCCT, SGMCUX, SGMCLSL3, SSTMTML2,
  SGMCLJ, SGMCLJL1; writes WRKDBT; calls DAT507/DAT505/DATE05.
- The S538/S539 modules are separate (monthly summary reports); this module
  computes detail from the class/student/unit tables instead.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
1. The user selects Enrolment By Course Unit Book from the menu.
2. SST720CL generates the run member name, adds and overrides the selection
   work file members, and calls SST720.
3. The screen shows the current month and blank school/course/run fields.
4. The user may multi-select schools (Cmd 02, SFC766) and courses (Cmd 04,
   SST640); the selected fields become write-protected with the label
   "Multi-selected".
5. The user enters/keeps month and (optionally) run date/time and presses Cmd
   07.
6. SST720 validates (section 3.3); on error it re-displays the message; on
   success it fills WRKDLC (entered or all authorised schools plus licensee
   stores) and WRKDPT (entered or all courses) and returns 'ACCEPT  '.
7. SST720CL resolves the job queue (MENU16, option 8228) and submits
   SST721JQ (month + member name), scheduled or immediate; the job-status
   message is shown and the screen ends. On Cmd 01 instead, the members are
   ZAPped and nothing is submitted.
8. SST721JQ overrides the selection members, creates/clears the detail member
   (+ WRKDBTL4 copy), overrides the two report files to 180 columns, and calls
   SST721, SFC7267... (SFC767), SST722.
9. SST721 walks store x course x unit x class, applies the skip gates and the
   active-student test, and writes one WRKDBT row per covering book month per
   active student.
10. SFC767 and SST722 print the 180-column reports from WRKDBT (layouts not
    provable from staged source).
11. The job releases overrides and ZAPs the four work members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Enrolment By Course Unit Book S540] --> B[SST720CL controller: MBRGET work member name, ADDMBR and OVRDBF WRKDLC/WRKDPT]
    B --> C[SST720 selection screen: month defaults to system YM, school and course blank, run date/time blank]
    C --> D{User action}
    D -- Cmd 01 Return --> E[Cancel: DLTOVR all, ZAP work members, no job submitted]
    D -- Cmd 02 Multi School --> F[SFC766 store sub-screen writes WRKDLC, school field write-protected]
    D -- Cmd 04 Multi Course --> G[SST640 course sub-screen writes WRKDPT, course field write-protected]
    F --> C
    G --> C
    D -- Cmd 07 Accept Selections --> H{Validate school, course, month, run date/time}
    H -- error message --> C
    H -- valid --> I[WRTDTA: fill WRKDLC with entered or all authorised schools plus licensee stores, fill WRKDPT with entered or all courses]
    I --> J[Resolve job queue via MENU16 option 8228]
    J --> K[SBMJOB SST721JQ with month and member name, schedule date/time if entered]
    K --> L[Show job status message, screen ends]
    K --> M[Batch SST721JQ: OVRDBF selections, ADDMBR WRKDBT, ADDLFMBR WRKDBTL4, CLRPFM, OVRPRTF 2 reports to 180 columns]
    M --> N[CALL SST721: store x course x unit x class pass, skip gates, per-book-month rows to WRKDBT]
    N --> O[CALL SFC767, then CALL SST722: print reports from WRKDBT]
    O --> P[Cleanup: DLTOVR all, ZAPMBR 4 work members, job ends]
```

## 6. Decision Logic

| Decision | Where | Outcomes |
|---|---|---|
| Cmd 01 vs Cmd 02 vs Cmd 04 vs Cmd 07 | SST720 main loop | cancel / multi-school / multi-course / validate + fill |
| SFC766 returns 'Y' (stores selected) | SST720 Cmd 02 | blank + write-protect school, label "Multi-selected" |
| SST640 returns 'Y' (courses selected) | SST720 Cmd 04 | blank + write-protect course, label "Multi-selected" |
| Entered school not in TBLSTR | CHKSTR | ERR,1, re-enter |
| SGM527 not 'Y' for entered school | CHKSTR | ERR,9, re-enter |
| Entered course not in SGMCCTL1 | CHKCSE | ERR,2, re-enter |
| Month blank / invalid / out of year range | SST720 validation | ERR,7 / ERR,8 / DAT506 text |
| Run date blank / invalid / past | SST720 validation | ERR,3 / DAT506 text / ERR,4 |
| Run time zero / out of range / past-today | SST720 validation | ERR,5 / ERR,6 |
| Both run fields zero | SST720 validation + SST720CL | skip validation; unscheduled SBMJOB |
| Run date non-zero | SST720CL | SBMJOB with SCDDATE/SCDTIME |
| Multi-school flag on | WRTDTA | skip store fill (sub-screen wrote the rows) |
| Multi-course flag on | WRTDTA | skip course fill (sub-screen wrote the rows) |
| School field blank | WRTDTA | walk TBLSTR, include schools passing SGM527 |
| Course field blank | WRTDTA | walk SGMCCTL1, one row per base |
| Licensee store not already in WRKDLC | WRTDTA | add licensee row (WDEPT, WSTORE) |
| SGMCCT chain miss for unit | SST721 | skip unit |
| SGMCUX chain miss for unit | SST721 | skip unit |
| SGURPT not 'Y' | SST721 | skip unit (print flag, 07/2011) |
| No student active in window for class | SST721 | skip class |
| Book period contains day 28 of the month | ADDCNT | write one WRKDBT row with that period's book code |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Controller initialising | member created and overridden | Screen displaying |
| Screen displaying | Cmd 02 / Cmd 04 | Multi-select sub-screen |
| Multi-select sub-screen | stores/courses selected | Screen displaying (field write-protected) |
| Screen displaying | Cmd 01 | Cancelling (members ZAPped) |
| Screen displaying | Cmd 07 with validation error | Screen displaying (error shown) |
| Screen displaying | Cmd 07 valid | Filling work files |
| Filling work files | work files filled | Submitting job |
| Submitting job | SBMJOB done | Returning accept |
| Batch initialising | detail member created and cleared | Building detail |
| Building detail | unit fails a skip gate | Building detail (unit skipped) |
| Building detail | class has no active student | Building detail (class skipped) |
| Building detail | covering book period found | Writing detail row |
| Building detail | EOF of all selections | Printing reports (SFC767, SST722) |
| Printing reports | done | Cleaning up (DLTOVR, ZAPMBR x4) |

## 8. Business Rules

Full rule text from the Business Rules Wiki (`SST720-Business-Rules-Wiki.md`, section 4):

### BR-001: No program-level authority check in the entry path
The controller (SST720CL) and the screen program (SST720) contain no call to an
authority program (no SGM580, no GETUSR). Access to the menu entry is enforced
by the calling menu and by IBM i object authority. School-level restriction is
applied separately (BR-006, BR-009).
Source: SST720CL.CLP (no CALL to SGM580/GETUSR); SST720.RPG likewise.

### BR-002: The selection screen defaults to the current month and "all" scope
Before the screen is first displayed, the report month field is defaulted to the
current system year-month (derived from the system date with century), the
school and course fields are blank (blank = all), the run date/time are blank
(immediate run) and the multi-select flags are 'N'.
Source: SST720.RPG INIT subroutine (lines 423-462, WRPYM = system YM at line 459); screen labels "(Blank = all)" / "(Blank = all authorised schools)" (text table lines 467-468).

### BR-003: "Return" (Cmd 01) cleans up and submits nothing
Pressing Cmd 01 ends the screen with the cancel code set; the controller then
releases all file overrides and removes (ZAP) the two selection work file
members created for the run. No job is submitted.
Source: SST720.RPG lines 62-64; SST720CL.CLP lines 36-38, 68-70.

### BR-004: Multi-select sub-screens for school and course
Cmd 02 (Multi School) runs the store multi-select sub-screen SFC766 (the earlier
sub-screen SST632 is commented out, change 30/04/2014). If stores were selected
the screen blanks the school field, write-protects it (indicator 22) and shows
the label "Multi-selected"; the sub-screen writes the selected stores directly
into the overridden selection work file. If nothing was selected the label
reverts to "(Blank = all authorised schools)". Cmd 04 (Multi Course Code) runs
the course multi-select sub-screen SST640 the same way (indicator 24, "Multi-
selected"), and unlocks the course work file afterwards.
Source: SST720.RPG lines 66-100 (SST632 call commented at line 69; SFC766 at line 70; SST640 at line 87; UNLCK WRKDPT at line 99).

### BR-005: An entered school and course must exist
A specific entered school number must exist in the school table (error 1:
"School selected does not exist."); an entered course code must exist in the
course control table (error 2: "Course code selected does not exist."). On a
valid school the school name is displayed on the screen; on a valid course the
course description is displayed.
Source: SST720.RPG CHKSTR (lines 366-401, TBLSTR chain); CHKCSE (lines 405-419, SGMCCTL1 chain).

### BR-006: A specific entered school must pass the user's school authorisation
When a specific school number is entered and validated, the screen calls the
school-authority utility (SGM527) with the running user and the school; if the
result is not 'Y' the user is rejected with error 9 ("You are not authorised to
access this school.") and must re-enter. The earlier lookup of the user's
personal school-access list (SCHUAL) that gated this check is commented out
(change 24/02/2012), so the SGM527 check now applies directly to every entered
school for every user.
Source: SST720.RPG CHKSTR (commented CHAIN SCHUAL lines 385-386; live SGM527 block lines 387-391; ERR,9 lines 392-398; SCHUAL F-spec commented at line 19).

### BR-007: The report month must be a valid month (no not-future check)
The report month is validated as: not blank (error 7); a real calendar month,
checked by building a day-01 date from it and testing the format (error 8); and
within the allowed year range (DAT506, error text returned by that utility).
Unlike the S538/S539 screens, this screen does NOT reject a month after the
current system month (the system year-month is computed but not compared).
Source: SST720.RPG lines 105-142 (ERR,7 line 106; SGM525 ERR,8 lines 125-132; DAT506 lines 134-142; WSYSM set at line 460 but unused in validation).

### BR-008: Run date and run time are validated as a pair
Both run date and run time blank: the job runs immediately (validation skipped).
If either is entered: the run date must not be blank (error 3), must be a real
calendar date (error 3, DAT505/IDATE), within the allowed year range (DAT506,
its error text), and not before the current date (error 4); the run time must
not be zero (error 5), must be within 000000-235959 with minutes and seconds no
greater than 59 (error 6), and if the run date is today the time must not be in
the past (error 6).
Source: SST720.RPG lines 144-255.

### BR-009: The selection work files are filled on Accept
On Cmd 07 (Accept Selections) the screen fills the two selection work files:
- Stores (WRKDLC): if a specific school was entered it is written as one row.
  If the school field is blank, every school in the school table is walked and
  each school that passes the running user's SGM527 school-authority check is
  written (the per-school SGM527 call is active; the SCHUAL gate around it is
  commented out, 24/02/2012). If the multi-school flag is set (sub-screen used)
  this step is skipped because the sub-screen already wrote the rows.
  In all single-entry cases, the licensee stores (SFCSTR) are then walked and
  any not already present are added (WDEPT = store line, WSTORE = location).
  The 08/03/2018 change removed the earlier restriction to licensee line numbers
  up to 5.
- Courses (WRKDPT): if a course was entered, one row is written for its course
  base (ASNUM = base number, all filter fields zero). If the course field is
  blank, every course in the course control table is walked and a row written
  for each course base not already present. If the multi-course flag is set the
  step is skipped (the sub-screen wrote the rows).
Source: SST720.RPG WRTDTA (lines 271-362; licensee block lines 306-320 with stamps 30044 and commented SFLINO filter 08038; store loop lines 284-304 with live SGM527 filter).

### BR-010: The job queue is resolved from the menu option, not hard-coded
After a valid Accept, the controller asks the menu-option utility (MENU16) for
the job queue associated with option value 8228 and submits the batch job on
that queue (SBMJOB, job name SST721JQ, parameters: month and work file member
name), adding SCDDATE/SCDTIME only when a run date was entered (the time follows
the date). A job-status message for the job is then displayed (MSGJOBQ
'SST721JQ').
Source: SST720CL.CLP lines 44-66.

### BR-011: The batch job prepares and cleans up the detail work file
The batch job re-overrides the two selection work files to the member passed by
the controller, creates a member of the detail work file (WRKDBT) under the
same name, appends a copy of that member to source file WRKDBTL4 (ADDLFMBR),
overrides both detail objects, clears the detail file (CLRPFM), overrides the
two report files (SST722RP, SST722R2) to page size "none", 180 columns, 12
characters per inch, and calls SST721, then SFC767, then SST722 with the month.
On the way out it releases all overrides (DLTOVR *ALL) and removes (ZAPMBR)
the four members (WRKDBTL4, WRKDBT, WRKDLC, WRKDPT).
Source: SST721JQ.CLP lines 23-53 (header: 11/04/2012 page width 132 to 180; 02/05/2014 franchisee batch program removed).

### BR-012: The detail build walks store x course x unit x class with three skip gates
SST721 reads the store selection, then the course selection, then the course
units of the course base (SGMCCUL2). A unit is skipped when: the course base is
not found in the course base table (SGMCCT); the unit is not found in the unit
book table (SGMCUX); or the unit's print flag (SGURPT) is not 'Y' (print flag
added 07/2011 by TeeCH -- units flagged 'N' produce no report rows). For each
class of the unit in the store (SGMCLSL3, keyed by unit + store) the class is
processed only if at least one student enrolment in the class is active in the
report window.
Source: SST721.RPG main loops (lines 90-197); skip gates (lines 99-112); active-student check (lines 119-132).

### BR-013: The report window is fixed offsets from the first day of the report month
The report window boundaries are computed arithmetically from the report
year-month: window start = day 01 of the month (+0), plus day 15 (+14), plus
day 28 (+27), and window end = day 01 + 30. These are numeric offsets on the
YYYYMMDD value, not calendar-accurate month ends (the "+30" end is approximate
for 28/29/30/31-day months). The same boundaries define "active in the report
window": a student enrolment is active when its start date is on or before the
window end AND (its end date is after day 15 of the month OR it has no end
date).
Source: SST721.RPG lines 66-76 (window computation); active condition (lines 123-128 and 165-168).

### BR-014: One detail row per book month that covers the report month
For each processed class, the class's book periods are derived from the unit
book table (SGMCUX, walked by unit number): for a monthly book (book length
SGUMTH = 1) the period starts at the class start date with the unit's book code;
for a multi-month book (SGUMTH > 1) the period runs from the class start to the
end of the class start year-month plus the book length minus one (with month
rollover handled by adding 88 to the year part), converted to the last calendar
day of that end month (DAT507/DAT505/DATE05 -1 day). Open-ended periods are
marked with the sentinel 99999999. The periods are kept in 30-position arrays
(start date, end date, book code). For each period, a WRKDBT row is written when
day 28 of the report month falls inside the period (the period must cover the
report month), carrying the book code, store, class, teacher count, student
number, student start/end dates, base, unit and item identification.
Since 25/08/2005 the row also carries the class number in the item amount field,
the student number in the student-number field and the student number in the
office-tel field (the 08/06/2011 recompile added the student type to WRKDBT).
Source: SST721.RPG CUBOOK (lines 220-317), ADDCNT (lines 205-216, overlap test lines 209-210), row fill (lines 169-182 with 25085 stamps).

### BR-015: The teacher count reflects the report window
The class teacher count on each detail row is the count of teachers whose
assignment period overlaps the report window: the main teacher file (SGMCLJ)
contributes the matching teacher (assignment start/end compared against the
window, with the open-ended-end case handled separately) and each additional
teacher record (SGMCLJL1) for the class is added.
Source: SST721.RPG lines 134-158.

### BR-016: Reports are 180-column, unlimited-page
The two report files (SST722RP, SST722R2; definitions not staged) are overridden
at job level to page size "none" (unlimited pages), 180 columns, 12 characters
per inch. The report programs SST722 and SFC767 print from the detail work file
(sources not staged; documented from the call sites only).
Source: SST721JQ.CLP OVRPRTF lines (11/04/2012 width change 132 to 180).

## 9. User Stories

Full stories from `SST720-User-Stories.md`:

### US-001 | Run the enrolment by course unit book report for the current month
As a school administration user, I want to accept the defaulted selection screen
(current month, all schools, all courses, immediate run) so that I can get this
month's per-book-month enrolment detail for my authorised schools printed
without entering anything.
Acceptance Criteria:
- The screen shows the title "Enrolment By Course Unit Books" with the system
  name and date in the header.
- The Report Month field defaults to the current system month; School and
  Course Code default to blank (labelled "(Blank = all)" / "(Blank = all
  authorised schools)"); Run at Date and Run at Time default to blank.
- Pressing Cmd 07 with the defaults fills the work files (all authorised
  schools plus licensee stores; all courses) and submits the batch job
  immediately (no schedule) to the job queue assigned to the menu option, and
  a job-status message is displayed.
- On Cmd 01 (Return) nothing is submitted and the per-run work file members
  are removed.

### US-002 | Choose a specific report month
As a school administration user, I want to enter a different report month
(YYYYMM) so that I can report on a specific month.
Acceptance Criteria:
- A blank month is rejected with "Report month must not be blank !".
- An impossible month (e.g. month 13) is rejected with "Report month must be in
  YYYYMM format." or the year-range message.
- Unlike the S538/S539 screens, a month after the current month is NOT
  rejected by this screen.
- A valid month is accepted and the detail is built for that month's window.

### US-003 | Schedule the report for a later date and time
As a school administration user, I want to enter a Run at Date and Run at Time
so that the report prints at a planned time instead of immediately.
Acceptance Criteria:
- With both fields blank the job runs immediately.
- A date without a time is rejected with "Run at Time can only be 0 if the Run
  at Date is blank." (and a time without a date with "Invalid Run at Date
  entered.").
- An invalid calendar date, a date before today, a time outside 00:00:00-
  23:59:59, or a past time on today's date is rejected with the corresponding
  message (03/04/06).
- A valid future date/time submits the job to the job queue with the schedule
  date/time attached.

### US-004 | Select one school and one course
As a school administration user, I want to enter a single school number and a
single course code so that the report covers only that school and course.
Acceptance Criteria:
- A school number not in the school table is rejected with "School selected
  does not exist.".
- A school the user is not authorised for is rejected with "You are not
  authorised to access this school." and must be re-entered.
- A course code not in the course control table is rejected with "Course code
  selected does not exist.".
- A valid school shows its name on the screen; a valid course shows its
  description.
- The detail covers only the entered school (plus the licensee stores, which
  are always appended in single-entry mode) and the entered course.

### US-005 | Multi-select schools and courses
As a school administration user, I want to use Cmd 02 (Multi School) and Cmd 04
(Multi Course Code) to select several schools and courses from sub-screens so
that the report covers exactly the stores and courses I choose.
Acceptance Criteria:
- Cmd 02 opens the store multi-select sub-screen (SFC766; the earlier sub-
  screen SST632 is retired); when stores are selected the school field is
  blanked, write-protected and labelled "Multi-selected", and the selected
  stores are written to the store work file by the sub-screen.
- Cmd 04 opens the course multi-select sub-screen (SST640) the same way for the
  course field.
- While write-protected, the entered-school/entered-course validation and the
  single-entry work file fill are skipped for that field.
- Selecting nothing in a sub-screen reverts the field to the blank/all labels.

### US-006 | Receive the per-book-month enrolment detail for the selection
As a course planner or sales/admin manager, I want the batch job to produce, for
every selected store and course, one detail row per book month that covers the
report month (with book code, student, class, unit, base and teacher count), and
to print the 180-column reports so that I can see which students are in which
book period of which course unit in the month.
Acceptance Criteria:
- Only classes with at least one student active in the report window (start on
  or before the window end, and end after day 15 of the month or no end date)
  produce rows.
- Course units whose course base is missing, whose unit record is missing, or
  whose unit print flag is not 'Y' produce no rows.
- Each row carries the book code of the covering book period, the student start
  and end dates, the class teacher count (assignments overlapping the window),
  and the store/base/unit/class identification.
- The two reports are 180 columns wide with unlimited pages; the per-run work
  file members are removed when the job finishes.
- Note: the report programs and PRTF definitions (SST722, SFC767, SST722RP/R2)
  are not staged, so the printed layouts are "Unable to determine from source
  code."

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| Work Store Selection | WRKDLC | (member per run) Store + Store line | Per-run work file written on Accept; the stores the job processes |
| Work Course Selection | WRKDPT | (member per run) Course base | Per-run work file written on Accept; the courses the job processes |
| Work Book Detail | WRKDBT | (member per run) | Per-run detail rows, one per class x student x book month (shared definition with the debtor module) |
| Work Book Detail Source File | WRKDBTL4 | (member per run) | Source file receiving a copy of the WRKDBT member (definition Not found) |
| School | TBLSTR | School number | Read-only; existence check and the "all schools" walk |
| Licensee Store | SFCSTR | (definition Not found) | Read-only; licensee stores appended to the store selection |
| Course Control | SGMCCTL1 | Course code | Read-only; course to base/description; existence check and "all courses" walk |
| Course Base | SGMCCT | Course base number | Read-only; base must exist for a unit to be processed |
| Course Unit | SGMCCUL2 | Unit number | Read-only; units per course base |
| Unit Book Setup | SGMCUX | Unit number | Read-only; book length, book code, print flag per unit |
| Class | SGMCLSL3 | Class number (walked by unit + store) | Read-only; classes with start/end dates |
| Student Enrolment | SSTMTML2 | Student (walked by class number) | Read-only; students per class with start/end dates |
| Teacher Assignment | SGMCLJ / SGMCLJL1 | Class number | Read-only; main and additional teachers with assignment periods |
| Menu User Preference | MENUPRF | User ID | Read-only; maps running user ID to numeric user number |
| User School Access | SCHUAL | User number + School | NOT consulted in current code (lookup commented out 24/02/2012) |
| System Control | MENUCTL | Control Code (key 1) | Read-only; system name for the screen header |

### 9A.2 ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WORK_STORE_SELECTION {
        numeric Store "Selected school or store number, WSTORE"
        numeric StoreLine "Store line number, WDEPT, 0 for normal schools"
    }
    WORK_COURSE_SELECTION {
        numeric CourseBase "Course base number, ASNUM"
        numeric DeptFrom "Filter, 0 means all"
        numeric SubDeptFrom "Filter, 0 means all"
        numeric ClassFrom "Filter, 0 means all"
        numeric SubClassFrom "Filter, 0 means all"
    }
    WORK_BOOK_DETAIL {
        numeric Store "Store of the row"
        numeric Class "Class number"
        numeric TeacherCount "Teachers whose assignment overlaps the window"
        numeric StudentNumber "Student identification"
        numeric StudentStart "Student start date YYYYMMDD"
        numeric StudentEnd "Student end date, 0 open-ended"
        string BookCode "Book code of the covering book month"
        numeric CourseBase "Base of the course"
        numeric UnitFrom "Unit/item year-month from"
    }
    SCHOOL {
        numeric SchoolNumber "Key"
        string SchoolName "Shown on the selection screen"
    }
    LICENSEE_STORE {
        numeric Location "Licensee location"
        numeric StoreLine "Licensee store line"
    }
    COURSE_CONTROL {
        string CourseCode "Key"
        numeric CourseBase "Base the course belongs to"
        string Description "Shown on the selection screen"
    }
    COURSE_BASE {
        numeric BaseNumber "Key"
    }
    COURSE_UNIT {
        numeric UnitNumber "Key"
        numeric Base "Course base of the unit"
    }
    UNIT_BOOK {
        numeric UnitNumber "Key"
        numeric BookMonths "Book length in months, 1 means monthly"
        string BookCode "Book code"
        string PrintFlag "Y to include the unit in the report"
    }
    CLASS {
        numeric ClassNumber "Key"
        numeric Unit "Unit of the class"
        numeric Store "School/store of the class"
        numeric StartDate "Class start YYYYMMDD"
        numeric EndDate "Class end YYYYMMDD"
    }
    STUDENT_ENROLMENT {
        numeric Class "Class of the enrolment"
        numeric Store "School of the student"
        numeric Base "Base of the student"
        numeric Start "Student start date"
        numeric End "Student end date, 0 open-ended"
        string StudentId "Student number"
    }
    TEACHER_ASSIGNMENT {
        numeric Class "Class of the assignment"
        numeric Start "Assignment start"
        numeric End "Assignment end"
    }
    MENU_USER_PREFERENCE {
        string UserID "Key, the running user ID"
        numeric UserNumber "Numeric user number for the SGM527 check"
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber "Key part 1, not consulted in current code"
        numeric School "Key part 2, not consulted in current code"
    }
    WORK_STORE_SELECTION }o--|| SCHOOL : "stores reference schools"
    WORK_STORE_SELECTION }o--o| LICENSEE_STORE : "licensee rows"
    WORK_COURSE_SELECTION }o--|| COURSE_BASE : "bases selected"
    COURSE_CONTROL }o--|| COURSE_BASE : "course of base"
    COURSE_UNIT }o--|| COURSE_BASE : "unit of base"
    UNIT_BOOK ||--|| COURSE_UNIT : "book setup of"
    CLASS }o--|| COURSE_UNIT : "class of unit"
    CLASS }o--|| SCHOOL : "class in store"
    STUDENT_ENROLMENT }o--|| CLASS : "student in class"
    TEACHER_ASSIGNMENT }o--|| CLASS : "teacher of class"
    WORK_BOOK_DETAIL }o--|| CLASS : "detail row of class"
    WORK_BOOK_DETAIL }o--|| STUDENT_ENROLMENT : "detail row of student"
    WORK_BOOK_DETAIL }o--|| UNIT_BOOK : "book code from"
    MENU_USER_PREFERENCE ||--o| USER_SCHOOL_ACCESS : "obsolete school list, unused"
```

Note: the three WORK_* entities are per-run temporary objects (one file member
each, created and removed by the module); they are shown solid because they are
the module's working data, and USER_SCHOOL_ACCESS dotted because the lookup
that would use it is commented out in the current source.

### 9A.3 Entity Definitions

#### 9A.3.1 Work Store Selection (WRKDLC)

Per-run work file; one member per run (member name from MBRGET). Written by the
selection screen on Accept and by the multi-school sub-screen; read by SST721.
Definition staged as a shared utility; fields from usage:

| Field | Type (inferred) | Business meaning |
|---|---|---|
| WSTORE | 3-numeric | Store/school number |
| WDEPT | numeric | Store line (licensee line); 0 for normal schools |

#### 9A.3.2 Work Course Selection (WRKDPT)

Per-run work file; one member per run. Written by the selection screen on
Accept and by the multi-course sub-screen; read by SST721.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| ASNUM | 3-numeric | Course base number (one row per base) |
| IDEPT / ISDEPT | numeric | Department filter, 0 = all |
| ICLAS / ISCLAS | numeric | Class/sub-class filter, 0 = all |

#### 9A.3.3 Work Book Detail (WRKDBT)

Per-run detail work file (OUTPUT); member per run, also appended to source
file WRKDBTL4. The staged definition is texted "School Debtor Trx File" -- the
file is shared with the debtor module and this module repurposes several
fields. Fields (staged definition plus usage):

| Field | Type (staged) | Business meaning in this module |
|---|---|---|
| WTRNUM | 3 0 | Store of the row |
| WCLNUM | 8 0 | Class number (staged header "Class Number") |
| WCJTCH | 5 0 | Teacher count for the class in the window |
| WSNUMB | 8 0 | Unit number (set from SGUNUM; since 25/08/2005) |
| WSMCSD | 8 0 | Student start date YYYYMMDD |
| WSMCED | 8 0 | Student end date YYYYMMDD, 0 open-ended |
| WSTELH | 20 | Book code of the covering book month (staged header "Home Tel Number") |
| WSTELF | 20 | Student number (set from SSNUMB; since 25/08/2005) |
| WITEMN | 6 0 | Unit number (set from SGUNUM) |
| WGBNUM | 3 0 | Course base number |
| WFYYMM | 6 0 | Item year-month from (set from the course base field) |
| WTYYMM | 6 0 | Item year-month to (zeroed, unused) |
| WITAMT | 9 2 | Class number (since 25/08/2005; staged header "Item Amount") |
| WITGST / WAINVA / W00AMT / W31AMT / W61AMT / W91AMT / W121MT / W151MT / W181MT | 9 2 | Zeroed by the build; not populated by this module |

#### 9A.3.4 Work Book Detail Source File (WRKDBTL4)

Source file receiving a copy of the WRKDBT member (ADDLFMBR in the job).
Definition Not found; role inferred from the call site only.

#### 9A.3.5 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3-numeric | Key; school number |
| STRNAM | char | School name shown on the screen |

#### 9A.3.6 Licensee Store (SFCSTR)

Definition Not found; fields inferred from usage (SFLOCN = location, SFLINO =
store line). QFLINO is set to 30 immediately before the SETLL that starts the
walk; the exact keying cannot be confirmed without the definition.

#### 9A.3.7 Course Control (SGMCCTL1)

| Field | Type | Business meaning |
|---|---|---|
| WGCSNM (course code) | 8-char | Key; the course code entered on the screen |
| SGCNUM | numeric | Course base number the course belongs to |
| SGCDSC | char | Course description shown on the screen |

#### 9A.3.8 Course Base (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM | numeric | Key; course base number; a unit is skipped when missing |

#### 9A.3.9 Course Unit (SGMCCUL2)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | numeric | Key; course unit number |
| SGCNUM | numeric | Course base the unit belongs to (walked by base) |

#### 9A.3.10 Unit Book Setup (SGMCUX)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | numeric | Key; course unit number |
| SGUMTH | numeric | Book length in months; 1 = monthly book |
| SGUBKC | char | Book code |
| SGURPT | 1-char | Print flag; 'Y' includes the unit in the report (added 07/2011) |

#### 9A.3.11 Class (SGMCLSL3)

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | numeric | Key; class number |
| SGUNUM | numeric | Unit of the class (walk key part 1) |
| STRNUM | numeric | Store of the class (walk key part 2) |
| SCLASD | numeric | Class start date YYYYMMDD |
| SCLAED | numeric | Class end date YYYYMMDD |
| SGBNUM | numeric | Base of the class |

#### 9A.3.12 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | numeric | Class of the enrolment (walk key) |
| STRNUM | numeric | School of the student |
| SGBNUM | numeric | Base of the student |
| SGCNUM | numeric | Course base of the student |
| SGUNUM | numeric | Unit of the student |
| SSMCSD | numeric | Student start date YYYYMMDD |
| SSMCED | numeric | Student end date YYYYMMDD; 0 = open-ended |
| SSNUMB | char | Student number |

#### 9A.3.13 Teacher Assignment (SGMCLJ main / SGMCLJL1 additional)

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | numeric | Class of the assignment (key) |
| SCJSDT | numeric | Assignment start date |
| SCJEDT | numeric | Assignment end date |
| SCJTCH | numeric | Teacher count value added to the row |

#### 9A.3.14 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | 5-numeric (user ID from the job) | Key; identifies the user |
| MENUSR | 5-numeric | Numeric user number passed to SGM527 |

#### 9A.3.15 User School Access (SCHUAL) -- unused

Definition staged in another module folder (SST930); in this module the file
spec and the two chains that would use it are commented out (24/02/2012).
School authorisation comes from the SGM527 utility instead.

#### 9A.3.16 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Code | key (record 1 chained) | Identifies the system control record |
| Control Text (CTLCTR) | character | System name shown in the screen header |

### 9A.4 Relationship Descriptions

- WORK_STORE_SELECTION rows reference SCHOOL (normal schools) or
  LICENSEE_STORE (licensee rows); the job processes every row as a store.
- WORK_COURSE_SELECTION rows reference COURSE_BASE; each row drives the walk
  of the units of that base.
- COURSE_CONTROL references COURSE_BASE (a course belongs to a base); the
  screen uses it for the existence check and the "all courses" walk.
- COURSE_UNIT and UNIT_BOOK are keyed by the unit number; UNIT_BOOK carries
  the book setup (length, code, print flag) for its unit.
- CLASS belongs to a COURSE_UNIT (unit number) and to a SCHOOL (store);
  STUDENT_ENROLMENT and TEACHER_ASSIGNMENT hang off CLASS by class number.
- WORK_BOOK_DETAIL rows are produced from CLASS + STUDENT_ENROLMENT +
  UNIT_BOOK: one row per class x student x book month covering the report
  month.
- MENU_USER_PREFERENCE supplies the numeric user number used by the SGM527
  school-authority check; USER_SCHOOL_ACCESS is shown dotted because the
  lookup is commented out.
- All reference relationships are read-only for this module; the only writes
  are to the three per-run work files.

### 9A.5 Key Design Notes

- The module's working data (the three WORK_* files) is fully separated from
  the reference data: the selection work files define WHAT to process, the
  reference tables define HOW to compute the detail, and the MENUPRF/SGM527
  pair defines WHO may see which schools.
- Per-run isolation is by file member (MBRGET name), not by a run-id column:
  each run gets its own members of WRKDLC/WRKDPT/WRKDBT, overridden for the
  job and removed afterwards.
- The detail file WRKDBT is shared with the debtor module; this module
  repurposes several of its fields (book code in the home-tel field, student
  number in the office-tel field, class number in the item amount field).
- The "active in the report window" test (student start on/before window end
  AND end after day 15 of the month or open-ended) is the same condition used
  both to decide whether a class is processed at all and to select the
  students that produce rows.

## 10. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | An entered school must exist in the school table | 01 School selected does not exist. | SST720.RPG CHKSTR (lines 377-381) |
| V-2 | An entered course must exist in the course control table | 02 Course code selected does not exist. | SST720.RPG CHKCSE (lines 408-413) |
| V-3 | An entered school must pass the user's school-authority check (SGM527) | 09 You are not authorised to access this school. | SST720.RPG CHKSTR (lines 387-398) |
| V-4 | Report month must not be blank | 07 Report month must not be blank ! | SST720.RPG lines 105-108 |
| V-5 | Report month must be a valid calendar month (day-01 date format check) | 08 Report month must be in YYYYMM format. | SST720.RPG lines 110-132 (SGM525) |
| V-6 | Report month must be within the allowed year range | text returned by DAT506 | SST720.RPG lines 134-142 (DAT506) |
| V-7 | Run at Date required and must be a real calendar date when a pair is started | 03 Invalid Run at Date entered. | SST720.RPG lines 156-178 (DAT505, IDATE) |
| V-8 | Run at Date must be within the allowed year range | text returned by DAT506 | SST720.RPG lines 182-190 (DAT506) |
| V-9 | Run at Date cannot be before the current date | 04 Run at Date cannot be before Current Date. | SST720.RPG lines 203-214 |
| V-10 | Run at Time required when the run date is entered | 05 Run at Time can only be 0 if the Run at Date is blank. | SST720.RPG lines 218-222 |
| V-11 | Run at Time must be within 000000-235959, not in the past when the date is today | 06 Invalid Run at Time entered. | SST720.RPG lines 224-253 |

## 11. Business Objects

| Business object | Representation |
|---|---|
| Run identity | MBRGET member name shared by WRKDLC/WRKDPT/WRKDBT/WRKDBTL4 members |
| Report request | Report month (YYYYMM) + store scope (entered / all authorised / multi-select) + course scope (entered / all / multi-select) + optional run date/time |
| Submitted batch job | Job SST721JQ on the option-8228 job queue, parameters month + member name, optional schedule |
| Detail row | Per class x student x book month: store, class, teacher count, student id, student start/end, book code, base, unit |
| Report output | Two 180-column unlimited-page reports printed from WRKDBT by SST722 and SFC767 |

## 12. Database Analysis

### 12.1 WRKDLC / WRKDPT (selection work files)
UPDATE-open in the screen program (one member per run, overridden for the job).
Written on Accept (single-entry mode) or by the multi-select sub-screens; read
sequentially by SST721. Members are ZAPped on cancel and after the job.

### 12.2 WRKDBT / WRKDBTL4 (detail work file and source file)
WRKDBT is OUTPUT-open in SST721 (member per run, created and cleared by the
job); WRKDBTL4 receives a copy of the member (ADDLFMBR). The WRKDBT definition
is shared with the debtor module (text "School Debtor Trx File"); several
fields are repurposed by this module (section 9A.3.3).

### 12.3 TBLSTR (school) / SFCSTR (licensee store)
TBLSTR: chained for the entered-school check and walked for the all-schools
fill. SFCSTR: SETLL + sequential walk for the licensee stores (definition Not
found; SETLL positioning QFLINO = 30).

### 12.4 SGMCCTL1 (course control) / SGMCCT (course base)
SGMCCTL1: chained for the entered-course check and walked for the all-courses
fill (one WRKDPT row per base). SGMCCT: chained per unit in the detail build
(miss = skip unit).

### 12.5 SGMCCUL2 (course unit) / SGMCUX (unit book)
SGMCCUL2: SETLL/READ per course base (units). SGMCUX: chained per unit for the
skip gate and print flag; SETLL/READ per unit in CUBOOK for the book periods.

### 12.6 SGMCLSL3 (class) / SSTMTML2 (student) / SGMCLJ + SGMCLJL1 (teachers)
SGMCLSL3: SETLL/READ per (unit, store). SSTMTML2: SETLL/READ per class
(active-student test + row generation). SGMCLJ: SETLL/READ per class (main
teacher); SGMCLJL1: CHAIN per class (additional teachers).

### 12.7 MENUCTL / MENUPRF / SCHUAL
MENUCTL chained on key 1 once (screen). MENUPRF chained by the running user ID
(screen) for the SGM527 user number. SCHUAL NOT opened (F-spec commented out
24/02/2012).

### 12.x ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WORK_STORE_SELECTION {
        numeric Store "Selected school or store number, WSTORE"
        numeric StoreLine "Store line number, WDEPT, 0 for normal schools"
    }
    WORK_COURSE_SELECTION {
        numeric CourseBase "Course base number, ASNUM"
        numeric DeptFrom "Filter, 0 means all"
        numeric SubDeptFrom "Filter, 0 means all"
        numeric ClassFrom "Filter, 0 means all"
        numeric SubClassFrom "Filter, 0 means all"
    }
    WORK_BOOK_DETAIL {
        numeric Store "Store of the row"
        numeric Class "Class number"
        numeric TeacherCount "Teachers whose assignment overlaps the window"
        numeric StudentNumber "Student identification"
        numeric StudentStart "Student start date YYYYMMDD"
        numeric StudentEnd "Student end date, 0 open-ended"
        string BookCode "Book code of the covering book month"
        numeric CourseBase "Base of the course"
        numeric UnitFrom "Unit/item year-month from"
    }
    SCHOOL {
        numeric SchoolNumber "Key"
        string SchoolName "Shown on the selection screen"
    }
    LICENSEE_STORE {
        numeric Location "Licensee location"
        numeric StoreLine "Licensee store line"
    }
    COURSE_CONTROL {
        string CourseCode "Key"
        numeric CourseBase "Base the course belongs to"
        string Description "Shown on the selection screen"
    }
    COURSE_BASE {
        numeric BaseNumber "Key"
    }
    COURSE_UNIT {
        numeric UnitNumber "Key"
        numeric Base "Course base of the unit"
    }
    UNIT_BOOK {
        numeric UnitNumber "Key"
        numeric BookMonths "Book length in months, 1 means monthly"
        string BookCode "Book code"
        string PrintFlag "Y to include the unit in the report"
    }
    CLASS {
        numeric ClassNumber "Key"
        numeric Unit "Unit of the class"
        numeric Store "School/store of the class"
        numeric StartDate "Class start YYYYMMDD"
        numeric EndDate "Class end YYYYMMDD"
    }
    STUDENT_ENROLMENT {
        numeric Class "Class of the enrolment"
        numeric Store "School of the student"
        numeric Base "Base of the student"
        numeric Start "Student start date"
        numeric End "Student end date, 0 open-ended"
        string StudentId "Student number"
    }
    TEACHER_ASSIGNMENT {
        numeric Class "Class of the assignment"
        numeric Start "Assignment start"
        numeric End "Assignment end"
    }
    MENU_USER_PREFERENCE {
        string UserID "Key, the running user ID"
        numeric UserNumber "Numeric user number for the SGM527 check"
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber "Key part 1, not consulted in current code"
        numeric School "Key part 2, not consulted in current code"
    }
    WORK_STORE_SELECTION }o--|| SCHOOL : "stores reference schools"
    WORK_STORE_SELECTION }o--o| LICENSEE_STORE : "licensee rows"
    WORK_COURSE_SELECTION }o--|| COURSE_BASE : "bases selected"
    COURSE_CONTROL }o--|| COURSE_BASE : "course of base"
    COURSE_UNIT }o--|| COURSE_BASE : "unit of base"
    UNIT_BOOK ||--|| COURSE_UNIT : "book setup of"
    CLASS }o--|| COURSE_UNIT : "class of unit"
    CLASS }o--|| SCHOOL : "class in store"
    STUDENT_ENROLMENT }o--|| CLASS : "student in class"
    TEACHER_ASSIGNMENT }o--|| CLASS : "teacher of class"
    WORK_BOOK_DETAIL }o--|| CLASS : "detail row of class"
    WORK_BOOK_DETAIL }o--|| STUDENT_ENROLMENT : "detail row of student"
    WORK_BOOK_DETAIL }o--|| UNIT_BOOK : "book code from"
    MENU_USER_PREFERENCE ||--o| USER_SCHOOL_ACCESS : "obsolete school list, unused"
```

## 13. Data Flow

1. Menu -> SST720CL: entry.
2. MBRGET -> SST720CL: run member name; ADDMBR/OVRDBF -> WRKDLC, WRKDPT.
3. SST720CL -> SST720: (month, run date, run time, cancel code) parameters.
4. MENUCTL -> SST720: system name (header); MENUPRF -> SST720: user number.
5. SFC766 <- SST720 (Cmd 02): store multi-select; writes WRKDLC.
6. SST640 <- SST720 (Cmd 04): course multi-select; writes WRKDPT.
7. SGM527 -> SST720: per-entered-school authority result (CHKSTR).
8. TBLSTR/SGMCCTL1/SFCSTR -> SST720: existence checks, walks, licensee rows
   (WRTDTA writes WRKDLC/WRKDPT).
9. SST720 -> SST720CL: 'CANCEL  ' (cleanup, no job) or 'ACCEPT  ' + month/run
   fields.
10. MENU16 -> SST720CL: job queue for option 8228.
11. SST720CL -> job queue: SBMJOB SST721JQ (month, member name), optional
    SCDDATE/SCDTIME. MSGJOBQ -> user: job status.
12. ADDMBR/ADDLFMBR/OVRDBF/CLRPFM -> WRKDBT, WRKDBTL4 (job setup).
13. OVRPRTF -> SST722RP/SST722R2 (180 columns, CPI 12).
14. WRKDLC/WRKDPT/SGMCCUL2/SGMCCT/SGMCUX/SGMCLSL3/SSTMTML2/SGMCLJ/SGMCLJL1
    -> SST721: detail computation. DAT507/DAT505/DATE05 -> SST721: date
    conversions in CUBOOK.
15. SST721 -> WRKDBT: detail rows.
16. WRKDBT -> SFC767, SST722: report data -> SST722RP/SST722R2.
17. DLTOVR + ZAPMBR x4: cleanup.

## 14. User Interface Analysis

### SCRN1 (SST720FM, the only record)
- Line 1: "SST720" (left, reverse video), system name (CTLCTR, reverse video),
  "Date.:" + SCDATE (DD/MM/YYYY), "Time.:" + time.
- Line 2: TITLE = "Enrolment By Course Unit Books" (reverse video).
- Line 5: "School.......:" + WTRNUM (3-digit, position 26; error highlight
  indicator 21; underline when write-protected indicator 22) + WTRNAM (name,
  position 31).
- Line 7: "Course Code..:" + WGCSNM (8-char, position 26; error highlight
  indicator 23; write-protect indicator 24) + WGCDSC (description, position 36).
- Line 9: "Report Month.:" + WRPYM (6-digit, position 26, "(YYYYMM)"; error
  highlight indicator 26).
- Line 12: "Run at Date.......:" (DD/MM/YYYY) + WWRUND (position 30, error
  indicator 31).
- Line 13: "Run at Time.......:" (HH:MM:SS) + WRUNTM (position 30, error
  indicator 32).
- Lines 15-16: note text "Note: For Licensee School selected- by Cmd 02 =
  Multi School".
- Line 21: error message line (ERROR, 60 chars, highlighted).
- Line 22: command text (CTLSCR from the system control table).
- Line 23: "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 = Accept
  Selections".
- Line 24: "Cmd 04 = Multi Course Code".
- Command functions: CF01 (Return), CF02, CF04 (Multi Course), CF07 (Accept
  Selections); CF02 also serves Multi School per the RPG (*INKB).
- KEEP and BLINK display attributes.

## 15. Reports

### 15.1 Report inventory (per batch job)

| # | PRTF | Title | Records | Content |
|---|---|---|---|---|
| 1 | SST722RP | (definition Not found) | (Not found) | Printed by SST722 from WRKDBT; 180 columns, unlimited pages |
| 2 | SST722R2 | (definition Not found) | (Not found) | Printed by SST722 from WRKDBT; 180 columns, unlimited pages |

Both are overridden at job level to PAGESIZE(*N 180) CPI(12). The report
programs (SST722, SFC767) and PRTF definitions are not staged, so the printed
layouts and headers are "Unable to determine from source code." The commented-
out O-specs in SST721 (lines 347-372, removed 26/08/2004) show the historical
direct-print layout: header "CrseUnit / Sch / Class# / ClassStr / ClassEnd /
Str Dt / End Dt / Book / Count" and a detail line with unit, school, class,
class start/end, book start/end dates, book code and a count.

### 15.2 Detail row composition (WRKDBT, as built by SST721)
One row per class x student x covering book month: WTRNUM = store; WCLNUM =
base number; WCJTCH = teacher count for the window; WSNUMB = unit number;
WSMCSD/WSMCED = student start/end dates; WSTELH = book code of the covering
book month; WSTELF = student number (since 25/08/2005); WITEMN = unit number;
WGBNUM = base number; WFYYMM = course base field value; WTYYMM = 0; WITAMT =
class number (since 25/08/2005); WITGST and the remaining financial fields
zeroed.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called | Purpose | Where staged |
|---|---|---|---|
| Menu (S540) | SST720CL | Module entry | Module folder |
| SST720CL | MBRGET | Run member name | _SUBPROGRAMS |
| SST720CL | ADDMBR | Add members to WRKDLC/WRKDPT | _SUBPROGRAMS |
| SST720CL | SST720 | Selection screen | Module folder |
| SST720CL | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST720CL | SBMJOB (system) | Submit SST721JQ | -- |
| SST720CL | MSGJOBQ | Job status message | _SUBPROGRAMS |
| SST720CL | ZAPMBR | Remove work members (cancel path) | _SUBPROGRAMS |
| SST720 | SFC766 | Multi-store sub-screen (since 30/04/2014) | Not found |
| SST720 | SST640 | Multi-course sub-screen | _SUBPROGRAMS |
| SST720 | SST632 | (earlier store sub-screen -- commented out) | _SUBPROGRAMS |
| SST720 | DATGET / DATCHG / DATE10 / DAT507 | System date and conversions | _SUBPROGRAMS |
| SST720 | SGM525 / DAT506 / DAT505 / IDATE | Month and run date/time validation | _SUBPROGRAMS |
| SST720 | SGM527 | School authorisation (entered school; all-schools walk) | _SUBPROGRAMS |
| SST721JQ | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST721JQ | ADDMBR / ADDLFMBR | WRKDBT member; WRKDBTL4 copy | _SUBPROGRAMS |
| SST721JQ | SST721 | Build WRKDBT detail | Module folder |
| SST721JQ | SFC767 | Report from WRKDBT | Not found |
| SST721JQ | SST722 | Report from WRKDBT | Not found |
| SST721JQ | ZAPMBR | Remove 4 work members (cleanup) | _SUBPROGRAMS |
| SST721 | DAT507 / DAT505 / DATE05 | Date conversions (CUBOOK) | _SUBPROGRAMS |

Commented-out (never executed): the SCHUAL F-spec (line 19) and the two SCHUAL
chains (CHKSTR lines 385-386; WRTDTA lines 289-290) in SST720 (24/02/2012);
the SST632 call (line 69, 30/04/2014); the SFLINO <= 5 filter (lines 310/317,
08/03/2018); the direct-print report F-spec/L-spec/O-specs in SST721
(26/08/2004).

### 16.2 Display Files

| Display file | Used by | Record formats |
|---|---|---|
| SST720FM | SST720 | SCRN1 (single screen record) |

## 17. Error Handling

- Screen errors: the 9-message text table in SST720 (section 10 / wiki section
  10, lines 463-479); the message is displayed on the screen's error line with
  the relevant field highlighted (indicators 21/23/26/31/32) and the screen
  re-displays (GOTO START) until the entry is valid or the user presses Cmd 01.
- Batch errors: none defined in the staged batch source. Job failures are
  visible only through the MSGJOBQ status message and the job log.
- Work file lifecycle is fully guarded: members are created before the screen,
  ZAPped on cancel, and ZAPped (all four, including the selection members) at
  the end of the job; DLTOVR *ALL releases the overrides on both paths.
- No commitment control: the only writes are to per-run work files.

## 18. Security

- No SGM580/GETUSR or other program-level authority call exists in the staged
  entry path (BR-001). Access is enforced by the calling menu and IBM i object
  authority.
- School-level restriction for the running user: the entered school must pass
  SGM527 (error 9); the all-schools walk includes only SGM527-authorized
  schools (BR-009); the multi-store sub-screen (SFC766) enforces its own rules
  (source not staged).
- All reference files are read-only for this module; the per-run work files are
  the only writes and are removed after the run, so no audit trail persists.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S540 Enrolment By Course Unit Book] --> C[SST720CL controller]
    C --> MBG[MBRGET, ADDMBR work member setup]
    C --> P[SST720 selection screen]
    P --> D507a[DATGET, DATCHG, DATE10, DAT507 date utilities]
    P --> V[SGM525, DAT506, DAT505, IDATE validation utilities]
    P --> S527[SGM527 school authority, entered school and all-schools walk]
    P --> MS[SFC766 multi-store sub-screen, Cmd 02]
    P --> MC[SST640 multi-course sub-screen, Cmd 04]
    C --> M16[MENU16 job queue option 8228]
    C --> MQ[Job queue, SBMJOB]
    MQ --> JQ[SST721JQ batch job]
    JQ --> W[ADDMBR, ADDLFMBR, OVRDBF, CLRPFM work file setup]
    JQ --> B[SST721 detail build: WRKDLC x WRKDPT x SGMCCUL2 x SGMCLSL3]
    B --> REF[SGMCCT, SGMCUX, SSTMTML2, SGMCLJ, SGMCLJL1 lookups]
    B --> WRK[(WRKDBT detail rows)]
    JQ --> R1[SFC767 report program]
    JQ --> R2[SST722 report program]
    R1 --> RP[SST722RP / SST722R2, 180 columns]
    R2 --> RP
    JQ --> Z[ZAPMBR x4 cleanup]
```

| Level | Component | Role |
|---|---|---|
| 0 | Menu | Entry point |
| 1 | SST720CL | Controller (work setup, submit job) |
| 2 | SST720 | Selection screen |
| 3 | Date/validation utilities, SGM527, SFC766, SST640, MENU16, MSGJOBQ | Screen support |
| 3 | SST721JQ | Batch job controller |
| 4 | SST721, SFC767, SST722 | Detail build and report programs |
| 5 | Reference files, WRKDBT, PRTFs | Data and output |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C[SST720CL] --> P[SST720]
    P --> DSP[SST720FM display file]
    P --> M16[MENU16]
    P --> MQG[MSGJOBQ]
    P --> MS[SFC766]
    P --> MC[SST640]
    P --> S527[SGM527]
    C --> MBG[MBRGET, ADDMBR, ZAPMBR]
    C --> JQ[SST721JQ]
    JQ --> P1[SST721]
    JQ --> P2[SFC767]
    JQ --> P3[SST722]
    P1 --> F1[(WRKDLC)]
    P1 --> F2[(WRKDPT)]
    P1 --> F3[(SGMCCUL2)]
    P1 --> F4[(SGMCCT)]
    P1 --> F5[(SGMCUX)]
    P1 --> F6[(SGMCLSL3)]
    P1 --> F7[(SSTMTML2)]
    P1 --> F8[(SGMCLJ, SGMCLJL1)]
    P1 --> W[(WRKDBT)]
    P2 --> W
    P3 --> W
    P3 --> RP[SST722RP, SST722R2]
```

## 21. Logical Architecture

- Presentation: 24x80 fixed selection screen with two multi-select sub-screens
  (green screen); output is 180-column physical reports (2 report files per
  job).
- Control: CL controller on the interactive side (work member setup + SBMJOB)
  and a CL job controller on the batch side (detail work file setup, report
  overrides, calls).
- Data: per-run working files (selection in, detail out) isolated by file
  member name; a set of read-only reference tables for courses, units, books,
  classes, students and teachers; user restriction via MENUPRF + SGM527.
- The design separates WHAT to process (selection work files) from HOW to
  compute it (the nested build in SST721) and WHO may see it (SGM527 at screen
  and work file fill time), with the job queue resolved from a menu option at
  run time.

## 22. Diagram Index

| Figure | Name | Section |
|---|---|---|
| fig1 | Process Flow | 5.2 |
| fig2 | Component Dependency | 20 |
| fig3 | Call Hierarchy | 19 |
| fig4 | ERD | 9A.2 / 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
Medium-high. The screen program is a validate-and-fill loop with two sub-screen
integrations. The detail build (SST721) is the complex piece: a 4-level nested
walk (store x course x unit x class) with 3 skip gates, a 2-pass active-student
test, a book-period derivation with month rollover and date conversions
(CUBOOK), teacher count with period overlap logic, and a per-period row writer
(ADDCNT) over 30-position date/code arrays.

### 23.2 Notable Patterns
- Per-run work file members (MBRGET name) with OVRDBF for job-scoped
  isolation; full cleanup on both cancel and job-end paths.
- The sub-screens (SFC766/SST640) write the selection work files directly
  (they run in the same job and see the OVRDBF); the main screen then skips
  that part of the fill (write-protect indicators 22/24).
- The report month default, the run date/time validation pair and the
  MENU16/option-8228 job queue pattern are shared with the S538/S539 family
  (with a different message table and no not-future-month check).
- One row writer (ADDCNT) over book-period arrays decouples period derivation
  (CUBOOK) from row emission.
- The detail file is printed by separate programs (SST722, SFC767) rather than
  written by the builder: the 26/08/2004 change removed the direct-print
  O-specs from SST721 in favour of this split.

### 23.3 Missing Documentation
- SST722, SFC767 (report programs) and SST722RP/SST722R2 (PRTF definitions)
  are Not found; the printed report layouts are "Unable to determine from
  source code."
- SFCSTR (licensee store file) is Not found; the SETLL keying (QFLINO = 30)
  and the file key are inferred from usage only.
- SFC766 (multi-store sub-screen) is Not found; its selection rules and its
  WRKDLC writes are known from the call site only.
- WRKDBTL4 (source file) definition is Not found; its structure is inferred
  from the ADDLFMBR call.
- The full WRKDBT key structure is not visible in the staged definition
  (the O-spec/key section of the shared file is not in the capture); the key
  is not used by this module (sequential writes only).

### 23.4 Commented-out / removed code and capture anomalies
- SST720.RPG line 19: the SCHUAL F-spec is commented out (24022 stamp,
  24/02/2012 "include check for sales team/staff file for user access stores").
- SST720.RPG CHKSTR lines 385-386 and WRTDTA lines 289-290: the SCHUAL chains
  (and their miss tests) are commented out in the same change; the SGM527 call
  blocks remain active (verified byte-level, column 7) and now run without the
  SCHUAL gate -- in CHKSTR for every entered school, in WRTDTA for every school
  in the all-schools walk.
- SST720.RPG line 69: CALL 'SST632' commented out (30044 stamp, 30/04/2014);
  replaced by CALL 'SFC766' (line 70).
- SST720.RPG lines 310/317: the SFLINO <= 5 filter for licensee stores is
  commented out (08038 stamp, 08/03/2018 "Chg chk licensee id <= 5" -- the
  restriction was removed, all licensee stores are now walked).
- SST721.RPG lines 45-46 and 347-372: the direct-print report (132 columns to
  LPRINTER) F-spec/L-spec/O-specs are commented out (260804 "Remove report");
  printing moved to SST722/SFC767 reading WRKDBT.
- SST721JQ.CLP header: 02/05/2014 "Remove Franchisee batch program" (SFC627
  call removed from the job).
- SST720CL.CLP line 59: `CALL MSGJOBQ 'SST721JQ'` (literal without PARM()) --
  a non-standard call form on the scheduled path; the immediate path (line 65)
  uses the standard form.
- Stale DSPF record text: "Event performance reporting selection screen"
  (SST720FM line 17-18) does not match the actual screen title.
- Staging note: staged RPG lines may carry a 5-character change-bar/stamp
  prefix in columns 1-5 (e.g. ` | `, `24022`, `30044`, `08038`, `25085`); the
  spec type is still in column 6 and the comment flag in column 7 (verified
  byte-level).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| WRKDLC | UPDATE open (screen), sequential read (SST721); member per run | Available (staged PF, shared utility) |
| WRKDPT | UPDATE open (screen), sequential read (SST721); member per run | Available (staged PF, shared utility) |
| WRKDBT | OUTPUT (SST721); member per run; also copied to WRKDBTL4 | Available (staged PF, shared utility; definition shared with the debtor module) |
| WRKDBTL4 | Source file, ADDLFMBR (job) | Not found |
| MENUCTL | CHAIN (key 1) then CLOSE | Available (CTLSRC) |
| MENUPRF | CHAIN by user ID | Available (staged PF, shared module folders) |
| SCHUAL | NOT opened (commented out) | Available (staged in SST930 module folder) -- not used by this module |
| TBLSTR | CHAIN (entered school) + sequential walk | Available (staged PF) |
| SFCSTR | SETLL + sequential walk | Not found |
| SGMCCTL1 | CHAIN (entered course) + sequential walk | Available (staged PF) |
| SGMCCT | CHAIN by course base number | Available (staged PF) |
| SGMCCUL2 | SETLL/READ by course base | Available (staged PF) |
| SGMCUX | CHAIN by unit + SETLL/READ in CUBOOK | Available (staged PF) |
| SGMCLSL3 | SETLL/READ by unit + store | Available (staged PF) |
| SSTMTML2 | SETLL/READ by class | Available (staged PF) |
| SGMCLJ | SETLL/READ by class | Available (staged PF) |
| SGMCLJL1 | CHAIN by class | Available (staged PF) |

### A.2 Programs

| Program | Availability | Notes |
|---|---|---|
| SST720CL | Available | Staged in module folder (this entry) |
| SST720 | Available | Staged in module folder |
| SST721JQ | Available | Staged in module folder |
| SST721 | Available | Staged in module folder |
| SST722 | Not found | Report program (prints from WRKDBT) |
| SFC767 | Not found | Companion report program (prints from WRKDBT) |
| SFC766 | Not found | Multi-store sub-screen (since 30/04/2014) |
| SST640 | Available (staged, shared utility) | Multi-course sub-screen |
| SST632 | Available (staged, shared utility) | Earlier store sub-screen (call commented out) |
| MBRGET | Available (staged, shared utility) | Run member name |
| ADDMBR | Available (staged, shared utility) | Add work file members |
| ADDLFMBR | Available (staged, shared utility) | Append WRKDBT member to WRKDBTL4 |
| ZAPMBR | Available (staged, shared utility) | Remove work file members |
| MENU16 | Available (staged, shared utility) | Job queue resolution (option 8228) |
| MSGJOBQ | Available (staged, shared utility) | Job status message |
| DATGET | Available (staged, shared utility) | System date |
| DATCHG | Available (staged, shared utility) | Date conversion SYS to YMD |
| DATE10 | Available (staged, shared utility) | System date with century |
| DATE05 | Available (staged, shared utility) | Date arithmetic (CUBOOK -1 day) |
| DAT505 | Available (staged, shared utility) | Century padding / conversion |
| DAT506 | Available (staged, shared utility) | Year-range validation |
| DAT507 | Available (staged, shared utility) | YMD/DMY conversion |
| IDATE | Available (staged, shared utility) | Calendar date validation |
| SGM525 | Available (staged, shared utility) | Date format validation |
| SGM527 | Available (staged, shared utility) | School authorisation |

### A.3 Display Files

| File | Availability |
|---|---|
| SST720FM | Available (staged in module folder) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST722RP | Not found |
| SST722R2 | Not found |

### A.5 Summary

| Category | Count |
|---|---|
| Database files (opened) | 17 (3 Not found in definition: WRKDBTL4, SFCSTR, plus SSTMTML2/SST640 area noted separately) |
| Programs called (live code) | 22 (4 Not found: SST722, SFC767, SFC766, and the retired SST632 counted as available-but-unused) |
| Display files | 1 |
| Printer files | 2 (2 Not found) |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST720CL.CLP | 71 | 01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book\SST720CL.CLP |
| SST720.RPG | 479 | 01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book\SST720.RPG |
| SST720FM.DSPF | 100 | 01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book\SST720FM.DSPF |
| SST721JQ.CLP | 53 | 01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book\SST721JQ.CLP |
| SST721.RPG | 373 | 01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book\SST721.RPG |
| WRKDBT.pf | staged | 01_SOURCE_FILE\_SUBPROGRAMS\WRKDBT.pf |
| WRKDLC.pf / WRKDPT.pf | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text in the staged source folder (not reproduced here). Staged RPG lines
carry change-bar/stamp prefixes in columns 1-5 (see 23.4); spec type is in
column 6, comment flag in column 7.

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2. Module S540 (SST720 family). Generated by takeover subagent for the S536-S540 batch. |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| SST720CL.CLP | MBRGET | Run member name | _SUBPROGRAMS |
| SST720CL.CLP | ADDMBR | Add member to WRKDPT / WRKDLC | _SUBPROGRAMS |
| SST720CL.CLP | SST720 | Selection screen (month, run date, run time, cancel code) | Same folder |
| SST720CL.CLP | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST720CL.CLP | SBMJOB | Submit SST721JQ (system command) | -- |
| SST720CL.CLP | MSGJOBQ | Job status message for SST721JQ | _SUBPROGRAMS |
| SST720CL.CLP | ZAPMBR | Remove WRKDLC / WRKDPT members (cancel path) | _SUBPROGRAMS |
| SST720.RPG | DATGET | System date (screen) | _SUBPROGRAMS |
| SST720.RPG | DATCHG | SYS to YMD conversion | _SUBPROGRAMS |
| SST720.RPG | DATE10 | System date with century | _SUBPROGRAMS |
| SST720.RPG | DAT507 | DMY to YMD (default month) and YMD to DMY (month check) | _SUBPROGRAMS |
| SST720.RPG | SGM525 | Month format check | _SUBPROGRAMS |
| SST720.RPG | DAT506 | Month and run date year-range check | _SUBPROGRAMS |
| SST720.RPG | DAT505 | Century padding (run date) | _SUBPROGRAMS |
| SST720.RPG | IDATE | Run date calendar check | _SUBPROGRAMS |
| SST720.RPG | SGM527 | School authorisation (entered school; all-schools walk) | _SUBPROGRAMS |
| SST720.RPG | SFC766 | Multi-store sub-screen (Cmd 02, since 30/04/2014) | Not found |
| SST720.RPG | SST640 | Multi-course sub-screen (Cmd 04) | _SUBPROGRAMS |
| SST720.RPG | (SST632) | (earlier store sub-screen -- commented out 30/04/2014) | -- |
| SST720.RPG | (CHAIN SCHUAL) | (commented out 24/02/2012 -- not executed) | -- |
| SST721JQ.CLP | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST721JQ.CLP | ADDMBR | Add WRKDBT member | _SUBPROGRAMS |
| SST721JQ.CLP | ADDLFMBR | Append WRKDBT member to WRKDBTL4 | _SUBPROGRAMS |
| SST721JQ.CLP | SST721 | Build WRKDBT detail | Same folder |
| SST721JQ.CLP | SFC767 | Report from WRKDBT | Not found |
| SST721JQ.CLP | SST722 | Report from WRKDBT | Not found |
| SST721JQ.CLP | ZAPMBR | Remove WRKDBTL4/WRKDBT/WRKDLC/WRKDPT members | _SUBPROGRAMS |
| SST721.RPG | DAT507 | DMY/YMD conversion (CUBOOK) | _SUBPROGRAMS |
| SST721.RPG | DAT505 | Century padding (CUBOOK) | _SUBPROGRAMS |
| SST721.RPG | DATE05 | Date -1 day (book period end) | _SUBPROGRAMS |
