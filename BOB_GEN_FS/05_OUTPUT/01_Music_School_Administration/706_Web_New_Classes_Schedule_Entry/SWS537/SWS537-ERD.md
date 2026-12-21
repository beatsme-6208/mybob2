# Web New Classes Schedule Entry

## Entity Relationship Diagram (Business View)

> **Module:** Web New Classes Schedule Entry (SWS537CL / SWS537)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMWSD, TBLSTR, SCHUALL1, MENUCTL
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
| Web Class Schedule Data | SGMWSD | Upload year/month + school identifier + school number (inferred from the lookup key; definition not staged) | Chained for the existence lookup that routes Accept to the existing- or new-schedule program; scanned from the entered month for the past-month active-record guard (schedule write date vs today) |
| Store Table | TBLSTR | Store number (inferred; definition not staged locally) | Store name display after default lookup and store search; existence chain in the school validation |
| School User Access Default | SCHUALL1 | User internal number (inferred; definition not staged) | Start-up default school: first record with default flag 'Y' for the user |
| Screen Header Control | MENUCTL | Header control key (chained with key 1) | Screen header display control (shared control file, Available CTLSRC) |

Indirectly, the school access authority program SGM527 (staged
sub-program) also accesses the school user restriction file (SCHUAL),
the sales team/staff file (MKTSLP) and the school transaction table
(TBLSTX); those files are not accessed directly by this module and are
not part of the main diagram.

## 2. ERD Diagrams

### Figure 1 -- Module Entity Relationships

> **Figure 1 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE_DATA {
        numeric UPLOAD_YEAR_MONTH "YYYYMM of the schedule upload, key field 1"
        numeric SCHOOL_IDENTIFIER "fixed identifier 1, Main School, key field 2"
        numeric SCHOOL_NUMBER "school or store number, key field 3"
        date SCHEDULE_WRITE_DATE "date the schedule record was written"
    }
    STORE_TABLE {
        numeric STORE_NUMBER "store number, key"
        string STORE_NAME "store display name"
    }
    SCHOOL_USER_ACCESS {
        numeric USER_INTERNAL_NUMBER "internal user number, key"
        numeric SCHOOL_NUMBER "school number the record refers to"
        string DEFAULT_FLAG "Y when this is the users default school"
    }
    SCREEN_HEADER_CONTROL {
        numeric HEADER_KEY "control record key 1"
    }
    SCHOOL_USER_ACCESS ||--o| STORE_TABLE : "defaults to"
    SCHOOL_USER_ACCESS ||--o{ WEB_SCHEDULE_DATA : "enters schedules for"
    WEB_SCHEDULE_DATA }o--|| STORE_TABLE : "published for"
