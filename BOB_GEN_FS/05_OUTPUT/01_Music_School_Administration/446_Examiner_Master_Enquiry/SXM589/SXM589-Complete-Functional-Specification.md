# SXM589 -- Examiner Master Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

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
9A. Embedded ERD (Business View)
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
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Examiner Master Enquiry module (S446) is launched through the controller SXM589CL.
The controller implements an isolated-execution pattern: it mints a unique work-member
name, attaches it to the work files WRKPAS (physical) and WRKPASL1 (logical over the same
member), overrides both files, calls the enquiry program SXM543 with the fixed value
99999999, and then removes the overrides and deletes the private members.

Only SXM589CL.CLP is staged. There is no SXM589 RPG and no SXM589 display file, and SXM543
is not staged anywhere in the source mirror. Consequently, everything that happens inside
the enquiry screen -- fields, searches, browse, validation -- is **Unable to determine from
source code.** This document fully specifies the controller and flags every unknown.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM589CL.CLP | 01_SOURCE_FILE\SXM589_Examiner_Master_Enquiry\ | Controller (only staged file of this module) |
| SXM589.RPG | NOT STAGED | -- |
| SXM589FM.DSPF | NOT STAGED | -- |
| MBRGET.rpg, ADDMBR.clp, ADDLFMBR.clp, ZAPMBR.clp | 01_SOURCE_FILE\_SUBPROGRAMS\ | Member utilities called by the controller (read for interface only) |
| SXM543 | NOT STAGED | Enquiry program called by the controller |

### 1.2 Scope

In scope: the controller's execution pattern, its calls, its file overrides, and its
clean-up. Out of scope (not determinable): the enquiry screen and all SXM543 behaviour.

---

## 2. Program Overview

### 2.1 SXM589CL (Controller, CLP)

- Created by Janice Tay, 25/09/03 (header comment).
- Declares &EXM (DEC 8, value 99999999) and &MBR1 (CHAR 8).
- Execution: MBRGET -> ADDMBR(WRKPAS) -> ADDLFMBR(WRKPASL1 over WRKPAS) -> OVRDBF x2 ->
  CALL SXM543(&EXM) -> DLTOVR *ALL -> ZAPMBR(WRKPASL1) -> ZAPMBR(WRKPAS).
- No authorisation, no message handling, no parameters from the menu.

### 2.2 SXM589 (RPG) -- NOT STAGED

No RPG program member exists in staging for this module. The menu-facing program named in
the batch manifest is SXM589CL; the functional program invoked is SXM543. Unable to
determine from source code what program SXM589 itself contains, if any.

### 2.3 SXM589FM (Display File) -- NOT STAGED

No display file is staged. The enquiry screen layout is defined by SXM543's screen file:
Unable to determine from source code.

---

## 3. Functional Specification

### 3.1 Launch and Preparation

When the menu option runs SXM589CL:

1. MBRGET is called with &MBR1; it returns a unique member name derived from the MBRROLL
   counter file ('M' + sequential number).
2. ADDMBR adds member &MBR1 to physical file WRKPAS (with busy-retry, up to 8 attempts,
   30-second timeout, per the staged ADDMBR.clp).
3. ADDLFMBR adds member &MBR1 to logical file WRKPASL1, describing the member as
   WRKPAS/&MBR1 (same retry pattern).
4. OVRDBF redirects WRKPAS and WRKPASL1 to member &MBR1 for this job.

### 3.2 Enquiry Execution

SXM543 is called with the single parameter 99999999. All behaviour of SXM543 -- screen,
search criteria, data displayed -- is Unable to determine from source code (program not
staged). In the sibling program SXM546, 99999999 acts as a "no examiner specified"
sentinel that starts the listing at the beginning; SXM543's handling of the value cannot
be confirmed.

### 3.3 Clean-Up

On return from SXM543: DLTOVR FILE(*ALL) removes the overrides; ZAPMBR removes the
WRKPASL1 member, then the WRKPAS member. There is no error handler: abnormal termination
skips clean-up and leaves orphan members behind.

---

## 4. Logical Application Structure

