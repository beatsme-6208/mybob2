# STC626 -- Tchr Hrs Summary by Tchr Sch Bse
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.6 |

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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Tchr Hrs Summary by Tchr Sch Bse module (STC626) lets an authorised user request a
printed summary of teaching hours broken down by teacher, school and course base. The
module is a single-screen request-and-submission program: the user selects the scope
(school base, course base, or blank for all), the report month (mandatory; future months
allowed -- the "not in future" check was deliberately disabled on 28/10/2003), and an
optional scheduled run date/time, then accepts. The controller submits the actual report
program STC627JQ (job name STC627JQ) to a background job queue resolved from system
option 9322; the user's session continues immediately.

The module performs NO authentication call in its controller (section 18).

**Critical defect note:** the 05/03/2012 modification (per-user school authorisation)
was only partially applied in the staged source: the SCHUAL table F-spec and both
SGM527 calls are commented out, but the two tests on their result variable (OUTCDA)
remain active, and OUTCDA is defined nowhere in the active code. The staged source
therefore cannot compile as-is and, taken literally, would reject every single-school
entry and queue no schools in the "all schools" case. See BR-015, section 23 and
Appendix A. Live behaviour of the deployed program: "Unable to determine from source
code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC626CL.CLP | 73 | Controller: member management, option lookup, job submission |
| STC626.RPG | 469 | Selection screen, validation, selection queueing |
| STC626FM.DSPF | 99 | Display file, 1 record format (SCRN1) |

### 1.2 Scope

In scope: everything executed by STC626CL, STC626 and STC626FM, including validation,
multi-selection entry points, work file queueing and job submission. Out of scope: the
batch report program STC627JQ and the multi-selection programs SST632/SST681, which are
called (SST632 staged; SST681 not staged). The commented-out SCHUAL/SGM527 authorisation
path is documented as design intent, not as active behaviour.

---

## 2. Program Overview

### 2.1 STC626CL.CLP (Controller)

OPM CL program. Sequence:

1. Declare variables (no auth variables are used -- no SGM580/GETUSR call exists).
2. MBRGET -> unique member name (&MBR1).
3. ADDMBR to WRKDPT and WRKDLC with &MBR1; OVRDBF both files to &MBR1.
4. CALL STC626 with &MSTR, &MCBASE, &REPYM, &XRUNDT, &XRUNTM, &CANCOD.
5. If &CANCOD = 'CANCEL  ' (user returned): ZAPMBR WRKDLC and WRKDPT; DLTOVR FILE(*ALL);
   ENDPGM.
6. MENU16 with option number 9322 -> job queue name (&RUNQ).
7. If &XRUNDT = 0: SBMJOB immediately (label SCREEN1). Otherwise set &XSCHDT/&XSCHTM and
   SBMJOB with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (scheduled).
   Command both paths: `CALL PGM(STC627JQ) PARM(&REPYMC &MBR1)` JOB(STC627JQ) JOBQ(&RUNQ).
8. MSGJOBQ with key 'TCH_HRS2'; DLTOVR FILE(*ALL); ENDPGM.

### 2.2 STC626.RPG (Selection Screen)

OPM RPG. F-specs: STC626FM (workstation), TBLSTR, MENUCTL, MENUPRF,
`05032F*SCHUAL` (commented out), SGMBSE, WRKDPT, WRKDLC. PLIST: MTRNUM (multi school
flag), MCRBSE (multi course base flag), WREPYM (report month), WRUNDT (run at date),
WRUNTM (run at time), CANCOD (cancel/accept code).

