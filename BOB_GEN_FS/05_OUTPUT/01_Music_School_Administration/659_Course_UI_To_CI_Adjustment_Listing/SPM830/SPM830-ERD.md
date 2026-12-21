# Course UI To CI Adjustment Listing
## Entity Relationship Diagram (Business View)
> **Module:** Course UI To CI Adjustment Listing (SPM830CL / SPM830)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, *SCHUAL, MENUPRF, MENUCTL, MKTSLP, TBLSTX, WRKDLC, SPM830FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026
---

## Table of Contents
1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview
| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School | TBLSTR | School code | Master of school/store codes and names; a named school is validated to exist |
| User School Access | *SCHUAL | User number + school code | Authorisation of which user may access which school; opened directly by SPM830 |
| Menu Preference | MENUPRF | User ID | Supplies the internal user number used for the authority check |
| Menu Control | MENUCTL | (menu context) | Menu control context looked up at start-up |
| Sales Team / Staff | MKTSLP | User number | Sales team / staff records used for chain-authority access checks (via SGM527) |
| Store Lookup | TBLSTX | (lookup) | Store lookup used by SGM527 for chain-authority checks |
| Report Selection | WRKDLC | (work-file member) | Temporary work file holding the school selection for the report job |

## 2. ERD Diagrams

### Figure 4 -- ERD (Business View)
> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ USER_SCHOOL_ACCESS : "authorises"
    USER ||--o{ USER_SCHOOL_ACCESS : "granted access to"
    USER ||--o| MENU_PREFERENCE : "has"
    USER ||--o{ SALES_TEAM_STAFF : "is on"
    SCHOOL ||--o{ REPORT_SELECTION : "selected in"

    SCHOOL {
        string SchoolCode PK
        string SchoolName
    }
    USER {
        string UserId PK
        int InternalUserNumber
    }
    USER_SCHOOL_ACCESS {
        int UserNumber FK
        string SchoolCode FK
    }
    MENU_PREFERENCE {
        string UserId FK
        int InternalUserNumber
    }
    SALES_TEAM_STAFF {
        int UserNumber FK
        string StaffType
        string Territory
    }
    REPORT_SELECTION {
        string SchoolCode
        string StoreKey
    }
```

## 3. Entity Definitions

### 3.1 School (TBLSTR)
Master of school/store codes and names. A named school entered on the selection screen is
chained against this table to confirm it exists.
| Field | Type | Business meaning |
|---|---|---|
| School code (STRNUM) | numeric | Identifier of the school/store |
| School name (STRNAM) | character | Display name of the school/store |

### 3.2 User School Access (*SCHUAL)
Records which internal user number is authorised to access which school, with an access level and
a default flag. This file is opened directly by SPM830 and is also used by the school-authority
program (SGM527) and the multi-school selector (SST632).
| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | numeric | Internal user number |
| School code (STRNUM) | numeric | School the user may access |
| Access level (SCHALN) | character | User access level for the school |
| Default flag (SCHDFS) | character | Default-flag indicator |

### 3.3 Menu Preference (MENUPRF)
Per-user menu preference record, keyed by user ID. Used to obtain the user's internal user
number at start-up.
| Field | Type | Business meaning |
|---|---|---|
| User ID (USERID) | character | IBM i user ID |
| Internal user number (MENUSR) | numeric | Internal user number used for authority checks |

### 3.4 Menu Control (MENUCTL)
Menu control / context file, opened and looked up at start-up to establish the current menu
context.
| Field | Type | Business meaning |
|---|---|---|
| (menu context fields) | n/a | Establishes the current menu/user context |

### 3.5 Sales Team / Staff (MKTSLP)
Sales team / staff file used by the school-authority program (SGM527) for chain-authority access
checks (e.g. a sales team member accessing schools in their territory).
| Field | Type | Business meaning |
|---|---|---|
| User number | numeric | Internal user number of the staff member |
| Staff type (MKSTYP) | character | Type of staff/authority (e.g. chain type) |
| Territory (MKTTEM) | character | Territory/region the staff member is assigned to |

### 3.6 Store Lookup (TBLSTX)
Store lookup file used by SGM527 for chain-authority access checks. The file definition is not
staged; the exact fields are Unable to determine from source code.
| Field | Type | Business meaning |
|---|---|---|
| (store lookup fields) | n/a | Store-level lookup used by the authority check |

### 3.7 Report Selection (WRKDLC)
Temporary multi-member work file. The selected school(s) are written here and passed to the
report job. The member is created per session and removed at the end.
| Field | Type | Business meaning |
|---|---|---|
| Store key (WSTORE) | numeric | Key of the selection record |
| School code (STRNUM) | numeric | School selected for the report |

## 4. Relationship Descriptions
- A School is authorised for one or more users through User School Access records.
- A User is granted access to zero or more Schools (one User School Access row each).
- A User has an optional Menu Preference record that supplies the internal user number.
- A User may appear on zero or more Sales Team / Staff records, which the authority check uses
  for chain-authority access.
- A School may appear zero or more times in the Report Selection work file (one row per selected
  school for a multi-select request).

## 5. Key Design Notes
- The module does not read the UI-to-CI transaction tables directly in the staged source; the
  selection screen only captures and validates the request scope. The report job program
  (SPM831JQ, not staged) performs the actual data extraction.
- Authorisation is data-driven: the user's internal number (from Menu Preference) plus the school
  code are checked by SGM527, which consults User School Access and, for chain authority, the
  Sales Team / Staff and Store Lookup files. SPM830 itself opens the User School Access file
  (*SCHUAL) directly, although the current code path delegates the check to SGM527.
- The school selection is carried to the report job via the temporary WRKDLC work file rather than
  through program parameters alone; a flag distinguishes single-school, multi-school and
  all-authorised-schools requests.

## 6. Known Gaps and Migration Notes
- The exact fields of MKTSLP and TBLSTX are Unable to determine from source code (file
  definitions not staged); the fields shown are inferred from how SGM527 references them.
- The report transaction entities (unearned-income and course-income records) are not
  represented because the report job program is not staged.
- Migration: the temporary work file could be replaced by a database selection record; the
  authority lookups (User School Access / Sales Team Staff) could be unified into one service.

## Diagram File Index
| Figure | File | Location in this doc |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 |

## Version History
| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S659 |
