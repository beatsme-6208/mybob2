# Lic/Sat Pre-Exam Preparation Rpt

## Entity Relationship Diagram (Business View)

> **Module:** Lic/Sat Pre-Exam Preparation Rpt (SFC805CL / SFC805)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SCHUALL1, SFCMST, SFRUAL, SXMEAPL2, SGMEXML1, MENUCTL
> (all read); SFC805JQ (the batch report generator, output not staged);
> SFC805FM (display file, not an entity)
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
| FRANCHISE_SCHOOL | SCHUALL1 | Institution number (SETLL positions on the institution number from the access check) | The signed-in institution's school records; a franchise flag and a school code (150) gate whether the report-type selection is shown |
| FRANCHISE_MASTER | SFCMST | Centre number (3 digits) | Exam-centre existence check and centre-name fill |
| FRANCHISE_AUTHORIZATION | SFRUAL | (Institution number, centre number) | Authorizes the user's institution to the entered exam centre |
| EXAM_APPLICATION | SXMEAPL2 | (Centre number, period) | Candidate-existence check for the chosen centre and period |
| EXAM_MASTER | SGMEXML1 | Exam code | Exam code, number and name; Cmd 03 lookup and code validation |
| REPORT_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection: institution, centre, period, exam number and report type, handed to the batch job |
| REPORT_OUTPUT | (SFC805JQ spooled report) | n/a | The generated pre-exam preparation report; produced by the unstaged batch job |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |

