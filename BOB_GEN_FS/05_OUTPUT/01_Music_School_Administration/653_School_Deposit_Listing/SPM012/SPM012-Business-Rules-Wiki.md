# School Deposit Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S653 | Primary Program: SPM012 | Controller: SPM012CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **School Deposit
Listing** module (menu S653). The module lets an authorised user request a print of
the school deposit listing, scoped by school (one school, several schools, or all
schools) and by a "report date as at". The user selects the report type(s) and may
either run the listing immediately or schedule it for a later date and time.

The interactive part of the module collects and validates the selections only. The
actual listing is produced by a separate batch program (SPM013JQ) that is submitted
to a batch job queue; the source of SPM013JQ is not staged, so the content and layout
of the printed reports cannot be determined from source code.

The content is derived strictly from the staged source:

- `SPM012CL.CLP` (controller, 76 lines)
- `SPM012.RPG` (main program, 375 lines; 0 column-7 '-' lines, 108 column-7 '*'
  comment lines)
- `SPM012FM.DSPF` (display file, 104 lines, one record format SCRN1)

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
12. Modification History (Commented-Out Code)
13. Considerations for Modernisation

## 1. System Overview

**School Deposit Listing** is a batch-print request module of the Music School
Administration System. Deposits collected by the schools are tracked per student, and
the deposit listing is a financial record the school keeps. The module itself does
not print anything on the interactive terminal:

1. The controller prepares a private, temporary work-file member (WRKDLC) that will
   hold the selected schools, then opens the selection screen.
2. The main program shows one screen (green-screen title: 'Event performance
   reporting selection screen' -- see Known Gaps, the label is a carried-over text)
   with the school selection, the report date as at, the report type checkboxes and
   optional run-at date and time.
3. All input is validated on screen; errors are shown in a red/blue message line and
   the screen is kept until the selections are complete.
4. On acceptance, the single school selection (if any) is written to the work file,
   and the controller obtains the batch job queue name from a system option
   (option 8228 via program MENU16).
5. The controller submits a batch job that calls program **SPM013JQ** with the
   report date as at, the two report selections, the school-selection flag and the
   work-file member name. If a run-at date and time were entered, the job is
   scheduled for that date/time; otherwise it is submitted immediately.
6. The controller calls program MSGJOBQ (parameter 'SPM013JQ'), a job-queue status
   message display, then releases all file overrides and ends.

The interactive screen is titled "School Deposit Listing" and offers two report
types: "1. Details By School, Student #" and "2. Summary By School". The command
hints shown on screen are "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 04 =
Multi Course Unit" and "Cmd 07 = Accept Selections" (only Cmd 01 and Cmd 02 are
actioned by the program -- see Known Gaps).

## 2. How to Access This Module

- Menu option S653 "School Deposit Listing" calls controller program **SPM012CL**.
- The controller does NOT call any program-level authorisation program (no SGM580,
  no GETUSR in the staged CLP) -- access to the entry point is enforced by the
  calling menu and by IBM i object authority. This deviates from the common
  SGM580 pattern used by sibling listing modules and is flagged in Section 9.
- School-level authorisation IS enforced inside the main program: when a specific
  school number is entered, the signed-in user's authority for that school is checked
  by program SGM527 (user-school access pair in the user-school access file, or
  "chain" sales-team/staff access to an active school).
- On entry, the controller creates a temporary work-file member (programs MBRGET and
  ADDMBR against file WRKDLC) and overrides the file to that member. On cancel, the
  member is removed (program ZAPMBR).

| Menu | Option | Called Program |
|---|---|---|
| S653 | School Deposit Listing | SPM012CL |

## 3. User Stories

The full user stories are in `SPM012-User-Stories.md`. Summary:

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the School Deposit Listing module | P0 | BR-001, BR-012 |
| US-002 | Be protected from schools I am not authorised for | P0 | BR-003 |
| US-003 | Request the listing for a single school | P0 | BR-002, BR-004, BR-010 |
| US-004 | Request the listing for several schools at once | P1 | BR-002, BR-010 |
| US-005 | Request the listing for all schools | P1 | BR-002 |
| US-006 | Choose the report types and the report date as at | P0 | BR-005, BR-006 |
| US-007 | Run the listing immediately | P0 | BR-007, BR-011 |
| US-008 | Schedule the listing for a later date and time | P1 | BR-007, BR-008, BR-011 |
| US-009 | Cancel without submitting anything | P0 | BR-009, BR-012 |
| US-010 | Get confirmation that the batch job was submitted | P1 | BR-011 |

## 4. Business Rules

