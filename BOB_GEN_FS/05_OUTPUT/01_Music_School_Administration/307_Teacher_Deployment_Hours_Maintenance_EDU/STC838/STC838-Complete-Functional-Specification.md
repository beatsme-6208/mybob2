# STC838 -- Teacher Deployment Hrs Mtd (EDU)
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
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 ERD Diagram | Entity relationship diagram | to be rendered separately (mermaid source in this doc and in STC838-ERD.md) |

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

STC838CL/STC838 is the Teacher Deployment Hrs Mtd (EDU) module -- the fixed-pay teacher
deployment maintenance screen ("Fixed Pay Teacher Deployment Hrs Mtd" per the source
header and screen title) -- for the Yamaha Music (Asia) AS/400 School Administration
System. It is a find-one-record workflow over the STCTDH Teacher Deployment Hours file
(record type "1", shared with the commission-teacher module STC883): the user supplies the
full record key (teacher, month, day, school-or-licensee location, start time) or picks a
record via the shared deployment enquiry (STC839); the record opens on a detail screen
where it can be viewed, amended, or deleted (current or future months only), or a new
record can be created (Cmd09). Both YMS schools (TBLSTR) and Licensee/Satellite sites
(SFCSTR) are supported. A locked-record prompt (DEV500) prevents concurrent editing.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC838CL.CLP | CLP | 35 | BIBASSRC/SCSRC | Controller -- SGM580 auth, then CALL STC838 with 6 parameters |
| STC838.RPG | OPM RPG | 920 | BIBASSRC/SCSRC | Main maintenance program |
| STC838FM.DSPF | DDS DSPF | 294 | BIBASSRC/SCSRC | Display file (SCRN1 search, SCRN2 detail) |

### 1.2 Scope

This document covers all staged source members of the STC838 family and describes the
interfaces of every program it calls. Programs SGM525, DAT506, and DAT508 were not found
in local staging and are marked "Not found" per the batch availability rules.

---

## 2. Program Overview

