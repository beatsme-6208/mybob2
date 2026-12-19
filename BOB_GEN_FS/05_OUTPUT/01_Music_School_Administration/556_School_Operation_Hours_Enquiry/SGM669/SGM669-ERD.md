# SGM669 -- School Operation Hours Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S556 | Menu Name: School Operation Hours Enquiry | Program: SGM669
Built: December 2026 | Standard: Business View v2

> **Module:** School Operation Hours Enquiry (SGM669, no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** SGMOPN, TBLSTR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Operation Hours Schedule | SGMOPN | School Number | Main list driver; one schedule per school |
| School Master | TBLSTR | School Number | Name lookup for the search field and each row |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

Opening codes and closing codes referenced by a schedule resolve to the opening hours
and closing hours detail masters maintained by the Opening Hours Administration and
Closing Hours Administration modules (SGM548 / SGM550 popups). Those physical files are
not referenced by SGM669 itself and are not staged in this module: Unable to determine
from source code.

---

## 2. Entity Definitions

### 2.1 School Operation Hours Schedule (SGMOPN)

Not staged (file layout). Fields used by SGM669:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK (SETLL key) | Search position; company name looked up here |
| Opening Code | SOPCOD | Char 3 | -- | Yellow column; drill-down key to SGM548 |
| Closing Code | SCLCOD | Char 3 | -- | Blue column; drill-down key to SGM550 |
| Effective Date | STREDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| End Date | STRNDT | Numeric 8 (YMD) | -- | Zero = open-ended; earlier than system date -> hidden |

### 2.2 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK | Chain key |
| Company Name | STRNAM | Char 40 | -- | Displayed for the search school and per row |

### 2.3 Menu Control (MENUCTL)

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
| R-001 | School | Operation Hours Schedule | TBLSTR -> SGMOPN | One-to-many | Confirmed | One schedule per school; name lookup by school number |
| R-002 | Operation Hours Schedule | Opening Hours Code | SGMOPN -> SGM548 (file not staged) | Many-to-one (inferred) | Not determinable | Opening code resolves via the SGM548 popup |
| R-003 | Operation Hours Schedule | Closing Hours Code | SGMOPN -> SGM550 (file not staged) | Many-to-one (inferred) | Not determinable | Closing code resolves via the SGM550 popup |

---

## 4. Key Design Notes

- The module is a pure forward pager over one keyed file (SGMOPN by school number);
  there is no backward navigation and no ROLLUP key in the staged source.
- Schedule validity is derived at display time (end date vs system date); the file
  itself carries no active/void flag visible to SGM669.
- Opening and closing times live in separate code masters reached by popup; SGM669
  shows only the codes.
- Read-only module: no writes anywhere.

---

## 5. ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber
        string CompanyName
    }
    SCHOOL_OPERATION_HOURS_SCHEDULE {
        numeric SchoolNumber
        string OpeningCode
        string ClosingCode
        date EffectiveDate
        date EndDate
    }
    OPENING_HOURS_CODE {
        string OpeningCode
    }
    CLOSING_HOURS_CODE {
        string ClosingCode
    }
    SCHOOL ||--o| SCHOOL_OPERATION_HOURS_SCHEDULE : "runs"
    SCHOOL_OPERATION_HOURS_SCHEDULE }o--|| OPENING_HOURS_CODE : "opens with"
    SCHOOL_OPERATION_HOURS_SCHEDULE }o--|| CLOSING_HOURS_CODE : "closes with"
```

Note: OPENING_HOURS_CODE and CLOSING_HOURS_CODE physical files are not staged in this
module (reached via the SGM548 / SGM550 popups); their layouts are Unable to determine
from source code.

---

*End of SGM669 ERD.*
