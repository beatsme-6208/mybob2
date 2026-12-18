# Teaching Hrs Summary by Crse/Sch
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teaching Hrs
Summary by Crse/Sch module (STC591) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**Module type:** Report selection and batch submission. This module has ONE screen (the
selection screen). The user selects the scope (school, course code), the report month, and an
optional scheduled run time, then accepts. The controller submits the actual report program
(STC594JQ) to a background job queue. The report layout itself is produced by STC594JQ and is
not part of this module's staged source.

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

The Teaching Hrs Summary by Crse/Sch module lets an authorised user request a printed summary
of teaching hours broken down by course code and school. The module is a selection screen:

- **School** -- a single school number, or blank (meaning all schools), or a multi-selection
  opened with Cmd02.
- **Course code** -- a single 8-character course code (course control short name), or blank
  (meaning all courses), or a multi-selection opened with Cmd04.
- **Report month** -- mandatory, in YYYYMM format, must not be later than the current month.
- **Run at date / Run at time** -- optional; if both are entered the report is scheduled on
  that date and time; if both are blank the report is submitted immediately.

When the user accepts (Cmd07), the selected schools and course codes are written to
per-user work files and the report job (STC594JQ, job name TCH_HRS) is submitted to a
background job queue resolved from a system option value. The user is not blocked waiting for
the report.

| Property | Value |
|---|---|
| Module Name | Teaching Hrs Summary by Crse/Sch |
| Primary Program | STC591 |
| Controller | STC591CL |
| Screen File | STC591FM (1 record format: SCRN1) |
| Batch report program | STC594JQ (Not found in staged source) |
| Work files | WRKDLC (school selection), WRKDPT (course selection) -- multi-member |
| Reference files | TBLSTR (school master), SGMCCTL1 (course control), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher |
| Original write date | 28 Oct 2002 (Janice Tay); Licensee store change 14 Apr 2014 (TAYLH) |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu (menu
"Teaching Hrs Summary by Crse/Sch"). The exact menu option number is not confirmed from the
staged source.

Important: STC591CL performs NO School User authentication call (no SGM580, no GETUSR). Entry
is therefore controlled by the calling menu structure and by IBM i object authority on
STC591CL, not by a registered School User account or access level. See Section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher reporting menu area |
| 3 | Select the Teaching Hrs Summary by Crse/Sch option |
| 4 | The controller creates an isolated set of work file members and opens the selection screen |
| 5 | The user enters selections and presses Cmd07; the report job is submitted in the background |

---

## 3. User Stories

Short list -- full stories with acceptance criteria are in `STC591-User-Stories.md`.

| ID | Story |
|---|---|
| US-001 | Open the Teaching Hrs Summary by Crse/Sch selection screen |
| US-002 | Choose the report scope: single or multiple schools and course codes, or all |
| US-003 | Set the report month and an optional scheduled run date and time |
| US-004 | Submit the teaching hours summary report as a background batch job |
| US-005 | Cancel the request without leaving partial selections behind |

---

## 4. Business Rules

### BR-001: No School User authentication gate in the controller

**Rule:** STC591CL does not call any authentication program (no SGM580, no GETUSR). The
controller goes straight to work-file setup and calls STC591.

**Detail:** The CL retrieves a unique member name, adds members to the two work files,
overrides the work files to those members, then calls STC591 with all parameters blank.
Access is therefore controlled by the calling menu and by IBM i object authority on the CLP,
not by a School User register check or access level.

**Business Impact:**
- Any IBM i user who can reach the menu option and has execute authority on STC591CL can
  request the report. There is no MINLVL-style gate as used by STC597/STC651.

Source: STC591CL.CLP lines 7-46 (no auth call anywhere in the PGM).

---

### BR-002: Selections are written to an isolated multi-member work file

**Rule:** Before the screen opens, the controller generates a unique member name (MBRGET),
adds a member with that name to the school work file (WRKDLC) and the course work file
(WRKDPT), and overrides both files to point at that member. All of the user's selections are
written only to that member.

**Detail:** This gives each concurrent user an isolated selection set. The same member name
is passed to the batch report job so the report reads exactly the selections this user made.

Source: STC591CL.CLP lines 29-33 (MBRGET, ADDMBR x2, OVRDBF x2); STC591.RPG WRTDTA subroutine (lines 263-329).

---

### BR-003: Report month is mandatory

**Rule:** The report month (YYYYMM) cannot be blank when the selections are accepted.

