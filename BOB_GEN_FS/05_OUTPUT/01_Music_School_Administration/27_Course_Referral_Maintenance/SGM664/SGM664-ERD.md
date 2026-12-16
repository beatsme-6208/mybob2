# Course Referral Maintenance
## Entity Relationship Document

**Primary Program:** SGM664  
**Generated:** December 2026 (Session 27)  

---

## 1. Overview

The core entity is **Course Referral** (physical: SGMCRF), which records a formal referral arrangement between a **Course** (SGMCCT) and a **School** (TBLSTR), with an effective date.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    COURSE ||--o{ COURSE_REFERRAL : "referred to"
    SCHOOL ||--o{ COURSE_REFERRAL : "receives"

    COURSE {
        int CourseNumber PK
        string CourseCode
        string Description
    }
    COURSE_REFERRAL {
        int CourseNumber PK_FK
        int SchoolNumber PK_FK
        int EffectiveDate PK
    }
    SCHOOL {
        int SchoolNumber PK
        string SchoolName
    }
```

---

## 3. Entity Descriptions

### CourseReferral (physical: SGMCRF)

| Business Attribute | Description |
|---|---|
| Course Number | FK to Course |
| School Number | FK to School |
| Effective Date | YYYYMMDD stored as 8Y0 |

---

## 4. Database Design Findings

1. **Three-part composite PK:** Course number + school number + effective date. All three must be known to retrieve or validate a specific referral.

2. **SGM664 is a navigation shell only:** The actual read and write of SGMCRF records is performed by SGM665. SGM664 validates inputs and calls SGM665 with the key values. This two-program pattern means changes to the data model of SGMCRF must be coordinated across both programs.

3. **Authentication uses SWS556 key:** The access control check uses the SWS556 program entry rather than SGM664. This means users authorised for SWS556 can access this module, and changes to SWS556 access implicitly affect SGM664 access.

4. **TBL009 source not found:** The school search popup (TBL009) called from Cmd02 was not found in BIBASSRC. This may be a cross-system component.

5. **No delete visible in SGM664 source:** The SGM664 source does not show a delete command key on SCRN1. Deletion of referral records may be possible through SGM665 or not at all from this module.
