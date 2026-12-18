# STC595 -- Teachers' Active Class Report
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.7 |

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

The Teachers' Active Class Report module (STC595) lets an authorised user request a
printed report of teachers' active classes. The module is a single-screen
request-and-submission program with SIX scope dimensions (company, school, course, day
of week, teacher -- each single/multi/blank-all -- plus a mandatory records-source
option 1/2/3) and a mandatory report month (YYYYMM, not in the future). An optional
run-at date/time schedules the job; otherwise it runs immediately. On accept, the
selections are queued into four per-user work file members and the report program
STC518JQ (job TCH_CLS) is submitted to a background job queue resolved from system
option 9322. The user's session continues immediately.

The module performs NO authentication call in its controller (section 18). The batch
report program ID (STC518JQ) differs from the module prefix (STC595) because the report
was deliberately re-pointed from STC596 to STC518 in August 2004 -- see section 23.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC595CL.CLP | 85 | Controller: member management, option lookup, job submission |
| STC595.RPG | 659 | Selection screen, validation, selection queueing |
| STC595FM.DSPF | 145 | Display file, 1 record format (SCRN1) |

### 1.2 Scope

In scope: everything executed by STC595CL, STC595 and STC595FM, including validation,
multi-selection entry points, teacher search, work file queueing and job submission. Out
of scope: the batch report program STC518JQ (and predecessor STC596) and the
multi-selection programs STC586/SST632/SST640/SST846 (SST632 and SST640 staged; the
others not staged).

---

## 2. Program Overview

### 2.1 STC595CL.CLP (Controller)

OPM CL program. Sequence:

1. Declare variables (no auth variables used -- no SGM580/GETUSR call).
2. MBRGET -> unique member name (&MBR1).
3. ADDMBR to WRKDP, WRKDLC, WRKDPT, WRKMPY with &MBR1; OVRDBF all four to &MBR1.
4. CALL STC595 with &MTCHN (teacher#), &REPYM, &XRUNDT, &XRUNTM, &CANCOD, &OPTION.
5. If &CANCOD = 'CANCEL  ': ZAPMBR all four members; DLTOVR FILE(*ALL); ENDPGM.
6. MENU16 with option number 9322 -> job queue name (&RUNQ).
7. If &XRUNDT = 0: SBMJOB immediately (label SCREEN1). Otherwise SBMJOB with
   SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (scheduled).
   Command both paths: `CALL PGM(STC518JQ) PARM(&REPYMC &MTCHNC &MBR1 &OPTION)`
   JOB(TCH_CLS) JOBQ(&RUNQ).
8. MSGJOBQ with key 'TCH_CLS'; DLTOVR FILE(*ALL); ENDPGM.

### 2.2 STC595.RPG (Selection Screen)

OPM RPG. F-specs: STC595FM (workstation), ICPCMP, TBLSTR, TBLFLD, SGMCCTL1, MENUCTL,
STCMST, WRKDLC, WRKDP, WRKDPT, WRKMPY. PLIST: MTCNUM (5N teacher number out), WREPYM
(6N report month), WRUNDT (6N run date), WRUNTM (run time), CANCOD (8), OPTIOC (1A
option out).

Key lists: KEYS3 (WBLNAM = 'SZDAYC' + WDAYC6) chains the day table; KEYMPY
(YSWNMB + YSWTYP) chains the day work file.

Processing: chain MENUCTL (header); EXSR INIT (clear fields, titles from TTL/DSC,
system date/century via DATGET + DATCHG, screen date via DAT508, system YM via DAT507);
screen loop (EXFMT SCRN1). On each return: clear error; handle Cmd02 (multi company ->
STC586), Cmd03 (multi school -> SST632), Cmd04 (multi course -> SST640), Cmd05 (multi
day -> SST846); validate company (CHKCMP), school (CHKSTR), course (CHKCSE), day
(CHKDAY); when not multi-company, handle Cmd06 (teacher search -> STC501) and validate
the teacher (CHAIN STCMST, name via SST508); validate report month (blank, YYYYMM, year
range, not future); validate records option (1/2/3); validate run date/time. Cmd07 with
no errors -> WRTDTA -> CANCOD 'ACCEPT  ', OPTIOC = OPTION -> return. Cmd01 -> CANCOD
'CANCEL  '.

Subroutines: INIT, CHKSTR, CHKCMP, CHKCSE, CHKDAY, TCHNAM, WRTDTA.

### 2.3 STC595FM.DSPF (Display File)

1 record format: SCRN1. Fields: XCOCO# (company, 3Y) with XCONAM (REFFLD ICPCMP),
WTRNUM (school, 3Y) with WTRNAM (REFFLD TBLSTR), WGCSNM (course, 8A) with WGCDSC,
WDAYC (day code, 1A) with WDAYT (description, 35A), WTCNUM (teacher, 5Y, N27) with
WTCNAM (N27), WREPYM (report month, 6Y, hint "( YYYYMM )"), OPTION (records source, 1Y,
hint "( 1=Yamaha,2=Data Exchange,3=BOTH - )"), WWRUND (run date, 8Y), WRUNTM (run time,
6Y), ERROR (60A, red when set), TITLE. Command keys: Cmd01 Return, Cmd02 Multi Company,
Cmd03 Multi School, Cmd04 Multi Course, Cmd05 Multi Day, Cmd06 Search Teacher# (N27
only), Cmd07 Accept. Indicator 27 (set when multi-company) hides the teacher field and
key.

