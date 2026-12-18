# Teacher Deployment Hrs Mtd (EDU)
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Teacher Deployment Hrs Mtd (EDU) module (STC838) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

The module lets an authorised user find, create, amend, and delete fixed-pay teacher
deployment records (hours deployed per teaching day, per school or licensee, per
month). The screen title and source header both identify it as "Fixed Pay Teacher
Deployment Hrs Mtd"; the menu option is "Teacher Deployment Hrs Mtd (EDU)".

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**DDS screen references:** SCRN1 (search form), SCRN2 (record detail / new record /
amend / delete) -- confirmed from the staged STC838FM.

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

The Teacher Deployment Hrs Mtd (EDU) module is a maintenance screen inside the Music
School Administration area (menu area: Teacher Master & Qualification, S No 307).
It manages one business object: the **Teacher Deployment Hours** record (physical
file STCTDH, record type "1" -- the same file the commission-teacher module STC883
maintains, but this module is the fixed-pay variant).

Unlike the commission-teacher module (which lists a whole month in a subfile and
only creates/voids), this module is a **find-one-record** workflow:

- The user identifies one deployment record by teacher, month, day,
  school/licensee, and start time (or by launching the shared deployment enquiry
  screen and picking a record there).
- The found record opens on the detail screen, where it can be viewed, amended
  (current or future month only), or deleted (current or future month only).
- New records are created from the detail screen via Cmd 09.
- Both YMS schools and Licensee/Satellite locations are supported (a record is
  either at a YMS school or at a licensee's site, identified by franchise +
  location).

---

## 2. How to Access This Module

- The module is reached from the Teacher Master & Qualification menu under the
  option "Teacher Deployment Hrs Mtd (EDU)" (S No 307, calling program STC838CL).
- The CL controller (STC838CL) reads the IBM i user profile and calls the
  school-area authority check (SGM580) with area "SCH", minimum access level 1, and
  program ID "STC838". If the check does not return "OK", the program ends silently.
- The controller then calls the RPG program STC838 passing six parameters (teacher
  number, month, day, franchise, school, start time). All six are declared in the
  controller without initial values, so they arrive as zero/blank -- they are
  effectively unused initial values, and the user enters everything on the search
  form.

---

## 3. User Stories

### US-001: Secure Access to Teacher Deployment Hours Maintenance (EDU)

**As a** authorised school administrator,
**I want to** be checked against my school-area authority before the module opens,
**so that** only users cleared for this program can work with fixed-pay deployment
data.

**Business Rules Covered:** BR-001, BR-002

#### Acceptance Criteria

- The controller calls SGM580 with area "SCH", minimum level 1, and program ID
  "STC838" before any screen is displayed.
- On success, the search form (SCRN1, title "STC838-1") opens.
- On failure, the program ends silently; the user returns to the calling menu with
  no message.

#### User Interface

