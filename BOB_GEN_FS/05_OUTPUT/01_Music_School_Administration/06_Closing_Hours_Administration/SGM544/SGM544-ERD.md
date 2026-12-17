# Closing Hours Information Maintenance
## Entity Relationship Diagram

**Module:** Closing Hours Information Maintenance
**Primary Program:** SGM544CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## 1. Overview

This ERD describes the database entities accessed by the Closing Hours Information Maintenance module (SGM544CL / SGM544). The module maintains records that define when a school location is closed, linking a closing hour header (the code and description) to one or more closing hour detail records (each defining a specific period: start date/time, end date/time, type, and remark).

---

## 2. Entity Diagram

```mermaid
erDiagram
    CLOSING_HOUR_HEADER {
        char SCLCOD PK "Closing Hour Code (3A)"
        char SCLDSC "Description (40A)"
    }

    CLOSING_HOUR_DETAIL {
        char SCLCOD PK_FK "Closing Hour Code (3A)"
        decimal SCLSDT PK "Start Date YYYYMMDD (8,0)"
        decimal SCLSTI PK "Start Time HHMM (4,0)"
        decimal SCLEDT "End Date YYYYMMDD (8,0)"
        decimal SCLETI "End Time HHMM (4,0)"
        char SCLTYP "Closing Type (1A)"
        char SCLREM "Remark (40A)"
    }

    SCREEN_HEADER_CONTROL {
        decimal CTLREC PK "Record Key (always 1)"
        char CTLCTR "School Name for Screen Header (40A)"
        char CTLSCR "Screen Footer Text (78A)"
    }

    CLOSING_TYPE_REFERENCE {
        char TBLNAM PK "Table Name (6A) = SCLTYP"
        char TBLVAL PK "Type Code (1A)"
        char TBLDSC "Type Description (35A)"
    }

    CLOSING_HOUR_HEADER ||--o{ CLOSING_HOUR_DETAIL : "has closing periods"
    CLOSING_TYPE_REFERENCE ||--o{ CLOSING_HOUR_DETAIL : "classifies closing type"
```

**Diagram Placeholder:**
![ERD - Closing Hours Information Maintenance](diagrams/fig_erd.jpg)

---

## 3. Entity Descriptions

### Closing Hour Header (SGMCLH)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| SCLCOD | Closing Hour Code | 3A | PK | 3-character code identifying the closing hour group |
| SCLDSC | Description | 40A | | Human-readable name for the closing hour code |

**Usage in module:** Read-only. Chained by WCLCOD to validate the code and retrieve the description for display on both screens. Not updated or created by this module.

---

### Closing Hour Detail (SGMCLD)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| SCLCOD | Closing Hour Code | 3A | PK (part 1) | Links to Closing Hour Header |
| SCLSDT | Start Date | 8,0 | PK (part 2) | YYYYMMDD internal format |
| SCLSTI | Start Time | 4,0 | PK (part 3) | HHMM format (e.g. 0900 = 09:00) |
| SCLEDT | End Date | 8,0 | | YYYYMMDD internal format |
| SCLETI | End Time | 4,0 | | HHMM format |
| SCLTYP | Closing Type | 1A | | Code validated against SCLTYP reference table |
| SCLREM | Remark | 40A | | Optional free-text note (renamed from SCDDSC on 16/02/2006) |

**Usage in module:** Full create, read, update, and delete. The composite primary key (SCLCOD + SCLSDT + SCLSTI) is immutable after creation -- to change the start date or time, the record must be deleted and re-entered.

**Critical finding:** The key is composite and implicit (no UNIQUE keyword enforced at the DDS level in the source reviewed). Duplicate key prevention relies on the application-level CHAIN check.

---

### Screen Header Control (MENUCTL)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| CTLREC | Record Selector | decimal | PK (always = 1) | Only record 1 is ever chained |
| CTLCTR | School Name | 40A | | Displayed on row 1 of both screens |
| CTLSCR | Screen Footer | 78A | | Displayed on row 21 of both screens |

**Usage in module:** Read-only. OPEN, CHAIN(1), CLOSE pattern. Not updated by SGM544.

---

### Closing Type Reference (TBLFILE -- SCLTYP partition)

| Attribute | Business Name | Type | Key | Notes |
|---|---|---|---|---|
| TBLNAM | Table Name | 6A | PK (part 1) | Always 'SCLTYP' for this module |
| TBLVAL | Type Code | 1A | PK (part 2) | The code entered by the user in the Closing Type field |
| TBLDSC | Type Description | 35A | | Description displayed next to the Closing Type field |

**Usage in module:** Read-only. Accessed via TBLF04 (description lookup) and TBLF03 (interactive popup). Not directly opened as a file by SGM544 -- accessed through sub-program calls.

---

## 4. Relationships

| Relationship | Type | Description |
|---|---|---|
| Closing Hour Header to Closing Hour Detail | One-to-many | One header code may have many detail records (each for a different closing period) |
| Closing Type Reference to Closing Hour Detail | One-to-many (inferred) | Each detail record references exactly one closing type code from the reference table |

---

## 5. Data Flow Summary

| Screen | File | Operation | Description |
|---|---|---|---|
| Screen 1 | MENUCTL | Read | Retrieve school name and footer for display |
| Screen 1 | SGMCLH | Read (CHAIN) | Validate closing hour code and retrieve description |
| Screen 1 | SGMCLD | Read (CHAIN/READ/READP) | Load existing record for update; roll-key navigation |
| Screen 2 (new) | SGMCLD | Write | Tentative record created with key fields and defaults |
| Screen 2 (update) | SGMCLD | Read then Update | Re-chain for update; apply end date/time/type/remark |
| Screen 2 (delete) | SGMCLD | Delete | Remove the record when Cmd 24 is used |
| Screen 2 (cancel new) | SGMCLD | Delete | Remove tentative record if user cancels |

---

## 6. Critical Findings

| Finding | Impact |
|---|---|
| Composite primary key on SGMCLD is implicit | No UNIQUE DDS keyword confirmed in staged source. Application-level CHAIN prevents duplicates, but no DB-level enforcement. |
| Tentative write pattern creates orphan risk | Record is written at the end of Screen 1 processing. If the job ends before Screen 2 completes, an incomplete record (no end date/time) remains. |
| SGMCLH is read-only in this module | Closing hour header codes must be maintained in a separate module. If a code is deleted externally, all its detail records become orphaned. |
| *IN27 (remark field highlight) is never SET | Defined in DDS as a conditioning indicator for WCDDSC on Screen 2, but never set in RPG. The remark field is never highlighted on validation errors. |

---

## 7. AS/400 Files Downloaded This Session

**None.** All source files were already staged locally prior to this session.
