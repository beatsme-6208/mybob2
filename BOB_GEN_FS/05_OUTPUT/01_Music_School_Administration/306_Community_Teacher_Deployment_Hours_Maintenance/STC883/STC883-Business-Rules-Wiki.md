# Comm. Teacher Deployment Hours Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Comm.
(Community) Teacher Deployment Hours Maintenance module (STC883) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**Scope note:** The program header states the module is "Only for YMS schools".

**DDS screen references:** SCRN1 (search/list screen with subfile), SCRN2 (subfile detail
row), SCRN3 (error and function-key footer), SCRN4 (deployment record detail / void),
SCRN5 (add deployment record) -- confirmed from staged STC883FM.DSPF.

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

The Comm. Teacher Deployment Hours Maintenance module allows authorised staff to maintain the
teaching-deployment hours records of Community teachers -- teachers who are NOT engaged under
a fixed-pay teaching contract. Each deployment record states, for a given teaching month,
which community teacher works which day, at which YMS school, in which time band
(start/end), for how many total hours, and under which peak/non-peak/Saturday/Sunday hour
type. The module lists deployment records for a selected month (optionally narrowed by
teacher, school, or day), shows a detail view of a selected record, allows a current or
future month record to be voided, and allows new deployment records to be created with
full validation against the teacher master, teacher contracts, teacher availability
records, school directory, school opening hours, and the signed-in user's school authority.

| Property | Value |
|---|---|
| Module Name | Comm. Teacher Deployment Hours Maintenance |
| Primary Program | STC883 |
| Controller | STC883CL |
| Screen File | STC883FM |
| DDS Record Formats | SCRN1 (search/list + subfile control), SCRN2 (subfile row), SCRN3 (footer), SCRN4 (detail/void), SCRN5 (add) |
| Primary Database File | STCTDH -- Teacher Deployment Hours (update file, auto-locked) |
| Related Files | STCMST (teacher master), STCCNT (teacher contract periods), STCLAP (teacher availability), SGMBSE (base master), TBLSTR (school/studio names), SGMOPN/SGMOPD (school opening hours), SCHUSR (user names), MENUCTL, MENUPRF |
| Business Area | Music School Administration |
| Restriction | "Only for YMS schools" (program header note) |

---

## 2. How to Access This Module

This module is accessed from the menu option "Comm. Teacher Deployment Hrs Mtd". Access
requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu and select the "Comm. Teacher Deployment Hrs Mtd" option |
| 3 | The system silently checks your School User registration and access level (minimum level 1) |
| 4 | If authorised, the deployment hours list screen (SCRN1) opens with the current system month pre-filled |

---

## 3. User Stories

Short list (full stories in the User Stories document):

1. US-001 -- Secure access to Comm. Teacher Deployment Hours Maintenance
2. US-002 -- Find deployment hours for a month, teacher, school, or day
3. US-003 -- View the detail of a deployment hours record
4. US-004 -- Void a current or future deployment hours record
5. US-005 -- Create a new community teacher deployment hours record
6. US-006 -- Trust that only authorised school staff and only community (non-contract) teachers are handled

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CLP
controller calls the School User authority check (SGM580) with the signed-in profile name,
program name "STC883", and minimum access level 1. If the check does not return 'OK', the
module exits without any message.

Source: STC883CL.CLP lines 22-26 (RTVUSRPRF, CALL SGM580 with MINLVL=1, PRGNM='STC883', CANCD2 test).

### BR-002: The Minimum Access Level Is Fixed at 1

**Rule:** The minimum access level passed to the authority check is hard-coded to 1 in the
controller. Changing it requires a source change and recompile.

Source: STC883CL.CLP line 6 (DCL VAR(&MINLVL) VALUE(1)).

### BR-003: Teaching Month Is Mandatory and Must Be a Valid YYYYMM Month

**Rule:** The Teaching Month field must not be blank, and must be a valid year-month. The
month is validated by constructing the first day of that month and running it through the
shared date validator (SGM525); a malformed month is rejected. The month is also checked
against an allowed year range by the shared utility DAT506.

Source: STC883.RPG lines 120-158 (WYYMM zero test -> ERR,3; SGM525 date check -> ERR,4; DAT506 year-range check).

### BR-004: Teacher Filter Must Exist in the Teacher Master