**Screen:** Fixed Pay Teacher Deployment Hrs Mtd (green-screen subtitle "Fixed Pay
Teacher Deployment Hrs- Mtd", DDS record format: SCRN1).

---

### US-002: Find a Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want** to find a deployment record by teacher, month, day, school/licensee, and
start time -- or by browsing the shared deployment enquiry screen,
**so that** I can open the exact record I need to view or maintain.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009

#### Acceptance Criteria

- On the search form I enter teacher number, month (YYYYMM), day,
  school or licensee/satellite, and start time.
- Cmd 02 (Search Deployment) opens the shared deployment enquiry program (STC839);
  the record I pick there returns its full key (teacher, month, day, franchise,
  school, start time) and goes straight to the lookup.
- Cmd 03 (Search Teacher) opens the shared teacher search; the result fills the
  teacher number and name.
- Cmd 04 (Search School) opens the authorised-school search; the result fills the
  YMS school and clears the licensee fields.
- Cmd 05 (Search Licensee) opens the licensee/satellite enquiry; the result fills
  the franchise and location and displays the licensee description.
- The entered values are validated (BR-003..BR-008); the record must exist (error
  11 "Teacher's deployment hours record not found.").
- If the record is locked by another user, a prompt names the program and file and
  asks me to resolve the usage; choosing to continue re-checks, choosing to exit
  ends the program (BR-009).
- When found, the detail screen (SCRN2, title "STC838-2") opens with the record,
  the teacher's joined/quit dates, LA hours, day name, peak description, location
  name, and both audit lines.

#### User Interface

**Screen:** SCRN1. Rows: "Teacher Number.......:" (6), name at the right (pink);
"Month................:" (8); "Day..................:" (10) with "?" prompt;
"Licensee/Satellite Id:" (12); "School...............:" (14) with location name;
"Start Time...........:" (16). Command keys: "Cmd 01 = Return", "Cmd 03 = Search
Teacher", "Cmd 09 = Add" (row 22-23), "Cmd 02 = Search Deployment", "Cmd 04 =
Search School", "Cmd 05 = Search Licensee" (rows 23-24). Error line row 19 (red).

---

### US-003: View a Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want** to see the full deployment detail with the teacher's letter-of-
appointment hours and the audit trail,
**so that** I can verify the record before amending or deleting it.

**Business Rules Covered:** BR-010, BR-011

#### Acceptance Criteria

- The detail screen shows: teacher number and name, joined date, quit date, month,
  teaching day (code and name), YMS school or licensee/satellite (franchise,
  location, and description), start time, end time, total hours, peak type code and
  description, LA Peak Hrs, LA Non-Peak Hrs, LA Total Hrs, and the Create and
  Update Date/Time/By audit lines.
- The LA hours come from the appointment record covering the record's month
  (total = peak + non-peak).
- For a record whose month is earlier than the current system month, all fields are
  display-only and no Amend/Delete/Accept keys are offered (BR-010).

#### User Interface

**Screen:** SCRN2 (title "STC838-2"). Read-only presentation for past months;
audit lines at rows 18-19.

---

### US-004: Amend a Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want to** amend the day, school/licensee, start/end times, hours, and peak type
of a record for the current or a future month,
**so that** the deployment data stays accurate.

**Business Rules Covered:** BR-010, BR-012, BR-013, BR-014, BR-015, BR-016, BR-017

#### Acceptance Criteria

- Amendment is possible only when the record's month is the current system month or
  later; the "Cmd 07 = Accept" key is shown only in that case.
- The same field validations apply as for a new record: day must be a valid day
  code (05); the location must exist (YMS school in the school master, or
  franchise + location in the licensee file -- 06); start (07) and end (09) times
  must be entered and in valid HH:MM form (08/10); end must not be earlier than
  start (17); total hours must be non-zero (15, auto-filled from end hour minus
  start hour when left blank); peak type must be a valid P/N/S code (14).
- The month must be the system month or later (16).
- Cmd 07 (Accept) re-reads the record and updates day, franchise, location, peak
  code, start, end, hours, and the update audit (date, time, user). The teacher,
  month, and record type are never changed.
- If the record no longer exists when Accept is pressed, nothing is updated and no
  error is shown.

#### User Interface

**Screen:** SCRN2. Editable fields (turquoise, underlined) when the month is
current or later: Day, Licensee/Satellite Id, School, Start Time, End Time, Total
Hours, Peak. "Cmd 07 = Accept" at row 22 col 65 (green).

---

### US-005: Create a New Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want to** create a deployment record for a fixed-pay teacher (teacher, month,
day, location, start/end time, hours, peak type),
**so that** the teacher's fixed-pay deployment is captured.

**Business Rules Covered:** BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-018

#### Acceptance Criteria

- Cmd 09 (Add) on the search form clears the screen and opens the detail screen in
  new-record mode; the teacher, month, day, location, times, hours, and peak type
  are all entered there (Cmd 03/04/05 search keys are available in this mode).
- The teacher must be entered and exist (01/02); the name, joined/quit dates, and
  LA hours are displayed.
- The month must be entered (03), valid (04), in range (DAT506 message), and the
  system month or later (16).
- Day (05), location (06), start (07/08), end (09/10), ordering (17), hours (15,
  auto-filled from end minus start hour when blank), and peak (14) are validated as
  in US-004.
- A record with the same full key (type, teacher, month, day, franchise, school,
  start time) cannot be created twice (13).
- Cmd 07 (Accept) writes the record with both the create and update audit stamped
  with my user number, today's date, and the current time.

#### User Interface

**Screen:** SCRN2 in new-record mode: all data fields editable (turquoise);
"Cmd 07 = Accept" shown; audit lines blank until saved.

---

### US-006: Delete a Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want to** delete a deployment record for the current or a future month,
**so that** incorrect entries are removed.