---

## 3. Functional Specification

### 3.1 Opening the module

The controller prepares the four per-user work file members (section 2.1), then the
screen opens with all scope fields blank, "(Blank = all)" hints, and the teacher field
visible. The century-inclusive date and time are shown in the header.

### 3.2 Choosing the company scope

- Single company: enter a 3-digit number; the name is echoed if it exists in the
  company master, otherwise "Company entered does not exist."
- Multi company: Cmd02 opens STC586. Selections blank/write-protect the field and show
  "Multi-selected"; none -> "(Blank = all)". Multi-company ALSO hides the Teacher #
  field/key and forces all teachers.
- All companies: leave blank.

### 3.3 Choosing the school scope

- Single school: echoed from the school master, or "School entered does not exist."
- Multi school: Cmd03 opens SST632 (same echo pattern).
- All schools: leave blank (flag 'Y').

### 3.4 Choosing the course scope

- Single course: echoed from the course control, or "Course code selected does not
  exist."
- Multi course: Cmd04 opens SST640; WRKDPT explicitly unlocked after the call.
- All courses: leave blank.

### 3.5 Choosing the day scope

- Single day: a 1-character day code validated against the day table entry 'SZDAYC';
  description echoed, or "Day code does not exist."
- Multi day: Cmd05 opens SST846; WRKMPY explicitly unlocked after the call.
- All days: leave blank -- every ACTIVE day table entry (non-blank value) is queued.

### 3.6 Choosing the teacher scope

- Available only when multi-company is NOT active.
- Cmd06 opens the common teacher search subfile (STC501: name/number/telephone/pager);
  the found number fills the field and the name is echoed.
- Manual entry validated against the teacher master ("Teacher# does not exist."); the
  name is concatenated by SST508.
- Blank = all teachers (the report job receives teacher number 0).

### 3.7 Setting the report month, records option and schedule

- Report month: mandatory, real YYYYMM, in the permitted year range, NOT later than the
  current system month (this check IS active here).
- Records Retrieve From: mandatory; 1 = Yamaha, 2 = Data Exchange, 3 = BOTH; anything
  else -> "Please key in 1,2 or 3 only !".
- Run at Date/Time: both blank = run now; otherwise full validation (see 10/BR-011).

### 3.8 Submitting (Cmd07)

WRTDTA queues: companies to WRKDP (single or all ICPCMP), schools to WRKDLC (single or
all TBLSTR, flag 'Y'), courses to WRKDPT (single or all SGMCCTL1, level fields zero),
days to WRKMPY (single day, or all active day-table values; SSWTYP = day character,
SSWNMB = 0). Rows are written only if not already present. CANCOD 'ACCEPT  ', OPTIOC =
OPTION; CLP resolves the job queue (option 9322) and submits STC518JQ (job TCH_CLS)
with PARM(&REPYMC &MTCHNC &MBR1 &OPTION) -- scheduled if a run date was entered -- then
shows the MSGJOBQ confirmation and releases overrides.

### 3.9 Cancelling (Cmd01)

CANCOD 'CANCEL  '; CLP zaps all four members, releases overrides; no job submitted.

---

## 4. Logical Application Structure

