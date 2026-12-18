# STC721 -- Teacher Class Relief Entry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source in this doc |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately | Sections 9A and 12.3 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

Teacher Class Relief Entry (STC721) is the entry point for arranging replacement
teaching coverage when a teacher is on leave. The program is a thin selector: the user
supplies a Leave Application number -- by searching (Cmd02, delegated to STC720) or by
typing it -- and the program validates it against the Leave Application master
(STCAPL): the number must not be blank, must exist, and the application must not be
VOIDED. On success, the program calls the relief entry detail program STC722 with the
logged-in user's teacher number and the application number. STC721 itself performs no
writes.

The program header names it "Teacher Medical Leave Class Relief Entry" (created
12 Mar 2013; display header text changed 15 Oct 2014).

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC721CL.CLP | CL controller -- authentication and launch | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\ |
| STC721.RPG | Main program -- selector screen logic | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\ |
| STC721FM.DSPF | Display file -- record format SCRN1 | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\ |

### 1.2 Scope

In scope: authentication, the SCRN1 selector screen, the validation chain, the handoff
to STC722. Out of scope (not staged): STC720 (application search), STC722 (relief
entry detail) -- their internals are "Unable to determine from source code."

---

## 2. Program Overview

### 2.1 STC721CL -- CL Controller

Declares variables (including &PRGNM = 'STC721', &MINLVL = 1, &INNBR = 0), retrieves
the IBM i user profile, calls SGM580 for the School User authority check, and exits
silently if the cancellation code is not 'OK'. On success it calls STC721 passing the
teacher number returned for the school user.

### 2.2 STC721 -- Teacher Class Relief Entry RPG

Fixed-format RPG with one display loop (START tag). Files: STC721FM (WORKSTN), MENUCTL
(and STCAPL as keyed disk file). Error routine 1 declared. The program:

1. Chains MENUCTL (screen control text).
2. Calls DAT508 and DAT507 to build the century-inclusive display date.
3. Loops on EXFMT SCRN1, handling Cmd01 (exit), Cmd02 (search via STC720), and
   Cmd07/Enter (validate the entered application number).
4. On a valid, non-void application, calls STC722 with the teacher number and
   application number, then redisplays.

### 2.3 STC721FM -- Display File

Record format SCRN1: title 'Teacher Class Relief Entry', program ID 'STC721',
centred system date (SCDATE, edit word '  /  /    '), system time, control text fields
referenced from MENUCTL (CTLCTR line 1, CTLSCR line 21), a red 60-character ERROR
message field (line 19), command hints (Cmd01 Return, Cmd02 Search Application#,
Cmd07 Accept), and the Leave Application number input field (MAPP#, 8-digit numeric,
zero-suppressed display, unprotected). Function keys CF01/CF02/CF07; roll keys
ROLLUP(88)/ROLLDOWN(89) declared.

---

## 3. Functional Specification

### 3.1 STC721CL -- User Authentication and Program Launch

Retrieve the job's user profile; call SGM580 with 'SCH', the user profile, minimum
level 1, the teacher-number variable (filled by SGM580), the user level out-parameter,
program name 'STC721', cancellation code, school number, and special level. If the
cancellation code is not 'OK', end. Otherwise call STC721 with the teacher number.

### 3.2 STC721 -- Mainline Initialisation

Chain MENUCTL; call DAT508 (century-inclusive date into SCDATE) and DAT507 (DMY to
YMD conversion) to derive CURDTE; read the system time.

### 3.3 STC721 -- SCRN1 Command Key Routing

After each EXFMT: clear display indicators 21-28 and the ERROR field. Cmd01 ends the
program. Cmd02 runs the search flow (3.4). Any other key path validates the entered
number (3.5); plain Enter returns to the display step.

### 3.4 STC721 -- Search Flow (Cmd02)

Call STC720 with the application-number field (STC720 fills it with the user's
selection; the earlier call to STC723 is commented out). Zero returned -> error 01.
Chain STCAPL: not found -> error 02; status 'V' -> error 04. A valid selection jumps
to the relief-entry handoff (3.6).

### 3.5 STC721 -- Accept / Enter Validation Chain

