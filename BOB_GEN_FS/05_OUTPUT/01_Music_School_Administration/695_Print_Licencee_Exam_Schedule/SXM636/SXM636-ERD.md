# Print Licencee Exam Schedule

## Entity Relationship Diagram (Business View)

> **Module:** Print Licencee Exam Schedule (SXM636CL / SXM636)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH, STCMST, SCHUSR,
> TBLFLD, MENUCTL (all read); SCHUAL (referenced only by commented-out
> code); SXM636FM (display file, not an entity)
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
| EXAM_SCHEDULE | SXMSDH | Examination batch number (8 0; CHAIN, SETLL, SETGT and READ/READP all key on the batch number) | Central entity: one record per examination schedule batch; source of every screen detail; the navigation order for roll-up / roll-down |
| EXAM_MASTER | SGMEXM | Exam number (6 0) | Exam code and name for the schedule; also the source of the Cmd 03 detail parameters (reporting time, from/to dates, base number, exam type) |
| SCHOOL_MASTER | SFCMST | School number (3 0) | Centre name for the schedule row |
| EXAM_ENROLLMENT | SXMENR | Examiner reference number (8 0) | First step of examiner resolution: maps each of the three examiner slots of a schedule to a resource number and a one-character type |
| SATELLITE_TEACHER | SXMTCH | Teacher number (5 0) | Licencee/satellite teacher names (first, last, other); used when the examiner type is '0' |
| TEACHER_MASTER | STCMST | Teacher number (5 0) | Regular teacher names (first, middle/last, last/maiden); used for all other examiner types |
| SCHOOL_USER | SCHUSR | User number (5 0) | Creator and updater names for the schedule audit |
| SCHOOL_USER_AUTH | SCHUAL | (Internal user number, school number) per the commented-out key list | Referenced ONLY by the commented-out per-school authorization check; no live reference in the staged source |
| TABLE_DEFINITION | TBLFLD | (Table name, code) | Description of the schedule status character (table name 'SXSSTS') |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| PRINT_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted batch number handed to the controller, plus the job queue (system option 8228) and the job name SXM637 |