```
STC595CL (controller, OPM CL)
 |-- MBRGET / ADDMBR x4 / OVRDBF x4 / ZAPMBR x4 / DLTOVR
 |-- CALL STC595 (selection screen)
 |    |-- ICPCMP, TBLSTR, SGMCCTL1, TBLFLD, STCMST, MENUCTL  (reference reads)
 |    |-- WRKDP, WRKDLC, WRKDPT, WRKMPY                       (selection queueing)
 |    |-- CALL STC586  (Cmd02 multi company)
 |    |-- CALL SST632  (Cmd03 multi school)
 |    |-- CALL SST640  (Cmd04 multi course)
 |    |-- CALL SST846  (Cmd05 multi day)
 |    |-- CALL STC501  (Cmd06 teacher search)
 |    |-- CALL SST508  (teacher name concatenation)
 |    +-- CALL SGM525 / DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508
 |-- MENU16 (option 9322 -> job queue)
 |-- SBMJOB  CALL PGM(STC518JQ) ... JOB(TCH_CLS)
 +-- MSGJOBQ 'TCH_CLS'
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option runs STC595CL; no authentication check.
2. Controller creates one unique member name in WRKDP, WRKDLC, WRKDPT, WRKMPY and
   overrides all four to it.
3. STC595 displays SCRN1; the user may open any multi-selection (Cmd02-05) or the
   teacher search (Cmd06, single-company mode only).
4. On every screen return the entered values are re-validated (company, school, course,
   day, teacher when visible, month, option, run date/time).
5. Cmd07 with no errors: WRTDTA queues the four scopes; CANCOD 'ACCEPT  '; CLP resolves
   the job queue (option 9322) and submits STC518JQ as TCH_CLS (scheduled or immediate),
   shows the confirmation, releases overrides, ends.
6. Cmd01: CANCOD 'CANCEL  '; CLP zaps all four members, releases overrides, ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Teachers Active Class Report] --> B[Controller: create unique member in WRKDP, WRKDLC, WRKDPT, WRKMPY]
    B --> C[Open selection screen SCRN1]
    C --> D{Which key?}
    D -->|Cmd01 Return| E[Cancel: controller deletes all four work file members]
    D -->|Cmd02 Multi Company| F[Multi-company selection STC586]
    F --> G{Companies selected?}
    G -->|Yes| H[Show Multi-selected; hide Teacher fields]
    G -->|No| I[Revert to Blank = all]
    H --> C
    I --> C
    D -->|Cmd03 Multi School| J[Multi-school selection SST632]
    J --> K{Schools selected?}
    K -->|Yes| L[Show Multi-selected, write-protect school]
    K -->|No| M[Revert to Blank = all]
    L --> C
    M --> C
    D -->|Cmd04 Multi Course| N[Multi-course selection SST640]
    N --> O{Courses selected?}
    O -->|Yes| P[Show Multi-selected, write-protect course]
    O -->|No| Q[Revert to Blank = all]
    P --> C
    Q --> C
    D -->|Cmd05 Multi Day| R[Multi-day selection SST846]
    R --> S{Days selected?}
    S -->|Yes| T[Show Multi-selected, write-protect day]
    S -->|No| U[Revert to Blank = all]
    T --> C
    U --> C
    D -->|Cmd06 Search Teacher| V[Teacher search subfile STC501]
    V --> C
    D -->|Cmd07 Accept| W{All validations pass?}
    W -->|No| X[Show error message, stay on screen]
    X --> C
    W -->|Yes| Y[Queue company, school, course, day to the four work file members]
    Y --> Z[Resolve job queue from option 9322 via MENU16]
    Z --> AA{Run at date entered?}
    AA -->|Yes| AB[Schedule STC518JQ at that date and time]
    AA -->|No| AC[Submit STC518JQ job TCH_CLS immediately]
    AB --> AD[Show job queue confirmation message]
    AC --> AD
    AD --> AE[End; user session continues]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Cancel vs submit | CANCOD after STC595 | 'CANCEL  ' -> zap 4 members, release overrides; 'ACCEPT  ' -> submit job |
| Immediate vs scheduled job | &XRUNDT non-zero | Zero -> SBMJOB now; else SCDDATE/SCDTIME |
| Teacher field visible | Indicator 27 (multi-company flag) | 27 off (single company/blank) -> teacher field + Cmd06 shown and validated; 27 on -> hidden, teacher = 0 |
| Company queueing | Multi flag / field value | Multi -> written by STC586; single -> 1 row; blank -> all ICPCMP companies |
| School queueing | Multi flag / field value | Multi -> written by SST632; single -> 1 row flag 'Y'; blank -> all TBLSTR rows flag 'Y' |
| Course queueing | Multi flag / field value | Multi -> written by SST640; single -> 1 row; blank -> all SGMCCTL1 rows |
| Day queueing | Multi flag / field value | Multi -> written by SST846; single -> 1 row (day char, SSWNMB 0); blank -> all active day-table values |
| Multi selection echo | Flag returned = 'Y' | Field blanked/write-protected, 'Multi-selected'; else '(Blank = all)' |
| Write-if-absent | Chain to work file | Chain miss -> WRITER; hit -> skip |

---

## 7. State Transitions

| State | Entered By | Exit To |
|---|---|---|
| Selecting | Screen open | Validating (any return) |
| Validating | EXFMT return | Selecting (error) / Queueing (Cmd07 clean) / Ended (Cmd01) |
| Queueing | Cmd07 accepted | Ended via CLP submit path |
| Ended | Submit or cancel | (session returns to menu) |

No persisted state machine; all state is in the screen and the per-session members.

---

## 8. Business Rules

Full list embedded from the Business Rules Wiki (STC595-Business-Rules-Wiki.md):

- **BR-001 No School User authentication gate in the controller.** STC595CL calls no
  auth program; access controlled by menu and object authority. (STC595CL.CLP lines
  11-85)
- **BR-002 Selections are written to four isolated multi-member work files.** MBRGET
  name; ADDMBR to WRKDP, WRKDLC, WRKDPT, WRKMPY; OVRDBF all four; member name passed to
  the batch job; DLTOVR FILE(*ALL) at end. (STC595CL.CLP lines 34-42, 85)
- **BR-003 Company scope -- single, multi or all.** Single validated in ICPCMP (ERR,10);
  Cmd02 -> STC586 (not staged); blank -> all companies queued. (CHKCMP lines 521-536;
  lines 83-101; WRTDTA lines 376-400)
- **BR-004 School scope -- single, multi or all.** Single validated in TBLSTR (ERR,1);
  Cmd03 -> SST632; blank -> all schools, flag 'Y'. (CHKSTR lines 502-517; lines 105-120;
  WRTDTA lines 402-426)
- **BR-005 Course scope -- single, multi or all.** Single validated in SGMCCTL1
  (ERR,12); Cmd04 -> SST640, UNLCK WRKDPT; blank -> all courses. (CHKCSE lines 540-556;
  lines 122-136; WRTDTA lines 429-463)
- **BR-006 Day scope -- single day code, multi or all active days.** Single validated in
  TBLFLD 'SZDAYC' (ERR,13); Cmd05 -> SST846, UNLCK WRKMPY; blank -> all active
  (non-blank value) day entries. (CHKDAY lines 560-579; lines 138-151; WRTDTA lines
  466-497)
- **BR-007 Teacher scope -- single teacher or all, with search.** Visible only in
  single-company mode; Cmd06 -> STC501; manual entry validated in STCMST (ERR,2); name
  via SST508; blank = all; teacher number passed to the job. (lines 159-184; TCHNAM
  lines 583-593)
- **BR-008 Multi-company disables the teacher selection.** Multi-company sets indicator
  27 (hides teacher field/key), blanks the name, and the report gets teacher 0. (lines
  87-93; DSPF N27 fields)
- **BR-009 Report month is mandatory, valid, in range and not in the future.** ERR,7 /
  ERR,8 / DAT506 / WREPYM > WSYSYM -> ERR,9 (ACTIVE here, unlike STC626). (lines
  186-229)
- **BR-010 The records-source option is mandatory and limited to 1, 2 or 3.** 1 =
  Yamaha, 2 = Data Exchange, 3 = BOTH; else "Please key in 1,2 or 3 only !"; value
  passed to the job. (lines 235-247; CLP PARM &OPTION)
- **BR-011 Scheduled run date and time must be complete and not in the past.** Both
  blank or both set; date valid/in-range/not before today; time 000000-235959 with
  valid minutes/seconds and, if today, later than now. (lines 249-357)
- **BR-012 Queueing writes to four work files with specific keys.** Company -> WRKDP
  (IDEPT); school -> WRKDLC (WSTORE, flag 'Y' single and all); course -> WRKDPT (ASNUM,
  level fields zero); day -> WRKMPY (SSWTYP = day char, SSWNMB = 0); write-if-absent
  pattern; multi programs write their own rows. (WRTDTA lines 374-498)
- **BR-013 The report runs as a background batch job produced by STC518JQ.** MENU16
  option 9322; SBMJOB CALL PGM(STC518JQ) PARM(&REPYMC &MTCHNC &MBR1 &OPTION)
  JOB(TCH_CLS); MSGJOBQ 'TCH_CLS'. The report program was changed from STC596 to STC518
  on 30 Aug 2004 (header note) -- intentional, different prefix. (STC595CL.CLP lines
  55-77; STC595.RPG header lines 7-12)
- **BR-014 Cancelling removes all four temporary selection members.** Cmd01 -> CANCOD
  'CANCEL  ' -> ZAPMBR x4 + DLTOVR *ALL. (lines 77-80; CLP lines 47-49, 80-84)

---

## 9. User Stories

Full list embedded from STC595-User-Stories.md:

**Epic 1: Prepare the Report Request**

- **US-001 Open the Teachers' Active Class Report selection screen.** As a teacher
  report requester, I want to open the selection screen, so that I can define the
  scope. Acceptance: title "Teachers' Active Class Report"; fields Company, School,
  Course, Day, Teacher (hidden under multi-company), Report Month, Records Retrieve
  From, optional run date/time; "(Blank = all)" hints; Cmd01-07 as labelled; date/time
  in header.
- **US-002 Choose the report scope across company, school, course, day and teacher.**
  As a requester, I want to limit the report per dimension or run it for all, so that
  it covers exactly my area. Acceptance: single values validated and echoed (ERR,10 /
  ERR,1 / ERR,12 / ERR,13); Cmd02-05 multi selections write-protect and show
  "Multi-selected"; blank queues all; single and multi mutually exclusive.
- **US-003 Find a teacher by name/number using the teacher search.** As a requester, I
  want to search a teacher, so that I can scope the report to one teacher. Acceptance:
  teacher field visible only in single-company mode; Cmd06 opens STC501; found number
  echoed with name; unknown number -> "Teacher# does not exist."; blank = all teachers;
  teacher number (or 0) passed to the job.
- **US-004 Set the report month, the records source option, and an optional schedule.**
  As a requester, I want to choose month, source (1/2/3) and optional schedule.
  Acceptance: month mandatory/valid/in-range/not future; option 1/2/3 mandatory; run
  date/time consistency rules; blank = immediate.

**Epic 2: Submit and Cancel the Request**

- **US-005 Submit the active class report as a background batch job.** As a requester,
  I want Accept to submit a background job, so that I am not kept waiting. Acceptance:
  four work file members written; job queue from option 9322; STC518JQ submitted as
  TCH_CLS with month/teacher/member/option; scheduled or immediate; confirmation shown;
  overrides released.
- **US-006 Cancel the request without leaving partial selections behind.** As a
  requester, I want Return to cancel cleanly. Acceptance: all four members deleted;
  overrides released; no job submitted.

---

## 10. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | Company (Cmd07, entered, not multi) | Exists in company master | "Company entered does not exist." |
| V-002 | School (Cmd07, entered, not multi) | Exists in school master | "School entered does not exist." |
| V-003 | Course (Cmd07, entered, not multi) | Exists in course control table | "Course code selected does not exist." |
| V-004 | Day (Cmd07, entered, not multi) | Exists in day table | "Day code does not exist." |
| V-005 | Teacher (Cmd07, entered, not multi-company) | Exists in teacher master | "Teacher# does not exist." |
| V-006 | Report month (Cmd07) | Not blank | "Report month must not be blank !" |
| V-007 | Report month (Cmd07) | Real calendar month | "Report month must be in YYYYMM format." |
| V-008 | Report month (Cmd07) | Permitted year range | Message from date range utility |
| V-009 | Report month (Cmd07) | <= current system month | "Report month must be <= system month." |
| V-010 | Records option (Cmd07) | 1, 2 or 3 | "Please key in 1,2 or 3 only !" |
| V-011 | Run at date (Cmd07) | Present if time entered; valid calendar date; permitted year range | "Invalid Run at Date entered." / utility message |
| V-012 | Run at date (Cmd07) | Not before current date | "Run at Date cannot be before Current Date." |
| V-013 | Run at time (Cmd07, entered) | 000000-235959, valid minutes/seconds; if today, later than now | "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Representation | Purpose |
|---|---|---|
| Selection scope | PLIST + four work file members + teacher number + option | What the report must cover and where it reads from |
| Work file members | WRKDP / WRKDLC / WRKDPT / WRKMPY member named by MBRGET | Per-user isolated selection stores |
| Records source option | 1-char (1/2/3) | Chooses Yamaha, Data Exchange, or both record sources |
| Job queue reference | MENU16 option 9322 | Destination of the report job |
| Batch job | STC518JQ, job name TCH_CLS | The actual report (not staged) |
| Confirmation message | MSGJOBQ key 'TCH_CLS' | User feedback |

---

## 12. Database Analysis

### 12.1 ICPCMP (Company Master)

Read (chain + sequential). Single company validated; full table read when blank. NOT
staged; ICOCO# (key) and ICONAM (name) inferred from code/DSPF REFFLD. Not updated.

### 12.2 TBLSTR (School Master)

Read (chain + sequential). Same pattern. Staged (TBLSTR.pf). Not updated.

### 12.3 SGMCCTL1 (Course Control, logical over SGMCCT)

Read (chain + sequential). Same pattern. Staged (SGMCCTL1.lf). Not updated.

### 12.4 TBLFLD (Day Table)

Read (SETLL/CHAIN by table entry 'SZDAYC' + day code). Active entries (non-blank
TBLVAL) queued when the day is blank. Available (MMSRC). Not updated.

### 12.5 STCMST (Teacher Master)

Read (chain by STCNUM). Single teacher validated; name fields read for the SST508
concatenation. Staged (in the SST930 folder). Not updated.

### 12.6 WRKDP / WRKDLC / WRKDPT / WRKMPY (Selection Work Files)

Write (per-member; created/zapped by CLP; overrides released by DLTOVR).
- WRKDP: NOT staged; rows keyed by company number (IDEPT position).
- WRKDLC: staged definition; key WSTORE; flag field ('Y' here).
- WRKDPT: staged definition; 6-part key; course number with zero level fields.
- WRKMPY: staged definition (student-movement layout); day character in SSWTYP,
  SSWNMB zeroed.
Multi-selection programs write their own rows into the same members.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COMPANY_MASTER ||--o{ COMPANY_SELECTION : "company is queued for the report"
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION : "school is queued for the report"
    COURSE_CONTROL ||--o{ COURSE_SELECTION : "course is queued for the report"
    DAY_TABLE ||--o{ DAY_SELECTION : "active day is queued for the report"
    TEACHER_MASTER ||--|| USER_SESSION : "single teacher scope for the report"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"

    COMPANY_MASTER {
        n company_number PK
        a company_name
    }
    SCHOOL_MASTER {
        n school_number PK
        a school_name
    }
    COURSE_CONTROL {
        a course_short_name PK
        n course_number
        a course_description
    }
    DAY_TABLE {
        a table_entry PK
        a day_code PK
        a day_value
        a day_description
    }
    TEACHER_MASTER {
        n teacher_number PK
        a first_name
        a middle_last_name
        a other_name
    }
    COMPANY_SELECTION {
        a scope_flag
        n queued_company
    }
    SCHOOL_SELECTION {
        a scope_flag
        n queued_school
    }
    COURSE_SELECTION {
        a scope_flag
        n queued_course
    }
    DAY_SELECTION {
        a day_character
        n zeroed_student_number
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        a member_name
        n teacher_number
    }
```

