# Enrolment & Dropout By Active Mth
## Entity Relationship Diagram (Business View)

> **Module:** Enrolment & Dropout By Active Mth (SST787CL / SST787 / SST788 / SST788JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SGMCCU, SGMCCT, STCMST, MENUPRF, MENUCTL, SCHUAL, SGMCLS, SSTMTML2, SGMCLJL1, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2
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

Eleven reference/authorisation files and five per-run work files are accessed by the
SST787 module. The batch first filters the **Class Master** to classes that were
active at some point during the selected From..To period, extracts the matching class
set into a **Class Extraction** work file (SST791, not staged), and then the
aggregation program counts, for each class and each month of the period, the students
active during that month and the students who left in the previous month, attributing
each count to the **Class Teacher Assignment** effective around the 15th of the
relevant month. The results go to the **Aggregation Work** file, which the print
programs read through a sorted view. The **School Selection** (WRKDLC) and **Course
Selection** (WRKDPT) work files carry the user's selection (or, when blank, the
all-authorised-schools / all-course-units set) between the screen program and the
batch.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in the all-authorised-schools write |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; looped for the all-units write |
| Course Unit Register | SGMCCU | Read (batch) | Resolve unit name (SGUSNM) and course code for output rows |
| Course Code | SGMCCT | Read (batch) | Resolve base number, sub-base, category, course name for output rows |
| Teacher Master | STCMST | Read | Keyed-teacher validation (screen); name parts (ARR004); teacher's school (STCSTR); quit date (STQDAT) |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| School Authorization | SCHUAL | (commented-out use) | Sales team/staff store scope (240212 change); not effective in staged source |
| Class Master | SGMCLS | Read (batch) | OPNQRYF filter: class actual start <= To date AND class actual end >= From date |
| Student Class Movement | SSTMTML2 | Read (batch, by class) | Per-student class enrolment spans (start/end dates, entry/exit transactions, exit reason) |
| Class Teacher Assignment | SGMCLJL1 | Read (batch, by class) | Teacher in charge per date range; used to attribute each counted month |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or all-authorised) schools for the run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or all) course units for the run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set (store, class number, class start/end dates, course unit number) |
| Aggregation Work | WRKSSN | Read-write (per-run member) | One row per school/class/teacher with 15 active-month and 15 dropout-month count columns |
| Aggregation View | WRKSSNL2 | Read (per-run member, logical) | Sorted views of WRKSSN consumed by the print programs |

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
batch to resolve the unit name (SGUSNM) and the course code (SGCNUM) carried on the
aggregation rows. Staged definition: SGMCCU.pf.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes; read in batch to resolve base number
(SGBNUM), sub-base (SGBSBS), category (SGBCAT), and course name (SGCSNM) for the
output rows. Staged definition: SGMCCT.pf.

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** teacher number (key), STFNAM/STLNAM/STONAM
(name parts used by ARR004), STCSTR (teacher's school, used for auto-school-fill and
the school-set test), STQDAT (quit date, used by the include-inactive-teacher
rule). Definition not staged.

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
`(SCLASD *LE <To date 31>) *AND (SCLAED *GE <From date 01>)` -- classes active at
some point during the period. Staged definition: SGMCLS.pf.

**Attributes proven by staged usage:** SCLASD (class actual start date, used in the
filter and carried to the extraction), SCLAED (class actual end date, used in the
filter; the class end month drives the dropout gate and the TRM/TFR special case).
The key used to open the query view is Unable to determine from source code (query
created in the staged driver with OPNQRYF; SGMCLS definition staged).

### STUDENT_CLASS_MOVEMENT (physical file SSTMTML2, logical over SSTMTM.pf)

**Business Purpose:** One record per student per class; the enrolment span is what
the aggregation counts.

**Attributes proven by staged usage:** SSMCSD (student start date), SSMCED (student
end date; zero = still enrolled, treated as 99999999), SMTETX (entry transaction),
SMTXTX (exit transaction; 26 = TRM, 25 = TFR in the class-final-month rule), SMTRSN
(exit reason). Staged definition: SSTMTML2.lf over SSTMTM.pf.

### CLASS_TEACHER_ASSIGNMENT (physical file SGMCLJL1, logical over SGMCLJ)

**Business Purpose:** Teacher assigned to a class over a date range; the assignment
covering around the 15th of the counted month receives the count. Staged
definition: SGMCLJL1.lf (base file SGMCLJ not staged).

**Attributes proven by staged usage:** SCJSDT (assignment start date), SCJEDT
(assignment end date), SCJTCH (assigned teacher number).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run temporary member holding the selected schools -- the
single keyed school, the multi-selected set, or (when blank) the all-authorised set
written by the screen after SGM527 passes per school. Staged definition: WRKDLC.pf.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run temporary member holding the selected course unit
numbers -- the single keyed unit, the multi-selected set, or (when blank) the full
course unit register. Staged definition: WRKDPT.pf.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run temporary member holding the extracted class set.
Record fields proven by SST788 usage: store (WTRNUM), class number (WCLNUM), class
actual start date (WSMCSD), class actual end date (WSMCED), course unit number
(WITEMN). The staged WRKDBT definition carries the header text "School Debtor Trx
File" -- a shared multi-member work file reused across modules; the 08/06/2011 change
added a StudentType field. Populating program SST791 not staged. Staged definition:
WRKDBT.pf (shared).

