# Approval Of Tchr Leave Application
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Approval
Teacher Leave Application module (STC823) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**Staged source references:** STC823.RPG, STC823FM.DSPF (record formats SCRN1, SCRN2,
SCRN3) -- confirmed from local read of 01_SOURCE_FILE\STC823_Approval_Teacher_Leave_Application\.
There is no CLP for this module.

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

The Approval Teacher Leave Application module lets an authorised approver review the list
of teacher leave applications whose class relief is still waiting to be confirmed, and
approve the selected applications. The pending list is built from class relief records
whose status is "waiting" (status code W), restricted to schools the user is authorised
for and to applications whose leave application date falls inside a configurable approval
window. The approver marks one or more list rows with an "X" and presses Cmd07 to approve
them. The module itself makes no data changes -- every approval is delegated to the
per-application approval program (STC719), which is called once for each selected
application.

| Property | Value |
|---|---|
| Module Name | Approval Teacher Leave Application |
| Primary Program | STC823 |
| Controller | None -- no CLP wrapper; called directly from the menu/job |
| Screen File | STC823FM |
| DDS Record Formats | SCRN1 (control + filter entries), SCRN2 (pending applications subfile), SCRN3 (footer) |
| Primary Database Files | STCAPL (teacher leave application), STCRELL (class relief records, via logical STCRELL1) |
| Reference Files | STCMST (teacher master), OPTIONS (system option 8307), MENUPRF (user number), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher Leave / Class Relief |

---

## 2. How to Access This Module

This module has no CLP wrapper. It is called directly from the menu (the exact menu option
number is Unable to determine from source code); authorisation is enforced by the calling
menu and by IBM i object authority. No school-user authentication gate (such as the one
used by other modules in this system) runs inside this module.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the teacher leave / class relief menu area |
| 3 | Select the Approval Teacher Leave Application option |
| 4 | The module resolves the user's registered user number from the user preference record for that profile (if the profile has no preference record, the module continues with a zero user number) |
| 5 | The Approve Teacher Leave Application screen opens with the pending list |

---

## 3. User Stories

Full stories with acceptance criteria are in `STC823-User-Stories.md`.

1. US-001 -- Open the Approval Teacher Leave Application screen
2. US-002 -- See only applications from schools I am authorised for
3. US-003 -- Browse the pending leave applications list
4. US-004 -- Filter the pending list by teacher
5. US-005 -- Filter the pending list from a specific application number
6. US-006 -- Approve the selected leave applications

---

## 4. Business Rules

### BR-001: No Program-Level Access Gate (No CLP)

**Rule:** No CLP wrapper exists for this module. It is called directly from the menu/job;
authorisation is enforced by the calling menu and by IBM i object authority. There is no
school-user check (SGM580 or equivalent) inside the program.

Source: No CLP staged in 01_SOURCE_FILE\STC823_Approval_Teacher_Leave_Application\; STC823.RPG has no *ENTRY PLIST (takes no parameters).

### BR-002: User Number Resolved From the IBM i Profile

**Rule:** At start-up the module looks up the user preference record keyed by the IBM i
user profile name of the person running it, and uses the stored user number for all
subsequent processing (school-authority checks and the approval calls). If the profile has
no user preference record, the module continues with a user number of zero.

Source: STC823.RPG lines 44-46 -- CHAIN MENUPRF by USERID; if not found (indicator 97) INUSR# is set to 0.

### BR-003: School Authorisation Filter

**Rule:** The pending list is restricted to applications from schools the running user is
authorised for. For every candidate record the module asks the shared school-authority
check (SGM527) whether the user number may access the record's school; records for
unauthorised schools are silently excluded from the list.

Source: STC823.RPG lines 231-239 -- per-record CALL SGM527 with user number and the record's school number; record skipped when the returned flag is not 'Y'.

### BR-004: Approval Date Window From System Option 8307

