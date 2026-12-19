# Student Cnt By Age Grp/Lvl/Cls Typ
## Entity Relationship Diagram (Business View)

> **Module:** Student Cnt By Age Grp/Lvl/Cls Typ (SST761; batch companion chain SST761CL / SST762JQ / SST762)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** TBLSTR, SGMCCTL1, WRKDLC, WRKDPT, MENUCTL (panel); SENENR, TBLFLD (batch report); printer SST762RP
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

The panel program (SST761) reads the school master and the course master to validate the
selection and to build the working school and working course lists. The batch report
program (SST762) reads the student enrolment detail, the enrolment status table and the
two working lists, and writes the spooled report.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | Store/school number (inferred) | School existence check; source of the all-schools loop |
| Course Master | SGMCCTL1 | SCSRC | Course code (inferred) | Course existence check; source of the all-courses loop |
| Student Enrolment | SENENR | SCSRC | Report YM + enrolment id + school/base/course (inferred) | Source rows counted by the report |
| Enrolment Status Table | TBLFLD | SCSRC | Table name + status value (inferred) | Status list driving the one-page-per-status report (table 'SFESTS') |
| Working School List | WRKDLC | SCSRC (working) | School number | Carries the selected/all schools from panel to batch job |
| Working Course List | WRKDPT | SCSRC (working) | Course number | Carries the selected/all courses from panel to batch job |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Run-queue resolution (queue reference 8228) |
| Student Count Report (printer) | SST762RP | -- | -- | Spooled output, page size *N 132 |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata block,
> the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Enrolment, School, Course, and Working Selection Lists

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_MASTER {
        string CourseCode PK
        numeric CourseNumber
    }
    STUDENT_ENROLMENT {
        numeric ReportYearMonth
        numeric EnrolmentId
        numeric SchoolNumber
        string CourseCode
        string AgeGroup
        string ClassType
        string Level
        string EnrolmentStatus
        string InOutMovement
    }
    ENROLMENT_STATUS_TABLE {
        string TableName
        string StatusValue
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_LIST {
        numeric CourseNumber
    }
    STUDENT_COUNT_REPORT {
        string ReportLines
    }
    STUDENT_ENROLMENT }o--|| SCHOOL_MASTER : "enrolled at school"
    STUDENT_ENROLMENT }o--|| COURSE_MASTER : "enrolled in course"
    STUDENT_ENROLMENT }o--|| ENROLMENT_STATUS_TABLE : "carries a status value"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_LIST }o--|| COURSE_MASTER : "selected course"
    STUDENT_ENROLMENT ||--o{ STUDENT_COUNT_REPORT : "counted rows drive report"
```

> **Rendering note:** relationships are application-level reads inside SST761 (panel) and
> SST762 (batch); join keys are inferred from RPG chain/read usage because the file
> definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 School Master (TBLSTR)

**Purpose:** Register of schools/stores. Used for the school existence check and for the
all-schools loop when the school field is blank.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | 3-digit school field on the panel; written to the working school list |
| School Name | (inferred) | Character (inferred) | -- | Report header per school section |

### 3.2 Course Master (SGMCCTL1)

**Purpose:** Register of courses. Used for the course-code existence check (chained by
course code WGCSNM) and for the all-courses loop.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | WGCSNM | Character 8 (inferred) | PK (inferred) | Panel course field; chain key for the existence check |
| Course Number | SGCNUM | Numeric (inferred) | -- | Written to the working course list |
| Course Name | (inferred) | Character (inferred) | -- | Report section heading per course |

### 3.3 Student Enrolment (SENENR)

**Purpose:** Student enrolment detail; the rows the report counts.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Report Year-Month | WFEYMN | Numeric 6,0 (inferred) | Key part 1 | Keyed read positioned at the report YM |
| Enrolment Id | WFELID | Character 30 (inferred) | Key part | Unique enrolment record identifier |
| Registration | WFEREG | (inferred) | Key part | Part of the keyed read |
| Destination | WFEDST | (inferred) | Key part | Part of the keyed read |
| Base | WFEBSE | (inferred) | Key part | Part of the keyed read |
| Sub-Base | WFESBS | (inferred) | Key part | Part of the keyed read |
| Category | WFECAT | (inferred) | Key part | Part of the keyed read |
| School | WFESCT | (inferred) | Key part | Matched against the working school list |
| Course | WFECSN | Character 8 (inferred) | Key part | Matched against the working course list |
| Age Group | SFEAGC | Character (inferred) | -- | Blank rows are skipped; C = Children, T = Teenager, other = Adult |
| Class Type | (inferred) | Character (inferred) | -- | I = Individual, G = Group |
| Level | (inferred) | Character/numeric (inferred) | -- | 00-08 kept, 09 and above rolled into 09 |
| Enrolment Status | (inferred) | Character (inferred) | -- | Must equal the current TBLFLD section status; in-movement counted only for NWI/RJN/ACT/COV |
| In/Out Movement | SFESIO | Character 1 (inferred) | -- | 'I' in-movement, 'O' out-movement |

### 3.4 Enrolment Status Table (TBLFLD, table 'SFESTS')

**Purpose:** Table-driven list of enrolment statuses; the report produces one section
per status row.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | (inferred) | Character (inferred) | Key part 1 | Value 'SFESTS' selects this module's status list |
| Status Value | (inferred) | Character (inferred) | Key part 2 | One report section per row (e.g. NWI, RJN, ACT, COV, ...) |

### 3.5 Working Selection Lists (WRKDLC, WRKDPT)

**Purpose:** Per-request working-file members carrying the selection from the panel job
to the batch job.

> **Gap:** file source not staged.

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Working School List | WRKDLC | SST761 writes one row per selected (or all) school; SST762 reads the list in its outer loop |
| Working Course List | WRKDPT | SST761 writes course number SGCNUM per selected (or all) course; SST762 reads the list in its course loop |

### 3.6 System Control (MENUCTL)

**Purpose:** Run-queue resolution for the batch job (queue reference 8228) and screen
control text. Read at program startup.
Source: shared control file, Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Run Queue Reference | (queue reference 8228) | -- | Batch job run queue resolved via MENU16 |

### 3.7 Student Count Report (SST762RP)

**Purpose:** Spooled output of the batch report. Created by SST762JQ with page size
*N 132. The report carries the title "Student Count By Age Group/Level/Class Type", a
"For <month name> <year>" header, per-status sections with per-course bucket counts and
CT/TT/AT level totals, and the footer "**** END OF REPORT ****".
Layout: the staged PRTF source defines the record formats; field-level report content:
Unable to determine from source code beyond the record formats in the .PRTF member.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Student Enrolment | School Master | SENENR -> TBLSTR | Many-to-one, read-only | Confirmed | Enrolment rows carry the school; the panel loops TBLSTR for the all-schools case. |
| R-002 | Student Enrolment | Course Master | SENENR -> SGMCCTL1 | Many-to-one, read-only | Confirmed | Enrolment rows carry the course code; the panel chains SGMCCTL1 by WGCSNM for the existence check. |
| R-003 | Student Enrolment | Enrolment Status Table | SENENR -> TBLFLD | Many-to-one, read-only | Confirmed | Each counted row's status must equal the current TBLFLD 'SFESTS' section status. |
| R-004 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Panel writes selected/all schools; batch job iterates the list as its outer loop. |
| R-005 | Working Course List | Course Master | WRKDPT -> SGMCCTL1 | Many-to-one, control flow | Confirmed | Panel writes SGCNUM per selected/all course; batch job iterates the list as its course loop. |
| R-006 | Student Enrolment | Student Count Report | SENENR -> SST762RP | Many-to-one, aggregation | Confirmed | Counted rows are bucketed and written to the spooled report. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Blank means all | Blank school = all schools (TBLSTR loop); blank course = all courses (SGMCCTL1 loop). |
| Selection via working members | The selection travels as per-request members of WRKDLC/WRKDPT allocated by MBRGET/ADDMBR and released by ZAPMBR. |
| Status-driven report shape | The TBLFLD table 'SFESTS' decides how many report sections exist; adding a status row adds a report page. |
| Movement-aware counting | In-movement rows count only for statuses NWI/RJN/ACT/COV; out-movement rows count for all statuses (the 111011 amendment removed the out-movement status exclusion). |
| Bucket roll-up | Levels 09 and above are rolled into level 09; age groups map C = Children, T = Teenager, other = Adult. |
| Print settings in the job CLP | Page size *N 132 is set by the OVRPRTF inside SST762JQ, not by the report program. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SENENR, SGMCCTL1, TBLSTR, TBLFLD, WRKDLC, WRKDPT layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| Authorisation gate untraceable | The SGM527 call is commented out while the OUTCDA gate is active; OUTCDA is never set in staged source. | Security risk -- the ERR09 school restriction may be dead code |
| No database-level referential integrity | R-001..R-006 are application-enforced. | Data integrity risk |
| Report interior | SST762.RPG reviewed at logic level only. | Report layout fidelity requires live spool comparison |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Enrolment, School, Course, working selection lists (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST761 (module S541) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SST761 ERD -- Business View v2.0, module S541.*
