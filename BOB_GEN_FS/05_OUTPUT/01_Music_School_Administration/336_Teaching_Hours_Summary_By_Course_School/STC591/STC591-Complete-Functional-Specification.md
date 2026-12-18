# STC591 -- Teaching Hrs Summary by Crse/Sch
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.5 |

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

The Teaching Hrs Summary by Crse/Sch module (STC591) lets an authorised user request a
printed summary of teaching hours broken down by course code and school. The module is a
single-screen request-and-submission program: the user selects the scope (school, course
code, or blank for all), the report month (mandatory, not in the future), and an optional
scheduled run date/time, then accepts. The controller submits the actual report program
STC594JQ (job name TCH_HRS) to a background job queue resolved from system option 9322;
the user's session continues immediately.

The module performs NO authentication call in its controller. Access is controlled by the
calling menu and IBM i object authority (see section 18).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC591CL.CLP | 73 | Controller: member management, option lookup, job submission |
| STC591.RPG | 423 | Selection screen, validation, selection queueing |
| STC591FM.DSPF | 100 | Display file, 1 record format (SCRN1) |

### 1.2 Scope

In scope: everything executed by STC591CL, STC591 and STC591FM, including validation,
multi-selection entry points, work file queueing and job submission. Out of scope: the
batch report program STC594JQ and the multi-selection programs SFC766/SST640, which are
called but not staged (their internal behaviour is "Unable to determine from source
code").

---

## 2. Program Overview

### 2.1 STC591CL.CLP (Controller)

OPM CL program. Sequence:

1. Declare variables (auth-style variables MINLVL/USRLVL/STRNUM/SPELVL are declared but
   never used -- no SGM580/GETUSR call exists in this controller).
2. MBRGET -> unique member name.
3. ADDMBR to WRKDL C (school work file) and WRKDPT (course work file); OVRDBF both to the
   new members.
4. CALL STC591 with all parameters (report month, run date, run time, cancel code) by
   reference.
5. If cancel code is not 'OK' (user returned): ZAPMBR both members, ENDPGM.
6. MENU16 with option number 9322 -> job queue name.
7. If a run date and time were entered: SBMJOB ... SCDDATE/SCDTIME (scheduled);
   otherwise: SBMJOB immediately. Command: `CALL PGM(STC594JQ) PARM(&REPYMC &MSTR &MBR1)`
   with JOB(TCH_HRS) and JOBQ from step 6.
8. MSGJOBQ with key 'TCH_HRS' -> confirmation message; ENDPGM.

### 2.2 STC591.RPG (Selection Screen)

OPM RPG. F-specs: STC591FM (workstation), TBLSTR, MENUCTL, SGMCCTL1, WRKDPL (school
work file member WRKDL C), WRKDPT. PLIST: MTRNUM (school multi flag), MCRSCD (course
multi flag), WREPYM (report month), WRUNDT (run at date), WRUNTM (run at time), CANCOD
(cancel/accept code).

Processing: chain MENUCTL (header) -> screen loop (EXFMT SCRN1). On each return: clear
error; handle Cmd02 (multi school -> CALL SFC766), Cmd04 (multi course -> CALL SST640);
validate school (CHKSTR), course (CHKCRS), report month (mandatory, YYYYMM, year range,
not future), run date/time (consistency, calendar validity, not before today, time range).
Cmd07 with no errors -> WRTDTA (queue selections) -> set CANCOD 'OK' -> return to CLP.
Cmd01 -> CANCOD 'CANCEL'.

Subroutines: INIT (implied), CHKSTR (school check), CHKCRS (course check), WRTDTA
(queue selections to work files).

### 2.3 STC591FM.DSPF (Display File)

1 record format: SCRN1. Fields: WTRNUM (school number, 3N) with WTRNAM (name, displayed),
WGCSNM (course code, 8A) with WGCDSC (description, displayed), WREPYM (report month, 6N),
WWRUND (run at date, 8Y date), WRUNTM (run at time, 6N), ERROR (60A, red when set).
Command keys: Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course, Cmd07 Accept. Screen
note (rows 99-100 area): "Note: For Licensee School selected-by Cmd 02 = Multi School".
Header shows program ID STC591, date, time, system title (CTLCTR) and footer (CTLSCR).

---

## 3. Functional Specification

### 3.1 Opening the module

The controller prepares the per-user work file members (section 2.1 steps 1-3), then the
screen opens with all scope fields blank and the hints "(Blank = all)" beside school and
course. The current date and time are shown in the header.

### 3.2 Choosing the school scope

- Single school: enter a 3-digit number; the name is echoed if it exists in the school
  master, otherwise the error "School selected does not exist." is shown.
- Multi school: Cmd02 opens SFC766 (Licensee-store capable). If selections are made, the
  number field is blanked, write-protected and shows "Multi-selected"; otherwise it
  reverts to "(Blank = all)".
- All schools: leave blank.

### 3.3 Choosing the course scope

- Single course: enter an 8-character course code; the description is echoed if it exists,
  otherwise "Course Code selected does not exist." is shown.
- Multi course: Cmd04 opens SST640. Selections blank/write-protect the field and show
  "Multi-selected"; otherwise "(Blank = all)".
- All courses: leave blank.

### 3.4 Setting the report month

Mandatory. Validated on every screen return: not blank; a real YYYYMM; within the
permitted year range; not later than the current system month.

### 3.5 Scheduling the run

Run at Date (dd/mm/yyyy) and Run at Time (hh:mm:ss) are optional. If both blank: run now.
If set: date must be a valid calendar date, in the permitted year range, not before
today; time must be 000000-235959 and, if the date is today, later than the current
time. The controller then submits the job with SCDDATE/SCDTIME.

### 3.6 Submitting (Cmd07)

Selections are queued (3.7), the job queue is resolved from option 9322, the report job
TCH_HRS (program STC594JQ) is submitted (scheduled or immediate), a confirmation message
is shown, and the session ends.

### 3.7 Queueing selections (WRTDTA)

- School field non-blank (single): flag 'Y', one row with the entered school.
- School field blank (and not multi): flag 'A', one row per school in the school master.
- Course field non-blank (single): flag 'Y', one row with the entered course number.
- Course field blank (and not multi): flag 'Y', one row per course in the course control.
Multi-selected sets were already written to the members by the selection programs.

### 3.8 Cancelling (Cmd01)

Cancel code 'CANCEL' is set; the controller deletes both work file members (ZAPMBR) and
ends. No job is submitted.

---

## 4. Logical Application Structure

```
STC591CL (controller, OPM CL)
 |-- MBRGET / ADDMBR / OVRDBF / ZAPMBR   (work file member management)
 |-- CALL STC591 (selection screen)
 |    |-- TBLSTR, SGMCCTL1, MENUCTL      (reference reads)
 |    |-- WRKDL C, WRKDPT                 (selection queueing)
 |    |-- CALL SFC766   (Cmd02 multi school)
 |    |-- CALL SST640   (Cmd04 multi course)
 |    |-- CALL SGM525 / DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508
 |        (date validity and format utilities)
 |-- MENU16 (option 9322 -> job queue)
 |-- SBMJOB  CALL PGM(STC594JQ) ... JOB(TCH_HRS)
 +-- MSGJOBQ 'TCH_HRS'
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option runs STC591CL; no authentication check is performed.
2. Controller creates a unique member name; adds it to the school work file (WRKDL C)
   and course work file (WRKDPT); overrides both files to that member.
3. STC591 displays SCRN1; the user may open multi-school (Cmd02) or multi-course
   (Cmd04) selections at any time.
4. On every screen return the entered values are re-validated (school, course, month,
   run date/time).
5. Cmd07 with no errors: WRTDTA queues the selections into the member; CANCOD set to
   'OK'; control returns to the CLP.
6. CLP resolves the job queue (MENU16 option 9322), submits STC594JQ as job TCH_HRS
   (scheduled with SCDDATE/SCDTIME if a run date/time was entered, immediate otherwise),
   shows the MSGJOBQ confirmation, and ends.
7. Cmd01: CANCOD 'CANCEL'; CLP zaps both members and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Teaching Hrs Summary by Crse/Sch] --> B[Controller: create unique member for WRKDL C and WRKDPT]
    B --> C[Open selection screen SCRN1]
    C --> D{Which key?}
    D -->|Cmd01 Return| E[Cancel: controller deletes work file members]
    D -->|Cmd02 Multi School| F[Multi-school selection SFC766]
    F --> G{Schools selected?}
    G -->|Yes| H[Show Multi-selected, write-protect school field]
    G -->|No| I[Revert to Blank = all]
    H --> C
    I --> C
    D -->|Cmd04 Multi Course| J[Multi-course selection SST640]
    J --> K{Courses selected?}
    K -->|Yes| L[Show Multi-selected, write-protect course field]
    K -->|No| M[Revert to Blank = all]
    L --> C
    M --> C
    D -->|Cmd07 Accept| N{All validations pass?}
    N -->|No| O[Show error message, stay on screen]
    O --> C
    N -->|Yes| P[Queue selections to WRKDL C and WRKDPT member]
    P --> Q[Resolve job queue from option 9322 via MENU16]
    Q --> R{Run at date and time entered?}
    R -->|Yes| S[Schedule STC594JQ at that date and time]
    R -->|No| T[Submit STC594JQ job TCH_HRS immediately]
    S --> U[Show job queue confirmation message]
    T --> U
    U --> V[End; user session continues]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Cancel vs submit | CANCOD after STC591 | 'CANCEL' -> zap members, end; 'OK' -> submit job |
| Immediate vs scheduled job | WRUNDT and WRUNTM non-zero | Both zero -> SBMJOB now; else SBMJOB with SCDDATE/SCDTIME |
| School queueing | Multi flag / field value | Multi -> already written by SFC766; single -> 1 row flag 'Y'; blank -> all schools flag 'A' |
| Course queueing | Multi flag / field value | Multi -> already written by SST640; single -> 1 row; blank -> all courses |
| Multi selection echo | Flag returned by selection program = 'Y' | Field blanked, write-protected, 'Multi-selected'; else '(Blank = all)' |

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

Full list embedded from the Business Rules Wiki (STC591-Business-Rules-Wiki.md):

- **BR-001 No School User authentication gate in the controller.** STC591CL does not call
  any authentication program (no SGM580, no GETUSR). Access is controlled by the calling
  menu and IBM i object authority. (STC591CL.CLP lines 7-46)
- **BR-002 Selections are written to an isolated multi-member work file.** MBRGET name;
  ADDMBR to WRKDL C and WRKDPT; OVRDBF to that member; the same member name is passed to
  the batch report job. (STC591CL.CLP lines 29-33)
- **BR-003 Report month is mandatory.** Zero month on accept -> "Report month must not be
  blank !". (STC591.RPG lines 88-92)
- **BR-004 Report month must be a valid YYYYMM value.** Converted to a calendar date and
  tested; invalid -> "Report month must be in YYYYMM format." (STC591.RPG lines 93-115)
- **BR-005 Report month must be inside the permitted year range.** Checked by DAT506;
  failure shows the utility's message. (STC591.RPG lines 116-125)
- **BR-006 Report month cannot be later than the current month.** WREPYM > WSYSYM ->
  "Report month must be <= system month." (STC591.RPG lines 126-131)
- **BR-007 A single school number must exist in the school master.** Chain TBLSTR; miss ->
  "School selected does not exist."; hit -> name echoed. (STC591.RPG CHKSTR)
- **BR-008 A single course code must exist in the course control table.** Chain SGMCCTL1;
  miss -> "Course Code selected does not exist."; hit -> description echoed. (STC591.RPG
  CHKCRS)
- **BR-009 Blank school means all schools are queued.** Flag 'A'; full TBLSTR read and
  each school written to the work file member. (STC591.RPG WRTDTA)
- **BR-010 Blank course code means all course codes are queued.** Full SGMCCTL1 read and
  each course written to the work file member. (STC591.RPG WRTDTA)
- **BR-011 Cmd02 opens the multi-school selection (Licensee capable).** CALL SFC766;
  selected -> field blanked/write-protected/'Multi-selected'; none -> '(Blank = all)'.
  Change 14044C replaced the previous SST632 call. (STC591.RPG lines 56-71)
- **BR-012 Cmd04 opens the multi-course-code selection.** CALL SST640; same echo
  behaviour; WRKDPT explicitly unlocked afterwards. (STC591.RPG lines 73-86)
- **BR-013 Scheduled run date and time must be complete and in the future.** Both blank
  or both set; time-without-date rejected; date valid, in range, not before today; time
  000000-235959 with valid minutes/seconds and, if today, later than now. (STC591.RPG
  lines 141-246)
- **BR-014 The report runs as a background batch job, never interactively.** MENU16
  option 9322 -> job queue; SBMJOB CALL PGM(STC594JQ) ... JOB(TCH_HRS); MSGJOBQ 'TCH_HRS';
  user session returns immediately. (STC591CL.CLP lines 46-68)
- **BR-015 Cancelling removes the temporary selection members.** Cmd01 -> CANCOD 'CANCEL'
  -> ZAPMBR both members; no partial data left. (STC591.RPG lines 50-53; STC591CL.CLP
  lines 38-40, 70-71)

---

## 9. User Stories

Full list embedded from STC591-User-Stories.md:

**Epic 1: Prepare the Report Request**

- **US-001 Open the Teaching Hrs Summary by Crse/Sch selection screen.** As a teacher
  report requester, I want to open the selection screen, so that I can define which
  schools and course codes to include. Acceptance: screen shows School, Course Code,
  Report Month, optional Run at Date/Time; "(Blank = all)" hints; Cmd01/Cmd02/Cmd04/Cmd07
  available; date/time in header.
- **US-002 Choose the report scope: single or multiple schools and course codes, or
  all.** As a requester, I want to limit the report to specific schools and course codes
  or run it for all, so that it covers exactly my area. Acceptance: single values
  validated and echoed; Cmd02 multi school (SFC766) and Cmd04 multi course (SST640)
  write-protect and show "Multi-selected"; blank queues all; single and multi mutually
  exclusive.
- **US-003 Set the report month and an optional scheduled run date and time.** As a
  requester, I want to choose the month and optionally schedule the run, so that the
  report is produced on demand or later without staying at the terminal. Acceptance:
  month mandatory/valid/not future; run date/time consistency rules; blank = immediate.

**Epic 2: Submit and Cancel the Request**

- **US-004 Submit the teaching hours summary report as a background batch job.** As a
  requester, I want Accept to submit a background job, so that I am not kept waiting.
  Acceptance: selections queued; job queue from option 9322; STC594JQ submitted as
  TCH_HRS (scheduled or immediate); confirmation shown; session continues.
- **US-005 Cancel the request without leaving partial selections behind.** As a requester,
  I want Return to cancel cleanly, so that no half-entered data remains. Acceptance:
  cancel code set; both members deleted; no job submitted.

---

## 10. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | Report month (Cmd07) | Not blank | "Report month must not be blank !" |
| V-002 | Report month (Cmd07) | Converts to a real calendar month | "Report month must be in YYYYMM format." |
| V-003 | Report month (Cmd07) | Year inside permitted range (date range utility) | Message from the date range utility |
| V-004 | Report month (Cmd07) | <= current system month | "Report month must be <= system month." |
| V-005 | School number (Cmd07, entered, not multi) | Exists in school master | "School selected does not exist." |
| V-006 | Course code (Cmd07, entered, not multi) | Exists in course control table | "Course Code selected does not exist." |
| V-007 | Run at time | If date blank, time must also be blank | "Run at Time can only be 0 if the Run at Date is blank." |
| V-008 | Run at date (entered) | Valid calendar date; permitted year range | "Invalid Run at Date entered." / utility message |
| V-009 | Run at date | Not before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at time (entered) | 000000-235959, valid minutes/seconds; if today, later than now | "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Representation | Purpose |
|---|---|---|
| Selection scope | PLIST + work file rows | What the report must cover (schools x courses x month) |
| Work file member | WRKDL C / WRKDPT member named by MBRGET | Per-user isolated selection store |
| Job queue reference | MENU16 option 9322 | Destination of the report job |
| Batch job | STC594JQ, job name TCH_HRS | The actual report (not staged) |
| Confirmation message | MSGJOBQ key 'TCH_HRS' | User feedback that the job was submitted |

---

## 12. Database Analysis

### 12.1 TBLSTR (School Master)

Read (chain + sequential). Validated for single school; read in full when blank. Fields:
STRNUM 3N (key), STRNAM (name), plus many legacy master fields (see staged TBLSTR.pf).
Not updated.

### 12.2 SGMCCTL1 (Course Control, logical over SGMCCT)

Read (chain + sequential). Validated for single course code (SGCSNM 8A key); read in full
when blank. Fields used: SGCSNM, SGCNUM, SGCDSC. Not updated.

### 12.3 WRKDL C (School Selection Work File, member of WRKDL C / staged def WRKDLC)

Write (per-member, created/zapped by CLP). Key WSTORE 3N. Written by WRTDTA (single or
all schools) and by SFC766 (multi). Flag field MTRNUM ('Y'/'A'/'N'). Other fields in the
staged definition (charges, dept) are not used by this module.

### 12.4 WRKDPT (Course Selection Work File)

Write (per-member). 6-part key (ASNUM, IDEPT, ISDEPT, ICLAS, ISCLAS, INUMBR); this module
writes ASNUM with zero level fields. Flag field MCRSCD ('Y'/'N'). Written by WRTDTA and
by SST640.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION : "school is queued for the report"
    COURSE_CONTROL ||--o{ COURSE_SELECTION : "course is queued for the report"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"

    SCHOOL_MASTER {
        n school_number PK
        a school_name
    }
    COURSE_CONTROL {
        a course_short_name PK
        n course_number
        a course_description
    }
    SCHOOL_SELECTION {
        a scope_flag
        n queued_school
    }
    COURSE_SELECTION {
        a scope_flag
        n queued_course
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        a member_name
    }
```

### 12.6 MENUCTL (System Control)

Chain 1 at start. Header title and footer. Not updated.

---

## 13. Data Flow

1. User input (screen) -> validation routines -> selection queueing.
2. TBLSTR -> CHKSTR (echo) and WRTDTA (queue all/school).
3. SGMCCTL1 -> CHKCRS (echo) and WRTDTA (queue all/courses).
4. SFC766 / SST640 -> WRKDL C / WRKDPT members (multi selections, written by those
   programs).
5. Work file member + report month + member name -> STC594JQ (batch, via SBMJOB).
6. MENU16 option 9322 -> job queue name -> SBMJOB JOBQ.
7. MSGJOBQ 'TCH_HRS' -> user confirmation.

---

## 14. User Interface Analysis

Screen SCRN1 (Teaching Hrs Summary by Crse/Sch):

| Area | Content | Business Meaning |
|---|---|---|
| Header | STC591, Date, Time, system title, footer | Standard system header |
| School field | 3-digit number + name echo | Single school scope; blank = all |
| Course field | 8-char code + description echo | Single course scope; blank = all |
| Report Month | 6-digit YYYYMM | Mandatory reporting period |
| Run at Date | dd/mm/yyyy | Optional schedule date (blank = now) |
| Run at Time | hh:mm:ss | Optional schedule time |
| Error line | 60-char red message | Validation feedback |
| Cmd01 | Return | Cancel; members cleaned up |
| Cmd02 | Multi School | SFC766 Licensee-capable multi selection |
| Cmd04 | Multi Course | SST640 multi selection |
| Cmd07 | Accept | Validate, queue, submit batch job |
| Note | "Note: For Licensee School selected-by Cmd 02 = Multi School" | Documented in the DSPF itself |

---

## 15. Reports

The report produced by this request (Teaching Hours Summary by Course/School, job
TCH_HRS) is generated by STC594JQ, which is not staged. Its layout, data sources and
printer destination (determined by the job queue of option 9322) are "Unable to
determine from source code." This module itself produces no on-screen or printed output
other than the confirmation message.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | STC591CL | Unique work file member name | Not found |
| ADDMBR | STC591CL | Add member to WRKDL C and WRKDPT | Not found |
| ZAPMBR | STC591CL | Delete members on cancel | Not found |
| MENU16 | STC591CL | Option 9322 -> job queue | Available (CTLSRC) |
| MSGJOBQ | STC591CL | Confirmation message | Available (CTLSRC) |
| STC594JQ | STC591CL (batch) | The report program | Not found |
| SFC766 | STC591 (Cmd02) | Multi-school selection (Licensee) | Not found |
| SST640 | STC591 (Cmd04) | Multi-course selection | Available |
| SGM525 | STC591 | Date validity test | Available |
| DAT507 | STC591 | Date format conversion | Available (CTLSRC) |
| DAT506 | STC591 | Year range check | Available (CTLSRC) |
| DAT505 | STC591 | Run-date century handling | Available (CTLSRC) |
| IDATE | STC591 | Calendar date test | Available (CTLSRC) |
| DATCHG | STC591 | SYS->YMD conversion | Available (CTLSRC) |
| DATGET | STC591 | System date | Available (CTLSRC) |
| DAT508 | STC591 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| File | Used By | Note |
|---|---|---|
| STC591FM | STC591 | The only display file; 1 record format (SCRN1) |

---

## 17. Error Handling

- All error messages live in a compile-time ERR table (14 positions, 60 chars); positions
  10-14 unused. Messages are copied to the on-screen ERROR field (red highlight) and the
  screen is re-displayed; no message file (MQRY) or escape handler is used.
- Work file member cleanup is guaranteed on the cancel path by ZAPMBR.
- Job submission errors (e.g. queue unavailable) are handled by the standard SBMJOB
  completion; no explicit CL error handling is present.

| ID | Message | Trigger |
|---|---|---|
| ERR,1 | School selected does not exist. | Unknown single school |
| ERR,2 | Course Code selected does not exist. | Unknown single course |
| ERR,3 | Invalid Run at Date entered. | Bad/missing run date |
| ERR,4 | Run at Date cannot be before Current Date. | Past run date |
| ERR,5 | Run at Time can only be 0 if the Run at Date is blank. | Time without date |
| ERR,6 | Invalid Run at Time entered. | Time out of range / too early today |
| ERR,7 | Report month must not be blank ! | Zero month |
| ERR,8 | Report month must be in YYYYMM format. | Not a real month |
| ERR,9 | Report month must be <= system month. | Future month |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in STC591CL -- no SGM580 or other auth call. Controlled by the calling menu and IBM i object authority on STC591CL |
| Access level | Not applicable (no MINLVL mechanism in this controller; the CLP declares MINLVL-style variables but never uses them) |
| Data isolation | Per-user work file member (MBRGET name) |
| Cleanup | ZAPMBR on cancel; overrides released at end |
| Report data | Produced by STC594JQ; its own security is "Unable to determine from source code" |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Teacher reporting menu] --> CLP[STC591CL]
    CLP --> MBR[MBRGET]
    CLP --> ADD[ADDMBR]
    CLP --> STC591[STC591]
    STC591 --> SFC766[SFC766 multi school]
    STC591 --> SST640[SST640 multi course]
    STC591 --> SGM525[SGM525]
    STC591 --> DAT507[DAT507]
    STC591 --> DAT506[DAT506]
    STC591 --> DAT505[DAT505]
    STC591 --> IDATE[IDATE]
    STC591 --> DATCHG[DATCHG]
    STC591 --> DATGET[DATGET]
    STC591 --> DAT508[DAT508]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB]
    SBM --> STC594JQ[STC594JQ job TCH_HRS]
    CLP --> MSJ[MSGJOBQ]
    CLP --> ZAP[ZAPMBR]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC591CL | MBRGET / ADDMBR / ZAPMBR | Member lifecycle |