### 2.1 STC838CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC838CL |
| Program Type | CL (Control Language) |
| Purpose | Retrieves the IBM i user profile, calls SGM580 (area 'SCH', MINLVL=1, PRGNM='STC838'), then calls STC838 with six parameters (teacher#, month, day, franchise, school, start time) |
| Auth Check | SGM580; if CANCD2 not 'OK', silent exit |
| Notes | The six parameters are declared without initial values, so they always arrive zero/blank (dead parameters) |

### 2.2 STC838 -- Main RPG Program

| Attribute | Value |
|---|---|
| Program Name | STC838 |
| Program Type | OPM RPG (fixed-format RPG/400) |
| Purpose | Find/view/amend/delete one deployment record; create new records |
| Entry Parameters | 6: teacher#, month (YYYYMM), day, franchise id, school id, start time |
| Subroutines | INTDTL (clear detail fields), LDHDR (load record header for detail display), RTRTCH (teacher name/dates + LA hours) |
| Files Accessed | STCTDH (R/W/U/D, update file, auto-lock), STCMST, STCLAP, TBLSTR, SFCSTR, SCHUSR, MENUCTL, MENUPRF |
| External Calls | DAT508, DAT507, SGM525, DAT506, STC839, STC501, SGM526, SFC667, SST508, TBLF03, TBLF04, DEV500 |
| Header Notes | "Fixed Pay Tchr Deployment Hours Maintenance", modified 16 Aug 2017; stamp 220622 (TAYLH): recompile, screen header text change |

### 2.3 STC838FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC838FM |
| Record Formats | SCRN1 (search form, screen ID STC838-1), SCRN2 (detail / new / amend / delete, screen ID STC838-2) |
| Screen Title | 'Fixed Pay Teacher Deployment Hrs- Mtd' (both formats) |
| Last Modified | 2022-06-22 by TAYLH (TS comment) |

---

## 3. Functional Specification

### 3.1 STC838CL -- Authentication and Launch

RTVUSRPRF; CALL SGM580 ('SCH', profile, MINLVL=1, program 'STC838'); silent exit unless
'OK'; CALL STC838 with the six (unset) parameters.

### 3.2 STC838 -- Startup and Search Form (SCRN1)

Resolves the school user number from MENUPRF (zero if unmapped), chains MENUCTL for header
text, gets the system date (DAT508/DAT507), and computes the current system year-month.
The search form takes teacher number, month, day, licensee/satellite id, school, and start
time. Shared searches: Cmd02 -> STC839 (returns the full key and jumps to lookup); Cmd03
-> STC501 (teacher); Cmd04 -> SGM526 (authorised school; clears licensee fields);
Cmd05 -> SFC667 (licensee/satellite). Cmd09 clears the screen and opens SCRN2 in
new-record mode.

On Enter, the search form validates: teacher not zero (ERR,1) / exists (ERR,2); month not
blank (ERR,3) / valid (ERR,4) / year range (DAT506 message); day valid (ERR,5, with '?'
default fetch via TBLF03); location exists -- TBLSTR when franchise is zero, else SFCSTR
(ERR,6); start time entered (ERR,7) and valid HH:MM (ERR,8); full-key chain on STCTDH --
not found gives ERR,11.

### 3.3 Locked-Record Handling (GETDAT)

When the chained record is found but locked by another user (indicator 98), the program
calls DEV500 with program name 'STC838', file name 'STCTDH', and warning ERR,12. The first
prompt option exits the program; any other answer re-checks the lock (looping prompt).

### 3.4 Detail Screen (SCRN2) -- View, Amend, Delete

LDHDR loads the record: if the record month is at or after the current system month, the
editability indicator is set (fields become editable); day and peak descriptions via
TBLF04; location name via TBLSTR or SFCSTR; create/update dates converted via DAT507;
user names via SCHUSR; teacher data and LA hours via RTRTCH (STCMST + SST508 + STCLAP
scan). Cmd24 (Delete, existing records with current/future month only) re-chains by the
original key (KEYSX) and deletes; success message ERR,18 is shown and control returns to
the search form. Cmd07 (Accept, current/future month or new record) validates and writes.

### 3.5 Validation on Accept (SCRN2)

New-record path: teacher (ERR,1/2), month (ERR,3/4, DAT506), month >= system month
(ERR,16). Existing and new: day (ERR,5, '?' default), location (ERR,6), start time
(ERR,7/8), end time (ERR,9/10), hours auto-fill when zero (end hour minus start hour),
end >= start (ERR,17), hours non-zero (ERR,15), peak type valid SOPTYP code (ERR,14,
'?' default fetch). New records only: duplicate full-key check (ERR,13). On Cmd07: new
records are WRITTEN with full create/update audit; existing records are re-chained by
KEYSX and UPDATED (day, franchise, school, peak, times, hours, update audit only) --
teacher, month, and type are never changed. After save, fields are cleared and control
returns to the search form (START).

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Dependencies |
|---|---|---|
| Authentication (STC838CL) | Verify school-area authority; gate entry | SGM580 |
| Search Controller (SCRN1) | Key validation; shared searches; record lookup | STC501, STC839, SGM526, SFC667, STCTDH |
| Lock Resolver (GETDAT) | Locked-record prompt loop | DEV500 |
| Detail Loader (LDHDR/RTRTCH) | Display record + teacher + LA hours + audit names | STCMST, STCLAP, SST508, SCHUSR, DAT507, TBLF04, TBLSTR, SFCSTR |
| Record Manager | Create / amend / delete with validation | STCTDH, TBLF03, TBLF04 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC838CL authenticates via SGM580 (silent exit on failure) and calls STC838.
2. STC838 resolves user number, header text, and system date; shows the search form.
3. The user enters the full key or uses the shared searches; Enter validates and looks up
   the record; a locked record triggers the DEV500 resolve-usage prompt.
4. The record opens on SCRN2; past-month records are view-only; current/future months can
   be amended (Cmd07) or deleted (Cmd24).
5. Cmd09 from the search form creates a new record (validated write on Cmd07).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC838CL starts] --> B[Call SGM580 area SCH min level 1 program STC838]
    B --> C{Return is OK}
    C -- no --> D[End program silently]
    C -- yes --> E[Call STC838 with six zero or blank parameters]
    E --> F[Read user profile and system control, get system date]
    F --> G[Show search form SCRN1]
    G --> H{User action}
    H -- Cmd 01 --> D
    H -- Cmd 02 --> I[Call STC839 enquiry, take full key]
    I --> J[Validate teacher, month, day, location, start time]
    H -- Cmd 03 04 05 searches --> G
    H -- Enter with full key --> J
    J -- validation error --> G
    J -- record found --> K{Record locked by another user}
    K -- yes --> L[DEV500 prompt resolve usage]
    L -- exit option --> D
    K -- no --> M[Load record into detail screen SCRN2]
    G -- Cmd 09 --> N[Detail screen new-record mode]
    M --> O{User action on SCRN2}
    N --> O
    O -- past month view only --> G
    O -- Cmd 24 delete current or later --> P[Re-read and delete, show success message]
    P --> G
    O -- Cmd 07 accept --> Q{Validate and branch}
    Q -- new no duplicate --> R[Write record with create and update audit]
    Q -- existing --> S[Re-read and update fields plus update audit]
    R --> G
    S --> G