**Business Impact:**
- Fail: error "Report month must not be blank !" is shown and the user must enter a month.

Source: STC591.RPG lines 88-92 (WREPYM = 0 -> ERR,7).

---

### BR-004: Report month must be a valid YYYYMM value

**Rule:** The report month is converted to a calendar date (year, month, day 01) and tested
as a valid date. A value that is not a real year-month is rejected.

**Business Impact:**
- Fail: error "Report month must be in YYYYMM format." is shown.

Source: STC591.RPG lines 93-115 (build date from WREPYM, DAT507 conversion, SGM525 validity test -> ERR,8).

---

### BR-005: Report month must be inside the permitted year range

**Rule:** The report month must fall within the year range maintained by the shared date
range utility (DAT506). If the year is out of range, the error message returned by that
utility is displayed.

**Business Impact:**
- Fail: the message supplied by the date range utility is shown and the month must be corrected.

Source: STC591.RPG lines 116-125 (CALL DAT506; error flag -> message from utility to ERROR field).

---

### BR-006: Report month cannot be later than the current month

**Rule:** The report month must be less than or equal to the current system year-month. A
future month is rejected.

**Business Impact:**
- Fail: error "Report month must be <= system month." is shown.

Source: STC591.RPG lines 126-131 (WREPYM > WSYSYM -> ERR,9).

---

### BR-007: A single school number must exist in the school master

**Rule:** If a specific school number is entered (and multi-school selection was not used),
the school must exist in the school master table. If found, the school name is displayed
beside the number.

**Business Impact:**
- Pass: school name shown on the screen.
- Fail: error "School selected does not exist." is shown and the number must be corrected.

Source: STC591.RPG CHKSTR subroutine, lines 333-347 (CHAIN TBLSTR; ERR,1; WTRNAM = STRNAM).

---

### BR-008: A single course code must exist in the course control table

**Rule:** If a specific course code is entered (and multi-course selection was not used),
the code must exist in the course control table. If found, the course description is
displayed beside the code.

**Business Impact:**
- Pass: course description shown on the screen.
- Fail: error "Course Code selected does not exist." is shown and the code must be corrected.

Source: STC591.RPG CHKCRS subroutine, lines 351-365 (CHAIN SGMCCTL1; ERR,2; WGCDSC = SGCDSC).

---

### BR-009: Blank school means all schools are queued for the report

**Rule:** If no school number is entered and multi-school was not used, the system queues
EVERY school in the school master for the report. The school selection flag in the work file
is set to 'A' (all).

**Business Impact:**
- On accept, the full school master is read sequentially and each school is written to the
  school work file member. This is an intentional "all schools" scope, not an error.

Source: STC591.RPG WRTDTA, lines 276-288 (WTRNUM = 0 -> MTRNUM = 'A', SETLL *LOVAL TBLSTR, read-all loop, WRITER WRKDLC).

---

### BR-010: Blank course code means all course codes are queued for the report

**Rule:** If no course code is entered and multi-course was not used, the system queues
EVERY course code in the course control table for the report. The course selection flag in
the work file is set to 'Y'.

**Business Impact:**
- On accept, the full course control table is read sequentially and each course is written
  to the course work file member.

Source: STC591.RPG WRTDTA, lines 310-326 (WGCSNM blank -> MCRSCD = 'Y', SETLL *LOVAL SGMCCTL1, read-all loop, WRITER WRKDPT).

---

### BR-011: Cmd02 opens the multi-school selection (Licensee school capable)

**Rule:** Cmd02 (Multi School) launches the multi-school selection program SFC766. If one or
more schools are selected there, the school number field is blanked, write-protected, and
shows "Multi-selected". The selected schools are recorded in the school work file by SFC766.
If nothing is selected, the field reverts to "(Blank = all)" and the flag is 'N'.

**Detail:** A screen note reads "Note: For Licensee School selected- by Cmd 02 = Multi
School". The April 2014 change (14044C) replaced the previous school selection program
SST632 with SFC766, which supports Licensee stores.

**Business Impact:**
- A single school and a multi-selection are mutually exclusive on one run: choosing multi
  clears the single school number.

Source: STC591.RPG lines 56-71 (CF02 -> CALL SFC766; indicator 22 write-protect; DSC,1/DSC,2 titles); STC591.RPG header 140414/14044C notes; STC591FM.DSPF lines 99-100.

---

### BR-012: Cmd04 opens the multi-course-code selection