**Business Rules Covered:** BR-010, BR-019

#### Acceptance Criteria

- "Cmd 24 = Delete" (red, row 23 col 65) is shown only for an existing record whose
  month is the current system month or later.
- Pressing Cmd 24 re-reads the record and deletes it; the success message
  "Teaching deployment record deleted successfully." (18) is shown, and control
  returns to the search form.
- If the record has already been deleted, nothing happens (no error, no message).
- Past-month records cannot be deleted from this module.

#### User Interface

**Screen:** SCRN2. Success message appears on the error line (row 20) of SCRN2 after
returning to the search form context.

---

## 4. Business Rules

### BR-001: School-Area User Authentication Required

**Rule:** Only users with a registered school-area authority can open this module.

**Detail:** STC838CL calls SGM580 with area "SCH", the IBM i profile, minimum level
1, and program ID "STC838"; a return other than "OK" ends the program.

**Business Impact:**
- Pass: the search form (SCRN1) opens.
- Fail: silent exit back to the calling menu.

**Source:** STC838CL.CLP lines 25-29.

### BR-002: Access Level Minimum of 1 Required

**Rule:** Minimum access level 1, hard-coded in the CL controller.

**Business Impact:**
- Fail: silent turn-away.

**Source:** STC838CL.CLP line 6 (&MINLVL VALUE(1)).

### BR-003: The Full Record Key Is Required on the Search Form

**Rule:** To open an existing record, the user must supply a teacher number, a
month, a day, a location (school or licensee), and a start time; the record is
looked up by the full key (type "1", teacher, month, day, franchise, school, start
time).

**Business Impact:**
- Fail: if any part is missing or invalid, the corresponding validation error is
  shown (BR-004..BR-007); if the key is complete but no record matches, error 11
  "Teacher's deployment hours record not found." is shown.

**Source:** STC838.RPG KEYS1 klist (lines 47-55); chain at lines 305-310.

### BR-004: Teacher Number Must Be Entered and Must Exist

**Rule:** The teacher number cannot be zero (error 01) and must exist in the
teacher master (error 02). The teacher name, joined/quit dates, and LA hours are
displayed once the teacher is found.

**Business Impact:**
- Fail: errors 01/02 on the search form or the detail screen (new-record mode);
  the lookup does not proceed.

**Source:** STC838.RPG lines 171-184 (search form), 417-430 (new record).

### BR-005: Month Must Be Entered, Valid, and Within the Year Range

**Rule:** The month (YYYYMM) must not be blank (03), must be a real month (04), and
must be within the acceptable year range (message supplied by the shared year-range
utility).

**Business Impact:**
- Fail: errors 03/04 or the utility message; the lookup or save does not proceed.

**Source:** STC838.RPG lines 186-224 (search form), 432-470 (new record).

### BR-006: Day Code Must Be a Valid Day-Code Table Value

**Rule:** The teaching day must be entered and must be a valid value of the day-
code table (SZDAYC); "?" substitutes the first table value (or an internal default
whose value cannot be determined from the staged source). The day name is
displayed.

**Business Impact:**
- Fail: error 05 "Please enter valid day code."

**Source:** STC838.RPG lines 226-264 (search form), 483-519 (detail screen).

### BR-007: The Location Must Exist -- YMS School or Licensee/Satellite

**Rule:** If no franchise number is entered, the school number must exist in the
school master; if a franchise number is entered, the franchise + location pair must
exist in the licensee file. The location name (school name or licensee description)
is displayed.

**Business Impact:**
- Fail: error 06 "School/Licensee not exist, please check."

**Source:** STC838.RPG lines 266-285 (search form), 522-541 (detail screen).

### BR-008: Start Time Must Be Entered and in Valid HH:MM Form

**Rule:** The start time must not be zero (07) and must be a valid time (hour not
greater than 23, minute not greater than 59; error 08).

**Business Impact:**
- Fail: errors 07/08; the lookup or save does not proceed.

**Source:** STC838.RPG lines 287-303 (search form), 543-560 (detail screen).

### BR-009: Record Locked by Another User Triggers a Resolve-Usage Prompt

