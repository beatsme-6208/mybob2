# Course Unit Fee Maintenance
## Entity Relationship Document

**Primary Program:** SGM528  
**Menu Description:** Course Unit Fee Maintenance  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The core entity is **Course Unit Fee** (physical: SGMCUF), which records the fee charged for a specific course unit at a specific store for a specific class hours type, effective from a given year-month. It has a composite primary key of four fields. The fee record is validated against **Course Unit** (SGMCCU), **Store** (TBLSTR), and **Class Hours Type** (SOPTYP partition of TBLFILE). Active-class and active-student checks reference **Class Master** (SGMCLSL4) and **Student Movement** (SSTMTML2) for deletion guards.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fees"
    STORE ||--o{ COURSE_UNIT_FEE : "charges at"
    CLASS_HOURS_TYPE ||--o{ COURSE_UNIT_FEE : "typed by"
    COURSE_UNIT_FEE ||--o{ CLASS_MASTER : "guarded by"
    COURSE_UNIT_FEE ||--o{ STUDENT_ENROLMENT : "guarded by"

    COURSE_UNIT {
        int UnitNumber PK
        string ShortName
        string Description
    }
    COURSE_UNIT_FEE {
        int UnitNumber PK_FK
        int StoreNumber PK_FK
        string HoursIndicator PK_FK
        int EffectiveYearMonth PK
        decimal FeeAmount
        int EndYearMonth
    }
    STORE {
        int StoreNumber PK
        string StoreName
    }
    CLASS_HOURS_TYPE {
        string Code PK
        string Description
    }
```

---

## 3. Entity Descriptions

### CourseUnitFee (physical: SGMCUF)

| Business Attribute | Description |
|---|---|
| Unit Number | Foreign key to Course Unit |
| Store Number | Foreign key to Store |
| Hours Indicator | Class hours type code |
| Effective Year-Month | YYYYMM start date |
| Fee Amount | The fee amount charged |
| End Year-Month | YYYYMM end date (zero if no end date) |

### CourseUnit (physical: SGMCCU)

Refer to SGM530 ERD for full description.

### Store (physical: TBLSTR)

| Business Attribute | Description |
|---|---|
| Store Number | 3-digit store identifier |
| Store Name | Display name |

### ClassHoursType (partition: SOPTYP in TBLFILE/TBLFLD)

| Business Attribute | Description |
|---|---|
| Code | 1-character peak/off-peak indicator |
| Description | Hours type description |

---

## 4. Relationships

| Relationship | Type | Description |
|---|---|---|
| Course Unit to Fee | One-to-many | A unit has fees at different stores and times |
| Store to Fee | One-to-many | A store has fees for different units |
| Hours Type to Fee | One-to-many | A type applies to many fee records |
| Fee to Class Master | One-to-many (guard) | Active classes prevent fee from being ended |
| Fee to Student Enrolment | One-to-many (guard) | Active enrolments prevent fee from being ended |

---

## 5. Database Design Findings

1. **Composite four-part PK:** SGUNUM + SNUM + SCFPEK + SCFSDT. No single-column unique identifier exists for this record. All four parts must be known to locate a specific fee.

2. **YYYYMM date format:** Fee dates are stored as 6-digit numbers (e.g. 202401 = January 2024), not standard date fields. Date arithmetic requires custom handling and cannot use native date functions.

3. **Active-class check is application-managed:** There are no database-level constraints preventing deletion or end-dating of fees when classes exist. The constraint is enforced only in RPG logic - and was toggled on/off six times.

4. **GST rate is dynamic:** The current GST rate is retrieved from GETGST at startup. If the GST rate changes mid-session, the rounding validation uses the rate that was current at login.

5. **Suspended unit coupling:** When a fee is ended, SGM680 is called if suspended records exist. This tight coupling between fee management and suspension management means changes to either program can break the other.

---

## 6. Impact Analysis

| Change Scenario | Impact |
|---|---|
| Change GST rate | Rounding validation changes at next login; existing odd-cent amounts are not retroactively checked |
| Remove a store from TBLSTR | Existing fee records for that store remain; navigation still works but store name will show blank |
| Delete course unit from SGMCCU | Fee records become orphans; no FK constraint |
