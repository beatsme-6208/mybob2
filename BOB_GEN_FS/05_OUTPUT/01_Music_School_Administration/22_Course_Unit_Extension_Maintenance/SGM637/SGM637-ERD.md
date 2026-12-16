# Course Unit Extension Maintenance
## Entity Relationship Document

**Primary Program:** SGM637  
**Menu Description:** Course Unit Extension Maintenance  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The core entity is the **Course Unit Extension** (physical: SGMCUX), which is a child of the **Course Unit** (SGMCCU). Each course unit may have zero or more extension rows, each combining a month number, a booking code, and an optional SKU reference. The booking code is validated against the **Booking Code Reference** (SGUBKC partition of TBLFILE) and the SKU against **Inventory Item** (INVMST).

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    COURSE_UNIT ||--o{ COURSE_UNIT_EXTENSION : "has"
    COURSE_UNIT_EXTENSION }o--|| BOOKING_CODE_REF : "typed by"
    COURSE_UNIT_EXTENSION }o--o| INVENTORY_ITEM : "references"

    COURSE_UNIT {
        int UnitNumber PK
        string ShortName
        string Description
    }
    COURSE_UNIT_EXTENSION {
        int UnitNumber PK_FK
        int MonthNumber PK
        string BookingCode PK
        int SkuNumber FK
        string EnrolmentReportFlag
    }
    BOOKING_CODE_REF {
        string Code PK
        string Description
    }
    INVENTORY_ITEM {
        int SkuNumber PK
        string Description
        string Status
    }
```

---

## 3. Entity Descriptions

### CourseUnitExtension (physical: SGMCUX)

| Business Attribute | Description |
|---|---|
| Unit Number | Foreign key to Course Unit (SGMCCU) |
| Month Number | Month within the course (1 to 40) |
| Booking Code | Reference to booking code table (SGUBKC partition) |
| SKU Number | Optional reference to inventory item |
| Enrollment Report Flag | 1-char flag controlling report printing |

### CourseUnit (physical: SGMCCU)

| Business Attribute | Description |
|---|---|
| Unit Number | Primary key |
| Short Name | Navigation key |
| Description | Display name |

### BookingCodeReference (partition: SGUBKC in TBLFILE)

| Business Attribute | Description |
|---|---|
| Code | 3-character booking code |
| Description | Code description |

### InventoryItem (physical: INVMST)

| Business Attribute | Description |
|---|---|
| SKU Number | Inventory item key |
| Description | Item description |
| Status | Active/Inactive flag |

---

## 4. Relationships

| Relationship | Type | Description |
|---|---|---|
| Course Unit to Extension | One-to-many | A unit has zero or more monthly extension rows |
| Extension to Booking Code | Many-to-one | Each extension row references one booking code |
| Extension to Inventory Item | Many-to-zero-or-one | Optional SKU reference per extension row |

---

## 5. Database Design Findings

1. **Composite PK on SGMCUX:** The primary key is SGUNUM + SGUMTH + SGUBKC. This is enforced by application-level duplicate check; no database-level UNIQUE key was confirmed in source.

2. **Full-replace save pattern:** Every save deletes all SGMCUX records for the unit and re-inserts them. This means an interrupted save leaves no extension records for that unit. No commit/rollback mechanism is in place.

3. **INV002 cross-system dependency:** The SKU search popup (INV002) calls an inventory system. Source not found in BIBASSRC. This is a migration risk if the inventory module is migrated to a different system.

4. **Enrollment report flag is unvalidated:** The FORRPT field accepts any single character. The business meaning (Y=include in report, blank=exclude) is inferred from context and no validation exists in source.

5. **No audit log:** Unlike SGM530 which logs SGMCCU changes via CHG001, SGM637 does not write any change log for SGMCUX operations.