**Rule:** When the looked-up record is locked by another user, the system prompts
(with the shared dialog utility DEV500) showing the program name "STC838", the file
name "STCTDH", and the warning "Determine who is using LA record before pressing
Cmd 05." Answering with the first option exits the program; any other answer
re-checks the lock (the prompt repeats until the record is free or the user exits).

**Business Impact:**
- The user cannot open a record another user is currently holding; the prompt loops
  until resolved.

**Source:** STC838.RPG GETDAT lines 316-343.

### BR-010: Past-Month Records Are View-Only

**Rule:** A record whose month is earlier than the current system month opens
display-only: no field is editable, and the Accept, Delete, and new-record search
keys are not offered. Only "Cmd 01 = Return" is available.

**Business Impact:**
- Historical deployment records cannot be amended or deleted from this module.

**Source:** STC838.RPG LDHDR lines 703-706 (month-availability indicator);
STC838FM SCRN2 CF24/CF07/CF03 availability conditions.

### BR-011: Detail Shows Letter-of-Appointment Hours Covering the Record's Month

**Rule:** The detail screen shows the teacher's LA Peak Hrs, LA Non-Peak Hrs, and LA
Total Hrs from the appointment record whose effective period covers the record's
month (end month zero = open-ended; total = peak + non-peak).

**Business Impact:**
- The coordinator sees appointment hours next to the deployment data.

**Source:** STC838.RPG RTRTCH lines 849-899.

### BR-012: New Records Must Be for the Current Month or Later

**Rule:** The month of a new (or amended) record must be the current system month or
later; earlier months are rejected.

**Business Impact:**
- Fail: error 16 "Month must be >= System month." Back-dating is not possible.

**Source:** STC838.RPG lines 473-478.

### BR-013: End Time Must Be Entered, Valid, and Not Earlier Than Start

**Rule:** On the detail screen the end time must not be zero (09), must be a valid
time (10), and must not be earlier than the start time (17).

**Business Impact:**
- Fail: errors 09/10/17; the save does not proceed. Note equal start and end is
  accepted at this check but then fails the hours check (BR-015).

**Source:** STC838.RPG lines 562-589.

### BR-014: Total Hours Are Mandatory, With Auto-Fill from the Times

**Rule:** Total hours must not be zero (15, "Total Hours must be enter."). When the
user leaves hours blank, the system auto-fills them as the end hour minus the start
hour (whole hours; minutes are not considered).

**Business Impact:**
- Fail: error 15 when hours are blank and the times give zero whole hours.
- The stored hours are whatever the user entered, or the auto-filled whole-hour
  difference.

**Source:** STC838.RPG lines 580-596.

### BR-015: Peak Type Must Be a Valid P/N/S Code

**Rule:** The peak/non-peak/Sat-Sun type is entered by the user (not derived),
optionally with "?" taking the first value of the peak-type table (SOPTYP); the
final code must be a valid table value (14, "Please enter 'P'-Peak ,'N'-Non Peak,
'S'-Sat/Sun."). The description is displayed.

**Business Impact:**
- Fail: error 14; the save does not proceed.

**Source:** STC838.RPG lines 598-635.

### BR-016: Duplicate Full-Key Records Are Rejected

**Rule:** A new record is rejected if a record with the same full key (type "1",
teacher, month, day, franchise, school, start time) already exists.

**Business Impact:**
- Fail: error 13 "Teacher's deployment hours record already exist."

**Source:** STC838.RPG lines 638-646.

### BR-017: No Time-Clash Check in This Module

**Rule:** Unlike the commission-teacher module, this module performs NO overlap
check against other deployments of the same teacher on the same day; only the
exact-duplicate check (BR-016) applies.

**Business Impact:**
- Two overlapping time slots for the same teacher/day/month can coexist here.

**Source:** STC838.RPG -- no clash scan present in the staged source.

### BR-018: Creation and Update Audit Are Stamped at Write

**Rule:** On create, both the create and update audit lines are set to today's date,
the current time, and the acting user's registered number (0 if the user has no
profile row). On amend, only the update audit line is refreshed.

**Business Impact:**
- The audit trail identifies the creating and last-updating users.

**Source:** STC838.RPG lines 664-669 (create), 685-687 (amend).

### BR-019: Delete Is Immediate, With a Success Message, Current/Future Months Only

**Rule:** Cmd 24 (Delete) is available only for existing records whose month is the
current system month or later. The delete re-reads the record, deletes it if still
present, shows the success message (18), and returns to the search form.

