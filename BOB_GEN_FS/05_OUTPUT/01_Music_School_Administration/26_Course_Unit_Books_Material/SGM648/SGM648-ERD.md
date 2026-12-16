# CourseUnit Books/Material Maintenance
## Entity Relationship Document

**Primary Program:** SGM648  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The core entity is **Course Unit Book/Material** (physical: SGMUBK), linking a **Course Unit** (SGMCCU) to an **Inventory Item** (INVMST) for a date range.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    COURSE_UNIT ||--o{ COURSE_UNIT_BOOK : "requires"
    INVENTORY_ITEM ||--o{ COURSE_UNIT_BOOK : "referenced by"

    COURSE_UNIT {
        int UnitNumber PK
        string ShortName
    }
    COURSE_UNIT_BOOK {
        int UnitNumber PK_FK
        int SkuNumber PK_FK
        int StartDateYMD PK
        int EndDateYMD
    }
    INVENTORY_ITEM {
        int SkuNumber PK
        string Description
        string Status
    }
```

---

## 3. Entity Descriptions

### CourseUnitBook (physical: SGMUBK)

| Business Attribute | Description |
|---|---|
| Unit Number | FK to Course Unit |
| SKU Number | FK to Inventory Item |
| Start Date | YMD stored 8Y0; entered in DMY |
| End Date | Optional YMD end date |

---

## 4. Database Design Findings

1. **Date stored as YMD numeric:** SYMD (start date) is stored as 8Y0 in YMD format after conversion from DMY entry. This is non-standard and requires conversion for display and reporting.

2. **Composite PK:** Unit number + SKU + start date forms the PK. If the same SKU needs to be re-assigned to the same unit from a different start date, a new record is created.

3. **INV002 cross-system dependency:** Same risk as SGM637 - INV002 source not found in BIBASSRC.

4. **No audit fields:** Unlike SGM596 and SGM530, SGMUBK does not appear to carry created/updated audit timestamps in the displayed fields. The source initialises CREDTE/CRETIM/CREUSR fields but these are set to zero before writing.

5. **Delete added late:** The delete function was added 9 years after program creation (April 2016). No records are protected by any guards before deletion.
