# Intake & Rejoin Report By Teacher
## Entity Relationship Diagram (Business View)

> **Module:** Intake & Rejoin Report By Teacher (SST792CL / SST792 / SST793 / SST793JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SGMCCU, SGMCCT, STCMST, MENUPRF, MENUCTL, SCHUAL, SGMCLS, SSTMTML2, SGMCLJL1, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1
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

Eleven reference/authorisation files and seven per-run work files are accessed by the
SST792 module. The batch first filters the **Class Master** to classes that
COMMENCED (actual commencement date within) the selected From..To period, extracts the
matching class set into a **Class Extraction** work file (SST791, not staged), and
then the aggregation program counts, for each class, the students who STARTED in the
month the class commenced: new intakes (New Intake / Conversion entry transactions)
and rejoins (Rejoin entry transaction). Each class is attributed to the **Class
Teacher Assignment** effective on the 15th of the class commencement month (and, when
no teacher was requested, the teacher's school must be in the selected school set).
The results go to the **Aggregation Work** file (counts in SSN001/SSN002), which the
print programs read through two sorted OPNQRYF views. The **School Selection**
(WRKDLC) and **Course Selection** (WRKDPT) work files carry the user's selection (or,
when blank, the all-authorised-schools / all-course-units set) between the screen
program and the batch. Two further per-run members (WRKSCN/WRKSCNL1) are created and
zeroed by the driver but never used by any staged program in between.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in the all-authorised-schools write |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; looped for the all-units write |
| Course Unit Register | SGMCCU | Read (batch) | Resolve unit number, course code, and unit name for output rows |
| Course Code | SGMCCT | Read (batch) | Resolve base number, sub-base, category, course name for output rows |
| Teacher Master | STCMST | Read | Keyed-teacher validation (screen); name parts (ARR004); teacher's school (STCSTR) for the batch school-scope test |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| School Authorization | SCHUAL | (commented-out use) | Sales team/staff store scope (240212 change); not effective in staged source |
| Class Master | SGMCLS | Read (batch) | OPNQRYF filter: class actual commencement date between From date 01 and To date 31 |
| Student Class Movement | SSTMTML2 | Read (batch, by class) | Per-student class enrolment records (start/end dates, entry transaction) |
| Class Teacher Assignment | SGMCLJL1 | Read (batch, by class) | Teacher in charge per date range; the assignment covering the 15th of the class commencement month attributes the class |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or all-authorised) schools for the run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or all) course units for the run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set (store, class number, class start/end dates, course unit number, assignment reference date) |
| Aggregation Work | WRKSSN | Read-write (per-run member) | One row per store/class/teacher with new-intake (SSN001) and rejoin (SSN002) counts plus course descriptors |
| Aggregation View | WRKSSNL2 | Read (per-run member, logical) | Logical member of WRKSSN used for the read/write in the aggregation program |
| Residual Work Files | WRKSCN / WRKSCNL1 | Created and zeroed only | Created/overridden by the batch driver and zeroed at end; no staged read/write in between (vestigial) |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_CODE ||--o{ COURSE_UNIT_REGISTER : "codes the unit"
    COURSE_UNIT_REGISTER ||--o{ CLASS_MASTER : "offered in classes"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "has teacher assignments"
    TEACHER_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "teaches"
    CLASS_MASTER ||--o{ STUDENT_CLASS_MOVEMENT : "enrolment records"
    STUDENT_CLASS_MOVEMENT ||--o{ AGGREGATION_WORK : "counted into"
    CLASS_TEACHER_ASSIGNMENT ||--o{ AGGREGATION_WORK : "attributes counts"
    AGGREGATION_WORK ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_SELECTION : "authorises schools"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_REGISTER : "references"
    CLASS_EXTRACTION }o--o{ CLASS_MASTER : "references"
```

Attribute details are in the Entity Definitions below; only attributes proven by
usage in the staged source are shown.

---

## 3. Entity Definitions

### SCHOOL_MASTER (physical file TBLSTR)

**Business Purpose:** Register of schools/stores.

**Attributes proven by staged usage:** STRNUM (school/store number, key), STRNAM
(school name, displayed on screen). Staged definition: TBLSTR.pf.

### COURSE_UNIT_LOOKUP (physical file SGMCCUL1)

**Business Purpose:** Lookup keyed by the 8-character course unit name; used on the
screen for keyed-value validation (description) and looped in the all-units write.

**Attributes proven by staged usage:** 8-character course unit name (key), SGUDSC
(description displayed on screen), SGUNUM (course unit number written to the course
selection). Staged definition: SGMCCUL1.lf.

### COURSE_UNIT_REGISTER (physical file SGMCCU)

**Business Purpose:** Register of course units keyed by course unit number; read in
batch to resolve the unit number (SGUNUM), the course code (SGCNUM), and the unit
name (SGUSNM) carried on the aggregation rows. Staged definition: SGMCCU.pf.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes; read in batch to resolve base number
(SGBNUM), sub-base (SGBSBS), category (SGBCAT), and course name (SGCSNM) for the
output rows. Staged definition: SGMCCT.pf.

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** teacher number (key), STFNAM/STLNAM/STONAM
(name parts used by ARR004), STCSTR (teacher's school, used for the batch
school-scope test and carried to the aggregation row). Definition not staged.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used by the SGM527 school authorization checks. Staged definition: MENUPRF.pf.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Staged
definition: MENUCTL.pf.

### SCHOOL_AUTHORIZATION (physical file SCHUAL)

**Business Purpose:** Sales team/staff store-scope table introduced by the 240212
change. The F-spec and the chain statements referencing it are COMMENTED OUT in the
staged source, so the effective school scope is set by SGM527 alone. Staged
definition: SCHUAL.pf.

### CLASS_MASTER (physical file SGMCLS)

**Business Purpose:** Register of classes. The batch filters it with
`(SCLASD *GE <From date 01>) *AND (SCLASD *LE <To date 31>)` -- classes that
commenced within the period. Staged definition: SGMCLS.pf.

**Attributes proven by staged usage:** SCLASD (class actual commencement date, used
in the filter and mapped into the query view). The rest of the record is processed by
SST791 (not staged).

### STUDENT_CLASS_MOVEMENT (physical file SSTMTML2, logical over SSTMTM.pf)

**Business Purpose:** One record per student per class; the enrolment start and the
entry transaction are what the aggregation counts.

**Attributes proven by staged usage:** SSMCSD (student start date; must fall inside
the class commencement month to be counted), SSMCED (student end date; zero = still
enrolled, normalised to 99999999; equal to start date = record skipped), SMTETX
(entry transaction: 11 = New Intake, 12 = Rejoin, 22 = Conversion; other values are
not counted). Staged definition: SSTMTML2.lf over SSTMTM.pf.

### CLASS_TEACHER_ASSIGNMENT (physical file SGMCLJL1, logical over SGMCLJ)

**Business Purpose:** Teacher assigned to a class over a date range; the assignment
covering the 15th of the class commencement month attributes the class. Staged
definition: SGMCLJL1.lf (base file SGMCLJ not staged).

**Attributes proven by staged usage:** SCJSDT (assignment start date), SCJEDT
(assignment end date), SCJTCH (assigned teacher number, carried to SSNTCH), SCJSTI
(teacher id, carried to SSNSTH), SCJDAY (day part, carried to SSNDAY).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run member holding the effective school set (the single
keyed school, or, when the field was blank, every school the user is authorised
for). Written by the screen on accept; read by the class extractor (SST791) and by
the aggregation program's teacher school-scope test. Staged definition: WRKDLC.pf.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run member holding the effective course-unit set (the
single keyed unit, or every unit in the lookup when the field was blank). Written by
the screen on accept; read by the class extractor (SST791). Staged definition:
WRKDPT.pf.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run member holding the extracted class set for the run.
Written by SST791 (not staged); read by the aggregation program. The staged WRKDBT
definition is the shared multi-member file whose member layout header reads "School
Debtor Trx File"; the layout for this module's member is as used by SST793.

**Attributes proven by staged usage (SST793):** WTRNUM (store, carried to SSNSTR),
WCLNUM (class number, key into the movement and assignment files, carried to
SSNCLN/SSNTX1), WSMCSD (class actual start date; its month is the counting window,
carried to SSNCMM/SSNASD), WSMCED (class actual end date; month computed but not
used by active code), WITEMN (course unit number, resolved via SGMCCU/SGMCCT),
WDATE (assignment reference date, set by the program to the 15th of the class
commencement month and used by the assignment lookup).

### AGGREGATION_WORK (physical file WRKSSN)

**Business Purpose:** One row per store/class/teacher carrying the counts and the
descriptors for the two reports.

**Attributes proven by staged usage:** key fields WTRNUM (store), QCLNUM (class
number), teacher number (ZCJTCH); SSNSTR (store), SSNCLN (class number), SSNTX1
(class number as text), SSNTCH (teacher number), SSNSCT (teacher's school, from
STCMST), SSNCMM (class commencement YYYYMM), SSNASD (class actual start date),
SSNSSD (assignment start date), SSNSTH (assignment teacher id), SSNDAY (assignment
day part), SSNUNM (unit number), SSNCNM (course code), SSNUSM (unit name), SSNBNM
(course base number), SSNSBS (sub-base), SSNCAT (category), SSNCSM (course name);
count fields SSN001 (new intake count), SSN002 (rejoin count); SSN003-SSN036 are
zeroed and unused in this module. Definition not staged.

### AGGREGATION_VIEW (physical file WRKSSNL2)

**Business Purpose:** Logical member over WRKSSN used for the keyed read/write in
the aggregation program. The two print views (WRKSSN1/WRKSSN2) are OPNQRYF query
views created by the driver over WRKSSN (not members). Definition not staged.

### RESIDUAL_WORK_FILES (physical files WRKSCN, WRKSCNL1)

**Business Purpose:** None evident in the staged source: the batch driver creates
and overrides these members and zeroes them at end, but no staged program reads or
writes them in between (leftover from an earlier design). Definitions not staged.

---

## 4. Relationship Descriptions

- **SCHOOL_MASTER hosts CLASS_MASTER:** a class belongs to a school/store; the
  aggregation row carries the class store (SSNSTR) and the sorting by school uses
  the teacher's school (SSNSCT).
- **COURSE_CODE codes the COURSE_UNIT_REGISTER:** each course unit has one course
  code (SGCNUM); the batch chains SGMCCU by WITEMN then SGMCCT by SGCNUM to resolve
  the descriptors.
- **COURSE_UNIT_REGISTER is offered in CLASS_MASTER:** a class offers a course unit
  (WITEMN in the extraction).
- **CLASS_MASTER is extracted into CLASS_EXTRACTION:** the OPNQRYF-filtered class set
  is written to the per-run WRKDBT member by SST791.
- **CLASS_MASTER has CLASS_TEACHER_ASSIGNMENT records:** assignments are keyed by
  class and span a date range; the aggregation uses the one covering the 15th of the
  class commencement month.
- **TEACHER_MASTER teaches via CLASS_TEACHER_ASSIGNMENT:** the assigned teacher
  (SCJTCH) is matched to STCMST; the teacher's school (STCSTR) drives the scope test
  and the row's school field.
- **CLASS_MASTER has STUDENT_CLASS_MOVEMENT records:** one record per student
  enrolment in the class, keyed by class for the SETLL/READ.
- **STUDENT_CLASS_MOVEMENT is counted into AGGREGATION_WORK:** students who started
  in the class commencement month with entry transaction 11/22 increment SSN001;
  entry transaction 12 increments SSN002.
- **CLASS_TEACHER_ASSIGNMENT attributes counts to AGGREGATION_WORK:** the covering
  assignment supplies the teacher and the assignment descriptors on the row.
- **AGGREGATION_WORK is viewed sorted as AGGREGATION_VIEW / query views:** the
  aggregation program reads/writes WRKSSNL2; the driver sorts WRKSSN into WRKSSN1
  (detail) and WRKSSN2 (summary) for the print programs.
- **USER_PROFILE_PREFERENCE authorises SCHOOL_SELECTION:** the internal user number
  from MENUPRF drives the SGM527 checks that decide which schools enter the
  selection.
- **SCHOOL_SELECTION references SCHOOL_MASTER; COURSE_SELECTION references
  COURSE_UNIT_REGISTER:** the selection members hold stores (STRNUM) and course unit
  numbers (SGUNUM).
- **CLASS_EXTRACTION references CLASS_MASTER:** the extraction rows carry class
  numbers and the class commencement date.

---

## 5. Key Design Notes

- **Period bound is class commencement, not activity:** the driver's OPNQRYF
  predicate selects classes whose actual commencement date (SCLASD) falls inside
  day 01 of the From month to day 31 of the To month. This differs from the sibling
  "active during the period" predicate used by the Enrolment & Dropout By Active Mth
  module.
- **One counting window per class:** the aggregation window is the whole month of the
  class's actual start date (day 01 to day 31); the former month-iteration loop in
  SST793 is commented out, so each class is counted exactly once per run and only
  SSN001/SSN002 are populated.
- **Teacher attribution date:** the class teacher is resolved as of the 15th of the
  class commencement month (the program computes day 01 + 14). A zero-length
  assignment (start = end) never matches.
- **School scope in batch:** unless a teacher number was requested, the teacher's
  own school must be in the per-run school set (WRKDLC); otherwise the class's
  counts are dropped without a row.
- **Row key:** store + class number + teacher; an existing row for that key is
  updated, otherwise a new row is written. The count fields are assigned (not
  added) to the new intake/rejoin counts.
- **Per-run isolation:** every file touched in batch is a per-run member (MBRGET /
  ADDMBR / ADDLFMBR lifecycle, ZAPMBR at end); the same member name travels from the
  controller to the batch job as a parameter.

---

## 6. Known Gaps and Migration Notes

- **Definitions not staged:** STCMST, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1 (and the
  base files SGMCLJ, SSTMTM's base is staged as SSTMTM.pf). Their record layouts are
  known only from usage in the staged programs.
- **WRKDBT is shared:** the staged WRKDBT.pf shows the "School Debtor Trx File"
  member layout; the module's own member layout (written by SST791, not staged) is
  documented from SST793's usage.
- **SST791 not staged:** the exact class-selection rules between the OPNQRYF-filtered
  class master and the WRKDBT rows (including which fields are copied) cannot be
  documented.
- **Print side not staged:** SST796, SST800, and any printer files are absent; the
  staged driver contains no OVRPRTF statements, so page formats and destinations
  cannot be documented.
- **Vestigial members:** WRKSCN/WRKSCNL1 are created and zeroed but never used by any
  staged program; the aggregation layout's SSN003-SSN036 count fields are zeroed and
  unused.
- **Migration note:** the per-run multi-member work-file pattern and the silent-drop
  of unattributed classes should be replaced by an explicit, queryable store and an
  exception report in any modernisation.
