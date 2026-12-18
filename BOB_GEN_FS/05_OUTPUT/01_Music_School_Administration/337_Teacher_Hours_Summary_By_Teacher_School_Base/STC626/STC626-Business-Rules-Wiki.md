# Tchr Hrs Summary by Tchr Sch Bse
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Tchr Hrs
Summary by Tchr Sch Bse module (STC626) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**Module type:** Report selection and batch submission. This module has ONE screen (the
selection screen). The user selects the scope (school base, course base), the report
month, and an optional scheduled run time, then accepts. The controller submits the actual
report program (STC627JQ) to a background job queue. The report layout itself is produced
by STC627JQ and is not part of this module's staged source.

**Important:** this staged source contains a significant defect introduced by the
05/03/2012 modification (the school authorisation check was commented out but its result
variable was left in the active code). See BR-015 and section 11.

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

The Tchr Hrs Summary by Tchr Sch Bse module lets an authorised user request a printed
summary of teaching hours broken down by teacher, school and course base. The module is a
selection screen:

- **Teacher School Base** -- a single 3-digit school number, or blank (meaning all
  schools), or a multi-selection opened with Cmd02.
- **Teacher Course Base** -- a single 3-digit course base number, or blank (meaning all
  course bases), or a multi-selection opened with Cmd04.
- **Report month** -- mandatory, in YYYYMM format. (The "not in the future" check was
  deliberately disabled on 28/10/2003, so any valid month is accepted.)
- **Run at date / Run at time** -- optional; if entered the report is scheduled,
  otherwise submitted immediately.

When the user accepts (Cmd07), the selected schools and course bases are written to
per-user work files and the report job (STC627JQ, job name STC627JQ) is submitted to a
background job queue resolved from system option 9322. The user is not blocked waiting
for the report.

| Property | Value |
|---|---|
| Module Name | Tchr Hrs Summary by Tchr Sch Bse |
| Primary Program | STC626 |
| Controller | STC626CL |
| Screen File | STC626FM (1 record format: SCRN1) |
| Batch report program | STC627JQ (Not found in staged source) |
| Work files | WRKDLC (school selection), WRKDPT (course base selection) -- multi-member |
| Reference files | TBLSTR (school master), SGMBSE (course base master), MENUPRF (user profile), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher |
| Original write date | 22 Oct 2003 (Janice Tay); auth change 05 Mar 2012 (Janice Tay) |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu
(menu "Tchr Hrs Summary by Tchr Sch Bse"). The exact menu option number is not confirmed
from the staged source.

Important: STC626CL performs NO School User authentication call (no SGM580, no GETUSR).
Entry is therefore controlled by the calling menu structure and by IBM i object authority
on STC626CL, not by a registered School User account or access level. See Section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher reporting menu area |
| 3 | Select the Tchr Hrs Summary by Tchr Sch Bse option |
| 4 | The controller creates an isolated set of work file members and opens the selection screen |
| 5 | The user enters selections and presses Cmd07; the report job is submitted in the background |

---

## 3. User Stories

Short list -- full stories with acceptance criteria are in `STC626-User-Stories.md`.

| ID | Story |
|---|---|
| US-001 | Open the Tchr Hrs Summary by Tchr Sch Bse selection screen |
| US-002 | Choose the report scope: single or multiple schools and course bases, or all |
| US-003 | Set the report month and an optional scheduled run date and time |
| US-004 | Submit the teaching hours summary report as a background batch job |
| US-005 | Cancel the request without leaving partial selections behind |

---

## 4. Business Rules

### BR-001: No School User authentication gate in the controller

**Rule:** STC626CL does not call any authentication program (no SGM580, no GETUSR). The
controller goes straight to work-file setup and calls STC626.

**Business Impact:**
- Any IBM i user who can reach the menu option and has execute authority on STC626CL can
  request the report. There is no MINLVL-style gate (unlike the sibling listing modules
  STC597 and STC651, which call SGM580).

Source: STC626CL.CLP lines 7-73 (no auth call anywhere in the PGM).

---

### BR-002: Selections are written to an isolated multi-member work file

**Rule:** Before the screen opens, the controller generates a unique member name (MBRGET),
adds a member with that name to the course work file (WRKDPT) and the school work file
(WRKDLC), and overrides both files to point at that member. All of the user's selections
are written only to that member.