```

---

## 6. Decision Logic

### 6.1 Search Form Validation Chain

| Condition | Action |
|---|---|
| Teacher number zero | ERR,1 |
| Teacher not in STCMST | ERR,2 |
| Month zero / invalid / out of range | ERR,3 / ERR,4 / DAT506 message |
| Day blank or invalid | ERR,5 ('?' fetches TBLF03 default) |
| Location missing (TBLSTR or SFCSTR) | ERR,6 |
| Start time zero or invalid | ERR,7 / ERR,8 |
| Full key not found | ERR,11 |
| Record locked | DEV500 prompt loop (ERR,12 text) |

### 6.2 Amend vs View-Only vs New

| Condition | Behaviour |
|---|---|
| Record month < system month | View-only; edit keys suppressed (SCRN2 indicator conditions) |
| Record month >= system month | Editable; Cmd07 Accept, Cmd24 Delete available |
| New record (Cmd09) | All fields editable; duplicate check applies; month must be >= system month |

### 6.3 Accept Branching

| Condition | Action |
|---|---|
| New record, no duplicate | WRITER STCTDH with full create/update audit |
| Existing record still found | UPDATR with updated fields + update audit only |
| Existing record gone | Silent no-op |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| SCRN1 search | Program start; after each save/delete | Waiting for key or commands |
| Locked prompt | Chain finds locked record | Loop until free or exit |
| SCRN2 view-only | Record month < system month | Cmd01 only |
| SCRN2 editable | Record month >= system month | Amend / delete |
| SCRN2 new | Cmd09 | Create loop; Cmd07 writes, Cmd01 returns |
| Exit | Cmd01 on SCRN1; DEV500 exit option | Program ends |

---

## 8. Business Rules

(Embedded from STC838-Business-Rules-Wiki.md)

- **BR-001:** School-area user authentication required (SGM580, area 'SCH', silent exit). Source: STC838CL.CLP lines 25-29.
- **BR-002:** Minimum access level 1, hard-coded. Source: STC838CL.CLP line 6.
- **BR-003:** Full record key required on the search form. Source: STC838.RPG lines 47-55, 305-310.
- **BR-004:** Teacher number must be entered and must exist. Source: STC838.RPG lines 171-184, 417-430.
- **BR-005:** Month must be entered, valid, and within the year range. Source: STC838.RPG lines 186-224, 432-470.
- **BR-006:** Day code must be a valid SZDAYC value ('?' default fetch). Source: STC838.RPG lines 226-264, 483-519.
- **BR-007:** Location must exist -- YMS school (TBLSTR) or licensee site (SFCSTR). Source: STC838.RPG lines 266-285, 522-541.
- **BR-008:** Start time must be entered and valid HH:MM. Source: STC838.RPG lines 287-303, 543-560.
- **BR-009:** Locked record triggers DEV500 resolve-usage prompt; exit option ends, other answers re-check. Source: STC838.RPG lines 316-343.
- **BR-010:** Past-month records are view-only. Source: STC838.RPG lines 703-706; STC838FM key conditions.
- **BR-011:** Detail shows LA hours covering the record's month (total = peak + non-peak). Source: STC838.RPG lines 849-899.
- **BR-012:** New/amended records must be for the current month or later. Source: STC838.RPG lines 473-478.
- **BR-013:** End time must be entered, valid, and not earlier than start. Source: STC838.RPG lines 562-589.
- **BR-014:** Total hours mandatory; auto-fill = end hour minus start hour (whole hours). Source: STC838.RPG lines 580-596.
- **BR-015:** Peak type must be a valid P/N/S code ('?' default fetch). Source: STC838.RPG lines 598-635.
- **BR-016:** Duplicate full-key records rejected. Source: STC838.RPG lines 638-646.
- **BR-017:** No time-clash check in this module. Source: absence of clash scan in staged source.
- **BR-018:** Create/update audit stamped at write; amend refreshes update audit only. Source: STC838.RPG lines 664-669, 685-687.
- **BR-019:** Delete immediate with success message, current/future months only. Source: STC838.RPG lines 403-410.
- **BR-020:** Fixed-pay variant sharing file STCTDH type "1" with STC883, no pay-type segregation. Source: STC838.RPG header; STC838FM title.
- **BR-021:** Controller parameters passed but effectively unused (dead parameters). Source: STC838CL.CLP lines 12-18, 32-33.

---

## 9. User Stories

(Embedded from STC838-User-Stories.md)

- **US-001 | Secure Access to Fixed Pay Teacher Deployment Maintenance** -- authority gate before first screen; silent exit on failure.
- **US-002 | Prevent Two Users Editing the Same Record** -- DEV500 locked-record prompt; exit ends the module; other answers re-check; record held with lock while open.
- **US-003 | Find a Deployment Record by Its Key Details** -- five key parts validated (01-08); full-key lookup (11); detail screen with teacher dates, LA hours, day name, peak description, location name, audit lines.
- **US-004 | Find a Record Using the Shared Searches** -- Cmd02 STC839 deployment enquiry returns the full key; Cmd03/04/05 teacher/school/licensee searches; Cmd09 opens new-record mode.
- **US-005 | Create a New Deployment Record** -- full validation chain (01-17 incl. month >= system month, duplicate 13); audit stamped on write; Cmd01 discards.
- **US-006 | Amend a Deployment Record** -- current/future months only; same field validations; Cmd07 re-reads and updates day/franchise/location/peak/times/hours + update audit; vanished record is a silent no-op.
- **US-007 | Delete a Deployment Record** -- Cmd24 for current/future months; re-read then delete; success message 18; past months cannot be deleted.

---

## 10. Validation Rules

See Business Rules Wiki section 6 (18 rules, all messages reachable in the current
source). Highlights: teacher 01/02; month 03/04/DAT506/16; day 05; location 06; times
07/08/09/10/17; hours 15 (auto-fill); peak 14; duplicate 13; existence 11; lock prompt 12.

---

## 11. Business Objects

| Entity | Description | Related File | Related Processing |
|---|---|---|---|
| Teacher Deployment Hours Record | Fixed-pay teaching time band per month/day/location | STCTDH | Find, view, amend, delete, create |
| Teacher Master | Teacher register | STCMST | Validation, name/dates display |
| Teacher Letter of Appointment | LA hours envelope | STCLAP | Detail display |
| School Master | YMS school directory | TBLSTR | Validation, name display |
| Licensee/Satellite Site | Licensee sites | SFCSTR | Validation, description display |
| School User / Profile Mapping / System Control | Users, map, header | SCHUSR, MENUPRF, MENUCTL | Audit names, user number, header |

---

## 12. Database Analysis

### 12.1 STCTDH -- Teacher Deployment Hours (primary, update file, auto-lock)

Full key: type + teacher + month + day + franchise + school + start time. Data fields:
end time, total hours, peak type, audit date/time/user pairs.

### 12.2 STCMST / STCLAP -- Teacher Master and Appointment

Read-only: teacher validation, name parts, joined/quit dates; LA peak/non-peak hours for
the covering appointment period (zero end month = open-ended).

### 12.3 TBLSTR / SFCSTR -- Location Directories

TBLSTR for YMS schools (franchise = 0); SFCSTR keyed franchise + location for licensee
sites. Both supply display names.

### 12.4 ERD Diagram

> **Figure 4 -- ERD Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD {
        char HourType
        num TeacherNumber FK
        num TeachingYearMonth
        char TeachingDay
        num FranchiseNumber
        num SchoolNumber FK
        num StartTime
        num EndTime
        num TotalHours
        char PeakType
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        char FirstName
        char LastName
        num JoinedDate
        num QuitDate
    }
    TEACHER_APPOINTMENT {
        num TeacherNumber FK
        num EffectiveStartMonth
        num EffectiveEndMonth
        num PeakHours
        num NonPeakHours
    }
    SCHOOL_MASTER {
        num SchoolNumber PK
        char SchoolName
    }
    LICENSEE_SATELLITE_SITE {
        num FranchiseNumber PK
        num LocationNumber PK
        char LocationDescription
    }
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "assigned to"
    TEACHER_APPOINTMENT }o--|| TEACHER_MASTER : "envelope for"
    TEACHER_DEPLOYMENT_RECORD }o--o| SCHOOL_MASTER : "at YMS school"
    TEACHER_DEPLOYMENT_RECORD }o--o| LICENSEE_SATELLITE_SITE : "at licensee site"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i profile | MENUPRF map; MENUCTL chain; DAT508/DAT507 date | User number; header; system year-month |
| Search | Key fields | Validation; STCTDH chain; DEV500 if locked | Found record or error |
| Detail load | Record key | LDHDR + RTRTCH; TBLF04 descriptions; DAT507 dates; SCHUSR names | Display fields incl. LA hours |
| Amend | Edited fields | Validation; re-chain KEYSX; UPDATR | Updated record + update audit |
| Create | All fields | Validation; duplicate check; WRITER | New record + full audit |
| Delete | Record key | Re-chain KEYSX; DELETE | Record removed; ERR,18 message |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Form (screen ID STC838-1)

Header: system name (MENUCTL), title 'Fixed Pay Teacher Deployment Hrs- Mtd', date/time.
Fields: Teacher Number (row 6, name at right), Month (row 8), Day (row 10, '?' prompt +
description), Licensee/Satellite Id (row 12), School (row 14 + location name), Start Time
(row 16, HH:MM edit). Keys: Cmd01 Return, Cmd02 Search Deployment, Cmd03 Search Teacher,
Cmd04 Search School, Cmd05 Search Licensee, Cmd07 Accept, Cmd09 Add. Error line row 19.

### 14.2 SCRN2 -- Detail / New / Amend / Delete (screen ID STC838-2)

Teacher number/name, joined/quit dates, month, teaching day + description, Licensee/
Satellite Id, YMS Sch/Licensee + name, start/end times, total hours (editable), peak type
+ description, LA Peak/Non-Peak/Total hours block, Create and Update Date/Time/By audit
rows. Keys by state: Cmd01 always; Cmd03 (new only); Cmd04/Cmd05/Cmd07 (existing,
current/future month, or new); Cmd24 Delete (existing, current/future month). Past-month
records: everything display-only (protected/protection indicators in DDS).

---

## 15. Reports

No report or print function exists in this module (no PRTF, no SBMPGM call in source).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | STC838CL | School-area auth (MINLVL=1) | Available |
| STC839 | STC838 (Cmd02) | Deployment enquiry, returns full key | Available (staged) |
| STC501 | STC838 (Cmd03) | Teacher search | Available |
| SGM526 | STC838 (Cmd04) | Authorised school search | Available |
| SFC667 | STC838 (Cmd05) | Licensee/satellite enquiry | Available (staged) |
| DEV500 | STC838 (GETDAT) | Locked-record dialog prompt | Available (CTLSRC) |
| SST508 | STC838 (RTRTCH) | Name assembly | Available |
| SGM525 | STC838 (month validation) | Date validity check | Not found |
| DAT506 | STC838 (month validation) | Year range check | Not found |
| DAT507 | STC838 (date conversions) | YMD/DMY conversion | Available (CTLSRC) |
| DAT508 | STC838 (startup) | Current date retrieval | Not found |
| TBLF03 | STC838 ('?' defaults) | Reference value fetch | Available (MMSRC) |
| TBLF04 | STC838 (descriptions) | Reference description lookup | Available (MMSRC) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC838FM | STC838 | SCRN1 + SCRN2 |

---

## 17. Error Handling

Compile-time ERR array (20 elements defined; 18 messages referenced -- ERR,19 and ERR,20
unused). Messages 01-18 documented in the Business Rules Wiki section 10. The DEV500
prompt carries message 12 verbatim ("Determine who is using LA record before pressing
Cmd 05.") -- carry-over wording noted in Known Gaps.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, area 'SCH', MINLVL=1, PRGNM='STC838'; silent exit on failure |
| School search scope | Cmd04 search called with the acting user's registered number (authorised schools only) |
| Record locking | Auto-lock update file; DEV500 prompt blocks opening records held by others |
| Change control | Amend/delete limited to current-or-future months; past months view-only |
| No per-record authority check | No SGM527-style filter in this module |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> STC838CL[STC838CL controller]
    STC838CL --> SGM580[SGM580 auth gate]
    STC838CL --> STC838[STC838 main program]
    STC838 --> DAT508[DAT508 current date]
    STC838 --> DAT507[DAT507 date format]
    STC838 --> SGM525[SGM525 date check]
    STC838 --> DAT506[DAT506 year range check]
    STC838 --> STC839[STC839 deployment enquiry]
    STC838 --> STC501[STC501 teacher search]
    STC838 --> SGM526[SGM526 school search]
    STC838 --> SFC667[SFC667 licensee enquiry]
    STC838 --> DEV500[DEV500 lock prompt]
    STC838 --> SST508[SST508 name assembly]
    STC838 --> TBLF03[TBLF03 ref table fetch]
    STC838 --> TBLF04[TBLF04 ref table description]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC838CL | SGM580 | Authentication | Entry |
| STC838CL | STC838 | Main program | After auth |
| STC838 | DAT508 / DAT507 | Date retrieval / conversion | Startup, detail |
| STC838 | SGM525 / DAT506 | Month validation | Enter / Accept |
| STC838 | STC839 | Deployment enquiry | Cmd02 |
| STC838 | STC501 / SGM526 / SFC667 | Shared searches | Cmd03 / 04 / 05 |
| STC838 | DEV500 | Locked-record prompt | GETDAT |
| STC838 | SST508 | Name assembly | RTRTCH |
| STC838 | TBLF03 / TBLF04 | Reference tables | '?' defaults, descriptions |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC838CL[STC838CL CLP] --> STC838[STC838 RPG]
    STC838 --> STC838FM[STC838FM DSPF]
    STC838 --> STCTDH[STCTDH PF update]
    STC838 --> STCMST[STCMST PF]
    STC838 --> STCLAP[STCLAP PF]
    STC838 --> TBLSTR[TBLSTR PF]
    STC838 --> SFCSTR[SFCSTR PF]
    STC838 --> SCHUSR[SCHUSR PF]
    STC838 --> MENUCTL[MENUCTL PF]
    STC838 --> MENUPRF[MENUPRF PF]
    STC838 --> UTILS[SGM580, STC839, STC501, SGM526, SFC667, DEV500, SST508, SGM525, DAT506, DAT507, DAT508, TBLF03, TBLF04]
```

