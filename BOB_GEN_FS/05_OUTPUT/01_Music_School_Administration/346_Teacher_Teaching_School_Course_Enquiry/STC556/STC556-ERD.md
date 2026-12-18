# Teacher Teaching School/Course Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Teaching School/Course Enquiry (STC556CL / STC556)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** STCTSC, STCMST, TBLSTR, SGMCCT, TBLFLD, MENUCTL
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
| Teacher Deployment Record | STCTSC | School, Course, Teacher, Effective Date | Searched and listed entity |
| Teacher Master | STCMST | Teacher Number | Teacher validation and name derivation |
| School Store | TBLSTR | Store Number | School validation and short name |
| Course Master | SGMCCT | Course Number | Course translation and name |
| Business Table | TBLFLD | Partition Name, Value | Default status and status validation |
| Menu Control | MENUCTL | Control Number | Start-up screen control values |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "taught by"
    TEACHER_DEPLOYMENT_RECORD }o--|| SCHOOL_STORE : "held at"
    TEACHER_DEPLOYMENT_RECORD }o--|| COURSE_MASTER : "for course"
    BUSINESS_TABLE ||--o{ TEACHER_DEPLOYMENT_RECORD : "filters status of"
    MENU_CONTROL ||--|| TEACHER_DEPLOYMENT_RECORD : "initialises enquiry for"

    TEACHER_DEPLOYMENT_RECORD {
        string SchoolNumber PK
        string CourseNumber PK
        string TeacherNumber PK
        date EffectiveDate PK
        date EndDate
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
    }
    SCHOOL_STORE {
        string StoreNumber PK
        string StoreShortName
    }
    COURSE_MASTER {
        string CourseNumber PK
        string CourseShortName
        string CourseName
    }
    BUSINESS_TABLE {
        string PartitionName PK
        string Value PK
        string Description
        char IsDefault
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
```

## 3. Entity Definitions

### 3.1 Teacher Deployment Record (STCTSC)

The record that links a teacher to a course at a school for a period of time. The module
searches this entity and lists its rows.

| Field | Type | Business meaning |
|---|---|---|
| School Number | Numeric | The school/store where the teaching takes place (key) |
| Course Number | Numeric | The course taught (key) |
| Teacher Number | Numeric | The teacher who teaches (key) |
| Effective Date | Date (YMD) | The date the deployment became effective (key) |
| End Date | Date (YMD, 0 = open) | The date the deployment ended; zero means still in force |

Two search key views exist: the base key (Teacher, Course) used by layout 2, and a
re-keyed logical view (School, Course, Teacher) used by layout 1.

### 3.2 Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher Number | Numeric | Unique teacher identifier (key) |
| First Name / Last Name / Other Name | Character | Teacher name parts; combined by the name-formatting utility for display |

### 3.3 School Store (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| Store Number | Numeric | Unique school/store identifier (key) |
| Store Short Name | Character | Abbreviation shown on the list |

### 3.4 Course Master (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| Course Number | Numeric | Unique course identifier (key) |
| Course Short Name | Character | Short name used in searches and on the list |
| Course Name | Character | Full course description (displayed by other modules) |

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

## 4. Relationship Descriptions

1. **Teacher Deployment Record -- Teacher Master (many-to-one).** Each deployment record
   names exactly one teacher. The module chains the teacher master to fetch the teacher's
   name for the list; layout-2 searches validate the teacher number against it.
2. **Teacher Deployment Record -- School Store (many-to-one).** Each deployment record is
   held at one school/store. The store file provides the short name shown on the list and
   validates the layout-1 school field.
3. **Teacher Deployment Record -- Course Master (many-to-one).** Each deployment record is
   for one course. The course master translates a caller-supplied course number into a
   short name and supplies the course name on the list.
4. **Business Table -- Teacher Deployment Record (status filter).** The business table
   partition SZSTSF supplies the default record status and the set of valid status values;
   it does not modify the deployment records themselves.
5. **Menu Control -- enquiry (initialisation).** A single control record is read at
   start-up for screen control; it holds no per-record data.

## 5. Key Design Notes

- The deployment record is an interval record: the combination of effective date and
  end date (zero = open) defines the period a teacher teaches a course at a school. The
  Active/Inactive filter is computed from the end date versus the current day; no status
  column is stored on the record.
- The same physical record is searched through two key views (a logical re-key by
  School/Course/Teacher for layout 1, and the base key by Teacher/Course for layout 2).
- This module is read-only: no file opened by it is written to.

## 6. Known Gaps and Migration Notes

- The logical file definitions (STCTSCL1, STCTSC1, SGMCCTL1, TBLFLDL1) were not staged as
  DDS; their key compositions are inferred from the RPG key-list usage.
- MENUCTL record 1 content is read but its field meanings beyond screen control are
  Unable to determine from source code.
- SST508 (name formatting) reads the teacher master; its exact name-ordering rules are not
  visible from the staged placeholder.

## Diagram File Index

| Figure | File name | Status | Mermaid source |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entity names in the ERD |
