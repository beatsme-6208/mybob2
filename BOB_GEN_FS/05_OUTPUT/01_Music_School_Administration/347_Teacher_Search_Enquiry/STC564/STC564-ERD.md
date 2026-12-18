# Teacher Search Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Search Enquiry (STC564CL / STC564)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** STCMST, GLCNTL, TBLSTR, SGMBSE, TBLFLD, MENUCTL, SCHUALL (SCHUALL1), STCTSC (STCTSCL2)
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
| Teacher Master | STCMST | Teacher Number | Searched and listed entity |
| Global Control | GLCNTL | (single control record) | Default company base |
| School Store | TBLSTR | Store Number | School base validation and short name |
| Course Base | SGMBSE | Base Number | Course base validation and short name |
| Business Table | TBLFLD | Partition Name, Value | Status default and validation |
| Menu Control | MENUCTL | Control Number | Start-up screen control values |
| User School Authorisation | SCHUALL | User Number, Default-School flag, Store Number | Default school for the authority restriction (active) |
| Teacher Deployment Record | STCTSC | School, Course, Teacher, Effective Date | Teaching schools for the authority restriction (active) |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER }o--|| SCHOOL_STORE : "based at"
    TEACHER_MASTER }o--|| COURSE_BASE : "assigned to course base"
    TEACHER_MASTER }o--|| COMPANY : "belongs to company"
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "records teaching of"
    TEACHER_DEPLOYMENT_RECORD }o--|| SCHOOL_STORE : "taught at"
    USER_SCHOOL_AUTHORISATION }o--|| SCHOOL_STORE : "default school is"
    USER_SCHOOL_AUTHORISATION ||--o{ TEACHER_MASTER : "restricts visibility of"
    BUSINESS_TABLE ||--o{ TEACHER_MASTER : "filters status of"
    MENU_CONTROL ||--|| TEACHER_MASTER : "initialises enquiry for"
    GLOBAL_CONTROL ||--|| COMPANY : "holds company of"

    TEACHER_MASTER {
        string TeacherNumber PK
        string Surname
        string MiddleName
        string OtherName
        string CompanyBase
        string SchoolBase
        string CourseBase
        date QuitDate
    }
    COMPANY {
        string CompanyNumber PK
    }
    SCHOOL_STORE {
        string StoreNumber PK
        string StoreShortName
    }
    COURSE_BASE {
        string BaseNumber PK
        string BaseShortName
    }
    TEACHER_DEPLOYMENT_RECORD {
        string SchoolNumber PK
        string CourseNumber PK
        string TeacherNumber PK
        date EffectiveDate PK
        date EndDate
    }
    USER_SCHOOL_AUTHORISATION {
        string UserNumber PK
        char DefaultSchoolFlag PK
        string StoreNumber PK
    }
    BUSINESS_TABLE {
        string PartitionName PK
        string Value PK
        string Description
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
    GLOBAL_CONTROL {
        string CompanyNumber
    }
```

## 3. Entity Definitions

### 3.1 Teacher Master (STCMST)

The teacher master is the searched entity. Four key views are used by the module: by
name (surname, middle, other), by company/school/course base, by course base, and by
teacher number.

| Field | Type | Business meaning |
|---|---|---|
| Teacher Number | Numeric | Unique teacher identifier (base key) |
| First Name / Last Name / Other Name | Character | Name parts; concatenated for the list display |
| Company Base | Numeric | The company base the teacher is recorded under |
| School Base | Numeric | The school the teacher is based at |
| Course Base | Numeric | The course base the teacher is assigned to |
| Quit Date | Date (0 = not quit) | Date the teacher left; drives Active/Inactive status |

### 3.2 Global Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| Company Number | Numeric | The company for this system installation; defaults the company base field |

### 3.3 School Store (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| Store Number | Numeric | Unique school/store identifier (key) |
| Store Short Name | Character | Abbreviation shown on the list |

### 3.4 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| Base Number | Numeric | Unique course base identifier (key) |
| Sub-base / Category / Sub-category | Numeric | Further subdivision of the base (used in key views) |
| Base Short Name | Character | Abbreviation shown on the list |

### 3.5 Business Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| Partition Name | Character | Setting group, e.g. SZSTSF for record status (key) |
| Value | Character | The setting value within the partition (key) |
| Description | Character | Description of the value |
| Default flag | Character | Whether this value is the default for the partition |

### 3.6 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Number | Numeric | Control record selector (key; record 1 read at start-up) |
| Control values | Character | Screen control values used by the enquiry |

### 3.7 User School Authorisation (SCHUALL, logical SCHUALL1)

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric | The user the authorisation belongs to (key part) |
| Default School Flag | Character | Flag marking the user's default school entry (key part) |
| Store Number | Numeric | The school the user is authorised for / defaulted to (key part) |

Used only by the authority restriction (the lookup of the user's default school); the
lookup is executable in the current source.

### 3.8 Teacher Deployment Record (STCTSC, logical STCTSCL2)

| Field | Type | Business meaning |
|---|---|---|
| School Number | Numeric | School where the teacher teaches (key) |
| Course Number | Numeric | Course taught (key) |
| Teacher Number | Numeric | Teacher (key) |
| Effective Date / End Date | Date | Period of the deployment (key / period end) |

Used only by the authority restriction (the list of schools a searched teacher teaches
at); the check is executable in the current source.

## 4. Relationship Descriptions

1. **Teacher Master -- School Store (many-to-one).** Each teacher has one school base;
   the store file validates it and supplies the short name shown on the list.
2. **Teacher Master -- Course Base (many-to-one).** Each teacher has one course base;
   the course base file validates it and supplies the short name.
3. **Teacher Master -- Company (many-to-one).** Each teacher is recorded under one
   company base; the company defaults from the global control.
4. **Teacher Deployment Record -- Teacher Master (many-to-one).** Each deployment record
   names one teacher; used (in executable code) to list the schools a teacher
   teaches at for the authority check.
5. **User School Authorisation -- Teacher Master (restriction, active).** A user's
   default school (store 150 exempt) restricts which teachers are visible,
   based on the schools the teachers teach at. Implemented in executable code in the
   current source.
6. **Business Table -- Teacher Master (status filter).** The SZSTSF partition supplies
   the default and valid status values; status itself is computed from the quit date.
7. **Menu Control -- enquiry (initialisation).** Record 1 is read at start-up for screen
   control.

## 5. Key Design Notes

- Active/Inactive is not stored; it is computed from the quit date versus the current
  day (zero quit date = Active).
- The teacher master is searched through four key views (name; company/school/course
  base; course base; teacher number); the physical file has a single base key by teacher
  number.
- This module is read-only: no file opened by it is written to.
- The company, school and course base on the teacher master form a hierarchical location
  (company > school > course base) that the search validation enforces as a combination.

## 6. Known Gaps and Migration Notes

- The logical file definitions (STCMSTL5/L6/L7, TBLFLDL1, STCTSCL2) were not staged as
  DDS; key compositions are inferred from the RPG key lists. SCHUALL1 is staged (school
  number, default-school flag, store number).
- The authority-restriction entities (SCHUALL, STCTSC/STCTSCL2) are referenced by
  executable code in the current source (the default-school lookup and the per-teacher
  SGM527 check are active).
- GLCNTL holds a single control record; fields beyond the company number are Unable to
  determine from source code.

## Diagram File Index

| Figure | File name | Status | Mermaid source |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entity names in the ERD |
