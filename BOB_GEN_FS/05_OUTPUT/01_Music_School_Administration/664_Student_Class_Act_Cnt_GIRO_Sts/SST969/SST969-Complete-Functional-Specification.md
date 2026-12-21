# SST969 -- Student Class Act Cnt & GIRO Sts

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 of this document (also BR wiki section 5) |
| Figure 2 -- Component Dependency Graph | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 of this document |
| Figure 3 -- Program Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 12.4 / 9A of this document and the ERD document |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded Business Rules Wiki, full)
9. User Stories (embedded, full)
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

SST969 ("Print Student Cls Active Cnt & GIRO/Dep Sts", written 21/02/2016 by
Janice Tay per the program header) is the interactive half of the S664 menu
"Student Class Act Cnt & GIRO Sts". It presents a single selection screen in
which a school administration user chooses the school scope (one school,
several schools via the shared multi-select utility, or all authorized
schools), the year/month to report on, and an optional run-at date and time.
The controller SST969CL gates entry (SGM580), provisions a private member of
the WRKDLC work file for the run, and after a successful accept submits the
batch listing job SST970JQ -- immediately or scheduled -- to the print job
queue configured in system option 8228, announcing the submission via MSGJOBQ.

The actual listing (active student count per class with GIRO / direct-debit
status) is produced by SST970JQ, whose source is not staged: its content,
layout, data files and school scoping are Unable to determine from source
code. This module itself performs no master-data updates.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST969CL.CLP | 90 | CL controller: auth, work member lifecycle, job submit/schedule, announcement |
| SST969.RPG | 349 | OPM RPG selection program (screen loop, validations, work-file write) |
| SST969FM.DSPF | 75 | Display file, record SCRN1 (CF01/CF02/CF07; a PRINT keyword with no staged O-spec usage) |

Staged in 01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts. Called
utilities were read from 01_SOURCE_FILE\_SUBPROGRAMS (SST632, SGM527, SGM580,
DAT505, DAT506, DAT507, DATE10, IDATE, SGM525, MBRGET, ADDMBR, ZAPMBR,
MSGJOBQ) and the SST930 module folder (MENU16).

### 1.2 Scope

This document covers the staged module (controller, screen program, display
file) and the interfaces of the called utilities. It does not cover the
behaviour of the unstaged batch job SST970JQ; every statement about its
output reads "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST969CL.CLP (CL controller, 90 lines)

1. Declares variables including &PRGNM = 'SST969' and &MINLVL = 1.
2. RTVUSRPRF RTNUSRPRF(&ASUSR); CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR
   &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' THEN GOTO END.
   The PRGNM passed matches the controller's own program name -- no
   cross-naming quirk in this CLP.
3. CALL MBRGET PARM(&MBR1); CALL ADDMBR PARM('WRKDLC' &MBR1); OVRDBF
   FILE(WRKDLC) MBR(&MBR1) -- a fresh, private selection-list member for the
   run.
4. CALL PGM(SST969) PARM(&KEY1 &MTRNUM &WYM &XRUNDT &XRUNTM).
5. IF &KEY1 *EQ 'KA' (Cmd 01 / F1 return): DLTOVR FILE(WRKDLC); CALL ZAPMBR
   ('WRKDLC' &MBR1); GOTO END.
6. CHGVAR &CTLQS 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV
   &CTLQED &CTLQAL); &JOBQ = &CTLQAL (print job queue name).
7. Numeric-to-character conversions: &XSCHDT = &XRUNDT, &XSCHTM = &XRUNTM,
   &WYMC = &WYM.
8. IF &XRUNDT *NE 0 *AND &XRUNTM *NE 0 THEN SBMJOB CMD(CALL PGM(SST970JQ)
   PARM(&MTRNUM &WYMC &MBR1)) JOB(SST970JQ) JOBQ(&JOBQ) SCDDATE(&XSCHDT)
   SCDTIME(&XSCHTM); ELSE the same SBMJOB without SCDDATE/SCDTIME. The branch
   direction was verified against source: scheduled submission requires BOTH
   values (not inverted).
9. CALL MSGJOBQ PARM('SST970JQ'); END:.

### 2.2 SST969.RPG (OPM RPG selection program, 349 lines)

File assignments: SST969FM (CF, externally described workstation file --
clear + full pack), TBLSTR (IF, keyed), WRKDLC (UF, keyed, add allowed),
MENUPRF (IF, keyed), MENUCTL (IF, opened under program control UC).
Arrays: DSC 1..3 (screen description texts), ERR 1..15 with 8 entries
defined (error texts). Data areas include the TEMDAT/TEMMM/TEMDD date
overlay, the SDS (QPROG, QPARMS, QJOBN, QUSER), and the *ENTRY PLIST
(WCMDKY 2, MTRNUM, WYM, XRUNDT, XRUNTM) matching the controller's call.

Startup (lines 38-80): open MENUCTL, chain it with key literal '1' (failure
via indicator 99 not handled), close it; resolve the internal user number
INUSR# by chaining MENUPRF with the signed-in profile QUSER (0 when not
found); CALL DATGET for the 6-digit system date QDATE; DATCHG converts it to
XDATE/XCENT (YMD plus century); DATE10 returns the century-inclusive system
date SYSDAT (DDMMYYYY) for the header; DAT507 converts SYSDAT to YMD as
CURDTE; XXRUND and XRUNTM (the screen schedule fields) are zeroed, XRUNDT is
preset to QDATE; the school name field is pre-set to DSC text 2 "(Blank = all
authorised schools)" and MTRNUM to 'N'.

Main loop (START TAG, line 82): EXFMT SCRN1; SETOF 21 (release the school
highlight); MOVEA '000000' resets indicators 23-28; error line cleared. Key
handling: KA (F1, "Cmd 01 = Return") sets WCMDKY='KA' and exits; KB (F2,
"Cmd 02 = Multi School") calls SST632 and branches on the returned flag
('Y' -> zero the school number, set WTRNAM to DSC text 3 "Multi-selected",
seton 22 which hides/protects the school field; otherwise release 22, restore
text 2, MTRNUM='N'); then Year/Month validation (zero -> ERR 07; build
YYYYMM01, DAT507 to DMY, SGM525 validity -> ERR 08, DAT506 year range ->
utility message), the store check subroutine (when not multi-selected), and
the schedule block (skipped when XXRUND and XRUNTM are both zero); a failed
check sets its message and indicator and GOTO START. At the SKIP label, any
key other than KG loops back to START; KG (F7, "Cmd 07 = Accept Print")
executes the write subroutine WRTDTA, sets WCMDKY='KG' and returns with LR on.

Subroutines: CHKSTR (lines 283-314) validates the entered school -- zero
means "all authorised schools"; otherwise CHAIN TBLSTR by the school number
(not found -> ERR 01; found -> echo STRNAM) and CALL SGM527 (user number,
school number -> 'Y'/'N'; not 'Y' -> ERR 02). WRTDTA (lines 319-331) writes
the single entered school to the (overridden) WRKDLC member: when not
multi-selected and the school number is non-zero, MTRNUM='Y', WSTORE=school
number, CHAIN WRKDLC by the school number and ADD when the record is not yet
present. The O* table area defines the DSC and ERR array texts.

### 2.3 SST969FM.DSPF (display file, 75 lines)

One record format SCRN1 (24x80, *DS3; CHGINPDFT(CS); file-level PRINT keyword
that no staged O-spec uses). Function keys: CF01, CF02, CF07 -- mapping to
*INKA (F1), *INKB (F2), *INGK (F7); the screen labels them "Cmd 01 = Return",
"Cmd 02 = Multi School", "Cmd 07 = Accept Print". Fields: CTLCTR 40A and
CTLSCR 78A (control lines sharing names with MENUCTL fields), TIME (header
time, never assigned by the program), ERROR 60A (highlighted/blinking error
line), SYSDAT 8Y0 (header date with century, EDTWRD '  /  /    '), XXRUND
8Y0 (Run at Date, attributes on 24), XRUNTM 6Y0 (Run at Time, attributes on
25), WTRNUM 3Y0 EDTCDE(Z) (school number; ND/PR on 22, UL when not in
multi-mode), WTRNAM 40A (school name, pink), WYM 6Y0 (Year/Month, EDTWRD
'    /  '). All change marks in the staged copy sit in columns 1-6 with
column 7 blank on code lines; the file contains no column-7 '-' debug lines.

## 3. Functional Specification

### 3.1 Purpose

Collect and validate the parameters of a "Student Class Active Count &
GIRO/Direct-Debit Status" listing run (school scope, year/month, optional
schedule) and hand them to the batch listing job through the controller,
using a per-run WRKDLC member to carry the school selection.

### 3.2 Selection screen

Single screen (SCRN1). Header: identifier 'SST969', title "Student Class Act
Count & GIRO Sts- List", system date at row 1 column 70. Body: School number
(row 6, name echoed to its right), Year/Month YYYYMM (row 8), Run at Date
DD/MM/YYYY (row 14), Run at Time HH:MM:SS (row 16). Error line row 20;
command labels rows 22-23. The program is EXFMT-loop driven: every Enter or
function key re-runs the validations; failed checks re-display with the
message on the error line and the offending field highlighted (indicators
21/23/24/25 place reverse video and position the cursor; 22 hides/protects
the school field in multi-select mode).

### 3.3 User commands

| Key | Label | Effect |
|---|---|---|
| F1 (Cmd 01, *INKA) | Return | Exit to controller with WCMDKY='KA'; controller deletes the run member and ends |
| F2 (Cmd 02, *INKB) | Multi School | Call SST632 multi-select; 'Y' returned -> lock School field, show "Multi-selected"; otherwise restore normal mode |
| F7 (Cmd 07, *INGK) | Accept Print | After all validations pass: write the single entered school (if any) to WRKDLC, exit with WCMDKY='KG' |
| Enter | (unlabelled) | Run the validations only, screen redisplayed |

### 3.4 What the module does with the selections

On accept the controller receives MTRNUM (scope flag: 'Y' when the WRKDLC
member holds this run's schools -- single entered or multi-selected -- 'N'
for "all authorized schools"), WYM (year/month), XRUNDT/XRUNTM (schedule) and
knows the member name &MBR1. It resolves the job queue from option 8228 and
submits SST970JQ with parameters (&MTRNUM &WYMC &MBR1), scheduled only when
both schedule values are non-zero, then announces via MSGJOBQ.

### 3.5 Cancel behaviour

Cmd 01 anywhere in the loop exits immediately; nothing is written
(CHKSTR/WRTDTA only run on the accept path) and the controller's KA branch
removes the override and deletes the member (ZAPMBR). There is no
confirmation prompt.

## 4. Logical Application Structure

### 4.1 CL wrapper SST969CL (step sequence)

```
auth (SGM580 'SCH'/'1'/'SST969') -> member get/add/override (WRKDLC)
  -> CALL SST969 -> {KA: DLTOVR + ZAPMBR -> END}
  -> option 8228 -> JOBQ (MENU16)
  -> schedule branch (XRUNDT ne 0 AND XRUNTM ne 0): SBMJOB SST970JQ
     scheduled / else immediate
  -> MSGJOBQ 'SST970JQ' -> END
```

### 4.2 Interactive program SST969 (structure)

```
INIT: MENUCTL open/chain/close; INUSR# from MENUPRF(QUSER);
      system date trio (DATGET/DATCHG/DATE10/DAT507); XXRUND=0, XRUNTM=0;
      WTRNAM = "(Blank = all authorised schools)"; MTRNUM='N'
START: EXFMT SCRN1; release 21; reset indicators 23-28; clear ERROR
  KA -> WCMDKY='KA'; GOTO END
  KB -> CALL SST632 -> MTRNUM='Y': lock 22 + "Multi-selected"
                       else: release 22 + default text, MTRNUM='N'
  WYM: zero->ERR07; SGM525 validity->ERR08; DAT506 range->utility msg (23)
  N22: EXSR CHKSTR (TBLSTR existence -> ERR01; SGM527 authority -> ERR02) (21)
  schedule block (skipped when XXRUND=0 and XRUNTM=0):
    date zero -> ERR03(24); DAT505+IDATE -> ERR03(24); DAT506 -> utility(24);
    earlier than today -> ERR04(24); time zero -> ERR05(25);
    time range/components/same-day-not-future -> ERR06(25)
  SKIP: NKG -> GOTO START
  KG -> EXSR WRTDTA (single school -> WRKDLC ADD, MTRNUM='Y'); WCMDKY='KG'
END:  LR on; RETURN (parameters carry the outcome)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates, provisions the run member, and calls the screen
program. The user chooses the school scope (blank / single with existence and
authority checks / multi-select via SST632), the mandatory year/month (real
month within the allowed range) and, optionally, a valid future schedule pair.
Accept writes the single school to the member (when applicable) and returns;
the controller looks up the print job queue (option 8228) and submits job
SST970JQ -- scheduled only when both schedule fields are non-zero -- then
displays the MSGJOBQ confirmation. Cancel (Cmd 01) deletes the member and
submits nothing. The batch job later produces the listing (content: Unable to
determine from source code).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Student Class Act Cnt & GIRO Sts"] --> B["Controller SST969CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SST969"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["New WRKDLC member created and overridden for this run"]
    F --> G["Selection screen: School blank equals all authorised schools, Year/Month, Run at Date, Run at Time"]
    G --> H{"Cmd 01 Return pressed"}
    H -- "yes" --> I["Override dropped, run member deleted, no job submitted"]
    H -- "no" --> J{"Cmd 02 Multi School pressed"}
    J -- "yes" --> K["Multi-school selection utility SST632: marked schools written to run member"]
    K --> G
    J -- "no" --> L{"Cmd 07 Accept Print pressed"}
    L -- "no" --> M["Validation run: school exists and authorized, year-month valid, schedule valid"]
    M --> N{"Any validation failed"}
    N -- "yes" --> O["Error line shown, offending field highlighted, cursor placed there"]
    O --> G
    N -- "no" --> L
    L -- "yes" --> P["Single school added to run member when one was entered"]
    P --> Q["Print job queue read from system option 8228"]
    Q --> R{"Run at Date and Run at Time both entered"}
    R -- "yes" --> S["Submit batch job SST970JQ scheduled at run at date and time"]
    R -- "no" --> T["Submit batch job SST970JQ immediately"]
    S --> U["Job-queued confirmation shown via MSGJOBQ"]
    T --> U
    U --> V["End; batch job produces the listing"]
```