**Rule:** Only leave applications applied on or after the "earliest leave application date
for approval" are listed. That date is computed as the current system date minus the number
of days held in system option 8307 ("max # of days relief after leave applied date"). If
option 8307 is not set up, the window is zero days, i.e. only applications applied today
are eligible. The computed earliest date is shown on the screen in day/month/year format.

Source: STC823.RPG lines 66-96 (CHAIN OPTIONS 8307, default 0; GETDAT, DATE05 subtraction, DAT505 century, DAT507 to year-first form) and lines 217-219 (records with application date earlier than the computed date are skipped).

### BR-005: Teacher Filter With Two-Stage Validation

**Rule:** If the approver enters a teacher number, the module first checks that the
teacher exists in the Teacher Master file and that the teacher has at least one leave
application on record; either failure stops processing and shows an error (the screen
re-displays). When both checks pass, the teacher's full name is shown on the screen and
the list is restricted to that teacher's applications. Leaving the teacher field blank
(0) lists all teachers.

Source: STC823.RPG lines 119-142 -- CHAIN STCMST (error ERR,3 if not found), CHAIN STCAPLL1 (error ERR,2 if not found), name built via SST508; filter at lines 221-224 (record skipped unless its teacher number equals the entered one).

### BR-006: From-Application-Number Filter Overrides the Teacher Filter

**Rule:** The screen offers two alternative filters, labelled "Teacher# ... Or ... From
Application#". If a From Application# is entered, the list is restricted to applications
with a number strictly greater than the entered number, and the teacher filter is
cleared and ignored (the teacher name display is suppressed).

Source: STC823.RPG lines 144-147 (when INCDE is not zero the teacher name is blanked and the teacher number is set to 0) and lines 226-229 (record skipped unless its application number is greater than the entered number); STC823FM.DSPF row 4 literals 'Or' (col 50) and 'From Application#:' (col 53).

### BR-007: Pending List Source Is Class Relief Records With Status W

**Rule:** The list shown to the approver is built from class relief records whose status
field holds the code W ("waiting"). Only these waiting records are candidates for
approval in this module. (The meaning of the individual status codes beyond W is Unable
to determine from source code.)

Source: STC823.RPG line 202 (status field initialised to 'W' before SETLL) and lines 204-213 (SETLL / READE on STCRELL1).

### BR-008: Every Listed Record Must Have a Matching Leave Application

**Rule:** A class relief record is listed only if its application number can be matched to
an actual leave application record. Relief records whose application no longer exists (for
example after voiding) are skipped silently.

Source: STC823.RPG lines 241-242 -- CHAIN STCAPL by application number; record skipped when not found.

### BR-009: Approval Is Explicit, Per Selected Record

**Rule:** Nothing is approved automatically. The approver marks individual list rows with
an "X" and presses Cmd07 (Accept). For each marked row the module calls the
per-application approval program (STC719) in list order, passing the user number and the
application number. Rows without an "X" are not touched. If no row is marked, or the
list is empty, pressing Cmd07 simply re-displays the screen.

Source: STC823.RPG lines 163-179 -- subfile control read; for each record with selection flag 'X', CALL STC719 with user number and the row's application number.

### BR-010: Pending List Is Refreshed After an Approval Pass

**Rule:** After a Cmd07 approval pass the module resets its internal collection and
re-loads the pending list using the same filters that were in force. Applications whose
relief status is no longer waiting drop off the list on the next display.

Source: STC823.RPG lines 181-186 -- reset of counter fields and re-run of the subfile-load routine before returning to the screen.

### BR-011: Screen Shows System Date, Time, and the Computed Earliest Date

**Rule:** The screen header shows the current date and time, and the "Earliest Leave
Application Date For Approval" value (see BR-004) is displayed in day/month/year format in
pink above the list.

Source: STC823FM.DSPF -- 'Date:' (row 1 col 65), date field (row 1 col 71), 'Time:' (row 2 col 65), time (row 2 col 71), 'Earliest Leave Application Date For Approval:' (row 5 col 2) with the date field at row 5 col 49.

