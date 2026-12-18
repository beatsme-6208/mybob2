# STC883 -- Comm. Teacher Deployment Hours Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 Process Flow Diagram | Main process flow | to be rendered separately (mermaid source in this doc) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 Component Dependency Diagram | Component dependencies | to be rendered separately (mermaid source in this doc) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 Program Call Hierarchy | Call hierarchy | to be rendered separately (mermaid source in this doc) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.5 ERD Diagram | Entity relationship diagram | to be rendered separately (mermaid source in this doc and in STC883-ERD.md) |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

---

## 1. Executive Summary

STC883CL/STC883 is the Comm. (Community) Teacher Deployment Hours Maintenance module for the
Yamaha Music (Asia) AS/400 School Administration System. It provides interactive maintenance
of the STCTDH Teacher Deployment Hours file for teachers who are NOT engaged under a
fixed-pay teaching contract ("only for YMS schools" per the program header). The module
lists deployment records for a teaching month with optional teacher/school/day filters,
applies per-record school-authority filtering, shows a detail view with the teacher's
availability envelope and audit trail, allows voiding of current-or-future month records,
and creates new deployment records with extensive validation (teacher existence and
availability, contract exclusion, school authority, day code, time band, derived peak hour
type, duplicate and clash checks).

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC883CL.CLP | CLP | 31 | BIBASSRC/SCSRC | Controller -- SGM580 auth, then CALL STC883 |
| STC883.RPG | OPM RPG | 934 | BIBASSRC/SCSRC | Main maintenance program |
| STC883FM.DSPF | DDS DSPF | 309 | BIBASSRC/SCSRC | Display file (SCRN1-SCRN5) |

### 1.2 Scope

This document covers all staged source members of the STC883 family and describes the
interfaces of every program it calls. Programs SGM525, DAT506, DAT508, and TIM501 were not
found in local staging and are marked "Not found" per the batch availability rules; their
behaviour beyond the call sites is not documented.

---

## 2. Program Overview