### BR-001: The listing is produced by a batch job, not on screen
The interactive session only collects and validates the selections. The print is
performed by a separate batch program (SPM013JQ) submitted to a batch job queue.
Source: SPM012CL.CLP (SBMJOB CALL PGM(SPM013JQ)), SPM012.RPG (no print file open).

### BR-002: School scope is one of -- one school, several schools, or all schools
The user may enter one school number (which is then validated), may use the
"Multi School" command to pick one or more schools from a selection subfile, or may
leave the school field blank to request all schools. The choice is passed to the
batch job as a single flag: "specific/multi schools" (the chosen schools travel in
the temporary work file) or "all schools" (no work-file entries needed).
Source: SPM012.RPG (screen loop, CHKSTR, WRTDTA); SPM012CL.CLP (parameter list).

### BR-003: A specific school can only be requested if the user is authorised for it
When a school number is entered, the program checks the signed-in user's authority
for that school via program SGM527. Authority exists when the user-school pair is
present in the user-school access file, or when the user holds "chain"
(sales-team/staff) access and the school is active for that business. If the check
does not pass, the module rejects the school with the message "You are not
authorised to access this school." A blank (all-schools) selection does not trigger
this per-school check in the staged source.
Source: SPM012.RPG CHKSTR (SGM527 call and result check); SGM527.rpg (SCHUAL chain,
MKTSLP chain-access loop, TBLSTX active flag).

### BR-004: An entered school number must exist in the school master
An entered school number is looked up in the school (store) master table. If it is
not found, the module rejects it with "School selected does not exist."
Source: SPM012.RPG CHKSTR (lookup of the entered school number in the school
master; not-found error).

### BR-005: At least one report type must be selected, with 'X' only
Two report types are offered: "1. Details By School, Student #" and "2. Summary By
School". At least one of the two boxes must contain 'X'; otherwise the selection is
rejected with "At least one report must be selected." (The error text "Please use
'X' only" exists in the program's message table but is not triggered by any active
code path.)
Source: SPM012.RPG (report-selection check; ERR message table 03 and 04).

### BR-006: The report date as at is mandatory and must be a valid date
The "Report Date As At" field defaults to the current date. It may not be blank,
must be a valid calendar date (day/month/year), and must fall within the permitted
year range maintained by the system date-range validator (DAT506).
Source: SPM012.RPG (defaulting in INIT; blank check; SGM525 calendar check; DAT506
year-range check).

### BR-007: Running immediately is the default; a run-at date must not be in the past
If both the run-at date and run-at time are blank, the batch job is submitted
immediately. If a run-at date is entered, it must be a valid date, must be within
the permitted year range, and may not be before the current date. A run-at date
without a time is rejected.
Source: SPM012.RPG (schedule validation block); SPM012CL.CLP (scheduled SBMJOB with
SCDDATE/SCDTIME only when the run-at date is non-zero).

### BR-008: The run-at time must be valid and, for today, in the future
When a run-at date is entered, the run-at time must be entered too (a time of zero
is rejected when a date is present). The time must be a valid HH:MM:SS value between
00:00:00 and 23:59:59 (minutes and seconds each 0-59). If the run-at date is the
current date, the run-at time must not be earlier than the current system time.
Source: SPM012.RPG (run-at time validation block, including comparison against the
system time).

### BR-009: A temporary work-file member is created up front and cleaned up on cancel
Before the screen is shown, the controller allocates a new member in the temporary
work file WRKDLC (next available name via MBRGET, member added via ADDMBR, file
overridden to that member). If the user cancels, the controller deletes the member
(ZAPMBR) and leaves without submitting any job. On acceptance the member survives
and its name is passed to the batch job, which uses it to read the selected schools.
Source: SPM012CL.CLP (MBRGET / ADDMBR / OVRDBF / ZAPMBR / parameter passing).

### BR-010: The selected school(s) are stored in the temporary work file
For a single entered school, the school number is written into the work file keyed
by store/school number, but only if that number is not already present (no
duplicates). For a multi-school selection, the schools are written by the selection
subfile (SST632) itself; the main program adds nothing in that mode.
Source: SPM012.RPG WRTDTA; SST632.rpg (per staged README: writes selected stores to
WRKDLC multi-member).

### BR-011: The batch job queue comes from a system option, and submission is confirmed
The controller reads system option 8228 via program MENU16 to obtain the job queue
name, submits the job under the name SPM013JQ, and then displays the job-queue
status message (program MSGJOBQ, parameter 'SPM013JQ').
Source: SPM012CL.CLP (CHGVAR 8228, MENU16, SBMJOB, MSGJOBQ).