Processing: chain MENUCTL (header); chain MENUPRF by USERID to resolve the user number
(INUSR#, 0 on miss); EXSR INIT; screen loop (EXFMT SCRN1). On each return: clear error;
handle Cmd02 (multi school -> CALL SST632) and Cmd04 (multi course base -> CALL SST681);
validate school (CHKSTR) and course base (CHKCRS); validate report month (mandatory,
YYYYMM, year range -- the "not future" check is commented out); validate run date/time
(consistency, calendar validity, not before today, time range). Cmd07 with no errors ->
WRTDTA (queue selections) -> CANCOD 'ACCEPT  ' -> return to CLP. Cmd01 -> CANCOD
'CANCEL  '.

Subroutines: INIT, CHKSTR (school check incl. the defective authorisation test),
CHKCRS (course base check), WRTDTA (queue selections to work files).

### 2.3 STC626FM.DSPF (Display File)

1 record format: SCRN1, TEXT 'Event performance reporting selection screen'. Fields:
WTRNUM (school base, 3Y numeric) with WTRNAM (name echo, REFFLD TBLSTR), WGBNUM (course
base, 3Y) with WGBBSD (description echo, 40A), WREPYM (report month, 6Y, hint "(YYYYMM)"),
WWRUND (run at date, 8Y, hint "(DD/MM/YYYY)"), WRUNTM (run at time, 6Y, hint
"(HH:MM:SS)"), ERROR (60A), TITLE (40A). Command keys: Cmd01 Return, Cmd02 Multi School,
Cmd04 Multi Course Base, Cmd07 Accept Selections. Header: program ID STC626, date, time,
system title (CTLCTR) and footer (CTLSCR).

---

## 3. Functional Specification

### 3.1 Opening the module

The controller prepares the per-user work file members (section 2.1), then the screen
opens with all scope fields blank and the hint "(Blank = all)" beside school and course
base. The user number is resolved from MENUPRF. The century-inclusive date and the time
are shown in the header.

### 3.2 Choosing the school scope

- Single school: enter a 3-digit number; the name is echoed if it exists in the school
  master, otherwise "Teacher school base selected does not exist." A further
  per-user school authorisation test follows (defective in the staged source -- see 23.4
  and BR-015).
- Multi school: Cmd02 opens SST632 (school multi-selection; it itself applies
  per-user school authorisation via SGM527). Selections blank/write-protect the field
  and show "Multi-selected"; none selected -> "(Blank = all)".
- All schools: leave blank (flag 'A'; see the BR-015 defect note on what is actually
  queued).

### 3.3 Choosing the course base scope

- Single course base: enter a 3-digit number; the description is echoed if it exists,
  otherwise "Teacher course base selected does not exist."
- Multi course base: Cmd04 opens SST681. Selections write-protect the field and show
  "Multi-selected"; none selected -> "(Blank = all)". WRKDPT is explicitly unlocked
  after the call.
- All course bases: leave blank -- every TOP-LEVEL base (sub-base = category =
  sub-category = 0) is queued.

### 3.4 Setting the report month

Mandatory. Validated on every screen return: not blank; a real YYYYMM; within the
permitted year range. The "not later than the current month" check is COMMENTED OUT
(disabled 28/10/2003, "Allow user to run any month"), so future months are accepted.

### 3.5 Scheduling the run

Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) are optional. If both blank: run
now. If entered: date must be a valid calendar date, in the permitted year range, not
before today; time must be 000000-235959 and, if the date is today, later than the
current time. The controller then submits the job with SCDDATE/SCDTIME.

### 3.6 Submitting (Cmd07)

Selections are queued (3.7), CANCOD set to 'ACCEPT  '; the CLP resolves the job queue
(option 9322), submits STC627JQ (scheduled or immediate), shows the MSGJOBQ
confirmation, releases overrides, and ends.

### 3.7 Queueing selections (WRTDTA)

- School single (not multi): flag 'Y', one row with the entered school.
- School blank (not multi): flag 'A', the full school master is read; each row's write
  is guarded by `OUTCDA IFEQ 'Y'` (the defective authorisation variable -- never set in
  the active code, so nothing is written as staged).
- Course base single (not multi): flag 'Y', one row with ASNUM = SGBNUM (level fields
  zero, 6-digit base echo field = SGBNUM).
- Course base blank (not multi): flag 'Y', one row per top-level base (SGBSBS = 0 AND
  SGBCAT = 0 AND SGBSCT = 0).
Multi-selected sets were already written to the members by the selection programs.

### 3.8 Cancelling (Cmd01)

CANCOD 'CANCEL  ' is set; the controller zaps both members and releases all overrides;
no job is submitted.

---

## 4. Logical Application Structure