### 12.8 MENUCTL (System Control)

Chain 1 at start. Header title and footer. Not updated.

---

## 13. Data Flow

1. User input (screen) -> validation routines -> WRTDTA queueing.
2. ICPCMP -> CHKCMP (echo) and WRTDTA (single/all companies).
3. TBLSTR -> CHKSTR (echo) and WRTDTA (single/all schools).
4. SGMCCTL1 -> CHKCSE (echo) and WRTDTA (single/all courses).
5. TBLFLD -> CHKDAY (echo) and WRTDTA (single day / all active days).
6. STCMST -> teacher validation and name lookup (SST508); teacher number travels as a
   job parameter.
7. STC586 / SST632 / SST640 / SST846 -> the four work file members (multi rows).
8. Members + report month + teacher number + option -> STC518JQ (via SBMJOB).
9. MENU16 option 9322 -> job queue -> SBMJOB JOBQ; MSGJOBQ 'TCH_CLS' -> confirmation.

---

## 14. User Interface Analysis

Screen SCRN1 (Teachers' Active Class Report):

| Area | Content | Business Meaning |
|---|---|---|
| Header | STC595, Date (century-inclusive), Time, system title, footer | Standard system header |
| Company field | 3-digit number + name echo | Single company scope; blank = all |
| School field | 3-digit number + name echo | Single school scope; blank = all |
| Course field | 8-char code + description echo | Single course scope; blank = all |
| Day field | 1-char code + description echo | Single day scope; blank = all active days |
| Teacher # field | 5-digit number + name echo (N27) | Single teacher scope; hidden under multi-company; blank = all |
| Report Month field | 6-digit YYYYMM + "( YYYYMM )" | Mandatory period, not future |
| Records Retrieve From | 1 = Yamaha, 2 = Data Exchange, 3 = BOTH | Mandatory source choice |
| Report Run At Date/Time | dd/mm/yyyy, hh:mm:ss | Optional schedule; blank = now |
| Error line | 60-char red message | Validation feedback |
| Cmd01 | Return | Cancel; members cleaned up |
| Cmd02 | Multi Company | STC586 (hides teacher field when used) |
| Cmd03 | Multi School | SST632 |
| Cmd04 | Multi Course | SST640 |
| Cmd05 | Multi Day | SST846 |
| Cmd06 | Search Teacher# (N27) | STC501 subfile |
| Cmd07 | Accept | Validate, queue, submit batch job |

---

## 15. Reports

The report produced by this request (Teachers' Active Class Report, job TCH_CLS) is
generated by STC518JQ (predecessor STC596), which is not staged. Its layout, data
sources and printer destination (job queue of option 9322) are "Unable to determine
from source code." This module itself produces no output other than the confirmation
message.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | STC595CL | Unique work file member name | Not found |
| ADDMBR | STC595CL | Add member to the four work files | Not found |
| ZAPMBR | STC595CL | Delete members on cancel | Not found |
| MENU16 | STC595CL | Option 9322 -> job queue | Available (CTLSRC) |
| MSGJOBQ | STC595CL | Confirmation message | Available (CTLSRC) |
| STC518JQ | STC595CL (batch) | The report program (replaced STC596, Aug 2004) | Not found |
| STC586 | STC595 (Cmd02) | Multi-company selection | Not found |
| SST632 | STC595 (Cmd03) | Multi-school selection | Available |
| SST640 | STC595 (Cmd04) | Multi-course selection | Available |
| SST846 | STC595 (Cmd05) | Multi-day selection | Not found |
| STC501 | STC595 (Cmd06) | Common teacher search subfile | Available |
| SST508 | STC595 | Teacher name concatenation | Available (staged copy is a placeholder stub -- see section 23.3) |
| SGM525 | STC595 | Date validity test | Available |
| DAT507 | STC595 | Date format conversion | Available (CTLSRC) |
| DAT506 | STC595 | Year range check | Available (CTLSRC) |
| DAT505 | STC595 | Run-date century handling | Available (CTLSRC) |
| IDATE | STC595 | Calendar date test | Available (CTLSRC) |
| DATCHG | STC595 | SYS->YMD conversion | Available (CTLSRC) |
| DATGET | STC595 | System date | Available (CTLSRC) |
| DAT508 | STC595 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| File | Used By | Note |
|---|---|---|
| STC595FM | STC595 | The only display file; 1 record format (SCRN1) |

---

## 17. Error Handling

- Error messages live in a compile-time ERR table (14 positions, 60 chars); position 14
  unused. Messages are copied to the on-screen ERROR field (red highlight) and the
  screen re-displayed; no message file or escape handler.
- Member cleanup guaranteed on cancel (ZAPMBR x4); overrides released by DLTOVR *ALL on
  both end paths.
- Job submission errors handled by standard SBMJOB completion.

| ID | Message | Trigger |
|---|---|---|
| ERR,1 | School entered does not exist. | Unknown single school |
| ERR,2 | Teacher# does not exist. | Unknown single teacher |
| ERR,3 | Invalid Run at Date entered. | Run date blank (with time) or fails calendar validation |
| ERR,4 | Run at Date cannot be before Current Date. | Past run date |
| ERR,5 | Run at Time can only be 0 if the Run at Date is blank. | (defined; active path routes through ERR,3/ERR,6) |
| ERR,6 | Invalid Run at Time entered. | Time out of range / invalid / too early today |
| ERR,7 | Report month must not be blank ! | Zero month |
| ERR,8 | Report month must be in YYYYMM format. | Not a real month |
| ERR,9 | Report month must be <= system month. | Future month (check ACTIVE in this module) |
| ERR,10 | Company entered does not exist. | Unknown single company |
| ERR,11 | Please key in 1,2 or 3 only ! | Option blank or out of range |
| ERR,12 | Course code selected does not exist. | Unknown single course |
| ERR,13 | Day code does not exist. | Unknown single day |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in STC595CL -- no SGM580 or other auth call. Controlled by the calling menu and IBM i object authority |
| Access level | Not applicable (no MINLVL mechanism in this controller) |
| Per-user school authorisation | Only via SST632 on the multi-school path (SGM527 inside SST632); no per-user restriction for single-school entry |
| Data isolation | Per-user work file member in all four work files |
| Report data | Produced by STC518JQ; its own security "Unable to determine from source code" |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Teacher reporting menu] --> CLP[STC595CL]
    CLP --> MBR[MBRGET]
    CLP --> ADD[ADDMBR x4]
    CLP --> STC595[STC595]
    STC595 --> STC586[STC586 multi company]
    STC595 --> SST632[SST632 multi school]
    SST632 --> SGM527a[SGM527 school auth]
    STC595 --> SST640[SST640 multi course]
    STC595 --> SST846[SST846 multi day]
    STC595 --> STC501[STC501 teacher search]
    STC595 --> SST508[SST508 name concat]
    STC595 --> SGM525[SGM525]
    STC595 --> DAT507[DAT507]
    STC595 --> DAT506[DAT506]
    STC595 --> DAT505[DAT505]
    STC595 --> IDATE[IDATE]
    STC595 --> DATCHG[DATCHG]
    STC595 --> DATGET[DATGET]
    STC595 --> DAT508[DAT508]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB]
    SBM --> STC518JQ[STC518JQ job TCH_CLS]
    CLP --> MSJ[MSGJOBQ]
    CLP --> ZAP[ZAPMBR x4]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC595CL | MBRGET / ADDMBR x4 / ZAPMBR x4 | Member lifecycle |
