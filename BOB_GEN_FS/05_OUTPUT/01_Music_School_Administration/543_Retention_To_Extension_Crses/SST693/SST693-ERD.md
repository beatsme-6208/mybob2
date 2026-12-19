# Student Retention to Extension Courses
## Entity Relationship Diagram (Business View)

> **Module:** Student Retention to Extension Courses (SST693CL / SST693 / SST694JQ / SST627 / SST694)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SST693FM, TBLSTR, SGMCCUL1, SGMCCU, SGMCCT, STCMST, SGMCLS, SGMCLJL1, SSTMTML1, SSTMTML2, SGMCCV, SGMCUA (commented), SCHUCT, SCHCPD, SCHUAL (commented), WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKPSTL1, WRKDBTL3, MENUCTL, MENUPRF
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

The panel program (SST693) validates the school, course unit and teacher against
the masters, checks authorisation (SCHUCT/SCHCPD), and writes single selections
to the working lists. The batch job (SST694JQ) opens the class master through a
date-windowed query file (Commencement Month), the shared extractor (SST627,
staged with the S542 module) expands blank selections and loads the class
records, and the second-stage program (SST694) collects the retained students,
builds the course-unit advance lookup, and records up to three advancement
matches per student.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | School number (inferred) | School existence check; all-schools loop source |
| Course Unit Master | SGMCCUL1 | SCSRC | Course unit number (inferred) | Panel course unit existence check |
| Course Unit Master 2 | SGMCCU | SCSRC | Course unit number (inferred) | Second-stage enrichment; self-match in advance lookup |
| Course Control Table | SGMCCT | SCSRC | Course code (inferred) | Blocked-list check (ERR18); base detail enrichment in second stage |
| Teacher Master | STCMST | SCSRC | Teacher number (inferred) | Teacher # existence check and name assembly (ARR004) |
| Class Master | SGMCLS | SCSRC | (query-file selection on commencement date) | Date-windowed class extraction; next-class existence check |
| Class Schedule | SGMCLJL1 | SCSRC | Class number (inferred) | Teacher, start date/time and day of week of a class |
| Student Class Records (per class) | SSTMTML2 | SCSRC | Class number (inferred) | Students per class; end-date windowing |
| Student Class Records (per student) | SSTMTML1 | SCSRC | Student number (inferred) | Advancement search per student |
| Course Unit Conversion | SGMCCV | SCSRC | Course unit number (inferred) | Advance lookup: course units a selected unit converts to |
| Course Unit Advance (commented) | SGMCUA | SCSRC | (inferred) | File spec present; population loop commented out |
| School User Control | SCHUCT | SCSRC | User number (inferred) | Entry authorisation gate (SGM580) and subscription level A/S |
| Base Access | SCHCPD | SCSRC | User number + base number (inferred) | Per-base user access check (ERR19) |
| Working School List | WRKDLC | SCSRC (working) | School number | Carries selected schools from panel to batch job |
| Working Course Unit List | WRKDPT | SCSRC (working) | Course unit number | Carries selected course units; drives advance lookup build |
| Working Class List | WRKDBT | SCSRC (working) | (inferred) | Extracted class records (shared extractor SST627) |
| Working Advance Lookup | WRKDBA | SCSRC (working) | Original unit + candidate unit (inferred) | Pairs matching advancements |
| Working Student List | WRKSSN | SCSRC (working) | (inferred) | Retained students with teacher and up to 3 matches |
| Working Post Files | WRKPST (+ LF WRKPSTL1), WRKDBTL3 | SCSRC (working) | (inferred) | Prepared by the batch job for the report programs |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen text; run-queue resolution (queue ref 8228) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Physical file names appear only in
> the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

