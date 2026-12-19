# Retention To Extension By End Mth
## Entity Relationship Diagram (Business View)

> **Module:** Retention To Extension By End Mth (SST820CL / SST820 / SST821JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCUL1, STCMST, MENUPRF, MENUCTL, SCHUAL, SGMCLS, WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN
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

Six reference/authorisation files, two selection work files, and five extraction/
aggregation work files are involved in the SST820 module. The batch filters the
**Class Master** to classes whose ACTUAL END date (SCLAED) falls between day 01 of
the From month and day 31 of the To month, then delegates the class/student
extraction to SST781 (not staged) into the **Class Extraction** (WRKDBT) and its
companion set (WRKDBA, WRKPST, WRKSCN, WRKEAN), and delegates the
retention-to-extension aggregation to SST778 (not staged) into the **Aggregation
Work** file (WRKSSN). The staged WRKDBT layout is a student-level record (store,
class, teacher, student number, course base, item from/to months, course unit),
consistent with a per-student extraction. The print programs read the
aggregation file (and, for the second part of report 2, the class extraction file)
through sorted OPNQRYF views built by the driver. The **School Selection** (WRKDLC)
and **Course Selection** (WRKDPT) work files carry the user's selection (or, when
blank, the all-authorised-schools / all-course-units set) between the screen
program and the batch.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in the all-authorised-schools write |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; looped for the all-units write |
| Teacher Master | STCMST | Read (screen) | Keyed-teacher validation and name resolution (ARR004) |
| User Profile Preference | MENUPRF | Read (screen) | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read (screen) | Screen header/footer text |
| School Authorization | SCHUAL | (commented-out use) | Sales team/staff store scope (280212 change); not effective in staged source |
| Class Master | SGMCLS | Read (batch) | OPNQRYF filter: class actual END date between From date 01 and To date 31 |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or all-authorised) schools for the run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or all) course units for the run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class/student set (staged student-level layout); re-read for the report 2 part 2 view |
| Companion Extraction Set | WRKDBA | Read-write (per-run member) | Companion work file of the extraction; populated by SST781 (not staged) |
| Aggregation Work | WRKSSN | Read-write (per-run member) | Aggregation rows written by SST778 (not staged); sorted keys SSNSCT/SSNTCH/SSNCMM/SSNCNM/SSNUSM/SSNSTR/SSNCLN used by the driver |
| Position Work | WRKPST | Read-write (per-run member) | Work file of the SST778 family; purpose Unable to determine from source code (not staged) |
| Class List Work | WRKSCN | Read-write (per-run member) | Work file of the SST778 family; purpose Unable to determine from source code (not staged) |
| End Work | WRKEAN | Read-write (per-run member) | Work file of the SST778 family; purpose Unable to determine from source code (not staged) |
| Logical Members | WRKDBTL3 / WRKPSTL1 / WRKSCNL1 / WRKEANL4 | Read (per-run member, logical) | Logical members over the four work files, created for the report 2 print programs |
| Query Views | WRKSSN1 / WRKSSN2 / WRKDBT2 | Read (run time) | OPNQRYF views: detail (report 1), summary (report 2 part 1), student detail (report 2 part 2) |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_UNIT_LOOKUP }o--o{ CLASS_EXTRACTION : "course unit of extracted rows"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_MASTER ||--o{ COMPANION_EXTRACT : "companion set"
    CLASS_EXTRACTION ||--o{ AGGREGATION_WORK : "aggregated into"
    TEACHER_MASTER ||--o{ CLASS_EXTRACTION : "teacher of rows"
    AGGREGATION_WORK ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    CLASS_EXTRACTION ||--o{ EXTRACTION_VIEW : "viewed sorted as"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_SELECTION : "authorises schools"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_LOOKUP : "references"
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

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** teacher number (key), STFNAM/STLNAM/STONAM
(name parts used by ARR004). Definition not staged.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used by the SGM527 school authorization checks. Staged definition: MENUPRF.pf.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Staged
definition: MENUCTL.pf.

### SCHOOL_AUTHORIZATION (physical file SCHUAL)

**Business Purpose:** Sales team/staff store-scope table introduced by the 280212
change. The F-spec and the chain statements referencing it are COMMENTED OUT in the
staged source, so the effective school scope is set by SGM527 alone. Staged
definition: SCHUAL.pf.

### CLASS_MASTER (physical file SGMCLS)

**Business Purpose:** Register of classes. The batch filters it with
`(SCLAED *GE <From date 01>) *AND (SCLAED *LE <To date 31>)` -- classes that
ACTUALLY ENDED within the period (the module's period bound). Staged definition:
SGMCLS.pf.

**Attributes proven by staged usage:** SCLAED (class actual end date, used in the
filter), SCLASD (class actual commencement date, mapped into the query view for the
extraction program). The rest of the record is processed by SST781 (not staged).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run member carrying the selected school set: the single
keyed school, the multi-selected set (SST632), or, when blank, the looped set of
all schools authorised for the user (SGM527). Staged definition: WRKDLC.pf.
Read by the batch extraction (SST781, not staged).

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run member carrying the selected course-unit set: the
single keyed unit (resolved through SGMCCUL1), the multi-selected set (SST633), or,
when blank, the full course-unit register. Staged definition: WRKDPT.pf. Read by
the batch extraction (SST781, not staged).

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run member carrying the extracted class/student set. The
staged layout (shared multi-member file, member header "School Debtor Trx File") is
student-level: one record per store/class/teacher/student. Re-read by the driver
for the report 2 part 2 view (WRKDBT2). Staged definition: WRKDBT.pf.

**Attributes proven by staged layout and usage:** WTRNUM (store number), WCLNUM
(class number), WCJTCH (teacher number), WSNUMB (student number), WSMCSD (student
start date), WSMCED (student end date), WSTELH/WSTELF (home/office tel number),
WITEMN (payment item code; carried as the course-unit dimension in the driver's
sort), WGBNUM (course base number), WFYYMM (item YYYYMM from), WTYYMM (item YYYYMM
to), WITAMT/WITGST/WAINVA (item amount/GST/term advance invoice), W00AMT..W181MT
(aged amount bands), WSTYPE (student type); key WCLNUM + WSNUMB + WSTYPE. The exact population rules are written by SST781 (not
staged).

### COMPANION_EXTRACT (physical file WRKDBA)

**Business Purpose:** Companion work file of the extraction set; cleared (CLRPFM)
and zeroed by the driver, populated/consumed by SST781/SST778. Definition not
staged; contents Unable to determine from source code.

### AGGREGATION_WORK (physical file WRKSSN)

**Business Purpose:** Aggregation rows written by SST778 (not staged); the rows are
sorted by the driver into two OPNQRYF views for the two report parts.

**Attributes proven by staged usage (sort keys only):** SSNSCT (school), SSNTCH
(teacher), SSNCMM (class commencement month), SSNCNM (course number), SSNUSM (course
unit name), SSNSTR (store), SSNCLN (class number). Full record layout not staged.

### POSITION_WORK (physical file WRKPST)

**Business Purpose:** Work file of the SST778 family; cleared (CLRPFM) and zeroed
by the driver, with a logical member (WRKPSTL1) created for the report 2 print
programs. Definition not staged; contents Unable to determine from source code.

### CLASS_LIST_WORK (physical file WRKSCN)

**Business Purpose:** Work file of the SST778 family; created and zeroed by the
driver, with a logical member (WRKSCNL1) created for the report 2 print programs.
Definition not staged; contents Unable to determine from source code.

### END_WORK (physical file WRKEAN)

**Business Purpose:** Work file of the SST778 family; created and zeroed by the
driver, with a logical member (WRKEANL4) created for the report 2 print programs.
Definition not staged; contents Unable to determine from source code.

### LOGICAL_MEMBERS (WRKDBTL3 / WRKPSTL1 / WRKSCNL1 / WRKEANL4)

**Business Purpose:** Logical members over the four per-run work files, created by
the driver (ADDLFMBR) immediately before report 2 is printed; the print programs
SST782/SST823 read the ordered data through them. Definitions not staged.

### QUERY_VIEWS (WRKSSN1 / WRKSSN2 / WRKDBT2)

**Business Purpose:** OPNQRYF views built at run time for the print programs:
WRKSSN1 over the aggregation file keyed (SSNSCT)(SSNTCH)(SSNCMM)(SSNUSM)(SSNSTR)
(SSNCLN) for the detail report (report 1); WRKSSN2 over the aggregation file keyed
(SSNSCT)(SSNTCH)(SSNCMM)(SSNCNM)(SSNUSM)(SSNSTR)(SSNCLN) for the summary report
(report 2 part 1); WRKDBT2 over the class extraction file keyed (WGBNUM)(WCJTCH)
(WFYYMM)(WTYYMM)(WITEMN)(WTRNUM)(WCLNUM)(WSNUMB) for report 2 part 2.

---

## 4. Relationship Descriptions

- **SCHOOL_MASTER hosts CLASS_MASTER:** each class belongs to one school (store);
  the batch's per-run school set (WRKDLC) is built from schools the user is
  authorised for.
- **COURSE_UNIT_LOOKUP references CLASS_EXTRACTION:** the extracted rows carry the
  course unit number (WITEMN) resolved from the course-unit selection (WRKDPT).
- **CLASS_MASTER is extracted into CLASS_EXTRACTION:** the OPNQRYF view over
  SGMCLS (class actual end date within the period) is the input of SST781, which
  writes the per-run WRKDBT member.
- **CLASS_EXTRACTION is aggregated into AGGREGATION_WORK:** SST778 (not staged)
  reads the extraction set and writes the aggregation rows consumed by the reports.
- **TEACHER_MASTER is referenced by CLASS_EXTRACTION:** the extracted rows carry
  the teacher number (WCJTCH); when a teacher was requested on screen it is passed
  to the extraction as a parameter.
- **AGGREGATION_WORK is viewed sorted as QUERY_VIEWS:** two OPNQRYF orderings feed
  the two report parts; **CLASS_EXTRACTION is viewed sorted as WRKDBT2** for the
  second part of report 2.
- **USER_PROFILE_PREFERENCE authorises SCHOOL_SELECTION:** the internal user number
  drives the SGM527 checks that build/validate the school set.

---

## 5. Key Design Notes

- The module's period bound is the class ACTUAL END date (SCLAED), not the
  commencement date -- this distinguishes the "By End Mth" variant from the
  commencement-month sibling modules.
- The driver's only direct data logic is the OPNQRYF filter; extraction (SST781)
  and aggregation (SST778) are shared SST777-family programs and are not staged, so
  the entity relationships inside the batch are documented only as far as the
  driver's file operations prove them.
- WRKDBT is a shared multi-member work file; its staged layout is exactly the
  student-level layout used by this module (the 08/06/2011 note records an added
  StudentType field).
- Per-run members are created, cleared, and zeroed in the driver (ADDMBR/CLRPFM/
  ZAPMBR lifecycle); nothing persists between runs.

---

## 6. Known Gaps and Migration Notes

- **Core batch not staged:** SST781 (extraction), SST778 (aggregation), SST822
  (report 1), SST782/SST823 (report 2) are not staged; the counting rules and the
  roles of WRKDBA/WRKPST/WRKSCN/WRKEAN are Unable to determine from source code.
- **File definitions not staged:** STCMST, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN
  (and the four logical members / three query views) have no staged definitions;
  attributes are documented from usage (sort keys and driver operations) only.
- **No printer files referenced:** the staged driver contains no OVRPRTF
  statements; print destinations are Unable to determine from source code.
- **Shared files and programs:** WRKDBT/WRKSSN and the SST777-family programs are
  shared with sibling modules; changes in one module affect all.
- Migration note: replace the per-run multi-member work files with a transaction
  scope keyed by job id, and make the OPNQRYF views explicit queries so the
  ordering of the report data is visible and testable.
