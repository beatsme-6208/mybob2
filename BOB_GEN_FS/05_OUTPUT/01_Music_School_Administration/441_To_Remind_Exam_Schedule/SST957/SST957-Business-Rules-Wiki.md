# To Remind Exam Schedule
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the To Remind
Exam Schedule module (SST957) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user list upcoming exam schedule entries for an exam period
(optionally narrowed by exam code and exam centre), mark a schedule batch for an SMS
reminder, and hand the selected batch to a controller chain that submits the SMS sending
programs in batch.

**DDS screen references:** SCRN1 (control record with search fields), SCRN2 (subfile
detail rows), SCRN3 (overlay: error line, footer, command-key labels) -- confirmed from
local read of 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957FM.DSPF.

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

The To Remind Exam Schedule module ("Send SMS To Remind Exam Schedule" on screen) allows
an authorised user to review upcoming exam schedule entries and pick one schedule batch to
receive an SMS reminder.

The screen shows, for the entered exam period (year-month, defaulting to the current
month): the exam date, exam code, exam name, exam centre (school short name), schedule
batch number, start time, end time, and the number of candidates, as a scrollable subfile
(page size 11 rows). Rows are limited to schedule entries with status 'S' whose exam date
falls inside the period window (1st to 31st of the entered month) and whose school the
signed-in user is authorised for.

Two optional filters narrow the list: Exam Code (Cmd02 opens the exam code search
program SXM505) and Exam Centre (school number, validated against the School Master and
checked for user authority).

Selection model: in the subfile Sel column the user keys 'X' to select a row for the SMS
reminder, or 'I' to view the schedule detail (program SXM542). Any other value is cleared
with an error message. Cmd07 (Accept) returns the batch number of the FIRST row marked
'X' to the controller; the controller then sets up per-batch work-file members and calls
the SMS sending program SST958 (and, on success, SST895) in batch. Cmd01 (Return) exits
without selecting anything; the controller then skips the send.

| Property | Value |
|---|---|
| Module Name | To Remind Exam Schedule |
| Primary Program | SST957 |
| Controller | SST957CL |
| Screen File | SST957FM (record formats SCRN1, SCRN2, SCRN3) |
| Primary Database Files | SXMSDHL3 (exam schedule listing), SXMSDD (exam schedule detail) |
| Related Files | SGMEXM / SGMEXML1 (Exam Master), TBLSTR (School Master), MENUPRF (User Profile Preferences), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. Access requires a registered
School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Remind Exam Schedule |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST957') |
| 5 | If authorised, the exam schedule reminder screen (SCRN1/SCRN2) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST957-User-Stories.md.

- **US-001:** Secure access to the exam schedule reminder
- **US-002:** List upcoming exam schedules for a period, exam code, and exam centre
- **US-003:** Search the exam code (Cmd02)
- **US-004:** View schedule detail for a row (Sel = I)
- **US-005:** Select a schedule batch for the SMS reminder (Sel = X, Cmd07)
- **US-006:** Batch SMS reminder submission and cleanup (controller chain)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SST957CL) retrieves the IBM i user profile and calls SGM580
(program type 'SCH', minimum access level 1, program name 'SST957') before launching
SST957. If the check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the exam schedule screen opens.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SST957CL.CLP lines 27-31 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SST957', IF &CANCOD *NE 'OK' GOTO ENDALL).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST957CL.CLP line 10 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: Signed-In User Profile Resolves to an Internal User Number

**Rule:** On startup the module looks up the signed-in user profile in the User Profile
Preferences file (MENUPRF). If the profile is registered, its user number becomes the
internal user number used for all exam-centre authority checks; if the profile is not
registered, the internal user number is 0.