### 2.1 STC883CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC883CL |
| Program Type | CL (Control Language) |
| Purpose | Retrieves the IBM i user profile, calls SGM580 for School User authentication (MINLVL=1, PRGNM='STC883'), and calls STC883 with no parameters |
| Auth Check | SGM580; if CANCD2 not 'OK', jumps to END (silent exit) |
| Notes | Declares several unused variables (TCHR#, TYP, MTH, FID, LID) left over from another controller |

### 2.2 STC883 -- Main RPG Program

| Attribute | Value |
|---|---|
| Program Name | STC883 |
| Program Type | OPM RPG (fixed-format RPG/400) |
| Purpose | Subfile listing, detail view/void, and add maintenance of STCTDH deployment records |
| Entry Parameters | None |
| Subroutines | NEWOPT (reset filters/reload), LDSFLE (load one subfile page), DSPTDH (detail display), RTRTCH (teacher + availability data), CRTTDH (add record screen loop), INTSFL (clear subfile work fields) |
| Files Accessed | STCTDH (R/W/D, update file, auto-lock), STCTDHL4/STCTDHL5 (R via renamed LFs), STCMST, STCCNT, STCLAP, SGMBSE, TBLSTR, SGMOPN, SGMOPD, SCHUSR, MENUCTL, MENUPRF |
| External Calls | DAT508, DAT507, SGM525, DAT506, STC501, SGM527, SST508, TBLF03, TBLF04, TIM501 |
| Header Notes | "Comm. Teacher Deployment Hours Maintenance", written 30 Aug 2023 (Janice Tay); modification stamp 171123 (TAYLH): hour-type checks and LA effective-date check on create; internal stamps 16113/17113 on later checks |

### 2.3 STC883FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC883FM |
| Record Formats | SCRN1 (search/list, subfile control, SFLSIZ 13 / SFLPAG 12), SCRN2 (subfile row), SCRN3 (error line + function key footer, overlay), SCRN4 (detail/void), SCRN5 (add) |
| Screen Titles | 'Comm. Teacher Deployment Hrs Maintenance' (SCRN1/SCRN4/SCRN5); screen IDs STC883, STC883-2, STC883-5 |
| Last Modified | 2023-08-31 by TAYLH (TS comment) |

---

## 3. Functional Specification

### 3.1 STC883CL -- Authentication and Launch

Retrieves the user profile (RTVUSRPRF), calls SGM580 with 'SCH', the profile, MINLVL=1,
program name 'STC883'; returns user number, access level, cancel code, store number, and
special level. If the cancel code is not 'OK', the program ends silently. Otherwise calls
STC883 (no parameters).

### 3.2 STC883 -- Startup

Chains MENUCTL for the centred system name; chains MENUPRF by the IBM i user profile to get
the school user number (zero if unmapped); calls DAT508 for the current date and DAT507 to
convert it to YYYYMMDD; derives the current year-month and the current year's first/last
day window; then enters the main loop.

### 3.3 SCRN1 -- Search and List

Displays the Teaching Month (mandatory, pre-filled with the current year-month from the
search default), Teacher#, School, and Day filters. Command keys: Cmd01 Return (exit);
Cmd02 Search Teacher# (opens STC501 popup, fills Teacher#); Cmd09 Add Rec (opens SCRN5);
Enter validates and reloads the subfile. Validation order: month not blank (ERR,3); month
valid via SGM525 (ERR,4); month year range via DAT506; teacher filter exists in STCMST
(ERR,2). LDSFLE then reads STCTDHL5 by month, filtering by school, teacher, and day, and
per row: school-authority check (SGM527), community-teacher test via STCCNT, teacher name
via SST508, base name via SGMBSE, day description via TBLF04 (SZDAYC), school name via
TBLSTR. Rows are written to the SCRN2 subfile.

### 3.4 SCRN4 -- Detail View and Void

Typing 'I' in the Select column of a subfile row opens SCRN4 for that record: teacher
number/name, joined/quit dates, month, day + description, school number + name, start/end
times, total hours, peak type + description (TBLF04, SOPTYP), LA peak/non-peak/total hours
from the availability record covering the month, and the create/update audit trail with
user names resolved via SCHUSR and dates converted via DAT507. Cmd24 (Void) is enabled only
when the record month is at or after the current system year-month; it chains STCTDH and
deletes the record. Cmd01 returns to the list.

### 3.5 SCRN5 -- Add Record

Month is display-only, pre-filled with the current system year-month. The user enters the
teacher number, school, day (with a prompt-character default fetch via TBLF03), start and
end times. On Cmd07 the program validates: teacher not zero / exists (ERR,1, ERR,2);
availability record covers month (ERR,24); no contract covering month (ERR,23); school
exists (ERR,6) and user authorised (ERR,22); day valid (ERR,5); start/end present
(ERR,7, ERR,9), ordered (ERR,17), format valid and total hours computed by TIM501
(ERR,8, ERR,15); start time inside an opening hour slot and hour type derived from
SGMOPN/SGMOPD (ERR,21, ERR,25, ERR,26); no duplicate record (ERR,13); no time-band clash
with STCTDHL4 (ERR,14). On success the record is written with full create/update audit
trail and the time fields are cleared for the next entry. Cmd01 returns without writing.

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Dependencies |
|---|---|---|
| Authentication (STC883CL) | Verify School User; gate entry | SGM580 |
| Profile Mapping | Map IBM i profile to school user number | MENUPRF |
| List Loader (NEWOPT/LDSFLE) | Filtered monthly listing with authority and contract exclusions | STCTDHL5, STCMST, STCCNT, SGM527, SST508, TBLF04, TBLSTR, SGMBSE |
| Detail Handler (DSPTDH/RTRTCH) | Detail display, availability envelope, void | STCTDH, STCLAP, SCHUSR, DAT507, TBLF04 |
| Add Handler (CRTTDH) | Validated record creation | STCMST, STCLAP, STCCNT, TBLSTR, SGM527, SGMOPN, SGMOPD, TIM501, STCTDH, STCTDHL4 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC883CL authenticates via SGM580 (silent exit on failure) and calls STC883.
2. STC883 resolves header text, school user number, and current date/year-month.
3. SCRN1 is displayed with the current month pre-filled.
4. On Enter: month and teacher-filter validation; LDSFLE loads one page of filtered rows.
5. Selecting a row ('I') opens SCRN4; Cmd24 voids current/future month records.
6. Cmd09 opens SCRN5; validated Cmd07 writes a new deployment record with audit trail.
7. Cmd01 exits.

### 5.2 Process Flow Diagram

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
    F --> G{Per row: contract covers month or school not authorised}
    G -- yes --> H[Skip row]
    G -- no --> I[Show row]
    I --> J{User action}
    J -- Sel I --> K[SCRN4 detail view]
    K --> L{Month is current or future}
    L -- yes --> M[Cmd24 Void deletes record]
    J -- Cmd09 --> O[SCRN5 add record]
    O --> P[Validate teacher, contract, school, authority, day, times, peak type, duplicates, clash]
    P -- all pass --> Q[Write deployment record with audit trail]
    J -- Cmd01 --> Z
```

---

## 6. Decision Logic

### 6.1 Month Validation (SCRN1 Enter)

| Condition | Action |
|---|---|
| Month = zero | ERR,3 "Month must not be blank." |
| Month fails SGM525 date check | ERR,4 "Month must be in YYYYMM format." |
| Month fails DAT506 year range | Error text supplied by DAT506 via the ERROR parameter |

### 6.2 Row Filtering (LDSFLE)

| Condition | Action |
|---|---|
| Row school/teacher/day do not match filters | Skip row |
| Teacher's default school authority check (SGM527) fails AND record facility is non-zero | Skip row |
| Teacher's default school check fails AND facility = zero | Re-check authority for the record's school; skip if that fails |
| STCCNT has a contract period covering the month (end date 0 treated as 99999999) | Skip row (fixed-pay teacher) |

### 6.3 Void Availability (SCRN4)

| Condition | Action |
|---|---|
| Record month >= current system year-month | Cmd24 shown; deletes record on press |
| Record month < current system year-month | Cmd24 suppressed |

### 6.4 Add Validation Chain (SCRN5 Cmd07)

| Step | Condition | Error |
|---|---|---|
| 1 | Teacher number zero | ERR,1 |
| 2 | Teacher not in STCMST | ERR,2 |
| 3 | No availability record covering month | ERR,24 |
| 4 | Contract covers month | ERR,23 |
| 5 | School not in TBLSTR | ERR,6 |
| 6 | User not authorised for school | ERR,22 |
| 7 | Day blank or invalid | ERR,5 |
| 8 | Start/end blank, unordered, or bad format; hours <= 0 | ERR,7 / ERR,9 / ERR,17 / ERR,8 / ERR,15 |
| 9 | Start time outside opening hours | ERR,21 |
| 10 | End time outside opening hours; type mismatch | ERR,26 / ERR,25 |
| 11 | Duplicate record | ERR,13 |
| 12 | Time-band clash | ERR,14 |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| SCRN1 list | Program start; after any action | Waiting for filters/commands |
| Subfile loaded | Valid Enter | Rows displayed, Select='I' opens detail |
| SCRN4 detail | Select 'I' on a row | Void available if month current/future; Cmd01 returns |
| SCRN5 add | Cmd09 | Repeating entry loop; Cmd07 writes one record and stays; Cmd01 returns |
| Exit | Cmd01 on SCRN1 | Program ends |

---

## 8. Business Rules

(Embedded from STC883-Business-Rules-Wiki.md)

- **BR-001:** School User authentication required (SGM580, silent exit on failure). Source: STC883CL.CLP lines 22-26.
- **BR-002:** Minimum access level fixed at 1. Source: STC883CL.CLP line 6.
- **BR-003:** Teaching Month mandatory and must be a valid YYYYMM month; year-range checked. Source: STC883.RPG lines 120-158.
- **BR-004:** Teacher filter must exist in the Teacher Master. Source: STC883.RPG lines 161-168.
- **BR-005:** Only community (non-contract) teachers are shown; contract covering the month excludes the teacher. Source: STC883.RPG lines 279-298.
- **BR-006:** Per-record school authority filtering via SGM527; unauthorised rows silently excluded. Source: STC883.RPG lines 250-275.
- **BR-007:** Day description resolved via TBLF04 partition SZDAYC. Source: STC883.RPG lines 316-330, 382-396.
- **BR-008:** New records always use the current system year-month (month display-only). Source: STC883.RPG line 570; STC883FM.DSPF line 261.
- **BR-009:** Teacher must exist and have an availability record covering the month before creation. Source: STC883.RPG lines 609-619, 625-630.
- **BR-010:** Fixed-pay contract teachers cannot be given deployment records. Source: STC883.RPG lines 632-655.
- **BR-011:** School must exist in the directory and user must be authorised for it. Source: STC883.RPG lines 657-678.
- **BR-012:** Day code validated against SZDAYC; prompt character fetches a default day. Source: STC883.RPG lines 681-718.
- **BR-013:** Start/end times mandatory, ordered, HH:MM format; computed total must be positive. Source: STC883.RPG lines 720-766.
- **BR-014:** Peak type derived from school opening hours; start (and, per a modification, end) time must fall within an opening hour slot and both must resolve to the same hour type. Source: STC883.RPG lines 768-827.
- **BR-015:** Duplicate deployment records blocked. Source: STC883.RPG lines 829-837.
- **BR-016:** Time-band clashes with existing records blocked. Source: STC883.RPG lines 839-854.
- **BR-017:** Creation writes a full audit trail (create + update fields). Source: STC883.RPG lines 858-876.
- **BR-018:** Only current-or-future month records can be voided; void deletes immediately, no confirmation. Source: STC883.RPG lines 370-373, 454-458; STC883FM.DSPF lines 125, 191.
- **BR-019:** Detail screen shows LA peak/non-peak/total hours from the availability record covering the month. Source: STC883.RPG lines 492-542.
- **BR-020:** Teacher names built at display time by SST508. Source: STC883.RPG lines 303-309, 471-477.
- **BR-021:** School user number resolved from MENUPRF profile mapping; unmapped profiles get zero and fail authority checks. Source: STC883.RPG lines 60-62.

---

## 9. User Stories

(Embedded from STC883-User-Stories.md)

- **US-001 | Secure Access to Comm. Teacher Deployment Hours Maintenance** -- As a school administration user, I want only authorised school staff to open this module, so that deployment data is protected. Criteria: SGM580 gate at level 1; silent exit on failure; list screen opens with current month pre-filled. Covers BR-001, BR-002.
- **US-002 | Find Deployment Hours for a Month, Teacher, School, or Day** -- Criteria: month mandatory/valid; teacher filter validated; Cmd02 opens the shared teacher search; rows show teacher, base, day, school, hour type, times, hours; roll keys page. Covers BR-003..BR-007.
- **US-003 | View the Detail of a Deployment Hours Record** -- Criteria: Select 'I' opens full detail incl. availability envelope and audit trail; Cmd01 returns unchanged. Covers BR-007, BR-019, BR-020.
- **US-004 | Void a Current or Future Deployment Hours Record** -- Criteria: Void key only for current/future months; immediate delete, no confirmation. Covers BR-018.
- **US-005 | Create a New Community Teacher Deployment Hours Record** -- Criteria: full validation chain (teacher, availability, contract, school, authority, day, times, peak type, duplicate, clash); write with audit trail; repeat entry possible. Covers BR-008..BR-017.
- **US-006 | Trust That Only Relevant Teachers and Schools Appear** -- Criteria: contract teachers excluded; unauthorised-school rows hidden; unauthorised creates blocked. Covers BR-005, BR-006, BR-011.

---

## 10. Validation Rules

See the Business Rules Wiki section 6 table (V-001 .. V-021). Summary: month mandatory and
valid; teacher filter validated; on add -- teacher existence, availability coverage,
contract exclusion, school existence, school authority, day validity, time presence/order/
format, positive total hours, opening-hours containment for start and end, identical hour
type for both times, duplicate check, and clash check.

---

## 11. Business Objects

| Entity | Description | Related File | Related Processing |
|---|---|---|---|
| Teacher Deployment Hours Record | Community teacher teaching time band per month/day/school | STCTDH | List, detail, void, create |
| Teacher Master | Teacher register, names, dates, default school | STCMST | Validation, name assembly |
| Teacher Contract Periods | Fixed-pay engagement periods | STCCNT | Exclusion tests |
| Teacher Availability | LA envelope with peak/non-peak hours | STCLAP | Creation precondition, detail display |
| School Opening Hours | Opening periods and hour slots | SGMOPN, SGMOPD | Peak-type derivation |
| School Directory | School names | TBLSTR | Validation, display |
| Base Master | Base names | SGMBSE | List display |
| School User / Profile Mapping / System Control | Users, profile map, header text | SCHUSR, MENUPRF, MENUCTL | Authority, audit names, header |

---

## 12. Database Analysis

### 12.1 STCTDH -- Teacher Deployment Hours (primary, update file, auto-lock)

Composite key parts as used by the program: Hour Type, Teacher Number, Teaching Year-Month,
Teaching Day, Facility Number, YMS School Number, Start Time. Data fields: End Time, Total
Hours, Peak Type, and create/update audit date/time/user fields.

### 12.2 STCTDHL4 / STCTDHL5 -- Logical Access Paths over STCTDH

STCTDHL4 supports the clash check keyed on month/type/teacher/day; STCTDHL5 supports the
monthly listing (read by month with school/teacher/day filtering). Both rename their record
format to RSTCTDH.

### 12.3 STCMST -- Teacher Master

Read for existence, name parts (first/last/other), joined date, quit date, and default
school (used in the authority check).

### 12.4 STCCNT -- Teacher Contract Periods

Read per teacher; periods with start/end dates (YYYYMMDD); zero end date treated as
99999999. A period covering the month marks the teacher fixed-pay.

### 12.5 SGMOPN / SGMOPD -- School Opening Hours

SGMOPN read per school for periods overlapping the current year window; SGMOPD read for
slots matching the day, deriving the hour type containing the start and end times.

### 12.6 ERD Diagram

> **Figure 4 -- ERD Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD {
        char HourType
        num TeacherNumber FK
        num TeachingYearMonth
        char TeachingDay
        num SchoolNumber FK
        num StartTime
        num EndTime
        char PeakType
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        char FirstName
        char LastName
        num JoinedDate
        num QuitDate
    }
    TEACHER_CONTRACT_PERIOD {
        num TeacherNumber FK
        num StartDate
        num EndDate
    }
    TEACHER_AVAILABILITY {
        num TeacherNumber FK
        num EffectiveStartMonth
        num EffectiveEndMonth
        num PeakHours
        num NonPeakHours
    }
    SCHOOL_OPENING_HOURS_MASTER {
        num SchoolNumber PK
        num PeriodStartDate
        num PeriodEndDate
    }
    SCHOOL_OPENING_HOURS_DETAIL {
        char OpeningHourCode PK
        char DayCode PK
        num SlotStartTime PK
        char HourType
    }
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "assigned to"
    TEACHER_CONTRACT_PERIOD }o--|| TEACHER_MASTER : "covers"
    TEACHER_AVAILABILITY }o--|| TEACHER_MASTER : "envelope for"
    SCHOOL_OPENING_HOURS_MASTER ||--o{ SCHOOL_OPENING_HOURS_DETAIL : "contains slots"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i profile | SGM580 auth; MENUPRF map; DAT508/DAT507 date | School user number; current date; year-month |
| List | Month + filters | STCTDHL5 read; authority + contract filtering; name/day/school lookups | Subfile rows |
| Detail | Selected row key | STCTDH chain; STCLAP scan; SCHUSR names; DAT507 dates | Detail display fields |
| Void | Selected row key | STCTDH chain + delete (current/future months only) | Record removed |
| Add | Teacher, school, day, times | Validation chain; TIM501 hours; SGMOPN/SGMOPD peak type; duplicate/clash checks | New STCTDH record with audit trail |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search / List (STC883FM)

Header: system name (MENUCTL), date/time. Fields: Teaching Month (mandatory, 'YY / MM'
edit), Teacher#/School/Day filters ('Teacher#/School/Day:' row 5), subfile column headers
(teacher#, name, base, day, school, P/N/S, start, end, hours). Footer (SCRN3 overlay):
'Cmd 01=Return', 'Sel: I - View Detail', 'Cmd 09=Add Rec', 'Cmd 02=Search Teacher#'.

### 14.2 SCRN2 -- Subfile Row

Select flag ('I'), teacher number, teacher name (25A), base name (8A), day description,
school short name, peak type, start/end times (HH:MM edit), total hours (9,2).

### 14.3 SCRN4 -- Detail / Void (screen ID STC883-2)

Teacher number/name, joined/quit dates, month, teaching day + description, YMS school
number + name, start/end times + total hours, peak type + description, LA peak/non-peak/
total hours block, create and update audit rows with resolved user names. 'Cmd 24 = Void'
shown only when the month is current or future.

### 14.4 SCRN5 -- Add (screen ID STC883-5)

Teacher number (mandatory), month (display-only), YMS school (mandatory), teaching day
(mandatory; prompt character fetches a default), start/end times (mandatory), computed
total hours, peak type (display-only). Footer: Cmd01 Return, Cmd02 Search Teacher#,
Cmd07 Accept.

---

## 15. Reports

No report or print function exists in this module (no PRTF, no SBMPGM call in source).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | STC883CL | School User auth (MINLVL=1) | Available |
| STC501 | STC883 (Cmd02) | Teacher search popup | Available |
| SGM525 | STC883 (month validation) | Date validity check | Not found |
| DAT506 | STC883 (month validation) | Year range check | Not found |
| DAT507 | STC883 (date conversions) | YMD/DMY conversion | Available (CTLSRC) |
| DAT508 | STC883 (startup) | Current date retrieval | Not found |
| SGM527 | STC883 (authority checks) | School access authority | Available |
| SST508 | STC883 (name assembly) | 40-char teacher name from parts | Available |
| TBLF03 | STC883 (day default) | Reference table value fetch | Available (MMSRC) |
| TBLF04 | STC883 (descriptions) | Reference table description lookup | Available (MMSRC) |
| TIM501 | STC883 (add validation) | Time band arithmetic | Not found |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC883FM | STC883 | All screens (SCRN1-SCRN5) |

---

## 17. Error Handling

All messages come from the compile-time ERR array (26 elements, 60 chars). Error indicators
21-28 drive field reverse-image and cursor positioning per screen. Unused messages:
ERR,10, ERR,11, ERR,12, ERR,16, ERR,18, ERR,19, ERR,20 (defined, never referenced in the
reviewed logic). See section 10 of the Business Rules Wiki for the full message table.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='STC883'; silent exit on failure |
| School authority | SGM527 per record (list) and per school (add); unauthorised rows hidden silently |
| User number | From MENUPRF profile mapping; unmapped = 0 = authority failure |
| Void restriction | Current-or-future months only |
| No confirmation | Void deletes immediately |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> STC883CL[STC883CL controller]
    STC883CL --> SGM580[SGM580 auth gate]
    STC883CL --> STC883[STC883 main program]
    STC883 --> DAT508[DAT508 current date]
    STC883 --> DAT507[DAT507 date format]
    STC883 --> SGM525[SGM525 date check]
    STC883 --> DAT506[DAT506 year range check]
    STC883 --> STC501[STC501 teacher search popup]
    STC883 --> SGM527[SGM527 school authority]
    STC883 --> SST508[SST508 name assembly]
    STC883 --> TBLF03[TBLF03 ref table fetch]
    STC883 --> TBLF04[TBLF04 ref table description]
    STC883 --> TIM501[TIM501 time arithmetic]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC883CL | SGM580 | Authentication | Entry |
| STC883CL | STC883 | Main program | After auth |
| STC883 | DAT508 / DAT507 | Date retrieval / conversion | Startup, detail display |
| STC883 | SGM525 / DAT506 | Month validation | SCRN1 Enter |
| STC883 | STC501 | Teacher search | Cmd02 |
| STC883 | SGM527 | School authority | List rows, add |
| STC883 | SST508 | Name assembly | List rows, detail, add |
| STC883 | TBLF03 / TBLF04 | Reference tables | Day handling, descriptions |
| STC883 | TIM501 | Total hours | Add validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC883CL[STC883CL CLP] --> STC883[STC883 RPG]
    STC883 --> STC883FM[STC883FM DSPF]
    STC883 --> STCTDH[STCTDH PF update]
    STCTDH --> STCTDHL4[STCTDHL4 LF]
    STCTDH --> STCTDHL5[STCTDHL5 LF]
    STC883 --> STCMST[STCMST PF]
    STC883 --> STCCNT[STCCNT PF]
    STC883 --> STCLAP[STCLAP PF]
    STC883 --> SGMBSE[SGMBSE PF]
    STC883 --> TBLSTR[TBLSTR PF]
    STC883 --> SGMOPN[SGMOPN PF]
    SGMOPN --> SGMOPD[SGMOPD PF]
    STC883 --> SCHUSR[SCHUSR PF]
    STC883 --> MENUCTL[MENUCTL PF]
    STC883 --> MENUPRF[MENUPRF PF]
    STC883 --> UTILS[SGM580, STC501, SGM525, DAT506, DAT507, DAT508, SGM527, SST508, TBLF03, TBLF04, TIM501]
```

---

## 21. Logical Architecture

Two-tier pattern: STC883CL is a thin controller (auth + call). STC883 is a monolithic OPM
RPG program with five subroutines and no procedures. All business logic, validation, and
file I/O live in STC883. Shared utilities (date, time, reference-table, authority, search)
are called dynamically as OPM programs.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.6 |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| RPG source lines | 934 |
| Subroutines | 6 (NEWOPT, LDSFLE, DSPTDH, RTRTCH, CRTTDH, INTSFL) |
| External program calls | 11 distinct programs |
| Files accessed | 13 (incl. 2 LFs) |
| Error messages | 26 defined, 19 referenced |
| Screen formats | 5 (SCRN1-SCRN5) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Negative definition of "community teacher" | A teacher is community only if NO contract period in STCCNT covers the month. |
| Derived peak type | Hour type is never keyed by the user; it is scanned from SGMOPN/SGMOPD against the current year window. |
| Repeating entry loop | After Cmd07 write, the add screen stays open with time fields cleared for rapid batch entry. |
| Auto-lock update file | STCTDH is opened with 'A' (auto-lock) in the F-spec. |
| LF renaming | STCTDHL4/STCTDHL5 rename their record format to RSTCTDH so one work area serves all three files. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SGM525, DAT506, DAT508, TIM501 | Not found in staging or the shared sub-program inventory; marked "Not found" per batch rules. Behaviour beyond call sites undocumented. |
| STCTDH/STCMST/STCCNT/STCLAP/SGMBSE/TBLSTR DDS | Not staged locally; field meanings derived from program usage only. |
| Unused CL variables | STC883CL declares TCHR#, TYP, MTH, FID, LID that are never used -- leftovers from another controller. |

### 23.4 Commented-out / Removed Code

| Location | Content | Note |
|---|---|---|
| STC883.RPG lines 87, 331, 419 | Z-ADD0 WFID / Z-ADDSTHFID VTHFID / YTHFID assignments | Facility-number handling commented out -- facility stays zero; must be noted for migration |
| STC883.RPG line 199 | 'END TAG' | Commented end tag |
| STC883.RPG lines 816-822 | End-time opening-hour check | Added by modification stamp 16113 (not removed) |
| Program header vs stamps | Header dated 30 Aug 2023; internal stamps 16113/17113 | Source is a re-dated derivative of an older program |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Status |
|---|---|---|
| STCTDH | Teacher Deployment Hours (primary) | Not staged locally (referenced by source) |
| STCTDHL4 / STCTDHL5 | LFs over STCTDH | Not staged locally |
| STCMST | Teacher Master | Not staged locally |
| STCCNT | Teacher Contract Periods | Not staged locally |
| STCLAP | Teacher Availability | Not staged locally |
| SGMBSE | Base Master | Not staged locally |
| TBLSTR | School Directory | Not staged locally |
| SGMOPN / SGMOPD | School Opening Hours | Available (staged in SGM534 folder) |
| SCHUSR | School User | Available (staged in SGM534 folder) |
| MENUCTL | System Control | Available (CTLSRC) |
| MENUPRF | User Profile Mapping | Available (staged in SGM534 folder) |

### A.2 Programs

| Program | Role | Status |
|---|---|---|
| STC883CL | Controller | Available |
| STC883 | Main program | Available |
| SGM580 | Auth gate | Available |
| STC501 | Teacher search popup | Available |
| SGM527 | School authority | Available |
| SST508 | Name assembly | Available |
| DAT507 | Date format | Available (CTLSRC) |
| TBLF03 | Ref table fetch | Available (MMSRC) |
| TBLF04 | Ref table description | Available (MMSRC) |
| SGM525 | Date check | Not found |
| DAT506 | Year range check | Not found |
| DAT508 | Current date | Not found |
| TIM501 | Time arithmetic | Not found |

### A.3 Display Files

| File | Program | Status |
|---|---|---|
| STC883FM | STC883 | Available |
| STC501FM | STC501 (popup) | Available (per sub-program inventory) |

### A.4 Printer Files

None.

### A.5 Summary

| Category | Available | Not found / not staged | Total |
|---|---|---|---|
| Database Files | 4 | 8 | 12 |
| Programs | 9 | 4 | 13 |
| Display Files | 2 | 0 | 2 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC883CL.CLP | CLP | 31 | 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\ |
| STC883.RPG | RPG OPM | 934 | 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\ |
| STC883FM.DSPF | DDS DSPF | 309 | 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\ |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation from local staged sources (Business View v2, md only, diagrams as mermaid placeholders) |

---

## Appendix D: Program Call Matrix

### D.1 STC883CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'STC883', &CANCD2, &STRNUM, &SPELVL | School User authentication |
| 2 | STC883 | (none) | Main program |

### D.2 STC883 (11 distinct callees)

| Call Site | Called Program | Purpose |
|---|---|---|
| Startup | DAT508 | Current date |
| Startup / detail | DAT507 | Date format conversion |
| Month validation | SGM525 | Date validity |
| Month validation | DAT506 | Year range |
| Cmd02 / add | STC501 | Teacher search popup |
| List rows / add | SGM527 | School authority |
| List / detail / add | SST508 | Name assembly |
| Add (day default) | TBLF03 | Reference value fetch |
| List / detail / add | TBLF04 | Reference description lookup |
| Add validation | TIM501 | Time band arithmetic |

---

*End of STC883 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\*
*Document standard: Business View v2 | December 2026*