```
STC626CL (controller, OPM CL)
 |-- MBRGET / ADDMBR / OVRDBF / ZAPMBR / DLTOVR  (work file member management)
 |-- CALL STC626 (selection screen)
 |    |-- TBLSTR, SGMBSE, MENUPRF, MENUCTL       (reference reads)
 |    |-- WRKDLC, WRKDPT                          (selection queueing)
 |    |-- SCHUAL (F-spec COMMENTED OUT -- intended school auth table)
 |    |-- CALL SST632   (Cmd02 multi school; itself calls SGM527)
 |    |-- CALL SST681   (Cmd04 multi course base)
 |    |-- SGM527 (COMMENTED OUT -- per-user school auth utility)
 |    +-- CALL SGM525 / DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508
 |         (date validity and format utilities)
 |-- MENU16 (option 9322 -> job queue)
 |-- SBMJOB  CALL PGM(STC627JQ) ... JOB(STC627JQ)
 +-- MSGJOBQ 'TCH_HRS2'
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option runs STC626CL; no authentication check is performed.
2. Controller creates a unique member name; adds it to WRKDPT and WRKDLC; overrides
   both files to that member.
3. STC626 resolves the user number from MENUPRF and displays SCRN1. The user may open
   multi-school (Cmd02) or multi-course-base (Cmd04) selections at any time.
4. On every screen return the entered values are re-validated (school + defective auth
   test, course base, month, run date/time).
5. Cmd07 with no errors: WRTDTA queues the selections; CANCOD set to 'ACCEPT  ';
   control returns to the CLP.
6. CLP resolves the job queue (MENU16 option 9322), submits STC627JQ -- scheduled with
   SCDDATE/SCDTIME if a run date was entered, immediate otherwise -- shows the MSGJOBQ
   confirmation, releases overrides, and ends.
7. Cmd01: CANCOD 'CANCEL  '; CLP zaps both members, releases overrides, and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Tchr Hrs Summary by Tchr Sch Bse] --> B[Controller: create unique member for WRKDLC and WRKDPT]
    B --> C[Open selection screen SCRN1; resolve user number from MENUPRF]
    C --> D{Which key?}
    D -->|Cmd01 Return| E[Cancel: controller deletes work file members, releases overrides]
    D -->|Cmd02 Multi School| F[Multi-school selection SST632]
    F --> G{Schools selected?}
    G -->|Yes| H[Show Multi-selected, write-protect school field]
    G -->|No| I[Revert to Blank = all]
    H --> C
    I --> C
    D -->|Cmd04 Multi Course Base| J[Multi-course-base selection SST681]
    J --> K{Course bases selected?}
    K -->|Yes| L[Show Multi-selected, write-protect course field]
    K -->|No| M[Revert to Blank = all]
    L --> C
    M --> C
    D -->|Cmd07 Accept| N{All validations pass?}
    N -->|No| O[Show error message, stay on screen]
    O --> C
    N -->|Yes| P[Queue schools and course bases to work file member]
    P --> Q[Resolve job queue from option 9322 via MENU16]
    Q --> R{Run at date entered?}
    R -->|Yes| S[Schedule STC627JQ at that date and time]
    R -->|No| T[Submit STC627JQ job immediately]
    S --> U[Show job queue confirmation message]
    T --> U
    U --> V[Release overrides; end; user session continues]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Cancel vs submit | CANCOD after STC626 | 'CANCEL  ' -> zap members, release overrides, end; 'ACCEPT  ' -> submit job |
| Immediate vs scheduled job | &XRUNDT non-zero | Zero -> SBMJOB now; else SBMJOB with SCDDATE/SCDTIME |
| School queueing | Multi flag / field value | Multi -> written by SST632; single -> 1 row flag 'Y' (+ defective auth test); blank -> all-schools loop guarded by OUTCDA (defect: no rows written as staged) |
| Course base queueing | Multi flag / field value | Multi -> written by SST681; single -> 1 row; blank -> top-level bases only |
| Multi selection echo | Flag returned = 'Y' | Field blanked/write-protected, 'Multi-selected'; else '(Blank = all)' |
| User number | MENUPRF chain by USERID | Hit -> MENUSR; miss -> 0 |

---

## 7. State Transitions

The module is screen-centric with no persisted state machine. Session states:

| State | Entered By | Exit To |
|---|---|---|
| Selecting | Screen open | Validating (any return) |
| Validating | EXFMT return | Selecting (error) / Queueing (Cmd07 clean) / Ended (Cmd01) |
| Queueing | Cmd07 accepted | Ended via CLP submit path |
| Ended | Submit or cancel | (session returns to menu) |

---

## 8. Business Rules

Full list embedded from the Business Rules Wiki (STC626-Business-Rules-Wiki.md):

- **BR-001 No School User authentication gate in the controller.** STC626CL does not
  call SGM580/GETUSR. Access is controlled by the calling menu and IBM i object
  authority. (STC626CL.CLP lines 7-73)
- **BR-002 Selections are written to an isolated multi-member work file.** MBRGET name;
  ADDMBR to WRKDPT and WRKDLC; OVRDBF to that member; member name passed to the batch
  job; DLTOVR FILE(*ALL) at end. (STC626CL.CLP lines 29-33, 72)
- **BR-003 The calling user's user number is resolved from the user preference table.**
  CHAIN MENUPRF by USERID; INUSR# = MENUSR, 0 on miss. (STC626.RPG lines 46-48)
- **BR-004 Cmd02 opens the multi-school selection.** CALL SST632; selected -> field
  blanked/write-protected/'Multi-selected'; none -> '(Blank = all)'. (STC626.RPG lines
  65-79)
- **BR-005 Cmd04 opens the multi-course-base selection.** CALL SST681; same echo
  behaviour; WRKDPT explicitly unlocked afterwards. SST681 not staged. (STC626.RPG lines
  81-94)
- **BR-006 A single school base must exist in the school master.** CHAIN TBLSTR; miss ->
  "Teacher school base selected does not exist."; hit -> name echoed. (STC626.RPG CHKSTR
  lines 362-390)
- **BR-007 A single course base must exist in the course base master.** CHAIN SGMBSE;
  miss -> "Teacher course base selected does not exist."; hit -> description echoed.
  (STC626.RPG CHKCRS lines 394-410)
- **BR-008 Report month is mandatory.** Zero month -> "Report month must not be blank !".
  (STC626.RPG lines 99-103)
- **BR-009 Report month must be a valid YYYYMM value.** DAT507 + SGM525; invalid ->
  "Report month must be in YYYYMM format." (STC626.RPG lines 104-126)
- **BR-010 Report month must be inside the permitted year range.** DAT506; failure
  shows the utility's message. (STC626.RPG lines 127-136)
- **BR-011 Future report months are ALLOWED (check deliberately disabled).** The
  WREPYM > WSYSYM test is commented out (28/10/2003 "Allow user to run any month");
  ERR,9 is defined but never shown. (STC626.RPG lines 137-143)
- **BR-012 Scheduled run date and time must be complete and not in the past.** Both
  blank or both set; date valid, in range, not before today; time 000000-235959 with
  valid minutes/seconds and, if today, later than now. (STC626.RPG lines 148-255)
- **BR-013 Blank school queues the full school list -- but the queued write is gated by
  a disabled flag.** Flag 'A'; full TBLSTR read; per-row `OUTCDA IFEQ 'Y'` guard on the
  WRITER; OUTCDA never set in active code -> no rows written as staged. (STC626.RPG
  WRTDTA lines 289-311)
- **BR-014 Course base queueing -- single value or all top-level bases.** Single -> 1
  row (ASNUM = SGBNUM, level fields zero). Blank -> only bases with SGBSBS = 0 AND
  SGBCAT = 0 AND SGBSCT = 0. (STC626.RPG WRTDTA lines 317-357)
- **BR-015 DEFECT -- school authorisation check was removed but its result variable
  left active.** 05/03/2012 change: SCHUAL F-spec commented out (line 17); both CHAIN
  SCHUAL + CALL SGM527 blocks commented out (lines 295-301, 372-378); but the active
  tests `OUTCDA IFEQ 'Y'` (line 302) and `OUTCDA IFNE 'Y'` (line 379 -> ERR,10
  "You are not authorised to access this school.") remain. OUTCDA is defined nowhere in
  the active source. Consequences: staged source cannot compile; single-school path
  always fails; all-schools queue writes nothing. Live behaviour "Unable to determine
  from source code."
- **BR-016 The report runs as a background batch job, never interactively.** MENU16
  option 9322 -> job queue; SBMJOB CALL PGM(STC627JQ) PARM(&REPYMC &MBR1)
  JOB(STC627JQ); MSGJOBQ 'TCH_HRS2'; session continues. (STC626CL.CLP lines 44-68)
- **BR-017 Cancelling removes the temporary selection members.** Cmd01 -> CANCOD
  'CANCEL  ' -> ZAPMBR both members; DLTOVR *ALL. (STC626.RPG lines 59-62;
  STC626CL.CLP lines 38-40, 70-71)

---

## 9. User Stories

Full list embedded from STC626-User-Stories.md:

**Epic 1: Prepare the Report Request**

- **US-001 Open the Tchr Hrs Summary by Tchr Sch Bse selection screen.** As a teacher
  report requester, I want to open the selection screen, so that I can define which
  schools and course bases to include. Acceptance: title "Teaching Hrs Summary By Tchr
  Sch Bse"; fields School Base, Course Base, Report Month, optional Run at Date/Time;
  "(Blank = all)" hints; Cmd01/Cmd02/Cmd04/Cmd07; date and time in header; user number
  resolved from the user preference table.
- **US-002 Choose the report scope: single or multiple schools and course bases, or
  all.** As a requester, I want to limit the report to specific schools and course bases
  or run it for all, so that it covers exactly my area. Acceptance: single values
  validated and echoed (ERR,1 / ERR,2 on miss); Cmd02 multi school (SST632) and Cmd04
  multi course base (SST681) write-protect and show "Multi-selected"; blank school
  queues all (flag 'A'); blank course base queues top-level bases only; single and multi
  mutually exclusive; CAVEAT: the single-school authorisation test is defective in the
  staged source (BR-015).
- **US-003 Set the report month and an optional scheduled run date and time.** As a
  requester, I want to choose the month and optionally schedule the run, so that the
  report is produced on demand or later without staying at the terminal. Acceptance:
  month mandatory/valid/in-range; FUTURE MONTHS ACCEPTED (check disabled 28/10/2003);
  run date/time consistency rules; blank = immediate.

**Epic 2: Submit and Cancel the Request**

- **US-004 Submit the teaching hours summary report as a background batch job.** As a
  requester, I want Accept to submit a background job, so that I am not kept waiting.
  Acceptance: selections queued; job queue from option 9322; STC627JQ submitted
  (scheduled or immediate); confirmation shown; overrides released; session continues.
- **US-005 Cancel the request without leaving partial selections behind.** As a
  requester, I want Return to cancel cleanly, so that no half-entered data remains.
  Acceptance: cancel code set; both members deleted; overrides released; no job
  submitted.

---

## 10. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | School base (Cmd07, entered, not multi) | Exists in school master | "Teacher school base selected does not exist." |
| V-002 | School base (Cmd07, entered) | Per-user school authorisation (DEFECTIVE in staged source -- BR-015) | Always "You are not authorised to access this school." as staged |
| V-003 | Course base (Cmd07, entered, not multi) | Exists in course base master | "Teacher course base selected does not exist." |
| V-004 | Report month (Cmd07) | Not blank | "Report month must not be blank !" |
| V-005 | Report month (Cmd07) | Converts to a real calendar month | "Report month must be in YYYYMM format." |
| V-006 | Report month (Cmd07) | Year inside permitted range (date range utility) | Message returned by the date range utility |
| V-007 | Report month (Cmd07) | Future months allowed (check disabled 28/10/2003) | -- (no error; BR-011) |
| V-008 | Run at date (Cmd07) | Present if time entered; valid calendar date; permitted year range | "Invalid Run at Date entered." / utility message |
| V-009 | Run at date (Cmd07) | Not before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at time (Cmd07, when entered) | 000000-235959, valid minutes/seconds; if today, later than now | "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Representation | Purpose |
|---|---|---|
| Selection scope | PLIST + work file rows | What the report must cover (schools x course bases x month) |
| Work file member | WRKDLC / WRKDPT member named by MBRGET | Per-user isolated selection store |
| User number | INUSR# from MENUPRF | Identity input for the (defective) school authorisation |
| Job queue reference | MENU16 option 9322 | Destination of the report job |
| Batch job | STC627JQ, job name STC627JQ | The actual report (not staged) |
| Confirmation message | MSGJOBQ key 'TCH_HRS2' | User feedback that the job was submitted |

---

## 12. Database Analysis

### 12.1 TBLSTR (School Master)

Read (chain + sequential). Single school validated by chain; full table read in the
all-schools queue path. Fields: STRNUM 3N (key), STRNAM (name), plus legacy master
fields (staged TBLSTR.pf). Not updated.

### 12.2 SGMBSE (Course Base Master)

Read (chain + sequential). Single base validated by SGBNUM; full table read in the
all-bases path with the top-level filter (SGBSBS = 0 AND SGBCAT = 0 AND SGBSCT = 0).
Fields used: SGBNUM, SGBSBS, SGBCAT, SGBSCT, SGBBSD. Not updated.

### 12.3 MENUPRF (User Preference)

Read (chain by USERID). Resolves the user number (MENUSR). Not updated.

### 12.4 WRKDLC (School Selection Work File)

Write (per-member, created/zapped by CLP; override released by DLTOVR). Key WSTORE 3N.
Written by WRTDTA (single; all path gated by the defective flag) and by SST632 (multi).
Flag field ('Y'/'A'/'N'). Other staged definition fields (charges, dept) unused here.

### 12.5 WRKDPT (Course Selection Work File)

Write (per-member). 6-part key (ASNUM, IDEPT, ISDEPT, ICLAS, ISCLAS, INUMBR); this
module writes ASNUM with zero level fields. Flag field ('Y'). Written by WRTDTA and by
SST681. Explicitly UNLCK'd after the multi-selection call.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION : "school is queued for the report"
    COURSE_BASE_MASTER ||--o{ COURSE_SELECTION : "top-level course base is queued for the report"
    USER_PREFERENCE ||--|| USER_SESSION : "resolves the user number"
    SCHOOL_AUTHORIZATION ||--o{ SCHOOL_MASTER : "intended per-user school restriction (commented out in staged source)"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"

    SCHOOL_MASTER {
        n school_number PK
        a school_name
    }
    COURSE_BASE_MASTER {
        n course_base_number PK
        n sub_base_number
        n category_number
        n sub_category_number
        a course_base_description
    }
    USER_PREFERENCE {
        a user_id PK
        n user_number
    }
    SCHOOL_SELECTION {
        a scope_flag
        n queued_school
    }
    COURSE_SELECTION {
        a scope_flag
        n queued_course_base
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    SCHOOL_AUTHORIZATION {
        n user_number PK
        n school_number PK
    }
    USER_SESSION {
        a user_id
        n user_number
        a member_name
    }
```