**Rule:** Cmd04 (Multi Course) launches the course code multi-selection program SST640
(course code multi-selection by base). If one or more course codes are selected, the course
field is write-protected and shows "Multi-selected"; otherwise it reverts to "(Blank = all)"
and the flag is 'N'. After leaving the selection, the course work file is explicitly unlocked
by STC591.

Source: STC591.RPG lines 73-86 (CF04 -> CALL SST640; indicator 24; UNLCK WRKDPT); README _SUBPROGRAMS SST640 entry (writes selected course codes to WRKDPT).

---

### BR-013: Scheduled run date and time must be complete and in the future

**Rule:** The run-at date and run-at time are either both blank (run now) or both entered,
with these constraints:
- A time without a date is rejected ("Run at Time can only be 0 if the Run at Date is blank.").
- The date must be a valid calendar date ("Invalid Run at Date entered.") and must fall in a
  permitted year range (message from the date range utility).
- The date may not be before today ("Run at Date cannot be before Current Date.").
- The time must be between 000000 and 235959 with valid minutes and seconds
  ("Invalid Run at Time entered.").
- If the run date is today, the run time must be later than the current system time.

**Business Impact:**
- With both fields blank the job is submitted immediately; with both set the job is scheduled
  on the controller to that date and time (SCDDATE/SCDTIME).

Source: STC591.RPG lines 141-246 (full validation sequence, ERR,3/4/5/6); STC591CL.CLP lines 55-68 (SCDDATE/SCDTIME on scheduled path).

---

### BR-014: The report runs as a background batch job, never interactively

**Rule:** On accept, the controller resolves the target job queue from system option 9322
(via the shared option utility MENU16), then submits the report program STC594JQ as a
background job named TCH_HRS, passing the report month and the work-file member name. A
confirmation message is shown via the job-queue message utility (MSGJOBQ, key 'TCH_HRS').
The user's session returns immediately; the report is never produced inside the user's job.

**Business Impact:**
- The user can continue working after Cmd07. Report output goes to the printer/queue
  configured for that job queue. The exact job queue depends on the system option value for
  option 9322.

Source: STC591CL.CLP lines 46-68 (MENU16 CTLQS 9322, SBMJOB STC594JQ JOB(TCH_HRS), MSGJOBQ).

---

### BR-015: Cancelling removes the temporary selection members

**Rule:** If the user presses Cmd01 (Return), the program sets the cancel code and the
controller deletes the temporary members from both work files (ZAPMBR) before ending. No
partial selection data is left behind.

**Business Impact:**
- A cancelled request has no side effects on the shared work files.

Source: STC591.RPG lines 50-53 (CF01 -> CANCOD 'CANCEL'); STC591CL.CLP lines 38-40 and 70-71 (ZAPMBR WRKDLC and WRKDPT).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Teaching Hrs Summary by Crse/Sch] --> B[Controller: create unique member for WRKDLC and WRKDPT]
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
    N -->|Yes| P[Write selections to WRKDLC and WRKDPT member]
    P --> Q[Resolve job queue from option 9322 via MENU16]
    Q --> R{Run at date and time entered?}
    R -->|Yes| S[Schedule STC594JQ at that date and time]
    R -->|No| T[Submit STC594J job TCH_HRS immediately]
    S --> U[Show job queue confirmation message]
    T --> U
    U --> V[End; user session continues]
