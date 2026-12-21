# SMS To Cancel Exam Schedule

## Entity Relationship Diagram (Business View)

> **Module:** SMS To Cancel Exam Schedule (SST593CL / SST593)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (module source, staged); BIBASSRC/CTLSRC
> (shared utilities, as applicable)
> **Physical Files:** SXMSDHL3, SXMSDD, SXMEAP, SGMEXML1, SGMEXM, SFCSTR,
> MENUPRF, MENUCTL (all read); WRKLBL, WRKLBLL1, WRKFIL (per-session work
> files, written by the unstaged build step); SST593FM (display file, not an
> entity)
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
| EXAM_SCHEDULE | SXMSDHL3 | Exam date (SETLL positions on the window start date; full key Unable to determine from source code) | The list of scheduled exam sessions; subfile source and filter set (centre exists, centre status not 'C', date inside the period window, optional exam code and centre match, at least one active candidate) |
| EXAM_CANDIDATE | SXMSDD | Batch number (SETLL/READE by the row's batch) | Candidate rows per exam batch; rows in status 'C' with an application in status 'A' or 'S' form the per-row candidate count |
| EXAM_CANDIDATE_APPLICATION | SXMEAP | Application number (chained by the candidate row's application number) | Candidate exam application status; 'A' or 'S' rows are the ones counted |
| EXAM_MASTER | SGMEXM (lookup via SGMEXML1) | Exam code (chained by the entered code and by the row exam number) | Exam code, name and base number; Cmd 02 lookup, code validation, row fill, detail parameters |
| EXAM_CENTRE | SFCSTR | Centre number (3 digits; same physical file the sibling module S690 documents as SCHOOL_MASTER) | Centre existence check, centre name fill, centre filter, centre status test |
| SMS_BATCH_LIST | WRKLBL (logical WRKLBLL1) | Unable to determine from source code (definition not staged) | Per-candidate SMS batch rows built by SST594 on accept |
| SMS_BATCH_TEXT | WRKFIL | Unable to determine from source code (definition not staged) | Per-recipient message text built by SST594 on accept |
| CANCEL_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection: the first X-marked batch plus the message header fields returned by SST594 |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| USER | MENUPRF | User profile (job user id) | Signed-in user resolved to an internal user number; result unused (dead assignment) |

Note: this module writes no master data file. The only "records" it creates
are the per-session work members of the three SMS work files, and those are
zapped by the controller at the end of every run. The actual content of
those work files is produced by SST594, which is not staged: Unable to
determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "one exam batch holds candidate rows"
    EXAM_CANDIDATE ||--o| EXAM_CANDIDATE_APPLICATION : "candidate row references its application"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "row exam code references the exam master"
    EXAM_SCHEDULE }o--|| EXAM_CENTRE : "row centre must exist in the centre master"
    EXAM_MASTER ||--o| CANCEL_REQUEST : "entered exam code filters the list"
    EXAM_CENTRE ||--o| CANCEL_REQUEST : "entered centre filters the list"
    USER ||--o| CANCEL_REQUEST : "one request per accepted run"
    MENU_CONTROL ||--o| CANCEL_REQUEST : "control record read once at start"
    CANCEL_REQUEST ||--o{ SMS_BATCH_LIST : "SST594 builds the batch rows for the accepted batch"
    CANCEL_REQUEST ||--|| SMS_BATCH_TEXT : "SST594 builds the message text"
    SMS_BATCH_LIST ||--o{ SMS_BATCH_TEXT : "list rows carry the recipient message"

    EXAM_SCHEDULE {
        numeric CENTRE_NO "SXSSTR 3 0, must exist in SFCSTR"
        date EXAM_DATE "SXSDTE 8 0, year month day, inside the period window"
        char CENTRE_STATUS "SXSSTS, rows with status C are skipped"
        numeric EXAM_NO "SXEXMN 6 0, matches the entered code when set"
        numeric BATCH_NO "SXSBCH 8 0, returned to the controller on accept"
        time START_TIME "SXSSTI 4 0"
        time END_TIME "SXSETI 4 0"
    }

    EXAM_CANDIDATE {
        numeric BATCH_NO "SETLL and READE key, matches the row batch"
        char CANDIDATE_STATUS "SXDSTS, only C rows are counted"
        numeric APPLICATION_NO "SXDAP#, chained into the application file"
    }

    EXAM_CANDIDATE_APPLICATION {
        numeric APPLICATION_NO_PK "chained by the candidate row"
        char APPLICATION_STATUS "SXESTS, A or S rows are counted"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the entered code and by the row exam number"
        string EXAM_NAME "SXMNAM, shown on screen and on each row"
        numeric BASE_NO "SGBNUM 3 0, passed to the detail program"
    }

    EXAM_CENTRE {
        numeric CENTRE_NO_PK "chained by the entered centre and by the row centre"
        char CENTRE_STATUS "SFSSTS, C rows are excluded from the list"
        string CENTRE_NAME "SFLOCD 40A, shown beside the centre field"
        string STATION_NAME "SFLOSN 8A, shown on each row"
    }

    SMS_BATCH_LIST {
        string CONTENT "built by SST594, Unable to determine from source code"
    }

    SMS_BATCH_TEXT {
        string CONTENT "built by SST594, Unable to determine from source code"
    }

    CANCEL_REQUEST {
        numeric BATCH_NO "8 0, first X-marked row"
        string MESSAGE_SOURCE "MSGSRC 6A, returned by SST594"
        string MESSAGE_TYPE "MSGTYP 3A, returned by SST594"
        string REFERENCE_SOURCE "REFSRC 1A, returned by SST594"
        numeric SCHOOL_NO "SCH 3 0, from the access check, passed on"
        string MESSAGE_TEXT_1 "MSGTX1 256A, returned by SST594"
        string MESSAGE_TEXT_2 "MSGTX2 203A, returned by SST594"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }

    USER {
        string USER_PROFILE_PK "job user id, resolved by CHAIN on MENUPRF"
        numeric INTERNAL_USER_NO "MENUSR plus 50 on a profile miss, assigned but never used"
    }
```

## 3. Entity Definitions

Types below are "as displayed/used" by the staged program (DSPF field sizes
and RPG PARM lengths). The full record layouts of the physical files are
Unable to determine from source code (no file DDS staged for any of them).

### 3.1 Exam Schedule (SXMSDHL3)

| Field | Type | Business meaning |
|---|---|---|
| EXAM_DATE | 8-digit date (YMD) | Exam date of the session; SETLL start key and window-end filter |
| CENTRE_NO | numeric (3 digits) | Exam centre of the session; must exist in the centre master |
| CENTRE_STATUS | character | Centre status; 'C' rows are skipped from the list (meaning: Unable to determine from source code) |
| EXAM_NO | numeric (6 digits) | Exam code of the session; matched against the entered exam code when set |
| BATCH_NO | numeric (8 digits) | Exam batch number; the returned selection on accept |
| START_TIME / END_TIME | 4-digit time | Session start and end times, shown on each row |

### 3.2 Exam Candidate (SXMSDD)

| Field | Type | Business meaning |
|---|---|---|
| BATCH_NO | numeric (8 digits) | Batch the candidate row belongs to (SETLL/READE key) |
| CANDIDATE_STATUS | character | Candidate status; only 'C' rows enter the count (meaning: Unable to determine from source code) |
| APPLICATION_NO | numeric | The candidate's exam application number; chained into the application file |

### 3.3 Exam Candidate Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| APPLICATION_NO | numeric (key) | Exam application number |
| APPLICATION_STATUS | character | Application status; 'A' or 'S' are the statuses counted as active candidates (meaning: Unable to determine from source code) |

### 3.4 Exam Master (SGMEXM, lookup via SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| EXAM_NO | numeric (key) | Exam code; chained by the entered code (validation) and by each row's exam number (name fill) |
| EXAM_NAME | character | Exam name; shown on the screen and on each row |
| BASE_NO | numeric (3 digits) | School/base number of the exam; carried to the detail program |

### 3.5 Exam Centre (SFCSTR)

| Field | Type | Business meaning |
|---|---|---|
| CENTRE_NO | numeric (3 digits, key) | Exam centre; chained by the entered centre (validation) and by each row's centre (name and status fill) |
| CENTRE_STATUS | character | Centre status; 'C' rows are excluded from the list (meaning: Unable to determine from source code) |
| CENTRE_NAME | character (40) | Centre name; shown beside the centre field |
| STATION_NAME | character (8) | Short station name; shown on each row |

### 3.6 SMS Batch List (WRKLBL, logical WRKLBLL1) and 3.7 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| (content) | Unable to determine from source code | Built by the unstaged program SST594 for the accepted batch; the controller only overrides the files to a private member and deletes them afterwards |

### 3.8 Cancel Request (logical parameter set, no physical file)

| Field | Type | Business meaning |
|---|---|---|
| BATCH_NO | numeric (8 digits) | First X-marked batch, returned by the screen program to the controller |
| MESSAGE_SOURCE / MESSAGE_TYPE / REFERENCE_SOURCE | character (6/3/1) | Message header fields returned by SST594 |
| SCHOOL_NO | numeric (3 digits) | School number from the access check; passed to the build and send steps |
| MESSAGE_TEXT_1 / MESSAGE_TEXT_2 | character (256/203) | Message text fields returned by SST594 |

### 3.9 Menu Control (MENUCTL) and 3.10 User (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE (MENUCTL) | same-named fields | Fills the screen control lines (menu name, date, time); chained once at start, miss indicator not tested |
| USER_PROFILE (MENUPRF) | job user id (10 characters, from the job description space) | Chained on the signed-in user |
| INTERNAL_USER_NO | numeric (5 digits) | Menu user number plus 50 on a profile miss, zero on a hit; never used afterwards (dead assignment) |

## 4. Relationship Descriptions

1. **EXAM_SCHEDULE to EXAM_CANDIDATE (1:N):** the candidate rows of a batch are
   located by a SETLL/READ on the batch number; the module stops reading at
   the first row of the next batch.
2. **EXAM_CANDIDATE to EXAM_CANDIDATE_APPLICATION (1:0..1):** each counted
   candidate row carries an application number that is chained into the
   application file; a missing application row simply does not count.
3. **EXAM_SCHEDULE to EXAM_MASTER (N:1):** the row's exam number is chained
   into the exam master to display the exam code and name; the entered exam
   code is validated the same way.
4. **EXAM_SCHEDULE to EXAM_CENTRE (N:1):** the row's centre is chained into
   the centre master for the name, the station name and the status test; the
   entered centre is validated the same way.
5. **CANCEL_REQUEST to SMS_BATCH_LIST / SMS_BATCH_TEXT (1:N / 1:1):** the
   accepted batch drives the build performed by SST594 into the two work
   files; the exact content and granularity are Unable to determine from
   source code.
6. **USER / MENU_CONTROL to CANCEL_REQUEST:** read once per run; neither has
   a gate effect on the selection itself (access gating happens in the
   controller via SGM580, outside these entities).

## 5. Key Design Notes

- **Candidate-counted listing:** unlike the sibling module S690 (which lists
  every row in status 'S' of the schedule file), S691 counts, per batch, the
  candidate rows in status 'C' whose application status is 'A' or 'S', and
  displays a batch only when that count is greater than zero. This is the
  main data-model difference from S690: it opens the additional file SXMEAP.
- **Centre status filter direction:** S691 skips schedule rows whose centre
  status is 'C' (keep all others); the sibling S690 (SST959) keeps only rows
  in status 'S'. The business meaning of the status letters is not
  documented in the staged source: Unable to determine from source code.
- **Work-file pattern:** the per-session member (from MBRGET) is added to
  three files (WRKLBL as a logical member WRKLBLL1 plus WRKFIL), overridden
  with shared access, and zapped at the end -- the standard family pattern
  for handing a message batch to the shared SMS sender SST895.
- **No master writes:** the module never updates a master file; the SMS
  cancellation notice is a communication, not a data change. Whether the
  candidate records themselves are updated (e.g. application status changed)
  by SST594 or SST895 is Unable to determine from source code.

## 6. Known Gaps and Migration Notes

- File DDS for SXMSDHL3, SXMSDD, SXMEAP, SGMEXML1, SGMEXM, SFCSTR, WRKLBL,
  WRKLBLL1 and WRKFIL is not staged: full record layouts, key definitions and
  field types are Unable to determine from source code; only the fields the
  staged program touches are documented here.
- SST594 and SST895 are not staged: the work-file content contract between
  the controller and the send step is undocumented here.
- The status letters ('C', 'A', 'S') carry business meaning that is not
  documented in the staged source.
- Migration should treat the work-file hand-off as an internal API: the
  replacement must preserve the member allocation (MBRGET/ADDMBR/ADDLFMBR)
  and cleanup (ZAPMBR) pattern or replace it with a transactional equivalent.
- The candidate-count filter (SXDSTS = 'C' and application 'A'/'S') must be
  re-verified against the live status definitions before any rebuild.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | 2026-12-21 | First Business View v2 ERD for S691 (SST593), built from staged source; module is a sibling of S690 (SST959) with an additional candidate-application entity (SXMEAP) |