Zero/blank number -> error 01. Chain STCAPL: not found -> error 02; status 'V' ->
error 04. When validation passes and Cmd07 was pressed, fall through to the
handoff; Enter alone redisplays the screen.

### 3.6 STC721 -- Relief Entry Handoff (NEXTS)

Call STC722 with parameters INNUMB (teacher number from authentication) and MAPP#
(validated application number), then return to the display step.

---

## 4. Logical Application Structure

| Component | Responsibility |
|---|---|
| STC721CL | Authentication gate; teacher-number capture |
| STC721 | Selector screen; application validation; dispatch to STC722 |
| STC720 (not staged) | Leave application search list |
| STC722 (not staged) | Class relief entry detail screens |
| DAT507 / DAT508 | Date utilities |
| SGM580 | School User authority check |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the module after an SGM580 authority check. The screen shows the system
date/time and one input field. The user either searches (Cmd02 -> STC720) or types a
Leave Application number. Both paths validate the number against STCAPL (non-blank,
exists, not VOIDED). A valid selection triggers the call to STC722 with the
authenticated teacher number and the application number; control returns to the
selector afterwards. Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module SCRN1] --> B{Cmd01 Return}
    B -->|yes| Z[End program]
    B -->|no| C{Cmd02 Search Application Number}
    C -->|yes| D[Call STC720 leave application search]
    D --> E{Application number returned}
    E -->|zero| F[Error: Leave Application number must not be blank]
    E -->|returned| G[Chain leave application master]
    G --> H{Record found}
    H -->|no| I[Error: Leave application does not exist]
    H -->|yes| J{Status is VOIDED}
    J -->|yes| K[Error: batch VOIDED not allowed to proceed]
    J -->|no| N[Call STC722 relief entry detail with teacher number and application number]
    C -->|no| L{Application number entered and valid}
    L -->|blank| F
    L -->|not found| I
    L -->|voided| K
    L -->|valid, Cmd07 Accept| N
    L -->|valid, Enter only| A
    F --> A
    I --> A
    K --> A
    N --> A
