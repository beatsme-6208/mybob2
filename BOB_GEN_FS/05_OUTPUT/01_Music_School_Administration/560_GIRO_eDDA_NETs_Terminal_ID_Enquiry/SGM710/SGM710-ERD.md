# SGM710 -- GIRO eDDA NETs Terminal ID Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S560 | Menu Name: GIRO eDDA NETs Terminal ID Enquiry | Program: SGM710
Built: December 2026 | Standard: Business View v2

> **Module:** GIRO eDDA NETs Terminal ID Enquiry (SGM710, no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** SCHTEM, POSTEM, TBLSTR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Terminal Record | SCHTEM | Terminal ID (10A) | Main list driver; NETs terminal ID, store link, audit fields |
| POST Terminal Record | POSTEM | NETs Terminal ID | Store number lookup (chain on SCHTID) |
| School Master | TBLSTR | School Number (store number) | Store short name lookup |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

---

## 2. Entity Definitions

### 2.1 School Terminal Record (SCHTEM)

Not staged (file layout). Fields used by SGM710:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Terminal ID | (SETLL key) | Char 10 | PK | Search position; also displayed |
| NETs Terminal ID | SCHTID | Char 10 | -- | Chain key to POSTEM; displayed |
| School Program Group | SCHPPG | Char | -- | 'SPM885' suppresses store resolution |
| Printer Identifier | SCHPR1 | Char | -- | Displayed per row |
| Created Date | SCHCDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Created By | SCHCID | Char | -- | Displayed per row |
| Updated Date | SCHUDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Updated By | SCHUID | Char | -- | Displayed per row |

### 2.2 POST Terminal Record (POSTEM)

Not staged (file layout). Fields used by SGM710:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| NETs Terminal ID | (chain key) | Char 10 | PK | Chain from SCHTEM SCHTID |
| Store Number | POSSTR | Numeric 3 | -- | Copied to YTRNUM; used to chain TBLSTR |

### 2.3 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK | Chain from POSTEM POSSTR |
| Store Short Name | (short name field) | Char | -- | Displayed as YTSHRT |

### 2.4 Menu Control (MENUCTL)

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
| R-001 | School Terminal | POST Terminal | SCHTEM -> POSTEM | One-to-one lookup | Confirmed | Chain on NETs terminal ID; store number if found |
| R-002 | POST Terminal | School | POSTEM -> TBLSTR | Many-to-one | Confirmed | Store number resolved to short name |
| R-003 | School Terminal | School Program Group | SCHTEM (internal) | Attribute | Confirmed | SCHPPG = 'SPM885' suppresses store resolution |

---

## 4. Key Design Notes

- The module is a forward pager over one keyed file (SCHTEM by terminal ID); there is
  no backward navigation.
- The ROLLUP key is hinted in the footer but NOT defined in the staged DSPF or RPG;
  a new terminal ID entry is the only way to reposition the list.
- Store resolution is a two-step chain: SCHTEM.SCHTID -> POSTEM.POSSTR -> TBLSTR
  (short name). The SPM885 program group check short-circuits this chain.
- Read-only module: no writes anywhere.

---

## 5. ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_TERMINAL {
        string TerminalId
        string NetsTerminalId
        string SchoolProgramGroup
        string PrinterIdentifier
        date CreatedDate
        string CreatedBy
        date UpdatedDate
        string UpdatedBy
    }
    POST_TERMINAL {
        string NetsTerminalId
        numeric StoreNumber
    }
    SCHOOL {
        numeric SchoolNumber
        string ShortName
    }
    SCHOOL_TERMINAL ||--o| POST_TERMINAL : "references via NETs ID"
    POST_TERMINAL }o--|| SCHOOL : "store number resolves to"
```

Note: The relationship from SCHOOL_TERMINAL to POST_TERMINAL is a lookup (chain), not
a foreign key constraint. Physical file layouts beyond the fields listed above are
Unable to determine from source code.

---

*End of SGM710 ERD.*
