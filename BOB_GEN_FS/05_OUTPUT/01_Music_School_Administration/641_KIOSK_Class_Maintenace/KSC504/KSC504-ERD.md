# KIOSK Class Maintenance
## Entity Relationship Diagram (Business View)
> **Module:** KIOSK Class Maintenance (KSC504)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** KSCKLD, KSCKLDL1, RKSCKLD, KSCKSD, KSCKSDL1, SGMCLS, RSGMCLS, TBLSTR, SGMCCTL1, SGMCCUL1, SCHUSR, SCHUALL1, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps And Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key (as used by KSC504) | Role in this module |
|---|---|---|---|
| KIOSK Class List | KSCKLD (logical: KSCKLDL1; update format: RKSCKLD) | School number (file key, SETLL/READ-E); class number + record status 'A' (logical KSCKLDL1, via key list) | Primary list source (read) and update target (remove date, balance, allocated count, status, audit fields) |
| KIOSK Course Schedule | KSCKSD (logical: KSCKSDL1) | Class number | Upload target: record updated, deleted, or added (via KSC510) |
| Class Master | SGMCLS (update format: RSGMCLS) | Class number | Class size counts (via SGM695), reserved count update, record-lock handling |
| School | TBLSTR | School (store) number | School filter validity, school name, default-school name |
| Course Control | SGMCCTL1 (logical key on the course control file) | Course short name | Course filter validation, course number and description |
| Course Unit | SGMCCUL1 (logical key on the course unit file) | Course unit short name | Unit description on the detail screen |
| User Master | SCHUSR | User ID | Creator / updater user names on the detail screen |
| User School Authorization | SCHUALL1 (logical key) | User number + default flag | Default school pre-fill at start-up |
| Menu User Preference | MENUPRF | Signed-on user ID | Internal user number for lookups and audit fields |
| Screen Control | MENUCTL | Key 1 record | Screen header text |

Value tables SZSTSF (record status) and SZDAYC (day of week) are resolved through
program TBLF04; their physical table file is not identified in this module's
staged source.

## 2. ERD Diagram

