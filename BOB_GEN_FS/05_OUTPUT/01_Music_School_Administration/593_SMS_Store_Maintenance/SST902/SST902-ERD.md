# SMS Store Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** SMS Store Maintenance (SST902)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MKTSTE, TBLSTR, MENUCTL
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

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Store Contact | MKTSTE | store number + phone | The maintained SMS contact record (read/write) |
| Store | TBLSTR | store number | Store number validity and name |
| Change Log | CHG001 log file (name not staged) | log key (store number) | Before/after audit of adds, changes, deletes |
| Command Key Table | MENUCTL | 1 | Command key labels |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    STORE ||--o{ STORE_CONTACT : "has contact"
    STORE_CONTACT ||--o{ CHANGE_LOG : "audited by"
```

---

## 3. Entity Definitions

### Store Contact (MKTSTE)
| Field | Type | Description |
|---|---|---|
| Store number (STESTR) | numeric(3) | Key (first part) |
| Contact phone (STEPHN) | alpha(20) | Key (second part); SMS contact number |
| Contact name (STENAM) | alpha(8) | "Name appeared in SMS" |
| Store type (STETYP) | alpha(1) | 'S' = SMS contact (set on create) |

### Store (TBLSTR)
| Field | Type | Description |
|---|---|---|
| Store number | numeric(3) | Key; validated on new records |
| Store name | alpha(30) | Displayed on the screens |

### Change Log (CHG001 log file)
| Field | Type | Description |
|---|---|---|
| Log file | alpha(8) | 'MKTSTE ' for the data entry, '*END    ' for the closing entry |
| Log key | - | Store number |
| Program | alpha(8) | 'SST902' |
| Action | alpha(5) | '*ADD ', '*CHG ', '*DEL ' |
| Before / after values | - | Store number + name + phone |

The physical log file name is not part of this module's staged source
("Unable to determine from source code").

---

## 4. Relationship Descriptions

- **Store has Store Contact:** a store may have contact rows; this module
  maintains the SMS-type ('S') rows. The duplicate rule is on the pair
  (store number, phone), so a store can hold several contact rows; the SMS
  sending modules require exactly one 'S' row per school for automatic
  contact resolution.
- **Store Contact audited by Change Log:** every add/change/delete produces
  a before/after change-log entry (plus a closing '*END' entry).

---

## 5. Key Design Notes

- This module is the data source behind the school contact resolution in
  modules S591 (SST572) and S592 (SST580): their GETPHN subroutines read
  MKTSTE type 'S'.
- Concurrency protection is per-record (DEV500 lock handler with warning and
  retry) rather than advisory.
- Audit is value-based: the log is written only when before and after values
  differ.

---

## 6. Known Gaps and Migration Notes

- The change-log physical file and its layout are not staged; CHG001 is the
  writer but the destination file is "Unable to determine from source code"
  from this module alone.
- SST903 (search popup) is not staged.
- No user-authority data model is present in the staged source; access
  control is menu and object authority only.
- MKTSTE holds other store types besides 'S'; their maintenance is outside
  this module.
