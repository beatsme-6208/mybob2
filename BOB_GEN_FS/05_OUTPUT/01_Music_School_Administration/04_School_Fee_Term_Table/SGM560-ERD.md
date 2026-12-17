# School Fee Term Code Maintenance
## Entity Relationship Diagram

**Module:** School Fee Term Code Maintenance
**Primary Program:** SGM560CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## 1. Overview

This ERD describes the database entities accessed by the School Fee Term Code Maintenance module (SGM560CL / SGM560). The module maintains fee term records that define the charging schedules used by the school. Each fee term record specifies how fees are structured for a given period (starting month, number of months to charge, and charge type). The module also captures a full audit trail (created by, updated by, with timestamps).

---

## 2. Entity Diagram

```mermaid
erDiagram
    SCHOOL_FEE_TERM {
        decimal SFTCHC PK "Fee Term Code (2,0) -- unique"
        char SFTDSC "Fee Term Description (40A)"
        decimal SFTSTN "Starting Month (2,0) -- 0 to 12"
        decimal SFTMNU "Number of Months to Charge (2,0)"
        char SFTIND "Charge Indicator (1A) -- validated against reference table"
        decimal SFTCDT "Creation Date YYYYMMDD (8,0)"
        decimal SFTCTI "Creation Time HHMMSS (6,0)"
        decimal SFTCID "Created By User ID (5,0)"
        decimal SFTUDT "Last Updated Date YYYYMMDD (8,0)"
        decimal SFTUTI "Last Updated Time HHMMSS (6,0)"
        decimal SFTUID "Last Updated By User ID (5,0)"
    }

    SCHOOL_USER_MASTER {
        decimal SCHNUM PK "User Number (5,0)"
        char SCHNAM "User Full Name (30A)"
        char SCHPAS "User Password (12A)"
        decimal SCHCDT "Created Date (8,0)"
        decimal SCHCTI "Created Time (6,0)"
        decimal SCHCID "Created By (5,0)"
        decimal SCHUDT "Updated Date (8,0)"
        decimal SCHUTI "Updated Time (6,0)"
        decimal SCHUID "Updated By (5,0)"
    }

    CHARGE_INDICATOR_REFERENCE {
        char TBLNAM PK "Table Name (6A) = SFTIND"
        char TBLVAL PK "Indicator Code (1A)"
        char TBLDSC "Indicator Description (35A)"
    }

    SCREEN_HEADER_CONTROL {
        decimal CTLREC PK "Record Key (always 1)"
        char CTLCTR "School Name for Screen Header (40A)"
        char CTLSCR "Screen Footer Text (78A)"
    }

    SCHOOL_FEE_TERM ||--o{ SCHOOL_USER_MASTER : "created by / updated by"
    CHARGE_INDICATOR_REFERENCE ||--o{ SCHOOL_FEE_TERM : "classifies charge indicator"
```

**Diagram Placeholder:**
![ERD - School Fee Term Code Maintenance](diagrams/fig_erd.jpg)

---

## 3. Entity Descriptions

### School Fee Term (SGMFTM)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| SFTCHC | Fee Term Code | 2,0 | PK | Unique numeric code (1 to 99 in practice); zero is invalid (BR-003) |
| SFTDSC | Fee Term Description | 40A | | Human-readable name for the fee term; mandatory (BR-007) |
| SFTSTN | Starting Month | 2,0 | | Calendar month charging begins (0-12; 0 may be intentionally allowed -- see Known Gaps) |
| SFTMNU | Number of Months to Charge | 2,0 | | How many months the fee is charged over; must not be zero (BR-009) |
| SFTIND | Charge Indicator | 1A | | Type code validated against SCLTYP reference table partition 'SFTIND' in TBLFLD; must not be blank (BR-010, BR-011) |
| SFTCDT | Creation Date | 8,0 | | YYYYMMDD format; set on first write |
| SFTCTI | Creation Time | 6,0 | | HHMMSS format; set on first write |
| SFTCID | Created By User ID | 5,0 | | Numeric user ID from School User Master; set on first write |
| SFTUDT | Last Updated Date | 8,0 | | YYYYMMDD format; updated on each save |
| SFTUTI | Last Updated Time | 6,0 | | HHMMSS format; updated on each save |
| SFTUID | Last Updated By User ID | 5,0 | | Numeric user ID from School User Master; updated on each save |