### 12.7 MENUCTL (System Control)

Chain 1 at start. Header title and footer. Not updated.

### 12.8 SCHUAL (School Authorisation -- intended, commented out)

The F-spec is commented out (line 17). From the commented CHAIN code, the key is the
user number + school number (KLIST KEYSTR: INUSR#, ZTRNUM). No staged file definition
exists; contents "Unable to determine from source code."

---

## 13. Data Flow

1. User input (screen) -> validation routines -> selection queueing.
2. TBLSTR -> CHKSTR (echo) and WRTDTA (single queue; all-schools read).
3. SGMBSE -> CHKCRS (echo) and WRTDTA (single queue; top-level bases queue).
4. MENUPRF -> user number (start-up).
5. SST632 / SST681 -> WRKDLC / WRKDPT members (multi selections, written by those
   programs).
6. Work file member + report month + member name -> STC627JQ (batch, via SBMJOB).
7. MENU16 option 9322 -> job queue name -> SBMJOB JOBQ.
8. MSGJOBQ 'TCH_HRS2' -> user confirmation.

---

## 14. User Interface Analysis

Screen SCRN1 (Teaching Hrs Summary By Tchr Sch Bse; DSPF TEXT "Event performance
reporting selection screen"):

| Area | Content | Business Meaning |
|---|---|---|
| Header | STC626, Date (century-inclusive), Time, system title, footer | Standard system header |
| Teacher School Base field | 3-digit number + name echo | Single school scope; blank = all |
| Teacher Course Base field | 3-digit number + description echo | Single course base scope; blank = all (top-level) |
| Report Month field | 6-digit YYYYMM + "(YYYYMM)" hint | Mandatory reporting period (future allowed) |
| Run at Date field | dd/mm/yyyy + "(DD/MM/YYYY)" hint | Optional schedule date (blank = now) |
| Run at Time field | hh:mm:ss + "(HH:MM:SS)" hint | Optional schedule time |
| Error line | 60-char message | Validation feedback |
| Cmd01 | Return | Cancel; members cleaned up |
| Cmd02 | Multi School | SST632 multi selection |
| Cmd04 | Multi Course Base | SST681 multi selection |
| Cmd07 | Accept Selections | Validate, queue, submit batch job |

---

## 15. Reports

The report produced by this request (Teaching Hours Summary by Teacher/School/Base, job
STC627JQ) is generated by STC627JQ, which is not staged. Its layout, data sources and
printer destination (determined by the job queue of option 9322) are "Unable to
determine from source code." This module itself produces no output other than the
confirmation message.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | STC626CL | Unique work file member name | Not found |
| ADDMBR | STC626CL | Add member to WRKDPT and WRKDLC | Not found |
| ZAPMBR | STC626CL | Delete members on cancel | Not found |
| MENU16 | STC626CL | Option 9322 -> job queue | Available (CTLSRC) |
| MSGJOBQ | STC626CL | Confirmation message | Available (CTLSRC) |
| STC627JQ | STC626CL (batch) | The report program | Not found |
| SST632 | STC626 (Cmd02) | School multi-selection (calls SGM527) | Available |
| SST681 | STC626 (Cmd04) | Course base multi-selection | Not found |
| SGM527 | STC626 (commented out) | Per-user school authorisation test | Available |
| SGM525 | STC626 | Date validity test | Available |
| DAT507 | STC626 | Date format conversion | Available (CTLSRC) |
| DAT506 | STC626 | Year range check | Available (CTLSRC) |
| DAT505 | STC626 | Run-date century handling | Available (CTLSRC) |
| IDATE | STC626 | Calendar date test | Available (CTLSRC) |
| DATCHG | STC626 | SYS->YMD conversion | Available (CTLSRC) |
| DATGET | STC626 | System date | Available (CTLSRC) |
| DAT508 | STC626 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| File | Used By | Note |
|---|---|---|
| STC626FM | STC626 | The only display file; 1 record format (SCRN1) |

---

## 17. Error Handling

- All error messages live in a compile-time ERR table (14 positions, 60 chars);
  positions 11-14 unused; position 9 defined but never used by active code (BR-011).
  Messages are copied to the on-screen ERROR field and the screen re-displayed; no
  message file or escape handler.
- Work file member cleanup guaranteed on cancel by ZAPMBR; overrides released by
  DLTOVR FILE(*ALL) on both end paths.
- Job submission errors handled by standard SBMJOB completion; no explicit CL error
  handling.

| ID | Message | Trigger |
|---|---|---|
| ERR,1 | Teacher school base selected does not exist. | Unknown single school |
| ERR,2 | Teacher course base selected does not exist. | Unknown single course base |
| ERR,3 | Invalid Run at Date entered. | Run at date missing (with time) or fails calendar validation |
| ERR,4 | Run at Date cannot be before Current Date. | Past run date |
| ERR,5 | Run at Time can only be 0 if the Run at Date is blank. | (defined; active date/time path routes through ERR,3/ERR,6) |
| ERR,6 | Invalid Run at Time entered. | Time out of range / invalid / too early today |
| ERR,7 | Report month must not be blank ! | Zero month |
| ERR,8 | Report month must be in YYYYMM format. | Not a real month |
| ERR,9 | Report month must be <= system month. | Defined but NOT shown (check disabled 28/10/2003) |
| ERR,10 | You are not authorised to access this school. | The defective OUTCDA test in CHKSTR (BR-015) |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in STC626CL -- no SGM580 or other auth call. Controlled by the calling menu and IBM i object authority on STC626CL |
| Access level | Not applicable (no MINLVL mechanism in this controller) |
| Per-user school authorisation | Intended by the 05/03/2012 change (SCHUAL + SGM527), but commented out with its result variable left active (BR-015). The multi-school path (SST632) does perform the SGM527 check in its own staged source. Live single-school behaviour "Unable to determine from source code" |
| Data isolation | Per-user work file member (MBRGET name) |
| Report data | Produced by STC627JQ; its own security "Unable to determine from source code" |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Teacher reporting menu] --> CLP[STC626CL]
    CLP --> MBR[MBRGET]
    CLP --> ADD[ADDMBR]
    CLP --> STC626[STC626]
    STC626 --> SST632[SST632 multi school]
    SST632 --> SGM527a[SGM527 school auth]
    STC626 --> SST681[SST681 multi course base]
    STC626 --> SGM525[SGM525]
    STC626 --> DAT507[DAT507]
    STC626 --> DAT506[DAT506]
    STC626 --> DAT505[DAT505]
    STC626 --> IDATE[IDATE]
    STC626 --> DATCHG[DATCHG]
    STC626 --> DATGET[DATGET]
    STC626 --> DAT508[DAT508]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB]
    SBM --> STC627JQ[STC627JQ]
    CLP --> MSJ[MSGJOBQ]
    CLP --> ZAP[ZAPMBR]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC626CL | MBRGET / ADDMBR / ZAPMBR | Member lifecycle |
