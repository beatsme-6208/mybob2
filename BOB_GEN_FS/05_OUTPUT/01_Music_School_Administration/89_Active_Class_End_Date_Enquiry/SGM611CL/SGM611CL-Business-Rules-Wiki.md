# Active Class End Date Enquiry
## Business Rules Wiki

**Module:** Active Class End Date Enquiry
**Primary Program:** SGM611CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module provides an enquiry of active classes with their end dates, with the ability to update end dates when called with MTDFLG='Y'. The CLP creates a session work file (WRKSST) using MBRGET/ADDMBR because SGM611 may internally call SGM600 (class master maintenance) which requires WRKSST. Created 24/01/2002.

| Program | Type | Purpose |
|---|---|---|
| SGM611CL | CL Controller | SGM580 auth (SCH, min level 1); creates WRKSST work file; calls SGM611 with MTDFLG='Y' |
| SGM611 | RPG OPM | Main class end date enquiry; can optionally allow modify |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SGM611CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SGM611'). Terminates if CANCOD != 'OK'.

MTDFLG='Y' passed: allows modify mode (end date update) when user has authority. Added 10/11/2008.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Active Class End Dates | P0 |
| US-002 | Update a Class End Date | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SGM611'. Terminates if CANCOD != 'OK'.

### BR-002: WRKSST Work File Created Before Call
CLP creates WRKSST session member (MBRGET + ADDMBR) and sets OVRDBF. This is required because SGM611 may internally call SGM600 (class master maintenance) which needs WRKSST.

### BR-003: MTDFLG='Y' Allows Modify Mode
Added 10/11/2008: MTDFLG='Y' passed to SGM611. When 'I' or 'M' authority present, allows update of class end date.

### BR-004: Subfile from SGMCLSL2 (Class Master L2)
Active class end date records loaded from SGMCLSL2. SGMCLS for class details; SGMCLJ for teacher; STCMST for teacher name; SGMCCU/SGMCCUL1 for course; TBLSTR for school name.

### BR-005: SSTMTML2 for Student Count in Class
If class end date = 0, students in class checked via SSTMTML2 (added 05/12/2003).

### BR-006: Flag to Control End Month Selection (Added 01/09/2015)
A flag controls whether to select only end month records ('Y') or end month <= specified end month ('N').

### BR-007: Work File Cleaned Up After Call
DLTOVR and ZAPMBR called after SGM611 returns.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SGM611CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[MBRGET ADDMBR WRKSST OVRDBF]
    E --> F[SGM611 called INNBR STRNUM MTDFLG=Y]
    F --> G[Display filter screen]
    G --> H{Input}
    H -- Cmd01=Exit --> I[DLTOVR ZAPMBR WRKSST]
    I --> D
    H -- Filter --> J[Load subfile SGMCLSL2 active classes]
    J --> K[Display subfile with end dates]
    K --> L{Option on row}
    L -- View/Update --> M[Update end date if MTDFLG=Y and authority]
    M --> K
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules
End date update requires 'I' or 'M' authority. Full validation requires complete source analysis.

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| Update end date | 'I' or 'M' authority required |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Class Master L2 | SGMCLSL2 | Read | - |
| Class Master | SGMCLS | Read | Class Number |
| Class Schedule | SGMCLJ | Read | Class Number |
| Teacher Master | STCMST | Read | Teacher Number |
| Course Unit Master | SGMCCU / SGMCCUL1 | Read | Course Unit |
| Store Reference | TBLSTR | Read | Store Number |
| Student Movement L2 | SSTMTML2 | Read | - |
| Session Work | WRKSST | - | Session member |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages
Error msg 10 prompts cancellation of class master maintenance (05/09/2002). ERR array 15 elements x 60 chars.

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| MBRGET | Unique member name | Not confirmed in BIBASSRC |
| ADDMBR | Work file member create | Not confirmed in BIBASSRC |
| ZAPMBR | Work file clear | Not confirmed in BIBASSRC |
| SGM600 | Class master maintenance (called internally) | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| MBRGET / ADDMBR / ZAPMBR not confirmed | Program fails at startup |
| Full RPG source not fully analysed | Complete logic undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