### AGGREGATION_WORK (physical file WRKSSN)

**Business Purpose:** Per-run temporary member holding one aggregation row per
school/class/teacher, with the 15 active-month count columns (SSN001-SSN015) and
the 15 dropout-month count columns (SSN021-SSN035).

**Attributes proven by usage (sort keys and row content):** SSNSTR (store, from the
class set), SSNSCT (teacher's school, from the accepted assignment), SSNTCH
(teacher), SSNCMM (class commencement month), SSNASD (class actual start date),
SSNCSM (course name), SSNUSM (course unit name), SSNCLN (class number), SSNBNM
(course base number), SSNSSD/SSNSTH/SSNDAY (accepted assignment's start date,
teacher id, day part). Full layout: Unable to determine from source code
(definition not staged).

### AGGREGATION_VIEW (physical file WRKSSNL2)

**Business Purpose:** Logical file over WRKSSN providing the sorted views consumed
by the print programs. Sorted orders proven by the driver's query keys: report 1 --
school, teacher, class commencement month, course name, course unit name, store,
class; report 2 -- school, teacher, course base number, course name (key listed
twice in the staged driver). Definition not staged.

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Basis in Source |
|---|---|---|
| School Master -- Class Master | One school hosts many classes | SGMCLS opened per-run by the batch driver; the query view maps SCLASD |
| Course Code -- Course Unit Register | One course code codes many units | SGMCCU's SGCNUM chained to SGMCCT in SST788 MOVVAL |
| Course Unit Register -- Class Master | One unit offered in many classes | Class set carries course unit number (WITEMN) used to resolve SGMCCU |
| Class Master -- Class Extraction | Extracted classes are a per-run subset | SST791 (not staged) writes qualifying class rows to WRKDBT |
| Class Master -- Class Teacher Assignment | One class has many dated teacher assignments | SGMCLJL1 read by class in GETCLS/GETCL2 |
| Teacher Master -- Class Teacher Assignment | One teacher appears in many assignments | SCJTCH chained to STCMST in the attribution lookups |
| Class Master -- Student Class Movement | One class has many student enrolment records | SSTMTML2 read by class number in the counting loops |
| Student Class Movement -- Aggregation Work | Enrolment records are counted into aggregation rows | Active/dropout counting in SST788 main loop writes WRKSSN |
| Class Teacher Assignment -- Aggregation Work | The effective assignment names the row's teacher | GETCLS (month N) / GETCL2 (month N-1) resolve SCJTCH |
| Aggregation Work -- Aggregation View | View is a sorted read of the same member | WRKSSNL2 logical over WRKSSN; OPNQRYF sorts per report |
| User Profile Preference -- School Selection | One internal user authorises a set of schools | MENUPRF chain at startup; SGM527 per school in the blank-school write |
| School Selection / Course Selection -- Masters | Temporary selections reference master data | WRKDLC from TBLSTR; WRKDPT from SGMCCUL1 on the screen |

Cardinalities beyond what the staged code demonstrates (for example whether a class
can change course unit during its life) are Unable to determine from source code.

---

## 5. Key Design Notes

1. **Per-run member architecture.** Every work file (WRKDLC, WRKDPT, WRKDBT,
   WRKSSN, WRKSSNL2) is a multi-member file; a member name is obtained at start
   (MBRGET), created (ADDMBR / ADDLFMBR), and zeroed at end (ZAPMBR). All programs
   run with file overrides pointing at that member.
2. **The active period is on the class, not the student.** Unlike the sibling
   "By Comm. Month" module (which requires the class to have STARTED inside the
   period), this module selects classes active at any point in the period via the
   OPNQRYF condition on SCLASD/SCLAED; the student-level period logic lives in the
   monthly counting (active window of month N, dropout window of month N-1).
3. **Two count dimensions, one row.** Active counts occupy month columns 1-15 and
   dropout counts columns 21-35 of the same WRKSSN row; the print programs reshape
   them per report.
4. **Teacher attribution has two lookups.** Active months resolve the assignment
   around the 15th of the same month (GETCLS); dropout months do so for the
   PREVIOUS month (GETCL2), because the dropout belongs to when the student left.

---

## 6. Known Gaps and Migration Notes

| Gap / Risk | Detail |
|---|---|
| Extraction program not staged | SST791 absent; the exact WRKDBT population rules (including what end date is written for an open-ended class) are not provable |
| Print programs not staged | SST789, SST790 and printer files SST789RP/SST789R2/SST790RP absent; report columns cannot be modelled |
| Teacher master not staged | STCMST definition not staged; attribute list inferred from usage (STFNAM/STLNAM/STONAM, STCSTR, STQDAT) |
| Work file layouts partial | WRKSSN/WRKSSNL2 layouts inferred from sort keys and column usage only; WRKDBT is a shared multi-member file whose staged definition is titled "School Debtor Trx File" |
| School authorization check commented out | The SCHUAL chain from the 240212 change is present but commented; only SGM527 is effective |
| Duplicate sort key in report 2 | The driver lists the course name key twice for the report 2 view; the intended second key is probably the course unit name |
| Hardcoded job name | The batch job always runs as SST788JQ regardless of report mix |

---

*End of SST787 ERD (Business View v2.0)*
*Entities and attributes traced to local staged source: SST787CL.CLP, SST787.RPG, SST787FM.DSPF, SST788.RPG, SST788JQ.CLP*
*Document standard: Business View v2 | December 2026*
