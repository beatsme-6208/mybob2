# Student Details Enquiry
## Business Rules Wiki

**Module:** Student Details Enquiry
**Primary Program:** SST825CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module providing detailed student information. It is similar to SST645 (Student Master Enquiry) but intended for more comprehensive student detail display. Access is restricted to schools the user is authorised for. Since 27/07/2022, manually inactive global membership (EMBSTS='I') blocks access unless the user has special authority (SST604A in SCHPAL).

| Program | Type | Purpose |
|---|---|---|
| SST825CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST825 |
| SST825 | RPG OPM | Main read-only detailed student enquiry |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST825CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST825'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Student Details | P0 |
| US-002 | Browse Student Class History | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST825'. Terminates if CANCOD != 'OK'.

### BR-002: Access Restricted to Authorised Schools
User access level (USRLVL) is retrieved from SCHUAL. Access is filtered by authorised schools.

### BR-003: Inactive Membership Blocks Access (Added 27/07/2022)
If ECMMBR EMBSTS = 'I' (manually inactive), access is blocked unless the user has special authority SST604A in SCHPAL (YCHPSL = level from SCHPAL; default 9 if not found).

### BR-004: User Number Retrieved from MENUPRF at Startup
The terminal user ID (QUSER from SDS) is chained to MENUPRF to get the internal user number (MENUSR -> INUSR#). Used for SCHUAL access level lookup.

### BR-005: Read-Only Enquiry
No create, update, or delete operations are performed.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST825CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SST825 called]
    E --> F[Chain MENUPRF - get user number]
    F --> G[Retrieve SCHUAL access level]
    G --> H[Check SCHPAL SST604A special authority]
    H --> I[Display student details screen]
    I --> J{Input}
    J -- Cmd01=Exit --> D
    J -- Student# --> K[Retrieve SSTMST SSTMTM ECMMBR]
    K --> L{EMBSTS=I and no special auth}
    L -- Yes --> M[Block access]
    L -- No --> N[Display details]
    N --> I
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Notes |
|---|---|---|
| Membership status | EMBSTS='I' blocks without SST604A | Added 27/07/2022 |
| School | Access level filtered via SCHUAL | At startup |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| View inactive member | Requires SST604A special authority in SCHPAL |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read | Student Number |
| Student Movement | SSTMTM | Read | Student + Class |
| School User Access | SCHUAL | Read | User Number |
| Class Master | SGMCLS | Read | Class Number |
| Menu User Profile | MENUPRF | Read | User ID |
| Member Cross-Reference | MKTCIDL1 | Read | Source + Reference |
| Global Membership | ECMMBR | Read | Member Number |
| Special Access | SCHPAL | Read | Program 'SST604A' |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

Full error messages require complete source analysis (ERR array 15 elements x 60 chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete field-level display rules not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