**Usage in module:** Full create, read, update, and delete. The key (SFTCHC) cannot be changed after creation -- to correct a code, the record must be deleted and re-added.

---

### School User Master (SCHUSR)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| SCHNUM | User Number | 5,0 | PK | Numeric user ID |
| SCHNAM | User Name | 30A | | Full name displayed in audit section of Screen 2 |
| SCHPAS | Password | 12A | | Not accessed by SGM560 |

**Usage in module:** Read-only. Chained by SFTCID and SFTUID to resolve the numeric user ID to a human-readable name for display in the Created By and Updated By fields on Screen 2.

---

### Charge Indicator Reference (TBLFLD -- SFTIND partition)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| TBLNAM | Table Name | 6A | PK (part 1) | Always 'SFTIND' for this module |
| TBLVAL | Indicator Code | 1A | PK (part 2) | The charge indicator code entered by the user |
| TBLDSC | Indicator Description | 35A | | Description displayed next to the charge indicator field |

**Usage in module:** Read-only. Accessed via TBLF04 (description lookup and validation) and TBLF03 (interactive popup for '?' entry). Not directly opened as a file by SGM560.

---

### Screen Header Control (MENUCTL)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| CTLREC | Record Selector | decimal | PK (always = 1) | Only record 1 is ever chained |
| CTLCTR | School Name | 40A | | Displayed on row 1 of both screens |
| CTLSCR | Screen Footer | 78A | | Displayed on row 21 of both screens |

**Usage in module:** Read-only. OPEN, CHAIN(1), CLOSE pattern. Not updated by SGM560.

---

## 4. Relationships

| Relationship | Type | Description |
|---|---|---|
| School Fee Term to School User Master (Created By) | Many-to-one | Each fee term record stores the user ID of the person who created it; the name is resolved at display time |
| School Fee Term to School User Master (Updated By) | Many-to-one | Each fee term record stores the user ID of the last person to update it; the name is resolved at display time |
| Charge Indicator Reference to School Fee Term | One-to-many | Each fee term's charge indicator must correspond to exactly one valid code in the SFTIND reference partition |

---

## 5. Data Flow Summary

| Screen | File | Operation | Description |
|---|---|---|---|
| Startup | MENUCTL | Read | Retrieve school name and footer for display |
| Screen 1 | SGMFTM | Read (CHAIN) | Validate fee term code and load description |
| Screen 1 | SGMFTM | Read (READ/READP) | Roll key navigation through fee term records |
| Screen 2 | SGMFTM | Read (CHAIN) | Load all fields for update or display |
| Screen 2 | SCHUSR | Read (CHAIN x2) | Resolve created-by and updated-by user IDs to names |
| Screen 2 (save new) | SGMFTM | Write | Create new fee term record with audit stamps |
| Screen 2 (save update) | SGMFTM | Update | Write changed fields with updated audit stamps |
| Screen 2 (delete) | SGMFTM | Delete | Remove fee term record on Cmd 24 |
| Screen 2 (charge indicator) | TBLFLD (via TBLF04) | Read | Validate charge indicator and retrieve description |
| Screen 2 (charge indicator '?') | TBLFLD (via TBLF03) | Read (popup) | Interactive selection from SFTIND reference table |

---

## 6. Critical Findings

| Finding | Impact |
|---|---|
| Fee Term Code (SFTCHC) is the sole primary key | Cannot be changed after creation; delete and re-add required to correct a wrong code |
| Starting Month validation allows 0 | V-004 checks CHRSTR IFLT 0 (less than zero), so 0 passes validation -- may be intentional or oversight |
| Audit user IDs are numeric (5,0) | SFTCID and SFTUID store numeric IDs, not IBM i user profile names; display depends on SCHUSR being populated correctly |
| Dates stored YYYYMMDD, displayed DDMMYYYY | DAT507 is called for every date conversion; if DAT507 is unavailable at runtime, all date display will fail |
| SGM580 not in BIBASSRC | Authentication program is a missing dependency; exact authentication logic cannot be verified from available source |

---

## 7. AS/400 Files Downloaded This Session

**None.** All source files were already staged locally prior to this session.