### BR-012: Return (Cmd 01) cancels the whole run
Pressing the Return command key (Cmd 01) abandons the selections: the program
returns a cancel code, the controller removes the temporary work-file member,
releases file overrides and ends without submitting a job.
Source: SPM012.RPG (command-key 01 handling, cancel code set); SPM012CL.CLP (cancel
code test, ZAPMBR, early exit).

## 5. Process Flow

1. Menu S653 calls the controller. The controller obtains the next work-file member
   name, adds the member to the temporary work file, and overrides the file to that
   member.
2. The controller calls the main program, which loads the system control record,
   resolves the signed-in user's profile, initialises defaults (report date as at =
   today, screen date/time shown) and displays the selection screen.
3. On screen, the user may: press Cmd 01 (cancel); press Cmd 02 to open the
   multi-school selection subfile; or enter/confirm the school number, the report
   date as at, the report type boxes and the optional run-at date/time.
4. Every screen accept re-runs validation: school existence and authority, report
   date as at (mandatory, valid calendar date, year range), at least one report
   type, and the run-at date/time rules. Any failure shows the corresponding error
   message and re-displays the screen.
5. When validation passes, the single-school selection (if any) is written to the
   work file and an acceptance code is returned to the controller.
6. The controller determines the job queue (system option 8228), then either
   schedules the batch job SPM013JQ at the run-at date/time (when a run-at date was
   entered) or submits it immediately.
7. The controller shows the job-queue status message, releases all file overrides
   and ends.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S653 School Deposit Listing] --> B[Controller allocates temp work file member]
    B --> C[Selection screen: school, report date as at, report types, run at date and time]
    C --> D{Command key 01 Return}
    D -->|yes| E[Cancel: work file member removed, no job submitted]
    D -->|no| F{Command key 02 Multi School}
    F -->|yes| G[Multi-school selection subfile SST632, selections written to work file]
    G --> C
    F -->|no| H{Validate selections}
    H -->|error| I[Show error message, screen stays open]
    I --> C
    H -->|all valid| J[Single school written to work file if any, accept returned]
    J --> K{Run at date entered}
    K -->|no| L[Submit batch job SPM013JQ immediately]
    K -->|yes| M[Schedule batch job SPM013JQ at run at date and time]
    L --> N[Show job queue status message, release overrides, end]
    M --> N
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Entered school number exists in the school master | School number | "School selected does not exist." -- screen kept open |
| User is authorised for the entered school (SGM527) | School number + signed-in user | "You are not authorised to access this school." -- screen kept open |
| Report date as at is not blank | Report date as at | "Report date as at must not be blank !" -- screen kept open |
| Report date as at is a valid calendar date (DD/MM/YYYY) | Report date as at | "Report date as at must be in YYYYMM format." (message text as in source) -- screen kept open |
| Report date as at is within the permitted year range | Report date as at | Validator-supplied message -- screen kept open |
| At least one report type marked 'X' | Report type boxes 1 and 2 | "At least one report must be selected." -- screen kept open |
| Run-at date is present whenever run-at time is present | Run-at date | "Invalid Run at Date entered." -- screen kept open |
| Run-at date is a valid date within the year range | Run-at date | "Invalid Run at Date entered." or validator-supplied message -- screen kept open |
| Run-at date is not before the current date | Run-at date | "Run at Date cannot be before Current Date." -- screen kept open |
| Run-at time is not zero when a run-at date is entered | Run-at time | "Run at Time can only be 0 if the Run at Date is blank." -- screen kept open |
| Run-at time is a valid HH:MM:SS (00:00:00-23:59:59) | Run-at time | "Invalid Run at Time entered." -- screen kept open |
| Run-at time is not in the past when the run-at date is today | Run-at time vs system time | "Invalid Run at Time entered." -- screen kept open |

Note: the acceptance gate that blocks the screen while any validation error is
active is a computed indicator (KG) referenced in the source; its exact composition
(indicator definition) is not present in the staged member, so the precise set of
blocking conditions is taken from the control flow. See Known Gaps.

## 7. Data Entities

Business entities touched by this module (physical names in parentheses):

