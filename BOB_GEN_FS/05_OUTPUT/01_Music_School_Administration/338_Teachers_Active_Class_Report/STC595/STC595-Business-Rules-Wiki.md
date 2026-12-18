# Teachers' Active Class Report
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Teachers' Active Class Report module (STC595) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**Module type:** Report selection and batch submission. This module has ONE screen (the
selection screen). The user selects the scope (company, school, course, day of week,
teacher, source system, report month) and an optional scheduled run time, then accepts.
The controller submits the actual report program (STC518JQ) to a background job queue.
The report layout itself is produced by STC518JQ and is not part of this module's staged
source.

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

The Teachers' Active Class Report module lets an authorised user request a printed report
of teachers' active classes. The module is a selection screen with SIX scope dimensions
plus a source-system option:

- **Company** -- a single company number, or blank (all companies), or a
  multi-selection opened with Cmd02.
- **School** -- a single school number, or blank (all schools), or a multi-selection
  opened with Cmd03.
- **Course** -- a single 8-character course code, or blank (all courses), or a
  multi-selection opened with Cmd04.
- **Day** -- a single day code (letter), or blank (all active days), or a
  multi-selection opened with Cmd05.
- **Teacher** -- a single teacher number (entered or found via Cmd06 search), or blank
  (all teachers). The Teacher field is only available when NOT using multi-company.
- **Records Retrieve From (option)** -- mandatory choice: 1 = Yamaha records only,
  2 = Data Exchange records only, 3 = BOTH.
- **Report month** -- mandatory, YYYYMM, must not be later than the current month.
- **Run at date / Run at time** -- optional; if entered the report is scheduled,
  otherwise submitted immediately.

When the user accepts (Cmd07), the selections are written to four per-user work files
(company, school, course, day) and the report job (STC518JQ, job name TCH_CLS) is
submitted to a background job queue resolved from system option 9322. The user is not
blocked waiting for the report.

| Property | Value |
|---|---|
| Module Name | Teachers' Active Class Report |
| Primary Program | STC595 |
| Controller | STC595CL |
| Screen File | STC595FM (1 record format: SCRN1) |
| Batch report program | STC518JQ (Not found in staged source; replaced STC596 in Aug 2004) |
| Work files | WRKDP (company), WRKDLC (school), WRKDPT (course), WRKMPY (day) -- multi-member |
| Reference files | ICPCMP (company master), TBLSTR (school master), SGMCCTL1 (course control), TBLFLD (day table), STCMST (teacher master), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher |
| Original write date | 30 Oct 2002 (Janice Tay); option/change to STC518 30 Aug 2004 (TeeCH); multi course/day 25 Mar 2009 (TAYLH) |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu
(menu "Teachers' Active Class Report"). The exact menu option number is not confirmed
from the staged source.

Important: STC595CL performs NO School User authentication call (no SGM580, no GETUSR).
Entry is therefore controlled by the calling menu structure and by IBM i object authority
on STC595CL, not by a registered School User account or access level. See Section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher reporting menu area |
| 3 | Select the Teachers' Active Class Report option |
| 4 | The controller creates an isolated set of four work file members and opens the selection screen |
| 5 | The user enters selections and presses Cmd07; the report job is submitted in the background |

---

## 3. User Stories

Short list -- full stories with acceptance criteria are in `STC595-User-Stories.md`.

| ID | Story |
|---|---|
| US-001 | Open the Teachers' Active Class Report selection screen |
| US-002 | Choose the report scope across company, school, course, day and teacher |
| US-003 | Find a teacher by name/number using the teacher search |
| US-004 | Set the report month, the records source option, and an optional schedule |
| US-005 | Submit the active class report as a background batch job |
| US-006 | Cancel the request without leaving partial selections behind |

---

## 4. Business Rules

### BR-001: No School User authentication gate in the controller

**Rule:** STC595CL does not call any authentication program (no SGM580, no GETUSR). The
controller goes straight to work-file setup and calls STC595.

**Business Impact:**
- Any IBM i user who can reach the menu option and has execute authority on STC595CL can
  request the report. There is no MINLVL-style gate (unlike sibling modules STC597 and
  STC651, which call SGM580).

Source: STC595CL.CLP lines 11-85 (no auth call anywhere in the PGM).

---

### BR-002: Selections are written to four isolated multi-member work files

