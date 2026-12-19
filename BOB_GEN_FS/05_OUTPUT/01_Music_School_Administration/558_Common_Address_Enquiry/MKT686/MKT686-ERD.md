# MKT686 -- Common Address Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S558 | Menu Name: Common Address Enquiry | Program: MKT686 (Controller: MKT686CL)
Built: December 2026 | Standard: Business View v2

> **Module:** Common Address Enquiry (MKT686CL / MKT686)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** MKT6DF (address master), MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| SingPost Address Record | MKT6DF | Postal Code (view MKT6DF), Street Name (view MKT6DFL2), Block/House# (view MKT6DFL1), Building Name (view MKT6DFL3) | Main list driver; four keyed views of the same physical table |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

The commented-out file RMKTSTT (renamed LOGL1) is a legacy building-status view that
is not staged and not used by active code.

---

## 2. Entity Definitions

### 2.1 SingPost Address Record (MKT6DF)

Not staged (file layout). Fields used by MKT686:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Postal Code | MKTPCD | Char 6 | PK (view MKT6DF) | Search key 1; returned on selection |
| Street Name | MKTSTM | Char | PK (view MKT6DFL2) | Search key 2; row display and ADD1 |
| Block/House Number | MKTBLK | Char | PK (view MKT6DFL1) | Search key 3; row display and ADD1 prefix |
| Building Name | MKTBLM | Char | PK (view MKT6DFL3) | Search key 4; row display and ADD3 |
| Floor | MKTFLR | Char | -- | Used in floor/unit assembly and caller filter |
| Unit | MKTUNT | Char | -- | Used in floor/unit assembly and caller filter |

### 2.2 Menu Control (MENUCTL)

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
| R-001 | Caller | Address Record | (parameters) -> MKT6DF | Filter | Confirmed | Caller postal code and floor/unit (A2) narrow the list at load time |
| R-002 | Address Record | Postal Code | MKT6DF | Attribute | Confirmed | Postal code is the primary search key and the return value |

The module is a single-table picker; there are no cross-file relationships (MENUCTL
is header-only).

---

## 4. Key Design Notes

- The address master is a single physical file (MKT6DF) exposed through four keyed
  logical views (MKT6DF, MKT6DFL1, MKT6DFL2, MKT6DFL3 -- all renaming RKT6DF), one
  per search key.
- The active search key is set once at startup (postal code); the toggle and popup
  commands are commented out, so only the postal-code key is operable.
- The commented-out file RMKTSTT (LOGL1) was a legacy building-status view; it is not
  staged and has no active usage.
- Read-only module: no writes anywhere.

---

## 5. ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SINGPOST_ADDRESS {
        string PostalCode
        string StreetName
        string BlockHouseNumber
        string BuildingName
        string Floor
        string Unit
    }
    MENU_CONTROL {
        string ControlText
    }
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "postal key view"
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "street key view"
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "block key view"
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "building key view"
```

Note: the four self-references represent the four keyed logical views (MKT6DF,
MKT6DFL2, MKT6DFL1, MKT6DFL3) over the single physical file. The layout fields beyond
those listed above are Unable to determine from source code (file not staged).

---

*End of MKT686 ERD.*