| Business Entity | Physical File | Role in this module |
|---|---|---|
| School (store) master | TBLSTR | Existence check and name display for an entered school number |
| User menu profile | MENUPRF | Resolves the signed-in user's profile key for the authority check |
| System control record | MENUCTL | Supplies the screen system name and control text (single record) |
| User-school access | SCHUAL | Authority pairs (user, school) used by SGM527 -- not opened directly by this program (its file reference is commented out) |
| Sales team / staff access | MKTSLP | "Chain" access used by SGM527 -- file definition not staged |
| School activity | TBLSTX | Active-school flag used by SGM527 and the multi-select subfile -- file definition not staged |
| Temporary work selection | WRKDLC | Temporary file holding the selected schools for the batch job |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Next available work-file member name (controller) | Available (JDA source staged) |
| ADDMBR | Add member to the temporary work file (controller) | Available (JDA source staged) |
| ZAPMBR | Delete the work-file member on cancel (controller) | Available (JDA source staged) |
| SPM012 | Main selection/validation program (controller) | Available (SCSRC, staged) |
| MENU16 | Read system option 8228 -- batch job queue name (controller) | Available (staged) |
| MSGJOBQ | Job-queue status message display (controller) | Available (CTLSRC) |
| SPM013JQ | Batch report job that prints the deposit listing (controller) | Not found -- no staged source |
| SST632 | Multi-school selection subfile (main program) | Available (staged, real content) |
| SGM527 | School access authority check (main program) | Available (CTLSRC, staged) |
| DATE10 | System date with century for screen display (main program) | Available (CTLSRC) |
| DAT507 | Date format conversion DMY to YMD (main program) | Available (CTLSRC) |
| SGM525 | Calendar-date validity check for report date as at (main program) | Available (CTLSRC, staged) |
| DAT506 | Permitted year-range check (main program) | Available (CTLSRC, staged) |
| DAT505 | Century/date derivation for run-at date (main program) | Available (CTLSRC, staged) |
| IDATE | System-date check for run-at date (main program) | Available (CTLSRC, staged) |
| DATCHG | Date format conversion SYS to YMD (main program) | Not found -- staged as 3-line placeholder only |
| DATGET | Retrieve system date (main program) | Not found -- staged as 3-line placeholder only |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| SPM012FM | Selection screen (display file) | Available (staged) |
| MENUCTL | System control record (single record) | Available (definition staged) |
| MENUPRF | User menu profile lookup by user ID | Available (definition staged) |
| TBLSTR | School (store) master lookup | Available (definition staged) |
| WRKDLC | Temporary work file for selected schools | Available (definition staged) |
| SCHUAL | User-school access pairs (used by SGM527; direct reference in this program is commented out) | Available (definition staged) |
| MKTSLP | Sales team/staff access (used by SGM527) | Not found |
| TBLSTX | School activity flag (used by SGM527, SST632) | Not found |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | Menu authority + IBM i object authority | The staged CLP performs NO program-level authorisation call (no SGM580, no GETUSR). This deviates from the family pattern and is flagged below. |
| Enter a specific school number | User-school authority via SGM527 | Passes when the user-school pair exists in the user-school access file (SCHUAL) or when the user has chain (sales-team/staff) access and the school is active. Users without a menu-profile record (MENUPRF) fail this check for any specific school. |
| Select multi-school | Per-school authority inside SST632 | The staged SST632 checks the active-school flag and calls SGM527 itself. |
| Leave the school field blank (all schools) | None in the staged interactive source | No per-school authority check runs for the all-schools selection in SPM012. Whether the batch job restricts output by user authority cannot be determined from source code (SPM013JQ not staged) -- see Known Gaps. |

**Risk note:** The absence of a CLP-level authorisation check (SGM580/GETUSR)
combined with the unchecked all-schools path means the effective boundary for an
"all schools" listing depends on menu access and on the (unprovable) behaviour of
the batch job. This should be reviewed with the business owner.

## 10. Error Messages

Messages are quoted verbatim from the source message table (ERR 01-10) of SPM012.RPG.

| Message (verbatim) | When Shown |
|---|---|
| School selected does not exist. | An entered school number is not found in the school master |
| You are not authorised to access this school. | SGM527 does not confirm the user's authority for the entered school |
| At least one report must be selected. | Neither report type box contains 'X' |
| Please use 'X' only | Defined in the message table but not triggered by any active code path |
| Invalid Run at Date entered. | Run-at date missing while a run-at time is present, or run-at date invalid |
| Run at Date cannot be before Current Date. | Run-at date earlier than today |
| Run at Time can only be 0 if the Run at Date is blank. | Run-at time zero while a run-at date is present |
| Invalid Run at Time entered. | Run-at time out of range, minutes/seconds out of range, or in the past for today |
| Report date as at must not be blank ! | Report date as at left blank |
| Report date as at must be in YYYYMM format. | Report date as at fails the calendar-date check. Note: the validation actually performed is a DD/MM/YYYY calendar check (SGM525); the "YYYYMM" wording in the message is carried over and is inconsistent with the check. |