**Business Impact:**
- No confirmation prompt, but a success message is shown (unlike the commission-
  teacher module). Past-month records cannot be deleted.

**Source:** STC838.RPG lines 403-410; STC838FM SCRN2 CF24 condition.

### BR-020: The Module Is the Fixed-Pay Variant of Deployment Maintenance

**Rule:** The screen title, the source header note, and the absence of any
fixed-pay contract check all identify this module as the fixed-pay teacher
deployment maintenance screen; it maintains the same record type "1" in the same
file as the commission-teacher module (STC883), and the two modules share the file
without any segregation by pay type.

**Business Impact:**
- Both modules can maintain records in STCTDH; there is no field that distinguishes
  a record created here from one created in STC883. Users should be directed to the
  appropriate menu option per teacher pay type.

**Source:** STC838.RPG header lines 1-9; STC838FM title text lines 28-29.

### BR-021: Controller Parameters Are Passed but Effectively Unused

**Rule:** STC838CL passes six parameters (teacher, month, day, franchise, school,
start time) to the RPG program, but none of them is given a value in the controller,
so all arrive as zero/blank; the user always re-enters or looks them up on the
search form.

**Business Impact:**
- The module cannot be launched with a pre-positioned record from the menu as
  written today.

**Source:** STC838CL.CLP lines 12-18, 32-33.

---

## 5. Process Flow

> **Figure 1 -- Teacher Deployment Hrs Mtd (EDU) main process flow**
>
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC838CL starts] --> B[Call SGM580 area SCH min level 1 program STC838]
    B --> C{Return is OK}
    C -- no --> D[End program silently]
    C -- yes --> E[Call STC838 with six zero/blank parameters]
    E --> F[Read user profile and system control; get system date]
    F --> G[Show search form SCRN1]
    G --> H{User action}
    H -- Cmd 01 Return --> D
    H -- Cmd 02 Search Deployment --> I[Call STC839 enquiry; take full key]
    I --> J[Validate teacher, month, day, location, start time]
    H -- Cmd 03/04/05 searches --> G
    H -- Enter with full key --> J
    J -- validation error --> G
    J -- record found --> K{Record locked by another user}
    K -- yes --> L[DEV500 prompt: resolve usage]
    L -- exit option --> D
    L -- other --> K
    K -- no --> M[Load record into detail screen SCRN2]
    G -- Cmd 09 Add --> N[Detail screen SCRN2 in new-record mode]
    M --> O{User action on SCRN2}
    N --> O
    O -- Cmd 01 Return --> G
    O -- past month: view only --> G
    O -- Cmd 24 Delete, month current or later --> P[Re-read and delete; show success message]
    P --> G
    O -- field entry, month current or later --> Q[Validate day, location, times, hours, peak]
    Q -- error --> O
    O -- Cmd 07 Accept --> R{New or existing}
    R -- new, no duplicate --> S[Write record with create and update audit]
    R -- existing --> T[Re-read and update fields plus update audit]
    S --> G
    T --> G
