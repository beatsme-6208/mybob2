# Admin. Charge Generation Date Enq
## Entity Relationship Diagram (Business View)
> **Module:** Admin. Charge Generation Date Enq (SGM609CL / SGM609)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMACT, MENUCTL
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
| Admin Charge Item | SGMACT | Item Month (key inferred from RPG SETLL on the month field) | Read-only subfile source; one line per charge item month |
| System Control | MENUCTL | Control key (record 1) | Supplies the system name for the header and command line |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADMIN_CHARGE_ITEM ||--o{ CHARGE_SELECTION : "chosen as"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    ADMIN_CHARGE_ITEM {
        int ItemMonth "YYYYMM item month"
        int ItemDay "Day of month"
        decimal ChargeAmount "Charge in dollars, 2 decimals"
        string Remark "Free text remark, 40 chars"
    }
    CHARGE_SELECTION {
        int SelectedItemMonth "Month returned to the caller"
    }
    SYSTEM_CONTROL {
        string SystemName "Name shown in header"
        string CenteredName "Name shown centered"
        string ShortName "Short system name"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "Search For Admin. Charge"
    }
```

Note: CHARGE_SELECTION and APPLICATION_SCREEN are logical participants (the
selection result and the screen itself), not database files; they are shown for
completeness of the relationship.

## 3. Entity Definitions

### 3.1 Admin Charge Item (SGMACT)

The physical file definition is not staged; the fields below are the business
meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Item Month (SACIYM) | 6-digit | Item month in YYYYMM form; the search key |
| Item Day (SACDAY) | 2-digit | Day of the month for the charge item |
| Charge Amount (SACACA) | 7-digit, 2 decimals | Charge amount in dollars |
| Remark (SACDSC) | 40-char | Free-text remark for the item |

Key: Item Month (the program SETLLs the file with the month field alone).

### 3.2 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSHT | 10-char | Short system name |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

The program chains record 1 and reads the centred name and command-line text.

## 4. Relationship Descriptions

- **ADMIN_CHARGE_ITEM ||--o{ CHARGE_SELECTION ("chosen as")**: the user marks at
  most one item line with "X"; the item month of the chosen line is the output
  of the module. This is a transient relationship (no record is written).
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the
  system control file provides the header name and command-line text.

## 5. Key Design Notes

- The admin charge table is a simple per-month schedule keyed by item month;
  the enquiry walks the table forward from the search month.
- Amounts are stored as packed decimal with 2 decimals and shown with a dollar
  edit code.
- The module is read-only: no create, update or delete of charge items exists
  in the staged source; maintenance is done by other (unstaged) programs.
- MENUCTL is opened with update capability (UC) by convention but is only read
  here.

## 6. Known Gaps and Migration Notes

- The SGMACT physical file definition is not staged; the field list is derived
  from the RPG/DSPF usage and the key is inferred from the SETLL.
- No file-level relationship exists between SGMACT and MENUCTL.
- Migration: SGMACT maps to a table keyed by item_month (YYYYMM) with a decimal
  amount and a text remark.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (SGM609.RPG, SGM609CL.clp, SGM609FM.DSPF) for S562 |