| STC591CL | STC591 | Selection screen |
| STC591CL | MENU16 | Option 9322 job queue |
| STC591CL | SBMJOB -> STC594JQ | Batch report |
| STC591CL | MSGJOBQ | Confirmation |
| STC591 | SFC766 / SST640 | Multi selections |
| STC591 | SGM525, DAT505-508, IDATE, DATGET, DATCHG, DAT507 | Date validation/formatting |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC591CL[STC591CL] --> STC591[STC591]
    STC591 --> STC591FM[STC591FM]
    STC591 --> TBLSTR[TBLSTR]
    STC591 --> SGMCCTL1[SGMCCTL1]
    STC591 --> MENUCTL[MENUCTL]
    STC591 --> WRKDLC[WRKDL C]
    STC591 --> WRKDPT[WRKDPT]
    STC591CL --> WRKDLC
    STC591CL --> WRKDPT
    STC591CL --> MENU16[MENU16]
    STC591CL --> MSGJOBQ[MSGJOBQ]
    STC591CL --> STC594JQ[STC594JQ]
    STC591 --> SFC766[SFC766]
    STC591 --> SST640[SST640]
```

---

## 21. Logical Architecture

- **Presentation:** one green-screen display file (STC591FM) driven by a single RPG
  program; multi-selection sub-screens come from separate programs (SFC766, SST640).
- **Processing layer:** OPM CL controller + OPM RPG screen program; no services program
  layer; all business logic inline in the RPG.
- **Data layer:** two reference files (read), two multi-member work files (per-session
  write), one system control file (read).
- **Batch layer:** a separate report program (STC594JQ) consumes the work file member;
  job queue resolved at run time from option 9322.

---

## 22. Diagram Index

| Figure | Name | Section | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.5 | diagrams/fig4_erd.jpg |

All figures: to be rendered separately from the mermaid blocks in this document.

---

## 23. Technical Observations

### 23.1 Code Complexity

Low-to-moderate. The RPG is a single screen loop with a long linear validation sequence
(date utilities called in sequence) and one queueing subroutine. No nested subfile
processing. The CLP is a straight-line 30-line sequence.

### 23.2 Notable Patterns

- Member-based work file isolation (MBRGET/ADDMBR/OVRDBF/ZAPMBR) shared across the
  batch-print CLP family.
- MENU16 + option number (9322) to resolve the job queue at run time.
- "Blank = all" scope encoded by copying full reference tables into the work file.
- Multi-selection handshake: selection program returns a 1-char flag; the caller blanks
  and write-protects the field and toggles DSC titles.

### 23.3 Missing Documentation

- STC594JQ (the report itself) has no staged source -- layout, fields and printer cannot
  be documented.
- SFC766 (Licensee multi-school) has no staged source -- its rules cannot be documented.
- The menu path/option number leading to STC591CL is not confirmed from staged source.

### 23.4 Commented-out / removed code

- Header tag 140414 "Add Licencee store"; change tag 14044C: the previous multi-school
  call `CALL 'SST632'` remains as a commented line above the active `CALL 'SFC766'`.
  Active behaviour follows SFC766.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| TBLSTR | Read (chain + sequential) | Available |
| SGMCCTL1 (over SGMCCT) | Read (chain + sequential) | Available |
| WRKDL C (def WRKDL C / WRKDLC) | Read/Write (per member) | Available |
| WRKDPT | Read/Write (per member) | Available |
| MENUCTL | Read (chain 1) | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| MBRGET | Not found |
| ADDMBR | Not found |
| ZAPMBR | Not found |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| STC594JQ | Not found |
| SFC766 | Not found |
| SST640 | Available |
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
| STC591FM | Available |

### A.4 Printer Files

None used by this module (report printing is inside STC594JQ -- Not found).

### A.5 Summary

| Category | Total | Available | Not found |
|---|---|---|---|
| Database files | 5 | 5 | 0 |
| Programs | 16 | 11 | 5 (MBRGET, ADDMBR, ZAPMBR, STC594JQ, SFC766) |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC591CL.CLP | 73 | 01_SOURCE_FILE\STC591_Teaching_Hours_Summary_By_Course_School\STC591CL.CLP |
| STC591.RPG | 423 | 01_SOURCE_FILE\STC591_Teaching_Hours_Summary_By_Course_School\STC591.RPG |
| STC591FM.DSPF | 100 | 01_SOURCE_FILE\STC591_Teaching_Hours_Summary_By_Course_School\STC591FM.DSPF |

Full text is in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| v2 (Business View) | December 2026 | Built per S301_S350_DOC_BUILD_INSTRUCTIONS.md batch standard |

---

## Appendix D: Program Call Matrix

### STC591CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| MBRGET | Unique member name | Not found |
| ADDMBR | Add members | Not found |
| STC591 | Selection screen | 01_SOURCE_FILE\STC591_Teaching_Hours_Summary_By_Course_School\ |
| MENU16 | Option 9322 job queue | CTLSRC |
| MSGJOBQ | Confirmation | CTLSRC |
| ZAPMBR | Delete members | Not found |
| (SBMJOB) STC594JQ | Batch report | Not found |

### STC591.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SFC766 | Multi school (Licensee) | Not found |
| SST640 | Multi course | 01_SOURCE_FILE\_SUBPROGRAMS\SST640.rpg |
| SGM525 | Date validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507 |
| DAT506 | Year range | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DAT505 | Century handling | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Calendar test | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DATCHG | Format conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg |
| DATGET | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DAT508 | Screen date w/ century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |

---

*End of STC591 Complete Functional Specification (Business View v2.0)*
*Traced to local source: STC591.RPG, STC591CL.CLP, STC591FM.DSPF (staged folder STC591_Teaching_Hours_Summary_By_Course_School)*
*Document standard: Business View v2 | December 2026*
