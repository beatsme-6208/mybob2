# Entity Relationship Diagram: Course Unit Extension Enquiry

**Module:** SGM638 - Course Unit Extension Enquiry
**Menu Description:** Course Unit Extension Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026 (Session 28)

---

## Diagram

> **Diagram placeholder** — regenerate with mermaid.ink and embed as `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CompanyName
        string ControlScreen
    }

    COURSE_UNIT {
        int UnitNumber PK
        string UnitCode
        string UnitDescription
    }

    EXTENSION_RECORD {
        int UnitNumber PK
        int MonthNumber PK
        string BookingCode FK
        string EnrolmentReportFlag
    }

    BOOKING_CODE_TABLE {
        string BookingCode PK
        string BookingDescription
    }

    CALLING_PROGRAMME {
        string ReturnedUnitCode
    }

    SYSTEM_CONTROL ||--o{ COURSE_UNIT : "provides header"
    COURSE_UNIT ||--o{ EXTENSION_RECORD : "has extensions"
    EXTENSION_RECORD }o--|| BOOKING_CODE_TABLE : "booking code decoded via"
    EXTENSION_RECORD ||--o| CALLING_PROGRAMME : "selected code returned to"
```

---

## Entity Descriptions

### SYSTEM_CONTROL
Represents the system-wide control record (MENUCTL). Provides the company name shown in the screen header. Read once at startup; not modified.

### COURSE_UNIT
The parent entity (physical file: SGMCCU; logical file: SGMCCUL1 keyed by Unit Code). Each Course Unit is identified by a numeric Unit Number and an 8-character Unit Code (short name). The Unit Description is retrieved per unit and shown in the results list header and each row.

### EXTENSION_RECORD
The primary entity displayed in the results list (physical file: SGMCUX, keyed by Unit Number). Each record links a Course Unit to a Booking Code and a Month Number, with an Enrolment Report flag. The composite key is Unit Number + Month Number. Multiple extension records may exist per course unit.

### BOOKING_CODE_TABLE
A supporting entity providing the plain-language description of each Booking Code (decoded via the TBLF04 utility using the SGUBKC table name). Used to populate the Booking Code Description column in each results row.

### CALLING_PROGRAMME
Represents the external programme (e.g. SGM637 Course Unit Extension Maintenance) that invokes this screen in Maintenance mode. The selected Course Unit Code is returned to it. In Enquiry mode, no value is returned.

---

## Relationships

| Relationship | Type | Description |
|---|---|---|
| SYSTEM_CONTROL to COURSE_UNIT | One-to-many | Control record provides header information displayed with the unit list |
| COURSE_UNIT to EXTENSION_RECORD | One-to-many | Each course unit may have zero or more extension records; units with no extensions do not appear in the list |
| EXTENSION_RECORD to BOOKING_CODE_TABLE | Many-to-one | Each extension row's Booking Code is decoded to a description; blank if the code is not in the table |
| EXTENSION_RECORD to CALLING_PROGRAMME | One-to-zero-or-one | At most one extension row is selected per session in Maintenance mode; Enquiry mode returns nothing |

---

## Key Attributes

| Attribute | Business Meaning | Source File |
|---|---|---|
| UnitCode | 8-character short name of the course unit | SGMCCUL1 (SGUSNM) |
| UnitNumber | Numeric unit identifier | SGMCCU (SGUNUM) |
| UnitDescription | Full name of the course unit | SGMCCU (SGUDSC) |
| MonthNumber | Month number for this extension record (1-40) | SGMCUX (SGUMTH) |
| BookingCode | 3-character booking arrangement code | SGMCUX (SGUBKC) |
| BookingDescription | Decoded description of the booking code | TBLF04 lookup (SGUBKC table) |
| EnrolmentReportFlag | Flag indicating inclusion in enrolment reporting | SGMCUX (SGURPT) |

---

*ERD derived from source analysis of SGM638 (OPM RPG, IBM i). Entity names are business terms; physical file names are noted in Key Attributes for traceability.*