## 6. Decision Logic

| # | Condition | Result |
|---|---|---|
| 1 | SGM580 &CANCOD ne 'OK' | CLP ends before any screen or member work |
| 2 | MENUPRF chain fails | INUSR# = 0 (authority checks then run with user number 0) |
| 3 | Cmd 01 | WCMDKY='KA' -> CLP deletes member, no job |
| 4 | Cmd 02, SST632 returns 'Y' | indicator 22 set: school field hidden/protected, name = "Multi-selected"; schools are in the member |
| 5 | Cmd 02, SST632 returns 'N' | indicator 22 cleared, default name text, MTRNUM='N' |
| 6 | WYM = 0 | ERR 07 (indicator 23) |
| 7 | SGM525 flags the derived first-of-month | ERR 08 (23) |
| 8 | DAT506 flags the year | utility message (23) |
| 9 | School entered, not in TBLSTR | ERR 01 (21) |
| 10 | School entered, SGM527 not 'Y' | ERR 02 (21) |
| 11 | XXRUND = 0 and XRUNTM = 0 | schedule checks skipped (immediate run) |
| 12 | XXRUND = 0 and XRUNTM <> 0 | ERR 03 (24) |
| 13 | IDATE rejects converted date | ERR 03 (24) |
| 14 | DAT506 rejects run-at date | utility message (24) |
| 15 | scheduled century/date < system century/date | ERR 04 (24) |
| 16 | XRUNTM = 0 with date present | ERR 05 (25) |
| 17 | XRUNTM out of 0..235959 or minute/second part > 59 | ERR 06 (25) |
| 18 | scheduled date = today and XRUNTM < system time | ERR 06 (25) |
| 19 | key other than F7 at SKIP | screen redisplayed |
| 20 | F7 with everything valid | WRTDTA writes the single school (non-zero, not multi-mode, not already present), MTRNUM='Y', return 'KG' |
| 21 | CLP: &XRUNDT ne 0 AND &XRUNTM ne 0 | SBMJOB with SCDDATE/SCDTIME |
| 22 | otherwise | SBMJOB without schedule (immediate) |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Authenticated, member created | CALL SST969 | Screen loop |
| Screen loop | Enter with failed validation | Screen loop (message + highlight) |
| Screen loop | Cmd 02 | Multi-select utility; back to screen loop (multi-mode set or cleared) |
| Screen loop | Cmd 01 | Cancelled (controller deletes member; end) |
| Screen loop | Cmd 07 with all checks passed | Selection written; job submission (scheduled or immediate); announcement; end |
| End | -- | Batch job SST970JQ pending or running (output: Unable to determine from source code) |

No persistent application state changes across runs other than the WRKDLC
members (created per run; deleted on cancel; left in place after accept for
the batch job) and the MBRROLL counter advanced by MBRGET.
## 8. Business Rules (embedded Business Rules Wiki, full)

The complete Business Rules Wiki (SST969-Business-Rules-Wiki.md) is embedded below verbatim.

---

# Student Class Act Cnt & GIRO Sts

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Student Class Act Cnt & GIRO Sts module
(menu S664: controller program SST969CL, interactive program SST969, batch
listing job SST970JQ) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request a printed listing of the active
student count per class together with the GIRO / direct-debit payment status
of the students, for a chosen year and month. The user picks the school scope
(one school, several schools through a multi-selection screen, or -- when left
blank -- every school the user is authorized for), enters the year and month,
optionally gives a run-at date and time, and accepts. The controller then
submits the batch listing job to the configured print job queue and announces
the submission. The screen itself only collects and validates the selection;
the listing is produced by the batch job.

Source basis: staged members SST969CL.CLP (90 lines), SST969.RPG (349 lines),
SST969FM.DSPF (75 lines) in
01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts, plus staged copies of
the called utilities in 01_SOURCE_FILE\_SUBPROGRAMS. No live system access was
used; wherever the staged source cannot prove a behaviour, the statement reads
exactly "Unable to determine from source code."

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