Source: SST957.RPG lines 32-33 (USERID from system area), 43-45 (CHAIN MENUPRF by USERID; found -> INUSR# = MENUSR; not found -> INUSR# = 0).

---

### BR-004: Exam Period Defaults to the Current Month

**Rule:** The Exam Period field (six digits, YYYYMM) defaults to the year-month of the
current system date. The listing window for that period runs from the 1st to the 31st of
the entered month (window start = YYYYMM01; window end = window start + 30 days).

Source: SST957.RPG lines 48-65 (DATE10, DAT507 to year-month-day, CURDTE / 100 = WEXMYM; WEXSTD = WEXMYM * 100 + 1; WEXEND = WEXSTD + 30) and lines 144-149 (recalculation after the user keys a new period).

---

### BR-005: Exam Period Must Not Be Blank on Every Enter

**Rule:** On every screen refresh (Enter), the Exam Period must be entered.

**Business Impact:**
- Fail: "Exam Period must not be blank." is shown and the Exam Period field is highlighted.

Source: SST957.RPG lines 105-108 (WEXMYM IFEQ *ZERO -> ERR,1, indicator 21, GOTO START).

---

### BR-006: Exam Period Must Be a Valid Calendar Period and Within the Allowed Year Range

**Rule:** The entered period's first day (YYYYMM01, converted to day/month/year) is
validated as a real calendar date by the shared date-check program SGM525. A second
shared program (DAT506) then checks the year range; DAT506 writes its own message text
into the error line when it rejects the date.

**Business Impact:**
- Fail (SGM525): "Exam Period not valid, please check." is shown, field highlighted.
- Fail (DAT506): the message supplied by DAT506 is shown, field highlighted.

Source: SST957.RPG lines 110-142 (SGM525 call, ERRFDT 'Y' -> ERR,2; DAT506 call with ERROR passed as a parameter, ERRFDT 'Y' -> indicator 21, GOTO START).

---

### BR-007: Exam Code Filter Is Optional but Must Exist

**Rule:** The Exam Code filter is optional. If one is entered, it must exist in the Exam
Master (looked up through the exam-code logical file). The exam number, exam name, and
course base number are then resolved from the Exam Master and used to narrow the listing.

**Business Impact:**
- Fail: "Exam Code does not exist, please check." is shown and the Exam Code field is highlighted.

Source: SST957.RPG lines 155-170 (blank -> no filter; CHAIN SGMEXML1 on exam code; not found -> ERR,3; found -> WXMNUM, WXMNAM, BASE# from SXMNUM, SXMNAM, SGBNUM).

---

### BR-008: Exam Centre Filter Is Optional but Must Exist

**Rule:** The Exam Centre filter (school number) is optional. If entered, it must exist in
the School Master; the centre name is displayed when found.

**Business Impact:**
- Fail: "Exam centre not valid, please check." is shown and the Exam Centre field is highlighted.

Source: SST957.RPG lines 173-181 (WXSSTR CHAIN TBLSTR; not found -> ERR,8; found -> WTRNAM = STRNAM).

---

### BR-009: User Must Be Authorised for the Entered Exam Centre

**Rule:** When an exam centre is entered, the shared authority program SGM527 checks
whether the signed-in user's internal user number is authorised for that school. If not,
the entry is rejected before the listing is refreshed.

**Business Impact:**
- Fail: "You are not authorised to access this exam centre records." is shown and the Exam Centre field is highlighted.

Source: SST957.RPG lines 183-194 (CALL SGM527 with INUSR#, WXSSTR, OUTCD1; OUTCD1 not 'Y' -> ERR,9, indicator 23).

---

### BR-010: The Listing Shows Only Scheduled Rows Inside the Period Window the User May See

**Rule:** The subfile is loaded from the exam schedule listing file with rows selected by
all of: (a) schedule status 'S'; (b) exam date on or after the window start and not after
the window end (the read is positioned at the window start); (c) exam code matching the
entered filter, when a filter is given; (d) exam centre matching the entered filter, when
a filter is given. Rows for schools the user is not authorised for (SGM527) are skipped
silently.

Source: SST957.RPG subroutine LDSFLE lines 287-358 (SETLL SXMSDHL3 at WEXSTD; SXSSTS IFNE 'S' skip; SXSDTE IFGT WEXEND skip; WXMNUM/WXSSTR filters; SGM527 per-row authority check, not 'Y' -> skip).

---

### BR-011: Candidate Count Comes from the Schedule Detail Rows

**Rule:** For each listed schedule batch, the module counts the detail records (SXMSDD)
whose status is 'S' for that batch number. The count is shown in the No.Of column.

Source: SST957.RPG lines 341-350 (SETLL/READE SXMSDD by batch; SXDSTS IFEQ 'S' -> ADD 1 to CAND#).

---

### BR-012: Exam Code Search (Cmd02) Fills the Exam Code

**Rule:** Pressing Cmd02 (Search Exam) opens the exam code search program SXM505. If a
code is returned, the exam name and course base number are resolved from the Exam Master
and the screen refreshes. The layout and search criteria of SXM505 are Unable to
determine from source code (SXM505 not staged).

Source: SST957.RPG lines 90-101 (Cmd02 handler: CALL 'SXM505' PARM WXMSNM; CHAIN SGMEXML1 on the returned code; found -> WXMNAM, BASE# filled).

---

### BR-013: Sel Column Accepts Only X, I, or Blank

**Rule:** In the subfile Sel column the user may key 'X' (select this row's batch for the
SMS reminder) or 'I' (view the schedule detail). Any other value is cleared on the row and
the message "Please key in X=SELECT and I=VIEW Detail only." is shown on the next screen
pass.

Source: SST957.RPG lines 220-228 (SEL not 'I', not 'X', not blank -> clear SEL, UPDAT SCRN2, ERR,6) and error table line 374.

---

### BR-014: Sel = I Opens the Schedule Detail Viewer

**Rule:** Marking a row 'I' and pressing Enter opens the exam schedule detail program
SXM542 for that row's batch number, passing the course base number, a "cannot select"
option flag ('2'), and an exam type flag ('1'). The Sel flag is cleared on the row
afterwards. The behaviour inside SXM542 is Unable to determine from source code (SXM542
not staged). Note: three parameters passed to SXM542 (report time, from date, to date)
are never assigned anywhere in this program.

Source: SST957.RPG lines 230-243 (SEL IFEQ 'I' -> OPT '2', CALL SXM542 PARM YXSBCH, WRTIME, FRDTE, TODTE, BASE#, OPT, ETYPE '1'; SEL cleared, UPDAT SCRN2).

---

### BR-015: Cmd07 (Accept) Returns the First X-Marked Batch and Lets the Controller Send

**Rule:** Pressing Cmd07 (Accept) after the validation chain makes the program scan the
subfile for the first row marked 'X'. It copies that row's batch number to the output
parameter and sets the status flag to 'OK', then ends. The controller (SST957CL) continues
only when the status is 'OK'; otherwise (e.g. Cmd01, or Accept with no 'X' marked) the
controller ends without submitting anything.

Source: SST957.RPG lines 250-267 (NKG -> GOTO START; second loop: first SEL='X' row -> WXSBCH = YXSBCH, WSTS='OK', GOTO END) and SST957CL.CLP lines 34-36 (IF &CANCO2 *NE 'OK' GOTO ENDALL).

---

### BR-016: Only One Schedule Batch Is Sent Per Session

**Rule:** Although multiple rows can be marked 'X', only the FIRST 'X'-marked row (lowest
subfile row number) is returned to the controller; all further 'X' marks are ignored. The
module cannot queue several batches for one SMS run.

Source: SST957.RPG lines 253-263 (loop stops at the first SEL='X' record found: WXSBCH set, GOTO END).

---

### BR-017: Controller Prepares Per-Batch Work Files and Submits the SMS Chain

**Rule:** After SST957 returns status 'OK', the controller: obtains a member name (MBRGET);
creates members in the three multi-member work files WRKLBL, WRKLBLL1 (logical over
WRKLBL), and WRKFIL (ADDMBR / ADDLFMBR / ADDMBR); overrides those files to the new member
(OVRDBF SHARE(*YES)); calls SST958 passing the selected batch number and message-source
variables; if SST958 returns 'OK', calls SST895 with the same message variables. On exit
all overrides are removed and the three work members are zeroed (ZAPMBR). The internal
behaviour of SST958, SST895, MBRGET, ADDMBR, and ZAPMBR is Unable to determine from
source code (those programs are not staged).

Source: SST957CL.CLP lines 38-56 (START label: MBRGET, ADDMBR, ADDLFMBR, OVRDBF x3, CALL SST958, IF &CANCO3 *NE 'OK' GOTO END, CALL SST895; END: DLTOVR *ALL, ZAPMBR x3).

---

### BR-018: Cmd01 (Return) Exits Without Sending

**Rule:** Pressing Cmd01 (Return) at any point sets the status to 'KA' and ends the
program. The controller sees a status other than 'OK' and skips the SMS submission chain
entirely.

Source: SST957.RPG lines 82-86 (KA DO -> WSTS 'KA', GOTO END) and SST957CL.CLP lines 34-36.

---

### BR-019: Change Detection Reloads the Listing

**Rule:** The screen treats any field change (Enter with changed fields) as a request to
reload the subfile: the validation chain runs on the new values first, and if they pass,
the listing is re-queried with the new period / exam code / exam centre. Pressing Cmd02
and returning from the search also triggers the reload.

Source: SST957.RPG line 39 of DSPF (CHANGE(02)) and lines 196-202 (indicator 02 on -> EXSR NEWOPT, GOTO START).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Remind Exam Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SST957: resolve user number, default period to current month]
    D --> E[Load subfile: schedule rows status S, date inside period window, authorised schools only]
    E --> F[SCRN1/SCRN2: search fields plus subfile list open]
    F --> G{User action}
    G -- Cmd01 Return --> H[Status KA, end, controller skips send]
    G -- Cmd02 Search Exam --> I[Open exam code search SXM505, fill exam code] --> J
    G -- Enter or Cmd07 --> J{Exam Period present, valid, in year range?}
    J -- no --> K[Error on period, highlight, redisplay] --> F
    J -- yes --> L{Exam Code entered and exists?}
    L -- no --> M[Error: Exam Code does not exist] --> F
    L -- yes --> N{Exam Centre entered, exists, and user authorised?}
    N -- no --> O[Error: centre invalid or not authorised] --> F
    N -- yes --> P{Field changed or search used?}
    P -- yes --> Q[Reload subfile with new criteria] --> F
    P -- no --> R{Sel values valid X or I or blank?}
    R -- no --> S[Clear invalid Sel, show X=SELECT I=VIEW message] --> F
    R -- yes --> T{Any row marked I?}
    T -- yes --> U[Call SXM542 detail viewer for that batch, clear Sel] --> F
    T -- no --> V{Cmd07 pressed?}
    V -- no --> F
    V -- yes --> W{Any row marked X?}
    W -- no --> F
    W -- yes --> X[Return first X row batch number, status OK]
    X --> Y{Controller: status OK?}
    Y -- no --> Z[End without sending]
    Y -- yes --> AA[Create work file members, override, call SST958 batch SMS, then SST895 on OK, cleanup and zero members]
```

Narrative:

1. The user selects the module from the menu. SST957CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. SST957 resolves the internal user number from the user profile, reads the system
   header text, computes the current year-month as the default exam period, and loads the
   first page of the subfile (scheduled rows inside the period window for authorised
   schools, with candidate counts).
3. The user narrows the list (period, exam code via Cmd02/SXM505, exam centre) -- each
   Enter revalidates and reloads; or marks rows: 'I' to view detail (SXM542), 'X' to
   select for the SMS.
4. Cmd07 (Accept) returns the first 'X'-marked batch number with status 'OK'. The
   controller then prepares the per-batch work files, submits SST958 (SMS sender) and, on
   success, SST895, and finally cleans up the work members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Exam Period (every Enter) | Must not be blank | "Exam Period must not be blank." |
| V-003 | SCRN1 | Exam Period (every Enter) | First day must be a valid calendar date (SGM525) | "Exam Period not valid, please check." |
| V-004 | SCRN1 | Exam Period (every Enter) | Must be within the allowed year range (DAT506) | Message supplied by DAT506 |
| V-005 | SCRN1 | Exam Code (when entered) | Must exist in the Exam Master (SGMEXML1) | "Exam Code does not exist, please check." |
| V-006 | SCRN1 | Exam Centre (when entered) | Must exist in the School Master (TBLSTR) | "Exam centre not valid, please check." |
| V-007 | SCRN1 | Exam Centre (when entered) | User must be authorised for the school (SGM527) | "You are not authorised to access this exam centre records." |
| V-008 | SCRN2 | Sel column | Only 'X', 'I', or blank allowed | Row cleared, "Please key in X=SELECT and I=VIEW Detail only." |
| V-009 | Controller | Accept result | Status must be 'OK' (an 'X' row must exist) | Controller ends without submitting the SMS chain |

---

## 7. Data Entities

### Exam Schedule Listing (SXMSDHL3)

**Purpose:** The primary read source for the subfile. Fields provable from this module's
source: schedule batch number (SXSBCH), exam date (SXSDTE, year-month-day numeric), exam
number (SXEXMN), school number (SXSSTR), schedule status (SXSSTS -- only 'S' rows are
listed), start time (SXSSTI), end time (SXSETI). The complete physical layout is Unable
to determine from source code (SXMSDHL3 file source is not staged).

### Exam Schedule Detail (SXMSDD)

**Purpose:** Per-candidate (or per-detail-row) records for a schedule batch, read by batch
number. Field provable from this module's source: detail status (SXDSTS -- 'S' rows are
counted as candidates). Full layout: Unable to determine from source code (file source is
not staged).

### Exam Master (SGMEXM, with exam-code lookup SGMEXML1)

**Purpose:** Register of exams. Read-only. Fields provable from this module's source:
exam number (SXMNUM), exam name (SXMNAM), exam short code (SXMSNM), course base number
(SGBNUM). Full layout: Unable to determine from source code (file sources are not staged).

### School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only. Used to validate the Exam Centre
filter (STRNUM), display the centre name (STRNAM), and show the centre short name
(STSHRT) in the subfile's Centre column.

### User Profile Preferences (MENUPRF)

**Purpose:** Maps a user profile (MENPRF) to an internal user number (MENUSR) plus
personal menu defaults. Read-only here; used to resolve the internal user number for
authority checks.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR)
shown on the screen. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1), called by SST957CL | Available (SCSRC) |
| SST957 | Main screen program | This module |
| SXM505 | Exam code search popup (Cmd02) | Not found |
| SXM542 | Exam schedule detail viewer (Sel = I) | Not found |
| SGM527 | School access authority check | Available (SCSRC, staged in _SUBPROGRAMS per README) |
| SGM525 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Date year-range validation (writes its own message) | Available (staged in _SUBPROGRAMS\DAT506.rpg) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| MBRGET | Obtain work-file member name (controller) | Not found |
| ADDMBR | Add member to work file (controller) | Not found |
| ADDLFMBR | Add member to logical work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| SST958 | Batch SMS sending program (controller, after Accept) | Not found |
| SST895 | Follow-on program after successful SST958 (controller) | Not found |
| ZAPMBR | Zero a work-file member (controller cleanup) | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMSDHL3 | Read (sequential from period start) | Primary listing source; definition not staged |
| SXMSDD | Read (by batch number) | Candidate counting; definition not staged |
| SGMEXM | Read (chain by exam number) | Exam name/short code resolution; definition not staged |
| SGMEXML1 | Read (chain by exam code) | Exam code lookup; definition not staged |
| TBLSTR | Read | School validation and names |
| MENUPRF | Read | User profile to user number |
| MENUCTL | Read | Screen header/footer |
| WRKLBL / WRKLBLL1 / WRKFIL | Controller work files (multi-member) | Created, overridden, zeroed by SST957CL; definitions not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST957CL with program type 'SCH' and MINLVL=1 |
| Access level | Hardcoded as 1 in SST957CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered exam centre (error 9) and again for every schedule row during listing (unauthorised rows are skipped silently) |
| Internal user number | Resolved from MENUPRF at startup; 0 when the profile is unknown |
| Write authority | The screen program writes nothing to database files; the controller creates/zeroes work-file members only |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Exam Period must not be blank." | Exam Period blank on any Enter | Error line (SCRN3 row 21) |
| ERR,2 | "Exam Period not valid, please check." | SGM525 rejects the period's first day | Error line |
| ERR,3 | "Exam Code does not exist, please check." | Entered exam code not found in the Exam Master | Error line |
| ERR,6 | "Please key in X=SELECT and I=VIEW Detail only." | A subfile row holds a Sel value other than X, I, or blank | Error line |
| ERR,8 | "Exam centre not valid, please check." | Entered exam centre not found in the School Master | Error line |
| ERR,9 | "You are not authorised to access this exam centre records." | SGM527 rejects the entered exam centre | Error line |

> **Note:** ERR,4 ("Reporting Time must not be blank."), ERR,5 ("Reporting Time must not
> be >= 60 minutes."), and ERR,7 ("No Records available for select, please check.") are
> declared in the array but never assigned in the staged source of this program. ERR,4 and
> ERR,5 relate to reporting-time rules that belong to a related maintenance program
> (Unable to determine from source code). The DAT506 year-range message is written by
> DAT506 itself into the error line, not from this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SMS sending chain not staged | SST958 (the actual SMS sender), SST895, MBRGET, ADDMBR, ZAPMBR, and the WRKLBL/WRKLBLL1/WRKFIL work files are not in staging. What the SMS contains and how SST895 follows up cannot be documented. | BR-017 |
| Search and detail programs not staged | SXM505 (exam code search) and SXM542 (schedule detail viewer) are actively called but their source is unavailable. | BR-012, BR-014 |
| Exam data files not staged | SXMSDHL3, SXMSDD, SGMEXM, SGMEXML1 layouts are not staged; only the fields this module touches are known. | BR-010, BR-011 |
| Only one batch per run | Even if several rows are marked 'X', only the first is sent. Users expecting a multi-select send will be surprised. | BR-016 |
| Unassigned parameters to the detail viewer | Three parameters passed to SXM542 (report time, from date, to date) are never assigned in this program, so the detail viewer receives indeterminate values for them. | BR-014 |
| Shared indicator between Cmd02 and change detection | The change-detection indicator is the same indicator as Cmd02; behaviour is consistent in practice but fragile for maintenance. | BR-019 |
| Duplicate END label in the controller | The staged SST957CL.CLP contains two labels named END (lines 53 and 59). A duplicate label would normally be a compile error; the staged copy may contain a transcription artifact. Live behaviour of the cleanup path should be verified. | BR-017 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SST957CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Support true multi-select.** If the business wants to remind several batches at once,
   the first-'X'-only rule (BR-016) must be replaced by collecting all selected batches.

2. **Assign the detail-viewer parameters.** The report-time, from-date, and to-date
   parameters passed to SXM542 are never set; either assign them or remove them when the
   detail viewer is re-implemented.

3. **Recover or rebuild the SMS chain.** SST958, SST895, MBRGET, ADDMBR, and ZAPMBR must
   be located or rewritten before any migration can guarantee identical SMS behaviour.

4. **Separate the change indicator from Cmd02.** Give change detection its own indicator so
   the two mechanisms cannot interfere.

5. **Make the access level and period window configurable.** The level-1 gate and the
   1st-to-31st listing window are hard-coded; a configuration table would let administrators
   adjust both.

6. **Replace shared date utilities with built-in date handling.** DATE10, DAT507, SGM525,
   and DAT506 can be replaced by native IBM i RPG IV date types and built-in functions.

---

*End of SST957 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957FM.DSPF*
*Business rules traced to local staged source: SST957.RPG, SST957CL.CLP, SST957FM.DSPF, plus staged references MENUPRF.pf, TBLSTR.pf, MENUCTL.pf, DAT506.rpg*
*Document standard: Business View v2 | December 2026*