| STC595CL | STC595 | Selection screen |
| STC595CL | MENU16 | Option 9322 job queue |
| STC595CL | SBMJOB -> STC518JQ | Batch report |
| STC595CL | MSGJOBQ | Confirmation |
| STC595 | STC586 / SST632 / SST640 / SST846 | Multi selections |
| STC595 | STC501 | Teacher search |
| STC595 | SST508 | Name concatenation |
| STC595 | SGM525, DAT505-508, IDATE, DATGET, DATCHG, DAT507 | Date validation/formatting |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC595CL[STC595CL] --> STC595[STC595]
    STC595 --> STC595FM[STC595FM]
    STC595 --> ICPCMP[ICPCMP]
    STC595 --> TBLSTR[TBLSTR]
    STC595 --> SGMCCTL1[SGMCCTL1]
    STC595 --> TBLFLD[TBLFLD]
    STC595 --> STCMST[STCMST]
    STC595 --> MENUCTL[MENUCTL]
    STC595 --> WRKDP[WRKDP]
    STC595 --> WRKDLC[WRKDLC]
    STC595 --> WRKDPT[WRKDPT]
    STC595 --> WRKMPY[WRKMPY]
    STC595CL --> WRKDP
    STC595CL --> WRKDLC
    STC595CL --> WRKDPT
    STC595CL --> WRKMPY
    STC595CL --> MENU16[MENU16]
    STC595CL --> MSGJOBQ[MSGJOBQ]
    STC595CL --> STC518JQ[STC518JQ]
    STC595 --> STC586[STC586]
    STC595 --> SST632[SST632]
    STC595 --> SST640[SST640]
    STC595 --> SST846[SST846]
    STC595 --> STC501[STC501]
    STC595 --> SST508[SST508]