Additionally, the year-range validator (DAT506) can supply its own message text for
the report date as at and for the run-at date.

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report not staged | SPM013JQ has no staged source. The content, layout, sort order and any per-user restriction of the two printed reports (Details By School Student #, Summary By School) are: Unable to determine from source code. | US-007, US-008 |
| All-schools path has no visible access check | Leaving the school field blank does not run the per-school authority check in the staged interactive program. Any restriction of an all-schools report to the user's authorised schools would have to happen inside SPM013JQ, which cannot be verified. | US-005 |
| Acceptance gate definition absent | The computed indicator that blocks acceptance while a validation error is active (KG) has no definition in the staged member. Its intended effect (any error keeps the screen open) is clear from control flow, but the exact indicator set is: Unable to determine from source code. | All stories |
| Profile key fields not staged | The 50-character profile key fields used for the menu-profile and authority lookups (INUSR# / ADDMENUSR) have no staged definition (the staged MENUCTL definition appears truncated, with no key). The exact key fields of the profile lookup are: Unable to determine from source code. | US-002 |
| School lookup key composition | The program looks up the school master with a two-field key (profile key + school number) while the staged school-master definition is keyed on school number alone; the effective keying in production is: Unable to determine from source code. | US-002, US-003 |
| Date utilities partially stubbed | DATGET and DATCHG are staged only as 3-line placeholders; their exact behaviour cannot be verified from staging (their intended purpose -- system date retrieval and format conversion -- is clear from the call context). | US-006, US-007, US-008 |
| Carried-over screen text | The screen definition's text label reads 'Event performance reporting selection screen', which does not match this module; and the on-screen hints "Cmd 04 = Multi Course Unit" and "Cmd 07 = Accept Selections" have no corresponding action in the staged program (acceptance happens automatically once validation passes). Cosmetic, but confusing for users. | US-001 |

## 12. Modification History (Commented-Out Code)

Verified against column 7 of the staged SPM012.RPG (0 lines with '-' in column 7;
108 lines with '*' in column 7). Markers in columns 1-5 (for example '~', 's', 'H',
'|', 'tlh--', '07046', '11012', '12012') sit on ACTIVE code lines whose column 7 is
a space; they are change markers, not comment markers.

| Change / Area | What the source shows |
|---|---|
| 110112 (TAYLH, per program header) | Added the sales-team/staff-file check for user store access: the SGM527 call in the school validation is active code (change marker '11012' in the sequence-number area). |
| 12012 | The direct user-school access file reference (SCHUAL) in the file specifications is commented out (column 7 = '*'), and the old inline access-check block inside the school validation (chain to SCHUAL and related branches) is commented out -- replaced by the SGM527 call. |
| Work-write subroutine, block of 16 lines | A commented-out block (column 7 = '*') containing the old logic that would have walked the school master and the user-school access file to write multiple schools into the work file. Superseded by the current single-school write / multi-select subfile approach. |
| Single line | One commented-out line that cleared the screen error message after a report-selection error (column 7 = '*'). |
| 'tlh--' / '07046' markers | Active lines carrying personal change markers (the "no school entered" branch that sets the all-schools flag). |

No commented-out code was silently ignored; nothing in the program is disabled by
a '-' comment.

## 13. Considerations for Modernisation

1. Reintroduce a consistent entry-point authorisation (the family SGM580 pattern, or
   equivalent) in the controller, and decide explicitly how an "all schools" listing
   should be restricted to the user's authorised schools (enforced in the batch job
   or on the selection screen).
2. Stage SPM013JQ (and its report file) so the report content, layout and any
   security behaviour can be documented and tested.
3. Restore the missing indicator specification (KG) or replace the computed
   indicator gate with explicit validation-result handling; this removes the need to
   infer the acceptance gate from control flow.
4. Replace the 1990s-style temporary work-file hand-off (MBRGET/ADDMBR/OVRDBF/
   ZAPMBR plus a member name passed to a batch job) with a parameter file or a
   proper application-owned selection table, and guarantee cleanup on abnormal
   termination as well as on cancel.
5. Fix the carried-over screen label ('Event performance reporting selection
   screen') and remove or implement the dead command-key hints (Cmd 04, Cmd 07);
   align the "YYYYMM" error wording with the actual DD/MM/YYYY date validation.
6. Stage or document the date utility stubs (DATGET, DATCHG) and the MKTSLP /
   TBLSTX file definitions so the authority chain is fully traceable.
7. Consolidate the two report types (details and summary) into a single modern
   reporting service with explicit scoping parameters (school list, as-at date,
   report flags) and standard job-queue selection.
