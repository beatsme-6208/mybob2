# CI Download By Sch/Base/Course
## Entity Relationship Diagram (Business View)
> **Module:** CI Download By Sch/Base/Course (SPM202CL / SPM202) -- S520
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, WRKSCH, WORKFILE, SGPOST1, TBLSTR, SGMBSE, SGMCCU, SGMCCT, MENUPRF, MENUCTL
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
| School Audit Log | SCHAUD | location + item + txn date | Source of course-income transactions (read via OPNQRYF in batch) |
| School Course Income Workfile | WRKSCH | location+base+reference+item | Per-job member cleared and rebuilt by SPM857 (not staged) |
| School List | TBLSTR | school # | School name for the CSV rows |
| Course Base | SGMBSE | base + sub-base + category + sub-category | Base description for the CSV rows (base level) |
| Course Unit | SGMCCU | item # | Item to course number for course transactions |
| Course Category | SGMCCT | course # | Course name and description for the CSV rows |
| CSV Output File | WORKFILE | (row, fixed 512) | Per-job member written by SPM203; source of the CSV attachment |
| Message Post File | SGPOST1 | (post row) | Per-job member source of the message file |
| User Preference | MENUPRF | user | Chained at start; email gate (SGM670) context |
| Menu Control | MENUCTL | -- | Read at start |

## 2. ERD Diagrams

### Figure 4 -- CI Download By Sch/Base/Course entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o{ SCHOOL_INCOME_WORKFILE : "summarized into"
    SCHOOL_INCOME_WORKFILE }o--|| SCHOOL : "row per school"
    SCHOOL_LIST ||--|| SCHOOL : "name"
    SCHOOL_INCOME_WORKFILE }o--|| COURSE_BASE : "base description"
    SCHOOL_INCOME_WORKFILE }o--|| COURSE_UNIT : "for item"
    COURSE_UNIT }o--|| COURSE_CATEGORY : "course number"
    COURSE_CATEGORY ||--o| CSV_OUTPUT_FILE : "course name and description"
    SCHOOL_INCOME_WORKFILE ||--o{ CSV_OUTPUT_FILE : "rows written by SPM203"
    CSV_OUTPUT_FILE ||--|| DOWNLOAD_ATTACHMENT : "copied to streamfile"
    MESSAGE_POST_FILE ||--|| DOWNLOAD_MESSAGE : "copied to streamfile"
    USER_PREFERENCE ||--o| CSV_OUTPUT_FILE : "email gate for run"
    SCHOOL {
        string SchoolNumber
        string SchoolName
    }
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
        string Amount
        string Quantity
    }
    SCHOOL_INCOME_WORKFILE {
        string Location
        string Base
        string Reference
        string Item
        string TransactionType
    }
    COURSE_BASE {
        string BaseNumber
        string BaseDescription
    }
    COURSE_UNIT {
        string ItemNumber
        string CourseNumber
    }
    COURSE_CATEGORY {
        string CourseNumber
        string CourseName
        string CourseDescription
    }
    CSV_OUTPUT_FILE {
        string HeaderRow1
        string HeaderRow2
        string DetailRow
    }
    MESSAGE_POST_FILE {
        string MessageRow
    }
    DOWNLOAD_ATTACHMENT {
        string StreamfileName
        string TargetOption
    }
    DOWNLOAD_MESSAGE {
        string StreamfileName
        string TargetOption
    }
    USER_PREFERENCE {
        string User
        string NumericIdentity
    }
```

## 3. Entity Definitions

### 3.1 School Audit Log (SCHAUD)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC | numeric | School/location of the transaction |
| STITEM | numeric | Course item |
| STXTYP | numeric | Transaction type (misc-income 04/24/44 shown as MISC) |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date (month-year window applied in the query) |
| STRRET / STRQTY | numeric | Amount and quantity (multiplied and summed per course row) |

### 3.2 School Course Income Workfile (WRKSCH)

Per-job member (cleared and rebuilt by SPM857, not staged); re-keyed on (location, base,
reference, item). Build rules "Unable to determine from source code.".

### 3.3 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | numeric | Base number (chained with sub-base/category/sub-category = 0) |
| SGBBSD | char | Base description (40 chars) shown in the CSV |

### 3.4 Course Unit (SGMCCU) / Course Category (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM (SGMCCU) | numeric | Course number resolved from the item |
| SGCSNM (SGMCCT) | char | Course name (8 chars) |
| SGCDSC (SGMCCT) | char | Course description (40 chars) |

### 3.5 CSV Output File (WORKFILE)

Fixed 512-byte per-job output member. Two header rows (title row with From/To dates;
column row with School, School Name, Base, Base Description, Course, Course Description,
Course Total) followed by one row per school/base/course group, comma-separated and
double-quoted.

### 3.6 Message Post File (SGPOST1)

Per-job member source of the message file (CRLF, fixed format).

## 4. Relationship Descriptions

- **School Audit Log** records in the From-To month-year window (centre = 1) are
  summarized into the per-job **School Course Income Workfile** by SPM857 (not staged).
- Each workfile record is recorded at a **School** (name from the **School List**) and
  carries a **Course Base** (base-level description).
- For course transactions, the item is a **Course Unit** resolving to a **Course
  Category** (course name and description); for misc-income transactions the course is
  shown as "MISC".
- SPM203 writes one row per school/base/course group into the **CSV Output File**,
  accumulating the course total.
- **CSV Output File** and **Message Post File** are copied to streamfiles (attachment and
  message) and delivered by SMLFTPC1 to the MENU55 0214/0200 targets.
- **User Preference** supplies the user context; the email gate (SGM670) is active.

## 5. Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job; the 8-digit DDMMYYYY input
  dates are reduced to 6-digit month-year values for the selection condition.
- WRKSCH / WORKFILE / SGPOST1 (and a WRKDLC member not used by the writer) are per-job
  members created (ADDMBR) and deleted (ZAPMBR) around the run; DLTOVR *ALL releases
  overrides at the end.
- The CSV row width is fixed at 512 bytes with a single detail row template (ADDRC2).
- The module reuses SPM857 (the SPM854 workfile builder) for the WRKSCH build.

## 6. Known Gaps and Migration Notes

- SPM857 (workfile builder) is not staged; the CSV's school/base/course population is
  "Unable to determine from source code.".
- The WRKDLC member is created by the driver but not opened by SPM203; its role is
  "Unable to determine from source code.".
- Physical definitions of SCHAUD / WRKSCH / WORKFILE / SGPOST1 / TBLSTR / SGMBSE /
  SGMCCU / SGMCCT are not staged; field meanings inferred from usage.
- The download targets (MENU55 0200/0214) are configuration values, not physical files.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S520) |
