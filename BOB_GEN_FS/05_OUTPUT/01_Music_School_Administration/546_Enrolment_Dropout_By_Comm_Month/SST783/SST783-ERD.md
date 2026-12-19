# Enrolment & Dropout By Comm. Month
## Entity Relationship Diagram (Business View)

> **Module:** Enrolment & Dropout By Comm. Month (SST783CL / SST783 / SST784 / SST784JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** SGMCLS, SSTMTML2, SGMCLJL1, TBLSTR, STCMST, SGMCCU, SGMCCUL1, SGMCCT, MENUPRF, MENUCTL, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Eleven persistent files and four per-run work files are accessed by the SST783 module.
The central entities are the **Class Master** (SGMCLS) and the **Student Class
Movement** (SSTMTML2): the report counts students per class month by month. The
**Class Teacher Assignment** (SGMCLJL1) attributes each class to a teacher per month.
Reference entities (School, Teacher, Course Unit, Course Code) supply names,
validation, and grouping. The per-run work files (WRKDLC, WRKDPT, WRKDBT, WRKSSN,
WRKSSNL2) carry the selection and the aggregated counts between the screen program,
the batch driver, and the print programs.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| Class Master | SGMCLS | Read (behind query, batch) | Source of classes; actual start date defines the cohort, actual end date bounds counting |
| Student Class Movement | SSTMTML2 | Read (by class number, batch) | Per-student enrolment spans used for active/dropout counts |
| Class Teacher Assignment | SGMCLJL1 | Read (by class number, batch) | Teacher per class per period |
| School Master | TBLSTR | Read | Validate single school; build all-schools set |
| Teacher Master | STCMST | Read | Validate teacher number; name resolution |
| Course Unit | SGMCCU | Read (batch) | Course unit name/description for output rows |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; all-unit loop |
| Course Code | SGMCCT | Read (batch) | Course name, base number for summary rows |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| School Selection | WRKDLC | Read-write (per-run member) | Selected schools for the batch run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected course units for the batch run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set for the batch run |
| Aggregation Count | WRKSSN | Read-write (per-run member) | Per-school/class/teacher monthly active and dropout counts |
| Aggregation View | WRKSSNL2 | Read (per-run member, logical) | Sorted views of WRKSSN consumed by the print programs |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    TEACHER_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "assigned via"
    CLASS_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "has assignments for"
    CLASS_MASTER ||--o{ STUDENT_CLASS_MOVEMENT : "contains student records"
    COURSE_UNIT ||--o| COURSE_UNIT_LOOKUP : "looked up by"
    COURSE_UNIT ||--o{ CLASS_MASTER : "offered by"
    COURSE_CODE ||--o{ CLASS_MASTER : "codes the course"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_EXTRACTION ||--o{ AGGREGATION_COUNT : "counts stored per"
    AGGREGATION_COUNT ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT : "references"
    USER_PROFILE_PREFERENCE }o--|| SYSTEM_CONTROL : "controls screen"
```

Attribute details are in the Entity Definitions below; only attributes proven by
usage in the staged source are shown.

---

## 3. Entity Definitions

### CLASS_MASTER (physical file SGMCLS)

**Business Purpose:** Register of classes, each with the course it delivers, the
school it runs in, and the period during which it actually met.

**Attributes proven by staged usage:**

| Attribute | Meaning in This Module |
|---|---|
| SCLNUM | Class number; key for student movement and teacher assignment reads |
| SCLASD | Class actual start date; used as the cohort filter (must fall in the From..To month window) |
| SCLAED | Class actual end date; bounds the monthly counting loop |
| SGUNUM | Course unit number; joins to Course Unit |

Full layout: Unable to determine from source code (file source not staged).

### STUDENT_CLASS_MOVEMENT (physical file SSTMTML2)

**Business Purpose:** One record per student per class, recording the month the
student started (and ended, if applicable) the class.

**Attributes proven by staged usage:**

| Attribute | Meaning in This Module |
|---|---|
| Class number (key) | Used to retrieve all student records of a class |
| SSMCSD | Student start month (YYYYMM); zero start means excluded |
| SSMCED | Student end month (YYYYMM); zero means still active (treated as 99999999) |

Movement-type and other fields: Unable to determine from source code (file source
not staged).

### CLASS_TEACHER_ASSIGNMENT (physical file SGMCLJL1)

**Business Purpose:** Records which teacher was assigned to a class and over what
date range, so counts can be attributed to the teacher in charge for a given month.

**Attributes proven by staged usage:**

| Attribute | Meaning in This Module |
|---|---|
| Class number (key) | Links the assignment to a class |
| SCJSDT | Effective start date of the assignment |
| SCJEDT | Effective end date of the assignment |
| Teacher number | Resolved against Teacher Master and used as the count dimension |

Full layout: Unable to determine from source code (file source not staged).

### SCHOOL_MASTER (physical file TBLSTR)

**Business Purpose:** Register of schools/stores.

**Attributes proven by staged usage:** STRNUM (school/store number), STRNAM (school
name). Full layout: Unable to determine from source code.

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** Teacher number (key), STFNAM/STLNAM/STONAM
(name parts used to build the display name), STCSTR (teacher's school), STQDAT
(quit date). Full layout: Unable to determine from source code.

### COURSE_UNIT (physical file SGMCCU)

**Business Purpose:** Course unit master.

**Attributes proven by staged usage:** SGUNUM (course unit number, key), SGUSNM
(course unit name), SGUDSC (description), SGCNUM (course code). Full layout:
Unable to determine from source code.

### COURSE_UNIT_LOOKUP (physical file SGMCCUL1)

**Business Purpose:** Lookup keyed by the 8-character course unit name; used for
keyed-value validation and for the all-unit loop.

**Attributes proven by staged usage:** 8-character course unit name (key), SGUDSC
(display string). Full layout: Unable to determine from source code.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes used by the summary report grouping.

**Attributes proven by staged usage:** SGCNUM (course code, key), SGBNUM (base
number), SGBSBS (sub-base), SGBCAT (category), SGCSNM (course name). Full layout:
Unable to determine from source code.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used for authority-related processing (largely disabled in this module).

**Attributes proven by staged usage:** User profile (key), MENUSR (internal user
number). Full layout: Unable to determine from source code.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text.

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run temporary member holding the selected schools (single
keyed value, multi-selected set, or the all-schools loop set). Layout: Unable to
determine from source code.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run temporary member holding the selected course units.
Layout: Unable to determine from source code.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run temporary member holding the extracted class set
(written by SST791 from the date-filtered Class Master). Layout: Unable to
determine from source code.

### AGGREGATION_COUNT (physical file WRKSSN)

**Business Purpose:** One row per school/class/teacher with the monthly count
columns: fields 1-15 hold monthly active counts and fields 21-35 hold monthly
dropout counts (15 fixed month columns). Key proven by usage: school, class number,
teacher, commencement month, course name, course unit name, store.

### AGGREGATION_VIEW (physical file WRKSSNL2)

**Business Purpose:** Logical file over WRKSSN providing the sorted views consumed
by the print programs (report 1 order: school, teacher, commencement month, course
name, course unit name, store, class number; report 2 order: school, teacher, course
base number, course name -- key listed twice in staged source).

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Basis in Source |
|---|---|---|
| School Master -- Class Master | One school hosts many classes | Class carries SGUNUM and school context; class rows filtered per school set |
| Course Unit -- Class Master | One course unit offered by many classes | Class carries course unit number (SGUNUM) |
| Course Code -- Class Master | One course code codes many classes | Course unit resolves to course code (SGCNUM -> SGMCCT) |
| Class Master -- Student Class Movement | One class contains many student records | SSTMTML2 read by class number in batch |
| Class Master -- Class Teacher Assignment | One class has one or more teacher assignments | SGMCLJL1 read by class number, effective-date windows |
| Teacher Master -- Class Teacher Assignment | One teacher appears in many assignments | Teacher number resolved against STCMST |
| Course Unit -- Course Unit Lookup | One course unit has a lookup entry | SGMCCUL1 keyed by 8-character course unit name |
| Class Master -- Class Extraction | Extracted classes are a per-run subset | SST791 copies the date-filtered SGMCLS set into WRKDBT |
| Class Extraction -- Aggregation Count | One extracted class contributes at most one count row | SST784 writes one WRKSSN row per school/class/teacher |
| Aggregation Count -- Aggregation View | View is a sorted read of the same member | WRKSSNL2 is a logical over WRKSSN (per-run member) |
| School Selection / Course Selection -- Masters | Temporary selections reference master data | WRKDLC/WRKDPT populated from TBLSTR / SGMCCUL1 in the screen program |

Cardinalities beyond what the staged code demonstrates (for example whether a class
can change course unit during its life) are Unable to determine from source code.

---

## 5. Key Design Notes

1. **Per-run member architecture.** Every work file (WRKDLC, WRKDPT, WRKDBT, WRKSSN,
   WRKSSNL2) is a multi-member file; a member name is obtained at start
   (MBRGET), created (ADDMBR), and zeroed at end (ZAPMBR). All programs run with
   file overrides pointing at that member.
2. **Count columns are fixed.** WRKSSN holds exactly 15 active and 15 dropout month
   columns (SSN001..SSN015, SSN021..SSN035). The layout predates any need for
   longer spans; validation currently caps the span at 13 months (as at minus from
   not greater than 12).
3. **The cohort is defined by the class, not the student.** Only classes whose
   ACTUAL START DATE falls inside the From..To month window enter the report;
   students inside those classes are then counted month by month up to the As At
   month.
4. **Two sorted views, one data set.** Both reports read the same WRKSSN member
   through WRKSSNL2 with different sort orders, created in the batch driver by
   OPNQRYF immediately before each print call.

---

## 6. Known Gaps and Migration Notes

| Gap / Risk | Detail |
|---|---|
| File definitions not staged | SGMCLS, SSTMTML2, SGMCLJL1, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2 layouts are inferred from field usage only |
| Print programs not staged | SST785, SST786 and printer files SST785RP, SST785R2, SST786RP absent; report columns cannot be modelled |
| Extraction program not staged | SST791 absent; the exact WRKDBT population rules beyond its call signature are not provable |
| Duplicate sort key | Report 2 view lists the course name key twice in the staged driver; intended second key probably the course unit name |
| 15-column fixed layout | Cannot extend beyond 15 months without redefining WRKSSN |
| Authority file commented out | The SCHUAL (sales team/staff store scope) relationship that would gate SCHOOL_SELECTION scope is present but disabled in the staged source |

---

*End of SST783 ERD (Business View v2.0)*
*Entities and attributes traced to local staged source: SST783CL.CLP, SST783.RPG, SST783FM.DSPF, SST784.RPG, SST784JQ.CLP*
*Document standard: Business View v2 | December 2026*