### Figure 4 -- Core Structure: Students, Classes, Course Units, Advance, and Working Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_UNIT_MASTER {
        string CourseUnitNumber PK
        string CourseCode
        string CourseUnitDescription
    }
    COURSE_CONTROL {
        string CourseCode PK
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    CLASS_MASTER {
        numeric ClassNumber
        numeric SchoolNumber
        string CourseUnitNumber
        numeric ClassCommencementDate
    }
    CLASS_SCHEDULE {
        numeric ClassNumber
        numeric TeacherNumber
        numeric ScheduleStartDate
        numeric ScheduleEndDate
        string DayOfWeek
    }
    STUDENT_CLASS_PER_CLASS {
        numeric StudentNumber
        numeric ClassNumber
        numeric ClassStartDate
        numeric ClassEndDate
    }
    STUDENT_CLASS_PER_STUDENT {
        numeric StudentNumber PK
        numeric ClassNumber
        numeric ClassStartDate
    }
    COURSE_UNIT_CONVERSION {
        string OriginalUnit
        string TargetUnit
    }
    SCHOOL_USER_CONTROL {
        numeric UserNumber PK
        string SubscriptionLevel
    }
    BASE_ACCESS {
        numeric UserNumber
        numeric BaseNumber
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_UNIT_LIST {
        string CourseUnitNumber
    }
    WORKING_CLASS_LIST {
        numeric SchoolNumber
        numeric ClassNumber
        numeric ClassCommencementDate
        string CourseUnitNumber
    }
    WORKING_ADVANCE_LOOKUP {
        string OriginalUnit
        string CandidateUnit
    }
    WORKING_STUDENT_LIST {
        numeric StudentNumber
        numeric SchoolNumber
        numeric CompletedClass
        string CourseUnit
        numeric Teacher
        numeric Match1Class
        numeric Match2Class
        numeric Match3Class
    }
    CLASS_MASTER }o--|| SCHOOL_MASTER : "class belongs to school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "class of course unit"
    CLASS_SCHEDULE }o--|| CLASS_MASTER : "schedule of class"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by teacher"
    STUDENT_CLASS_PER_CLASS }o--|| CLASS_MASTER : "enrolment in class"
    STUDENT_CLASS_PER_STUDENT }o--|| STUDENT_CLASS_PER_CLASS : "same student record"
    COURSE_UNIT_MASTER }o--|| COURSE_CONTROL : "course code checked against"
    COURSE_UNIT_CONVERSION }o--|| COURSE_UNIT_MASTER : "conversion of unit"
    BASE_ACCESS }o--|| SCHOOL_USER_CONTROL : "user holds base access"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_UNIT_LIST }o--|| COURSE_UNIT_MASTER : "selected course unit"
    WORKING_CLASS_LIST }o--|| CLASS_MASTER : "extracted rows"
    WORKING_ADVANCE_LOOKUP }o--|| COURSE_UNIT_CONVERSION : "built from conversion"
    WORKING_STUDENT_LIST }o--|| STUDENT_CLASS_PER_CLASS : "completed enrolment"
    WORKING_STUDENT_LIST }o--o| WORKING_ADVANCE_LOOKUP : "advancement matched"
