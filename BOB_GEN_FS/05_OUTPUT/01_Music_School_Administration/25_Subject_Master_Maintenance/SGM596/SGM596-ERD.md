# Subject Master Maintenance
## Entity Relationship Document

**Primary Program:** SGM596  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The core entity is **Subject** (physical: SGMSUB), a standalone reference record for a teaching area. It is referenced by the **Course Subject** file (SGMCUS) which links subjects to course units. The subject record carries its own audit fields (created/updated by, date, time).

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    SUBJECT ||--o{ COURSE_SUBJECT : "assigned to"
    SCHOOL_USER ||--o{ SUBJECT : "created by"

    SUBJECT {
        int SubjectNumber PK
        string ShortName
        string Description
        int TotalHours
        int HoursPerSession
    }
    COURSE_SUBJECT {
        int SubjectNumber FK
        int CourseUnitNumber FK
    }
    SCHOOL_USER {
        string UserId PK
        string UserName
    }
```

---

## 3. Entity Descriptions

### Subject (physical: SGMSUB)

| Business Attribute | Description |
|---|---|
| Subject Number | Auto-assigned sequential number |
| Short Name | 8-character unique navigation key |
| Description | Full description (40A) |
| Total Hours | Total hours for this subject |
| Hours per Session | Hours taught in each session |
| Created By / Date / Time | Audit fields |
| Updated By / Date / Time | Audit fields |

### CourseSubject (physical: SGMCUS)

| Business Attribute | Description |
|---|---|
| Subject Number | FK to Subject |
| Course Unit Number | FK to Course Unit (maintained elsewhere) |

---

## 4. Relationships

| Relationship | Type | Description |
|---|---|---|
| Subject to Course Subject | One-to-many | A subject can be assigned to multiple course units |

---

## 5. Database Design Findings

1. **Auto-assigned number is sequential scan:** Subject number is assigned by SETGT *HIVAL / READP - same pattern as other SGM programs. Concurrent sessions risk duplicate assignment.

2. **Short name immutability is application-enforced only:** The short name is display-only in change mode via DDS conditioning, but there is no unique key enforced at database level on SGMSUB.SGSSNM. SGMSUBL1 (logical keyed on SGSSNM) provides navigation but uniqueness is only application-checked.

3. **Delete guard is a full scan:** The delete guard reads SGMCUS sequentially from *LOVAL to find any reference to the subject number. For a large SGMCUS file, this becomes an O(n) operation.

4. **No cascade delete:** Deleting SGMSUB does not cascade to SGMCUS. Orphaned SGMCUS records are possible if the application-level guard fails.

---

## 6. Impact Analysis

| Change Scenario | Impact |
|---|---|
| Rename a subject short name | Not supported after creation; short name is locked |
| Delete a course unit that references a subject | Orphan risk in SGMCUS (not checked in this module) |
| Large number of course-subject assignments | Delete guard performance degrades linearly |