```
Menu
  -> SXM589CL (controller)
       -> MBRGET        (unique member name)
       -> ADDMBR        (WRKPAS member add)
       -> ADDLFMBR      (WRKPASL1 member add over WRKPAS member)
       -> [OVRDBF WRKPAS, WRKPASL1 -> private member]
       -> SXM543        (enquiry; not staged)
       -> [DLTOVR *ALL]
       -> ZAPMBR        (WRKPASL1, WRKPAS member deletes)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects Examiner Master Enquiry; SXM589CL starts (no authorisation check).
2. A private member name is minted and attached to WRKPAS and WRKPASL1.
3. Both work files are overridden to the private member.
4. SXM543 runs the enquiry (behaviour not determinable from staged source).
5. Overrides are removed and both private members are deleted; the user returns to the
   menu when SXM543 ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Master Enquiry] --> B[SXM589CL starts]
    B --> C[MBRGET returns unique member name]
    C --> D[ADDMBR adds member to WRKPAS]
    D --> E[ADDLFMBR adds member to WRKPASL1 over WRKPAS member]
    E --> F[Override WRKPAS and WRKPASL1 to the private member]
    F --> G[CALL SXM543 with value 99999999]
    G --> H[Enquiry runs - screen behaviour not determinable from staged source]
    H --> I[Remove all overrides DLTOVR]
    I --> J[ZAPMBR deletes WRKPASL1 member]
    J --> K[ZAPMBR deletes WRKPAS member]
    K --> L[Controller ends, user back at menu]
```

---

## 6. Decision Logic

The controller contains no decision logic. The only conditional structure in the staged
source is inside the member utilities (busy-retry loops), which are external to this
module.

---

## 7. State Transitions

No business state transitions occur in the staged source. The work-member lifecycle
(created -> overridden -> deleted) is a resource lifecycle, not a business state.

---

## 8. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SXM589CL contains no authorisation logic. There is no SGM580
School User check, no user-profile check, and no access-level check anywhere in the
staged source. Access control therefore relies entirely on the calling menu and on IBM
i object authority.

Source: SXM589CL.CLP lines 7-23 (full program body: no auth calls).

### BR-002: Private Work-Member Execution Pattern

**Rule:** Every run of this module works against a private copy (member) of the work
files WRKPAS and WRKPASL1. The controller obtains a unique member name from MBRGET, adds
the member to WRKPAS (ADDMBR) and to WRKPASL1 (ADDLFMBR, DTAMBRS pointing at the WRKPAS
member), and overrides both files for the duration of the SXM543 call.

Source: SXM589CL.CLP lines 11-16.

### BR-003: Examiner Parameter Is Fixed at 99999999

**Rule:** The controller always passes the single value 99999999 to SXM543. In sibling
program SXM546 the same value is the "no examiner specified" sentinel; SXM543's own
interpretation is Unable to determine from source code (not staged).

Source: SXM589CL.CLP line 8 and line 18; sentinel observed in SXM546.RPG lines 39-47.

### BR-004: Enquiry Screen Behaviour Is Not Determinable from Staged Source

**Rule:** No RPG program and no display file are staged for SXM589. All screen content,
search criteria, and validation belong to SXM543: Unable to determine from source code.

Source: staging folder contains only SXM589CL.CLP.

### BR-005: Clean-Up Runs Only After Normal Return

**Rule:** Overrides are removed and both private members are deleted only after SXM543
returns normally. There is no error handler; abnormal termination leaves orphan members.

Source: SXM589CL.CLP lines 20-22; no MONMSG in the program.

---

## 9. User Stories

### US-001 | Launch the Examiner Master Enquiry

**As a** Examination Administration user,
**I want to** open the Examiner Master Enquiry from the menu,
**so that** I can look up examiner master information.

**Priority:** P0 -- Must Have | **Confidence:** Low (SXM543 not staged)

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM589CL, then a unique work
  member name is obtained and the work files WRKPAS/WRKPASL1 are prepared as private
  members for my session.
- Given the work members are ready, then the enquiry program SXM543 is called with the
  value 99999999 and its screen is displayed.
- Given SXM543's screen content, fields, and search behaviour: Unable to determine from
  source code (SXM543 not staged).
- Given the controller itself: no School User (SGM580) check and no access-level check is
  performed.

### US-002 | Run the Enquiry Against Private Work Members

**As a** Examination Administration user,
**I want to** be sure my enquiry session does not clash with other users' sessions,
**so that** concurrent use of the enquiry is safe.

**Priority:** P1 -- Should Have | **Confidence:** High (mechanism); Low (data content)

#### Acceptance Criteria

- Given my session starts, when SXM589CL runs, then MBRGET returns a unique member name
  from the MBRROLL counter and that member is added to WRKPAS and WRKPASL1.
- Given both files are overridden to my private member, then SXM543 works against my
  member only.
- Given the purpose and content of WRKPAS/WRKPASL1: Unable to determine from source code.

### US-003 | Automatic Clean-Up of Private Work Members

**As a** System Support user,
**I want to** the system to remove the temporary work members after each enquiry run,
**so that** the work files do not fill up with abandoned members.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given SXM543 returns normally, then all file overrides are removed and both private
  members are deleted.