> **Figure 4 -- ERD** (placeholder; rendered image to be created separately as
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    SCHOOL ||--o{ KIOSK_CLASS_LIST : "hosts"
    COURSE_CONTROL ||--o{ KIOSK_CLASS_LIST : "codes"
    COURSE_UNIT ||--o{ KIOSK_CLASS_LIST : "units"
    CLASS_MASTER ||--|| KIOSK_CLASS_LIST : "mirrored by"
    CLASS_MASTER ||--o| KIOSK_COURSE_SCHEDULE : "published to"
    KIOSK_CLASS_LIST ||--o| KIOSK_COURSE_SCHEDULE : "synced to"
    USER_MASTER ||--o{ USER_SCHOOL_AUTHORIZATION : "authorised via"
    USER_SCHOOL_AUTHORIZATION }o--|| SCHOOL : "grants access to"
    USER_MASTER ||--o| MENU_USER_PREFERENCE : "has preference"
    USER_MASTER ||--o{ KIOSK_CLASS_LIST : "audits"
    USER_MASTER ||--o{ CLASS_MASTER : "audits"

    KIOSK_CLASS_LIST {
        int KSCSTR "school number"
        int KSCCLS "class number"
        string KSCCSN "course short name"
        string KSCCSU "course unit"
        string KSCSTS "record status A or I"
        int KSCSTD "class start publish date YYYYMMDD"
        int KSCRVD "KIOSK remove date YYYYMMDD"
        int KSCALC "allocated count"
        int KSCRGC "registered count"
        int KSCBLC "balance count"
    }
    KIOSK_COURSE_SCHEDULE {
        int class_number "class number key"
        int KSDALC "allocated count"
        int KSDBLC "balance count"
        int KSDRSC "KIOSK reserve count"
        int KSDCUD "updated date"
    }
    CLASS_MASTER {
        int class_number "class number key"
        int SCLRES "reserved count"
        int SCLUDT "updated date"
    }
    SCHOOL {
        int school_number "school store number"
        string school_name "school name"
    }
    COURSE_CONTROL {
        string SGCSNM "course short name"
        int SGCNUM "course number"
        string SGCDSC "course description"
    }
    COURSE_UNIT {
        string unit_short_name "course unit key"
        string SGUDSC "unit description"
    }
    USER_MASTER {
        int user_id "user ID"
        string SCHNAM "user name"
    }
    USER_SCHOOL_AUTHORIZATION {
        int user_number "internal user number"
        string default_flag "default school flag Y"
        int STRNUM "store number"
    }
    MENU_USER_PREFERENCE {
        string USERID "signed-on user ID"
        int MENUSR "internal user number"
    }
```

Note: attribute names are as referenced by KSC504's program code and display
file. No DDS source is staged for these files, so full field lists, types and
key structures beyond the program's usage are "Unable to determine from source
code."

## 3. Entity Definitions

### 3.1 KIOSK_CLASS_LIST (file KSCKLD)

The KIOSK class list holds one row per class that is (or was) offered on the
KIOSK. KSC504 reads it as the list source (forward from the selected school) and
updates it via the renamed update format RKSCKLD.

Fields referenced by KSC504:

| Field | Meaning (business view) | Display type (from DSPF / program usage) |
|---|---|---|
| KSCSTR | School number | 3,0 numeric |
| KSCCLS | Class number | 8,0 numeric |
| KSCCSN | Course short name | 8-char |
| KSCCSU | Course unit | 8-char |
| KSCDAY | Day of week | 1-char |
| KSCPEK | Peak flag (P/N) | 1-char |
| KSCSTM / KSCETM | Class start / end time | 4,0 numeric (HHMM display) |
| KSCPYP | Payment period | 2,0 numeric |
| KSCSTD | Class start / publish date (YYYYMMDD) | 8,0 numeric |
| KSCRVD | KIOSK remove date (YYYYMMDD) | 8,0 numeric |
| KSCBDF / KSCBDT | Birth-date from / to (YYYYMMDD) | 8,0 numeric |
| KSCDTE | Class date (schedule date) | 8,0 numeric |
| KSCCTY | Class type | 10-char |
| KSCALC | KIOSK allocated count | 2,0 numeric |
| KSCRGC | Registered count | 2,0 numeric |
| KSCBLC | KIOSK balance count | 2,0 numeric |
| KSCSTS | Record status ('A' active, 'I' inactive) | 1-char |
| KSCCDT / KSCCTI / KSCCID | Created date / time / user ID | 8,0 / 6,0 / 5,0 numeric |
| KSCUDT / KSCUTI / KSCUID | Updated date / time / user ID | 8,0 / 6,0 / 5,0 numeric |

### 3.2 KIOSK_COURSE_SCHEDULE (file KSCKSD)

The KIOSK course schedule is the schedule actually served by the KIOSK. KSC504
chains it by class number (logical KSCKSDL1) and, when a maintained record
changes, updates it (allocated, balance, reserve count reset to zero, audit
fields), deletes it (new balance zero or new remove date today), or adds it
through program KSC510 (new record).

Fields referenced by KSC504:

| Field | Meaning (business view) |
|---|---|
| class number (key; field name not referenced in KSC504) | Link to the class |
| KSDALC | Allocated count (copied from the KIOSK class list allocated count) |
| KSDBLC | Balance count (copied from the KIOSK class list balance) |
| KSDRSC | KIOSK reserve count (reset to 0 on update; blocks update when > 0) |
| KSDCUD / KSDCUH / KSDCUM | Updated date / time / user |

### 3.3 CLASS_MASTER (file SGMCLS)

One record per class; holds the class size and registration counts. KSC504
chains it at Cmd 07 (with lock handling), updates the reserved count via the
renamed update format RSGMCLS, and obtains the size counts (max / active /
reserved / waiting) from program SGM695.

Fields referenced by KSC504:

| Field | Meaning (business view) |
|---|---|
| class number (key; field name not referenced in KSC504) | Link to the class |
| SCLRES | Reserved count (increased by the new KIOSK balance) |
| SCLUDT / SCLUTI / SCLUID | Updated date / time / user |

Size counts (max, active, reserved, waiting) are returned by SGM695, not read
directly by KSC504.

### 3.4 SCHOOL (file TBLSTR)

Schools (stores). Chained for the school filter (validity + name) and per
record when browsing all schools. Fields referenced: school number (3,0),
school name (35-char).

### 3.5 COURSE_CONTROL (logical SGMCCTL1)

Course control keyed by course short name. Fields referenced: SGCSNM (8-char
short name), SGCNUM (course number, 6,0), SGCDSC (40-char description).

### 3.6 COURSE_UNIT (logical SGMCCUL1)

Course unit keyed by unit short name. Fields referenced: unit short name
(8-char key), SGUDSC (40-char unit description).

### 3.7 USER_MASTER (file SCHUSR)

User master keyed by user ID (5,0). Fields referenced: user ID, SCHNAM
(30-char user name). Used to resolve the created-by / updated-by names on the
detail screen.

### 3.8 USER_SCHOOL_AUTHORIZATION (logical SCHUALL1)

User-to-school authorisation. Chained on internal user number + default flag
'Y' to pre-fill the default school (STRNUM, 3,0). The same authorisation is
also the basis of the SGM526 school search and the SGM527 authority checks
(interfaces of those programs are outside this module's staged source).

### 3.9 MENU_USER_PREFERENCE (file MENUPRF)

Menu user preference keyed by signed-on user ID. Field referenced: MENUSR
(internal user number, 5,0). A missing record yields internal user number 0.

### 3.10 SCREEN_CONTROL (file MENUCTL)

Screen header control (key 1 record). Fields referenced: CTLCTR, CTLSCR
(40-char header text).

## 4. Relationship Descriptions

| # | Relationship | Cardinality | Enforced by |
|---|---|---|---|
| 1 | SCHOOL hosts KIOSK_CLASS_LIST | 1:n | KSC504 list scan stops at the next school; school filter validated by chain (no referential integrity in source) |
| 2 | COURSE_CONTROL codes KIOSK_CLASS_LIST | 1:n | Course filter chain on KSCCSN (validation only) |
| 3 | COURSE_UNIT units KIOSK_CLASS_LIST | 1:n | Unit description chain on KSCCSU (display only) |
| 4 | CLASS_MASTER mirrored by KIOSK_CLASS_LIST | 1:1 | KIOSK class list keyed by class number + status 'A'; update written to both files in the same command |
| 5 | CLASS_MASTER published to KIOSK_COURSE_SCHEDULE | 1:0..1 | Schedule record per class; added via KSC510, deleted when the class drops off |
| 6 | KIOSK_CLASS_LIST synced to KIOSK_COURSE_SCHEDULE | 1:0..1 | UPLDG subroutine keeps the schedule record consistent (allocated, balance, reserve count reset) |
| 7 | USER_MASTER authorised via USER_SCHOOL_AUTHORIZATION | 1:n | Default-school lookup; basis of SGM526/SGM527 checks (program logic outside staged source) |
| 8 | USER_SCHOOL_AUTHORIZATION grants access to SCHOOL | n:1 | Per-record authority filtering in the list |
| 9 | USER_MASTER has preference MENU_USER_PREFERENCE | 1:0..1 | Internal user number resolution |
| 10 | USER_MASTER audits KIOSK_CLASS_LIST / CLASS_MASTER | 1:n | Updated-by user field written from the internal user number |

## 5. Key Design Notes

- **Dual file pair.** The KIOSK class list (KSCKLD) is the maintained "source of
  truth" for what is on the KIOSK; the KIOSK course schedule (KSCKSD) is the
  served schedule. KSC504 writes both (plus the class master) in one command to
  keep them consistent. The KIOSK class list record is auto-set to status 'I'
  when its remove date is today OR its balance is zero (and its stored remove
  date is then set to the system date).
- **Rename update formats.** Updates to KSCKLD and SGMCLS are issued through
  the renamed file formats RKSCKLD and RSGMCLS (F-spec rename entries); they
  address the same physical files as the read paths.
- **Status-scoped chains.** Since the 11/09/2025 change, the detail, update and
  add-via-KSC510 chains use the key list (class number + status 'A'), so
  inactive KIOSK class list records are never updated through this module.
- **Audit trail.** Every write (KIOSK class list, class master, KIOSK course
  schedule) stamps updated date = system date (YYYYMMDD), updated time =
  current time (HHMMSS), updated user = internal user number.
- **Value tables.** Record status and day-of-week text echoes come from value
  tables SZSTSF and SZDAYC resolved through TBLF04; the physical table file is
  not identified in the staged source.

## 6. Known Gaps And Migration Notes

- No DDS (file description) source is staged for any of the files above; all
  key structures, field lists and types beyond what KSC504 references are
  "Unable to determine from source code."
- The physical files behind the logical files KSCKLDL1, KSCKSDL1, SGMCCTL1,
  SGMCCUL1 and SCHUALL1, and the physical table file behind SZSTSF/SZDAYC, are
  not identified in this module's staged source.
- The exact behaviour of the add path (program KSC510) is outside the staged
  source; only the call interface (one parameter: class number) is known.
- Referential integrity is application-enforced only (chain + validation); no
  DB-level constraints are visible from this module.

## 7. Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | placeholder (fenced erDiagram block in section 2; image to be rendered separately) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD generated from staged source (no DDS staged; attributes as referenced by program and display file) |