---

## 21. Logical Architecture

Two-tier pattern: STC838CL is a thin controller (auth + call). STC838 is a monolithic OPM
RPG program with three subroutines (INTDTL, LDHDR, RTRTCH). All business logic, validation,
and file I/O live in STC838. Shared utilities are called dynamically as OPM programs.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| RPG source lines | 920 |
| Subroutines | 3 (INTDTL, LDHDR, RTRTCH) |
| External program calls | 13 distinct programs |
| Files accessed | 8 |
| Error messages | 20 defined, 18 referenced |
| Screen formats | 2 (SCRN1, SCRN2) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Find-one-record workflow | No subfile; the full 7-part key identifies the record, or STC839 supplies it. |
| Location polymorphism | Every location operation branches on the franchise number (TBLSTR vs SFCSTR). |
| Locked-record prompt loop | DEV500 called repeatedly until the record frees or the user exits. |
| Dead parameters | The controller's six parameters are never set; the RPG *ENTRY PLIST consumes them but they are always zero/blank. |
| Kepts + indicators | SCRN2 uses KEEP with N51/N61 indicator conditions to switch between new, view-only, and editable modes on one record format. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SGM525, DAT506, DAT508 | Not found in staging or the shared sub-program inventory; marked "Not found" per batch rules. |
| STCTDH/STCMST/STCLAP/TBLSTR/SFCSTR DDS | Not staged locally; field meanings derived from program usage only. |
| W-spec section | The staged RPG copy has no working-storage section; intermediate variable formats cannot be confirmed. |