| STC626CL | STC626 | Selection screen |
| STC626CL | MENU16 | Option 9322 job queue |
| STC626CL | SBMJOB -> STC627JQ | Batch report |
| STC626CL | MSGJOBQ | Confirmation |
| STC626 | SST632 / SST681 | Multi selections |
| STC626 | SGM525, DAT505-508, IDATE, DATGET, DATCHG, DAT507 | Date validation/formatting |
| STC626 (commented) | SCHUAL chain + SGM527 | Intended per-user school auth (inactive) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC626CL[STC626CL] --> STC626[STC626]
    STC626 --> STC626FM[STC626FM]
    STC626 --> TBLSTR[TBLSTR]
    STC626 --> SGMBSE[SGMBSE]
    STC626 --> MENUPRF[MENUPRF]
    STC626 --> MENUCTL[MENUCTL]
    STC626 --> WRKDLC[WRKDLC]
    STC626 --> WRKDPT[WRKDPT]
    STC626 -. SCHUAL commented out .-> SCHUAL[SCHUAL]
    STC626CL --> WRKDLC
    STC626CL --> WRKDPT
    STC626CL --> MENU16[MENU16]
    STC626CL --> MSGJOBQ[MSGJOBQ]
    STC626CL --> STC627JQ[STC627JQ]
    STC626 --> SST632[SST632]
    STC626 --> SST681[SST681]