The "Student Class Act Cnt & GIRO Sts" menu (screen title: "Student Class Act
Count & GIRO Sts- List") is a request-and-submit listing module. The user
defines which schools the report must cover, for which year and month, and
whether the run should happen now or at a scheduled date and time. On accept,
the chosen schools are written to a per-run selection list, a batch job is
submitted to the configured print job queue, and the user sees a confirmation
that the job was queued.

| Program | Type | Purpose |
|---|---|---|
| SST969CL | CL controller | Access check (SGM580); create a fresh member of the school-selection work file (MBRGET/ADDMBR plus override); run the selection screen; delete the member on cancel; resolve the print job queue from system option 8228 (MENU16); submit or schedule the batch listing job SST970JQ; announce the submission (MSGJOBQ) |
| SST969 | Interactive RPG | One selection screen: collect and validate the school scope (single or multi), the year/month, and the optional run-at date/time; write the accepted school selection to the work file; return the accept or cancel outcome |
| SST969FM | Display file | The selection screen (green-screen identifier 'SST969', title "Student Class Act Count & GIRO Sts- List"); also declares a print portion that no staged output specification uses |
| SST970JQ | Batch listing program (job) | Produces the actual "Student Class Active Count & GIRO/Dep Status" listing from the school-selection list, the year/month and the multi-selection flag. Source not staged: content, layout and data scope are Unable to determine from source code |

The module updates no master data. Its only writes are to the scratch
school-selection work file (one member per run) and to the member-roll file
that hands out those member names.

## 2. How to Access This Module

This module is offered as menu option "Student Class Act Cnt & GIRO Sts" (S No
664) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SST969'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 664) | (option number not confirmed from source) | SST969CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST969-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Student Class Act Count & GIRO Status Selection Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Choose One School or Leave the Choice Open | P0 | BR-004, BR-005, BR-006, BR-007 |
| US-003 | Multi-Select Several Schools | P1 | BR-008 |
| US-004 | Choose the Year and Month for the Listing | P0 | BR-009, BR-010, BR-011 |
| US-005 | Run Immediately or Schedule the Run | P1 | BR-012 to BR-017 |
| US-006 | Accept the Selection and Have the Job Submitted and Announced | P0 | BR-018, BR-019, BR-020, BR-021 |
| US-007 | Cancel the Run Without Leaving Scratch Data | P0 | BR-022 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SST969'. If the check does not return OK, the controller ends
immediately: no work file, no screen, no job (the failure presentation is the
shared check program's own).

Source: SST969CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SST969'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: Every run gets a fresh, private school-selection list

Before the screen opens, the controller asks the member-roll program (MBRGET)
for the next member name, adds that member to the school-selection work file
WRKDLC (ADDMBR), and overrides the file to that member for the rest of the
run. The screen program and the multi-selection utility then see only this
run's list; the member name is finally passed to the batch job so it reads
exactly this run's selections.

Source: SST969CL.CLP -- CALL MBRGET, CALL ADDMBR ('WRKDLC' &MBR1), OVRDBF
FILE(WRKDLC) MBR(&MBR1); &MBR1 passed as the third parameter of the SST970JQ
job.

### BR-003: The screen identifies the run and the user context

At start-up the program resolves the signed-in user's internal user number
from the menu profile table (no match leaves it at zero), reads the menu
control record that supplies the two screen control lines, shows the system
date (with century) in the header, and displays the school name area with the
prompt "(Blank = all authorised schools)".

Source: SST969.RPG -- chain of the user profile (from the system user id) to
MENUPRF to obtain the user number; open/chain/close of MENUCTL; screen date
field built by DATE10; school name pre-set to description text 2 ("(Blank =
all authorised schools)").

### BR-004: The school number is optional and means "all authorized schools" when blank

Leaving the School field blank (zero) is valid: the school name area shows
"(Blank = all authorised schools)" and the report scope is every school the
user is authorized for. On accept, nothing is written to the school-selection
list and the multi-selection flag stays 'N' (see BR-018, BR-020).

Source: SST969.RPG -- school number zero test in the store-check subroutine
(name set to text 2, no existence/authority call); write routine writes only
when the school number is non-zero.

### BR-005: An entered school must exist in the school (store) table

If a school number is entered, it must be present in the school/store table
(TBLSTR); otherwise "School selected does not exist." is shown and the school
field is highlighted with the cursor placed on it. When found, the school's
name is displayed next to the number.

Source: SST969.RPG -- chain of the entered school number to TBLSTR; on
not-found message 01 and highlight indicator 21; on found the school name
field is filled from the table.

### BR-006: An entered school must be one the user is authorized for

After the existence check, the shared school-authority program (SGM527) is
called with the user's internal user number and the entered school number. If
it does not answer 'Y', "You are not authorised to access this school." is
shown and the school field is highlighted.

Source: SST969.RPG -- CALL 'SGM527' (user number, school number, yes/no
result); result not 'Y' loads message 02 with highlight indicator 21. SGM527
itself checks the school-authority table (SCHUAL) plus the sales-team/staff
and school-extension data (staged in _SUBPROGRAMS).

### BR-007: School validation runs only when not in multi-select mode

The existence and authority checks above are skipped while the screen is in
multi-selection mode (see BR-008); in that mode the School field is hidden
and protected and its name area shows "Multi-selected".

Source: SST969.RPG -- the store-check subroutine is executed only when the
multi-select lock indicator (22) is off; indicator 22 hides/protects the
school number field (DSPF DSPATR(ND)(PR) on 22).

### BR-008: Cmd 02 opens the standard multi-school selection screen

Cmd 02 (labelled "Cmd 02 = Multi School") calls the shared school
multi-selection utility (SST632), which lists the user's authorized schools
and lets the user mark several of them. When the user accepts with at least
one school marked, the utility has written the chosen schools into this run's
school-selection list and the flag comes back 'Y': the School field is then
locked out and the name area shows "Multi-selected". Returning from the
utility or accepting with nothing marked brings the flag back 'N' and restores
the normal School field.

Source: SST969.RPG -- Cmd 02 handler calls SST632 and branches on the
returned flag ('Y' sets the multi-select lock 22 and text 3 "Multi-selected",
otherwise clears the lock and restores text 2). SST632.rpg (staged,
_SUBPROGRAMS) -- writes the marked schools to WRKDLC on accept, clears the
selections on return, and returns 'Y' only when the list holds records; its
header notes "This program stores the selected Schools in the WRKDLC file.
(Multi-Member)".

### BR-009: A year and month must be entered for the listing

The Year/Month field (YYYYMM, displayed as YYYY/MM) is mandatory. If it is
left blank (zero), "Year/Month must not be blank." is shown and the field is
highlighted with the cursor placed on it.

Source: SST969.RPG -- zero test on the Year/Month field, message 07,
highlight indicator 23.

### BR-010: The year/month must form a real calendar month

The entered six-digit year/month is combined with day 01, converted to a
day/month/year date, and validated by the shared calendar-validity program
(SGM525). An impossible month (for example month 13) is rejected with
"Year/Month must be in YYYYMM format." and the field is highlighted.

Source: SST969.RPG -- Year/Month built into YYYYMM01, converted by DAT507
(year-month-day to day-month-year), validity checked by SGM525, message 08,
indicator 23.

### BR-011: The year/month must fall within the allowed year range

The derived first-of-month date is also checked by the shared year-range
utility (DAT506). Outside the allowed range, the utility's own message text is
shown on the error line and the field is highlighted.

Source: SST969.RPG -- DAT506 called on the derived month date with the error
line as its message parameter; on failure indicator 23 is set and the screen
is redisplayed.

### BR-012: No schedule requested means immediate run

When both the Run at Date and the Run at Time are blank (both zero -- this is
also the as-started state of the screen: neither field is pre-filled), all
schedule validation is skipped and the controller submits the batch job for
immediate processing.

Source: SST969.RPG -- the two fields are zeroed before the first screen
display, and the both-zero test jumps straight past the schedule checks;
SST969CL.CLP -- the immediate (unscheduled) SBMJOB branch.

### BR-013: A run-at time without a run-at date is invalid

If the Run at Time holds a value but the Run at Date is blank, "Invalid Run at
Date entered." is shown and the date field is highlighted.

Source: SST969.RPG -- Run at Date zero test (reached only when the skip test
was not taken, i.e. the time is non-zero), message 03, highlight indicator 24.

### BR-014: The run-at date must be a valid calendar date within the allowed year range

The Run at Date (entered as DD/MM/YYYY) is converted to the system six-digit
form (DAT505) and validated for calendar correctness by IDATE; on failure
"Invalid Run at Date entered." is shown. The date is additionally checked by
the year-range utility (DAT506); on failure the utility's own message is
shown. In both cases the date field is highlighted.

Source: SST969.RPG -- DAT505 converts the entered 8-digit date to a 6-digit
system date plus century; IDATE on the converted date (message 03); DAT506 on
the entered date (utility-supplied message shown on the error line);
indicator 24.

### BR-015: The run-at date cannot be before today

A Run at Date earlier than the current system date is rejected with "Run at
Date cannot be before Current Date." The comparison is made century first,
then date; today and later dates are accepted.

Source: SST969.RPG -- scheduled-century/scheduled-date pair compared against
the system century/date pair obtained at program start, message 04, highlight
indicator 24.

### BR-016: A run-at date requires a run-at time

If the Run at Date is present but the Run at Time is 0, "Run at Time can only
be 0 if the Run at Date is blank." is shown and the time field is highlighted.

Source: SST969.RPG -- Run at Time zero test after the date checks, message
05, highlight indicator 25.

### BR-017: The run-at time must be a valid time, and in the future when the date is today

The Run at Time must lie between 0 and 23:59:59; its minute component (the
value divided by 100) and second component (the last two digits) must each be
59 or less. If the Run at Date is today, the Run at Time must also be later
than the current system time. Otherwise "Invalid Run at Time entered." is
shown and the time field is highlighted.

Source: SST969.RPG -- range test below 0 or above 235959, minutes and seconds
component tests, and the same-day comparison against the system time, all
raising message 06 with indicator 25.

### BR-018: Accept records the chosen school for the listing job

On Cmd 07 (Accept Print) with every validation passed: in single-school mode
with a school entered, the school number is written (if not already present)
to this run's school-selection list with the department part left at zero,
and the multi-selection flag is set to 'Y'. In blank mode nothing is written
and the flag remains 'N' -- the listing covers all authorized schools. In
multi-select mode the list was already written by the multi-selection utility
(BR-008).

Source: SST969.RPG -- write routine: when the multi-select lock is off and
the school number is non-zero, set the flag to 'Y', copy the school number to
the store field of the work file, chain the work file by the school number and
add the record when it is not yet present.

### BR-019: Accept submits the batch listing job to the configured queue

The controller reads the print job queue name from system option 8228 (shared
option lookup MENU16) and submits the batch listing program SST970JQ as job
SST970JQ on that queue, passing the multi-selection flag, the year/month (as
text), and the school-selection member name.

Source: SST969CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, &JOBQ taken from
the returned option value; SBMJOB CMD(CALL PGM(SST970JQ) PARM(&MTRNUM &WYMC
&MBR1)) JOB(SST970JQ) JOBQ(&JOBQ).

### BR-020: A valid schedule makes the job start later; otherwise it runs now

If both the run-at date and the run-at time came back non-zero from the
screen, the job is submitted with those schedule attributes; in every other
case (including the blank-default immediate run) the identical job is
submitted without schedule attributes, so it is released as soon as the queue
allows.

Source: SST969CL.CLP -- IF &XRUNDT *NE 0 *AND &XRUNTM *NE 0 THEN SBMJOB ...
SCDDATE(&XSCHDT) SCDTIME(&XSCHTM), ELSE the same SBMJOB without schedule
attributes. (Branch direction verified against source: scheduled only when
both are set -- not inverted.)

### BR-021: The submission is announced to the user

After submission (immediate or scheduled), the controller calls the shared
job-queue message program (MSGJOBQ) with the job reference 'SST970JQ', so the
user sees a confirmation that the job was queued.

Source: SST969CL.CLP -- CALL MSGJOBQ PARM('SST970JQ') after the SBMJOB
branch; MSGJOBQ (staged) displays the message screen carrying the job name,
the system date and the standard control lines.

### BR-022: Return cancels and deletes this run's selection list

Cmd 01 (Return) at any time ends the module. The interactive program returns
the cancel outcome; the controller drops the work file override and deletes
this run's member from the school-selection work file (ZAPMBR). No job is
submitted.

Source: SST969.RPG -- Cmd 01 handler sets the command key to KA and returns;
SST969CL.CLP -- IF &KEY1 *EQ 'KA' THEN DLTOVR FILE(WRKDLC) and CALL ZAPMBR
('WRKDLC' &MBR1) then END.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Student Class Act Cnt & GIRO Sts" from the menu; the
   controller SST969CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SST969'). If the check does not return OK, the run ends silently.
3. The controller gets the next member name, adds it to the school-selection
   work file WRKDLC and overrides the file to it (a private scratch list for
   this run).
4. The selection screen opens: School (name area pre-set to "(Blank = all
   authorised schools)"), Year/Month, Run at Date and Run at Time (both
   blank), header shows the system date.
5. The user either types one school number (validated for existence and
   authority, school name echoed), or presses Cmd 02 to multi-select schools
   (the School field then locks and shows "Multi-selected"), or leaves School
   blank for all authorized schools.
6. The user enters Year/Month (mandatory, must be a real month within the
   allowed year range) and optionally a valid, non-past Run at Date with a
   valid Run at Time later than now when the date is today.
7. On any validation failure the message appears on the red error line, the
   affected field is highlighted with the cursor on it, and the screen is
   redisplayed.
8. On Cmd 07 (Accept Print) with everything valid, a single entered school is
   added to the run's selection list and the accept outcome returns to the
   controller.
9. The controller reads system option 8228 for the print job queue name and
   submits job SST970JQ -- scheduled when a run-at date and time were given,
   otherwise immediately -- passing the multi-selection flag, the year/month
   and the selection-list member name.
10. The job-queued confirmation (MSGJOBQ, reference 'SST970JQ') is displayed.
11. The batch job SST970JQ later produces the listing as spooled output
    (content and layout: Unable to determine from source code -- SST970JQ not
    staged).
12. Cmd 01 (Return) at any time before accepting ends the run and deletes the
    selection-list member; no job is submitted.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Student Class Act Cnt & GIRO Sts"] --> B["Controller SST969CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SST969"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["New WRKDLC member created and overridden for this run"]
    F --> G["Selection screen: School blank equals all authorised schools, Year/Month, Run at Date, Run at Time"]
    G --> H{"Cmd 01 Return pressed"}
    H -- "yes" --> I["Override dropped, run member deleted, no job submitted"]
    H -- "no" --> J{"Cmd 02 Multi School pressed"}
    J -- "yes" --> K["Multi-school selection utility SST632: marked schools written to run member"]
    K --> G
    J -- "no" --> L{"Cmd 07 Accept Print pressed"}
    L -- "no" --> M["Validation run: school exists and authorized, year-month valid, schedule valid"]
    M --> N{"Any validation failed"}
    N -- "yes" --> O["Error line shown, offending field highlighted, cursor placed there"]
    O --> G
    N -- "no" --> L
    L -- "yes" --> P["Single school added to run member when one was entered"]
    P --> Q["Print job queue read from system option 8228"]
    Q --> R{"Run at Date and Run at Time both entered"}
    R -- "yes" --> S["Submit batch job SST970JQ scheduled at run at date and time"]
    R -- "no" --> T["Submit batch job SST970JQ immediately"]
    S --> U["Job-queued confirmation shown via MSGJOBQ"]
    T --> U
    U --> V["End; batch job produces the listing"]
```

## 6. Validation Rules

All validations run in the interactive program; any failure loads the message
onto the screen error line, highlights the affected field and places the
cursor on it, and re-displays the screen. Accept is processed only after a
pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Entered school exists in the school (store) table | School number | "School selected does not exist."; School field highlighted |
| V2 | Entered school is authorized for the user | School number (SGM527 check) | "You are not authorised to access this school."; School field highlighted |
| V3 | Year/Month must be entered | Year/Month | "Year/Month must not be blank."; Year/Month highlighted |
| V4 | Year/month must form a real calendar month | Year/Month (with day 01) | "Year/Month must be in YYYYMM format."; Year/Month highlighted |
| V5 | Year/month within allowed year range | derived first-of-month date | message supplied by the shared year-range program; Year/Month highlighted |
| V6 | No run-at time without run-at date | Run at Date blank, Run at Time entered | "Invalid Run at Date entered."; Run at Date highlighted |
| V7 | Run at Date is a valid calendar date | Run at Date | "Invalid Run at Date entered."; Run at Date highlighted |
| V8 | Run at Date within allowed year range | Run at Date | message supplied by the shared year-range program; Run at Date highlighted |
| V9 | Run at Date not before today | Run at Date vs current date | "Run at Date cannot be before Current Date."; Run at Date highlighted |
| V10 | Run at Time required when Run at Date present | Run at Time 0 with Run at Date entered | "Run at Time can only be 0 if the Run at Date is blank."; Run at Time highlighted |
| V11 | Run at Time a valid hh:mm:ss value | Run at Time range and components | "Invalid Run at Time entered."; Run at Time highlighted |
| V12 | Same-day run-at time must be after now | Run at Date = today, Run at Time at or before system time | "Invalid Run at Time entered."; Run at Time highlighted |

Notes: (a) V1 and V2 run only when a school number was entered and the screen
is not in multi-select mode; (b) V6 to V12 are skipped entirely when both the
Run at Date and the Run at Time are zero (immediate run).

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User profile (MENUPRF) | Maps the signed-in AS/400 profile to the internal user number used by the authority checks; a user with no profile row carries user number 0 | read once at start |
| School / store (TBLSTR) | The school (store) master; used to confirm the entered school exists and to echo its name | read-only lookup |
| School access authority (SCHUAL, plus sales-team/staff and school-extension data via SGM527) | Which schools the user's internal number may access | read-only check via SGM527 |
| School-selection list (WRKDLC, one member per run) | Scratch list of the schools the listing must cover; written by this program (single school) or by the multi-select utility (several schools) | write on accept, read by the batch job |
| Menu control (MENUCTL) | Control record read once at start; the two same-named control lines fill the screen control lines | its broader contribution is Unable to determine from source code |
| Member roll (file behind MBRGET, member roll not staged) | Hands out the next member name for the selection list | written via MBRGET |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Multi-selection flag, year/month, selection-list member, schedule, job queue | passed to SST970JQ on accept |
| Student class activity and GIRO status records (physical files Unable to determine from source code) | The class-level active student counts and GIRO / direct-debit statuses the batch job lists | read only, by SST970JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST969CL | Access check (user group 'SCH', minimum level 1, program 'SST969') | Available (staged, _SUBPROGRAMS - SAVED) |
| MBRGET | SST969CL | Next member name from the member roll (MBRROLL, file not staged) | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| ADDMBR | SST969CL | Add the new member to WRKDLC (retry logic) | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| SST969 | SST969CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SST969CL | System option 8228 lookup (print job queue name) | Available (CTLSRC; staged with real content in the SST930 module folder) |
| ZAPMBR | SST969CL | Delete the run's WRKDLC member on cancel (retry logic) | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| SST970JQ | SST969CL (SBMJOB) | Batch "Student Class Active Count & GIRO/Dep Sts" listing job | Not found |
| MSGJOBQ | SST969CL | Job-queued confirmation message | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SST632 | SST969 (Cmd 02) | Multi-school selection; writes marked schools to this run's WRKDLC member | Available (staged, _SUBPROGRAMS - SAVED, with SST632FM) |
| SGM527 | SST969 | School access authority check (user number, school number) | Available (staged, _SUBPROGRAMS - SAVED) |
| DATGET | SST969 | Retrieve the system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | SST969 (twice) | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | SST969 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SST969 (twice) | Date format conversion (YMD to DMY and back) | Available (CTLSRC; staged with real content) |
| SGM525 | SST969 | Calendar date validity check (8-digit) | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SST969 (twice) | Date year-range validation (supplies its own message) | Available (staged with real content) |
| DAT505 | SST969 | 8-digit to 6-digit date conversion with century | Available (staged with real content) |
| IDATE | SST969 | Calendar date validity check (6-digit system form) | Available (staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST969FM | SST969 | The selection screen (also declares a print portion that no staged output specification references) | Available (SCSRC) -- staged with this module |
| TBLSTR | SST969 (and SST632) | School/store master: existence check and name echo | Available; file definition staged (TBLSTR.pf in _SUBPROGRAMS, key STRNUM) |
| WRKDLC | SST969, SST632 (both), read by SST970JQ | School-selection list, one member per run (key: store + department) | Available; file definition staged (WRKDLC.pf in _SUBPROGRAMS) |
| MENUPRF | SST969 (and SST632) | AS/400 profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SST969 (and SST632) | Control record read once at start; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| TBLSTX | SST632, SGM527 | School extension (active-school flag); referenced only through those utilities | Not found (definition not staged; see _SUBPROGRAMS README) |
| SCHUAL | SGM527 | School access authority records | Available; definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by SST969CL) | Option 8228 = print job queue name | Available (CTLSRC); definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| MBRROLL | MBRGET | Member-name roll for work files | Not found (definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SST969' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter a single school | That school must exist (TBLSTR) and be authorized for the user (SGM527) | Message 02 on failure; the check is not re-run at accept time for the multi-select path (the utility performs its own checks) |
| Multi-select schools | The SST632 utility lists only authorized schools and checks each marked school via SGM527 (its source is staged) | Any per-school rejection presentation inside SST632 is its own |
| Blank school scope | No additional in-screen check | "All authorized schools" scope: whether the batch listing actually restricts rows to the user's authorized schools is Unable to determine from source code (SST970JQ not staged) |

Risk note: the listing covers class-level student activity and GIRO /
direct-debit status (financial) data. No per-school filter is visible in this
module's staged source beyond the entry gate and the entered-school checks; the
blank-scope enforcement lives in the unstaged batch job. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Eight of the fifteen table slots are defined and all eight are used
by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | School selected does not exist. | Entered school number not found in the school (store) table |
| 02 | You are not authorised to access this school. | SGM527 authority check fails for the entered school |
| 03 | Invalid Run at Date entered. | Run at Time given with Run at Date blank, or Run at Date not a valid calendar date |
| 04 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 05 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date present but Run at Time 0 |
| 06 | Invalid Run at Time entered. | Run at Time out of range, minute or second component above 59, or (for a same-day date) not after the current system time |
| 07 | Year/Month must not be blank. | Year/Month left blank |
| 08 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is displayed verbatim on the error
line when it flags a date. The description line shown in the school name area
when nothing is selected reads "(Blank = all authorised schools)"; after a
successful multi-selection it reads "Multi-selected".

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch listing program not staged | SST970JQ is not in staging: the report content, layout, source files (class activity and GIRO status data), and whether the listing is restricted to the user's authorized schools cannot be documented. | BR-019, BR-020; US-006 |
| Blank-scope authorization unverifiable | With School left blank the screen applies no school filter; enforcement for "all authorized schools" must live in the unstaged batch job. | BR-004; US-002, US-006 |
| Accepted runs leave their member behind | The selection-list member is deleted only on cancel (Cmd 01). After accept it persists for the batch job; any cleanup afterwards is inside the unstaged SST970JQ (Unable to determine from source code). | BR-002, BR-022; US-006, US-007 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-003, BR-010, BR-014, BR-015 |
| User number defaults to 0 | If the signed-in profile has no MENUPRF row, the internal user number is 0; the SGM527 authority check then runs with user number 0. Outcome: Unable to determine from source code. | BR-003, BR-006 |
| Unused key-list and unmatched screen fields | A store key list (user number plus store) is declared but the actual lookup uses the school number alone; the header Time field and the two control lines are output fields the staged program never assigns (control lines only fill if the menu control read succeeds). Harmless, as-coded. | BR-003, BR-005 |
| Display file declares a print portion | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listing is produced by the batch program. | US-001 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | BR-019; US-006 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SST970JQ** (the batch report generator) so the
   end-to-end report behaviour -- the class active-count and GIRO/direct-debit
   status logic and the school scoping -- is known and documented.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Retire the member-per-run scratch list**: a session table or spool
   parameter would replace the MBRGET/ADDMBR/ZAPMBR member roll mechanism and
   the leftover-member issue after accepted runs.
4. **Clarify the blank-scope authorization model**: decide and document
   whether "all authorized schools" filtering belongs in the request or in the
   report program, and make it testable.
5. **Clean up dead artefacts**: the unused store key list, the unassigned
   header Time field, and the unused print portion in the display file.
6. **Keep the schedule rules as business policy**: the paired run-at
   date/time rules (both or neither, not in the past, same-day time in the
   future) are consistent and can be lifted directly into a modern scheduler
   form.

## 9. User Stories (embedded, full)

The complete User Stories document (SST969-User-Stories.md) is embedded below verbatim.

---

# Student Class Act Cnt & GIRO Sts

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Student
Class Act Cnt & GIRO Sts module (SST969CL/SST969) from the perspective of the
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
| Module | Student Class Act Cnt & GIRO Sts (S664) |
| Primary Program | SST969 |
| Controller | SST969CL |
| Batch report generator | SST970JQ (submitted as job SST970JQ) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Student Class Activity / GIRO and Direct Debit Status |
| Primary Users | School administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST969CL.CLP, SST969.RPG, SST969FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (entry access check, fresh scratch selection list) |
| Epic 2: Choosing the School Scope | US-002, US-003 | One school, several schools (multi-select), or all authorized schools |
| Epic 3: Choosing the Period | US-004 | Year and month for the listing |
| Epic 4: Scheduling | US-005 | Run now or schedule for a later date and time |
| Epic 5: Executing or Cancelling | US-006, US-007 | Accept, job submission and announcement; cancel with cleanup |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Student Class Act Cnt & GIRO Sts" (S No 664; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SST969').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST969CL |

---

## Epic 1: Access

---

### US-001 | Open the Student Class Act Count & GIRO Status Selection Screen

**As a** school administration user,
**I want to** open the "Student Class Act Count & GIRO Sts- List" screen,
**so that** I can arrange a run of the class active-count and GIRO/direct-debit
status listing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SST969'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then a fresh, private school-selection list
  for this run is created before the screen opens (a new member of the
  school-selection work file, visible only to this run and named to the
  report job later).
- Given the entry check passes, then the screen shows the program reference
  'SST969', the title "Student Class Act Count & GIRO Sts- List", the current
  system date (day/month/year) in the header, an empty School field whose
  name area reads "(Blank = all authorised schools)", an empty Year/Month
  field (format hint "(YYYYMM)"), and empty Run at Date "(DD/MM/YYYY)" and
  Run at Time "(HH:MM:SS)" fields.
- Given I am on the screen, then nothing is printed and no job is submitted
  until I press Cmd 07 (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (fresh
selection list), BR-003 (screen context) -- Business Rules Wiki sections 4
and 9

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen identifier: 'SST969' at row 1
column 3)

Header row 1 shows a control line at column 18, "Date.:" at column 63 and the
current system date (underline, yellow) at column 70. Row 2 shows the title
"Student Class Act Count & GIRO Sts- List" at column 18 and "Time.:" at
column 63 (the adjacent time field is defined on the screen but never
assigned by the staged program, so it displays blank). Command labels: 'Cmd
01 = Return' at row 22 column 2, 'Cmd 07 = Accept Print' at row 22 column 59
(green) and 'Cmd 02 = Multi School' at row 23 column 2. The highlighted error
line is at row 20 column 11; a second control line sits at row 21.

---

## Epic 2: Choosing the School Scope

---

### US-002 | Choose One School or Leave the Choice Open

**As a** school administration user,
**I want to** enter a single school number, or leave the field blank for every
school I am authorized for,
**so that** the listing covers exactly the schools I am responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave School blank, then the name area keeps reading "(Blank = all
  authorised schools)", on accept nothing is added to the school-selection
  list, and the report job is told the scope is "all authorized schools"
  (flag 'N'); whether the unstaged report program truly limits rows to my
  authorized schools is: Unable to determine from source code.
- Given I enter a school number that does not exist in the school (store)
  table, then "School selected does not exist." is shown, the School field is
  highlighted and the cursor is placed on it; Accept is blocked until
  corrected.
- Given I enter an existing school that I am not authorized for, then "You
  are not authorised to access this school." is shown and the School field is
  highlighted (the check runs against the school access authority data).
- Given I enter an existing school I am authorized for, then the school's name
  is displayed next to the number, and on accept that school is recorded in
  the run's school-selection list and the scope flag becomes 'Y'.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-018 (Business
Rules Wiki, section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen
(green-screen identifier: 'SST969'). "School.............:" at row 6 column
10; the 3-digit school number field at row 6 column 31 (zero-suppressed,
underlined for entry); the 40-character school name area at row 6 column 36
(pink). On error the school field reverses and the cursor is placed on it; in
multi-select mode (see US-003) the field is hidden and protected.

---

### US-003 | Multi-Select Several Schools

**As a** school administration user,
**I want to** mark several schools at once on a selection screen,
**so that** one listing run can cover a group of schools instead of one.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 02 (Multi School), then the standard school
  multi-selection screen opens, listing the schools I am authorized for.
- Given I mark schools there and accept, then the marked schools are written
  into this run's school-selection list, my screen returns with the School
  field hidden and protected, the name area reading "Multi-selected", and the
  scope flag set to 'Y'.
- Given I accept the multi-selection without marking any school, or return
  from it, then the selection list is cleared, the School field is restored
  for normal entry, the name area again reads "(Blank = all authorised
  schools)" and the scope flag is 'N'.
- Given I am in multi-select mode, then the single-school existence and
  authority checks are skipped (the multi-selection utility performs its own
  authority checks, including an active-school check).
- Given any screen re-display, then the multi-select mode stays in effect
  until I press Cmd 02 again and leave without a selection or press Cmd 01.

**Business Rules Covered:** BR-007, BR-008 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the shared multi-school selection screen of the multi-selection
utility (SST632/SST632FM, staged in _SUBPROGRAMS), invoked from Cmd 02 of the
selection screen (label 'Cmd 02 = Multi School' at row 23 column 2).

---

## Epic 3: Choosing the Period

---

### US-004 | Choose the Year and Month for the Listing

**As a** school administration user,
**I want to** choose the year and month the listing reports on,
**so that** the class active-count and GIRO status run covers exactly the
period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Year/Month blank and press Cmd 07, then "Year/Month must not
  be blank." is shown, the field is highlighted and the cursor placed on it.
- Given I enter a value that cannot form a real calendar month (for example a
  month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is highlighted.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is highlighted.
- Given I enter a valid year/month, then it is accepted and, on Accept, is
  passed to the report job as the reporting period.

**Business Rules Covered:** BR-009, BR-010, BR-011 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen
(green-screen identifier: 'SST969'). "Year/Month.........:" at row 8 column
10; the 6-digit field at row 8 column 31 (displayed with a slash mask
"    /  ") and the format hint "(YYYYMM)" at row 8 column 40. On error the
field reverses and the cursor is placed on it.

---

## Epic 4: Scheduling

---

### US-005 | Run Immediately or Schedule the Run

**As a** school administration user,
**I want to** either run the listing now or schedule it for a later date and
time,
**so that** the report is produced at a time that suits the month-end or
collection process.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank (the way the screen
  opens -- neither field is pre-filled), then no schedule validation runs
  and, on Accept, the job is submitted immediately.
- Given I enter a Run at Time but leave the Run at Date blank, then "Invalid
  Run at Date entered." is shown and the date field is highlighted.
- Given I enter a Run at Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the date field is highlighted;
  given the date is outside the allowed year range, then the message
  supplied by the shared year-range program is shown and the date field is
  highlighted.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be
  before Current Date." is shown and the date field is highlighted; today and
  later dates are accepted.
- Given I enter a Run at Date but leave the Run at Time at 0, then "Run at
  Time can only be 0 if the Run at Date is blank." is shown and the time
  field is highlighted.
- Given I enter a Run at Time after 23:59:59, or a minute or second component
  greater than 59, then "Invalid Run at Time entered." is shown and the time
  field is highlighted.
- Given the Run at Date is today and the Run at Time is not after the current
  system time, then "Invalid Run at Time entered." is shown and the time
  field is highlighted.
- Given a valid date and time were entered, then the job is submitted with
  those schedule attributes; in every other accepted case it is released to
  the job queue immediately.

**Business Rules Covered:** BR-012 to BR-017, BR-020 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen
(green-screen identifier: 'SST969'). "Run at Date.........:" at row 14 column
10 with the 8-digit field at row 14 column 32 (mask "  /  /    ") and the
format hint "(DD/MM/YYYY)" at column 44; "Run at Time.........:" at row 16
column 10 with the 6-digit field at row 16 column 32 (mask "  :  :  ") and
the format hint "(HH:MM:SS)" at column 44. On error the field reverses, is
underlined and the cursor is placed on it.

---

## Epic 5: Executing or Cancelling

---

### US-006 | Accept the Selection and Have the Job Submitted and Announced

**As a** school administration user,
**I want to** accept my selection and have the report job queued for me
automatically,
**so that** the listing is produced without further steps and I see that the
job has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SST970JQ is not staged; report contents and layout cannot be documented)

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print), then
  the screen closes; if I had entered a single school, it is recorded in this
  run's school-selection list (once only) and the multi-selection flag is
  set to 'Y'; if School was blank, nothing is written and the flag remains
  'N'; if I had multi-selected, the marked schools are already in the list.
- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (shared option
  lookup) and submits the batch listing program SST970JQ as batch job
  SST970JQ on that queue, passing the multi-selection flag, the year/month
  (as text) and the run's selection-list member name.
- Given I gave a valid Run at Date and Run at Time, then the job is scheduled
  to start at that date and time; otherwise it is released to the job queue
  for immediate processing (verified against the controller source: the
  scheduled branch requires both values).
- Given the job is submitted, then a confirmation message about the submitted
  job is displayed (shared job-queue message program, message source
  'SST970JQ').
- Given the job runs, then it produces the class active-count and
  GIRO/direct-debit status listing for the requested year/month and school
  scope; the report contents, layout and source files: Unable to determine
  from source code (SST970JQ not staged).
- Given the run was accepted, then this run's selection-list member is not
  deleted by the controller (the batch job needs it; any later cleanup is
  inside the unstaged batch job).

**Business Rules Covered:** BR-018, BR-019, BR-020, BR-021 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen.
Command label 'Cmd 07 = Accept Print' at row 22 column 59 (green). The
submission itself happens after the screen closes; the user returns to the
menu and sees the job-queued announcement.

---

### US-007 | Cancel the Run Without Leaving Scratch Data

**As a** school administration user,
**I want to** press Return at any time and walk away,
**so that** an abandoned request leaves no scratch data and submits no job.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any time, then the screen closes, the
  controller deletes this run's member of the school-selection work file and
  ends; no job is submitted.
- Given I had already multi-selected schools and then press Cmd 01, then the
  member holding those marked schools is deleted with the same cleanup
  (deleting the member discards the marked schools).
- Given the cancel path is taken, then the file override installed for the
  run is removed before the member deletion.

**Business Rules Covered:** BR-002, BR-022 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen.
Command label 'Cmd 01 = Return' at row 22 column 2. No confirmation prompt
exists in the staged source.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SST970JQ is not in staging; report contents, layout, underlying class/GIRO data files, and whether the listing is restricted to the user's authorized schools cannot be documented. | US-006 |
| Blank-scope authorization unverifiable | "Blank = all authorised schools" carries no filter in the staged screen source; enforcement must live in the unstaged batch job. | US-002, US-006 |
| Accepted runs leave their member behind | Cleanup on cancel is complete (Cmd 01 deletes the member), but after an accepted run the member survives for the batch job; post-run cleanup is inside the unstaged SST970JQ: Unable to determine from source code. | US-006, US-007 |
| Staged date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable. | US-001, US-004, US-005 |
| User number defaults to 0 | A signed-in profile without a menu-profile row yields internal user number 0 for the authority check; the resulting behaviour is Unable to determine from source code. | US-001, US-002 |
| Unused header time field | The header "Time.:" field is displayed but never assigned by the staged program, so the header clock shows blank. As-coded behaviour. | US-001 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SST970JQ** (the batch report generator) so the
   end-to-end report behaviour, including GIRO/direct-debit status logic and
   school scoping, is known.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Retire the member-per-run scratch list** (MBRGET/ADDMBR/ZAPMBR member
   roll) in favour of a session table or job parameter; this also removes the
   leftover-member issue after accepted runs.
4. **Clarify the blank-scope authorization model** and make the
   "all authorized schools" restriction explicit and testable.
5. **Keep the paired schedule rules** (both date and time or neither, not in
   the past, same-day time in the future) -- they are consistent and map
   directly onto a modern scheduler form.
6. **Clean up dead artefacts**: the unused store key list in the school check,
   the unassigned header Time field, and the unused print portion of the
   display file.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts\SST969FM.DSPF*

## 9A. Embedded ERD (Business View)

The complete ERD document (SST969-ERD.md) is embedded below verbatim. In the standalone ERD document this content begins directly with the entity overview; the erDiagram block is its section 2.

---

# Student Class Act Cnt & GIRO Sts

## Entity Relationship Diagram (Business View)

> **Module:** Student Class Act Cnt & GIRO Sts (SST969CL / SST969)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SST969FM (display file, not an entity), TBLSTR, WRKDLC, MENUPRF, MENUCTL, OPTIONS (read via MENU16), SCHUAL, TBLSTX, MBRROLL (referenced through the called utilities)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER_PROFILE | MENUPRF | User profile | Maps the signed-in AS/400 profile to the internal user number used by the school authority check; key source of the "user number" carried into every authority test |
| SCHOOL | TBLSTR | Store number | School / store master: proves an entered school exists and supplies its name |
| SCHOOL_SELECTION | WRKDLC (one member per run) | Billing store, billing department | Scratch list of the schools this run must cover; written by SST969 (single school) or by the multi-select utility (several schools); read by the batch job |
| MEMBER_ROLL | MBRROLL (read and updated by MBRGET) | Unable to determine from source code | Hands out the next work-file member name so each run gets a private selection list |
| SCHOOL_AUTHORITY | SCHUAL (read by SGM527) | User number, school number | Backs the "you are not authorised to access this school" check |
| SCHOOL_STATUS | TBLSTX (read by SGM527 and SST632) | Unable to determine from source code | School extension data holding the active-school flag consulted by the authority check and the multi-select utility |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; its two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS (read via MENU16) | Option number | Option 8228 names the print job queue for the listing job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: multi-selection flag, year/month, selection-list member, schedule, job queue |
| STUDENT_CLASS_ACTIVITY | Unable to determine from source code | Unable to determine from source code | The class-level active student counts the batch job lists for the requested year/month |
| STUDENT_GIRO_STATUS | Unable to determine from source code | Unable to determine from source code | The GIRO / direct-debit payment status of students the batch job lists |

Note: this module writes no master or transactional data. Its only physical
writes are the per-run selection records in WRKDLC (plus the scratch member
itself, added by the controller and deleted again on cancel) and the
member-number roll advanced by MBRGET.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PROFILE ||--o{ SCHOOL_SELECTION : "user's accepted run records the schools"
    SCHOOL ||--o{ SCHOOL_SELECTION : "each selected school is validated against the school master"
    USER_PROFILE ||--o{ SCHOOL_AUTHORITY : "holds school access rights for"
    SCHOOL ||--o{ SCHOOL_AUTHORITY : "is granted to users by"
    SCHOOL ||--|| SCHOOL_STATUS : "carries active status in"
    MEMBER_ROLL ||--o{ SCHOOL_SELECTION : "assigns a private member to each run"
    USER_PROFILE ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    SCHOOL_SELECTION ||--o{ STUDENT_CLASS_ACTIVITY : "selected schools scope the class rows read by the batch job"
    REPORT_JOB_REQUEST ||--o{ STUDENT_CLASS_ACTIVITY : "year and month scope the class rows read by the batch job"
    STUDENT_CLASS_ACTIVITY ||--o{ STUDENT_GIRO_STATUS : "counts relate to students whose payment status is listed"

    USER_PROFILE {
        string USER_PROFILE PK
        numeric INTERNAL_USER_NO
        string DEFAULT_MENU
        numeric DEFAULT_GL_COMPANY
    }

    SCHOOL {
        numeric SCHOOL_NO PK
        string SCHOOL_NAME
        numeric REGION_NO
        string STORE_TYPE
    }

    SCHOOL_SELECTION {
        numeric BILLING_STORE PK
        numeric BILLING_DEPT PK
        numeric TOTAL_CHARGES
    }

    MEMBER_ROLL {
        string MEMBER_NAME
    }

    SCHOOL_AUTHORITY {
        numeric USER_NO PK
        numeric SCHOOL_NO PK
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NO PK
        string ACTIVE_FLAG
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    REPORT_JOB_REQUEST {
        string MULTI_SELECT_FLAG
        string YEAR_MONTH
        string SELECTION_MEMBER
        string SCHEDULE_DATE
        string SCHEDULE_TIME
        string JOB_QUEUE
    }

    STUDENT_CLASS_ACTIVITY {
        string RECORD_LAYOUT
    }

    STUDENT_GIRO_STATUS {
        string RECORD_LAYOUT
    }
```

STUDENT_CLASS_ACTIVITY and STUDENT_GIRO_STATUS each carry a single placeholder
attribute: their physical files and layouts are not staged, so no field names
are claimed (see section 6).

---

## 3. Entity Definitions

### 3.1 USER_PROFILE (MENUPRF)

Menu profile file: one row per AS/400 user profile. Chained by the signed-in
profile at program start to obtain the internal user number; a user with no
row here keeps user number 0. Available (CTLSRC); file definition staged
(MENUPRF.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | AS/400 user profile (the key; matched to the signed-in user) |
| MENUSR | numeric 5 0 | Internal user number -- the value used in every school authority test |
| MENDEF | char 6 | Default menu (not used by this module) |
| MENJBD | char 10 | Default job description (not used) |
| MENPRQ | char 10 | Override output queue (not used) |
| MENUJQ | char 10 | User's override job queue (not used -- the controller takes the job queue from system option 8228, not from here) |
| MENCMP | numeric 3 0 | Default general ledger company (not used) |

### 3.2 SCHOOL (TBLSTR)

School / store master ("MMS Store Table"). Read by the school check and by the
multi-select utility. Definition staged (TBLSTR.pf in _SUBPROGRAMS, key
STRNUM).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric 3 0 | School / store number (the key tested on entry) |
| STRNAM | char 30 | School name (echoed on the screen when the school is found) |
| REGNUM | numeric 3 0 | Region number (not used by this module) |
| STRTYP | char 1 | Store type (not used by this module) |
| (other fields) | as staged | Address, phone, retail and financial attributes present in the staged definition but not referenced by this module |

### 3.3 SCHOOL_SELECTION (WRKDLC, one member per run)

School-selection scratch list. The controller creates a fresh member, adds it
and overrides the file to it; the screen program adds the single entered
school, or the multi-select utility writes the marked schools; the batch job
is handed the member name. Definition staged (WRKDLC.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | numeric 3 0 | Billing store -- holds the selected school number |
| WDEPT | numeric 3 0 | Billing department -- left at zero by this module |
| WCHARG | numeric 9 2 | Total charges (work field of the file's original delivery-charge purpose; not used here) |
| WCAMTD / WCAMTT / WCAMTO | numeric 9 2 | Type D / T / O charge amounts (not used here) |

### 3.4 MEMBER_ROLL (MBRROLL, accessed through MBRGET)

Roll file from which the next member name is taken and written back, so that
concurrent runs each receive a distinct WRKDLC member. Behaviour known from
the staged MBRGET source (chain the roll, add one to the stored counter, build
the name with a leading M, then add or update the roll row). File definition:
Not found (definition not staged).

| Field | Type | Business meaning |
|---|---|---|
| MEMBER_NAME | char 8 | Generated work-file member name (M plus a running number) |
| (key and counter fields) | Unable to determine from source code | The roll's key field and stored counter are not visible without the file definition |

### 3.5 SCHOOL_AUTHORITY (SCHUAL, read through SGM527)

School access authority records keyed by internal user number and school
number; the shared authority program SGM527 chains this pair and also consults
the school status and sales-team/staff data before answering 'Y' or not. File
definition staged (SCHUAL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_NO | numeric 5 0 | Internal user number |
| SCHOOL_NO | numeric 3 0 | School the user may access |
| (other fields) | Unable to determine from source code | Field names within SCHUAL are not referenced by this module's staged source |

### 3.6 SCHOOL_STATUS (TBLSTX, read through SGM527 and SST632)

School extension data carrying the active-school flag checked by the authority
program and by the multi-select utility. Definition: Not found (not staged);
its role is documented from the staged SGM527 / SST632 sources and the
_SUBPROGRAMS README.

| Field | Type | Business meaning |
|---|---|---|
| SCHOOL_NO | numeric | School the row describes (Unable to determine from source code -- field name not visible) |
| ACTIVE_FLAG | char 1 | Active-school indicator consulted before access is granted |

### 3.7 MENU_CONTROL (MENUCTL)

Menu control file. Opened, chained and closed at program start; no MENUCTL
field is referenced by name in the staged program, except that the two
same-named control lines (CTLCTR, CTLSCR) are merged with the display-file
fields of the same names and fill the two screen control lines. Available
(CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CTLCTR | char 40 | First screen control line (row 1, reverse video) |
| CTLSCR | char 78 | Second screen control line (row 21) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged definition but not referenced by this module |

### 3.8 SYSTEM_OPTION (OPTIONS, read via MENU16)

System options table read through the shared option-lookup program MENU16
(staged with real content in the SST930 module folder). Definition staged
(OPTIONS.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO | numeric | Option number; 8228 = print job queue name for the listing job (per the controller comment) |
| OPTION_VALUE | char 10 | The option-table value stored into the job-queue variable (in the staged MENU16 source the field stored is the one labelled alarm-queue-name) |

The business meaning of option 8228 is maintained outside this module's source.

### 3.9 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SST970JQ.
No record is written to any file; the values travel as job parameters plus the
job schedule attributes, alongside the WRKDLC member that carries the school
scope.

| Field | Type | Business meaning |
|---|---|---|
| MULTI_SELECT_FLAG | char 1 | 'Y' = restrict the listing to the schools in the selection list (single school entered or multi-selected); 'N' = all authorized schools |
| YEAR_MONTH | char 6 | The reporting year and month as entered (YYYYMM) |
| SELECTION_MEMBER | char 8 | Name of this run's WRKDLC member holding the selected schools |
| SCHEDULE_DATE | char 6 | Job start date (only when a schedule is given) |
| SCHEDULE_TIME | char 6 | Job start time (only when a schedule is given) |
| JOB_QUEUE | char 10 | Target print job queue name (from option 8228) |

### 3.10 STUDENT_CLASS_ACTIVITY (physical file Unable to determine from source code)

The class-level records holding the active student counts that the listing
reports for the requested year/month and school scope. Read only by SST970JQ,
whose source is not staged, so the file name and layout are Unable to
determine from source code. The single diagram attribute RECORD_LAYOUT is a
placeholder, not a field claim.

### 3.11 STUDENT_GIRO_STATUS (physical file Unable to determine from source code)

The GIRO / direct-debit payment status of the students shown alongside the
class active counts. Same status as 3.10: name and layout Unable to determine
from source code.

---

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER_PROFILE -- SCHOOL_AUTHORITY | One-to-many | The internal user number from the menu profile drives the school authority lookup performed for an entered school and inside the multi-select utility |
| SCHOOL -- SCHOOL_AUTHORITY | One-to-many | Each school appears in the authority records of the users entitled to it |
| SCHOOL -- SCHOOL_STATUS | One-to-one | The active-school flag consulted by the authority and multi-select checks belongs to the school |
| USER_PROFILE -- SCHOOL_SELECTION | One-to-many | Each accepted run writes the chosen schools of that user into its own private WRKDLC member |
| SCHOOL -- SCHOOL_SELECTION | One-to-many | Every selection record names one school; a single-entered selection must already have passed the existence and authority checks |
| MEMBER_ROLL -- SCHOOL_SELECTION | One-to-many | The roll assigns a distinct member (a distinct selection list) to each run |
| USER_PROFILE -- REPORT_JOB_REQUEST | One-to-many | Each Accept creates one report job request for that user |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| SCHOOL_SELECTION -- STUDENT_CLASS_ACTIVITY | One-to-many | When the scope flag is Y, the selected schools scope the class rows the batch job reads (the files themselves are not staged) |
| REPORT_JOB_REQUEST -- STUDENT_GIRO_STATUS | One-to-many | The requested year/month and school scope determine the GIRO / direct-debit statuses the batch job lists |

---

## 5. Key Design Notes

1. **Request plus scratch list.** Unlike the pure request-and-submit listing
   modules in this family (for example SPM798, S651), this module writes a
   physical selection list: the controller creates a private WRKDLC member,
   the screen or the multi-select utility fills it, and the member name is
   passed to the batch job. Cancel deletes the member; an accepted run leaves
   it for the batch job to consume.
2. **The scratch file is borrowed.** WRKDLC is a delivery-charge work file
   (fields for charge amounts) reused by this module and its siblings purely
   for its store-plus-department key; only the store field carries meaning
   here.
3. **The batch job owns the data access.** All reading of class activity and
   GIRO status data happens in SST970JQ, which is not staged; both entities
   are shown as logical consumers with undetermined layouts.
4. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source. The user-specific job queue field on the menu
   profile (MENUJQ) is deliberately not used by the controller.
5. **Two-level authorization.** An entry gate (SGM580, user group 'SCH',
   minimum level 1, program 'SST969') plus a per-school test (SGM527 against
   the school authority and school status data). In blank-scope mode only the
   entry gate runs in this module; row-level scoping is the batch job's
   concern and cannot be verified.
6. **No referential integrity anywhere.** Every lookup (menu profile, school
   master, authority, option table, member roll) is an unenforced chain; all
   validation in the module is user-input validation on the screen.

---

## 6. Known Gaps and Migration Notes

- **SST970JQ is not staged.** The physical class-activity and GIRO status
  files, their layouts, the active-count rule, the GIRO/direct-debit status
  rule and the school scoping of the listing cannot be documented; the
  STUDENT_CLASS_ACTIVITY and STUDENT_GIRO_STATUS entities are therefore
  placeholders (Unable to determine from source code).
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not
  found for this build); the system-date fetch/conversion behaviour they
  provide is inferred, not verifiable from staged source.
- **Staged file definitions:** TBLSTR.pf, WRKDLC.pf, MENUPRF.pf, MENUCTL.pf,
  SCHUAL.pf and OPTIONS.pf are staged in _SUBPROGRAMS; TBLSTX and MBRROLL are
  not staged; SST969FM.DSPF is staged with this module.
- **Menu control key:** the file is opened, chained and closed at start, but
  no key field is visible in the staged definition and the chain failure is
  not handled; the key used is Unable to determine from source code.
- **Member roll key:** as noted in 3.4, the roll's own key and counter fields
  are not determinable without MBRROLL.
- **Migration notes:** on a modern platform this module becomes a thin request
  form plus a scheduled batch submission, with the scratch member replaced by
  a session or parameter table; the shared date utilities (DATGET, DATCHG,
  DATE10, DAT505, DAT506, DAT507, SGM525, IDATE) map to native date/time
  handling, the option-8228 job-queue lookup to a configuration setting, and
  the school authority check to an entitlement service.

---

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts and the shared utilities in 01_SOURCE_FILE\_SUBPROGRAMS); Business View v2 standard |

## 10. Validation Rules

| # | Check | Program lines | Message | Highlight |
|---|---|---|---|---|
| V1 | School exists (TBLSTR chain by school number) | SST969.RPG CHKSTR (283-314) | ERR 01 "School selected does not exist." | ind 21 on school field |
| V2 | School authorized (SGM527) | SST969.RPG CHKSTR (302-311) | ERR 02 "You are not authorised to access this school." | ind 21 |
| V3 | Year/Month non-zero | SST969.RPG 116-119 | ERR 07 "Year/Month must not be blank." | ind 23 |
| V4 | Year/Month forms a real month (day 01 built, DAT507 to DMY, SGM525) | SST969.RPG 121-143 | ERR 08 "Year/Month must be in YYYYMM format." | ind 23 |
| V5 | Year in allowed range (DAT506) | SST969.RPG 145-153 | utility-supplied message | ind 23 |
| V6 | Run-at date present when time present | SST969.RPG 171-174 | ERR 03 "Invalid Run at Date entered." | ind 24 |
| V7 | Run-at date is a valid calendar date (DAT505 + IDATE) | SST969.RPG 177-192 | ERR 03 | ind 24 |
| V8 | Run-at date year in range (DAT506) | SST969.RPG 197-205 | utility message (34-char buffer) | ind 24 |
| V9 | Run-at date not before today (century then date) | SST969.RPG 218-229 | ERR 04 "Run at Date cannot be before Current Date." | ind 24 |
| V10 | Run-at time required with date | SST969.RPG 233-237 | ERR 05 "Run at Time can only be 0 if the Run at Date is blank." | ind 25 |
| V11 | Run-at time in 0..235959, minute and second parts <= 59 | SST969.RPG 239-259 | ERR 06 "Invalid Run at Time entered." | ind 25 |
| V12 | Same-day run-at time after system time | SST969.RPG 261-268 | ERR 06 | ind 25 |

Guards: V1/V2 run only when indicator 22 (multi-select mode) is off and a
school number was entered; V6-V12 are skipped entirely when both schedule
fields are zero (lines 164-167 jump to the SKIP label). The V6-V12 block is
live code: the SKIP tag at line 270 carries a change mark in column 5 but a
blank column 7 and is therefore active (see observation O3).

## 11. Business Objects

| Object | Realization |
|---|---|
| School selection list (per run) | WRKDLC member created by the controller; records hold the selected school in the store field, department zero |
| Multi-scope flag | MTRNUM parameter ('Y' = restrict to selection list; 'N' = all authorized schools) |
| Reporting period | WYM parameter (YYYYMM) |
| Schedule | XRUNDT/XRUNTM parameters, converted to SCDDATE/SCDTIME on the job |
| Report job request | SBMJOB of SST970JQ with (&MTRNUM &WYMC &MBR1) |
| Listing output | Spooled output of SST970JQ: Unable to determine from source code |

## 12. Database Analysis

### 12.1 SST969FM (display file)

Work station file, record SCRN1 only; see section 14. Available (SCSRC),
staged with the module.

### 12.2 TBLSTR (school/store master)

Read-only, keyed by STRNUM (3S 0). Used by CHKSTR (existence + name) and by
the multi-select utility. Definition staged (_SUBPROGRAMS\TBLSTR.pf).

### 12.3 WRKDLC (school-selection scratch file)

Unique key WSTORE (3S 0) + WDEPT (3S 0). The controller overrides the file to
a per-run member; SST969 adds one record (WSTORE = school number, WDEPT
implicit zero) after chaining by the school number; SST632 writes/clears the
marked schools in the same member; the member name goes to the batch job. The
charge-amount fields of this delivery-charge work file are unused here.
Definition staged (_SUBPROGRAMS\WRKDLC.pf). Observation: the CHAIN in WRTDTA
passes only the 3-digit school number against the two-part key; the precise
key-matching behaviour at runtime is Unable to determine from source code
(see O10).

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, erDiagram, definitions, relationships, design
notes) is embedded as section 9A of this document and maintained in
SST969-ERD.md.
## 13. Data Flow

1. Input: user entries on SCRN1 (school number, year/month, run-at date/time,
   multi-select marks inside SST632).
2. Reference reads: MENUPRF (user number), TBLSTR (school existence/name),
   SCHUAL/TBLSTX via SGM527 (authority), MENUCTL (control lines), OPTIONS via
   MENU16 (job queue).
3. Writes: MBRROLL member counter via MBRGET; WRKDLC member (created, records
   added by SST969/SST632; deleted on cancel).
4. Output to controller: command key, scope flag, year/month, schedule; on to
   the job queue as SBMJOB parameters; user sees the MSGJOBQ announcement.
5. Downstream: SST970JQ consumes the member and produces the listing (data
   files: Unable to determine from source code).

## 14. User Interface Analysis

### 14.1 Record SCRN1 (selection screen)

| Screen position | Content (business view) | Field | Behaviour |
|---|---|---|---|
| Row 1, col 3 | 'SST969' program reference | constant | white |
| Row 1, col 18 | control line 1 | CTLCTR 40A | filled from the menu control record only if that read succeeded |
| Row 1, col 63/70 | "Date.:" + system date | SYSDAT 8Y0 | underline/yellow, mask DD/MM/YYYY, from DATE10 |
| Row 2, col 18 | title "Student Class Act Count & GIRO Sts- List" | constant | reverse image |
| Row 2, col 63/70 | "Time.:" + header time | TIME | defined but never assigned by the program -- shows blank |
| Row 6, col 10/31 | "School.............:" + school number | WTRNUM 3Y0 | zero-suppressed; underline when editable; hidden+protected in multi-mode (22); reverse+cursor on error (21) |
| Row 6, col 36 | school name / status text | WTRNAM 40A | pink; "(Blank = all authorised schools)", school name, or "Multi-selected" |
| Row 8, col 10/31/40 | "Year/Month.........:" + field + "(YYYYMM)" | WYM 6Y0 | mask '    /  '; reverse+cursor on error (23) |
| Row 14, col 10/32/44 | "Run at Date.........:" + field + "(DD/MM/YYYY)" | XXRUND 8Y0 | starts blank; reverse+underline+cursor (24) |
| Row 16, col 10/32/44 | "Run at Time.........:" + field + "(HH:MM:SS)" | XRUNTM 6Y0 | starts blank; reverse+underline+cursor (25) |
| Row 20, col 11 | error line | ERROR 60A | highlight + blink |
| Row 21, col 2 | control line 2 | CTLSCR 78A | from the menu control record |
| Row 22, col 2 | "Cmd 01 = Return" | constant | white |
| Row 22, col 59 | "Cmd 07 = Accept Print" | constant | green |
| Row 23, col 2 | "Cmd 02 = Multi School" | constant | white |

Keys defined: CF01, CF02, CF07 (indicators KA, KB, KG). Cmd 01/02/07 are
F1/F2/F7.

## 15. Reports

No report is produced by the staged members (the DSPF PRINT keyword has no
matching O-specs). The deliverable is the spooled listing produced by the
batch job SST970JQ: Unable to determine from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Target | Caller | Kind | Purpose | Availability |
|---|---|---|---|---|
| SGM580 | CLP | CALL | entry authority check | Available (staged, _SUBPROGRAMS) |
| MBRGET | CLP | CALL | next member name (MBRROLL) | Available (staged, _SUBPROGRAMS) |
| ADDMBR | CLP | CALL | add member to WRKDLC (JDA retry logic) | Available (staged, _SUBPROGRAMS) |
| SST969 | CLP | CALL | selection screen program | Available (this module) |
| ZAPMBR | CLP | CALL | delete member on cancel (JDA retry logic) | Available (staged, _SUBPROGRAMS) |
| MENU16 | CLP | CALL | option 8228 -> job queue name | Available (CTLSRC; staged in SST930 folder) |
| SST970JQ | CLP | SBMJOB | batch listing job | Not found |
| MSGJOBQ | CLP | CALL | job-queued announcement | Available (CTLSRC) |
| SST632 | RPG | CALL (F2) | multi-school selection | Available (staged, _SUBPROGRAMS) |
| SGM527 | RPG | CALL | school authority check | Available (staged, _SUBPROGRAMS) |
| DATGET / DATCHG | RPG | CALL | system date fetch / format conversion | Not found (3-line placeholders) |
| DATE10 / DAT507 / DAT505 / DAT506 / IDATE / SGM525 | RPG | CALL | date services | Available (staged with real content) |

### 16.2 Display Files

SST969FM (this module, SCRN1); SST632FM (multi-select utility, staged);
MSGJOBQ uses MSGJOBFM (not staged -- Unable to determine from source code,
inside the available MSGJOBQ utility).

## 17. Error Handling

User-input errors are the message table (ERR 01-08) plus DAT506's supplied
text, shown on the row-20 error line with the offending field highlighted
(reverse video; underline on the schedule fields; cursor positioned). Chain
misses (97 MENUPRF, 99 MENUCTL/TBLSTR/WRKDLC) are handled as designed: MENUPRF
miss -> user number 0; TBLSTR/WRKDLC misses drive business decisions; the
MENUCTL miss is silently ignored (control lines stay blank). The CLP has no
error handling beyond the SGM580 cancel branch: if the screen program failed
abnormally the run would end without member cleanup (as-coded). ZAPMBR/ADDMBR
carry their own retry loops (up to seven attempts, then operator
intervention as coded in the JDA utilities).

## 18. Security

| Layer | Mechanism | Evidence |
|---|---|---|
| Menu entry | SGM580: group 'SCH', min level 1, program 'SST969' | SST969CL.CLP lines 35-38 |
| Internal identity | MENUPRF maps AS/400 profile -> user number | SST969.RPG lines 42-45 |
| Per-school | SGM527 (SCHUAL + TBLSTX + sales-team/staff data) | SST969.RPG 302-311; SST632 performs the same check per marked school |
| Data scope | 'all authorized schools' enforcement for the listing itself | Unable to determine from source code (SST970JQ not staged) |

The PRGNM value passed to SGM580 is 'SST969', matching the program itself --
no PRGNM cross-naming quirk in this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M["Menu S664 Student Class Act Cnt and GIRO Sts"] --> CLP["SST969CL controller"]
    CLP --> S580["SGM580 access check"]
    CLP --> MBR["MBRGET member roll"]
    CLP --> ADD["ADDMBR add member"]
    CLP --> RPG["SST969 screen program"]
    CLP --> ZAP["ZAPMBR delete member on cancel"]
    CLP --> M16["MENU16 option 8228 lookup"]
    CLP --> MSG["MSGJOBQ announcement"]
    CLP --> JOB["SST970JQ batch listing job submitted"]
    RPG --> S632["SST632 multi-school select"]
    RPG --> S527["SGM527 school authority"]
    RPG --> DTS["Date utilities: DATGET DATCHG DATE10 DAT505 DAT506 DAT507 IDATE SGM525"]
    S632 --> S527
```

| Level | Program | Notes |
|---|---|---|
| 0 | Menu | CSV row S664 |
| 1 | SST969CL | controller |
| 2 | SST969, SGM580, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, SST970JQ (submitted) | SST970JQ Not found |
| 3 | SST632, SGM527, date suite (from SST969); SCHUAL/TBLSTX reads inside SGM527 | SST632 itself calls SGM527 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Controller
        CLP["SST969CL"]
    end
    subgraph Interactive
        RPG["SST969"]
        DSPF["SST969FM"]
    end
    subgraph SharedPrograms
        S632["SST632 multi-select"]
        S527["SGM527 authority"]
        S580["SGM580 entry check"]
        MBR["MBRGET ADDMBR ZAPMBR member tools"]
        M16["MENU16 option lookup"]
        MSG["MSGJOBQ announcement"]
        DATES["DATGET DATCHG DATE10 DAT505 DAT506 DAT507 IDATE SGM525"]
    end
    subgraph Data
        TBLSTR["TBLSTR school master"]
        WRKDLC["WRKDLC selection list"]
        MENUPRF["MENUPRF menu profile"]
        MENUCTL["MENUCTL menu control"]
        OPTIONS["OPTIONS system options"]
        SCHUAL["SCHUAL authority"]
        TBLSTX["TBLSTX school status"]
        MBRROLL["MBRROLL member roll"]
    end
    BATCH["SST970JQ batch listing job - Not found"]
    CLP --> S580
    CLP --> MBR
    CLP --> RPG
    CLP --> M16
    CLP --> MSG
    CLP --> BATCH
    RPG --> DSPF
    RPG --> S632
    RPG --> S527
    RPG --> DATES
    RPG --> TBLSTR
    RPG --> WRKDLC
    RPG --> MENUPRF
    RPG --> MENUCTL
    S632 --> TBLSTR
    S632 --> TBLSTX
    S632 --> WRKDLC
    S632 --> S527
    S527 --> SCHUAL
    S527 --> TBLSTX
    M16 --> OPTIONS
    MBR --> MBRROLL
    BATCH --> WRKDLC
```

## 21. Logical Architecture

Classic three-tier OPM pattern: CL controller (authority, work-file lifecycle,
job submission) -> interactive RPG (presentation + validation + scratch-list
write) -> batch RPG job (data access + report, unstaged). Integration points
are system configuration (option 8228 job queue) and shared reference tables.
The per-run WRKDLC member is the handoff mechanism between interactive and
batch halves; there is no queue or spool passing of the selection itself.

## 22. Diagram Index

| Figure | Diagram | Section |
|---|---|---|
| 1 | Process flow (flowchart TD) | 5.2 |
| 2 | Component dependency graph (flowchart TD) | 20 |
| 3 | Program call hierarchy (flowchart TD) | 19 |
| 4 | ERD (erDiagram) | 12.4 reference; full block in 9A and in SST969-ERD.md |

## 23. Technical Observations

### 23.1 Code Complexity

Low: a single EXFMT loop, 8 program-held messages, straightforward
sequential validation. The schedule block is the family-standard pattern also
used by the SPM798 (S651) module. Column-7 census of the staged RPG: 349
lines, 91 comment lines (column 7 '*'), 0 debug lines (column 7 '-').

### 23.2 Notable Patterns

- O1: In CHKSTR a key list KEYSTR (user number + STRNUM) is declared (lines
  285-287) but never used: the TBLSTR chain (line 293) passes the school
  number alone, which matches TBLSTR's single key STRNUM. Dead code.
- O2: The staged RPG carries non-ASCII change marks (bytes 0x9A/0x98/0x88) in
  the sequence/change-mark columns (1-6) on many lines; every affected line
  has a blank column 7 and is therefore ACTIVE code, not a comment.
- O3: SKIP TAG (line 270) has a change mark in column 5 but blank column 7 ->
  active; the both-zero "immediate run" jump therefore works as documented.
- O4: Lines 273 and 276 are C* comment lines carrying trailing '-----'
  markers (visual separators around the accept block).
- O5: SST632 is called with the family-standard idiom "PARM *BLANK MTRNUM 1"
  (identical to SRM537 and the other staged callers). SST632's own source
  writes the marked schools into the (overridden) WRKDLC member and clears
  them on a no-selection return, which is the behaviour documented in BR-008.
- O6: DAT506 is invoked with the screen ERROR field as its message parameter
  (lines 146-149), so the utility's text goes straight to the error line.
- O7: ERR array dimensioned 1..15, texts defined 1..8, all 8 used.
- O8: Screen fields TIME, CTLCTR, CTLSCR are output fields never assigned by
  the RPG itself; CTLCTR/CTLSCR can only show content via the identically
  named MENUCTL external record fields, and only if the start-up MENUCTL
  chain succeeds. TIME never shows content.
- O9: MENUCTL is opened, chained with key literal '1' and closed at start;
  the staged MENUCTL.pf shows no key field; the chain failure is not handled.
- O10: WRTDTA chains WRKDLC with the 3-digit school number while the file key
  is WSTORE+WDEPT; ADD writes WDEPT as zero. The runtime key-matching of the
  partial key operand is Unable to determine from source code (the
  write-if-absent intent is evident).
- O11: XRUNDT is preset to the system date at start-up (line 69); on the
  immediate path the CLP still sees XRUNDT <> 0 with XRUNTM = 0, and the
  AND-condition correctly chooses the immediate branch. Verified non-inverted.
- O12: The INUSR# derivation is a MENUPRF chain on the signed-in profile
  (lines 42-45), not an arithmetic derivation from the profile name; users
  absent from MENUPRF get 0.
- O13: PRGNM in the controller is 'SST969' -- the module's own name. No
  DEV500 call exists anywhere in this module (no 'SST958' reference).
- O14: The DSPF declares PRINT at file level with no O-spec in the RPG --
  unused print capability.

### 23.3 Missing Documentation

- SST970JQ (batch listing program): not staged -- report logic, layout, and
  the physical files holding class counts and GIRO/direct-debit statuses are
  Unable to determine from source code.
- MBRROLL and TBLSTX definitions: not staged.
- MSGJOBFM (MSGJOBQ's display file): not staged.
- System option 8228 description text: not staged.

### 23.4 Commented-out / removed code

Column-7 '-' debug lines: none (0). Commented-out content of note: the two
'-----' separator comment lines (O4). No commented-out SBMJOB exists in the
staged sources of this module (the only SBMJOB is the live pair in the CLP).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| TBLSTR | SST969, SST632 | School master (existence + name) | Available; definition staged (TBLSTR.pf) |
| WRKDLC | SST969CL (override), SST969, SST632, SST970JQ | Per-run school-selection list | Available; definition staged (WRKDLC.pf) |
| MENUPRF | SST969, SST632 | Profile -> internal user number | Available (CTLSRC); definition staged |
| MENUCTL | SST969, SST632 | Screen control lines | Available (CTLSRC); definition staged |
| SCHUAL | SGM527 | School access authority | Available; definition staged |
| TBLSTX | SGM527, SST632 | School active status | Not found (definition not staged) |
| OPTIONS | MENU16 | Option 8228 = job queue | Available (CTLSRC); definition staged |
| MBRROLL | MBRGET | Member-name roll | Not found (definition not staged) |
| SST969FM | SST969 | Selection screen | Available (SCSRC) -- staged with module |
| SST632FM | SST632 | Multi-select screen | Available; staged (_SUBPROGRAMS) |
| MSGJOBFM | MSGJOBQ | Announcement screen | Not found (not staged) |

### A.2 Programs

| Program | Used by | Purpose | Availability |
|---|---|---|---|
| SST969CL | Menu S664 | Controller | Available (SCSRC) -- staged |
| SST969 | SST969CL | Screen program | Available (SCSRC) -- staged |
| SST970JQ | SST969CL (SBMJOB) | Batch listing job | Not found |
| SGM580 | SST969CL | Entry authority | Available (staged, _SUBPROGRAMS - SAVED) |
| MBRGET | SST969CL | Next member name | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| ADDMBR | SST969CL | Add WRKDLC member | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| ZAPMBR | SST969CL | Delete WRKDLC member | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| MENU16 | SST969CL | Option 8228 lookup | Available (CTLSRC; staged, SST930 folder) |
| MSGJOBQ | SST969CL | Announcement | Available (CTLSRC; staged) |
| SST632 | SST969 | Multi-school select | Available (staged, _SUBPROGRAMS - SAVED) |
| SGM527 | SST969, SST632 | School authority check | Available (staged, _SUBPROGRAMS - SAVED) |
| DATGET | SST969 | System date fetch | Not found (staged copy is a 3-line placeholder) |
| DATCHG | SST969 (x2) | Date format conversion | Not found (staged copy is a 3-line placeholder) |
| DATE10 | SST969 | Date with century | Available (CTLSRC; staged with real content) |
| DAT507 | SST969 (x2) | 8-digit date conversion | Available (staged with real content) |
| DAT506 | SST969 (x2) | Year-range check | Available (staged with real content) |
| DAT505 | SST969 | 8-digit to 6-digit | Available (staged with real content) |
| IDATE | SST969 | 6-digit date validity | Available (staged with real content) |
| SGM525 | SST969 | 8-digit date validity | Available (staged, _SUBPROGRAMS) |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST969FM | SST969 | Selection screen (unused PRINT capability - O14) | Available (SCSRC) -- staged with module |

### A.4 Printer Files

None referenced by any staged member of this module. The listing spool is
produced by SST970JQ, which is not staged: its printer file(s) are
Unable to determine from source code.

### A.5 Summary

- Staged and available: SST969CL, SST969, SST969FM (this module); SGM580,
  SST632, SGM527, MBRGET, ADDMBR, ZAPMBR, MSGJOBQ, MENU16 (SST930 folder),
  DATE10, DAT505, DAT506, DAT507, IDATE, SGM525; file definitions TBLSTR.pf,
  WRKDLC.pf, MENUPRF.pf, MENUCTL.pf, SCHUAL.pf, OPTIONS.pf.
- Not found (primary): SST970JQ (batch listing job), DATGET (3-line
  placeholder), DATCHG (3-line placeholder).
- Not found (secondary, inside available utilities): TBLSTX, MBRROLL,
  MSGJOBFM.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST969CL.CLP | 90 | 01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts\SST969CL.CLP |
| SST969.RPG | 349 | 01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts\SST969.RPG |
| SST969FM.DSPF | 75 | 01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts\SST969FM.DSPF |

Full listings follow verbatim (B.2-B.4). The staged mirror contains a small
number of non-ASCII bytes (residual change-mark characters in columns 1-6:
57 in SST969.RPG, 1 in SST969FM.DSPF, 0 in SST969CL.CLP); each such byte is
rendered as '.' below so this document remains pure ASCII (observation O2).
Line counts are unchanged.

### B.2 SST969CL.CLP (90 lines)
~~~
/*===================================================================*/
             PGM

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST969')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WYM)    TYPE(*DEC)  LEN(6 0)
             DCL        VAR(&WYMC)   TYPE(*CHAR) LEN(6)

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

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(SST969) PARM(&KEY1 &MTRNUM &WYM &XRUNDT +
                          &XRUNTM)

             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             DLTOVR     FILE(WRKDLC)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             GOTO       END
             ENDDO

      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             CHGVAR     VAR(&WYMC)   VALUE(&WYM)

   /* SUBMIT SCHEDULE JOB   */


             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SST970JQ) +
                          PARM(&MTRNUM &WYMC &MBR1)) JOB(SST970JQ) +
                          JOBQ(&JOBQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(SST970JQ) +
                          PARM(&MTRNUM &WYMC &MBR1)) JOB(SST970JQ) +
                          JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SST970JQ')


   /* END OF SCHEDULE JOB   */

 END:        ENDPGM
~~~

### B.3 SST969.RPG (349 lines)
~~~
    .H*****************************************************************
    .H*  PROGRAM NAME  :  SST969                                      *
    .H*  DESCRIPTION   :  Print Student Cls Active Cnt & GIRO/Dep Sts *
    .H*  DATE WRITTEN  :  21/02/2016                                  *
    .H*  WRITTEN BY    :  Janice Tay                                  *
    .H*****************************************************************
     FSST969FMCF  E                    WORKSTN
     FTBLSTR  IF  E           K        DISK
     FWRKDLC  UF  E           K        DISK                      A
     FMENUPRF IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
    .F*****************************************************************
    .F******Calculation Specifications*********************************
    .F*****************************************************************
     E                    DSC     1   3 45
     E                    ERR     1  15 60               ERROR MESSAGE
    .E*******************************************************
    .I** DATE - DDMMYY
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           WCMDKY  2
     C                     PARM           MTRNUM
     C                     PARM           WYM
     C                     PARM           XRUNDT           run at date
     C                     PARM           XRUNTM           run at time
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
     C                     Z-ADD0         INUSR#  50
     C           QUSER     CHAINMENUPRF              97
     C  N97                Z-ADDMENUSR    INUSR#
     C   97                Z-ADD0         INUSR#
    .C*
    .C** to retrieve current system date
    .C*
     C                     CALL 'DATGET'
     C                     PARM 0         QDATE   60       system date
    .C*
     C                     Z-ADD0         XCENT   10       system cent
     C                     Z-ADD0         XDATE   60       system date
    .C*
     C                     CALL 'DATCHG'
     C                     PARM QDATE     XNDATE  60       in date
     C                     PARM 'SYS'     XNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           XDATE     PARM 0         OTDATX  60       out date
     C           XCENT     PARM 0         OTCENT  10       out century
    .C*
    .C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM 0         SYSDAT           With Century
     C*
     C                     Z-ADD0         XXRUND           run at date
     C                     Z-ADD0         XRUNTM           run at time
     C                     Z-ADDQDATE     XRUNDT           run at date
    .C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SYSDAT    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C                     MOVELDSC,2     WTRNAM
     C                     MOVEL'N'       MTRNUM
     C*
.    C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     SETOF                     21
     C                     MOVEA'000000'  *IN,23
     C                     MOVEL*BLANKS   ERROR  60
     C*
    .C* Cmd 01 = Return
     C*
     C   KA                DO
     C                     MOVE 'KA'      WCMDKY
     C                     GOTO END
     C                     ENDDO                           KA
     C*
    .C* Cmd 02 = Search School Code
     C*
     C   KB                DO
     C                     CALL 'SST632'
     C                     PARM *BLANK    MTRNUM  1
 .    *
     C           MTRNUM    IFEQ 'Y'
     C                     Z-ADD0         WTRNUM
     C                     MOVE *BLANKS   WTRNAM
     C                     SETON                     22    write protect
     C                     MOVELDSC,3     WTRNAM
     C                     ELSE
     C                     SETOF                     22
     C                     MOVELDSC,2     WTRNAM
     C                     MOVE 'N'       MTRNUM
     C                     ENDIF
     C                     ENDDO                           KB
    .C*
     C** Validate Year and month FROM
    .C*
     C           WYM       IFEQ *ZERO
     C                     MOVELERR,7     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDWYM       TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    .C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,8     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
    .C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WYM
    .C*
    .C* Validate entered data
     C  N22                EXSR CHKSTR                     Sch
     C*
     C*--------------------To validate schedule date/time
     C*
    .C*
    .C** to skip validation if run at date & time are zero
    .C*
     C           XXRUND    IFEQ 0
     C           XRUNTM    ANDEQ0
     C                     GOTO SKIP
     C                     ENDIF                           xxrund=0
    .C*
    .C** to validate run at date
    .C*
     C           XXRUND    IFEQ 0
     C                     SETON                     24
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ELSE                            xxrund<>0
    .C*
     C                     Z-ADD0         XRUNCN  10       run at cent
     C                     Z-ADD0         XRUNDT  60       run at date
     C                     CALL 'DAT505'
     C                     PARM 0         XRUNCN           run at cent
     C                     PARM 0         XRUNDT           run at date
     C                     PARM           XXRUND           run at date
    .C*
     C                     CALL 'IDATE'
     C                     PARM           XRUNDT           run at date
     C                     PARM *BLANK    ERRYN   1        error y/n?
     C                     PARM 'SYS'     XNFORM           in format
     C           ERRYN     IFEQ 'Y'
     C                     SETON                     24
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ENDIF                           erryn='y'
     C                     ENDIF                           xxrund=0
    .C*
    .C** to validate run at date year
    .C*
     C                     CALL 'DAT506'
     C                     PARM           XXRUND           run at date
     C                     PARM *BLANK    XERROR  1        error y/n?
     C                     PARM *BLANK    ERRMSG 34        error msg
     C           XERROR    IFEQ 'Y'
     C                     MOVELERRMSG    ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDIF                           xerror='y'
    .C*
     C                     Z-ADD0         SCHCEN  10       run at cent
     C                     Z-ADD0         SCHDAT  60       run at date
     C                     CALL 'DATCHG'
     C                     PARM XRUNDT    XNDATE           in date
     C                     PARM 'SYS'     XNFORM           in format
     C                     PARM 'YMD'     OTFORX           out format
     C           SCHDAT    PARM 0         OTDATX           out date
     C           SCHCEN    PARM 0         OTCENT           out century
    .C*
    .C** to validate run at date <= current date
    .C*
     C           SCHCEN    IFLT XCENT
     C                     SETON                     24
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen<xcent
    .C*
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDLTXDATE
     C                     SETON                     24
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
    .C*
    .C** to validate run at time
    .C*
     C           XRUNTM    IFEQ 0
     C                     SETON                     25
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm=0
    .C*
     C           XRUNTM    IFLT 0
     C           XRUNTM    ORGT 235959
     C                     SETON                     25
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
    .C*
     C           XRUNTM    DIV  100       XMINUT  20       minutes
     C                     Z-ADDXRUNTM    XSECND  20       seconds
    .C*
     C           XMINUT    IFGT 59
     C                     SETON                     25
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
    .C*
     C           XSECND    IFGT 59
     C                     SETON                     25
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           xsecnd>59
    .C*
     C                     TIME           QTIME   60       system time
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDEQXDATE
     C           XRUNTM    ANDLTQTIME
     C                     SETON                     25
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
    .C*
    .C           SKIP      TAG
     C*
     C  NKG                GOTO START
     C*                                                                -----
     C                     EXSR WRTDTA
     C                     MOVE 'KG'      WCMDKY
     C*                                                                -----
.    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
      *****************************************************************
      * CHKSTR - validates if store number entered exist in TBLSTR
      *****************************************************************
     C           CHKSTR    BEGSR
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INUSR#
     C                     KFLD           STRNUM
     C*
     C           WTRNUM    IFEQ *ZEROS
     C                     MOVEL*BLANK    WTRNAM
     C                     MOVELDSC,2     WTRNAM
     C                     ELSE
     C           WTRNUM    CHAINTBLSTR               99
     C           *IN99     IFEQ '1'
     C                     MOVE ERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     MOVEL*BLANK    WTRNAM
     C                     MOVELSTRNAM    WTRNAM
     C*
     C                     MOVEL*BLANK    OUTCDA
     C                     CALL 'SGM527'
     C                     PARM INUSR#    QNUSR#  50        User#
     C                     PARM WTRNUM    QTRNUM  30        SchoolCde
     C                     PARM           OUTCDA  1         Y-OK,N-Err
     C           OUTCDA    IFNE 'Y'
     C                     MOVE ERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C                     ENDIF
     C                     ENDSR
      *****************************************************************
      * WRTDTA - write selections to their respective workfile if
      *            applicable.
      *****************************************************************
     C           WRTDTA    BEGSR
      * Write selected store to the workfile WRKDLC
     C           *IN22     IFNE '1'
     C           WTRNUM    IFNE 0
     C                     MOVE 'Y'       MTRNUM
     C                     Z-ADDWTRNUM    WSTORE
     C           WTRNUM    CHAINWRKDLC               99
     C           *IN99     IFEQ '1'
     C                     WRITERWRKDLC
     C                     ENDIF
     C                     ENDIF
     C                     ENDIF                            *IN22
     C                     ENDSR
     C*=====================================================================
     C*
     O* T A B L E S
     O*=====================================================================
** DSC
(Blank = all)                                               01
(Blank = all authorised schools)                            02
Multi-selected                                              03
** ERR
                School selected does not exist.             01
   You are not authorised to access this school.            02
                Invalid Run at Date entered.                03
         Run at Date cannot be before Current Date.         04
   Run at Time can only be 0 if the Run at Date is blank.   05
               Invalid Run at Time entered.                 06
   Year/Month must not be blank.                            07
   Year/Month must be in YYYYMM format.                     08
    . *****************************************************************
~~~

### B.4 SST969FM.DSPF (75 lines)
~~~
     A*%%TS  SD  20170221  145418  TAYLH       REL-V7R1M0  5770-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    .A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20170221  145418  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF01
     A                                      CF07
     A                                      CF02
     A                                  1  3'SST969'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18'Student Class Act Count & GIRO Sts-
     A                                       List '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      DSPATR(BL)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 07 = Accept Print'
     A                                      COLOR(GRN)
     A            SYSDAT         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 14 10'Run at Date.........:'
     A                                      COLOR(WHT)
     A                                 16 10'Run at Time.........:'
     A                                      COLOR(WHT)
     A                                 14 44'(DD/MM/YYYY)'
     A                                      COLOR(WHT)
     A            XXRUND         8Y 0B 14 32
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(UL)
     A  24                                  DSPATR(PC)
     A                                      EDTWRD('  /  /    ')
     A            XRUNTM         6Y 0B 16 32
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(UL)
     A  25                                  DSPATR(PC)
     A                                      EDTWRD('  :  :  ')
     A                                 16 44'(HH:MM:SS)'
     A                                      COLOR(WHT)
     A                                  6 10'School.............:'
     A                                      COLOR(WHT)
     A            WTRNUM         3Y 0B  6 31EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A  22                                  DSPATR(ND)
     A  22                                  DSPATR(PR)
     A N22                                  DSPATR(UL)
     A                                 23  2'Cmd 02 = Multi School'
     A                                      COLOR(WHT)
     A            WTRNAM        40A  O  6 36
     A N22                                  DSPATR(UL)
     A                                      COLOR(PNK)
     A                                  8 10'Year/Month.........:'
     A                                      COLOR(WHT)
     A                                  8 40'(YYYYMM)'
     A                                      COLOR(WHT)
     A            WYM            6Y 0B  8 31
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTWRD('    /  ')
~~~


## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SST969CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| SGM580 | CALL | Access check ('SCH', level 1, 'SST969') | _SUBPROGRAMS (SGM580.rpg, SAVED) |
| MBRGET | CALL | Next WRKDLC member name | _SUBPROGRAMS (real content) |
| ADDMBR | CALL | Add the member to WRKDLC | _SUBPROGRAMS (JDA source) |
| SST969 | CALL | Selection program | this module |
| ZAPMBR | CALL | Delete the member (cancel path) | _SUBPROGRAMS (JDA source) |
| MENU16 | CALL | Option 8228 -> job queue | SST930 folder (real content) |
| SST970JQ | SBMJOB | Batch listing, immediate or scheduled | Not found |
| MSGJOBQ | CALL | Job-queued announcement | _SUBPROGRAMS\MSGJOBQ (CTLSRC) |
| RTVUSRPRF / OVRDBF / DLTOVR / SBMJOB / CHGVAR | commands | user read, member override, job submission, conversions | system commands |

### D.2 Calls made by SST969 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| DATGET | 1 | System date (6-digit) | Not found (3-line placeholder) |
| DATCHG | 2 | System date to YMD+century; run-at date to YMD+century | Not found (3-line placeholder) |
| DATE10 | 1 | Header date with century | _SUBPROGRAMS (real content) |
| DAT507 | 2 | Header DMY to YMD; month date YMD to DMY | _SUBPROGRAMS (real content) |
| SGM525 | 1 | Month date validity | _SUBPROGRAMS (real content) |
| DAT506 | 2 | Year range (month date; run-at date) | _SUBPROGRAMS (real content) |
| SST632 | 1 (F2) | Multi-school selection | _SUBPROGRAMS (real content) |
| IDATE | 1 | Run-at date validity (system form) | _SUBPROGRAMS (real content) |
| DAT505 | 1 | Run-at date 8-digit to 6-digit + century | _SUBPROGRAMS (real content) |
| SGM527 | 1 | School authority check | _SUBPROGRAMS (real content) |