**Rule:** Before the screen opens, the controller generates a unique member name
(MBRGET), adds a member with that name to the company work file (WRKDP), the school work
file (WRKDLC), the course work file (WRKDPT) and the day work file (WRKMPY), and
overrides all four files to that member. All of the user's selections are written only to
those members.

**Detail:** This gives each concurrent user an isolated selection set. The same member
name is passed to the batch report job so the report reads exactly the selections this
user made. At the end the controller releases all overrides (DLTOVR FILE(*ALL)).

Source: STC595CL.CLP lines 34-42 and 85.

---

### BR-003: Company scope -- single, multi or all

**Rule:**
- Single company: the company number must exist in the company master (ICPCMP); the
  company name is echoed. If not found, "Company entered does not exist." is shown.
- Multi company: Cmd02 opens the company multi-selection program STC586. If selections
  are made, the company field is blanked, write-protected and shows "Multi-selected";
  otherwise it reverts to "(Blank = all)".
- All companies: leave blank -- on accept, every company in the company master is
  queued.

**Business Impact:**
- STC586 is NOT in the staged source; its selection rules are "Unable to determine from
  source code."

Source: STC595.RPG CHKCMP lines 521-536; multi-company block lines 83-101 (CALL STC586);
WRTDTA company section lines 376-400.

---

### BR-004: School scope -- single, multi or all

**Rule:**
- Single school: the school number must exist in the school master (TBLSTR); the school
  name is echoed. If not found, "School entered does not exist." is shown.
- Multi school: Cmd03 opens the school multi-selection program SST632. Selections
  blank/write-protect the field and show "Multi-selected"; none -> "(Blank = all)".
- All schools: leave blank -- on accept, every school in the school master is queued
  with the selection flag 'Y'.

Source: STC595.RPG CHKSTR lines 502-517; multi-school block lines 105-120 (CALL SST632);
WRTDTA school section lines 402-426.

---

### BR-005: Course scope -- single, multi or all

**Rule:**
- Single course: the 8-character course code must exist in the course control table
  (SGMCCTL1); the description is echoed. If not found, "Course code selected does not
  exist." is shown.
- Multi course: Cmd04 opens the course multi-selection program SST640. Selections
  write-protect the field and show "Multi-selected"; none -> "(Blank = all)". The course
  work file is explicitly unlocked after the call.
- All courses: leave blank -- on accept, every course in the course control table is
  queued.

Source: STC595.RPG CHKCSE lines 540-556; multi-course block lines 122-136 (CALL SST640,
UNLCK WRKDPT); WRTDTA course section lines 429-463.

---

### BR-006: Day scope -- single day code, multi or all active days

**Rule:**
- Single day: the 1-character day code must exist in the day table (TBLFLD, table entry
  'SZDAYC'); the day description is echoed. If not found, "Day code does not exist." is
  shown.
- Multi day: Cmd05 opens the day multi-selection program SST846. Selections
  write-protect the field and show "Multi-selected"; none -> "(Blank = all)". The day
  work file is explicitly unlocked after the call.
- All days: leave blank -- on accept, every ACTIVE day entry in the day table (entries
  with a non-blank value) is queued.

**Business Impact:**
- SST846 is NOT in the staged source; its selection rules are "Unable to determine from
  source code."

Source: STC595.RPG CHKDAY lines 560-579; multi-day block lines 138-151 (CALL SST846,
UNLCK WRKMPY); WRTDTA day section lines 466-497.

---

### BR-007: Teacher scope -- single teacher or all, with search

**Rule:**
- The Teacher # field is only shown (and only validated) when multi-company is NOT
  active.
- A single teacher number must exist in the teacher master (STCMST); the teacher name is
  echoed (concatenated from the three name fields by the shared name utility SST508). If
  not found, "Teacher# does not exist." is shown.
- Cmd06 (Search Teacher#) opens the common teacher search subfile STC501 (search by
  name/number/telephone/pager); the found teacher number is placed in the field and its
  name echoed.
- All teachers: leave the field blank (shown as "(Blank = all)").
- The selected teacher number (zero when blank) is passed to the batch report job.

Source: STC595.RPG teacher block lines 159-184 (*INKF -> CALL STC501; CHAIN STCMST;
EXSR TCHNAM; MTCNUM = WTCNUM); TCHNAM lines 583-593 (CALL SST508); STC595FM.DSPF lines
82-84, 124-129 (N27 display control); CLP PARM &MTCHN -> &MTCHNC.

---

### BR-008: Multi-company disables the teacher selection