```

---

## 21. Logical Architecture

- **Presentation:** one green-screen display file (STC626FM) driven by a single RPG
  program; multi-selection sub-screens from separate programs (SST632, SST681).
- **Processing layer:** OPM CL controller + OPM RPG screen program; all business logic
  inline in the RPG.
- **Data layer:** three reference files (read, plus the commented-out SCHUAL), two
  multi-member work files (per-session write), one system control file (read).
- **Batch layer:** STC627JQ consumes the work file member; job queue resolved at run
  time from option 9322.

---

## 22. Diagram Index

| Figure | Name | Section | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.6 | diagrams/fig4_erd.jpg |

All figures: to be rendered separately from the mermaid blocks in this document.

---

## 23. Technical Observations

### 23.1 Code Complexity

Low-to-moderate. Single screen loop; linear validation sequence; one queueing
subroutine; small CLP. Complexity risk is not in size but in the half-applied
05/03/2012 change (section 23.4).

### 23.2 Notable Patterns

- Member-based work file isolation (MBRGET/ADDMBR/OVRDBF/ZAPMBR/DLTOVR) shared across
  the batch-print CLP family.
- MENU16 + option number (9322) to resolve the job queue at run time.
- "Blank = all" scope encoded by reading full reference tables into the work file, with
  a business filter (top-level bases only) applied for course bases.
- User number resolution from MENUPRF at start-up (identity for auth checks).
- Multi-selection handshake: 1-char flag; caller blanks/write-protects the field and
  toggles DSC titles; UNLCK on the course work file after SST681.

### 23.3 Missing Documentation

- STC627JQ (the report) has no staged source -- layout, fields and printer cannot be
  documented.
- SST681 (multi course base) has no staged source -- its rules cannot be documented.
- SCHUAL has no staged file definition; its structure is inferred from commented code.
- The menu path/option number leading to STC626CL is not confirmed from staged source.

### 23.4 Commented-out / removed code

- **05/03/2012 (Janice Tay) "Include check for sales team/staff file for user access
  stores"** -- the CRITICAL item:
  - Line 17: F-spec for SCHUAL commented out (`05032F*SCHUAL`).
  - Lines 295-301 (WRTDTA): CHAIN SCHUAL + CALL SGM527 commented out.
  - Lines 372-378 (CHKSTR): CHAIN SCHUAL + CALL SGM527 commented out.
  - Lines 302 and 379: the tests on OUTCDA (the SGM527 result) are ACTIVE, and OUTCDA
    has no D-spec definition and no assignment anywhere in the active code. Result:
    staged source does not compile; literal behaviour = every single school rejected
    (ERR,10) and no all-schools rows written. The deployed program must differ from
    this text; live behaviour "Unable to determine from source code."
- **28/10/2003** "Allow user to run any month": lines 139-143, the WREPYM > WSYSYM
  check (ERR,9) commented out.
- STC626CL line 42: `GOTO INTERACT` commented out (the interactive-run path label no
  longer exists).
- DSPF contains legacy R3/R8 change-stamp comment lines (91/07/10 TRACY) from earlier
  releases.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| TBLSTR | Read (chain + sequential) | Available |
| SGMBSE | Read (chain + sequential) | Available |
| MENUPRF | Read (chain) | Available |
| WRKDLC | Read/Write (per member) | Available |
| WRKDPT | Read/Write (per member) | Available |
| MENUCTL | Read (chain 1) | Available (CTLSRC) |
| SCHUAL | Inaccessible (F-spec commented out) | Not found (file definition) |

### A.2 Programs

| Program | Availability |
|---|---|
| MBRGET | Not found |
| ADDMBR | Not found |
| ZAPMBR | Not found |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| STC627JQ | Not found |
| SST632 | Available |
| SST681 | Not found |
| SGM527 | Available (called only in commented-out code) |
| SGM525 | Available |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (CTLSRC) |
| DAT505 | Available (CTLSRC) |
| IDATE | Available (CTLSRC) |
| DATCHG | Available (CTLSRC) |
| DATGET | Available (CTLSRC) |
| DAT508 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC626FM | Available |

### A.4 Printer Files

None used by this module (report printing is inside STC627JQ -- Not found).

### A.5 Summary

| Category | Total | Available | Not found |
|---|---|---|---|
| Database files | 7 | 6 | 1 (SCHUAL) |
| Programs | 17 | 12 | 5 (MBRGET, ADDMBR, ZAPMBR, STC627JQ, SST681) |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC626CL.CLP | 73 | 01_SOURCE_FILE\STC626_Teacher_Hours_Summary_By_Teacher_Sch_Base\STC626CL.CLP |
| STC626.RPG | 469 | 01_SOURCE_FILE\STC626_Teacher_Hours_Summary_By_Teacher_Sch_Base\STC626.RPG |
| STC626FM.DSPF | 99 | 01_SOURCE_FILE\STC626_Teacher_Hours_Summary_By_Teacher_Sch_Base\STC626FM.DSPF |

Full text is in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| v2 (Business View) | December 2026 | Built per S301_S350_DOC_BUILD_INSTRUCTIONS.md batch standard |

---

## Appendix D: Program Call Matrix

### STC626CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| MBRGET | Unique member name | Not found |
| ADDMBR | Add members | Not found |
| STC626 | Selection screen | 01_SOURCE_FILE\STC626_Teacher_Hours_Summary_By_Teacher_Sch_Base\ |
| MENU16 | Option 9322 job queue | CTLSRC |
| MSGJOBQ | Confirmation | CTLSRC |
| ZAPMBR | Delete members | Not found |
| (SBMJOB) STC627JQ | Batch report | Not found |

### STC626.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SST632 | Multi school | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg |
| SST681 | Multi course base | Not found |
| SGM527 | Per-user school auth (COMMENTED OUT) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg |
| SGM525 | Date validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507 |
| DAT506 | Year range | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DAT505 | Century handling | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Calendar test | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DATCHG | Format conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg |
| DATGET | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DAT508 | Screen date w/ century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |

---

*End of STC626 Complete Functional Specification (Business View v2.0)*
*Traced to local source: STC626.RPG, STC626CL.CLP, STC626FM.DSPF (staged folder STC626_Teacher_Hours_Summary_By_Teacher_Sch_Base)*
*Document standard: Business View v2 | December 2026*