Note: this module writes no master data file. Every staged file reference is
an input file. The only output of a Confirm Print is a submitted batch job
(SXM637 with the batch number); the print program itself is not staged, so
the report it produces is Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "exam number references the exam master"
    EXAM_SCHEDULE }o--|| SCHOOL_MASTER : "school number looks up the centre name"
    EXAM_SCHEDULE ||--o| EXAM_ENROLLMENT : "up to three examiner slots reference enrollment records"
    EXAM_ENROLLMENT }o--o| SATELLITE_TEACHER : "type 0 resources resolve to satellite teachers"
    EXAM_ENROLLMENT }o--o| TEACHER_MASTER : "other types resolve to regular teachers"
    EXAM_SCHEDULE }o--|| SCHOOL_USER : "created by and updated by user numbers"
    SCHOOL_USER ||--o| SCHOOL_USER_AUTH : "disabled per-school authorization key"
    EXAM_SCHEDULE ||--o| PRINT_REQUEST : "confirm print submits the batch number"
    EXAM_SCHEDULE }o--|| TABLE_DEFINITION : "status code described via table SXSSTS"
    MENU_CONTROL ||--o| PRINT_REQUEST : "control record read once at start"

    EXAM_SCHEDULE {
        numeric BATCH_NO "SXSBCH 8 0, primary key, entered on screen"
        numeric SCHOOL_NO "SXSSTR 3 0, centre name from SFCMST"
        date SCHEDULE_DATE "SXSDTE 8 0, year month day, shown dd/mm/yyyy"
        numeric STUDIO_NO "SXSSTD 3 0"
        numeric EXAM_NO "SXEXMN 6 0, exam code and name from SGMEXM"
        char STATUS "SXSSTS 1A, described via TBLFLD table SXSSTS"
        time SESSION_TIMES "SXSSTI, SXSETI, SXEB1S/E, SXELCS/E, SXEB2S/E, 4 0 each"
        numeric EXAMINER_REF_1 "SXEEM1 8 0, plus SXEEM2 and SXEEM3"
        numeric CREATED_BY "SXHCID 5 0, name from SCHUSR"
        numeric UPDATED_BY "SXHUID 5 0, name from SCHUSR"
        date AUDIT_TIMES "SXHCDT, SXHUDT, SXHCTI, SXHUTI"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the schedule exam number"
        string EXAM_CODE "SXMSNM, shown on screen"
        string EXAM_NAME "SXMNAM, shown on screen"
        string DETAIL_PARAMS "reporting time, from/to dates, base number, exam type -- passed to the Cmd 03 detail program"
    }

    SCHOOL_MASTER {
        numeric SCHOOL_NO_PK "chained by the schedule school"
        string CENTRE_NAME "SFFRDS, shown on the Centre / Date row"
    }

    EXAM_ENROLLMENT {
        numeric EXAMINER_REF_PK "chained by SXEEM1/2/3"
        numeric RESOURCE_NO "SXRTNU 5 0, the examiner number"
        char EXAMINER_TYPE "SXETTY 1A, 0 means satellite teacher"
    }

    SATELLITE_TEACHER {
        numeric TEACHER_NO_PK "chained when the examiner type is 0"
        string FIRST_NAME "SXFNAM, assembled by SST508"
        string LAST_NAME "SXLNAM, assembled by SST508"
        string OTHER_NAME "SXONAM, assembled by SST508"
    }

    TEACHER_MASTER {
        numeric TEACHER_NO_PK "chained for all other examiner types"
        string FIRST_NAME "STFNAM, assembled by SST508"
        string LAST_NAME "STLNAM, assembled by SST508"
        string OTHER_NAME "STONAM, assembled by SST508"
    }

    SCHOOL_USER {
        numeric USER_NO_PK "chained by created by and updated by"
        string USER_NAME "SCHNAM, shown on the audit rows"
    }

    SCHOOL_USER_AUTH {
        numeric INTERNAL_USER_NO "first key part of the commented-out key list"
        numeric SCHOOL_NO "second key part of the commented-out key list"
    }

    TABLE_DEFINITION {
        string TABLE_NAME "FLD1 6, fixed literal SXSSTS for statuses"
        string CODE "FLD2 6, the status character"
        string DESCRIPTION "TBLDSC, shown beside the status"
    }

    PRINT_REQUEST {
        numeric BATCH_NO "8 0, returned to the controller on Confirm Print"
        string JOB_QUEUE "name from system option 8228 via MENU16"
        string JOB_NAME "SXM637, submitted via SBMJOB"
    }

    MENU_CONTROL {
        string CONTROL_LINES "same-named fields fill the screen control lines"
    }
