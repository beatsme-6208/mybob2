# Extract Data For Email Blast
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S627 | Primary Program: SST231 | Controller: SST231CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Extract Data For
Email Blast** module (menu S627). The module is a selection front-end for a batch
extraction job: the user scopes the extraction by school, course unit and active-month
range, chooses the consent option (consent, or all including not-consent), answers the
duplicate-elimination question, optionally schedules a run date/time, and accepts. The
controller then submits the extraction job (SST232JQ) to a system-controlled job queue,
immediately or at the scheduled date/time. The extraction itself -- student name and
email (self or guardian's) for the email blast, filtered by the marketing consent
flags -- is performed by the submitted job program SST232JQ.

The content is derived strictly from the staged source:

- `SST231CL.CLP` (controller, 83 lines)
- `SST231.RPG` (main selection program, 529 lines)
- `SST231FM.DSPF` (display file, 130 lines, single record format SCRN1)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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
13. Modification History (Commented-Out Code)

## 1. System Overview

**Extract Data For Email Blast** is a batch-extraction selection module of the Music
School Administration System. Its purpose (per the program header) is to extract
student names and email addresses (self or guardian's) for email blasts. On a single
entry screen the user:

1. Chooses the school scope: a single school number (validated against the user's
   school links), a multi-school selection (Cmd 02), or blank = all authorised schools.
2. Chooses the course-unit scope: a single course unit code (validated), a multi-course
   unit selection (Cmd 04), or blank = all.
3. Enters the active month range (From / To, YYYYMM) -- the extraction targets students
   active in that range. A screen notice states that only students with student end
   date = 0 are selected.
4. Marks exactly one of two record selection options: CONSENT to receive marketing
   emails, or ALL records including NOT CONSENT.
5. Answers Y or N to "Eliminates duplicate Student#".
6. Optionally enters a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) to schedule
   the extraction; both blank means the job is submitted immediately.
7. Accepts (Cmd 07). The controller resolves the target job queue from system control
   (option 9322, via MENU16), submits job SST232JQ with or without a scheduled
   start, and reports the job queue status via MSGJOBQ.

Consent semantics (per the program header comment):

- Consent option: the marketing consent file (SSMAIL) records with cumulative flags
  1, 2, 5, 6 are extracted.
- Not-Consent option: ALL SSMAIL records are extracted.

The actual filtering and file output happen inside the extraction job program
SST232JQ, which is not staged; the semantics above are taken from the SST231 header
comment only.

The on-screen title line reads "Active Student Name/Email Download" (the menu name
"Extract Data For Email Blast" differs). The display file carry text is a stale
"Event performance reporting selection screen" -- the display file was reused from
another module (see Modification History).

## 2. How to Access This Module

- Menu S627 "Extract Data For Email Blast" calls controller program **SST231CL**.
- The staged controller contains **no SGM580 / GETUSR authorisation call**. Access is
  enforced by the calling menu and IBM i object authority, plus in-program record
  checks (menu control record chain, per-user preference record, user-school link
  chain, SGM527 cross-school check). See BR-001 to BR-008.
- The controller creates a per-session work-file member and overrides the two
  selection work files (course units, schools) to it.
- The controller runs **SST231**, which presents the entry screen, performs all
  validation, and returns 'ACCEPT' or 'CANCEL' (the initial value).
- On 'ACCEPT' the controller resolves the target job queue via MENU16 (system control
  option 9322), submits job **SST232JQ** (extraction program, not staged) with the
  selection parameters and the session work-file member name, optionally with a
  scheduled date/time, and then reports via MSGJOBQ. On 'CANCEL' the controller removes
  the overrides and zaps the work-file members.

## 3. User Stories

Full stories with acceptance criteria are in `SST231-User-Stories.md`.

- US-001 | Have my access controlled for this module
- US-002 | Get a clean temporary workspace for every session
- US-003 | Define the school scope of the extraction
- US-004 | Define the course unit scope of the extraction
- US-005 | Define the active month range
- US-006 | Choose the consent option for the record selection
- US-007 | Choose whether to eliminate duplicate students
- US-008 | Run the extraction now or schedule it for later
- US-009 | Accept the selections and submit the extraction job
- US-010 | See the submitted job status message
- US-011 | Cancel out without submitting any job

## 4. Business Rules

### BR-001: No Standard Program Authorisation Gate In The Staged Entry Path
The controller CLP and the RPG contain no SGM580 or GETUSR authorisation call. Access
is enforced by the calling menu and IBM i object authority, plus the in-program record
checks described in BR-002 to BR-008. No PRGNM/min-level pattern is present in this
module's staged entry path.
Source: SST231CL.CLP (entire file, no SGM580/GETUSR call); SST231.RPG (no SGM580/
GETUSR call).

### BR-002: Menu Control Record Is Chained At Entry
At program start the program opens the menu control file, chains the control record
(key 1) and closes the file. No branch tests the chain result, so the entry screen is
presented even if the control record is absent; the practical effect of this chain is
not determinable from the staged source.
Source: SST231.RPG lines 49-51.

### BR-003: A Per-User Preference Record Supplies The Internal User Number
The program chains the per-user preference record (MENUPRF) by the signed-in user ID.
The listing shows two variants: when the record is found a Z-ADD to the user preference
record is issued; when it is not found the internal user number is zeroed (a new user
starts with no school links). The internal user number is the first part of the school
link key used in BR-007. The exact runtime effect of the two Z-ADD variants cannot be
fully established from the listing (the file is opened for input only; see Known Gaps).
Source: SST231.RPG lines 53-55; I-spec lines 28-29 (USERID read from the signed-in user
profile).

### BR-004: A Per-Session Work File Member Is Created, Then Removed Or Handed Over
The controller obtains a free member name (MBRGET), adds a member to the course unit
selection work file (WRKDPT) and to the school selection work file (named WRKLC in the
CLP; the RPG file specification names it WRKDLC -- see Known Gaps), and overrides both
files to that member. On cancel, all overrides are removed and both members are zapped.
On accept, overrides are removed but the members are kept, and the member name is passed
as a parameter to the submitted job so the job reads the same selection records.
Source: SST231CL.CLP lines 36-40 (setup), 42-43 and 65-68 / 73-75 (member name passed to
the job), 79-82 (cleanup on cancel).

### BR-005: School Scope Is Single, Multi, Or All
- Single: the user enters a school number (3 digits); the school name is displayed
  against it.
- Multi (Cmd 02): the program calls SST632 (multi-store selection; not staged). If one
  or more stores come back selected, the school number field is locked, the label shows
  "Multi-selected", and the selected stores are recorded in the school selection work
  file by the selection program under the same session override.
- All: when nothing is selected (the multi call returns 'N' or the field is blank), the
  label shows "(Blank = all authorised schools)" and the multi-store flag returned to
  the job is 'N' (meaning all authorised schools).
Source: SST231.RPG lines 73-87 (Cmd 02 handling), 352-368 (WRTDTA); SST231FM.DSPF
(school field at row 4, "Cmd 02 = Multi School" hint at row 24); DSC label texts
(lines 506-508 of the RPG).

### BR-006: Course Unit Scope Is Single, Multi, Or All
- Single: the user enters an 8-character course unit code; the course unit description
  is displayed against it.
- Multi (Cmd 04): the program calls SST633 (multi course unit selection; not staged).
  If course units come back selected, the course unit field is locked, the label shows
  "Multi-selected", and the selections are recorded in the course unit selection work
  file by the selection program.
- All: blank / not selected means all course units; the multi course unit flag returned
  to the job is 'N'.
Source: SST231.RPG lines 89-102 (Cmd 04 handling), 370-392 (WRTDTA); DSC label text
"(Blank = all)".

### BR-007: A Single-Entered School Must Be Linked To The User
In single-school mode the entered school number is chained to the school master file
keyed by the user's internal user number plus the school number (TBLSTR). If no link
record is found, the error "School code does not exist." is shown and the entry is
re-requested. If found, the school name is displayed in the label. A school with no
link record for the user therefore cannot be selected in single mode.
Source: SST231.RPG lines 397-431 (CHKSTR); F-spec TBLSTR keyed.

### BR-008: The Cross-School Authorisation Check (SGM527) Is Active
In single-school mode, after the user-school link record is found (BR-007), the school
validation subroutine calls program SGM527 (purpose per its staged header: "Check
authorised school access authority") with the user's internal user number, the entered
school code, and a one-character result flag (call-site comment: "Y-OK,N-Err"). If the
result flag is 'Y' the school error indicator is cleared; otherwise the error "You are
not authorised to access this school." (text 16) is displayed and the entry is
re-requested. A 5-column change ID 29022 is visible on the affected lines in the
listing; the CALL, its parameters, and the result test are active code (column 7 is
blank on those lines), so the cross-school check is enforced.
Anomaly: the block that precedes the call -- the CHAIN to the school user
authorisation file SCHUAL keyed by the same user number + school code, its found-test,
and the clearing of the result flag -- is commented out (column 7 = '*'), lines 415-417.
As staged, SGM527 is therefore called unconditionally whenever the TBLSTR link chain
succeeds. SST231 itself does not access SCHUAL in active code (the file is opened by
SGM527 per its own staged source); the SCHUAL DDS is not staged.
Source: SST231.RPG lines 415-428 (commented lines 415-417; active CALL SGM527 lines
418-421; active result test and error branch lines 422-428); ERR text 16 (line 525);
SGM527 header (01_SOURCE_FILE/_SUBPROGRAMS/SGM527.rpg).

### BR-009: A Single-Entered Course Unit Must Exist And Carry A Course
In single course-unit mode the course unit code must be found in the course unit lookup
file (else error 02 "Course unit does not exist."), and the course code carried by the
found record must exist in the course master (else error 17 "Course code does not exist
for course unit selected."). The course unit description is displayed in the label.
Source: SST231.RPG lines 435-459 (CHKCRU; CHAIN SGMCCUL1, then CHAIN SGMCCT).

### BR-010: Active Month From And To Are Mandatory, Valid Months, In Year Range, Ordered
Both active month fields are entered as YYYYMM. Each must be non-zero (error 09 "Active
month must not be blank !"), must form a valid calendar month (the 1st of the month is
built and must pass the date format check, else error 10 "Active month must be in YYYYMM
format."), and must be within the allowed year range (DAT506 check; the utility's error
message is displayed). The To month must be >= the From month (error 18 "Active Month To
must be >= Active Month From"). The From month defaults to the current month (system
date, YYYYMM part).
Source: SST231.RPG lines 107-189 (month validation), 494-500 (default From = system
month); ERR texts 09, 10, 18.

### BR-011: Exactly One Consent Option May Be Marked
The two record selection options (row 11: CONSENT to receive marketing emails; row 12:
ALL records including NOT CONSENT) each accept 'X' or blank only (else error 04 "Please
use 'X' only"). At least one must be marked (else error 03 "At least one option must be
selected."), and both must not be marked (else error 19 "You CANNOT select BOTH options
!!"). The two flags are passed to the extraction job as separate parameters.
Source: SST231.RPG lines 191-215; SST231FM.DSPF lines 101-121; ERR texts 03, 04, 19.

### BR-012: Consent Semantics Per The Program Header (Applied By The Extraction Job)
Per the SST231 header comment: the Consent option extracts the marketing consent
records (file SSMAIL) with cumulative flags 1, 2, 5, 6; the Not-Consent option extracts
ALL SSMAIL records. The extracted data is the student name and email (self or
guardian's). The actual filter logic resides in the extraction job program SST232JQ,
which is not staged; the exact extraction behaviour is "Unable to determine from source
code."
Source: SST231.RPG header lines 5-10.

### BR-013: Only Students With Student End Date Zero Are In Scope (Screen Notice)
The screen carries the notice "Only select student end date = 0" (row 9), i.e. the
extraction is scoped to students whose student end date is zero (no end date). The
enforcement of this filter is in the extraction job (not staged): "Unable to determine
from source code." from the staged source.
Source: SST231FM.DSPF line 129.

### BR-014: The Duplicate-Student Flag Must Be Y Or N
The "Eliminates duplicate Student#" flag must be answered Y or N (else error 20 "For
Eliminates duplicate Rec pls select Y/N."). The flag is passed to the extraction job;
the de-duplication behaviour itself is in SST232JQ and is "Unable to determine from
source code."
Source: SST231.RPG lines 217-223; ERR text 20.

### BR-015: Run-At Date Rules
- Both run-at date and run-at time blank: the job is submitted immediately (no
  schedule).
- Run-at date blank while a time is entered: error 05 "Invalid Run at Date entered."
- Run-at date entered: it must be a valid DDMMYYYY date (century completion via DAT505,
  format check via IDATE, else error 05), within the allowed year range (DAT506; the
  utility's error message is displayed), and it must not be before the current system
  date (century/date comparison, error 06 "Run at Date cannot be before Current Date.").
Source: SST231.RPG lines 225-295; SST231CL.CLP lines 62-68 (SCDDATE/SCDTIME only when
the date is non-zero); ERR texts 05, 06.

### BR-016: Run-At Time Rules
- Run-at time blank while a run-at date is entered: error 07 "Run at Time can only be 0
  if the Run at Date is blank."
- The time must be a valid HHMMSS: between 0 and 235959, minutes <= 59 and seconds
  <= 59 (else error 08 "Invalid Run at Time entered.").
- If the run-at date is today, the time must be later than the current system time
  (else error 08).
Source: SST231.RPG lines 296-335; ERR texts 07, 08.

### BR-017: Accept Writes The Single Selections To The Work Files And Returns ACCEPT
On Cmd 07 (Accept Selections):
- School scope: if the school field is not locked (single mode) and a school number was
  entered, one record is written to the school selection work file (school number, with
  the multi-store flag set to 'Y' for that record); if no number was entered the
  multi-store flag is 'N' (all). In multi mode the work file rows were already written
  by SST632 and are not rewritten.
- Course unit scope: if the course unit field is not locked (single mode) and a course
  unit was entered, one record is written to the course unit selection work file with
  the course unit number and the department / sub-department / class / sub-class
  selectors zeroed (meaning "all of that course unit"); if no course unit was entered
  the multi course unit flag is 'N' (all). In multi mode the rows were already written
  by SST633.
- The program then sets the cancel code to 'ACCEPT' and returns to the controller.
Source: SST231.RPG lines 338-343 (Cmd 07 handling) and 352-393 (WRTDTA).

### BR-018: The Controller Submits The Extraction Job To A System-Controlled Job Queue
On 'ACCEPT' the controller retrieves the job queue name from system control option 9322
via program MENU16 (the call returns a description, a status, a numeric value, an edit
code and an alphabetic value; the job queue is taken from the alphabetic value). The
controller then submits job SST232JQ with eight parameters (From month, To month,
multi-store flag, multi course unit flag, consent flag, not-consent flag, no-duplicate
flag, session work-file member name) to that job queue; if a run-at date was entered the
job is scheduled (SCDDATE/SCDTIME), otherwise it runs immediately. The controller then
calls MSGJOBQ with the job name to report the job queue status messages.
Source: SST231CL.CLP lines 51-77.

### BR-019: Return Cancels And Cleans Up Without Submitting
Cmd 01 (Return) sets the cancel code to 'CANCEL'. The controller then removes all file
overrides and zaps both work-file members; no job is submitted.
Source: SST231.RPG lines 67-70; SST231CL.CLP lines 45-47, 79-81.

## 5. Process Flow

> **Figure 1 -- Process Flow** (mermaid source below; rendered image to be created
> separately)

```mermaid
flowchart TD
    A[Menu S627 Extract Data For Email Blast] --> B[Controller SST231CL]
    B --> C[Obtain free member, add and override session work file members]
    C --> D[Run SST231 selection program]
    D --> E[MENUCTL control chain, per-user MENUPRF record setup]
    E --> F[Entry screen: school, course unit, active months, consent option, no-duplicate flag, run at date/time]
    F --> G{Cmd 01 Return}
    G -- yes --> H[Status CANCEL]
    H --> I[Remove overrides, zap work file members, end]
    G -- no --> J{Cmd 02 or Cmd 04 pressed}
    J -- yes --> K[Open SST632 multi school or SST633 multi course unit, lock field, label Multi-selected]
    K --> F
    J -- no --> L{All entry validations pass}
    L -- no --> M[Show error, re-enter]
    M --> F
    L -- yes --> N{Cmd 07 Accept Selections}
    N -- no --> F
    N -- yes --> O[Write single school and course unit selections to work files, status ACCEPT]
    O --> P[Controller resolves job queue from system control option 9322 via MENU16]
    P --> Q{Run at date entered}
    Q -- no --> R[Submit job SST232JQ to job queue immediately]
    Q -- yes --> S[Submit job SST232JQ scheduled at run at date and time]
    R --> T[MSGJOBQ reports job queue status]
    S --> T
    T --> U[Remove overrides, keep work file member for the job, end]
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Single-mode school number must have a user-school link record (keyed by internal user number + school number) | 01 |
| V02 | Single-mode course unit must exist and carry an existing course code | 02 / 17 |
| V03 | Active Month From not blank; valid YYYYMM month; within allowed year range | 09 / 10 |
| V04 | Active Month To not blank; valid YYYYMM month; within allowed year range | 09 / 10 |
| V05 | Active Month To >= Active Month From | 18 |
| V06 | Consent options accept 'X' or blank only | 04 |
| V07 | At least one consent option must be marked | 03 |
| V08 | Both consent options must not be marked | 19 |
| V09 | Eliminates duplicate Student# flag must be Y or N | 20 |
| V10 | Run at Date: blank date with non-blank time is invalid; entered date must be valid DDMMYYYY, within allowed year range, and not before the current date | 05 / 06 |
| V11 | Run at Time: required when a date is entered; must be valid HHMMSS; if the date is today the time must be later than the current system time | 07 / 08 |

## 7. Data Entities

Business names; physical file names in parentheses:

- User Profile (QUSRPRF) -- signed-in user ID
- Menu Preference (MENUPRF) -- user ID, internal user number
- Menu Control (MENUCTL) -- control record chained at entry
- User School Link (TBLSTR) -- internal user number + school number, school name
- Course Unit Lookup (SGMCCUL1) -- course unit code, description, course unit number, course code
- Course Master (SGMCCT) -- course code
- Course Unit Selection (WRKDPT, per-session member) -- selected course unit number, department / sub-department / class / sub-class selectors
- School Selection (WRKLC per CLP / WRKDLC per RPG file spec, per-session member) -- selected school number, multi-store flag
- System Control Option 9322 (resolved via MENU16) -- job queue name for the extraction job
- Marketing Consent Record (SSMAIL) -- referenced in the header comment only; used by the extraction job; not staged
- School User Authorisation (SCHUAL) -- not accessed by SST231 in active code (the CHAIN SCHUAL line is commented out); opened by SGM527 per its staged source

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST231CL | Obtain a free work-file member name | Not found (staged stub only) |
| ADDMBR | SST231CL | Add work-file members (WRKDPT, WRKLC) | Not found (staged stub only) |
| SST231 | SST231CL | Main selection program (this module) | Available (SCSRC, staged) |
| MENU16 | SST231CL | System control lookup (option 9322, job queue) | Not found |
| SST232JQ | SST231CL (SBMJOB) | Extraction job (batch) | Not found |
| MSGJOBQ | SST231CL | Job queue status report for job SST232JQ | Available (CTLSRC) |
| ZAPMBR | SST231CL | Remove work-file members (cancel path) | Not found (staged stub only) |
| SST632 | SST231 | Multi-school selection (Cmd 02) | Not found |
| SST633 | SST231 | Multi course unit selection (Cmd 04) | Not found |
| DATE10 | SST231 | Screen system date with century | Available (CTLSRC) |
| DAT507 | SST231 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| SGM525 | SST231 | Date format validity check (active months) | Not found |
| DAT506 | SST231 | Date year-range check (active months, run-at date) | Not found |
| DAT505 | SST231 | Century completion for the run-at date | Not found |
| IDATE | SST231 | Run-at date validity check | Not found |
| DATCHG | SST231 | Date format conversion (SYS to YMD, run-at date and system date) | Not found |
| DATGET | SST231 | System date | Not found |
| SGM527 | SST231 | Cross-school authorisation check (single-entered school, after the TBLSTR link check) | Available (staged subprogram listing; invoked) |

### Database Files Used

| File | Use in this module |
|---|---|
| SST231FM | Display (SCRN1 entry screen) |
| MENUCTL | Read (control record chained at entry) |
| MENUPRF | Read (per-user record, internal user number) |
| TBLSTR | Read (user-school link chain for the single-entered school) |
| SGMCCUL1 | Read (course unit lookup for the single-entered course unit) |
| SGMCCT | Read (course master check for the found course unit) |
| WRKDPT | Update (course unit selection, per-session member) |
| WRKLC / WRKDLC | Update (school selection, per-session member) -- name discrepancy, see Known Gaps |
| SCHUAL | Not accessed by SST231 in active code (the CHAIN SCHUAL line is commented out); opened by SGM527 per its staged source |

## 9. Security and Authorization

- There is no SGM580 / GETUSR authorisation call in the staged entry path (CLP or
  RPG). Access is enforced by the calling menu and IBM i object authority.
- In-program gates: the menu control record chain at entry (no failure handling
  visible), the per-user preference record (supplies the internal user number), and the
  user-school link chain in the school master for a single-entered school.
- Cross-school authorisation (BR-008): after the TBLSTR user-school link chain
  succeeds for a single-entered school, SGM527 is called with the user number and the
  school code; a not-'Y' result raises error 16 and re-prompts. The check is active
  code. Anomaly: the SCHUAL chain preceding the call (lines 415-417) is commented out,
  so the SGM527 call runs unconditionally (change ID 29022).
- The submitted extraction job runs on the job queue resolved from system control
  option 9322 (via MENU16); the job queue's own access controls apply to the batch run.

## 10. Error Messages

Messages as defined in the program (number, text, use in active code):

| # | Text | Used in active code? |
|---|---|---|
| 01 | School code does not exist. | Yes (school link check) |
| 02 | Course unit does not exist. | Yes (course unit check) |
| 03 | At least one option must be selected. | Yes |
| 04 | Please use 'X' only | Yes |
| 05 | Invalid Run at Date entered. | Yes |
| 06 | Run at Date cannot be before Current Date. | Yes |
| 07 | Run at Time can only be 0 if the Run at Date is blank. | Yes |
| 08 | Invalid Run at Time entered. | Yes |
| 09 | Active month must not be blank ! | Yes |
| 10 | Active month must be in YYYYMM format. | Yes |
| 11 | Start time must be entered. | No (defined only; no start-time field on this screen) |
| 12 | Invalid start time entered. | No (defined only) |
| 13 | End time must be entered. | No (defined only) |
| 14 | Invalid end time entered. | No (defined only) |
| 15 | End time must be > start time. | No (defined only) |
| 16 | You are not authorised to access this school. | Yes (SGM527 cross-school check in CHKSTR; not-'Y' result) |
| 17 | Course code does not exist for course unit selected. | Yes |
| 18 | Active Month To must be >= Active Month From | Yes |
| 19 | You CANNOT select BOTH options !! | Yes |
| 20 | For Eliminates duplicate Rec pls select Y/N. | Yes |

## 11. Known Gaps and Business Risks

- **SST232JQ (extraction job) is not staged.** The actual extraction (SSMAIL filtering
  by cumulative flags 1/2/5/6 vs all, the end-date-zero filter, de-duplication, output
  file and format) is "Unable to determine from source code."
- **SST632 / SST633 (multi-selection programs) are not staged.** Their behaviour is
  documented from the call sites only.
- **MENU16, SGM525, DAT505, DAT506, DATGET, DATCHG and IDATE are not staged.** Their
  roles are documented from the call sites only.
- **MBRGET, ADDMBR and ZAPMBR are 3-line staged stubs only** (utility gap).
- **Work file name discrepancy:** the controller (and the RPG C-specs) reference the
  5-character name WRKLC while the RPG file specification names the 6-character file
  WRKDLC. The effective file identity cannot be reconciled from the staged source (no
  DDS is staged for either name); as staged the program would not compile, so this may
  also be a transcription artifact of the staged listing. Either way it must be
  verified before any migration.
- **MENUCTL chain failure is not handled.** The control-record chain at entry has no
  false branch; the gate is effectively decorative.
- **MENUPRF Z-ADD variants are not fully interpretable.** The per-user record is opened
  for input only, so the persistence of a newly created record cannot be established
  from the staged source.
- **No SGM580/GETUSR gate in the staged entry path.** The in-program school gates are
  the TBLSTR user-school link record and the active SGM527 cross-school check (error
  16); the residual module-level gate is still the calling menu plus IBM i object
  authority.
- **Anomalous commented-out SCHUAL chain in CHKSTR (change ID 29022).** Only the
  SCHUAL chain (and its found-test and result-flag clearing, lines 415-417) is
  commented out; the SGM527 call and its result test are active, so SGM527 is called
  unconditionally for every single-entered school that has a TBLSTR link record.
  Whether this unconditional call is the intended behaviour (as opposed to calling
  SGM527 only when a SCHUAL record is present) cannot be established from the staged
  source; flag for verification before any migration.
- **Stale display file content.** The display file carries the text "Event performance
  reporting selection screen" and the error texts 11-15 (start/end time) that belong to
  the module the file was copied from (original creation dated 91/07/10 per the DDS
  header).
- **Duplicate-flag indicator mismatch.** The invalid duplicate-flag error sets
  indicator 27 (shared with the first consent option field), while the display file ties
  the duplicate-flag field's attributes to indicator 29; on that error the duplicate
  flag field is not field-protected on the re-entry pass (technical observation).

## 12. Considerations for Modernisation

- Investigate the commented-out SCHUAL chain in CHKSTR (change ID 29022) and confirm
  whether the unconditional SGM527 call (as staged) is the intended behaviour; keep the
  SGM527 cross-school check on the single-school path.
- Add a standard authorisation gate (or document why menu/object authority plus the
  in-program record checks are sufficient).
- Resolve the WRKLC / WRKDLC file name discrepancy and stage the work file DDS.
- Handle the MENUCTL chain failure explicitly (fail closed if the control record is
  missing).
- Clean up the stale display file text and the unused error texts 11-15.
- Move the consent flag mapping (cumulative flags 1/2/5/6 = consent) from a code
  comment into a data dictionary or configuration.
- Add error handling around the work-file member lifecycle (MBRGET/ADDMBR) instead of
  assuming success.

## 13. Modification History (Commented-Out Code)

Commented-out code is noted here rather than ignored:

- **CHKSTR subroutine (SST231.RPG lines 415-428, change ID 29022):** lines 415-417 are
  commented out (column 7 = '*'): the CHAIN to the school user authorisation file SCHUAL
  keyed by user number + school code, its found-test, and the clearing of the SGM527
  result flag. Lines 418-428 are active code (column 7 blank): the CALL SGM527 (user
  number, school code, result flag "Y-OK,N-Err"), the result test (result 'Y' clears
  the school error indicator), and the "not authorised" error branch (error text 16,
  re-prompt). Net effect: the cross-school authorisation check is enforced via SGM527
  for every single-entered school that has a TBLSTR link record; the preceding SCHUAL
  chain is dead code (anomalous -- see BR-008).
- **Controller (SST231CL.CLP line 49):** `/* GOTO INTERACT */` -- an interactive run
  branch is commented out; the extraction job is always submitted via SBMJOB.
- **Display file (SST231FM.DSPF):** the text "Event performance reporting selection
  screen" and the error texts 11-15 are legacy of the module the display file was
  copied from (header shows an original creation of 91/07/10); not removed code, but
  noted here as residual content.