**Rule:** If a teacher number is entered as a search filter, that number must exist in the
Teacher Master; otherwise an error is shown and the search is not executed.

Source: STC883.RPG lines 161-168 (CHAIN STCMST not found -> ERR,2).

### BR-005: Only Community (Non-Contract) Teachers Are Shown

**Rule:** When listing deployment records for the selected month, any record whose teacher
has an active teaching contract covering that month is skipped. Contract periods with a zero
end date are treated as open-ended (99999999). The listing therefore shows deployment hours
for community teachers only.

Source: STC883.RPG lines 279-298 (STCCNT read loop; month inside contract span -> GOTO NXTTDH, skip).

### BR-006: Per-Record School Authority Filtering

**Rule:** Each listed record is checked against the signed-in user's school authority via
the shared authority check SGM527. A record is shown only if the user is authorised for the
school the record belongs to (falling back to the record's school when the teacher's default
check fails and the record's facility field is zero). Records the user cannot access are
silently excluded from the listing.

Source: STC883.RPG lines 250-275 (SGM527 checks with INUSR#, school codes; OUTCDA not 'Y' -> skip).

### BR-007: Day Description Comes from the Shared Reference Table

**Rule:** The day-of-week description shown beside each day code is resolved through the
shared reference table utility (TBLF04, partition SZDAYC). If the code has no description,
the description is shown blank.

Source: STC883.RPG lines 316-330 (TBLF04 SZDAYC lookup for list rows) and lines 382-396 (detail screen).

### BR-008: New Records Are Always for the Current System Year-Month

**Rule:** The Add screen pre-fills the month with the current system year (year portion of
the system date) and the month field is display-only; a new deployment record can only be
created for that month.

Source: STC883.RPG line 570 (Z-ADDWSYSYM QTHYMN); STC883FM.DSPF line 261 (QTHYMN output-only).

### BR-009: Teacher Must Exist and Have an Availability Record Before Creation

**Rule:** On the Add screen the teacher number must not be zero and must exist in the
Teacher Master. The teacher must also have a teacher-availability (LA) record whose
effective span covers the month being created; otherwise creation is blocked.

Source: STC883.RPG lines 609-619 (teacher checks -> ERR,1 / ERR,2); lines 625-630 (*IN58 not set by RTRTCH -> ERR,24).

### BR-010: Fixed-Pay Contract Teachers Cannot Be Given Deployment Records

**Rule:** If the teacher has a teaching contract covering the month being created, the
system refuses to create a deployment record: a fixed-pay teacher is not allowed a
community deployment record.

Source: STC883.RPG lines 632-655 (STCCNT read loop; month inside contract span -> ERR,23).

### BR-011: School Must Exist in the School Directory and User Must Be Authorised for It

**Rule:** The YMS school entered on the Add screen must exist in the school directory
(TBLSTR), and the signed-in user must hold authority for that school (SGM527). Otherwise
creation is blocked.

Source: STC883.RPG lines 657-678 (TBLSTR miss -> ERR,6; SGM527 failure -> ERR,22).

### BR-012: Day Code Is Validated Against the Reference Table; Question Mark Fetches a Default

**Rule:** The day code must be non-blank and must be a valid entry in the shared reference
table partition SZDAYC. If the user enters a question-mark prompt character in the day
field, the system fetches the first available day code from the reference table and uses it
as the default (or the last entered day if none is returned).

Source: STC883.RPG lines 681-718 (TBLF03 default fetch; TBLF04 validation -> ERR,5).

### BR-013: Start and End Times Are Mandatory, Ordered, and Formatted HH:MM

**Rule:** Start time and end time must both be non-zero, the end time must be later than
the start time, and both must be valid times. The shared time utility TIM501 computes the
total hours; a computed total of zero or less is rejected.

Source: STC883.RPG lines 720-766 (ERR,7 / ERR,9 / ERR,17 / TIM501 / ERR,8 format flags / ERR,15).

### BR-014: Peak Type Is Derived from the School's Opening Hours -- Not Keyed by User

**Rule:** The Peak/Non-Peak/Sat/Sun type is derived automatically: the system reads the
school's opening hours master (SGMOPN) for periods overlapping the default month window,
then scans the opening-hours detail (SGMOPD) to find the hour type containing the start
time (and separately the end time). If the start time does not fall within any opening
hour slot, creation is blocked ("Start time not within operation hour."). A later
modification also requires the end time to fall within an opening hour slot, and requires
the start and end times to resolve to the SAME hour type.

Source: STC883.RPG lines 768-827 (SGMOPN/SGMOPD scans; ERR,21; modification-stamped 16113 checks -> ERR,25).

### BR-015: Duplicate Deployment Records Are Blocked

**Rule:** A deployment record already exists check is performed on the full combination of
type, teacher, month, day, facility, school, and start time. If an identical record exists,
creation is blocked ("already exist").

Source: STC883.RPG lines 829-837 (KTAH2 SETLL/READE STCTDH -> ERR,13).

### BR-016: Time-Band Clashes with Existing Records Are Blocked

**Rule:** For the same teacher, month, day, and type, the new start/end band may not
overlap any existing deployment record's band. Overlap includes partial overlap in either
direction and full containment.

Source: STC883.RPG lines 839-854 (KTAH4 SETLL/READE STCTDHL4 overlap test -> ERR,14).

### BR-017: Creation Writes a Full Audit Trail

**Rule:** When a record is accepted, the system stores the creation date/time and the
signed-in school user number, and also refreshes the update date/time/user to the same
values.

Source: STC883.RPG lines 858-876 (STHCTI/STHCDT/STHCID and STHUTI/STHUDT/STHUID all set from TIME and INUSR#; WRITER STCTDH).

### BR-018: Only Current-or-Future Month Records Can Be Voided

**Rule:** On the detail screen the Void (Cmd24) key is enabled only when the record's
month is greater than or equal to the current system year-month. Voiding deletes the
deployment record from the file. There is no confirmation prompt.

Source: STC883.RPG lines 370-373 (IN61 set when WYYMM >= WSYSYM); STC883FM.DSPF line 125 (N51 61 CF24) and line 191 (Cmd 24 = Void shown under same condition); STC883.RPG lines 454-458 (CHAIN STCTDH, DELETE).

### BR-019: Total Hours on the Detail Screen Include the Teacher's Availability Envelope

**Rule:** The detail screen shows the deployment record's own total hours plus, from the
teacher's availability (LA) record covering the month, the LA peak hours, LA non-peak
hours, and the LA total. If no availability record covers the month, these are zero/blank.

Source: STC883.RPG lines 492-542 (RTRTCH STCLAP scan, backward then forward; LA hours fields) and lines 398-399.

### BR-020: Teacher Names Are Built by a Shared Name Utility

**Rule:** Teacher display names are not stored; they are assembled at display time from the
teacher master's first, last, and other name parts by the shared name utility SST508.

Source: STC883.RPG lines 303-309 and 471-477 (CALL SST508 with name parts).

### BR-021: The Signed-In School User Number Comes from the User Profile Mapping

**Rule:** The school user number used for authority checks and audit fields is resolved at
startup by matching the IBM i user profile against the user-profile mapping file (MENUPRF).
If no mapping exists, the number is set to zero (which then fails the school authority
checks).

Source: STC883.RPG lines 60-62 (CHAIN MENUPRF by QUSER; INUSR# = MENUSR or 0).

---

## 5. Process Flow

1. A user selects the "Comm. Teacher Deployment Hrs Mtd" menu option. The controller
   silently checks School User authority (minimum level 1). Failure: silent exit.
2. The program resolves the screen header text, maps the IBM i profile to a school user
   number, and gets the current system date. The current year-month is computed.
3. SCRN1 opens with the current month pre-filled. The user may enter optional filters:
   teacher number (Cmd02 opens the shared Teacher Search popup), school, and day.
4. On Enter, the month and teacher filters are validated. The list of deployment records
   for the month is loaded into a subfile, one page at a time, skipping records for
   contract (fixed-pay) teachers and records for schools the user cannot access. Day
   descriptions, school names, teacher names, and base names are resolved for display.
5. Typing 'I' in the Select column of a row opens SCRN4, the detail view of that record:
   teacher and availability data, school, day, time band, total hours, peak type, and the
   full audit trail. If the record's month is the current or a future month, Cmd24 (Void)
   is available and deletes the record.
6. Cmd09 opens SCRN5 (Add). The user enters a teacher number, school, day, and start/end
   times. The system validates everything (teacher existence and availability, no fixed-pay
   contract, school existence and user authority, day code, time order and format, peak
   type derived from school opening hours, duplicates, time-band clashes) and on Cmd07
   writes the new deployment record with a full audit trail.
7. Cmd01 exits the module.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option selected] --> B{School user auth, min level 1}
    B -- fail --> Z[Silent exit]
    B -- pass --> C[Resolve user number, current date and year-month]
    C --> D[SCRN1 list screen, month pre-filled]
    D --> E[Validate month and teacher filter]
    E --> F[Load subfile of deployment records for month]
    F --> G{Record checks per row}
    G -- contract teacher covers month --> H[Skip row]
    G -- school not authorised --> H
    G -- community teacher, school ok --> I[Show row with day, school, name, hours]
    I --> J{User action}
    J -- Sel I --> K[SCRN4 detail view]
    K --> L{Month is current or future}
    L -- yes --> M[Cmd24 Void deletes record]
    L -- no --> N[Void key hidden]
    J -- Cmd09 --> O[SCRN5 add record]
    O --> P[Validate teacher, contract, school, authority, day, times, peak type, duplicates, clash]
    P -- all pass --> Q[Write deployment record with audit trail]
    J -- Cmd01 --> Z
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teaching Month | Must not be blank | "Month must not be blank." |
| V-002 | SCRN1 | Teaching Month | Must be a valid YYYYMM month (date validator) | "Month must be in YYYYMM format." |
| V-003 | SCRN1 | Teaching Month | Must be within allowed year range (year-range utility) | Error text supplied by the year-range utility |
| V-004 | SCRN1 | Teacher# filter | Must exist in Teacher Master when non-zero | "Teacher Number not exist, please check." |
| V-005 | SCRN5 | Teacher Number | Must not be zero | "Teacher Number cannot be zero." |
| V-006 | SCRN5 | Teacher Number | Must exist in Teacher Master | "Teacher Number not exist, please check." |
| V-007 | SCRN5 | Teacher availability | An availability record covering the month must exist | "Teacher is not start teaching yet,not allow to crt rec." |
| V-008 | SCRN5 | Teacher contract | Teacher must not have a contract covering the month | "Teacher is fixed pay teacher, not allow to create rec." |
| V-009 | SCRN5 | YMS School | Must exist in school directory | "School does not exist." |
| V-010 | SCRN5 | YMS School | User must hold school authority | "You are not authorised to access this school." |
| V-011 | SCRN5 | Teaching Day | Must not be blank and must be valid in reference partition SZDAYC | "Please enter valid day code." |
| V-012 | SCRN5 | Start Time | Must not be blank | "Start time must not be blank." |
| V-013 | SCRN5 | End Time | Must not be blank | "End time must not be blank." |
| V-014 | SCRN5 | End vs Start | End time must be later than start time | "End time must be > Start Time." |
| V-015 | SCRN5 | Start/End Time | Must be valid HH:MM times (time utility format flags) | "Start/End time must be in HH:MM format." |
| V-016 | SCRN5 | Total Hours | Computed total must be greater than zero | "Total Hours must be > 0." |
| V-017 | SCRN5 | Start Time vs opening hours | Start time must fall within a school opening hour slot | "Start time not within operation hour." |
| V-018 | SCRN5 | End Time vs opening hours | End time must fall within a school opening hour slot (modification-stamped check) | "End time not within operation hour." |
| V-019 | SCRN5 | Start/End hour type | Both times must resolve to the same Peak/Non-Peak/Sat/Sun type | "Str Time & End Time must be same Hr type-Pk/NPk/Sat/Sun." |
| V-020 | SCRN5 | Duplicate check | Same type/teacher/month/day/facility/school/start-time combination must not exist | "Teacher deployment hours record already exist." |
| V-021 | SCRN5 | Clash check | New time band must not overlap existing bands for same teacher/month/day | "Teacher deployment hours clashes with others." |

---

## 7. Data Entities

### Teacher Deployment Hours Record (STCTDH)

**Purpose:** The central data store. One record per community-teacher teaching time band per
month/day/school.

| Business Field Name | Description | Rule |
|---|---|---|
| Hour Type | Deployment type; this module always uses type 1 | Set to '1' on create |
| Teacher Number | References the Teacher Master | Mandatory; must exist |
| Teaching Year-Month | The month the deployment applies to | New records always use the current system year-month |
| Teaching Day | Day-of-week code | Validated against reference partition SZDAYC |
| Facility Number | Facility identifier within the record | Key part of the record |
| YMS School Number | School the teaching takes place at | Must exist in school directory; user must be authorised |
| Start Time / End Time | Time band, HHMM | End must be later than start; band must not clash |
| Total Hours | Computed from the time band | Must be greater than zero |
| Peak Type | Peak / Non-Peak / Sat / Sun hour type | Derived from school opening hours |
| Created Date/Time/By, Updated Date/Time/By | Audit trail | Set automatically on create |

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Used to validate teacher numbers and to fetch name parts,
join date, quit date, and default school.

### Teacher Contract Periods (STCCNT)

**Purpose:** Contract engagement periods per teacher. A contract covering the month marks
the teacher as fixed-pay and excludes them from community deployment handling.

### Teacher Availability (STCLAP)

**Purpose:** Per-teacher, period-based availability ("LA") with peak and non-peak hour
envelopes. A record covering the month is required before a deployment record can be created;
its hours are shown on the detail screen.

### School Opening Hours Master/Detail (SGMOPN / SGMOPD)

**Purpose:** School opening periods and their hour slots. Used to derive the peak type of
the new time band and to reject times outside opening hours.

### School/Studio Directory (TBLSTR)

**Purpose:** School directory. School number must exist here; short/long names are displayed.

### Base Master (SGMBSE)

**Purpose:** Base name lookup for the list rows. Source: STC883.RPG lines 311-313.

### School User (SCHUSR), User Profile Mapping (MENUPRF), System Control (MENUCTL)

**Purpose:** SCHUSR resolves audit user numbers to names; MENUPRF maps the IBM i profile to
the school user number; MENUCTL supplies screen header text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1) | Available |
| STC501 | Common Teacher Search popup (Cmd02) | Available |
| SGM525 | Date validity check (month format) | Not found |
| DAT506 | Year range check for month | Not found |
| DAT507 | Date format conversion YMD/DMY | Available (CTLSRC) |
| DAT508 | Retrieve current date with century | Not found |
| SGM527 | School access authority check | Available |
| SST508 | Build 40-char teacher name from name parts | Available |
| TBLF03 | Reference table value fetch | Available (MMSRC) |
| TBLF04 | Reference table description lookup | Available (MMSRC) |
| TIM501 | Time band arithmetic (total hours, format flags) | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCTDH | Read/Write/Delete (update file, auto-locked) | Primary entity; accessed via LFs STCTDHL4 and STCTDHL5 |
| STCTDHL4, STCTDHL5 | Read | Logical access paths over STCTDH (clash check, monthly listing) |
| STCMST | Read | Teacher master validation and name parts |
| STCCNT | Read | Contract period scan (community-teacher test) |
| STCLAP | Read | Teacher availability scan |
| SGMBSE | Read | Base name lookup |
| TBLSTR | Read | School directory and name lookup |
| SGMOPN, SGMOPD | Read | School opening hours for peak-type derivation |
| SCHUSR | Read | Audit name resolution |
| MENUCTL | Read | Screen header |
| MENUPRF | Read | Profile-to-school-user mapping |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='STC883' from STC883CL |
| Access level | Hardcoded as 1 in STC883CL; requires source change to modify |
| School authority | Every listed record and every new record is checked against the user's school authority (SGM527); unauthorised rows are hidden, unauthorised creates are blocked |
| User number source | IBM i profile mapped to school user number via MENUPRF; unmapped profiles get number 0 and fail authority checks |
| Delete protection | Void (Cmd24) is limited to current-or-future months; past months cannot be voided from this screen |
| No confirmation on void | Cmd24 deletes the record immediately with no prompt |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 26 elements, 60 characters each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero." | Add screen, blank teacher number | SCRN5 |
| ERR,2 | "Teacher Number not exist, please check." | Teacher number not in Teacher Master | SCRN1 / SCRN5 |
| ERR,3 | "Month must not be blank." | Teaching Month blank on Enter | SCRN1 |
| ERR,4 | "Month must be in YYYYMM format." | Month fails date validation | SCRN1 |
| ERR,5 | "Please enter valid day code." | Day blank or not in SZDAYC | SCRN5 |
| ERR,6 | "School does not exist." | School not in TBLSTR | SCRN5 |
| ERR,7 | "Start time must not be blank." | Start time zero | SCRN5 |
| ERR,8 | "Start/End time must be in HH:MM format." | Time format flags from TIM501 | SCRN5 |
| ERR,9 | "End time must not be blank." | End time zero | SCRN5 |
| ERR,13 | "Teacher deployment hours record already exist." | Duplicate record | SCRN5 |
| ERR,14 | "Teacher deployment hours clashes with others." | Time-band overlap | SCRN5 |
| ERR,15 | "Total Hours must be > 0." | Computed hours not positive | SCRN5 |
| ERR,17 | "End time must be > Start Time." | End not after start | SCRN5 |
| ERR,21 | "Start time not within operation hour." (also reused for end time) | Time outside opening hours | SCRN5 |
| ERR,22 | "You are not authorised to access this school." | SGM527 failure on create | SCRN5 |
| ERR,23 | "Teacher is fixed pay teacher, not allow to create rec." | Contract covers month | SCRN5 |
| ERR,24 | "Teacher is not start teaching yet,not allow to crt rec." | No availability record covering month | SCRN5 |
| ERR,25 | "Str Time & End Time must be same Hr type-Pk/NPk/Sat/Sun." | Start and end resolve to different hour types | SCRN5 |
| ERR,26 | "End time not within operation hour." | End time outside opening hours (modification-stamped) | SCRN5 |

> **Note:** ERR,10, ERR,11, ERR,12, ERR,16, ERR,18, ERR,19, and ERR,20 are defined in the
> message array but no reference to them was found in the program logic. ERR,21 and ERR,26
> carry nearly identical meaning; both exist verbatim in source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No confirmation on void | Cmd24 deletes the deployment record immediately with no 'Are you sure?' prompt and no undo. | BR-018 |
| Unused error messages | ERR,10, 11, 12, 16, 18, 19, 20 are defined but never referenced in the logic -- remnants of an earlier design (commented-out code is noted in the Functional Specification). | -- |
| Utility availability unconfirmed | SGM525, DAT506, DAT508, and TIM501 were not found in local staging or in the shared sub-program inventory; they are called at runtime but their source could not be reviewed. Marked "Not found" per staging rules. | BR-003, BR-013 |
| Base name lookup chain key unclear | The list screen resolves a base name by chaining SGMBSE with a field whose value assignment was not visible in the reviewed logic. | -- |
| Peak type depends on default month window | Peak-type derivation compares the school opening periods against the current year's first/last day window, not against the selected month when a different month is searched. | BR-014 |
| School authority hides rows silently | Records for unauthorised schools simply do not appear; users may believe fewer deployments exist than actually do. | BR-006 |
| Program header date anomaly | The program header says "DATE WRITTEN 30 Aug 2023" while internal modification stamps reference 2016/2017 changes -- the source appears to be a re-dated derivative of an older program. | -- |

---

## 12. Considerations for Modernisation

1. **Add a void confirmation dialog.** Deletion is immediate and permanent today; a modern
   implementation should confirm and, ideally, soft-delete (status flag) instead of removing
   the record.

2. **Clarify and reuse the peak-type logic.** The hour-type derivation duplicates two nearly
   identical opening-hour scans and reuses one error message for two different failures.
   Extract it into a single reusable validation with distinct messages.

3. **Make the month restriction configurable.** New records are hard-wired to the current
   system year-month. Business rules allowing retroactive or forward deployment planning
   would need a design change.

4. **Replace the shared utilities with built-ins.** DAT507/DAT508/TIM501 equivalents are
   native in modern IBM i RPG (date, time, and duration built-in functions).

5. **Make the access level configurable.** MINLVL=1 is a compile-time constant in the CLP.

6. **Review the authority model.** Hiding unauthorised rows without any indication can hide
   genuine business data; a modern UI would show a count of hidden records or enforce
   authority at query time with an explicit message.

7. **Clean up the error message array.** Remove unused messages and fix the grammatical
   errors preserved verbatim ("not allow to crt rec.", "Str Time").

---

*End of STC883 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\STC883FM.DSPF*
*Business rules traced to local source: STC883.RPG, STC883CL.CLP*
*Document standard: Business View v2 | December 2026*