### BR-012: Dates Stored Year-Month-Day, Displayed Day-Month-Year

**Rule:** All dates are stored internally as 8-digit year-month-day numeric values. The
display fields (leave start date, leave end date, earliest approval date) are converted to
day-month-year order at display time by shared date utility programs.

Source: STC823.RPG lines 51-59 (screen date converted for storage) and lines 270-283 (per-record DAT507 YMD to DMY conversion for the two display dates).

### BR-013: This Module Makes No Data Changes Itself

**Rule:** STC823 opens its database files read-only. It does not create, update, or delete
any record. All approval side effects (application status, relief status, and anything
else the approval does) are performed inside the called program STC719.

Source: STC823.RPG F-specs -- STCAPL, STCRELL1, STCMST, MENUPRF opened without update; STC823.RPG contains no WRITER/UPDATR/DELET/CHG operations against these files.

### BR-014: Pending List Pages at 13 Rows With Roll Keys

**Rule:** The pending list displays 13 rows per page; the user pages forward and backward
with the Roll-Up and Roll-Down keys. The footer prompts "Roll Keys to Page".

Source: STC823FM.DSPF -- SCRN1 SFLSIZ(0014) SFLPAG(0013); SCRN3 literal 'Roll Keys to Page' (row 23 col 63).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - module opened directly from menu, no CLP gate] --> B[Resolve user number from user preference record]
    B --> C[Get system date and time]
    C --> D[Read system option 8307 - max days relief after leave applied date]
    D --> E[Compute earliest leave application date for approval]
    E --> F[Display Approve Teacher Leave Application screen]
    F --> G{User action}
    G -->|Cmd01 Return| H[Exit to menu]
    G -->|Teacher# entered| I{Teacher in Teacher Master and has leave applications}
    I -->|No| J[Show error message and redisplay screen]
    J --> F
    I -->|Yes| K[Read class relief records with status waiting]
    G -->|From Application# entered or Roll keys| K
    K --> L[Filter by earliest date, teacher, application number, authorised schools]
    L --> M[Display one page of matching applications]
    M --> G
    G -->|Cmd07 Accept| N{Any list row marked X}
    N -->|None| F
    N -->|One or more| O[For each X row call approval program STC719 with user number and application number]
    O --> P[Refresh pending list with the same filters]
    P --> F
