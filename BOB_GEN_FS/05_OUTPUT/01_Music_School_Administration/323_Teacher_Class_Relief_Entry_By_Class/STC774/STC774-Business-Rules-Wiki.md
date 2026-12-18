# Teacher Class Relief Entry By Class
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Class Relief Entry By Class module (STC774CL/STC774) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

**Staged source references:** STC774CL.CLP, STC774.RPG, STC774FM.DSPF (record formats
SCRN0 entry, SCRN1 subfile control, SCRN2 subfile, SCRN3 footer) -- confirmed from local
read of 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\.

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

The Teacher Class Relief Entry By Class module lets a school user work through all the
class relief records of one teacher leave application batch in a single session. The
user identifies the leave application (typed or searched) and optionally a single class;
the module lists every relief record of that batch that is still waiting for its relief
to be updated (status A), restricted to the user's authorised schools. The user enters
one relief teacher for the batch, selects one or more class rows with an "X", and presses
Cmd07; each selected class is then passed to the per-class relief update program (STC724)
together with a payroll flag derived from that row's "deduct pay" setting.

| Property | Value |
|---|---|
| Module Name | Teacher Class Relief Entry By Class |
| Primary Program | STC774 |
| Controller | STC774CL |
| Screen File | STC774FM |
| DDS Record Formats | SCRN0 (entry: application# + optional class#), SCRN1 (subfile control), SCRN2 (subfile rows), SCRN3 (footer) |
| Primary Database File | STCRELL5 (class relief records) -- read-only in this module |
| Reference Files | STCAPL (leave application), STCMST (teacher master), STCLVT (leave type table, opened but not used at runtime), MENUCTL, MENUPRF |
| Business Area | Music School Administration -- Teacher Leave / Class Relief |

---

## 2. How to Access This Module

This module is accessed from the teacher leave / class relief menu area (the exact menu
option number is Unable to determine from source code). Access requires a registered
school user with access level 1 or higher; the check runs silently before the screen
opens.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the teacher leave / class relief menu area |
| 3 | Select the Teacher Class Relief Entry By Class option |
| 4 | The system silently checks the school user registration and access level (minimum 1) |
| 5 | If authorised, the entry screen opens (Leave Application# + optional Class#) |
| 6 | If not authorised, the program ends silently and the user returns to the menu |

---

## 3. User Stories

Full stories with acceptance criteria are in `STC774-User-Stories.md`.

1. US-001 -- Secure access to the module
2. US-002 -- Identify the leave application batch to work on
3. US-003 -- See every class of the batch waiting for relief update
4. US-004 -- Work on a single class only
5. US-005 -- Set the relief teacher for the batch
6. US-006 -- Update the relief for the selected classes
7. US-007 -- Be protected from invalid inputs

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered school user account can open this module. The CL
controller calls the school-user authority check before showing any screen; on failure the
program ends silently with no message.

Source: STC774CL.CLP -- CALL SGM580 with 'SCH', user profile, MINLVL=1, program name 'STC774'; if the returned code is not 'OK' the program ends.

### BR-002: The User Number Is Resolved Inside the RPG Program

**Rule:** The controller calls the main program without parameters. Inside the program,
the user number is resolved by looking up the user preference record keyed by the IBM i
profile name; if the profile has no preference record, the module continues with a user
number of zero. (The controller does know the user number from the auth check, but does
not pass it down.)

Source: STC774CL.CLP -- CALL STC774 with no parameters; STC774.RPG -- CHAIN MENUPRF by USERID (cols 254-263 of the job descriptor area); if not found, user number set to 0.

### BR-003: Leave Application Number Must Not Be Blank

**Rule:** On the entry screen the Leave Application# field must be filled before the
class relief list is displayed. A blank field is rejected with an error.

Source: STC774.RPG -- after the screen read, if MAPP# = 0, ERR,1 "Leave Application# must not be BLANK." is shown and the field is highlighted.

### BR-004: The Leave Application Must Exist and Not Be Voided

**Rule:** The application number (typed or from the Cmd02 search) must exist in the leave
application file; a non-existent number is rejected. If the application's status is V
(voided), processing is refused with the voided-batch error. Both checks run on the
search path and on the typed path.

Source: STC774.RPG -- Cmd02 path: CALL STC720; CHAIN STCAPL (ERR,2 if not found); status 'V' check (ERR,4). Typed path: same two checks after the blank check.

### BR-005: Cmd02 Opens the Leave Application Search

**Rule:** Pressing Cmd02 opens the leave application search program (STC720). A selected
application number is validated (exists, not voided) and accepted on success. Cancelling
the search returns to the screen with the field unchanged and no error.

Source: STC774.RPG -- Cmd02 (KB) handler: CALL STC720 returning the application number; if 0 (cancelled) the screen re-displays.

### BR-006: Optional Class Filter Restricts the List to One Class

**Rule:** The entry screen offers an optional Class# field labelled "(Blank for all
classes)". If a class is entered it must exist within the application batch (otherwise
the error "Class # does not exist in this application batch#." is shown), and it must
have at least one relief record still waiting for update (otherwise "This class does not
have any rec waiting for relief update."). When a valid class is given, the list shows
only that class and that row is pre-selected with an "X".

Source: STC774.RPG -- class validation block (CHAIN STCRELL5 by application + class, ERR,9; scan for a status A record, ERR,3); in the subfile loader, rows for other classes are skipped and the matching row's selection flag is set to 'X'.

### BR-007: The List Shows Only Records Waiting for Relief Update (Status A)

**Rule:** The subfile is built from the class relief records of the given application
whose record status is A (waiting for relief update). Records in any other status are
skipped. (The full catalogue of record statuses is Unable to determine from source code.)

Source: STC774.RPG -- subfile loader: records whose status is not 'A' are skipped before any other check.

### BR-008: School Authorisation Filter

**Rule:** Every candidate record is checked against the user's authorised schools;
records for schools the user is not authorised for are silently excluded from the list.

Source: STC774.RPG -- subfile loader: per-record CALL SGM527 with user number and the record's school; record skipped when the returned flag is not 'Y'.

### BR-009: A Relief Teacher Must Be Specified and Must Be Valid

**Rule:** On the relief screen a relief teacher number must be entered (blank is rejected
with "Teacher# cannot be BLANK."). The teacher must exist in the teacher master ("Teacher#
is not valid."), and must still be active: if the teacher has a quit date on record that
is on or before today, the error "Teacher is no longer ACTIVE." is shown. A valid
teacher's name is displayed next to the field.

Source: STC774.RPG -- relief screen validation: WCRTC# = 0 gives ERR,5; CHAIN STCMST not found gives ERR,6; quit date not zero and on or before the current date gives ERR,7; otherwise the name is resolved via SST508.

### BR-010: The Leaving Teacher and Leave Type Are Shown From the Application

**Rule:** The relief screen displays the leaving teacher's number and full name and the
leave type code of the application, copied from the leave application record. The leave
type description that would be shown next to the code is blanked at start-up and never
filled, because the lookup against the leave type table was disabled (modification
070918) -- only the 2-character code is therefore visible.

Source: STC774.RPG -- leaving teacher number/name copied from the application (with the name via SST508); leave type code copied from the application; the leave type description is blanked and the table lookup is commented out with stamp 07098 (070918).

### BR-011: At Least One Class Must Be Selected to Proceed

**Rule:** On Cmd07 (Proceed) at least one list row must be marked "X"; otherwise the
error "Please select by 'X' the record." is shown. Any row whose selection flag holds
anything other than 'X' or blank is normalised to blank before the count, so only
deliberate 'X' marks count.

Source: STC774.RPG -- subfile scan: non-'X' selection flags are cleared and written back; the count of 'X' rows is checked and ERR,8 raised when zero.

### BR-012: Each Selected Class Is Passed to the Per-Class Relief Update

**Rule:** For every "X" row, in list order, the module calls the per-class relief update
program (STC724) passing: the user number, the application number, the row's case
sequence, the relief teacher number, a payroll flag, and a fixed selection-key value of 2.
After all rows are processed the list is re-loaded with the same filters.

Source: STC774.RPG -- per-'X'-row CALL STC724 with user number, application number, case sequence, relief teacher number, payroll flag, and selection key 2; then the subfile is re-loaded.

### BR-013: The Payroll Flag Is Derived From the Row's Deduct-Pay Setting

**Rule:** The payroll flag passed to the per-class relief update is set to 'N' when the
selected row's "deduct pay" setting is 'Y', and to 'Y' when it is anything else. (The
business meaning of this flag inside the called program is Unable to determine from
source code -- STC724 is not staged. The inverted relationship between the deduct-pay
value and the flag is exactly as the source states.)

Source: STC774.RPG -- per-'X'-row: if the row's deduct-pay field equals 'Y' the flag is set to 'N', otherwise to 'Y'; the flag is passed to STC724.

### BR-014: This Module Writes No Master Data Itself

**Rule:** STC774 opens its database files read-only. It does not create, update, or
delete any relief record; all relief update side effects happen inside the called program
STC724.

Source: STC774.RPG F-specs -- STCAPL, STCRELL5, STCMST, STCLVT, MENUPRF, MENUCTL all opened without update; no write operations in the source.

### BR-015: The List Pages at 12 Rows With Roll Keys

**Rule:** The relief list displays 12 rows per page; the user pages with the Roll keys
(the footer prompts "Roll Keys to Page"). The Cmd07 (Proceed) and Roll-Up keys are
governed by display-file indicators tied to the subfile load (the precise enable/disable
condition is Unable to determine from source code with certainty).

Source: STC774FM.DSPF -- SCRN1 SFLSIZ(0013) SFLPAG(0012), CF07 and ROLLUP(03) declared with usage indicators; SCRN3 literal 'Roll Keys to Page'.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - select module from menu] --> B{School user authority check SGM580, minimum level 1}
    B -->|Fail| C[Exit silently to menu]
    B -->|Pass| D[Display entry screen - Leave Application# and optional Class#]
    D --> E{User action}
    E -->|Cmd01 Return| F[Exit to menu]
    E -->|Cmd02 Search| G[Open leave application search STC720]
    G -->|Cancelled| D
    G -->|Selection made| H{Application exists and not voided}
    H -->|No| I[Show error and redisplay entry screen]
    I --> D
    H -->|Yes| J[Validate application number and optional class]
    E -->|Enter or Cmd07 Accept| J
    J -->|Invalid| I
    J -->|Valid, Enter only| D
    J -->|Valid, Cmd07 Accept pressed| K[Show leaving teacher, leave type code]
    K --> L[Load relief list - status A records of the batch, authorised schools, optional class filter]
    L --> M[Display relief list with leaving teacher info]
    M --> N{User action}
    N -->|Cmd01| D
    N -->|Cmd02 change on screen| L
    N -->|Enter| O{Relief teacher valid and class valid}
    O -->|No| P[Show error and redisplay relief list]
    P --> M
    O -->|Yes, Enter only| M
    O -->|Yes, Cmd07 Proceed| Q{At least one row marked X}
    Q -->|No| R[Show selection error and redisplay]
    R --> M
    Q -->|Yes| S[For each X row call per-class relief update STC724 with payroll flag from row deduct-pay setting]
    S --> L
```

**Figure 1:** STC774 Teacher Class Relief Entry By Class -- main process flow.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN0 | Leave Application# | Must not be blank | "Leave Application# must not be BLANK." |
| V-002 | SCRN0 | Leave Application# | Must exist in the leave application file | "Leave Application# is not exist, please check." |
| V-003 | SCRN0 | Leave Application# | Status must not be V (voided) | "Leave Application batch is VOIDED, not allowed to proceed." |
| V-004 | SCRN0 | Class# (if entered) | Must exist within the application batch | "Class # does not exist in this application batch#." |
| V-005 | SCRN0 | Class# (if entered) | Must have at least one relief record waiting for update | "This class does not have any rec waiting for relief update." |
| V-006 | SCRN1 | Relief Teacher# | Must not be blank | "Teacher# cannot be BLANK." |
| V-007 | SCRN1 | Relief Teacher# | Must exist in the teacher master | "Teacher# is not valid." |
| V-008 | SCRN1 | Relief Teacher# | Must not have a quit date on or before today | "Teacher is no longer ACTIVE." |
| V-009 | SCRN1 | Class# (if re-entered) | Same checks as V-004 / V-005 | Same errors as V-004 / V-005 |
| V-010 | SCRN1 | Cmd07 selection | At least one row marked 'X' | "Please select by 'X' the record." |

---

## 7. Data Entities

### Class Relief Record (STCRELL5)

**Purpose:** The central entity: one relief record per class affected by a teacher's
leave application batch. Read-only in this module; used both as the list source (status
A = waiting for relief update) and as the target of the Cmd07 per-class relief update
(which happens inside STC724).

| Business Field Name | Description | Rule |
|---|---|---|
| Record Status | Life-cycle status of the relief record | Only status A (waiting for relief update) is listed |
| Leave Application Number | Link to the parent leave application batch | Part of the lookup key together with class |
| Class Number | The affected class | Second lookup key; the optional filter field |
| Course Reference | Class identifier / course reference shown in the list | Displayed in pink |
| Day of Week | Class day-of-week code | Displayed in pink |
| Start Time / End Time | Class lesson times | Displayed in the "Str" and "End" columns |
| Leave Application Date | Date the leave was applied | Displayed in turquoise (converted to day-month-year) |
| Pay Deduction Date | Pay-related date on the record | Displayed in blue (converted to day-month-year) |
| Standard Deduction (Hours) | Hours figure shown in the "Std" column | Displayed in red |
| Deduct-Pay Flag | Per-row flag driving the payroll flag passed to STC724 | 'Y' yields payroll flag 'N'; anything else yields 'Y' |
| Case Sequence | Per-row sequence number passed to STC724 | Passed to the per-class relief update |
| School Number | School of the affected class | Must be a school the user is authorised for |

The full key structure of the file: Unable to determine from source code (physical file
source not staged). The access pattern (position by application number, then chain by
application + class) implies its first key field is the application number and a
secondary key (or the same key extended) covers application + class.

### Teacher Leave Application (STCAPL)

**Purpose:** The batch being worked on. Read-only: existence and void (status V) checks;
the leaving teacher's number, name source, and leave type code are copied from it to the
relief screen.

| Business Field Name | Description |
|---|---|
| Application Number | Unique number of the leave application (the entry field) |
| Application Status | Life-cycle status; V = voided |
| Teacher Number | The leaving teacher (shown on the relief screen) |
| Leave Type | 2-character leave type code (shown in red on the relief screen) |

Other fields: Unable to determine from source code (physical file source not staged).

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only: validates the entered relief teacher and
resolves the name parts for display (via the name-concatenation utility).

| Business Field Name | Description |
|---|---|
| Teacher Number | Unique identifier; key of the file |
| First / Middle or Last / Last or Maiden Name | Name parts combined for display |
| Quit Date | Date the teacher left the school; if present and on or before today the teacher is no longer eligible as a relief teacher |

### Leave Type Table (STCLVT)

**Purpose:** Leave type codes with descriptions. The file is opened by this module, but
the lookup that would fill the leave type description next to the code was commented out
(modification 070918); at runtime only the blank description field is displayed. The
file's structure is documented from the staged physical file source.

| Business Field Name | Description |
|---|---|
| Leave Type Code | 2-character code (the application's leave type) |
| Leave Type Description | Description text -- not populated by this module at runtime |

### System Control (MENUCTL) / User Preference (MENUPRF)

**Purpose:** MENUCTL provides the centred system name and footer title. MENUPRF maps the
IBM i profile to the user number used for the school-authority checks and the STC724
calls (0 if the profile is not registered).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (MINLVL=1) -- called by STC774CL | Available |
| STC720 | Leave application batch search popup (Cmd02; returns the application number) | Not found |
| STC724 | Per-class relief update (user number, application number, case sequence, relief teacher number, payroll flag, selection key 2) | Not found |
| SGM527 | School access-authority check per candidate record | Available |
| SST508 | Concatenate the teacher name parts into one display string | Available |
| DAT508 | Retrieve the current screen date with century | Available |
| DAT507 | Date format conversion (year-month-day to day-month-year) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCAPL | Read (chain) | Existence / void check; source of leaving teacher and leave type |
| STCRELL5 | Read (SETLL/READ/CHAIN) | Relief list source; only status A rows |
| STCMST | Read (chain) | Relief teacher validation; name resolution |
| STCLVT | Opened; lookup commented out (070918) | Leave type table -- not used at runtime |
| MENUPRF | Read (chain by profile) | User number resolution |
| MENUCTL | Read (chain 1) | Screen header/footer text |
| STC774FM | Read/Write (display) | SCRN0/SCRN1/SCRN2/SCRN3 |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC774CL with 'SCH' user type and MINLVL=1; silent exit on failure |
| School-level scoping | Every candidate relief record is checked against the user's authorised schools via SGM527; unauthorised schools are excluded from the list |
| User number fallback | If the IBM i profile has no user preference record, the module continues with user number 0 -- the school-authority check then determines what (if anything) is visible |
| Relief teacher eligibility | Quit-date check keeps separated teachers from being assigned as relief teachers |
| Record locking | None in this module; all files are opened read-only |
| Audit trail | No audit fields are written by this module; any audit recording happens inside STC724 (Unable to determine from source code -- STC724 source not available) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 70 characters
each); nine are defined and used.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Leave Application# must not be BLANK." | Leave Application# blank on entry | SCRN0, error line (row 19); field highlighted |
| ERR,2 | "Leave Application# is not exist, please check." | Application number not in the leave application file | SCRN0, error line; field highlighted |
| ERR,3 | "This class does not have any rec waiting for relief update." | Entered class has no relief record with status A | SCRN0 (row 19) / SCRN1 (row 21); Class# highlighted |
| ERR,4 | "Leave Application batch is VOIDED, not allowed to proceed." | Application status is V (voided) | SCRN0, error line; field highlighted |
| ERR,5 | "Teacher# cannot be BLANK." | Relief Teacher# blank on the relief screen | SCRN1, error line (row 21); field highlighted |
| ERR,6 | "Teacher# is not valid." | Relief Teacher# not in the teacher master | SCRN1, error line; field highlighted |
| ERR,7 | "Teacher is no longer ACTIVE." | Relief teacher has a quit date on or before today | SCRN1, error line; field highlighted |
| ERR,8 | "Please select by 'X' the record." | Cmd07 with no 'X' row | SCRN1, error line |
| ERR,9 | "Class # does not exist in this application batch#." | Entered class not found within the application | SCRN0 / SCRN1; Class# highlighted |

> **Note:** ERR,2 uses the non-standard wording "is not exist". This is preserved
> verbatim as it appears in the source code and in the running system.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Relief update program STC724 source not available | The actual relief update (what is changed on the relief record, downstream payroll or schedule effects) happens inside STC724, whose source was not found in the staged BIBASSRC sources. The meaning of the payroll flag and the selection-key parameter cannot be documented from source. | BR-012, BR-013 |
| Search program STC720 source not available | The Cmd02 search (fields, filters, selection behaviour) happens inside STC720, which was not found in the staged sources. | BR-005 |
| Inverted payroll flag | The payroll flag is 'N' when the row says deduct pay = 'Y' and 'Y' otherwise. Until STC724 is reviewed the business meaning of this inversion cannot be confirmed; it is documented exactly as the source states. | BR-013 |
| Leave type description never shown | The lookup against the leave type table (added in modification 070918) is commented out at runtime; only the 2-character code is visible. Users must know the codes. | BR-010 |
| User number not passed by the controller | The controller authenticates the user but calls the program without parameters; the program re-derives the user number from the profile. If the profile is unregistered the module runs with user number 0. | BR-002 |
| Physical file definitions not staged | STCAPL and STCRELL5 physical file sources are not in the staging area; field lists are derived from program usage only. | -- |
| Record status catalogue unknown | Only status A (waiting for relief update) is evidenced in this module's source. The other status codes and their transitions are not documented here. | BR-007 |
| Subfile capacity vs declared page | The loader collects rows until the subfile-full indicator is set; the DSPF declares a 13-row subfile (12-row page). Rows beyond the page are reachable only via the roll keys. | BR-015 |

---

## 12. Considerations for Modernisation

1. **Recover or re-specify STC724 and STC720.** Their sources are missing from the
   source library; the relief update and search flows cannot be migrated without full
   specifications.

2. **Confirm the payroll-flag logic with the business owner.** The deduct-pay to
   payroll-flag inversion (BR-013) is counter-intuitive; once STC724 is reviewed the
   rule should be confirmed and documented in business terms.

3. **Re-enable or remove the leave type table lookup.** The 070918 modification added the
   leave type table, but the description lookup is commented out. Either restore the
   description on screen or delete the dead code and file reference.

4. **Pass the authenticated user number down.** The controller already knows the user
   number from the auth check; passing it would remove the fallback to user number 0 for
   unregistered profiles.

5. **Add a confirmation before the batch relief update.** Cmd07 processes every marked
   row without a confirmation summary; a preview of the affected classes (with the
   payroll flag per row) would reduce the risk of accidental updates.

6. **Replace shared date utilities with built-in date handling.** The screen and row
   dates use repeated utility calls; modern RPG date built-ins would simplify this.

---

*End of STC774 Business Rules Wiki (Business View v2.0)*
*Source files: STC774CL.CLP (31 lines), STC774.RPG (438 lines), STC774FM.DSPF (182 lines) -- 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\*
*Document standard: Business View v2 | December 2026*