```

---

## 6. Decision Logic

### 6.1 Cmd02 vs Cmd07/Enter

Cmd02 fills the number from STC720 and, on success, goes straight to the handoff.
Cmd07/Enter validate the typed number; only Cmd07 (Accept) proceeds to the handoff --
Enter redisplays.

### 6.2 Validation Chain (shared)

Blank/zero -> ERR 01; no STCAPL record -> ERR 02; SAPSTS = 'V' -> ERR 04; otherwise
pass.

### 6.3 Status Test

Only 'V' is special-cased. Any other status value passes -- the source does not
whitelist active statuses.

---

## 7. State Transitions

STC721 does not change any record. The only state observed is the Leave Application
status: applications with status 'V' (VOIDED) are refused; all other statuses are
accepted for relief entry. Full status lifecycle: Unable to determine from source
code.

---

## 8. Business Rules

### BR-001: School User Authentication Required

Only users with a registered School User account (access level 1 or higher) can open
this module. STC721CL retrieves the IBM i user profile and calls SGM580 with program
name 'STC721' and minimum level 1; failure ends the program silently.
Source: STC721CL.CLP lines 20-29.

### BR-002: Leave Application Number Cannot Be Blank

A Leave Application number must be supplied before the module proceeds; blank/zero on
Accept or a zero search result shows "Leave Application# must not be BLANK !".
Source: STC721.RPG lines 76-80; message table line 112.

### BR-003: Leave Application Must Exist in the Leave Application Master

The number must match an STCAPL record; otherwise "Leave Application# is not exist,
please check !".
Source: STC721.RPG lines 57-62 / 82-87; message table line 113.

### BR-004: VOIDED Leave Applications Are Blocked

Status 'V' shows "Leave Application batch is VOIDED, not allowed to proceed!" and
stops processing.
Source: STC721.RPG lines 64-68 / 89-93; message table line 115.

### BR-005: Search (Cmd02) Delegates to the Application Search Program

Cmd02 calls STC720, which fills the application number; the picked number is validated
by the same chain. The call to STC723 is commented out in the source.
Source: STC721.RPG lines 50-74, line 53.

### BR-006: Class Relief Entry Is Delegated to STC722

On a valid selection the module calls STC722 with the teacher number and application
number; STC722's internals are not staged.
Source: STC721.RPG lines 98-104.

### BR-007: Teacher Number Comes from the Authenticated School User

The teacher number is captured by SGM580 from the user profile and passed through the
CLP; relief entry is always tied to the authenticated teacher.
Source: STC721CL.CLP lines 8/21-22/29; STC721.RPG lines 23-24.

### BR-008: Cmd01 Returns; Enter Alone Only Redisplays

Cmd01 exits; Enter validates silently and redisplays; only Cmd07 proceeds.
Source: STC721.RPG lines 47, 96.

### BR-009: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

DAT508/DAT507 build the century-inclusive display date at start-up.
Source: STC721.RPG lines 30-38.

### BR-010: Screen Header and Footer Text Come from System Control

MENUCTL is chained at start-up; the display file references its control fields.
Source: STC721.RPG line 26; STC721FM.DSPF lines 21, 28.

---

## 9. User Stories

### US-001 | Secure Access to Teacher Class Relief Entry

**As a** school administration user **I want to** open the module only if my School
User account is registered with sufficient access level **So that** relief entry can
only be performed by authorised users.

Acceptance criteria:
- SGM580 check ('SCH', min level 1, 'STC721') runs before the RPG; failure exits
  silently.
- The school user's teacher number is captured on success.

Source: STC721CL.CLP lines 20-29.

### US-002 | Select a Leave Application by Search

**As a** teacher on leave (or administrator) **I want to** search for my leave
application with Cmd02 **So that** I can pick the correct application from a list.

Acceptance criteria:
- Cmd02 calls STC720 with the number field.
- Zero result -> ERR 01; missing record -> ERR 02; VOIDED -> ERR 04.
- A valid selection proceeds directly to STC722.

Source: STC721.RPG lines 50-74, 98-104.

### US-003 | Select a Leave Application by Direct Number Entry

**As a** teacher on leave (or administrator) **I want to** type the application number
**So that** I can open relief entry quickly when I know the number.

Acceptance criteria:
- Blank -> ERR 01; not found -> ERR 02; VOIDED -> ERR 04.
- Enter alone validates silently and redisplays.

Source: STC721.RPG lines 76-96.

### US-004 | Proceed to Class Relief Entry for a Validated Application

**As a** teacher on leave (or administrator) **I want to** move to the relief entry
screens with Cmd07 **So that** I can arrange replacement coverage.

Acceptance criteria:
- Cmd07 runs the same validation chain.
- On success STC722 is called with teacher number + application number; then SCRN1
  redisplays.
- STC722 internals: Unable to determine from source code.

Source: STC721.RPG lines 82-104.

---

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Class Relief Entry (STC721CL / STC721)
> **Physical Files:** STCAPL, MENUCTL
> Full standalone copy: STC721-ERD.md

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Leave Application | STCAPL | SCSRC | Application Number | Validated on Accept / after search: existence + status not 'V' |
| System Control | MENUCTL | CTLSRC | (chained at start-up) | Screen header/footer control text |
| Class Relief Entry Detail | (via STC722) | -- | Application Number + teacher | Not staged -- context only |

### 9A.2 Figure 4 -- Core Structure: Leave Application Selection

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        numeric StartDate
        numeric EndDate
        string Status
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    CLASS_RELIEF_ENTRY {
        numeric ApplicationNumber FK
        numeric TeacherNumber FK
    }
    LEAVE_APPLICATION ||--o{ CLASS_RELIEF_ENTRY : "covered by relief entry"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

> **Rendering note:** CLASS_RELIEF_ENTRY is a logical context entity for the detail
> processing performed by STC722, whose files are not staged.

### 9A.3 Entity Definitions

#### 9A.3.1 Leave Application (STCAPL)

Header record of a teacher leave application. STC721 reads it only (chain by
application number).

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | Key; the value entered/searched and chained |
| Status | SAPSTS | Character 1 | 'V' = VOIDED blocks relief entry |

Additional fields proven by the sibling module STC772's staged source: Teacher Number
(SAPTC#, Numeric 5,0), Leave Type (SAPLVT, Character 2), Day/Hour Flag (SAPLDH),
Start/End Date (SAPSDT/SAPEDT, Numeric 8,0), Days Applied (SAPTHR, Numeric 3,0).
Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.2 System Control (MENUCTL)

| Field | Physical Field | Business meaning |
|---|---|---|
| Control (header) | CTLCTR | Screen header/control line |
| Control (footer) | CTLSCR | Screen footer line |

Complete layout: Unable to determine from source code.

### 9A.4 Relationship Descriptions

| # | Relationship | Files | Cardinality | Evidence |
|---|---|---|---|---|
| R-001 | Teacher's leave application | STCMST (context) -> STCAPL | One-to-many | Application header carries a teacher number (STC772 source) |
| R-002 | Leave application -> class relief entry | STCAPL -> (STC722 files, not staged) | One-to-many | STC721 passes application number to STC722 |
| R-003 | System control -> screen | MENUCTL -> STC721FM | Reference | CHAIN MENUCTL; REFFLD on display file |

### 9A.5 Key Design Notes

- Selector screen only: one read (chain) of STCAPL, no writes.
- Only status 'V' is special-cased; other statuses pass.
- Teacher number comes from authentication, not from the screen.

### 9A.6 Known Gaps and Migration Notes

- STCAPL definition not staged; STC720/STC722 not staged.

---

## 10. Validation Rules

| # | Trigger | Condition | On Failure |
|---|---|---|---|
| V-001 | Accept / after search | Number not blank/zero | ERR 01 red message |
| V-002 | Accept / after search | STCAPL record exists | ERR 02 red message |
| V-003 | Accept / after search | Status not 'V' | ERR 04 red message |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Leave Application number | Screen field (MAPP#) | Selection key |
| Teacher number | Program parameter (INNUMB) | Authenticated user's teacher identity |
| Application status | STCAPL.SAPSTS | Eligibility gate ('V' blocked) |

---

## 12. Database Analysis

### 12.1 STCAPL -- Leave Application

Keyed disk file. STC721 chains it on the application number; uses the status field
(SAPSTS). Not written by this module. Definition not staged -- see 9A.3.1.

### 12.2 MENUCTL -- System Control

Chained at start-up for screen control text. Read-only.

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        numeric StartDate
        numeric EndDate
        string Status
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    CLASS_RELIEF_ENTRY {
        numeric ApplicationNumber FK
        numeric TeacherNumber FK
    }
    LEAVE_APPLICATION ||--o{ CLASS_RELIEF_ENTRY : "covered by relief entry"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

---

## 13. Data Flow

User profile -> SGM580 -> teacher number -> STC721 parameter. Screen input (application
number) -> validation against STCAPL -> STC722 (teacher number, application number).
MENUCTL -> screen text. No data leaves the module except via the STC722 call.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher Class Relief Entry (STC721FM, record format: SCRN1)

| Area | Field | Business description |
|---|---|---|
| Line 1 | CTLCTR | System control header text |
| Line 1-2 | Titles | 'STC721' / 'Teacher Class Relief Entry' |
| Line 1, col 71 | SCDATE | System date (DD/MM/YYYY display) |
| Line 2, col 71 | TIME | System time |
| Line 8 | MAPP# | Leave Application number (8-digit numeric, unprotected) |
| Line 19 | ERROR | Red error message area (60 characters) |
| Line 21 | CTLSCR | System control footer text |
| Line 22 | Hints | Cmd01 = Return, Cmd 02 = Search Application#, Cmd 07 = Accept |

Function keys: F1 (exit), F2 (search), F7 (accept). Roll keys declared (88/89).

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC721CL | SGM580 | 'SCH', user profile, 1, teacher no., user level, 'STC721', cancel code, school no., special level | Authority check |
| STC721CL | STC721 | teacher number | Launch |
| STC721 | STC720 | application number field | Search |
| STC721 | STC722 | teacher number, application number | Relief entry detail |
| STC721 | DAT508 | date field | Century-inclusive date |
| STC721 | DAT507 | date in/out, formats | Date conversion |
| STC721 | STC723 | (commented out) | Replaced search (inference) |

### 16.2 Display Files

STC721FM (record format SCRN1) -- workstation file, single-record selector screen.

---

## 17. Error Handling

- Error program 1 (positions 15-60) declared on the RPG.
- Validation errors move the matching message from the program message table into the
  ERROR field, set indicator 21 (which triggers the red message display), and
  redisplays the screen.
- Messages 03 and 05 exist in the table but are never referenced.

---

## 18. Security

SGM580 School User check, minimum level 1, program name 'STC721'; silent exit on
failure. The authenticated teacher number constrains relief entry to the logged-in
user's classes. No additional object-authority checks appear in the staged sources.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu] --> CLP[STC721CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> RPG[STC721]
    RPG --> D508[DAT508 date]
    RPG --> D507[DAT507 date convert]
    RPG --> S720[STC720 search - not staged]
    RPG --> S722[STC722 relief entry detail - not staged]
    RPG -.->|commented out| S723[STC723 - not staged]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC721CL | Controller |
| 1 | STC721 | Selector |
| 2 | STC720, STC722, DAT507, DAT508 | Search, detail, date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC721CL] --> RPG[STC721]
    RPG --> DSPF[STC721FM SCRN1]
    RPG --> PL[STCAPL leave application]
    RPG --> MC[MENUCTL system control]
    RPG --> P720[STC720]
    RPG --> P722[STC722]
    RPG --> DT[DAT507 DAT508]
    CLP --> S580[SGM580]
```