### 23.4 Commented-out / Removed Code

| Location | Content | Note |
|---|---|---|
| STC838.RPG lines 92, 95, 346, 351 etc. | Several C-spec lines carry stray continuation markers or commented tags (e.g. 'START TAG', 'SCR01 TAG', 'END TAG' shown commented) | Control flow relies on fall-through labels; the comments are legacy artifacts |
| Message 12 text | "Determine who is using LA record before pressing Cmd 05." | Carry-over wording from a related program; does not match this screen |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Status |
|---|---|---|
| STCTDH | Teacher Deployment Hours (primary, update) | Not staged locally (referenced by source) |
| STCMST | Teacher Master | Not staged locally |
| STCLAP | Teacher Letter of Appointment | Not staged locally |
| TBLSTR | School Master | Not staged locally |
| SFCSTR | Licensee/Satellite | Not staged locally |
| SCHUSR | School User | Available (staged in SGM534 folder) |
| MENUCTL | System Control | Available (CTLSRC) |
| MENUPRF | User Profile Mapping | Available (staged in SGM534 folder) |

### A.2 Programs

| Program | Role | Status |
|---|---|---|
| STC838CL | Controller | Available |
| STC838 | Main program | Available |
| SGM580 | Auth gate | Available |
| STC839 | Deployment enquiry | Available (staged) |
| STC501 | Teacher search | Available |
| SGM526 | School search | Available |
| SFC667 | Licensee enquiry | Available (staged) |
| DEV500 | Lock prompt | Available (CTLSRC) |
| SST508 | Name assembly | Available |
| DAT507 | Date format | Available (CTLSRC) |
| TBLF03 | Ref table fetch | Available (MMSRC) |
| TBLF04 | Ref table description | Available (MMSRC) |
| SGM525 | Date check | Not found |
| DAT506 | Year range check | Not found |
| DAT508 | Current date | Not found |