```

Narrative:

1. The menu option runs STC591CL. No authentication check is performed.
2. The controller creates one unique member name and adds it to the school work file
   (WRKDLC) and the course work file (WRKDPT), then overrides both files to that member.
3. STC591 displays SCRN1 with school, course code, report month, and optional run at
   date/time fields.
4. Cmd02 / Cmd04 open multi-selection programs; Cmd01 cancels; Cmd07 accepts.
5. On every screen return the entered values are re-validated: school exists, course exists,
   report month valid and not future, run date/time consistent.
6. On accept the selections are written to the work file member (single values, or the full
   tables when blank, or the multi-selected set), then the controller resolves the job queue
   (option 9322 via MENU16) and submits STC594JQ as job TCH_HRS -- scheduled if a run
   date/time was entered, immediate otherwise -- and shows the confirmation message.

---

## 6. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | Report month (Cmd07) | Not blank | "Report month must not be blank !" |
| V-002 | Report month (Cmd07) | Converts to a real calendar month | "Report month must be in YYYYMM format." |
| V-003 | Report month (Cmd07) | Year inside permitted range (date range utility) | Message returned by the date range utility |
| V-004 | Report month (Cmd07) | Less than or equal to current system month | "Report month must be <= system month." |
| V-005 | School number (Cmd07, when entered and not multi) | Exists in school master | "School selected does not exist." |
| V-006 | Course code (Cmd07, when entered and not multi) | Exists in course control table | "Course Code selected does not exist." |
| V-007 | Run at time (Cmd07) | If date blank, time must also be blank | "Run at Time can only be 0 if the Run at Date is blank." |
| V-008 | Run at date (Cmd07, when entered) | Valid calendar date; permitted year range | "Invalid Run at Date entered." / message from date range utility |
| V-009 | Run at date (Cmd07) | Not before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at time (Cmd07, when entered) | 000000-235959 with valid minutes/seconds; if today, later than now | "Invalid Run at Time entered." |

---

## 7. Data Entities

Business names are used below; the physical file name is shown in parentheses.

### School Master (TBLSTR)

**Purpose:** Reference list of all schools/stores. Read-only in this module. A single entered
school is validated against it; when the school field is blank, every record is read and
queued for the report.

| Business Field | Description | Rule in this module |
|---|---|---|
| School Number | 3-digit unique school identifier | Validated when entered; all values queued when blank |
| School Name | Full school name | Displayed next to the entered number |
| Short Name | 8-character short name | Not used on this screen |

### Course Control (SGMCCTL1 logical file over SGMCCT)

**Purpose:** Reference list of course codes (keyed by course short name). Read-only. A single
entered course code is validated; when blank, every course is queued.

| Business Field | Description | Rule in this module |
|---|---|---|
| Course Short Name | 8-character course code (key) | Validated when entered; all values queued when blank |
| Course Number | Internal numeric course identifier | Queued to the work file |
| Course Description | Course description text | Displayed next to the entered code |

### School Selection Work File (WRKDLC)

**Purpose:** Per-user temporary store of selected schools. One member per user session,
created and deleted by the controller. Multi-member file; keyed by the queued school.

| Business Field | Description |
|---|---|
| Queued School | The school number selected (or all schools when blank was chosen) |

### Course Selection Work File (WRKDPT)

**Purpose:** Per-user temporary store of selected course codes. One member per session.
Keyed by a 6-part key (course number plus four zeroed level fields plus user number); this
module writes the course number with all level fields zero.

| Business Field | Description |
|---|---|
| Queued Course | The course number selected (or all courses when blank was chosen) |

### System Control (MENUCTL)

**Purpose:** Screen header data (system name centred, screen footer title). Read once at
program start; never updated.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | STC591CL | Generate unique work file member name | Not found |
| ADDMBR | STC591CL | Add the member to WRKDLC and WRKDPT | Not found |
| ZAPMBR | STC591CL | Delete the members on cancel | Not found |
| MENU16 | STC591CL | Read system option 9322 to resolve the report job queue | Available (CTLSRC) |
| MSGJOBQ | STC591CL | Show "job submitted" confirmation message | Available (CTLSRC) |
| STC594JQ | STC591CL (batch) | The actual teaching hours summary report (job TCH_HRS) | Not found |
| SFC766 | STC591 (Cmd02) | Multi-school selection, Licensee capable | Not found |
| SST640 | STC591 (Cmd04) | Course code multi-selection by base | Available |
| SGM525 | STC591 | Date validity test (report month) | Available |
| DAT507 | STC591 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DAT506 | STC591 | Permitted year-range check (report month, run date) | Available (CTLSRC) |
| DAT505 | STC591 | Date conversion for run-date century handling | Available (CTLSRC) |
| IDATE | STC591 | Calendar date validity test (run date) | Available (CTLSRC) |
| DATCHG | STC591 | Date format conversion (SYS to YMD, with century) | Available (CTLSRC) |
| DATGET | STC591 | Retrieve system date | Available (CTLSRC) |
| DAT508 | STC591 | Retrieve screen system date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| TBLSTR | Read (chain + sequential) | School validation and all-school queue |
| SGMCCTL1 | Read (chain + sequential) | Course validation and all-course queue |
| WRKDLC | Read/Write (per-member) | School selection work file |
| WRKDPT | Read/Write (per-member) | Course selection work file |
| MENUCTL | Read (chain 1) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in STC591CL -- no SGM580 or other auth call. Controlled by the calling menu and IBM i object authority |
| Access level | Not applicable (no MINLVL mechanism in this controller) |
| Data isolation | Per-user work file member (MBRGET name) prevents one user's selections from mixing into another's |
| Cleanup | Work file members deleted (ZAPMBR) on cancel; overridden members released by DLTOVR at the end |
| Sensitive data | The report itself (teaching hours) is produced by STC594JQ; its own security is not visible in this module's source |

---

## 10. Error Messages

All messages are stored in a compile-time error array (14 positions, 60 characters each).
Positions 10-14 are unused in this program.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "School selected does not exist." | A single school number that is not in the school master |
| ERR,2 | "Course Code selected does not exist." | A single course code that is not in the course control table |
| ERR,3 | "Invalid Run at Date entered." | Run at date blank while time entered, or run date fails calendar validation |
| ERR,4 | "Run at Date cannot be before Current Date." | Run at date earlier than today |
| ERR,5 | "Run at Time can only be 0 if the Run at Date is blank." | Run at date blank but run at time entered |
| ERR,6 | "Invalid Run at Time entered." | Run at time out of range, invalid minutes/seconds, or earlier than now when the date is today |
| ERR,7 | "Report month must not be blank !" | Report month zero on accept |
| ERR,8 | "Report month must be in YYYYMM format." | Report month does not convert to a valid calendar month |
| ERR,9 | "Report month must be <= system month." | Report month later than the current month |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authentication gate | STC591CL performs no School User check. Anyone with menu access and execute authority on the CLP can submit reports, including future-dated scheduled runs. This differs from sibling listing modules (STC597, STC651) which use SGM580. | BR-001 |
| Report program not in staging | STC594JQ (the batch report) is not in the staged source. Its report layout, data sources, and any internal security checks are "Unable to determine from source code." | BR-014 |
| Multi-school program not in staging | SFC766 (Licensee-capable multi-school selection) is not staged. Its selection rules and the exact Licensee-store behaviour are "Unable to determine from source code." | BR-011 |
| Member management utilities not in staging | MBRGET, ADDMBR, ZAPMBR (used by all batch-print CLPs in this family) were not found in the staged source. If the target environment lacks them, this module cannot run. | BR-002, BR-015 |
| Blank = full-table queue | Choosing to leave school or course blank queues the ENTIRE table into the work file member at accept time. For large course tables this write volume and the resulting report size grow with every new course. | BR-009, BR-010 |
| Future-dated scheduled runs | A run at date may be any future date (only the "not before today" rule applies). A report can be scheduled days or months ahead; nothing in this module prevents that. | BR-013 |
| Dated change still visible | The 14044C change (April 2014) replaced CALL SST632 with CALL SFC766 on the multi-school path. The replaced call is still visible as a commented line in the source; behaviour follows the active SFC766 call. | BR-011 |
| Date utilities are shared dependencies | Date display/validation depends on DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE and SGM525 (CTLSRC/staged utilities). If the target migration environment lacks these, month and run-date validation will not work. | BR-004, BR-005, BR-013 |

---

## 12. Considerations for Modernisation

1. **Add an authentication gate.** Bring this module in line with STC597/STC651 by adding an
   SGM580 (or equivalent) check with a defined minimum level in the controller, or enforce
   authorization in a central menu layer that is itself audited.

2. **Replace member-based work files.** The MBRGET/ADDMBR/ZAPMBR + multi-member work file
   pattern is fragile (the three utilities are not in the source library). A modern
   implementation would pass selections as parameters or store them in a per-session table
   with automatic cleanup.

3. **Replace "blank = all" table replication.** Instead of copying every school/course into
   a work file member, pass a scope flag (single / all / multi-list) and the list itself.

4. **Make the job queue selectable or centrally managed.** Option 9322 silently determines
   where every report goes. A visible job-queue/printer choice (or a single audited default)
   would be clearer for operators.

5. **Surface the report result.** Only a generic "job submitted" message is shown. Linking
   the user to job status/output (or an on-screen confirmation with the scheduled time)
   would improve usability.

6. **Replace shared date utilities with built-in date handling.** Modern RPG handles
   date validation and format conversion natively, removing the dependency on DAT505/DAT506/
   DAT507/DAT508/IDATE/SGM525.

7. **Standardize the multi-selection programs.** This module uses SFC766 (Licensee) for
   schools while the sibling STC626 uses SST632. Documenting and converging on one
   selection standard would reduce maintenance surface.

---

*End of STC591 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC591_Teaching_Hours_Summary_By_Course_School\STC591FM.DSPF*
*Business rules traced to local source: STC591.RPG, STC591CL.CLP, STC591FM.DSPF*
*Document standard: Business View v2 | December 2026*