- Given the run fails abnormally before the clean-up steps: the members are NOT removed;
  such members must be purged manually.

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Master Enquiry (SXM589CL / SXM589 -- controller only)
> **Physical Files:** WRKPAS, WRKPASL1, MBRROLL (none staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Pass Work File | WRKPAS | Unable to determine from source code | Unknown (file not staged) | Work file overridden to a private member per run |
| Examiner Pass Work File View | WRKPASL1 | Unable to determine from source code | Unknown (logical file not staged) | Logical file over WRKPAS; same private member |
| Member Counter | MBRROLL | Unable to determine from source code | Member number (per MBRGET.rpg) | Counter file used by MBRGET to mint unique member names |

### 9A.2 Entity Definitions

#### 9A.2.1 Examiner Pass Work File (WRKPAS)

**Purpose:** Work file used by the enquiry. Each run adds a private member (ADDMBR),
overrides the file to it, lets SXM543 work against it, then deletes it (ZAPMBR).

> **Gap:** the WRKPAS file definition is not staged. All fields: Unable to determine from
> source code.

#### 9A.2.2 Examiner Pass Work File View (WRKPASL1)

**Purpose:** Logical file over WRKPAS. Confirmed: each private WRKPAS member gets a
matching WRKPASL1 member via ADDLFMBR (DTAMBRS -> WRKPAS member).

> **Gap:** definition not staged. All fields: Unable to determine from source code.

#### 9A.2.3 Member Counter (MBRROLL)

**Purpose:** Counter file accessed by MBRGET (staged in _SUBPROGRAMS). MBRGET chains
MBRROLL, increments the counter, and returns 'M' + the number (write on chain miss,
update on hit).

> **Gap:** MBRROLL definition not staged; only the utility's usage is confirmable.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Member counter value | Unable to determine from source code | Numeric (inferred) | Key (inferred) | Mints unique member names 'M' + nnnnnnn |

### 9A.3 Relationship Descriptions

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examiner Pass Work File View | Examiner Pass Work File | WRKPASL1 -> WRKPAS | One-to-one (member view) | Confirmed | ADDLFMBR creates the WRKPASL1 member over the WRKPAS member. |
| R-002 | Member Counter | Examiner Pass Work File | MBRROLL -> WRKPAS | n/a (naming) | Confirmed | MBRGET mints unique member names from MBRROLL. |
| R-003 | (SXM543 enquiry data) | (unknown) | Unknown | Unknown | Not determinable | SXM543's file access: Unable to determine from source code. |

### 9A.4 Key Design Notes

- Private-member concurrency pattern with post-run delete; orphans remain on abnormal end.
- Fixed call parameter 99999999 to SXM543.
- No authorisation in the controller.
- Clean-up order: DLTOVR *ALL, ZAPMBR WRKPASL1, ZAPMBR WRKPAS.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_PASS_WORK_FILE {
        string UnknownLayout "layout not staged"
    }
    EXAMINER_PASS_WORK_FILE_VIEW {
        string UnknownLayout "logical view, layout not staged"
    }
    MEMBER_COUNTER {
        numeric MemberNumber "sequential counter value"
    }
    EXAMINER_PASS_WORK_FILE_VIEW ||--|| EXAMINER_PASS_WORK_FILE : "member view over WRKPAS member"
    MEMBER_COUNTER ||--o{ EXAMINER_PASS_WORK_FILE : "mints private member names via MBRGET"
```

---

## 10. Validation Rules

None in the staged source. The controller performs no field entry or checks. Enquiry-time
validation belongs to SXM543: Unable to determine from source code.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Private work member | Runtime resource | Named 'M' + counter; created and deleted per run |
| Enquiry parameter 99999999 | Constant | Passed to SXM543; meaning inside SXM543 not determinable |

---

## 12. Database Analysis

### 12.1 WRKPAS / WRKPASL1 / MBRROLL

All three file definitions are absent from staging. What is confirmable:

- WRKPAS is a physical file; WRKPASL1 is a logical file over it (DTAMBRS from ADDLFMBR).
- Both receive one private member per run and lose it at clean-up.
- MBRROLL is a single-purpose counter file read/updated by MBRGET.

Field-level analysis: Unable to determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_PASS_WORK_FILE {
        string UnknownLayout "layout not staged"
    }
    EXAMINER_PASS_WORK_FILE_VIEW {
        string UnknownLayout "logical view, layout not staged"
    }
    MEMBER_COUNTER {
        numeric MemberNumber "sequential counter value"
    }
    EXAMINER_PASS_WORK_FILE_VIEW ||--|| EXAMINER_PASS_WORK_FILE : "member view over WRKPAS member"
    MEMBER_COUNTER ||--o{ EXAMINER_PASS_WORK_FILE : "mints private member names via MBRGET"
```

---

## 13. Data Flow

1. MBRROLL counter value flows into MBRGET and becomes the member name.
2. The member name flows into ADDMBR/ADDLFMBR (member creation) and the OVRDBF commands.
3. The constant 99999999 flows into SXM543.
4. No data returns to the controller; SXM543 interacts with the user directly.

---

## 14. User Interface Analysis

No display file is staged for this module. The enquiry screen is provided by SXM543:
Unable to determine from source code.

---

## 15. Reports

No print function and no printer file appear in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | SXM589CL | Unique member name | Not found (batch rule; local copy in _SUBPROGRAMS) |
| ADDMBR | SXM589CL | Add member to WRKPAS | Not found (batch rule; local copy in _SUBPROGRAMS) |
| ADDLFMBR | SXM589CL | Add member to WRKPASL1 over WRKPAS member | Available (README entry) |
| SXM543 | SXM589CL | The enquiry itself | Not found |
| ZAPMBR | SXM589CL | Delete private members | Not found (batch rule; local copy in _SUBPROGRAMS) |

### 16.2 Display Files

None staged.

---

## 17. Error Handling

None. The controller has no MONMSG, no message queues, and no clean-up guard. IBM i
system messages surface directly to the user; abnormal termination skips clean-up
(see BR-005).

---

## 18. Security

No School User (SGM580) check, no user-profile check, no access level. Contrast with
sibling exam controllers SXM657CL and SXM625CL, which both call SGM580 with MINLVL=1.
This module relies solely on menu placement and IBM i object authority.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM589CL]
    CLP --> MBRGET[MBRGET - member name]
    CLP --> ADDMBR[ADDMBR - WRKPAS member]
    CLP --> ADDLFMBR[ADDLFMBR - WRKPASL1 member]
    CLP --> SXM543[SXM543 - enquiry, not staged]
    CLP --> ZAPMBR[ZAPMBR - member cleanup]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SXM589CL | Controller |
| 1 | MBRGET, ADDMBR, ADDLFMBR, SXM543, ZAPMBR | Utilities and the enquiry program |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SXM589CL] --> WF1[(WRKPAS)]
    CLP --> WF2[(WRKPASL1)]
    CLP --> MBRC[(MBRROLL via MBRGET)]
    CLP --> ENQ[SXM543 - not staged]
    ENQ -.-> UNKNOWN[(unknown files)]