Note: this module writes no master data file from the staged members. The only
staged side effect is the submission of the batch job SFC805JQ; the report it
produces (REPORT_OUTPUT) is outside the staged source: Unable to determine
from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE_SCHOOL ||--o| FRANCHISE_MASTER : "the scanned franchise school matches a centre in the master"
    FRANCHISE_MASTER }o--|| FRANCHISE_AUTHORIZATION : "a centre is authorized for an institution"
    FRANCHISE_MASTER ||--o{ EXAM_APPLICATION : "one centre holds examination applications per period"
    EXAM_MASTER ||--o| REPORT_REQUEST : "the entered exam code filters the report"
    FRANCHISE_MASTER ||--o| REPORT_REQUEST : "the entered centre scopes the report"
    EXAM_APPLICATION ||--o| REPORT_REQUEST : "a candidate must exist for the centre and period"
    MENU_CONTROL ||--o| REPORT_REQUEST : "control record read once at start"
    REPORT_REQUEST ||--|| REPORT_OUTPUT : "SFC805JQ produces the report for the chosen criteria"

    FRANCHISE_SCHOOL {
        numeric INSTITUTION_NO "INNUMB 5 0, the signed-in institution from SGM580"
        char FRANCHISE_FLAG "SCHDFS, must be Y for the gate"
        numeric SCHOOL_CODE "STRNUM, must equal 150 for the gate"
    }

    FRANCHISE_MASTER {
        numeric CENTRE_NO_PK "STRNO 3 0, the exam centre"
        string CENTRE_NAME "SFFRDS, shown beside the centre field"
    }

    FRANCHISE_AUTHORIZATION {
        numeric INSTITUTION_NO "INNUMB, part of the authorization key"
        numeric CENTRE_NO "STRNO, part of the authorization key"
    }

    EXAM_APPLICATION {
        numeric CENTRE_NO "STRNO, part of the key"
        numeric PERIOD "6 0, part of the key"
    }

    EXAM_MASTER {
        string EXAM_CODE_PK "EXAM 8A, the entered exam code"
        numeric EXAM_NO "SXMNUM 6 0, returned to the controller"
        string EXAM_NAME "SXMNAM, shown on screen"
    }

    REPORT_REQUEST {
        numeric INSTITUTION_NO "INNUMB 5 0"
        numeric CENTRE_NO "STRNO 3 0, zero means all exam centres"
        numeric PERIOD "6 0, YYYYMM"
        numeric EXAM_NO "EXMNUM 6 0"
        char REPORT_TYPE "1 by candidates, 2 by teachers, 3 both"
    }

    REPORT_OUTPUT {
        string CONTENT "produced by SFC805JQ, Unable to determine from source code"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }
```

## 3. Entity Definitions

### 3.1 FRANCHISE_SCHOOL (SCHUALL1)

Logical file SCHUALL1, input, externally described, keyed. The program
positions with SETLL on the institution number (the 5-digit institution number
returned by the access check) and reads forward; per record it tests the
franchise flag (SCHDFS) for 'Y' and the school code (STRNUM) for 150.
Referenced fields: the institution-number key, SCHDFS (franchise flag, 1A),
STRNUM (school code, compared to 150). Role: the franchise gate that decides
whether the report-type selection options are displayed. Definition staged
(SCHUALL1.lf in _SUBPROGRAMS); the full key and remaining fields are Unable to
determine from source code.

### 3.2 FRANCHISE_MASTER (SFCMST)

Physical file SFCMST, input, externally described, keyed by the 3-digit centre
number. Referenced fields: STRNO (centre number, 3 0, the key), SFFRDS
(franchise description / centre name, shown beside the centre field). Role:
existence check for an entered exam centre (both for a keyed centre and for a
centre returned by Cmd 02) and the centre-name fill. Definition Not found.

### 3.3 FRANCHISE_AUTHORIZATION (SFRUAL)

Physical file SFRUAL, input, externally described, keyed by the (institution
number, centre number) pair. The program CHAINs on this two-part key only when
an exam centre has been entered; a miss means the user's institution is not
authorized for that centre. Definition Not found: no other fields are
referenced by the staged program.

### 3.4 EXAM_APPLICATION (SXMEAPL2)

Physical file SXMEAPL2, input, externally described, keyed by (centre number,
period). Referenced fields: STRNO (centre number, 3 0) and PERIOD (6 0), which
form the two-part key used by SETLL/READE. Role: the candidate-existence check
-- when both a centre and a period are supplied, at least one record must
exist for that key. Definition Not found.

### 3.5 EXAM_MASTER (SGMEXML1)

Lookup file SGMEXML1, input, externally described, keyed by the exam code.
The program CHAINs on the entered exam code at Cmd 03 time and again at
validation time; on a hit the exam number (SXMNUM, 6 0) and exam name (SXMNAM)
are read. Role: Cmd 03 lookup and the exam-code validation. Definition Not
found.

### 3.6 REPORT_REQUEST (no physical file -- logical parameter set)

The accepted selection handed to the batch job: the institution number
(5 0, from the access check), the exam centre (3 0, zero meaning all exam
centres), the examination period (6 0, YYYYMM), the exam number (6 0) and the
report type (1 = by candidates, 2 = by teachers, 3 = both). This parameter set
is the whole "record" of the module's request side; the controller converts the
numeric values to character form before submitting the job.

### 3.7 REPORT_OUTPUT (SFC805JQ spooled report)

The pre-exam preparation report produced by the batch job SFC805JQ for the
chosen criteria. SFC805JQ is not staged: the report's content, filters, layout
and spool destination are Unable to determine from source code. The staged
evidence for the output is the SBMJOB submission and the MSGJOBQ announcement
for the job name 'SFC805JQ'.

### 3.8 MENU_CONTROL (MENUCTL)

Control file read once at start: CHAIN under the literal key 1 (miss indicator
99 never tested). Same-named fields merge into the display file's control
lines (rows 1 and 22). Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

## 4. Relationship Descriptions

- FRANCHISE_SCHOOL to FRANCHISE_MASTER (one-to-zero-or-one): the franchise
  scan reads the institution's school records; a franchise school corresponds
  to a centre in the franchise master.
- FRANCHISE_MASTER to FRANCHISE_AUTHORIZATION (many-to-one): a centre is
  authorized for a given institution; the authorization record is keyed by the
  (institution, centre) pair.
- FRANCHISE_MASTER to EXAM_APPLICATION (one-to-many): one centre holds many
  examination-application records, one per period.
- EXAM_MASTER to REPORT_REQUEST (one-to-zero-or-one): the entered exam code is
  the request's exam filter and must exist in the exam master.
- FRANCHISE_MASTER to REPORT_REQUEST (one-to-zero-or-one): the entered centre
  scopes the report; blank means all centres.
- EXAM_APPLICATION to REPORT_REQUEST (one-to-zero-or-one): when a centre and
  period are supplied, a candidate record must exist for that key.
- MENU_CONTROL to REPORT_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.
- REPORT_REQUEST to REPORT_OUTPUT (one-to-one): on accept, SFC805JQ produces
  the report for the chosen criteria (content Unable to determine from source
  code).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs, SETLLs and READs; no UPDATE, INSERT or DELETE appears anywhere in
  the staged source.
- The only staged side effect is the submission of the batch job SFC805JQ (and
  the MSGJOBQ announcement); the report itself is produced outside the staged
  source.
- The exam centre is optional: a blank centre (zero) means all exam centres and
  skips both the authorization check and the candidate-existence check.
- The report type (1, 2 or 3) is derived from the two X-selection options on
  accept; it is the only value the screen contributes to the report content
  alongside the institution, centre, period and exam number.
- The franchise gate (SCHUALL1 flag 'Y' and code 150) is a display-level gate:
  it decides whether the report-type selection options are visible, not whether
  the report can be submitted.

## 6. Known Gaps and Migration Notes

- File definitions SFCMST, SFRUAL, SXMEAPL2 and SGMEXML1 are not staged: field
  lists beyond the names referenced by this program, and all key structures
  beyond the observed usage, are Unable to determine from source code.
- SCHUALL1's staged definition is a logical file (SCHUALL1.lf); the underlying
  physical file and the meaning of the franchise flag (SCHDFS) and the school
  code (STRNUM = 150) are not stated in the staged source.
- SFC805JQ (the report generator) and SXM505 (the exam-code search) are not
  staged: the report content and the search screen cannot be documented.
- Exam-period date construction: as staged, the subfields TEMMM (columns 1-60)
  and TEMDD (columns 7-80) of the 80-digit date field overlap, so the day-01
  write overwrites the year-month digits; the identical idiom in the working
  sibling module SST959 suggests a staging artifact. Migration to native IBM i
  date handling removes the risk entirely.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt); Business View v2 standard |

---