**Detail:** This gives each concurrent user an isolated selection set. The same member
name is passed to the batch report job so the report reads exactly the selections this
user made. At the end the controller releases all overrides (DLTOVR FILE(*ALL)).

Source: STC626CL.CLP lines 29-33 and 72.

---

### BR-003: The calling user's user number is resolved from the user profile table

**Rule:** On start-up the program looks up the signed-on user ID in the user preference
table (MENUPRF) and takes the user number (MENUSR). If the user is not found, the user
number defaults to zero.

**Detail:** The user number is part of the key used against the school authorisation
table and was passed to the authorisation utility in the (now commented-out) code. In the
active staged source it is otherwise unused.

Source: STC626.RPG lines 46-48 (CHAIN MENUPRF by USERID; INUSR# = MENUSR or 0).

---

### BR-004: Cmd02 opens the multi-school selection

**Rule:** Cmd02 (Multi School) launches the school multi-selection program SST632. If one
or more schools are selected there, the school number field is blanked, write-protected,
and shows "Multi-selected". The selected schools are recorded in the school work file by
SST632. If nothing is selected, the field reverts to "(Blank = all)".

Source: STC626.RPG lines 65-79 (CF02 -> CALL SST632; indicator 22 write-protect; DSC,1/
DSC,2 titles); SST632 staged (school multi-selection, writes selected stores to the work
file, checks the active-school flag, calls SGM527 for per-user school authorisation).

---

### BR-005: Cmd04 opens the multi-course-base selection

**Rule:** Cmd04 (Multi Course Base) launches the course base multi-selection program
SST681. If one or more course bases are selected, the course base field is
write-protected and shows "Multi-selected"; otherwise it reverts to "(Blank = all)".
After leaving the selection, the course work file is explicitly unlocked by STC626.

**Business Impact:**
- SST681 is NOT in the staged source; its exact selection rules are "Unable to determine
  from source code."

Source: STC626.RPG lines 81-94 (CF04 -> CALL SST681; indicator 24; UNLCK WRKDPT).

---

### BR-006: A single school base must exist in the school master

**Rule:** If a specific school base number is entered (and multi-school was not used), the
school must exist in the school master table. If found, the school name is displayed
beside the number.

**Business Impact:**
- Pass: school name shown on the screen.
- Fail: error "Teacher school base selected does not exist." is shown.
- Additional: after the existence check, the school is normally subject to a per-user
  authorisation test (see BR-015), which in the staged source always fails.

Source: STC626.RPG CHKSTR subroutine, lines 362-390 (CHAIN TBLSTR; ERR,1; WTRNAM = STRNAM).

---

### BR-007: A single course base must exist in the course base master

**Rule:** If a specific course base number is entered (and multi-course-base was not
used), the number must exist in the course base master (SGMBSE). If found, the course
base description is displayed beside the number.

**Business Impact:**
- Pass: course base description shown on the screen.
- Fail: error "Teacher course base selected does not exist." is shown.

Source: STC626.RPG CHKCRS subroutine, lines 394-410 (CHAIN SGMBSE; ERR,2; WGBBSD = SGBBSD).

---

### BR-008: Report month is mandatory

**Rule:** The report month (YYYYMM) cannot be blank when the selections are accepted.

Source: STC626.RPG lines 99-103 (WREPYM = 0 -> ERR,7).

---

### BR-009: Report month must be a valid YYYYMM value

**Rule:** The report month is converted to a calendar date (year, month, day 01) and
tested as a valid date. A value that is not a real year-month is rejected.

Source: STC626.RPG lines 104-126 (build date from WREPYM, DAT507 conversion, SGM525
validity test -> ERR,8).

---

### BR-010: Report month must be inside the permitted year range

**Rule:** The report month must fall within the year range maintained by the shared date
range utility (DAT506). If the year is out of range, the error message returned by that
utility is displayed.

Source: STC626.RPG lines 127-136 (CALL DAT506; error flag -> message to ERROR field).

---

### BR-011: Future report months are ALLOWED (check deliberately disabled)

**Rule:** The check "report month must be <= system month" was DISABLED on 28/10/2003 with
the note "Allow user to run any month". A user may therefore select any valid month,
including months later than the current system month.

**Business Impact:**
- The error message "Report month must be <= system month." (position 9) is defined but
  never shown by the active code.

Source: STC626.RPG lines 137-143 (the whole WREPYM > WSYSYM test is commented out).

---

### BR-012: Scheduled run date and time must be complete and not in the past

**Rule:** The run-at date and run-at time are either both blank (run now) or both entered,
with these constraints:
- If the date is blank but the time is entered, the date is rejected ("Invalid Run at
  Date entered." -- the code path for "time without date" routes to the date error).
- The date must be a valid calendar date and fall in a permitted year range.
- The date may not be before today ("Run at Date cannot be before Current Date.").
- The time must be between 000000 and 235959 with valid minutes and seconds ("Invalid Run
  at Time entered."); if the run date is today, the time must be later than the current
  system time.

**Business Impact:**
- With both fields blank the job is submitted immediately; with the date set (and time)
  the job is scheduled on that date and time (SCDDATE/SCDTIME).

Source: STC626.RPG lines 148-255 (full validation sequence, ERR,3/4/5/6); STC626CL.CLP
lines 55-60 (SCDDATE/SCDTIME on the scheduled path).

---

### BR-013: Blank school queues the full school list -- but the queued write is gated by a disabled flag

**Rule:** If no school number is entered and multi-school was not used, the program
intends to queue EVERY school in the school master for the report, with the selection
flag set to 'A' (all). However, each individual write is guarded by a test on the
school-authorisation result variable (OUTCDA = 'Y'), which is produced ONLY by the
commented-out authorisation code. In the staged source that variable is never set, so
no school rows are actually written.

**Business Impact:**
- As staged, choosing "all schools" produces a work file member that contains no school
  rows. The live behaviour of the deployed program is "Unable to determine from source
  code" (see BR-015).

Source: STC626.RPG WRTDTA lines 289-311 (MTRNUM = 'A', SETLL TBLSTR, per-row `OUTCDA IFEQ 'Y'` guard on the WRITER).

---

### BR-014: Course base queueing -- single value or all top-level bases

**Rule:** If a single course base is entered, one row is written to the course work file
with that base number (level fields zeroed). If the course base field is blank (and
multi was not used), the program queues every TOP-LEVEL course base: only bases with
sub-base = 0 AND category = 0 AND sub-category = 0 are written. Sub-bases, categories and
sub-categories are never queued individually.

Source: STC626.RPG WRTDTA lines 317-357 (single: CHAIN SGMBSE, ASNUM = SGBNUM; all: SETLL SGMBSE, filter SGBSBS = 0 AND SGBCAT = 0 AND SGBSCT = 0).

---

### BR-015: DEFECT -- school authorisation check was removed but its result variable left active

**Rule (documenting the staged source verbatim):** A modification dated 05/03/2012
("Include check for sales team/staff file for user access stores") was supposed to add a
per-user school authorisation check: the user number and candidate school were to be
tested against the school authorisation table (SCHUAL) and the authorisation utility
(SGM527), whose 'Y'/'N' result (OUTCDA) gates both the all-school queueing (BR-013) and
the single-school check (below). In the staged source:
- the SCHUAL F-spec is commented out (line 17);
- both CHAIN SCHUAL + CALL SGM527 blocks are fully commented out (lines 295-301 in WRTDTA
  and lines 372-378 in CHKSTR);
- BUT the two tests on OUTCDA remain ACTIVE: line 302 `OUTCDA IFEQ 'Y'` (inside the
  all-schools loop) and line 379 `OUTCDA IFNE 'Y'` (inside CHKSTR, which raises
  ERR,10 "You are not authorised to access this school.").

OUTCDA is not defined in any D-spec (the program has no D-spec section) and is never
assigned anywhere in the active code. Consequences in the staged source:
1. CHKSTR always fails the authorisation test -> the user is ALWAYS rejected with
   "You are not authorised to access this school." whenever a single school is entered.
2. The all-schools queue writes no rows (BR-013).
3. The staged source cannot compile as-is (OUTCDA has no definition), so the deployed
   program must differ from this text. Its live behaviour is "Unable to determine from
   source code."

**Business Impact:**
- This is the single most important risk in the module: the school-scope logic and the
  per-user school authorisation cannot both be trusted from the staged text. The 05/03/2012
  change appears to have been only partially applied (or reverted incompletely).

Source: STC626.RPG lines 8-11 (modification header), 17 (commented F-spec), 295-302,
372-379 (commented auth blocks with active OUTCDA tests).

---

### BR-016: The report runs as a background batch job, never interactively

**Rule:** On accept, the controller resolves the target job queue from system option 9322
(via the shared option utility MENU16), then submits the report program STC627JQ as a
background job named STC627JQ, passing the report month and the work-file member name.
A confirmation message is shown via the job-queue message utility (MSGJOBQ, key
'TCH_HRS2'). The user's session returns immediately; the report is never produced inside
the user's job.

Source: STC626CL.CLP lines 44-68 (MENU16 CTLQS 9322; SBMJOB CALL PGM(STC627JQ) PARM(&REPYMC &MBR1) JOB(STC627JQ); MSGJOBQ 'TCH_HRS2').

---

### BR-017: Cancelling removes the temporary selection members

**Rule:** If the user presses Cmd01 (Return), the program sets the cancel code and the
controller deletes the temporary members from both work files (ZAPMBR) before ending. No
partial selection data is left behind.

Source: STC626.RPG lines 59-62 (CF01 -> CANCOD 'CANCEL'); STC626CL.CLP lines 38-40, 70-71 (ZAPMBR WRKDLC and WRKDPT).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Tchr Hrs Summary by Tchr Sch Bse] --> B[Controller: create unique member for WRKDLC and WRKDPT]
    B --> C[Open selection screen SCRN1]
    C --> D{Which key?}
    D -->|Cmd01 Return| E[Cancel: controller deletes work file members]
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
    U --> V[End; user session continues]
```

Narrative:

1. The menu option runs STC626CL. No authentication check is performed.
2. The controller creates one unique member name and adds it to the school work file
   (WRKDLC) and the course work file (WRKDPT), then overrides both files to that member.
3. STC626 displays SCRN1 with school base, course base, report month, and optional run
   at date/time fields.
4. Cmd02 / Cmd04 open multi-selection programs; Cmd01 cancels; Cmd07 accepts.
5. On every screen return the entered values are re-validated: school exists (plus the
   defective authorisation test), course base exists, report month valid and in the
   permitted year range, run date/time consistent.
6. On accept the selections are written to the work file member (subject to BR-013/BR-014
   and the BR-015 defect), then the controller resolves the job queue (option 9322 via
   MENU16) and submits STC627JQ -- scheduled if a run date was entered, immediate
   otherwise -- and shows the confirmation message.

---

## 6. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | School base (Cmd07, entered, not multi) | Exists in school master | "Teacher school base selected does not exist." |
| V-002 | School base (Cmd07, entered) | Per-user school authorisation (DEFECTIVE in staged source -- see BR-015) | Always "You are not authorised to access this school." in the staged source |
| V-003 | Course base (Cmd07, entered, not multi) | Exists in course base master | "Teacher course base selected does not exist." |
| V-004 | Report month (Cmd07) | Not blank | "Report month must not be blank !" |
| V-005 | Report month (Cmd07) | Converts to a real calendar month | "Report month must be in YYYYMM format." |
| V-006 | Report month (Cmd07) | Year inside permitted range (date range utility) | Message returned by the date range utility |
| V-007 | Report month (Cmd07) | Future months ALLOWED (check disabled 28/10/2003) | -- (no error; see BR-011) |
| V-008 | Run at date (Cmd07) | Present if time entered; valid calendar date; permitted year range | "Invalid Run at Date entered." / message from date range utility |
| V-009 | Run at date (Cmd07) | Not before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at time (Cmd07, when entered) | 000000-235959 with valid minutes/seconds; if today, later than now | "Invalid Run at Time entered." |

---

## 7. Data Entities

Business names are used below; the physical file name is shown in parentheses.

### School Master (TBLSTR)

**Purpose:** Reference list of all schools/stores. Read-only in this module. A single
entered school is validated against it; when the school field is blank, the full table is
read for queueing (subject to the BR-015 defect).

| Business Field | Description | Rule in this module |
|---|---|---|
| School Number | 3-digit unique school identifier | Validated when entered; all values read when blank |
| School Name | Full school name | Displayed next to the entered number |

### Course Base Master (SGMBSE)

**Purpose:** Reference list of course bases. Read-only. A single entered course base is
validated; when blank, only top-level bases (no sub-base, no category, no sub-category)
are queued.

| Business Field | Description | Rule in this module |
|---|---|---|
| Course Base Number | 3-digit base number (key) | Validated when entered; top-level values queued when blank |
| Course Base Description | 40-char description | Displayed next to the entered number |
| Sub-Base / Category / Sub-Category | 3-digit classification fields | All must be zero for a base to be queued in the "all" case |

### School Selection Work File (WRKDLC)

**Purpose:** Per-user temporary store of selected schools. One member per user session,
created and deleted by the controller. Multi-member file; keyed by the queued school.

| Business Field | Description |
|---|---|
| Selection Flag | 'Y' single list, 'A' all schools |
| Queued School | The school number selected |

### Course Selection Work File (WRKDPT)

**Purpose:** Per-user temporary store of selected course bases. One member per session.
Keyed by base number plus level fields (written zero by this module) plus user number.

| Business Field | Description |
|---|---|
| Selection Flag | 'Y' list |
| Queued Course Base | The course base number selected |

### User Preference (MENUPRF)

**Purpose:** Per-user preference table. Chained once at start-up by the signed-on user ID
to obtain the user number used by the (commented-out) school authorisation logic.

| Business Field | Description |
|---|---|
| User ID | 10-char key (signed-on profile name) |
| User Number | 5-digit numeric user identifier |

### System Control (MENUCTL)

**Purpose:** Screen header data. Read once at program start; never updated.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | STC626CL | Generate unique work file member name | Not found |
| ADDMBR | STC626CL | Add the member to WRKDPT and WRKDLC | Not found |
| ZAPMBR | STC626CL | Delete the members on cancel | Not found |
| MENU16 | STC626CL | Read system option 9322 to resolve the report job queue | Available (CTLSRC) |
| MSGJOBQ | STC626CL | Show "job submitted" confirmation message | Available (CTLSRC) |
| STC627JQ | STC626CL (batch) | The actual teaching hours summary report | Not found |
| SST632 | STC626 (Cmd02) | School multi-selection (also performs per-user school auth via SGM527) | Available |
| SST681 | STC626 (Cmd04) | Course base multi-selection | Not found |
| SGM527 | STC626 (commented out) | Per-user school authorisation test | Available |
| SCHUAL | STC626 (commented out) | School authorisation table (F-spec commented out) | Not found (file) |
| SGM525 | STC626 | Date validity test (report month) | Available |
| DAT507 | STC626 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DAT506 | STC626 | Permitted year-range check (report month, run date) | Available (CTLSRC) |
| DAT505 | STC626 | Date conversion for run-date century handling | Available (CTLSRC) |
| IDATE | STC626 | Calendar date validity test (run date) | Available (CTLSRC) |
| DATCHG | STC626 | Date format conversion (SYS to YMD, with century) | Available (CTLSRC) |
| DATGET | STC626 | Retrieve system date | Available (CTLSRC) |
| DAT508 | STC626 | Retrieve screen system date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| TBLSTR | Read (chain + sequential) | School validation and all-school queue read |
| SGMBSE | Read (chain + sequential) | Course base validation and top-level base queue |
| WRKDLC | Read/Write (per-member) | School selection work file |
| WRKDPT | Read/Write (per-member) | Course base selection work file |
| MENUPRF | Read (chain) | User number lookup |
| MENUCTL | Read (chain 1) | Screen header text |
| SCHUAL | Not accessible in staged source | F-spec commented out (line 17) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in STC626CL -- no SGM580 or other auth call. Controlled by the calling menu and IBM i object authority |
| Per-user school authorisation | Intended to be provided by SCHUAL + SGM527 (the 05/03/2012 change), but that code is commented out and its result variable (OUTCDA) is left active -- see BR-015. In the staged source the single-school path always fails with the authorisation error; live behaviour is "Unable to determine from source code." |
| Multi-school path | SST632 itself performs the per-user school authorisation check (SGM527) on the staged version of that program |
| Data isolation | Per-user work file member (MBRGET name) |
| Sensitive data | The report itself (teaching hours by teacher) is produced by STC627JQ; its own security is not visible in this module's source |

---

## 10. Error Messages

All messages are stored in a compile-time error array (14 positions, 60 characters each).
Positions 11-14 are unused. Position 9 is defined but never used by the active code
(its check was disabled, BR-011).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Teacher school base selected does not exist." | A single school base that is not in the school master |
| ERR,2 | "Teacher course base selected does not exist." | A single course base that is not in the course base master |
| ERR,3 | "Invalid Run at Date entered." | Run at date missing (with time entered) or fails calendar validation |
| ERR,4 | "Run at Date cannot be before Current Date." | Run at date earlier than today |
| ERR,5 | "Run at Time can only be 0 if the Run at Date is blank." | (defined; active run-date/time path uses ERR,3/ERR,6 -- see BR-012) |
| ERR,6 | "Invalid Run at Time entered." | Run at time out of range, invalid minutes/seconds, or earlier than now when the date is today |
| ERR,7 | "Report month must not be blank !" | Report month zero on accept |
| ERR,8 | "Report month must be in YYYYMM format." | Report month does not convert to a valid calendar month |
| ERR,9 | "Report month must be <= system month." | Defined but NOT shown -- the check was disabled on 28/10/2003 (BR-011) |
| ERR,10 | "You are not authorised to access this school." | The defective authorisation test in CHKSTR (BR-015); in the staged source this fires for every single-school entry |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| DEFECTIVE school authorisation code | The 05/03/2012 change left the authorisation result variable active while its producer is commented out. In the staged source every single-school entry is rejected and the all-school queue writes nothing; the staged source also cannot compile. The deployed program must differ -- its live behaviour is "Unable to determine from source code." | BR-015, BR-013, V-002 |
| No authentication gate at entry | STC626CL performs no School User check. Anyone with menu access and execute authority on the CLP can submit reports. This differs from sibling listing modules (STC597, STC651) which use SGM580. | BR-001 |
| Future months accepted | The "month <= current month" check was deliberately removed (28/10/2003). Users can report any month, including far-future ones. | BR-011 |
| Report program not in staging | STC627JQ is not staged; its report layout, data sources, and internal checks are "Unable to determine from source code." | BR-016 |
| Multi-course-base program not in staging | SST681 is not staged; its selection rules are "Unable to determine from source code." | BR-005 |
| School auth table not available | SCHUAL is not staged and its F-spec is commented out; the intended auth design cannot be fully documented. | BR-015 |
| Member management utilities not in staging | MBRGET, ADDMBR, ZAPMBR (used by all batch-print CLPs in this family) were not found in the staged source. If the target environment lacks them, this module cannot run. | BR-002, BR-017 |
| Date utilities are shared dependencies | Month and run-date validation depends on DATGET, DATCHG, DAT505/DAT506/DAT507/DAT508, IDATE and SGM525 (CTLSRC/staged utilities). | BR-009, BR-010, BR-012 |

---

## 12. Considerations for Modernisation

1. **Repair the school authorisation design.** Decide the intended behaviour (per-user
   school restriction on/off), then re-implement it cleanly: either restore the SCHUAL
   table + SGM527 check with its result variable defined and set, or remove the
   OUTCDA tests and the commented remnants entirely. Do not migrate the half-applied
   05/03/2012 change as-is.
2. **Add an entry authentication gate.** Bring this module in line with STC597/STC651 by
   adding an SGM580 (or equivalent) check with a defined minimum level in the controller.
3. **Replace member-based work files.** The MBRGET/ADDMBR/ZAPMBR + multi-member work
   file pattern is fragile (the three utilities are not in the source library). Pass
   selections as parameters or store them in a per-session table with automatic cleanup.
4. **Replace "blank = all" table replication.** Pass a scope flag (single / all /
   multi-list) and the list itself instead of copying rows.
5. **Document the intentional allowance of future months.** If reporting future months is
   a real business need (e.g. planning), make it explicit in requirements; otherwise
   restore the check.
6. **Make the job queue centrally managed.** Option 9322 silently determines where every
   report goes.
7. **Standardize the multi-selection programs.** This module uses SST632 (schools) and
   SST681 (course bases); sibling STC591 uses SFC766/SST640. Converging on one standard
   would reduce maintenance surface.

---

*End of STC626 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local source: STC626.RPG, STC626CL.CLP, STC626FM.DSPF*
*Document standard: Business View v2 | December 2026*
