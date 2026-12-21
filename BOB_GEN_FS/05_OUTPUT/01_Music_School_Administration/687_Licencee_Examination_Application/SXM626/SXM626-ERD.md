# Licencee Examination Application

## Entity Relationship Diagram (Business View)

> **Module:** Licencee Examination Application (SXM626CL / SXM626)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMEAP, SXMCAN, SFCMST, SGMGRD, TBLFLD, MENUCTL; SXM626FM (display file, not an entity)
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
| EXAM_APPLICATION | SXMEAP | Exam application number (SXEAP#) | The record maintained: searched, viewed, browsed, validated here; written through SXM627 |
| CANDIDATE | SXMCAN | Candidate number (SXNUMB) | The candidate of the application; type and name drive the screen and validations |
| LICENSEE_CENTRE | SFCMST | Centre code (name Unable to determine from source code) | Licencee centre master; the centre check on the Enter / Cmd 07 path |
| GRADE_MASTER | SGMGRD | Grade number (key field name Unable to determine from source code; chained with the application's grade number) | Exam grades with grade name; grade name shown in the subjects taken view |
| TABLE_FIELD | TBLFLD | Table name + table code (6 + 6 characters) | Reference table; 'STTYPE' and 'SXNTYP' partitions supply the on-screen type descriptions |
| MENU_CONTROL | MENUCTL | Unable to determine from source code (externally keyed file, chained without a visible key field) | Control record chained once at start; fills the two screen control lines |
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number passed to SXM537 and SXM627 |
| EXAM_SUBJECT | (physical file Unable to determine from source code -- read by SXM537, which is not staged) | Unable to determine from source code | The per-application subjects-taken data displayed by Cmd 03 |

Note: this module writes no data file itself. All adds and updates are
delegated to SXM627 (not staged); the ERD therefore shows SXMEAP as the
written entity with the write path marked as delegated.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION }o--|| CANDIDATE : "candidate number"
    EXAM_APPLICATION }o--|| LICENSEE_CENTRE : "exam centre code"
    EXAM_APPLICATION }o--o| GRADE_MASTER : "grade number"
    EXAM_APPLICATION ||--o{ EXAM_SUBJECT : "application number, via SXM537"
    TABLE_FIELD ||--o{ EXAM_APPLICATION : "STTYPE partition describes application type"
    TABLE_FIELD ||--o{ CANDIDATE : "SXNTYP partition describes candidate type"
    USER ||--o| MENU_CONTROL : "control record chained at entry"
    USER ||--o{ EXAM_APPLICATION : "searches, adds and updates via the module"

    EXAM_APPLICATION {
        string EXAM_APPLICATION_NO PK
        string CANDIDATE_NO
        string APPLICATION_TYPE
        string APPLICATION_STATUS
        string EXAM_CENTRE
        string GRADE_NO
        string EXAM_CATEGORY
    }

    CANDIDATE {
        string CANDIDATE_NO PK
        string CANDIDATE_TYPE
        string NAME_1
        string NAME_2
        string NAME_3
    }

    LICENSEE_CENTRE {
        string CENTRE_CODE PK
    }

    GRADE_MASTER {
        string GRADE_NO PK
        string GRADE_NAME
    }

    TABLE_FIELD {
        string TABLE_NAME PK
        string TABLE_CODE PK
        string DESCRIPTION
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    USER {
        string USER_ID PK
        string INTERNAL_USER_NO
        string USER_LEVEL
        string SCHOOL_NO
    }

    EXAM_SUBJECT {
        string RECORD_LAYOUT
    }
```

The single attribute of EXAM_SUBJECT is a placeholder: the physical file and
its layout are not staged, so no field names are claimed (see section 6).

## 3. Entity Definitions

### 3.1 EXAM_APPLICATION (SXMEAP)

The examination application record. Read-only from this module (search,
view, browse, validate); written through SXM627 (not staged). File
definition not staged: field names below are traced from their use in
SXM626.RPG; field lengths and the key layout are Unable to determine from
source code.

| Field (as used in SXM626) | Type | Business meaning |
|---|---|---|
| EXAM_APPLICATION_NO (SXEAP#) | numeric | Exam application number; the chain key and the only user-input field on the screen |
| CANDIDATE_NO (SXNUMB) | numeric | The candidate of the application; loaded to the screen candidate number |
| APPLICATION_TYPE (SXTYPE) | char | Application type code; '1' out of scope, 'O' triggers candidate lookup after SXM627; description from TBLFLD 'STTYPE' |
| APPLICATION_STATUS (SXESTS) | char | Application status; 'C' sets the cancelled flag passed to SXM537 |
| EXAM_CENTRE (SXESTR) | char | Exam centre code; chained against the Licencee centre master on the Enter / Cmd 07 path |
| GRADE_NO (SXGRDN) | numeric | Grade number; chained against the grade master to fetch the grade name for the view |
| EXAM_CATEGORY (SXSCAT) | char | Exam category; passed to the subjects taken display program |

### 3.2 CANDIDATE (SXMCAN)

The candidate record, keyed on the candidate number. File definition not
staged: field names traced from use in SXM626.RPG; lengths Unable to
determine from source code.

| Field (as used in SXM626) | Type | Business meaning |
|---|---|---|
| CANDIDATE_NO (SXNUMB) | numeric | Candidate number (chain key) |
| CANDIDATE_TYPE (SXNTYP) | char | Candidate type; must be 'S' or 'L' for the application to be valid in this module; description from TBLFLD 'SXNTYP' |
| NAME_1 (SXCFNA) | char | Candidate name field 1 (input to the name utility) |
| NAME_2 (SXCLNA) | char | Candidate name field 2 (input to the name utility) |
| NAME_3 (SXCONA) | char | Candidate name field 3 (input to the name utility) |

The three name fields are concatenated by SST508 into the 40-character
display name shown on the screen; the concatenated name is not stored by
this module.

### 3.3 LICENSEE_CENTRE (SFCMST)

The Licencee centre master. File definition not staged; the key field name
is Unable to determine from source code. Used once in this module: the
application record's exam centre code (SXESTR) is chained against it on the
Enter / Cmd 07 path; a miss raises error 03 ("Application is not for
Licencee centre, please check !").

### 3.4 GRADE_MASTER (SGMGRD)

The exam grade master. File definition not staged. Chained with the
application's grade number (SXGRDN) to fetch the grade name (SXMGNM, 8
characters as used), which is passed to the subjects taken display program.

### 3.5 TABLE_FIELD (TBLFLD)

Generic reference table, keyed on table name + table code (each 6
characters), with a description field. Available (MMSRC; shared reference
file). Two partitions are used by this module:

| Partition (table name) | Codes validated / described |
|---|---|
| STTYPE | Application type codes (SXTYPE); description shown on the screen application type line |
| SXNTYP | Candidate type codes (SXNTYP); description shown on the screen candidate type line |

A code not present in the partition yields a blank description (no error).
The partition contents are data, not source: Unable to determine from source
code.

### 3.6 MENU_CONTROL (MENUCTL)

Menu control file. Chained once at program start (conditional chain, result
indicator not tested); the file's two control lines (same-named fields)
merge with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | as staged | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | as staged | Second screen control line (row 2) |

### 3.7 USER (resolved by SGM580; no physical file in this module)

The signed-in AS/400 user. Resolved at entry by the access check SGM580
(user group 'SCH', minimum access level 1, program name 'SXM626').

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (read by the controller) |
| INTERNAL_USER_NO | numeric 5 0 | Internal user number returned by the access check; passed to SXM537 and SXM627 |
| USER_LEVEL | numeric 1 0 | User access level returned by the access check |
| SCHOOL_NO | numeric 3 0 | School number returned by the access check (not used further by the staged module source) |

### 3.8 EXAM_SUBJECT (physical file Unable to determine from source code)

The per-application subjects-taken data displayed by Cmd 03. The display is
performed by SXM537, which is not staged; the physical file it reads, its
layout and its key are Unable to determine from source code. The single
diagram attribute RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| EXAM_APPLICATION -- CANDIDATE | Many-to-one | Each application references one candidate by candidate number; the candidate's type and name drive the screen and the 'S' / 'L' validation |
| EXAM_APPLICATION -- LICENSEE_CENTRE | Many-to-one | Each application carries an exam centre code; it is verified against the Licencee centre master on the Enter / Cmd 07 path (error 03 on a miss) |
| EXAM_APPLICATION -- GRADE_MASTER | Many-to-one (optional) | Each application carries a grade number; the grade name is fetched for the subjects taken view (a miss leaves the grade name blank) |
| EXAM_APPLICATION -- EXAM_SUBJECT | One-to-many | The subjects taken for an application are shown by the display program (file and layout not staged) |
| TABLE_FIELD -- EXAM_APPLICATION | One-to-many (reference) | The 'STTYPE' partition describes the application type codes |
| TABLE_FIELD -- CANDIDATE | One-to-many (reference) | The 'SXNTYP' partition describes the candidate type codes |
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is chained once when the screen program starts |
| USER -- EXAM_APPLICATION | One-to-many | Each authorized user searches, adds, updates and browses application records through the module |

## 5. Key Design Notes

1. **Read-only module, delegated writes.** SXM626 opens every data file for
   keyed read-only access; all adds and updates happen inside SXM627 (not
   staged). There is no delete path on the screen.
2. **No foreign-key enforcement.** The Licencee centre check is an
   in-program chain on one path only (Enter / Cmd 07); the candidate, grade
   and table lookups are unenforced lookups. All database integrity between
   SXMEAP, SXMCAN, SFCMST and SGMGRD is by convention, not by constraint.
3. **Type code policy is partly in code.** Application type '1' is rejected
   or skipped by hard-coded tests (this module is for Licencee centre
   applications); candidate type validity ('S' or 'L') is also hard-coded;
   the description of every code is table-driven (TBLFLD).
4. **The display name is derived, not stored.** The candidate's three name
   fields are concatenated at display time by SST508 into the 40-character
   screen name.
5. **Single access gate.** Authorization happens once at entry (SGM580, user
   group 'SCH', minimum level 1, program 'SXM626'); the internal user number
   is passed to SXM537 and SXM627, where any per-school or per-centre
   scoping would have to be enforced (Unable to determine from source code).

## 6. Known Gaps and Migration Notes

- **SXMEAP, SXMCAN, SFCMST and SGMGRD file definitions are not staged.**
  Field names in this document are traced from their use in SXM626.RPG;
  field lengths, exact key layouts and the SFCMST / SGMGRD key field names
  are Unable to determine from source code.
- **SXM627 (write path) is not staged.** The entities actually written on
  add / update, plus any additional tables touched, cannot be documented.
- **SXM537 (display path) is not staged.** The EXAM_SUBJECT entity, its
  file, layout and key are placeholders.
- **SXM579 (search path) is not staged.** The search criteria and result
  behaviour cannot be documented.
- **TBLFLD partition contents are data.** The 'STTYPE' and 'SXNTYP' code
  lists (and their labels) are Unable to determine from source code.
- **Menu control key:** the MENUCTL file is externally described and chained
  without any visible key field; the key used for the entry chain is Unable
  to determine from source code.
- **Migration notes:** on a modern platform this module becomes a maintained
  form over the exam application table with referential checks (centre,
  candidate, grade) enforced by the database; the shared date utilities
  (DATE10, DAT507) map to native date/time handling, and the TBLFLD
  reference lookups map to configuration-driven code lists.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application); Business View v2 standard |
