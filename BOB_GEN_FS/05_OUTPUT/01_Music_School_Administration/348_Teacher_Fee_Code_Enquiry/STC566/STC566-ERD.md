# Teacher Fee Code Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Fee Code Enquiry (STC566CL / STC566)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** STCTFE, STCMST, SGMCCT, STCCOM, SCHUSR, TBLFLD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Fee Code | STCTFE | Teacher, Course, Fee Type, Effective Date | Searched and listed entity |
| Teacher Master | STCMST | Teacher Number | Teacher validation and name |
| Course Master | SGMCCT | Course Number | Course name and description |
| Commission Table | STCCOM | Commission Code | Rate, special allowance, surcharge |
| School User | SCHUSR | User Number | Created/updated user names |
| Business Table | TBLFLD | Partition Name, Value | Status values, fee type descriptions |
| Menu Control | MENUCTL | Control Number | Start-up screen control values |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_FEE_CODE }o--|| TEACHER_MASTER : "applies to teacher"
    TEACHER_FEE_CODE }o--|| COURSE_MASTER : "for course"
    TEACHER_FEE_CODE }o--o| COMMISSION_TABLE : "carries commission"
    TEACHER_FEE_CODE }o--o| SCHOOL_USER : "created by"
    TEACHER_FEE_CODE }o--o| SCHOOL_USER : "updated by"
    BUSINESS_TABLE ||--o{ TEACHER_FEE_CODE : "describes fee type of"
    MENU_CONTROL ||--|| TEACHER_FEE_CODE : "initialises enquiry for"

    TEACHER_FEE_CODE {
        string TeacherNumber PK
        string CourseNumber PK
        string FeeType PK
        date EffectiveDate PK
        date EndDate
        string CommissionCode
        string CreatedBy
        date CreatedDate
        string UpdatedBy
        date UpdatedDate
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
    }
    COURSE_MASTER {
        string CourseNumber PK
        string CourseShortName
        string CourseDescription
    }
    COMMISSION_TABLE {
        string CommissionCode PK
        decimal CommissionRate
        decimal SpecialAllowance
        decimal Surcharge
    }
    SCHOOL_USER {
        string UserNumber PK
        string UserName
    }
    BUSINESS_TABLE {
        string PartitionName PK
        string Value PK
        string Description
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
```

## 3. Entity Definitions

### 3.1 Teacher Fee Code (STCTFE)

The fee code arrangement that links a teacher, a course and a fee type for a period of
time, carrying the commission code and audit (created/updated) information. The module
searches this entity by teacher number and lists its rows.

| Field | Type | Business meaning |
|---|---|---|
| Teacher Number | Numeric | The teacher the fee code applies to (key) |
| Course Number | Numeric | The course the fee code applies to (key) |
| Fee Type | Character | The fee type code (key; described by the fee type business table) |
| Effective Date | Date (YMD) | Date the fee code became effective (key) |
| End Date | Date (YMD, 0 = open) | Date the fee code ended; zero means still in force |
| Commission Code | Character | The commission arrangement the fee code carries |
| Created By / Created Date | Numeric / Date | Audit: who and when the record was created |
| Updated By / Updated Date | Numeric / Date | Audit: who and when the record was last updated |

### 3.2 Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher Number | Numeric | Unique teacher identifier (key) |
| First Name / Last Name / Other Name | Character | Name parts; combined by the name-formatting utility for display |

### 3.3 Course Master (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| Course Number | Numeric | Unique course identifier (key) |
| Course Short Name | Character | Short name shown on the list |
| Course Description | Character | Full description shown on the detail panel |

### 3.4 Commission Table (STCCOM)

| Field | Type | Business meaning |
|---|---|---|
| Commission Code | Character | Unique commission arrangement identifier (key) |
| Commission Rate | Numeric | The rate applied for the arrangement |
| Special Allowance | Numeric | Additional allowance of the arrangement |
| Surcharge | Numeric | Surcharge of the arrangement |

Not found in staging; fields inferred from the RPG usage (chain by commission code,
three numeric figures copied to the list).

### 3.5 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric | Unique user identifier (key) |
| User Name | Character | Display name of the user |

### 3.6 Business Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| Partition Name | Character | Setting group, e.g. SZSTSF (status) and SGUTYP (fee types) (key) |
| Value | Character | The setting value within the partition (key) |
| Description | Character | Description of the value (shown as the fee type description) |
| Default flag | Character | Whether this value is the default for the partition |

### 3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Number | Numeric | Control record selector (key; record 1 read at start-up) |
| Control values | Character | Screen control values used by the enquiry |

## 4. Relationship Descriptions

1. **Teacher Fee Code -- Teacher Master (many-to-one).** Each fee code applies to one
   teacher; the teacher master validates the teacher number and supplies the name shown
   on the search screen.
2. **Teacher Fee Code -- Course Master (many-to-one).** Each fee code is for one course;
   the course master supplies the short name on the list and the description on the
   detail panel.
3. **Teacher Fee Code -- Commission Table (many-to-one, optional).** Each fee code
   carries a commission code; when the code resolves, the rate, special allowance and
   surcharge are shown on the list; otherwise zeros are shown.
4. **Teacher Fee Code -- School User (audit, optional).** The created-by and updated-by
   user numbers resolve to user names on the detail panel; unresolved numbers show blank
   names.
5. **Business Table -- Teacher Fee Code (descriptions).** The SGUTYP partition describes
   the fee type values shown on the detail panel; the SZSTSF partition supplies the
   default and valid record status values.
6. **Menu Control -- enquiry (initialisation).** Record 1 is read at start-up for screen
   control.

## 5. Key Design Notes

- The fee code is an interval record: effective date plus end date (zero = open) define
  the period; Active/Inactive is computed from these dates versus the current day, with
  the explicit exclusion of future effective dates from the Active list (2005 change).
- The search is scoped to one teacher (SETLL by teacher number); the remaining key parts
  (course, fee type, effective date) are used to re-chain the selected row for the
  detail panel.
- This module is read-only: no file opened by it is written to.

## 6. Known Gaps and Migration Notes

- The commission table file (STCCOM) is not found in staging; its key and field layout
  are inferred from the RPG usage.
- The logical file definition (TBLFLDL1) was not staged as DDS; key composition is
  inferred from the RPG key lists.
- The caller program (STC565) and the commission search (STC506) are not found in
  staging; their interfaces are documented from this module's source only.

## Diagram File Index

| Figure | File name | Status | Mermaid source |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entity names in the ERD |
