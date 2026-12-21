# SMS To Remind Licencee Exam Sched

## Entity Relationship Diagram (Business View)

> **Module:** SMS To Remind Licencee Exam Sched (SST959CL / SST959)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM, SFCSTR, MENUPRF,
> MENUCTL (all read); WRKLBL, WRKLBLL1, WRKFIL (per-session work files,
> written by the unstaged send step); SST959FM (display file, not an entity)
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
| EXAM_SCHEDULE | SXMSDHL3 | Exam date (SETLL positions on the window start date; full key Unable to determine from source code) | The list of scheduled exam sessions; subfile source and filter set (status 'S', date inside the period window, optional exam and centre match) |
| EXAM_CANDIDATE | SXMSDD | Batch number (SETLL/READE by the row's batch) | Candidate rows per exam batch; only rows in status 'S' are counted for the per-row candidate count |
| EXAM_MASTER | SGMEXM (lookup via SGMEXML1) | Exam number | Exam code, name and base number; Cmd 02 lookup, code validation, row fill, detail parameters |
| SCHOOL_MASTER | SFCSTR | School number (3 digits) | Centre existence check, centre name fill, centre filter |
| SMS_BATCH_LIST | WRKLBL (logical WRKLBLL1) | Unable to determine from source code (definition not staged) | Per-candidate SMS batch rows built by SST960 on accept |
| SMS_BATCH_TEXT | WRKFIL | Unable to determine from source code (definition not staged) | Per-recipient message text built by SST960 on accept |
| REMINDER_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection: the first X-marked batch plus the message header fields returned by SST960 |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| USER | MENUPRF | User profile (job user id) | Signed-in user resolved to an internal user number; result unused (dead assignment) |

Note: this module writes no master data file. The only "records" it creates
are the per-session work members of the three SMS work files, and those are
zapped by the controller at the end of every run. The actual content of
those work files is produced by SST960, which is not staged: Unable to
determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "one exam batch holds candidate rows"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "row exam number references the exam master"
    EXAM_SCHEDULE }o--|| SCHOOL_MASTER : "row school number must exist in the school master"
    EXAM_MASTER ||--o| REMINDER_REQUEST : "entered exam code filters the list"
    SCHOOL_MASTER ||--o| REMINDER_REQUEST : "entered centre filters the list"
    USER ||--o| REMINDER_REQUEST : "one request per accepted run"
    MENU_CONTROL ||--o| REMINDER_REQUEST : "control record read once at start"
    REMINDER_REQUEST ||--o{ SMS_BATCH_LIST : "SST960 builds one batch row per candidate"
    REMINDER_REQUEST ||--|| SMS_BATCH_TEXT : "SST960 builds the message text"
    SMS_BATCH_LIST ||--o{ SMS_BATCH_TEXT : "list rows carry the recipient message"

    EXAM_SCHEDULE {
        numeric SCHOOL_NO "SXSSTR 3 0, must exist in SFCSTR"
        date EXAM_DATE "SXSDTE 8 0, year month day"
        char STATUS "SXSSTS, only S rows are listed"
        numeric EXAM_NO "SXEXMN 6 0, matches the entered code when set"
        numeric BATCH_NO "SXSBCH 8 0, returned to the controller on accept"
        time START_TIME "SXSSTI 4 0"
        time END_TIME "SXSETI 4 0"
    }

    EXAM_CANDIDATE {
        numeric BATCH_NO "SETLL and READE key, matches the row batch"
        char STATUS "SXDSTS, only S rows counted"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the entered code and by the row exam"
        string EXAM_NAME "SXMNAM, shown on screen and on each row"
        numeric BASE_NO "SGBNUM 3 0, passed to the detail program"
    }

    SCHOOL_MASTER {
        numeric SCHOOL_NO_PK "chained by the entered centre and by the row school"
        string CENTRE_NAME "SFLOCD 40A, shown beside the centre field"
        string STATION_NAME "SFLOSN 8A, shown on each row"
    }

    SMS_BATCH_LIST {
        string CONTENT "built by SST960, Unable to determine from source code"
    }

    SMS_BATCH_TEXT {
        string CONTENT "built by SST960, Unable to determine from source code"
    }

    REMINDER_REQUEST {
        numeric BATCH_NO "8 0, first X-marked row"
        string MESSAGE_SOURCE "MSGSRC 6A, returned by SST960"
        string MESSAGE_TYPE "MSGTYP 3A, returned by SST960"
        string REFERENCE_SOURCE "REFSRC 1A, returned by SST960"
        numeric SCHOOL_NO "SCH 3 0, returned by SST960"
        string MESSAGE_TEXT_1 "MSGTX1 256A, returned by SST960"
        string MESSAGE_TEXT_2 "MSGTX2 203A, returned by SST960"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }

    USER {
        string USER_PROFILE_PK "job user id, resolved by CHAIN on MENUPRF"
        numeric INTERNAL_USER_NO "MENUSR 5 0, assigned but never used"
    }
```

## 3. Entity Definitions

### 3.1 EXAM_SCHEDULE (SXMSDHL3)

Physical file SXMSDHL3, input, externally described, keyed. The program
positions with SETLL on the window start date (the first day of the entered
period month), so the exam date is the first key part; the remainder of the
key is Unable to determine from source code (definition not staged).
Referenced fields: SXSSTR (school number, 3 0), SXSSTS (schedule status,
1A), SXSDTE (exam date, 8 0, year-month-day), SXSBCH (batch number, 8 0),
SXEXMN (exam number, 6 0), SXSSTI (start time, 4 0), SXSETI (end time, 4 0).
Role: the sole source of the subfile list; a row is listed only when its
school exists in SFCSTR, its status is 'S', its date is on or before the
window end, and it matches the entered exam code and centre when those are
set.

### 3.2 EXAM_CANDIDATE (SXMSDD)

Physical file SXMSDD, input, externally described, keyed. SETLL and READE by
the batch number; each qualifying schedule row counts its candidates with a
SETLL/READE pass, incrementing the count only for rows whose status field
(SXDSTS) is 'S'. Definition Not found: no other fields are referenced by the
staged program.

### 3.3 EXAM_MASTER (SGMEXM / SGMEXML1)

Two access forms of the exam master: the lookup file SGMEXML1 (input,
externally described, keyed; CHAINed by the entered exam code) and the
record SGMEXM (input, externally described, keyed; CHAINed by each row's
exam number during the subfile load). Referenced fields: SXMNUM (exam
number, 6 0), SXMNAM (exam name), SGBNUM (base number, 3 0). The detail
program call additionally passes fields WRTIME, FRDTE, TODTE and ETYPE that
are not explicitly assigned anywhere in the staged member; they are
presumed to be exam master record fields (last populated by the CHAIN), but
their exact source and timing are Unable to determine from source code.
Definitions Not found.

### 3.4 SCHOOL_MASTER (SFCSTR)

Physical file SFCSTR, input, externally described, keyed by the 3-digit
school number. Referenced fields: SFLOCD (centre name, 40A, shown beside the
centre field), SFLOSN (station/centre name, 8A, shown on each subfile row).
Role: existence check for an entered centre, name fill, and the centre
filter in the subfile load (a row whose school has no SFCSTR record is
skipped). Definition Not found.

### 3.5 SMS_BATCH_LIST (WRKLBL / WRKLBLL1)

Per-session work files: the controller adds a freshly allocated member to
WRKLBL (and as the logical member WRKLBLL1) and overrides both to that
member with shared access. The rows are written by the message builder
SST960, which is not staged: the row layout and content are Unable to
determine from source code. The member is zapped by the controller on every
path after creation.

### 3.6 SMS_BATCH_TEXT (WRKFIL)

Per-session work file: the controller adds a freshly allocated member and
overrides it with shared access. Holds the per-recipient message text built
by SST960 (not staged): layout and content Unable to determine from source
code. Zapped by the controller on every path after creation.

### 3.7 REMINDER_REQUEST (no physical file -- logical parameter set)

The accepted selection handed to the send step: the batch number (8 0, the
first X-marked row) plus, returned by SST960, the message header -- message
source (6A), message type (3A), reference source (1A), school number (3 0),
message text 1 (256A) and message text 2 (203A) -- and the build status (2A).
This parameter set is the whole "record" of the module's output side.

### 3.8 MENU_CONTROL (MENUCTL)

Control file read once at start: OPEN, CHAIN on the literal key 1 (miss
indicator 99 never tested), CLOSE. Same-named fields merge into the display
file's control lines. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.9 USER (MENUPRF)

The signed-in job user is CHAINed to the menu profile file: on a hit the
internal user number (MENUSR, 5 0) is stored, on a miss zero is stored. The
stored value is never referenced again anywhere in the staged program (dead
assignment). Available (CTLSRC); definition staged (MENUPRF.pf in
_SUBPROGRAMS).

## 4. Relationship Descriptions

- EXAM_SCHEDULE to EXAM_CANDIDATE (one-to-many): one exam batch holds many
  candidate rows; the per-row candidate count is a live count of the batch's
  candidate rows in status 'S'.
- EXAM_SCHEDULE to EXAM_MASTER (many-to-one): each schedule row's exam
  number references the exam master; a row is filled with the exam code and
  name via CHAIN on the exam master during the subfile load.
- EXAM_SCHEDULE to SCHOOL_MASTER (many-to-one): each schedule row's school
  number must exist in the school master; rows whose school has no master
  record are skipped entirely.
- EXAM_MASTER to REMINDER_REQUEST (one-to-zero-or-one): when an exam code is
  entered, the list is restricted to rows of that exam; the entered code is
  the request's exam filter.
- SCHOOL_MASTER to REMINDER_REQUEST (one-to-zero-or-one): when a centre is
  entered, the list is restricted to rows of that school; the entered
  centre is the request's school filter.
- USER to REMINDER_REQUEST (one-to-zero-or-many): one request per accepted
  run by the signed-in user.
- MENU_CONTROL to REMINDER_REQUEST (one-to-zero-or-one): the control record
  is read once at start of every run.
- REMINDER_REQUEST to SMS_BATCH_LIST (one-to-many): on accept, SST960 builds
  the per-candidate batch rows into the overridden work member (content
  Unable to determine from source code).
- REMINDER_REQUEST to SMS_BATCH_TEXT (one-to-one): SST960 builds the message
  text into the overridden text member.
- SMS_BATCH_LIST to SMS_BATCH_TEXT (one-to-many): the list rows reference the
  recipient message text (structure Unable to determine from source code).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs and reads; no UPDATE, INSERT or DELETE appears anywhere in the
  staged source.
- The only created data are the three per-session work members, and the
  controller guarantees they are zapped on every path after creation
  (cleanup at the END label before the single ENDPGM pair).
- The selection window (first day of the period month to first day plus 30
  days) is the single positioning key for the subfile load; both the screen
  and the list share it.
- The candidate count is always derived at display time (SETLL/READE per
  batch); it is never stored.
- The send step (SST960/SST895) is the only writer to the work files, and
  both programs are outside the staged source: their entity-level effects
  are documented only as far as the controller's call wiring proves.

## 6. Known Gaps and Migration Notes

- File definitions SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM and SFCSTR are not
  staged: field lists beyond the names referenced by this program, and all
  key structures beyond the observed usage, are Unable to determine from
  source code.
- Work file definitions WRKLBL, WRKLBLL1 and WRKFIL are not staged; their
  row layouts are defined by the unstaged SST960.
- SST960, SST895, SXM505 and SXM542 are not staged: the message build, the
  send, the code search and the detail view cannot be documented.
- The detail parameters WRTIME, FRDTE, TODTE and ETYPE are not assigned in
  the staged member; their presumed origin (exam master record fields, last
  CHAINed) is a reading of the code, not a proven fact.
- Exam-period date construction: as staged, the subfields TEMMM (columns
  1-60) and TEMDD (columns 7-80) of the 80-digit date field overlap, so the
  day-01 write overwrites the year-month digits; the identical idiom in the
  working sibling module SFC809 suggests a staging artifact. Migration to
  native IBM i date handling removes the risk entirely.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched); Business View v2 standard |
