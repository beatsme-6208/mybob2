# SST903 -- School SMS Store Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S557 | Menu Name: School SMS Store Enquiry | Program: SST903 (Controller: SST903CL)
Built: December 2026 | Standard: Business View v2

> **Module:** School SMS Store Enquiry (SST903CL / SST903)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** MKTSTE, TBLSTR, MENUPRF, SCHUAL, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Store Master | MKTSTE | Store Number | Main list driver; store type, SMS phone, SMS name |
| School Master | TBLSTR | School Number | Company name lookup (search field and rows) |
| User Menu Profile | MENUPRF | User Id | Internal user number resolution at startup |
| Sales Team / Staff List | SCHUAL | (user number + store, inferred) | Declared and opened; never read (legacy, 2012) |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

---

## 2. Entity Definitions

### 2.1 Store Master (MKTSTE)

Not staged (file layout). Fields used by SST903:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STESTR | Numeric 3 | PK (SETLL key) | Search position; row display gate compares to caller store |
| Store Type | STETYP | Char 1 | -- | 'S' = school store; other types skipped |
| SMS Phone | STEPHN | Char 20 | -- | Returned on selection |
| SMS Name | STENAM | Char 8 | -- | Returned on selection |

Note: the row-display flag OUTCDA is referenced by the program but not declared in the
staged RPG or DSPF; it presumably belongs to this file's layout or a hidden display
field. Unable to determine from source code.

### 2.2 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK | Chain key (search school and each row store) |
| Company Name | STRNAM | Char 40 | -- | Displayed above the list and per row |

### 2.3 User Menu Profile (MENUPRF)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | USERID | Char 10 | PK | Chain from the job user profile |
| User Number | MENUSR | Numeric | -- | Internal user number (zero if not found) |

### 2.4 Sales Team / Staff List (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (layout per staged file) | -- | -- | (user number + store, inferred from the commented KEYSTR) | Opened at startup, never read; all usage commented out by the 29/02/2012 revision |

### 2.5 Menu Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Text | CTLCTR | Char | PK | Screen header |

---

## 3. Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Store | School | MKTSTE -> TBLSTR | Many-to-one | Confirmed | Store number is a school number; company name looked up per row and for the search |
| R-002 | User | Menu Profile | (SDS) -> MENUPRF | One-to-one lookup | Confirmed | Job user id -> internal user number (zero if absent) |
| R-003 | User + Store | Access list | MENUPRF/SCHUAL -> MKTSTE | Many-to-many (legacy) | Disabled | SCHUAL loop and SGM527 check commented out on 29/02/2012 |
| R-004 | Caller | Store | (parameter) -> MKTSTE | Exclusion | Confirmed | When no search number, the caller's store number is excluded from the list |

---

## 4. Key Design Notes

- The module doubles as a picker: it is an enquiry screen whose 'X' selection returns
  store number / SMS phone / SMS name to the caller.
- The 29/02/2012 revision moved from a per-user access list (SCHUAL + SGM527) to a
  caller-supplied store number comparison; the access-list file remains open but dead.
- The key list (user number + store number) built at startup is no longer used by the
  SETLL (dead code from the SCHUAL era).
- Read-only module: no writes anywhere.

---

## 5. ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER {
        string UserId
        numeric UserNumber
    }
    SCHOOL {
        numeric SchoolNumber
        string CompanyName
    }
    STORE {
        numeric StoreNumber
        string StoreType
        string SmsPhone
        string SmsName
    }
    SALES_TEAM_STAFF_LIST {
        numeric UserNumber
        numeric StoreNumber
    }
    USER ||--o| SALES_TEAM_STAFF_LIST : "legacy access list, disabled"
    USER ||--o{ SCHOOL : "authorised for, legacy"
    SCHOOL ||--o{ STORE : "has stores"
```

Note: the SALES_TEAM_STAFF_LIST relationship is application-disabled (commented-out
code); STORE rows reference SCHOOL only through the store-number lookup into the
school master.

---

*End of SST903 ERD.*
