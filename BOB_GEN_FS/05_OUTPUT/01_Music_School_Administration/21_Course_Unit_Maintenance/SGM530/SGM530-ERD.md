# Course Unit Maintenance
## Entity Relationship Document

**Primary Program:** SGM530  
**Menu Description:** Course Unit Maintenance  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The Course Unit Maintenance module centres on the **Course Unit** entity (physical file: SGMCCU). A course unit belongs to a **Course** (SGMCCT) and may point to a **Next Course Unit** within the same catalogue. Each unit optionally carries an **Additional Info** record (SGMCCA) holding age range and lesson count. Fee records (SGMCUF) and class master records (SGMCLSL3) are referenced by the delete guards but are not modified by this module.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    COURSE ||--o{ COURSE_UNIT : "has"
    COURSE_UNIT ||--o| COURSE_UNIT_ADDITIONAL_INFO : "extends"
    COURSE_UNIT ||--o| COURSE_UNIT : "next progression"
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fees"
    COURSE_UNIT ||--o{ CLASS_MASTER : "has classes"
    COURSE_UNIT ||--|| CLASS_TYPE_REF : "type"
    COURSE_UNIT ||--|| CERTIFICATE_TYPE_REF : "cert type"
    SCHOOL_USER ||--o{ COURSE_UNIT : "created by"
    SYSTEM_OPTIONS ||--|| COURSE_UNIT : "lesson bounds"
```

---

## 3. Entity Descriptions

### CourseUnit (physical: SGMCCU)

| Business Attribute | Description |
|---|---|
| Unit Number | Auto-assigned sequential number |
| Short Name | 8-character unique code |
| Description | Full descriptive name |
| Course Number | Parent course reference |
| Level Number | Level within the course (0 to course max) |
| Class Type | Type code from class type reference table |
| Certificate Type | Certificate type code |
| Maximum Class Size | Upper bound on enrolment (0 = unlimited) |
| Minimum Class Size | Lower bound on enrolment (must be > 0) |
| Next Course Unit | Optional pointer to next progression unit |
| Created By / Date / Time | Audit fields |
| Updated By / Date / Time | Audit fields |

### CourseUnitAdditionalInfo (physical: SGMCCA)

| Business Attribute | Description |
|---|---|
| Unit Number | Foreign key to Course Unit |
| Number of Lessons per Month | Required; bounded by system options |
| Age From | Minimum student age (optional; paired with Age To) |
| Age To | Maximum student age (optional; paired with Age From) |

### Course (physical: SGMCCT)

| Business Attribute | Description |
|---|---|
| Course Number | Primary key |
| Course Short Name | Navigation key |
| Description | Course description |
| Maximum Level | Ceiling for course unit level numbers |
| Fee Term Code | Default fee term for the course |

### ClassTypeReference (partition: SGUTYP in TBLFILE)

| Business Attribute | Description |
|---|---|
| Type Code | 1-character code (e.g. N = Normal, D = On-Demand) |
| Description | Type description |

### CertificateTypeReference (partition: SGUCTY in TBLFILE)

| Business Attribute | Description |
|---|---|
| Certificate Code | 1-character code |
| Description | Certificate type description |

### SchoolUser (physical: SCHUSR)

| Business Attribute | Description |
|---|---|
| User ID | IBM i user profile |
| User Name | Display name used in audit fields |
| Access Level | Minimum level required |

### SystemOptions (physical: OPTIONS)

| Business Attribute | Description |
|---|---|
| Option Key 8430 | Maximum number of lessons per month |
| Option Key 8433 | Minimum number of lessons per month |

---

## 4. Relationships

| Relationship | Type | Business Description |
|---|---|---|
| Course to Course Unit | One-to-many | A course has one or more course units across levels |
| Course Unit to Additional Info | One-to-zero-or-one | Optional age and lesson data hangs off a unit |
| Course Unit to Course Unit (next) | Self-referential optional | Defines a recommended progression path |
| Course Unit to Course Unit Fee | One-to-many | Fees are defined per unit per school/term combination |
| Course Unit to Class Master | One-to-many | Classes are instantiated from a course unit |
| Course Unit to Class Type | Many-to-one | Each unit has one class type |
| Course Unit to Certificate Type | Many-to-one | Each unit references one certificate type |

---

## 5. Database Design Findings

1. **Implicit PK on SGMCCU:** The course unit number (SGUNUM) is auto-assigned in application code using SETGT *HIVAL / READP. There is no database-level UNIQUE key or sequence object. Concurrent inserts risk duplicate assignment if two sessions run simultaneously.

2. **Self-referential next-unit pointer:** SGUNCU stores the numeric ID of the next course unit. The source validates against SGMCCV (conversion view) but only checks one level of forward referencing; deep circular chains are not fully guarded.

3. **Cascade delete is application-managed:** Deletion of a course unit also deletes SGMCCA (additional info). This cascade is not enforced by a referential constraint in the database; a job crash between the two deletions leaves an orphan SGMCCA record.

4. **Active-class check is periodically disabled:** Source comments record six separate amendments between 2015 and 2023 that temporarily removed and restored the active-class-exists check before deletion. This creates a risk window during maintenance periods when records can be deleted with active classes.

5. **Age range validation removed:** Decimal validation for age-from and age-to (restricting values to 0.25, 0.5, 0.75 increments) was added in 2019 and permanently removed in June 2025 (TAYLH). Current code accepts any decimal value.

6. **OPTIONS dependency:** Lesson-per-month bounds are read from the OPTIONS file at startup. If option keys 8430 or 8433 are missing, the validation defaults to no bound (zero).

---

## 6. Mermaid Source (for diagram rendering)

```mermaid
erDiagram
    COURSE ||--o{ COURSE_UNIT : "has units"
    COURSE_UNIT ||--o| COURSE_UNIT_ADDITIONAL_INFO : "extended by"
    COURSE_UNIT ||--o| COURSE_UNIT : "next progression"
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "priced by"
    COURSE_UNIT ||--o{ CLASS_MASTER : "scheduled as"

    COURSE {
        int CourseNumber PK
        string CourseShortName
        string Description
        int MaxLevel
    }
    COURSE_UNIT {
        int UnitNumber PK
        string ShortName
        string Description
        int CourseNumber FK
        int LevelNumber
        string ClassType
        string CertificateType
        int MaxClassSize
        int MinClassSize
        int NextCourseUnit FK
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        int UnitNumber PK_FK
        decimal AgeFrom
        decimal AgeTo
        int LessonsPerMonth
    }
```

---

## 7. Impact Analysis

| Change Scenario | Impact |
|---|---|
| Rename a course unit short name | All screens using SGMCCUL1 (by short name) must be re-searched; no FK cascade exists |
| Delete a course | All linked course units would become orphans (no FK constraint) |
| Change lesson bounds in OPTIONS | Validation limits change immediately on next session startup |
| Concurrent adds | Risk of duplicate unit number assignment; no sequence object protection |