```

---

## 21. Logical Architecture

- **Presentation:** one green-screen display file (STC595FM) driven by a single RPG
  program; multi-selection sub-screens and the teacher search come from separate
  programs.
- **Processing layer:** OPM CL controller + OPM RPG screen program; all business logic
  inline in the RPG (six validation subroutines + one queueing subroutine).
- **Data layer:** five reference files (read), four multi-member work files
  (per-session write), one system control file (read).
- **Batch layer:** STC518JQ consumes the four work file members, the teacher number and
  the option flag; job queue resolved at run time from option 9322.

---

## 22. Diagram Index

| Figure | Name | Section | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.7 | diagrams/fig4_erd.jpg |

All figures: to be rendered separately from the mermaid blocks in this document.

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: the largest screen program of the five modules (659 lines) with six scope
dimensions, four queueing branches, and indicator-driven field visibility (indicator 27
for the teacher area). Still a single screen loop with linear validation; no subfiles of
its own.

### 23.2 Notable Patterns

- Member-based work file isolation across FOUR files (MBRGET/ADDMBR/OVRDBF/ZAPMBR/
  DLTOVR) -- the widest spread in this module family.
- MENU16 + option number (9322) for the job queue; MSGJOBQ confirmation.
- "Blank = all" scope with write-if-absent queueing (chain, write on miss).
- Multi-selection handshake with 1-char flags, DSC titles, write-protect indicators,
  and explicit UNLCK on WRKDPT/WRKMPY after the course/day selectors.
- Indicator 27 couples multi-company selection to teacher-field visibility (N27).
- Flag convention: 'Y' for both single and all schools (differs from STC591/STC626
  which use 'A' for all).
- Day scope reuses the student-movement work file (WRKMPY) with a zeroed student number.

### 23.3 Missing Documentation

- STC518JQ (report) and STC596 (its predecessor) have no staged source.
- STC586 (multi company) and SST846 (multi day) have no staged source.
- ICPCMP (company master) and WRKDP (company work file) have no staged definitions.
- SST508's staged file is a 3-line placeholder stub ("Read live from IBM i"); the
  description used here comes from the _SUBPROGRAMS README entry.
- The menu path/option number leading to STC595CL is not confirmed from staged source.

### 23.4 Commented-out / removed code

- Header (30 Aug 2004, TeeCH): "Change program from STC596 to STC518" -- the batch
  report was re-pointed; the CLP contains no residual STC596 call.
- CLP line 51: `GOTO INTERACT` commented out (interactive-run path label absent).
- DSPF carries legacy R3/R8 change-stamp comment lines (91/07/10 TRACY) from earlier
  releases.
- 250309 (TAYLH): multi course and multi day added -- F-specs for TBLFLD, SGMCCTL1,
  WRKDPT, WRKMPY carry the 25039 change prefix.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| ICPCMP | Read (chain + sequential) | Not found |
| TBLSTR | Read (chain + sequential) | Available |
| SGMCCTL1 (over SGMCCT) | Read (chain + sequential) | Available |
| TBLFLD | Read (SETLL/CHAIN) | Available (MMSRC) |
| STCMST | Read (chain) | Available |
| WRKDP | Read/Write (per member) | Not found |
| WRKDLC | Read/Write (per member) | Available |
| WRKDPT | Read/Write (per member) | Available |
| WRKMPY | Read/Write (per member) | Available |
| MENUCTL | Read (chain 1) | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| MBRGET | Not found |
| ADDMBR | Not found |
| ZAPMBR | Not found |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| STC518JQ | Not found |
| STC586 | Not found |
| SST632 | Available |
| SST640 | Available |
| SST846 | Not found |
| STC501 | Available |
| SST508 | Available (staged copy is a placeholder stub) |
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
| STC595FM | Available |

### A.4 Printer Files

None used by this module (report printing is inside STC518JQ -- Not found).

### A.5 Summary

| Category | Total | Available | Not found |
|---|---|---|---|
| Database files | 10 | 8 | 2 (ICPCMP, WRKDP) |
| Programs | 20 | 14 | 6 (MBRGET, ADDMBR, ZAPMBR, STC518JQ, STC586, SST846) |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC595CL.CLP | 85 | 01_SOURCE_FILE\STC595_Teachers_Active_Class_Report\STC595CL.CLP |
| STC595.RPG | 659 | 01_SOURCE_FILE\STC595_Teachers_Active_Class_Report\STC595.RPG |
| STC595FM.DSPF | 145 | 01_SOURCE_FILE\STC595_Teachers_Active_Class_Report\STC595FM.DSPF |

Full text is in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| v2 (Business View) | December 2026 | Built per S301_S350_DOC_BUILD_INSTRUCTIONS.md batch standard |

---

## Appendix D: Program Call Matrix

### STC595CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| MBRGET | Unique member name | Not found |
| ADDMBR | Add members (x4) | Not found |
| STC595 | Selection screen | 01_SOURCE_FILE\STC595_Teachers_Active_Class_Report\ |
| MENU16 | Option 9322 job queue | CTLSRC |
| MSGJOBQ | Confirmation | CTLSRC |
| ZAPMBR | Delete members (x4) | Not found |
| (SBMJOB) STC518JQ | Batch report | Not found |

### STC595.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| STC586 | Multi company | Not found |
| SST632 | Multi school | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg |
| SST640 | Multi course | 01_SOURCE_FILE\_SUBPROGRAMS\SST640.rpg |
| SST846 | Multi day | Not found |
| STC501 | Teacher search | 01_SOURCE_FILE\_SUBPROGRAMS\STC501.rpg |
| SST508 | Name concatenation | 01_SOURCE_FILE\_SUBPROGRAMS\SST508.rpg (placeholder stub) |
| SGM525 | Date validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507 |
| DAT506 | Year range | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DAT505 | Century handling | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Calendar test | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DATCHG | Format conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg |
| DATGET | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DAT508 | Screen date w/ century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |

---

*End of STC595 Complete Functional Specification (Business View v2.0)*
*Traced to local source: STC595.RPG, STC595CL.CLP, STC595FM.DSPF (staged folder STC595_Teachers_Active_Class_Report)*
*Document standard: Business View v2 | December 2026*