---

## 21. Logical Architecture

Three-layer slice: CL gate (authentication), RPG control (screen + validation),
delegated detail processing (STC722). All persistence access is read-only.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.3 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Very low: ~107 lines of calculation specs, one loop, three error exits, one
handoff. The highest-risk logic is the shared validation between the Cmd02 and
Cmd07 paths.

### 23.2 Notable Patterns

- ERR message table pattern: fixed message rows in the O-spec area referenced as
  ERR,n moved into the ERROR field with SETON of the red-message indicator.
- Search-then-validate duplication: the Cmd02 path and the accept path each run the
  blank/exists/voided chain.
- Command fall-through: `NKG GOTO START` lets only Cmd07 pass validation and reach the
  handoff tag.

### 23.3 Missing Documentation

- STC720, STC722, STC723 sources are not staged.
- STCAPL record definition is not staged.
- Menu option number not confirmed from source code.

### 23.4 Commented-out / Removed Code

- Line 53: `CALL 'STC723'` is commented out (marked ***); the active call is to
  STC720. Inference (flagged): STC723 was the previous search program. Unable to
  determine from source code what STC723 did.
- Message table rows 03 ("Student Not exist, please check !") and 05 ("Pls check who
  is accessing student before pressing Cmd 05.") are defined but unreferenced --
  likely leftovers from a shared block.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCAPL | PF (keyed) | Available (SCSRC library reference; definition not staged locally) |
| MENUCTL | PF | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| STC721 | Available (staged) |
| STC721CL | Available (staged) |
| SGM580 | Available (SCSRC) |
| STC720 | Not found |
| STC722 | Not found |
| STC723 | Not found |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC721FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

2 physical files read, 1 display file, 6 external programs called (5 active, 1
commented out), 3 not found (STC720, STC722, STC723).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Role | Staged Path |
|---|---|---|
| STC721CL.CLP | Controller | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\STC721CL.CLP |
| STC721.RPG | Main program | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\STC721.RPG |
| STC721FM.DSPF | Display file | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\STC721FM.DSPF |

Full text in the staged source folder above; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard, S401-S450 batch instructions, section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 STC721CL (1 called program)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Authority check | BIBASSRC/SCSRC (Available) |
| STC721 | Launch main program | Staged in this folder |

### D.2 STC721 (5 active calls + 1 commented out)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Century-inclusive date | _SUBPROGRAMS (Available) |
| DAT507 | Date conversion | CTLSRC (Available) |
| STC720 | Application search | Not found |
| STC722 | Relief entry detail | Not found |
| STC723 | (commented out) formerly search | Not found |

### D.3 Summary Statistics

12 program objects referenced (2 own + 6 distinct callees active + 1 commented-out);
3 callees not found in staging.