```

**Figure 1:** STC823 Approval Teacher Leave Application -- main process flow.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher# | Teacher must exist in the Teacher Master file | Error "Teacher is not exist, please check !" shown; screen re-displays with Teacher# highlighted |
| V-002 | SCRN1 | Teacher# | Teacher must have at least one leave application record | Error "Teacher record not found, please check !" shown; screen re-displays with Teacher# highlighted |
| V-003 | SCRN1 | From Application# | (No validation performed; any entered value is used as a greater-than boundary) | -- |
| V-004 | SCRN1 | Cmd07 with no "X" rows | Nothing to approve | No error; screen simply re-displays |

---

## 7. Data Entities

### Teacher Leave Application (STCAPL)

**Purpose:** One record per teacher leave application. Referenced (read-only) in this
module: the pending list links class relief records back to their application, and the
teacher filter checks that the teacher has applications on record.

| Business Field Name | Description | Rule |
|---|---|---|
| Application Number | Unique number of the leave application | Shown on each list row; used as the key to the approval program |
| Teacher Number | The applying teacher | Part of the teacher filter |
| Leave Type | 2-character leave type code | Shown in the "Type" column (code only -- description not shown) |
| Leave Start Date / Leave End Date | Leave period (stored year-month-day) | Converted to day-month-year for display |
| Start Time | Lesson start time | Shown in the "Start Time" column |
| Total Hours | Total hours for the leave | Shown in red in the "Total Hours" column |

Other fields of this file: Unable to determine from source code (physical file source not
staged; only the fields referenced by this module are documented).

### Class Relief Record (STCRELL, read via logical file STCRELL1)

**Purpose:** Records created for each class affected by a teacher's leave; this module
reads only the records still waiting for relief confirmation and uses them as the pending
approval list.

| Business Field Name | Description | Rule |
|---|---|---|
| Status | Life-cycle status of the relief record | Only status W (waiting) is listed by this module |
| Leave Application Date | Date the related leave was applied | Must be on or after the computed earliest approval date (BR-004) |
| Application Number | Link to the parent leave application | Must match an existing leave application (BR-008) |
| Relief Teacher Number | The proposed relief teacher | Filtered by the Teacher# entry (BR-005) |
| School Number | School of the affected class | Must be a school the user is authorised for (BR-003) |

The full key structure of the file: Unable to determine from source code (physical file
source not staged). The logical file used by this module is accessed from status 'W'
onward, which implies its first key field is the status.

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module: validates the entered teacher
number and resolves the teacher's display name (first, middle/last, last/maiden name
combined by the name-concatenation utility).

| Business Field Name | Description |
|---|---|
| Teacher Number | Unique identifier; key of the file |
| First Name / Middle or Last Name / Last or Maiden Name | Name parts combined for display |

### System Option (OPTIONS)

**Purpose:** System-wide numeric options. This module reads option 8307 ("max # of days
relief after leave applied date") to compute the approval date window.

| Business Field Name | Description |
|---|---|
| Option Number (8307) | The option key |
| Numeric Value | Number of days back from today to compute the earliest approval date |

### User Preference (MENUPRF)

**Purpose:** Maps each IBM i user profile to a registered user number. Chained once at
start-up to resolve who is running the module (BR-002).

| Business Field Name | Description |
|---|---|
| User Profile | IBM i profile name; key of the file |
| User Number | Registered user number used for school-authority checks and approvals |

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and the footer title text shown on the
screen. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC719 | Per-application approval -- called once for each "X"-selected application (user number, application number) | Not found (searched all staged BIBASSRC sources; see Known Gaps) |
| SGM527 | School access-authority check per candidate record | Available |
| SST508 | Concatenate the three teacher name parts into one display string | Available |
| DAT508 | Retrieve the current screen date with century | Available |
| DAT507 | Date format conversion (year-month-day to day-month-year and vice versa) | Available (CTLSRC) |
| GETDAT | Retrieve the current 6-digit system date | Available |
| DATE05 | Date subtraction (days back from the system date) | Available (CTLSRC) |
| DAT505 | Add century to a 6-digit date to produce an 8-digit date | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCAPL | Read (chain) | Leave application; also via logical file STCAPLL1 (teacher number key) for the teacher filter check |
| STCRELL | Read (sequential from status W) | Via logical file STCRELL1; source of the pending list |
| STCMST | Read (chain) | Teacher validation and name resolution |
| OPTIONS | Read (chain 8307) | Approval window in days |
| MENUPRF | Read (chain by profile) | User number resolution |
| MENUCTL | Read (chain 1) | Screen header/footer text |
| STC823FM | Read/Write (display) | SCRN1 control, SCRN2 subfile, SCRN3 footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None inside the module -- no CLP wrapper; called directly from the menu/job; authorisation enforced by the calling menu and IBM i object authority |
| School-level scoping | Every candidate record is checked against the user's authorised schools via SGM527; unauthorised schools are excluded from the list |
| User number fallback | If the IBM i profile has no user preference record, processing continues with user number 0 -- the school-authority check then determines what (if anything) is visible |
| Record locking | None in this module; all files are opened read-only |
| Audit trail | No audit fields are written by this module; any audit recording happens inside STC719 (Unable to determine from source code -- STC719 source not available) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 60 characters
each); three are defined and one of those is never referenced.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Leave Application# not exist, please check !" | Defined but NOT referenced anywhere in the active code of STC823 (likely carried over from a sibling module) | -- |
| ERR,2 | "Teacher record not found, please check !" | A teacher number was entered and the teacher has no leave application record | SCRN1, error line (row 21); Teacher# field highlighted |
| ERR,3 | "Teacher is not exist, please check !" | A teacher number was entered and the teacher is not in the Teacher Master file | SCRN1, error line (row 21); Teacher# field highlighted |

> **Note:** ERR,2 and ERR,3 contain the non-standard wording "not exist" (instead of "does
> not exist"). This is preserved verbatim as it appears in the source code and in the
> running system. The numbering is also unusual: the Teacher Master failure shows ERR,3
> while the leave-application failure shows ERR,2.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No program-level authorisation | The module has no CLP and no school-user authentication gate of its own. Anyone able to launch the program can at least open the screen; only the SGM527 school filter and IBM i object authority limit what they see. Other modules in this system gate on SGM580. | BR-001 |
| User number falls back to zero | If the IBM i profile is not registered in the user preference file, the module continues with user number 0. What a zero user number can see depends entirely on SGM527's behaviour for that value -- Unable to determine from source code (SGM527 logic for user 0 not traced here). | BR-002 |
| Approval program STC719 source not available | All approval side effects (status changes, audit, downstream effects) happen inside STC719, whose source was not found in the staged BIBASSRC sources. The business effect of pressing Cmd07 cannot be fully documented until STC719 is reviewed. | BR-009, BR-013 |
| Unused error message | ERR,1 ("Leave Application# not exist, please check !") is defined but never raised by the active code. A maintenance risk: the message exists but cannot be triggered. | -- |
| Leave type shown as code only | The list shows the 2-character leave type code but no description (no leave type master lookup in this program). Approvers must know the codes. | BR-009 |
| Date window defaults to zero days | If system option 8307 is missing, only applications applied on the current day can be approved from this module. The option must be maintained for the module to be usable. | BR-004 |
| Physical file definitions not staged | STCAPL and STCRELL physical file sources are not in the staging area; field lists in this document are derived from program usage only. | -- |
| Commented-out Cmd02 handler | The DSPF still declares a Cmd02 (change on screen) key, but the corresponding handler in the program is commented out (modification stamp 120918). Pressing Cmd02 has no effect. | -- |

---

## 12. Considerations for Modernisation

1. **Add a standard entry gate.** Introduce the usual school-user authentication (as used
   by other modules in this system, e.g. the SGM580 gate) so that access control does not
   depend on the calling menu alone.

2. **Make the zero-user fallback explicit.** If the user profile is not registered, the
   module currently continues with user number 0. A modern design should reject or
   clearly flag unregistered profiles.

3. **Show leave type descriptions.** Resolve the 2-character leave type code to its
   description (leave type master) so approvers do not need to memorise codes.

4. **Document or recover STC719.** The entire approval effect lives in a program whose
   source was not found in the source library. Migration requires its behaviour to be
   fully specified.

5. **Remove the dead error message.** ERR,1 is defined but never used; remove it or
   restore its intended use during modernisation.

6. **Replace shared date utilities with built-in date handling.** The start-up date
   computation chains five utility programs (DAT508, DAT507, GETDAT, DATE05, DAT505).
   Modern RPG date built-ins would remove this dependency chain.

7. **Add an approval confirmation.** Approvals run in list order with no per-record
   confirmation and no summary of what was approved before the list refreshes. A
   confirmation step plus an "approved" feedback list would reduce the risk of
   accidental approvals.

---

*End of STC823 Business Rules Wiki (Business View v2.0)*
*Source files: STC823.RPG (306 lines), STC823FM.DSPF (108 lines) -- 01_SOURCE_FILE\STC823_Approval_Teacher_Leave_Application\*
*Document standard: Business View v2 | December 2026*