```

---

## 6. Validation Rules

| # | Where | Field / Condition | Rule | Error message (verbatim) |
|---|---|---|---|---|
| 1 | Search / New | Teacher number | Must not be zero | "Teacher Number cannot be zero." |
| 2 | Search / New | Teacher number | Must exist in teacher master | "Teacher Number not exist, please check." |
| 3 | Search / New | Month | Must not be blank | "Month must not be blank." |
| 4 | Search / New | Month | Must be a real YYYYMM | "Month must be in YYYYMM format." |
| 5 | Search / New | Month | Must be within year range (DAT506) | Message supplied by DAT506 |
| 6 | Search / Detail | Day | Must be entered and a valid day-code value | "Please enter valid day code." |
| 7 | Search / Detail | Location | School must exist, or franchise+location in licensee file | "School/Licensee not exist, please check." |
| 8 | Search / Detail | Start time | Must be entered | "Start time must not be blank." |
| 9 | Search / Detail | Start time | Must be valid HH:MM | "Start time must be in HH:MM format." |
| 10 | Detail | End time | Must be entered | "End time must not be blank." |
| 11 | Detail | End time | Must be valid HH:MM | "End time must be in HH:MM format." |
| 12 | Detail | End vs start | End must not be earlier than start | "End time must be >= Start Time." |
| 13 | Detail | Month | Must be the system month or later | "Month must be >= System month." |
| 14 | Detail | Total hours | Must not be zero (auto-fill = end hour - start hour) | "Total Hours must be enter." |
| 15 | Detail | Peak type | Must be a valid SOPTYP code | "Please enter 'P'-Peak ,'N'-Non Peak, 'S'-Sat/Sun." |
| 16 | Detail (new) | Uniqueness | No existing record with the same full key | "Teacher's deployment hours record already exist." |
| 17 | Search | Record existence | Full key must match an existing record | "Teacher's deployment hours record not found." |
| 18 | Search | Record lock | Record may not be held by another user | Prompt: "Determine who is using LA record before pressing Cmd 05." |

All 18 messages in the program's message table are reachable in the current source.

---

## 7. Data Entities

### Teacher Deployment Hours (STCTDH)

The central entity, shared with the commission-teacher module. One record per
deployment of a teaching day in a month. Fields used here: record type ("1"),
teacher number, month (YYYYMM), day code, franchise number, location/school number,
peak type code, start time, end time, total hours, created/updated date/time/user.
The full key is type + teacher + month + day + franchise + school + start time.
Opened for update with automatic record locking.

### Teacher Master (STCMST)

Reference to the teacher: number, name parts (or assembled name via the shared name
routine), joined date, quit date. Read-only here.

### Teacher Letter of Appointment (STCLAP)

The teacher's appointment hours: LA peak hours, LA non-peak hours, effective-from
month, effective-to month (zero = open-ended). Read-only here.

### School Master (TBLSTR)

Reference to YMS schools: number, full name, short name. Read-only here.

### Licensee/Satellite (SFCSTR)

Reference to licensee sites: franchise number + location number (key), location
description. Used when the record's franchise number is non-zero. Read-only here.

### School User (SCHUSR)

The registered school user register: user number, user name. Used to resolve audit
user numbers to names. Read-only here.

### User Profile (MENUPRF)

The user's profile: the registered user number, resolved from the IBM i user name at
program start. Read-only here.

### System Control (MENUCTL)

The menu/screen header titles. Read-only here.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-area user authority check (called by STC838CL) | Available |
| STC839 | Shared deployment enquiry (Cmd 02) -- returns the full record key | Available (staged module folder) |
| STC501 | Shared teacher search (Cmd 03) | Available |
| SGM526 | Authorised school search (Cmd 04) | Available |
| SFC667 | Licensee/satellite enquiry (Cmd 05) | Available (staged module folder) |
| SST508 | Name assembly | Available (per sub-program inventory; staged copy is a placeholder) |
| SGM525 | Date format validation | Not found (not staged; called at runtime) |
| DAT506 | Year-range validation (message supplied by it) | Not found (not staged; called at runtime) |
| DAT507 | Date conversion (stored to display) | Available (CTLSRC) |
| DAT508 | System date with century | Not found (not staged; called at runtime) |
| TBLF03 | First value of a lookup table (SZDAYC, SOPTYP) | Available (MMSRC) |
| TBLF04 | Lookup table description | Available (MMSRC) |
| DEV500 | Dialog prompt for locked-record resolution | Available (CTLSRC) |

### Database Files Used

| File | Role in this module | Open mode |
|---|---|---|
| STCTDH | Teacher deployment hours (the maintained entity) | Update |
| STCMST | Teacher master | Read |
| STCLAP | Teacher letter of appointment (LA hours) | Read |
| TBLSTR | School master | Read |
| SFCSTR | Licensee/satellite file | Read |
| SCHUSR | School user register | Read |
| MENUPRF | User profile | Read |
| MENUCTL | System control header | Read |
| STC838FM | Display file (SCRN1, SCRN2) | Workstation |

---

## 9. Security and Authorization

- **Entry gate:** SGM580, area "SCH", minimum level 1, program ID "STC838" -- run by
  the CL controller before any screen. Failure ends the program silently.
- **School search scope:** the Cmd 04 school search (SGM526) is called with the
  acting user's registered number, so the search presents the user's authorised
  schools.
- **Record-level lock:** a record held by another user cannot be opened; the
  DEV500 prompt forces the user to resolve the usage or exit.
- **Month-based change control:** amendments and deletes are limited to the current
  system month or later (BR-010, BR-012, BR-019).
- **No per-record authority check:** unlike the commission-teacher module, there is
  no per-record SGM527 school-authority filter in this module; visibility is governed
  by the search keys the user can construct.
- **No role distinction** beyond the level-1 gate.

---

## 10. Error Messages

The program's message table defines 18 messages. All are reachable in the current
source. Verbatim text:

| No | Message text (verbatim) | Where used |
|---|---|---|
| 01 | Teacher Number cannot be zero. | Search form, new record |
| 02 | Teacher Number not exist, please check. | Search form, new record |
| 03 | Month must not be blank. | Search form, new record |
| 04 | Month must be in YYYYMM format. | Search form, new record |
| 05 | Please enter valid day code. | Search form, detail |
| 06 | School/Licensee not exist, please check. | Search form, detail |
| 07 | Start time must not be blank. | Search form, detail |
| 08 | Start time must be in HH:MM format. | Search form, detail |
| 09 | End time must not be blank. | Detail |
| 10 | End time must be in HH:MM format. | Detail |
| 11 | Teacher's deployment hours record not found. | Search form, lock re-check |
| 12 | Determine who is using LA record before pressing Cmd 05. | Locked-record prompt (DEV500) |
| 13 | Teacher's deployment hours record already exist. | New record duplicate check |
| 14 | Please enter 'P'-Peak ,'N'-Non Peak, 'S'-Sat/Sun. | Detail peak validation |
| 15 | Total Hours must be enter. | Detail hours validation |
| 16 | Month must be >= System month. | Detail (new and existing) |
| 17 | End time must be >= Start Time. | Detail time ordering |
| 18 | Teaching deployment record deleted successfully. | After Cmd 24 delete |

Note: message 12 refers to "Cmd 05" and to an "LA record"; the prompt is in fact
raised on the search/lookup path, and the record is a deployment record. The text
appears to be carried over from a related program.

---

## 11. Known Gaps and Business Risks

1. **Shared file, no pay-type segregation.** STC838 and STC883 both maintain record
   type "1" in STCTDH with no field distinguishing fixed-pay from commission
   deployments; nothing prevents the "wrong" module from changing a record.
2. **No time-clash check.** Overlapping deployments of the same teacher on the same
   day/month can be created or amended (only exact duplicates are rejected).
3. **Whole-hour auto-fill.** When hours are left blank, the auto-fill is end hour
   minus start hour (whole hours); minutes are dropped, and a user can enter any
   value including fractions.
4. **Locked-record prompt wording.** The prompt names "STC838"/"STCTDH" and refers
   to "Cmd 05" and an "LA record"; the wording does not match the actual situation
   (carry-over text).
5. **Amend of an already-deleted record is a silent no-op.** If the record vanishes
   between display and Accept, the update is skipped without any message (delete
   likewise).
6. **Pressing Enter on a past-month record shows error 16.** The month check runs on
   every detail-screen pass, so a plain Enter on a view-only record raises "Month
   must be >= System month."
7. **Working-storage definitions are absent from the staged RPG copy.** The staged
   STC838.RPG contains no working-storage (W-spec) section; intermediate variable
   formats (including the internal day/peak default variables used by the "?"
   shortcut) cannot be confirmed.
8. **Controller parameters are dead.** The six parameters passed by STC838CL are
   never pre-set, so deep-linking a record from the menu is not possible as written.
9. **STCTDH and SFCSTR DDS not staged.** Field lists are derived from RPG usage.

---

## 12. Considerations for Modernisation

- Add a pay-type attribute (or a separate entity) so fixed-pay and commission
  deployments are explicitly distinguished and routed to the right maintenance
  screen.
- Add the time-clash check used by the commission-teacher module, or deliberately
  document that overlaps are allowed for fixed-pay teachers.
- Replace the whole-hour auto-fill with a proper HHMM duration calculation (or
  reuse the shared time utility used by STC883).
- Rewrite the locked-record prompt text to name the actual record and screen.
- Show a "record no longer exists" message when an amend/delete finds nothing.
- Make the menu option able to pass a pre-positioned record key to the program
  (the parameter list already exists).
- Reconcile the menu name ("Teacher Deployment Hrs Mtd (EDU)") with the screen
  title ("Fixed Pay Teacher Deployment Hrs Mtd") in user documentation.