**Rule:** When multi-company is active (Cmd02 with selections made), the Teacher # field
and the Search Teacher# key are hidden, the teacher name is blanked, and the teacher
number passed to the report is zero (all teachers). The multi-company flag is not passed
further; the company work file carries the selected company list instead.

**Business Impact:**
- A report can be scoped per-teacher only for a single company.

Source: STC595.RPG lines 87-93 (MCMP = 'Y' -> SETON 27 hides teacher field; WTCNAM
blanked); indicator 27 drives both DSPF fields (N27) and the N27 validation block.

---

### BR-009: Report month is mandatory, valid, in range and not in the future

**Rule:** On accept the report month (YYYYMM) must be:
- not blank ("Report month must not be blank !");
- a real year-month ("Report month must be in YYYYMM format.");
- inside the permitted year range maintained by the shared date range utility (DAT506);
- less than or equal to the current system month ("Report month must be <= system
  month.") -- this check IS active in this module (unlike STC626).

Source: STC595.RPG lines 186-229 (ERR,7 / ERR,8 / DAT506 / WREPYM > WSYSYM -> ERR,9).

---

### BR-010: The records-source option is mandatory and limited to 1, 2 or 3

**Rule:** The "Records Retrieve From" option must be 1, 2 or 3:
- 1 = records from Yamaha only,
- 2 = records from Data Exchange only,
- 3 = BOTH.
A blank or any other value is rejected with "Please key in 1,2 or 3 only !". The chosen
value is passed to the batch report job.

Source: STC595.RPG lines 235-247 (OPTION = 0 or not in 1..3 -> ERR,11; OPTIOC passed
at lines 363-364); STC595FM.DSPF lines 99-105 (label and hint); CLP PARM &OPTION.

---

### BR-011: Scheduled run date and time must be complete and not in the past

**Rule:** The run-at date and run-at time are either both blank (run now) or both
entered, with these constraints:
- If the date is blank but the time is entered, the date is rejected ("Invalid Run at
  Date entered.").
- The date must be a valid calendar date and fall in a permitted year range.
- The date may not be before today ("Run at Date cannot be before Current Date.").
- The time must be between 000000 and 235959 with valid minutes and seconds ("Invalid
  Run at Time entered."); if the run date is today, the time must be later than the
  current system time.

**Business Impact:**
- With both fields blank the job is submitted immediately; with the date set the job is
  scheduled on that date and time (SCDDATE/SCDTIME).

Source: STC595.RPG lines 249-357 (full validation sequence, ERR,3/4/5/6); STC595CL.CLP
lines 65-70 (SCDDATE/SCDTIME on the scheduled path).

---

### BR-012: Queueing writes to four work files with specific keys

**Rule:** On accept (WRTDTA), selections are queued as follows:
- **Company -> WRKDP:** single company written under its company number (IDEPT); blank
  -> one row per company in the company master. Flag 'Y' set on the row/flag field.
- **School -> WRKDLC:** single school written under its school number (WSTORE); blank
  -> one row per school in the school master. Flag 'Y' for both single and all (unlike
  the sibling modules that use 'A' for all).
- **Course -> WRKDPT:** single course written under its internal course number (ASNUM)
  with all level fields zero; blank -> one row per course in the course control table.
  Flag 'Y'.
- **Day -> WRKMPY:** single day written with the day character in the type field (SSWTYP)
  and student number zero; blank -> one row per active day table entry. The day queue
  reuses the layout of a student-movement work file with a zero student number.
- Rows are written only if not already present (chain-then-write pattern); the
  multi-selection programs write their own rows directly into the members.

Source: STC595.RPG WRTDTA lines 374-498.

---

### BR-013: The report runs as a background batch job produced by STC518JQ

**Rule:** On accept, the controller resolves the target job queue from system option
9322 (via the shared option utility MENU16), then submits the report program STC518JQ as
a background job named TCH_CLS, passing (in order) the report month, the teacher number,
the work-file member name, and the records-source option. A confirmation message is shown
via the job-queue message utility (MSGJOBQ, key 'TCH_CLS'). The user's session returns
immediately; the report is never produced inside the user's job.

**Detail:** The report program was CHANGED from STC596 to STC518 on 30 Aug 2004 (program
header note "Change program from STC596 to STC518"). The batch program therefore carries
a different ID prefix (STC518) than the selection module (STC595) -- an intentional
change, not a source error, but a documentation trap.

Source: STC595CL.CLP lines 55-77 (MENU16 9322; SBMJOB CALL PGM(STC518JQ) PARM(&REPYMC
&MTCHNC &MBR1 &OPTION) JOB(TCH_CLS); MSGJOBQ 'TCH_CLS'); STC595.RPG header lines 7-12.

---

### BR-014: Cancelling removes all four temporary selection members

**Rule:** If the user presses Cmd01 (Return), the program sets the cancel code and the
controller deletes the temporary members from all four work files (ZAPMBR) before
ending, then releases all overrides. No partial selection data is left behind.

Source: STC595.RPG lines 77-80 (CF01 -> CANCOD 'CANCEL'); STC595CL.CLP lines 47-49,
80-84 (ZAPMBR x4, DLTOVR *ALL).

---

## 5. Process Flow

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

Narrative:

1. The menu option runs STC595CL. No authentication check is performed.
2. The controller creates one unique member name and adds it to the four work files
   (WRKDP, WRKDLC, WRKDPT, WRKMPY), then overrides all four to that member.
3. STC595 displays SCRN1 with company, school, course, day, teacher, report month,
   records-source option, and optional run at date/time fields.
4. Cmd02/Cmd03/Cmd04/Cmd05 open the respective multi-selection programs; Cmd06 opens the
   teacher search (only when not multi-company); Cmd01 cancels; Cmd07 accepts.
5. On every screen return the entered values are re-validated: company, school, course,
   day, teacher (when visible), report month, records option, run date/time.
6. On accept the selections are written to the work file members, then the controller
   resolves the job queue (option 9322 via MENU16) and submits STC518JQ as job TCH_CLS
   -- scheduled if a run date was entered, immediate otherwise -- and shows the
   confirmation message.

---

## 6. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | Company (Cmd07, entered, not multi) | Exists in company master | "Company entered does not exist." |
| V-002 | School (Cmd07, entered, not multi) | Exists in school master | "School entered does not exist." |
| V-003 | Course (Cmd07, entered, not multi) | Exists in course control table | "Course code selected does not exist." |
| V-004 | Day (Cmd07, entered, not multi) | Exists in day table | "Day code does not exist." |
| V-005 | Teacher (Cmd07, entered, not multi-company) | Exists in teacher master | "Teacher# does not exist." |
| V-006 | Report month (Cmd07) | Not blank | "Report month must not be blank !" |
| V-007 | Report month (Cmd07) | Converts to a real calendar month | "Report month must be in YYYYMM format." |
| V-008 | Report month (Cmd07) | Year inside permitted range (date range utility) | Message returned by the date range utility |
| V-009 | Report month (Cmd07) | Less than or equal to current system month | "Report month must be <= system month." |
| V-010 | Records option (Cmd07) | Must be 1, 2 or 3 | "Please key in 1,2 or 3 only !" |
| V-011 | Run at date (Cmd07) | Present if time entered; valid calendar date; permitted year range | "Invalid Run at Date entered." / utility message |
| V-012 | Run at date (Cmd07) | Not before the current date | "Run at Date cannot be before Current Date." |
| V-013 | Run at time (Cmd07, when entered) | 000000-235959 with valid minutes/seconds; if today, later than now | "Invalid Run at Time entered." |

---

## 7. Data Entities

Business names are used below; the physical file name is shown in parentheses.

### Company Master (ICPCMP)

**Purpose:** Reference list of companies. Read-only. A single entered company is
validated; when blank, every company is queued.

| Business Field | Description | Rule in this module |
|---|---|---|
| Company Number | 3-digit company identifier | Validated when entered; all values queued when blank |
| Company Name | Company name | Displayed next to the entered number |

### School Master (TBLSTR)

**Purpose:** Reference list of all schools/stores. Read-only. Same pattern as company.

| Business Field | Description | Rule in this module |
|---|---|---|
| School Number | 3-digit unique school identifier | Validated when entered; all values queued when blank |
| School Name | Full school name | Displayed next to the entered number |

### Course Control (SGMCCTL1)

**Purpose:** Reference list of course codes keyed by 8-character short name. Read-only.

| Business Field | Description | Rule in this module |
|---|---|---|
| Course Short Name | 8-character course code (key) | Validated when entered; all values queued when blank |
| Course Number | Internal numeric course identifier | Queued to the course work file |
| Course Description | Description text | Displayed next to the entered code |

### Day Table (TBLFLD)

**Purpose:** Lookup table of day codes (table entry name 'SZDAYC', one row per day
letter with its value and description). Read-only.

| Business Field | Description | Rule in this module |
|---|---|---|
| Day Code | 1-character key (with table prefix) | Validated when entered |
| Day Value | 1-character value used for queueing | Active entries (non-blank value) queued when day is blank |
| Day Description | Description text | Displayed next to the entered code |

### Teacher Master (STCMST)

**Purpose:** Reference list of teachers. Read-only. A single entered teacher is
validated; the name is echoed via the name-concatenation utility.

| Business Field | Description | Rule in this module |
|---|---|---|
| Teacher Number | 5-digit unique identifier | Validated when entered; passed to the report job |
| Name fields (first/last/other) | Three 12-16 char name fields | Concatenated (SST508) and displayed |

### Company Selection Work File (WRKDP)

**Purpose:** Per-user temporary store of selected companies. One member per session.
The file definition is NOT staged; the layout is inferred from the queueing code
(company number in the IDEPT position).

### School Selection Work File (WRKDLC)

**Purpose:** Per-user temporary store of selected schools. One member per session.
Keyed by the queued school (WSTORE); flag field carries 'Y'.

### Course Selection Work File (WRKDPT)

**Purpose:** Per-user temporary store of selected courses. One member per session.
Keyed by course number plus zeroed level fields plus user number; this module writes the
course number with level fields zero.

### Day Selection Work File (WRKMPY)

**Purpose:** Per-user temporary store of selected days. One member per session. The
staged definition (WRKMPY.pf) is a student-movement work file layout; this module writes
the day character in the student-type field with the student number zeroed.

### System Control (MENUCTL)

**Purpose:** Screen header data. Read once at program start; never updated.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | STC595CL | Generate unique work file member name | Not found |
| ADDMBR | STC595CL | Add the member to WRKDP, WRKDLC, WRKDPT, WRKMPY | Not found |
| ZAPMBR | STC595CL | Delete the members on cancel | Not found |
| MENU16 | STC595CL | Read system option 9322 to resolve the report job queue | Available (CTLSRC) |
| MSGJOBQ | STC595CL | Show "job submitted" confirmation message | Available (CTLSRC) |
| STC518JQ | STC595CL (batch) | The actual active class report (job TCH_CLS); replaced STC596 in Aug 2004 | Not found |
| STC586 | STC595 (Cmd02) | Multi-company selection | Not found |
| SST632 | STC595 (Cmd03) | Multi-school selection | Available |
| SST640 | STC595 (Cmd04) | Multi-course selection | Available |
| SST846 | STC595 (Cmd05) | Multi-day selection | Not found |
| STC501 | STC595 (Cmd06) | Common teacher search subfile | Available |
| SST508 | STC595 | Concatenate teacher name into 40-char string | Available (staged copy is a placeholder stub -- see section 11) |
| SGM525 | STC595 | Date validity test (report month) | Available |
| DAT507 | STC595 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DAT506 | STC595 | Permitted year-range check (report month, run date) | Available (CTLSRC) |
| DAT505 | STC595 | Date conversion for run-date century handling | Available (CTLSRC) |
| IDATE | STC595 | Calendar date validity test (run date) | Available (CTLSRC) |
| DATCHG | STC595 | Date format conversion (SYS to YMD, with century) | Available (CTLSRC) |
| DATGET | STC595 | Retrieve system date | Available (CTLSRC) |
| DAT508 | STC595 | Retrieve screen system date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| ICPCMP | Read (chain + sequential) | Company validation and all-company queue |
| TBLSTR | Read (chain + sequential) | School validation and all-school queue |
| SGMCCTL1 | Read (chain + sequential) | Course validation and all-course queue |
| TBLFLD | Read (chain/SETLL by table entry) | Day validation and active-day queue |
| STCMST | Read (chain) | Teacher validation and name lookup |
| WRKDP | Read/Write (per-member) | Company selection work file (definition not staged) |
| WRKDLC | Read/Write (per-member) | School selection work file |
| WRKDPT | Read/Write (per-member) | Course selection work file |
| WRKMPY | Read/Write (per-member) | Day selection work file (student-movement layout reused) |
| MENUCTL | Read (chain 1) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in STC595CL -- no SGM580 or other auth call. Controlled by the calling menu and IBM i object authority |
| Access level | Not applicable (no MINLVL mechanism in this controller) |
| Data isolation | Per-user work file member (MBRGET name) in all four work files |
| Cleanup | Work file members deleted (ZAPMBR x4) on cancel; overrides released by DLTOVR *ALL at the end |
| Sensitive data | The report itself (teacher/class activity) is produced by STC518JQ; its own security is "Unable to determine from source code" |

---

## 10. Error Messages

All messages are stored in a compile-time error array (14 positions, 60 characters
each). Position 14 is unused.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "School entered does not exist." | A single school number not in the school master |
| ERR,2 | "Teacher# does not exist." | A single teacher number not in the teacher master |
| ERR,3 | "Invalid Run at Date entered." | Run at date blank while time entered, or run date fails calendar validation |
| ERR,4 | "Run at Date cannot be before Current Date." | Run at date earlier than today |
| ERR,5 | "Run at Time can only be 0 if the Run at Date is blank." | (defined; the active date/time path routes through ERR,3/ERR,6) |
| ERR,6 | "Invalid Run at Time entered." | Run at time out of range, invalid minutes/seconds, or earlier than now when the date is today |
| ERR,7 | "Report month must not be blank !" | Report month zero on accept |
| ERR,8 | "Report month must be in YYYYMM format." | Report month does not convert to a valid calendar month |
| ERR,9 | "Report month must be <= system month." | Report month later than the current month |
| ERR,10 | "Company entered does not exist." | A single company number not in the company master |
| ERR,11 | "Please key in 1,2 or 3 only !" | Records option blank or not 1/2/3 |
| ERR,12 | "Course code selected does not exist." | A single course code not in the course control table |
| ERR,13 | "Day code does not exist." | A single day code not in the day table |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authentication gate | STC595CL performs no School User check. Anyone with menu access and execute authority on the CLP can submit reports, including future-dated scheduled runs. | BR-001 |
| Report program not in staging | STC518JQ is not staged (nor its predecessor STC596). Its report layout, data sources, and how it interprets the four work files and the option flag are "Unable to determine from source code." | BR-013 |
| Three multi-selection programs not in staging | STC586 (company) and SST846 (day) are not staged; their selection rules are "Unable to determine from source code." | BR-003, BR-006 |
| Company work file definition not staged | WRKDP is not staged; its layout is inferred from the queueing code. | BR-012 |
| Name utility is a stub in staging | SST508's staged file is a 3-line placeholder ("Read live from IBM i"), although the README lists it SAVED. The description (concatenates the three name fields) comes from the README, not the local text. | BR-007 |
| Day queue reuses a student-movement file layout | WRKMPY is a student-movement work file; day rows are written with the day character in the student-type field and student number zero. Any other consumer of WRKMPY must not misread these rows (per-member isolation mitigates this). | BR-012 |
| Multi-company silently widens the teacher scope | Selecting multi-company hides the teacher field and forces "all teachers"; a user may not realise the report then covers every teacher. | BR-008 |
| Blank = full-table queue | Choosing to leave company, school, course or day blank queues the ENTIRE table(s) into the work file member at accept time. | BR-003..BR-006 |
| Member management utilities not in staging | MBRGET, ADDMBR, ZAPMBR were not found in the staged source. If the target environment lacks them, this module cannot run. | BR-002, BR-014 |
| Dated program swap | The batch report program changed from STC596 to STC518 (30 Aug 2004). Migration/maintenance work that follows the "STC59x -> STC59xJQ" naming pattern will find the wrong program. | BR-013 |

---

## 12. Considerations for Modernisation

1. **Add an authentication gate.** Bring this module in line with STC597/STC651 by
   adding an SGM580 (or equivalent) check with a defined minimum level in the controller.
2. **Replace member-based work files.** The MBRGET/ADDMBR/ZAPMBR + multi-member work
   file pattern (x4 files) is fragile; pass selections as parameters or use a
   per-session table with automatic cleanup.
3. **Stop reusing unrelated work file layouts.** The day scope uses a student-movement
   file with a zeroed student number; a purpose-built selection table would remove the
   ambiguity.
4. **Make the company/teacher interaction explicit.** When multi-company is selected,
   either show an explicit "All teachers" confirmation or allow a teacher filter.
5. **Replace "blank = all" table replication** with a scope flag plus an explicit list.
6. **Make the job queue centrally managed** (option 9322) and surface the report result
   to the user.
7. **Standardize the multi-selection programs** (STC586/SST632/SST640/SST846 across
   modules) into one documented selection framework.
8. **Use native date handling** instead of the shared date utilities.

---

*End of STC595 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local source: STC595.RPG, STC595CL.CLP, STC595FM.DSPF*
*Document standard: Business View v2 | December 2026*