### A.3 Display Files

| File | Program | Status |
|---|---|---|
| STC838FM | STC838 | Available |

### A.4 Printer Files

None.

### A.5 Summary

| Category | Available | Not found / not staged | Total |
|---|---|---|---|
| Database Files | 3 | 5 | 8 |
| Programs | 12 | 3 | 15 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC838CL.CLP | CLP | 35 | 01_SOURCE_FILE\STC838_Teacher_Deployment_Hours_Maintenance_EDU\ |
| STC838.RPG | RPG OPM | 920 | 01_SOURCE_FILE\STC838_Teacher_Deployment_Hours_Maintenance_EDU\ |
| STC838FM.DSPF | DDS DSPF | 294 | 01_SOURCE_FILE\STC838_Teacher_Deployment_Hours_Maintenance_EDU\ |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation from local staged sources (Business View v2, md only, diagrams as mermaid placeholders) |

---

## Appendix D: Program Call Matrix

### D.1 STC838CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'STC838', &CANCD2, &STRNUM, &SPELVL | School-area authentication |
| 2 | STC838 | &TCHR#, &MTH, &DAY, &FID, &LID, &STI (all unset) | Main program |

### D.2 STC838 (13 distinct callees)

| Call Site | Called Program | Purpose |
|---|---|---|
| Startup | DAT508 | Current date |
| Startup / detail / RTRTCH | DAT507 | Date format conversion |
| Month validation | SGM525 | Date validity |
| Month validation | DAT506 | Year range |
| Cmd02 | STC839 | Deployment enquiry |
| Cmd03 | STC501 | Teacher search |
| Cmd04 | SGM526 | School search |
| Cmd05 | SFC667 | Licensee enquiry |
| GETDAT | DEV500 | Locked-record prompt |
| RTRTCH | SST508 | Name assembly |
| '?' defaults | TBLF03 | Reference value fetch |
| Descriptions | TBLF04 | Reference description lookup |

---

*End of STC838 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC838_Teacher_Deployment_Hours_Maintenance_EDU\*
*Document standard: Business View v2 | December 2026*