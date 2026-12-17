# Class Master Enquiry
## Business Rules Wiki

**Module:** Class Master Enquiry
**Primary Program:** SGM602CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module for searching and viewing class master records. The CLP passes CLNUM=99999999 to disable class selection by 'X' (changed 17/12/2010). SGM602 supports two search key modes: by school/course unit/month/day (*IN41) or by school/class number (*IN42). Created 01/03/2001.

| Program | Type | Purpose |
|---|---|---|
| SGM602CL | CL Controller | SGM580 auth (SCH, min level 1); passes STRNUM and CLNUM=99999999 to SGM602 |
| SGM602 | RPG OPM | Main class search subfile enquiry |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SGM602CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SGM602'). Terminates if CANCOD != 'OK'.

CLNUM=99999999 is passed to disable class selection by option 'X' in the subfile.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Search for a Class by School/Course/Month/Day | P0 |
| US-002 | Search for a Class by School/Class Number | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SGM602'. Terminates if CANCOD != 'OK'.

### BR-002: CLNUM=99999999 Disables Row Selection
Changed 17/12/2010: CLNUM is passed as 99999999. This disables the ability to select a class using option 'X' in the subfile (enquiry-only mode from the menu).

### BR-003: Two Search Key Modes
*IN41: search by school + course unit + month + day. *IN42: search by school + class number. The key toggles between these modes.

### BR-004: Class Schedule Details from SGMCLJ/SGMCLJL1
Active schedule date retrieved from SGMCLJ; SGMCLJL1 used for second fetch (get latest schedule). For active class: select schedule in system date. For inactive: fetch latest.

### BR-005: Month Filter Selects Class Actual Start in That Month
If month entered (11/04/2002): only classes with actual start date in that month are selected.

### BR-006: Course Code and Class Type Added to Selection (13/12/2010)
Course code (SGMCCT) and class type added as selection conditions. On Demand class: only authorised user can view.

### BR-007: KIOSK Class Count Added (31/05/2019)
KIOSK class count added to the display.

### BR-008: Read-Only Enquiry
No create, update, or delete operations.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SGM602CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SGM602 called STRNUM CLNUM=99999999]
    E --> F[Display filter screen]
    F --> G{Input}
    G -- Cmd01=Exit --> D
    G -- IN41 School/Course/Month/Day --> H[Load subfile by school/course/month]
    G -- IN42 School/Class# --> I[Load subfile by school/class#]
    H --> J[Display SCRN2 subfile]
    I --> J
    J --> K{Command or Roll}
    K --> J
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules
No field-level validation (read-only). Two search modes via *IN41/*IN42.

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| View On Demand class | Authorised user only (added 13/12/2010) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Class Master | SGMCLS | Read | Class Number |
| Class Master L1 | SGMCLML1 | Read | Alternate key |
| Class Master (logical M) | SGMCLM | Read | - |
| Class Schedule | SGMCLJ | Read | Class Number |
| Class Schedule L1 | SGMCLJL1 | Read | Alternate key |
| Teacher Master | STCMST | Read | Teacher Number |
| Course Code Control | SGMCCT | Read | Course Code |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages
Full error messages require complete source analysis (ERR array elements x chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete filter/display logic undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