```

> **Rendering note:** relationships are application-level reads inside SST693
> (panel), SST627 (shared extractor) and SST694 (second stage); join keys are
> inferred from RPG chain/read usage because the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the
staged sources.

### 3.1 School Master (TBLSTR)

**Purpose:** Register of schools. Used for the school existence check and for the
all-schools loop in the shared batch extractor.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | 3-digit school field on the panel; written to the working school list |
| School Name | (inferred) | Character (inferred) | -- | Displayed on the panel after a valid single-school entry |

### 3.2 Course Unit Master (SGMCCUL1)

**Purpose:** Register of course units. Used for the panel course-unit existence
check and to derive the course code and description.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (course unit key, inferred) | Character 8 (inferred) | PK (inferred) | Panel course unit field; written to the working course-unit list |
| Course Code | (inferred) | Character (inferred) | -- | Derived from the selected course unit; checked against SGMCCT |
| Course Unit Description | (inferred) | Character 40 (inferred) | -- | Displayed on the panel |

### 3.3 Course Unit Master 2 (SGMCU)

**Purpose:** Course unit register used by the second stage to enrich the working
rows (unit name, course code) and to add each selected unit to its own advance
lookup.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (inferred) | Character (inferred) | PK (inferred) | Chained from the extracted class's course unit; SETLL in the self-match loop |
| Course Name | (inferred) | Character (inferred) | -- | Carried to the working student list |
| Base Number / Subscription / Category / School | (inferred) | (inferred) | -- | Copied into the working student list via the course control chain |

### 3.4 Course Control Table (SGMCCT)

**Purpose:** List of course codes. A selected course unit whose course code
appears on this list is rejected at the panel (ERR18). In the second stage it is
chained to carry base-related detail onto the working student rows. The business
meaning of the list is Unable to determine from source code.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (inferred) | Character (inferred) | PK (inferred) | Panel chain (ERR18) and second-stage chain |
| Base Number | (inferred) | Numeric (inferred) | -- | Enrichment only, in the second stage |
| Course Name | (inferred) | Character (inferred) | -- | Enrichment only, in the second stage |

### 3.5 Teacher Master (STCMST)

**Purpose:** Register of teachers. The panel chains a user-entered Teacher #
against it (ERR16 when absent) and, when valid, calls ARR004 with the name
fields to display the teacher name.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Panel teacher field |
| First / Last / Other Name | STFNAM / STLNAM / STONAM (inferred) | Character (inferred) | -- | Passed to ARR004 for the display name |

### 3.6 Class Master (SGMCLS)

**Purpose:** Class records; the report source. Opened by the batch job through a
query file that keeps only records whose class commencement date falls in the
Commencement Month window; also chained in the second stage to verify a
candidate next class exists.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Commencement Date | (inferred, SCLASD on the query) | Numeric 8 (inferred) | Query filter | *GE first day, *LE day 31 of the Commencement Month |
| Course Unit Number | (inferred) | Character (inferred) | -- | Matched against the working course-unit list |
| School Number | (inferred) | Numeric (inferred) | -- | Matched against the working school list |
| Class Number | (inferred) | Numeric (inferred) | -- | Carried to the working class list; keyed in the second stage |

### 3.7 Class Schedule (SGMCLJL1)

**Purpose:** Per-class schedule entries. The second stage reads the entries for a
class to find the one covering the Student End Month window; the first match
provides start date, start time, day of week and teacher number.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (inferred) | Numeric (inferred) | SETLL key | Positions the schedule loop |
| Teacher Number | SCJTCH (inferred) | Numeric (inferred) | -- | Carried to the working student list; compared to the requested teacher |
| Schedule Start/End Date | SCJSDT / SCJEDT (inferred) | Numeric (inferred) | -- | Window test against the Student End Month |
| Start Time / Day of Week | SCJSTI / SCJDAY (inferred) | (inferred) | -- | Carried to the working student list |

### 3.8 Student Class Records (SSTMTML2 per class; SSTMTML1 per student)

**Purpose:** Student enrolment records. SSTMTML2 is read per extracted class to
find students whose enrolment ended in the Student End Month (working row
source). SSTMTML1 is read per retained student to find later class records
(advancement search).

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SSMCCL (inferred) | Numeric (inferred) | SSTMTML2 SETLL | Completed class |
| Student Number | SSNSNM / SSMCSN (inferred) | Numeric (inferred) | SSTMTML1 SETLL | Student identity |
| Class Start Date | SSMCSD (inferred) | Numeric (inferred) | -- | Must be after the completed class end (advancement search) |
| Class End Date | SSMCED (inferred) | Numeric (inferred) | -- | Must fall in the Student End Month window (collection) |
| Course Unit Number | (inferred) | Character (inferred) | -- | Compared against the selected/converted units |

### 3.9 Course Unit Conversion (SGMCCV) and Course Unit Advance (SGMCUA, commented)

**Purpose:** SGMCCV lists, per course unit, the units it converts to; these pairs
feed the advance lookup. SGMCUA (added 06083) was to add advance-detail records;
its loop is commented out in the staged source.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Original Course Unit | ASNUM key (inferred) | Character (inferred) | SETLL/CHAIN key | The selected course unit |
| Target Course Unit | SGUNCX / SGUNUM (inferred) | Character (inferred) | -- | Written to the working advance lookup |

### 3.10 School User Control (SCHUCT) and Base Access (SCHCPD)

**Purpose:** SCHUCT lists users subject to the entry gate and carries the
subscription level (A or S). SCHCPD holds per-user base access; required for the
course-unit base check (ERR19) and by the shared all-course-unit expansion for
subscription S.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Chained by the menu user number (MENUPRF) |
| Subscription Level | (inferred, SUSBSL) | Character 1 (inferred) | -- | A = skip base checks; S = base access required |
| Base Number | (inferred) | Numeric (inferred) | Key part 2 (SCHCPD) | Base of the selected course unit |

### 3.11 Working Files (WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST)

**Purpose:** Per-request working-file members carrying the selection and
extracted data from the panel job through the two batch extraction stages to the
report programs.

> **Gap:** file sources not staged.

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Working School List | WRKDLC | Panel writes the single selected school (multi selections written by SST632); shared extractor adds all-schools rows |
| Working Course Unit List | WRKDPT | Panel writes the single selected course unit (multi selections written by SST633); shared extractor adds all-course-unit rows; second stage iterates it to build the advance lookup |
| Working Class List | WRKDBT | Shared extractor writes one row per matching class; second stage reads it; job wrapper clears/recreates it before the summary stage |
| Working Advance Lookup | WRKDBA | Second stage writes (original unit, candidate unit) pairs from SGMCCV and SGMCCU; chained for advancement matching |
| Working Student List | WRKSSN | Second stage writes one row per retained student (school, completed class, commencement month, dates, course unit, student base detail, teacher) and updates it with up to three matches (month, class, unit, teacher each) |
| Working Post Files | WRKPST (+ LF WRKPSTL1), WRKDBTL3 | Created/overridden/cleared by the batch job for the (not staged) report/summary programs |

### 3.12 System Control (MENUCTL) and Menu Preference (MENUPRF)

**Purpose:** MENUCTL provides screen text and the run-queue reference (8228).
MENUPRF maps the user id to the menu user number used by the authorisation
checks.

> **Gap:** MENUPRF source not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | (control text, inferred) | Character 40 | Screen header |
| Run Queue Reference | (queue reference 8228) | -- | Batch job run queue resolved via MENU16 |
| Menu User Number | (inferred, MENUSR) | Numeric/char 50 (inferred) | Used as the authorisation key (SCHUCT/SCHCPD) |

### 3.13 Retention-to-Extension Report Output

**Purpose:** Spooled output of the four selectable reports. The printer files
are not staged and the report programs are not staged; the report layouts are
Unable to determine from source code. Only the report titles are known (screen
labels / CLP comments).

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential
integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Master | School Master | SGMCLS -> TBLSTR | Many-to-one, read-only | Confirmed | Class records carry the school; the working school list is derived from TBLSTR. |
| R-002 | Class Master | Course Unit Master | SGMCLS -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Class records carry the course unit number matched against the working course-unit list. |
| R-003 | Course Unit Master | Course Control Table | SGMCCUL1 -> SGMCCT | Many-to-one, read-only | Confirmed | The selected course unit's course code is checked against SGMCCT (ERR18 when found). |
| R-004 | Class Schedule | Class Master | SGMCLJL1 -> SGMCLS | Many-to-one, read-only | Confirmed | Schedule entries are positioned by class number. |
| R-005 | Class Schedule | Teacher Master | SGMCLJL1 -> STCMST | Many-to-one, read-only | Confirmed | The schedule's teacher is displayed/compared; the panel also validates a user-entered teacher against STCMST. |
| R-006 | Student Class Records | Class Master | SSTMTML1/2 -> SGMCLS | Many-to-one, read-only | Confirmed | Enrolments reference classes; the second stage verifies candidate next classes exist. |
| R-007 | Course Unit Conversion | Course Unit Master | SGMCCV -> SGMCCU | Many-to-one, read-only | Confirmed | Conversion pairs are addressed by the original (selected) course unit. |
| R-008 | Base Access | School User Control | SCHCPD -> SCHUCT | Many-to-one, read-only | Confirmed | A user's subscription level drives whether base access is required. |
| R-009 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all schools; extractor iterates the list. |
| R-010 | Working Course Unit List | Course Unit Master | WRKDPT -> SGMCCUL1 | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all course units; second stage iterates it to build the advance lookup. |
| R-011 | Working Class List | Class Master | WRKDBT -> SGMCLS | Many-to-one, extraction | Confirmed | Commencement-month-windowed class rows matching the selection are copied to WRKDBT. |
| R-012 | Working Advance Lookup | Course Unit Conversion | WRKDBA -> SGMCCV/SGMCCU | One-to-many, build | Confirmed | Pairs (original unit, candidate unit) are built from SGMCCV conversions plus each unit itself (SGMCUA contribution commented out). |
| R-013 | Working Student List | Student Class Records | WRKSSN -> SSTMTML2/1 | Many-to-one, extraction | Confirmed | One row per retained student; advancement matches come from the student's later class records. |
| R-014 | Working Student List | Working Advance Lookup | WRKSSN -> WRKDBA | Control flow | Confirmed | A candidate next class is counted only when the (original, next) unit pair is in the lookup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Blank means all | Blank school / course unit / teacher = all; the school and course-unit expansion is done by the shared batch extractor, the teacher filter in the second stage. |
| Two-stage extraction | Stage 1 (SST627, shared with S542) copies the windowed class records; stage 2 (SST694) attaches students, teachers and advancement matches. |
| Two date windows | The class extraction window is the Commencement Month; the student collection window is the Student End Month. |
| Selection via working members | The selection travels as per-request members of WRKDLC/WRKDPT allocated by MBRGET/ADDMBR and released by ZAPMBR. |
| Date window via query file | The Commencement Month window is enforced as an OPNQRYF window on the class master's commencement date. |
| Authorisation-driven expansion | The all-course-unit expansion is built from the user's SCHUCT subscription level (A = all major bases; S = bases with a SCHCPD access record). |
| Fixed report dispatch order | Reports are produced in the fixed sequence of the job wrapper (report 1 details, then summary build + reports 2/3/4). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Report programs not staged | SST695/696/697/698/699 are absent from staging. | Report content/layout/calculations cannot be documented or migrated |
| SGMCUA loop commented out | File spec present; WRKDBA population from SGMCUA is commented out (06083). | Advancement lookup may be incomplete vs intent |
| Cmd06 handler missing | Screen shows Cmd06 Search Teacher#; no handler in the staged RPG. | UX/migration question |
| File definitions not staged | SGMCCU, SGMCCT, STCMST, SGMCLS, SGMCLJL1, SSTMTML1/2, SGMCCV, SGMCUA, SCHUCT, SCHCPD, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKDLC, WRKDPT, MENUPRF layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| SCHUCT entry gate | Users on SCHUCT trigger SGM580 then the panel exits; intent unclear. | Security/UX risk |
| School authorisation gate | SGM527/SCHUAL call commented out while the OUTCDA gate is active and never set. | Security risk -- the ERR15 school restriction may be dead code |
| No database-level referential integrity | R-001..R-014 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: students, classes, course units, advance, working files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST693 (module S543) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SST693 ERD -- Business View v2.0, module S543.*
