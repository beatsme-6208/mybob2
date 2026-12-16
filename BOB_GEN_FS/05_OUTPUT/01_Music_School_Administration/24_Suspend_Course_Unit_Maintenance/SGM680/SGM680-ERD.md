# Suspend Course Unit Maintenance
## Entity Relationship Document

**Primary Program:** SGM680  
**Menu Description:** Suspend Course Unit Maintenance  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The core entity is **Suspended Course Unit Fee** (physical: SGMCFX), which records the suspension of a course unit at a specific school for a specific class hours type. It is a child of **Course Unit** (SGMCCU) and references **Store** (TBLSTR) and **Class Hours Type** (SOPTYP partition of TBLFILE).

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    COURSE_UNIT ||--o{ SUSPENDED_COURSE_UNIT_FEE : "suspended at"
    STORE ||--o{ SUSPENDED_COURSE_UNIT_FEE : "at school"
    CLASS_HOURS_TYPE ||--o{ SUSPENDED_COURSE_UNIT_FEE : "typed by"

    COURSE_UNIT {
        int UnitNumber PK
        string ShortName
    }
    SUSPENDED_COURSE_UNIT_FEE {
        int UnitNumber PK_FK
        int SchoolNumber PK_FK
        string HoursType PK_FK
        int EffectiveDate PK
        string Status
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

### SuspendedCourseUnitFee (physical: SGMCFX)

| Business Attribute | Description |
|---|---|
| Unit Number | Foreign key to Course Unit |
| School Number | Foreign key to Store |
| Hours Type | Class hours indicator code |
| Effective Date | Date from which suspension is effective (DDMMYYYY stored as 8Y0) |
| Status | A=Active, I=Inactive |

---

## 4. Database Design Findings

1. **Composite four-part PK:** SFXUNM + SFXSTR + SFXPEK + SFXEFD forms the primary key. Navigation uses logical SGMCFXL1 keyed on unit+school.

2. **No authentication in controller:** SGM680 has no CLP. This means any IBM i user with menu access and program call authority can invoke it. This is a security gap if fine-grained access control is needed.

3. **Status field limited to A/I:** The status 'A' (active) is set only on new records; changing an existing record requires 'I'. There is no workflow or approval mechanism for the transition.

4. **Multi-school dependency on SGM686:** The multi-school add path delegates entirely to SGM686. If SGM686 fails or is not available, the multi-school feature is unavailable.

5. **No explicit delete function:** The source does not show a Cmd24 delete key. Suspension records can only be inactivated, not deleted.