```

---

## 21. Logical Architecture

Presentation: SXM543's screen (unknown). Control: SXM589CL (sequence control only).
Data: WRKPAS/WRKPASL1 work members plus whatever SXM543 accesses (unknown). No shared
business layer is visible in the staged source.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Very low in the staged source: a 23-line straight-line CLP. All complexity lives in the
unstaged SXM543.

### 23.2 Notable Patterns

- Private-member + OVRDBF isolation pattern for concurrent work-file use.
- Logical-member creation via ADDLFMBR with DTAMBRS binding to the physical member.
- The 99999999 sentinel value, shared with the SXM546 family convention.

### 23.3 Missing Documentation

- SXM543 (and SXM543CL) source, screen file, and file definitions for WRKPAS/WRKPASL1/
  MBRROLL are all absent from staging.

### 23.4 Commented-out / removed code

The controller header shows an empty modification history. No commented-out code exists
in the staged SXM589CL.CLP.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| WRKPAS | Physical (work) | Create member / override / delete member | Not found |
| WRKPASL1 | Logical (work) | Create member / override / delete member | Not found |
| MBRROLL | Physical (counter) | Read/update by MBRGET | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM543 | Not found |
| SXM543CL | Not found |
| MBRGET | Not found (batch rule; local copy staged in _SUBPROGRAMS, library unconfirmed) |
| ADDMBR | Not found (batch rule; local copy staged in _SUBPROGRAMS, library unconfirmed) |
| ADDLFMBR | Available (entry in _SUBPROGRAMS\README.md) |
| ZAPMBR | Not found (batch rule; local copy staged in _SUBPROGRAMS, library unconfirmed) |

### A.3 Display Files

None.

### A.4 Printer Files

None.

### A.5 Summary

1 controller staged; 0 RPG; 0 DSPF; 0 PRTF. 5 callee programs referenced (1 Available,
4 Not found). 3 database files referenced (all Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM589CL.CLP | 23 | 01_SOURCE_FILE\SXM589_Examiner_Master_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SXM589CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Return unique member name into &MBR1 | 01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg (library unconfirmed; marked Not found per batch rules) |
| ADDMBR | Add member to WRKPAS | 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp (library unconfirmed; marked Not found per batch rules) |
| ADDLFMBR | Add member to WRKPASL1 over WRKPAS member | 01_SOURCE_FILE\_SUBPROGRAMS\ADDLFMBR.clp (Available per README) |
| SXM543 | Run the examiner enquiry with 99999999 | Not staged |
| ZAPMBR | Delete WRKPASL1 then WRKPAS private member | 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp (library unconfirmed; marked Not found per batch rules) |

---

*End of SXM589 Functional Specification -- Business View v2.0*
*Built from staged source: SXM589CL.CLP only. All SXM543-dependent behaviour is marked "Unable to determine from source code."*