```

## 3. Entity Definitions

### 3.1 EXAM_SCHEDULE (SXMSDH)

Physical file SXMSDH, input, externally described, keyed. Every access in the
staged source keys on the examination batch number: CHAIN (existence check
and detail fill), SETLL (roll-up wrap to the first record, keyed on a
zeroed batch number), SETGT (roll-down wrap, keyed on the highest value),
READ/READP (roll-up/roll-down stepping). Referenced fields: SXSBCH (batch
number, 8 0), SXSSTR (school number, 3 0), SXSDTE (schedule date, 8 0,
year-month-day), SXSSTD (studio number, 3 0), SXEXMN (exam number, 6 0),
SXSSTS (schedule status, 1A), SXSSTI/SXSETI (session start/end times, 4 0),
SXEB1S/SXEB1E (tea break 1, 4 0), SXELCS/SXELCE (lunch, 4 0), SXEB2S/SXEB2E
(tea break 2, 4 0), SXEEM1/SXEEM2/SXEEM3 (examiner reference numbers, 8 0),
SXHCID/SXHCTI (created by number, 5 0 / time, 6 0), SXHCDT (created date, 8
0), SXHUID/SXHUTI (updated by number, 5 0 / time, 6 0), SXHUDT (updated
date, 8 0). Definition Not found: beyond the referenced fields the layout
and full key are Unable to determine from source code.

### 3.2 EXAM_MASTER (SGMEXM)

Physical file SGMEXM, input, externally described, keyed. CHAINed by the
schedule's exam number (SXEXMN, copied into a 6 0 numeric) to fill the exam
code (SXMSNM) and name (SXMNAM); on a miss both screen areas are blanked.
The Cmd 03 detail call additionally passes fields for the exam reporting
time, from/to dates, base number and exam type that are not explicitly
assigned anywhere in the staged member; they are presumed to be exam master
record fields (last populated by the CHAIN in the detail-fill pass), but
their exact source and timing are Unable to determine from source code.
Definition Not found.

### 3.3 SCHOOL_MASTER (SFCMST)

Physical file SFCMST, input, externally described, keyed by the 3-digit
school number. CHAINed by the schedule's school number during the detail
fill; on a hit the centre name (SFFRDS, 8A) is shown on the Centre / Date
row, on a miss the centre name is left blank (a miss does not reject the
record -- unlike the sibling module S690, there is no school-existence
filter here). Definition Not found.

### 3.4 EXAM_ENROLLMENT (SXMENR)

Physical file SXMENR, input, externally described, keyed. CHAINed three
times by the schedule's examiner reference numbers (SXEEM1/2/3, 8 0). On a
hit the resource number (SXRTNU, 5 0) and the one-character examiner type
(SXETTY, 1A) are taken; on a miss the examiner number is set to zero and
the type left blank. Definition Not found.

### 3.5 SATELLITE_TEACHER (SXMTCH)

Physical file SXMTCH, input, externally described, keyed by the 5-digit
examiner number. CHAINed when the examiner type is '0'; the three name
fields (SXFNAM first, SXLNAM last, SXONAM other) are passed to the shared
name utility SST508, which assembles them into a 40-character display name.
On a miss the name shows blank. Definition Not found.

### 3.6 TEACHER_MASTER (STCMST)

Physical file STCMST, input, externally described, keyed by the 5-digit
examiner number. CHAINed for every examiner whose type is not '0' (this also
includes slots whose enrollment record was missing, which arrive with
examiner number zero); the three name fields (STFNAM, STLNAM, STONAM) are
passed to SST508 the same way as for satellite teachers. Definition
Available: staged in another module folder
(01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf), confirming
the three name fields used here.

### 3.7 SCHOOL_USER (SCHUSR)

Physical file SCHUSR, input, externally described, keyed by the 5-digit user
number. CHAINed twice: by the schedule's created-by number (SXHCID) and
updated-by number (SXHUID); on a hit the user name (SCHNAM) is shown on the
audit rows, on a miss the name is left blank. Available; definition staged
(SCHUSR.pf in _SUBPROGRAMS), confirming the name field.

### 3.8 SCHOOL_USER_AUTH (SCHUAL)

Referenced only by commented-out code: two disabled blocks each read SETOF
96 / CHAIN SCHUAL with a two-part key list (the internal user number from
the access check, then the schedule's school number) and, on a hit, would
reject with "You are not authorised to access this school." (message 03).
The live key list (internal user number + school number) is still built on
every pass but is never used. No live reference exists in the staged source.
Definition Not found: the key structure is known only from the commented-out
key list; the full layout is Unable to determine from source code.

### 3.9 TABLE_DEFINITION (TBLFLD)

Physical file TBLFLD, input, externally described, keyed. CHAINed with a
two-part key: the table name (FLD1, 6 characters) fixed to the literal
'SXSSTS' (the table for schedule statuses) and the code (FLD2, 6 characters)
set from the schedule status character. On a hit the description (TBLDSC)
is shown beside the status; on a miss the description is blanked. Available;
definition staged (TBLFLD.pf in _SUBPROGRAMS).

### 3.10 MENU_CONTROL (MENUCTL)

Control file read once at start: CHAIN on the literal key 1 (miss indicator
99 never tested). Same-named fields merge into the display file's control
lines (rows 1 and 21). Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.11 PRINT_REQUEST (no physical file -- logical parameter set)

The output side of the module: the batch number (8 0) returned by the screen
program on Confirm Print, converted by the controller to an 8-character
string, and submitted via SBMJOB as the single parameter of the batch print
program SXM637, under job name SXM637, on the job queue named by system
option 8228 (read through MENU16). This parameter set plus the job queue is
the whole "record" of the module's output; the job-status display (MSGJOBQ
for job 'SXM637') is shown afterwards.

## 4. Relationship Descriptions

- EXAM_SCHEDULE to EXAM_MASTER (many-to-one): each schedule's exam number
  references the exam master; the exam code and name are filled by CHAIN
  during the detail pass, and the exam master also supplies the Cmd 03
  detail parameters.
- EXAM_SCHEDULE to SCHOOL_MASTER (many-to-one): each schedule's school
  number looks up the centre name; a missing school record leaves the centre
  name blank but does not reject the schedule.
- EXAM_SCHEDULE to EXAM_ENROLLMENT (one-to-zero-or-many, bounded by 3 in use):
  the schedule carries up to three examiner reference numbers, each CHAINed
  to the enrollment file for the examiner number and type.
- EXAM_ENROLLMENT to SATELLITE_TEACHER (many-to-zero-or-one): when the
  examiner type is '0', the examiner number is CHAINed to the satellite
  teacher file for the name.
- EXAM_ENROLLMENT to TEACHER_MASTER (many-to-zero-or-one): when the examiner
  type is any other value (including a missing enrollment record, which
  arrives with examiner number zero), the examiner number is CHAINed to the
  teacher master for the name.
- EXAM_SCHEDULE to SCHOOL_USER (many-to-one, twice): the created-by and
  updated-by user numbers reference the school user file for the audit names.
- SCHOOL_USER to SCHOOL_USER_AUTH (one-to-many): the internal user number and
  a school number would form the authorization key; the check is
  commented out, so no live relationship is exercised.
- EXAM_SCHEDULE to TABLE_DEFINITION (many-to-one): the schedule status
  character is looked up in table 'SXSSTS' for its description.
- EXAM_SCHEDULE to PRINT_REQUEST (one-to-zero-or-one): a Confirm Print on a
  valid schedule produces the submitted print request.
- MENU_CONTROL to PRINT_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.

## 5. Key Design Notes

- Read-only with respect to all master files: the staged programs only
  CHAIN, SETLL, SETGT, READ and READP; no UPDATE, INSERT or DELETE appears
  anywhere in the staged source.
- The examination batch number is the single access key of the module: the
  screen entry, the existence check, the detail fill and the navigation all
  key on it, and it is the only parameter of the submitted print job.
- Examiner resolution is two-level and type-driven (enrollment first, then
  the satellite teacher or the regular teacher master by the type character);
  the same pattern is repeated three times, once per examiner slot.
- The per-school authorization entity (SCHUAL) is part of the design but
  disabled in code: the key is still built, the chain and the rejection
  message are commented out (see BR-015 in the Business Rules Wiki).
- The status character is presented with a description from the shared code
  table (TBLFLD, table 'SXSSTS'), so the business meaning of a status is
  data-driven, not coded.
- The only output of the module is an asynchronous batch job; the job queue
  is configuration-driven (system option 8228), so the print destination is
  an environment property, not a program property.

## 6. Known Gaps and Migration Notes

- File definitions SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH and SCHUAL are not
  staged: field lists beyond the names referenced by this program, and all
  key structures beyond the observed usage, are Unable to determine from
  source code.
- SXM637 (the batch print program), SXM558 (the batch search) and SXM542 (the
  detail view) are not staged: the report, the search screen and the detail
  screen cannot be documented.
- The Cmd 03 detail parameters (exam reporting time, from/to dates, base
  number, exam type) are not assigned in the staged member; their presumed
  origin (exam master record fields, last CHAINed) is a reading of the code,
  not a proven fact.
- The per-school authorization check (SCHUAL) is commented out in both
  places; whether the live system still enforces a school restriction
  elsewhere is Unable to determine from source code. Migration to any new
  design must decide explicitly whether the restriction is kept (the message
  text already exists for it).
- The job queue name comes from system option 8228 with no validation in the
  controller; migration should validate the option result and confirm the
  submission.
- Copy-paste defect in the examiner fill: the second examiner slot's
  satellite-teacher name branch writes the name into the first slot's name
  field, leaving the second slot's name area stale; the regular-teacher
  branch of the second slot is unaffected (Complete Functional
  Specification, Technical Observations).

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule); Business View v2 standard |
