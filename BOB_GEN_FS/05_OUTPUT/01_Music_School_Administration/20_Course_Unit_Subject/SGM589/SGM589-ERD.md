# Course Unit Subject Details Maintenance
## Entity Relationship Document (ERD)

**Module:** Course Unit Subject Details Maintenance
**Primary Program:** SGM589CL / SGM589
**CSV S No:** 20
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

The central entity is the Course Unit Subject record (physical file: SGMCUS). Each record associates a course unit (from SGMCCU) with a subject (from SGMSUB) and assigns a subject type validated against the reference table (partition SZTYPC in TBLFILE). The module supports a copy mode that replicates associations from an original unit to a new one.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitSubjectAssociation {
        int CourseUnitNumber PK
        int SubjectNumber PK
        string SubjectType FK
    }

    CourseUnitMaster {
        int CourseUnitNumber PK
        string ShortName
        string Description
    }

    SubjectMaster {
        int SubjectNumber PK
        string ShortName
        string Description
    }

    SubjectTypeReference {
        string PartitionName PK
        string Code PK
        string Description
    }

    CourseUnitSubjectAssociation }o--|| CourseUnitMaster : courseUnit
    CourseUnitSubjectAssociation }o--|| SubjectMaster : subject
    CourseUnitSubjectAssociation }o--|| SubjectTypeReference : subjectType
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Course Unit Subject Association with Course Unit Master, Subject Master, and Subject Type Reference.*

---

## 3. Entity Descriptions

### 3.1 Course Unit Subject Association (physical file: SGMCUS)

**Business Purpose:** Links each course unit to its assigned subjects, with a type classification for each link.

| Business Name | Type | Notes |
|---|---|---|
| Course Unit Number | 6-digit number | Part of composite primary key |
| Subject Number | 6-digit number | Part of composite primary key |
| Subject Type | 1 character | Validated against reference table (SZTYPC) |

**Key:** Course Unit Number + Subject Number (composite)

---

### 3.2 Course Unit Master (physical file: SGMCCU, logical: SGMCCUL1)

**Business Purpose:** Provides the short name and description for each course unit. The logical file (SGMCCUL1) is keyed by short name and is used to resolve the unit number from the entered short name.

---

### 3.3 Subject Master (physical file: SGMSUB, logical: SGMSUBL1)

**Business Purpose:** Provides the short name and description for each subject. The logical file (SGMSUBL1) is keyed by short name and is used to resolve the subject number from the entered short name.

---

### 3.4 Subject Type Reference (physical file: TBLFILE, partition SZTYPC)

**Business Purpose:** Provides valid codes and descriptions for the subject type field (e.g., Theory, Practical, Combined).

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| CourseUnitSubjectAssociation to CourseUnitMaster | Many-to-one | Each association belongs to one course unit |
| CourseUnitSubjectAssociation to SubjectMaster | Many-to-one | Each association references one subject |
| CourseUnitSubjectAssociation to SubjectTypeReference | Many-to-one | The subject type is validated against the reference table |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The SGMCUS composite key (unit + subject) uniquely identifies each association. No UNIQUE keyword is explicit in the staged source; a duplicate key write would fail at the database level. |
| F-002 | Only the subject type (SGSTYP) is mutable after creation. The unit number and subject number form the composite key and cannot be changed (they would need to be deleted and re-created). |
| F-003 | The copy mode (indicator 52) replicates records using READE SGMCUS on the original unit. If the copy encounters an already-existing record for the new unit (from a prior partial copy), the WRITE would fail with a duplicate key error. There is no check-before-write in the copy path. |
| F-004 | The module does not store audit fields (created/updated date, time, user). Unlike SGMCCV (Course Unit Conversion), SGMCUS has no audit trail for subject association changes. |
| F-005 | SGM593 is called with a 'M' mode parameter (added in 2013). This flag distinguishes between maintenance and enquiry modes within SGM593. If SGM593 was updated for this parameter after the initial call sites were written, older callers without the parameter may behave differently. |