```

All relationships are inferred from the program's lookup and default
logic; no keyed file definition for SGMWSD or SCHUALL1 is staged, so
no relationship is proven by a physical key definition.

## 3. Entity Definitions

### 3.1 Web Class Schedule Data (SGMWSD)

The web class schedule records, i.e. the schedule data destined for
upload to the school web site. File definition not staged; fields
below are inferred from the program's usage (lookup key and the
past-month scan).

| Field | Type | Business meaning |
|---|---|---|
| UPLOAD_YEAR_MONTH | numeric, 6-digit YYYYMM (inferred) | The month the schedule is uploaded under; first key field |
| SCHOOL_IDENTIFIER | numeric (inferred) | Fixed school identifier; always 1 ("Main School") from this module; second key field |
| SCHOOL_NUMBER | numeric, 3-digit (inferred) | The school/store the schedule belongs to; third key field |
| SCHEDULE_WRITE_DATE | date, YYYYMMDD (inferred) | Date the record was written; compared with today in the past-month active-record guard |

Full record layout: Unable to determine from source code (SGMWSD
definition not staged).

### 3.2 Store Table (TBLSTR)

The shared store table holding store numbers and store names. Known
available in BIBASSRC/MMSRC; the local definition is not staged, so
fields are inferred from usage.

| Field | Type | Business meaning |
|---|---|---|
| STORE_NUMBER | numeric, 3-digit (inferred) | Store/school number; the chain key used by this module |
| STORE_NAME | character, up to 35 (inferred) | Store display name shown on the entry screen |

Other fields of the shared table: Unable to determine from source
code (definition not staged locally).

### 3.3 School User Access Default (SCHUALL1)

Per-user school access records used to find the user's default
school. File definition not staged; fields inferred from usage.

| Field | Type | Business meaning |
|---|---|---|
| USER_INTERNAL_NUMBER | numeric (inferred) | The user's internal number; the file is positioned by SETLL on this value |
| SCHOOL_NUMBER | numeric (inferred) | The school the access record refers to |
| DEFAULT_FLAG | 1 character (inferred) | 'Y' when this record is the user's default school |

Other fields: Unable to determine from source code (definition not
staged).

### 3.4 Screen Header Control (MENUCTL)

Shared screen header control file (known available in BIBASSRC/CTLSRC).
Chained at start-up with key 1 to drive the screen header display.
Field layout: standard screen header control record; Unable to
determine from source code (definition not staged locally).

## 4. Relationship Descriptions

- School User Access Default "defaults to" Store Table (one-to-zero-or-
  one, inferred): the default lookup takes the user's default school
  number and chains the store table to bring the store name; the store
  table is the master for the number.
- School User Access Default "enters schedules for" Web Class Schedule
  Data (one-to-many, inferred): a user's access to a school gates the
  schedule work (access authority check plus default school); many
  schedule records can exist for the schools a user may access.
- Web Class Schedule Data "published for" Store Table (many-to-one,
  inferred): each schedule record carries a school/store number that
  references the store table.

## 5. Key Design Notes

- SGMWSD is accessed two different ways by one program: an exact
  three-key chain (upload year/month + identifier + school) for the
  Accept routing, and a SETLL on the year/month alone followed by a
  forward read to end-of-file for the past-month active-record guard.
  The scan has no month boundary inside the loop, so records of later
  months can also satisfy the guard (documented defect).
- TBLSTR is chained three times by this module (default name, search
  name, existence check). In the two name lookups the name is copied
  only when the chain MISSES and blanked when it hits; in the
  existence check a chain HIT raises the "not exist" error. All three
  usages are inverted relative to their business intent (documented
  defects).
- SCHUALL1 is read sequentially (SETLL + READ) rather than chained;
  the first record with default flag 'Y' wins, and the school number
  of that record is what is later passed to the access authority
  program (documented defect: the entered school is not the one
  checked).
- The display file (SWS537FM) is presentation only and is not modelled
  as a persistent entity.
- SGM527's internal files (SCHUAL, MKTSLP, TBLSTX) form a separate
  authority-check structure owned by that sub-program.

## 6. Known Gaps and Migration Notes

- SGMWSD and SCHUALL1 definitions are not staged: every key and type
  above for these two files is inferred from program usage and is
  Unable to determine from source code at definition level.
- TBLSTR is known available (MMSRC) but its local definition is not
  staged; the two fields shown are inferred from usage.
- The mode flag ('A' existing / 'B' new) is a working value of this
  program that is passed to the existing-schedule program; whether a
  corresponding field exists on SGMWSD is Unable to determine from
  source code.
- For a migration, the schedule data needs a defined key (month,
  identifier, school) and a write-date index to make the active-record
  guard a bounded query instead of an open-ended forward scan.

## Diagram File Index

| Figure | File name | Status | Mermaid source |
|---|---|---|---|
| Figure 1 -- ERD (Business View) | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD built from staged source (S No 706, batch 11): SWS537CL.CLP, SWS537.RPG, SWS537FM.DSPF; SGM527.rpg staged sub-program read for the authority-check context |
