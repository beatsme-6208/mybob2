# To Inform Urgent Matters By Tchr#
## Entity Relationship Diagram (Business View)

> **Module:** To Inform Urgent Matters By Tchr# (SST580)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MKTSMT, MKTSTE, TBLSTR, STCMST, SGMCCTL1, SGMCCT,
> SGMCCTJ1, SGMCLSL1, SGMCLJ, SGMCLML1, SSTMTFL1, SSTMTML2, SSTMST,
> SSTHHYL1, INVCAL, OPTIONE, WRKLBL, WRKFIL, WRKAUD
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

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School | TBLSTR | store number | Validity and name of the selected school |
| Teacher | STCMST | teacher number | The teacher whose classes are targeted |
| Course | SGMCCTL1 / SGMCCT / SGMCCTJ1 | course code | Course filter for class search |
| Class Schedule | SGMCLSL1 / SGMCLJ | school+course / class | Active classes and per-teacher schedules |
| On-Demand Class | SGMCLML1 | class | On-demand class list (type 'D', status 'A') |
| On-Demand Student | SSTMTFL1 | class, student | On-demand students (status 'W'/'B') |
| Student Class Enrolment | SSTMTML2 | class, student | Normal-path eligible students |
| Student | SSTMST / SSTMSX | student number | Name, own mobile phone |
| Household Phone | SSTHHYL1 | household number | Fallback mobile with F/M/G type |
| Store SMS Contact | MKTSTE | store, phone | Contact shown in the SMS |
| SMS Message Template | MKTSMT | template number | Fixed template #33 text |
| Calendar | INVCAL | date | Weekday lookup, audited-day set |
| Audited Weekdays | WRKAUD | run member | Excluded weekdays (write) |
| SMS Balance | OPTIONE | user, 0183 | Balance gate |
| Staged Student List | WRKLBL (L1) | run member | Selected students (write) |
| Staged Message | WRKFIL | run member, student | Per-student message (write) |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    SCHOOL ||--o{ CLASS_SCHEDULE : "hosts"
    COURSE ||--o{ CLASS_SCHEDULE : "scheduled in"
    TEACHER ||--o{ CLASS_SCHEDULE : "teaches"
    CLASS_SCHEDULE ||--o{ STUDENT_CLASS_ENROLMENT : "has enrolments"
    STUDENT ||--o{ STUDENT_CLASS_ENROLMENT : "enrolled in"
    STUDENT ||--o{ HOUSEHOLD_PHONE : "member of household"
    ON_DEMAND_CLASS ||--o{ ON_DEMAND_STUDENT : "enrols"
    SCHOOL ||--o{ STORE_SMS_CONTACT : "contacted by"
    STORE_SMS_CONTACT ||--o{ STAGED_MESSAGE : "quoted in"
    SMS_MESSAGE_TEMPLATE ||--o{ STAGED_MESSAGE : "provides fixed text"
    STUDENT_CLASS_ENROLMENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    ON_DEMAND_STUDENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    STAGED_STUDENT_LIST ||--|| STAGED_MESSAGE : "one message each"
    CALENDAR ||--o{ AUDITED_WEEKDAYS : "supplies weekday"
```

---

## 3. Entity Definitions

### School (TBLSTR)
| Field | Type | Description |
|---|---|---|
| Store number | numeric(3) | Selected school key |
| School name | alpha(30) | Displayed |

### Teacher (STCMST)
| Field | Type | Description |
|---|---|---|
| Teacher number | numeric | Teacher entered on screen 1 |
| Teacher name | alpha | Resolved via SST508 concatenation |

### Course (SGMCCTL1 / SGMCCT / SGMCCTJ1)
| Field | Type | Description |
|---|---|---|
| Course code | alpha(8) | Course entered on screen 1 |
| Course description | alpha(40) | Displayed |
| Class linkage | - | SGMCCTJ1 chains course to classes |

### Class Schedule (SGMCLSL1 / SGMCLJ)
| Field | Type | Description |
|---|---|---|
| School + course | - | SGMCLSL1 key; status 'A' only |
| Class number | alpha(8) | Schedule key |
| Teacher | - | SGMCLJ filter for the selected teacher |
| Class start/end dates | date | Overlap test against the entered range |

### On-Demand Class / Student (SGMCLML1 / SSTMTFL1)
| Field | Type | Description |
|---|---|---|
| Class type | alpha(1) | 'D' = on-demand (filtered) |
| Status | alpha(1) | Class 'A'; student 'W' or 'B' (filtered) |

### Student Class Enrolment (SSTMTML2)
| Field | Type | Description |
|---|---|---|
| Class number | alpha(8) | Key (first part) |
| Student number | numeric(8) | Key (second part) |
| Course start/end date | date(8) | Range filtering (BR-009) |
| Student phone | alpha(20) | Own mobile (SSPAGR) |

### Student (SSTMST / SSTMSX) and Household Phone (SSTHHYL1)
As in module S591: name, own phone, household number; household phone with
type F/M/G used as fallback.

### Store SMS Contact (MKTSTE), SMS Message Template (MKTSMT)
As in module S591: type 'S' contact rows; template #33 fixed text, status
'A' required.

### Calendar (INVCAL)
| Field | Type | Description |
|---|---|---|
| Date | date | Key; chained for range endpoints |
| Day of week | - | Used to build the audited-day set |

### Audited Weekdays (WRKAUD)
Per-run work file holding the distinct weekdays present in the entered date
range; schedules falling on an audited day are excluded from the candidate
set.

### Staged Student List (WRKLBL) / Staged Message (WRKFIL)
Per-run members. WRKLBL: one row per selected student (student, phone,
class, school). WRKFIL: one message row per selected student (WFDAF1 = full
text, WFDAF2 = contact block).

---

## 4. Relationship Descriptions

- **School hosts Class Schedule:** only active (status 'A') classes of the
  entered school+course are candidates.
- **Course scheduled in Class Schedule:** the course code drives the
  course-to-class chain (SGMCCTJ1 -> SGMCLSL1).
- **Teacher teaches Class Schedule:** schedules are filtered to the selected
  teacher; class dates must overlap the entered range and fall on a
  non-audited weekday.
- **Class has enrolments:** SSTMTML2 rows under candidate classes, filtered
  by the date window.
- **Student enrolled in Class / member of Household:** same pattern as
  module S591; household is the phone fallback.
- **On-Demand Class enrols On-Demand Student:** the 20072 alternate listing
  path for class type 'D'.
- **School contacted by Store SMS Contact:** MKTSTE type 'S'; one row
  required for auto-resolution.
- **Template provides fixed text:** #33 text combined with user text per
  staged message.
- **Enrolments selected into Staged Student List:** 'X' rows from either the
  normal or on-demand path.
- **Calendar supplies weekday:** INVCAL drives the audited-weekday set that
  filters schedules.

---

## 5. Key Design Notes

- The module is a date-range superset of S591: instead of one class it walks
  course -> classes -> teacher schedules, then students.
- Two listing paths coexist: normal (SGMCLSL1/SGMCLJ/SSTMTML2) and on-demand
  (SGMCLML1/SSTMTFL1) per amendment 20072.
- WRKAUD is a per-run derived table of weekdays; it is written, used as an
  exclusion filter, and zapped with the other work files.
- Phone resolution (student own, then household F/M/G with '+65' + CHKMBL)
  is identical to module S591 (BR-008/BR-009 there).
- Work-file lifecycle (MBRGET/ADDMBR/ZAPMBR + OVRDBF) is identical to S591.

---

## 6. Known Gaps and Migration Notes

- Definitions of all business files except staged sub-program references are
  not staged in this project; field layout is inferred from usage.
- WRKLBL/WRKLBLL1/WRKFIL/WRKAUD physical definitions are not staged.
- The business policy behind the audited-weekday exclusion is not documented
  in source: "Unable to determine from source code."
- SST951, SST862, SGM507, CHKMBL are not staged; their internal behaviour is
  "Unable to determine from source code."
- Template #33 content is runtime data.
