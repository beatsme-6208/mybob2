# Waiting List Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** S644 -- Waiting List Enquiry (SST988)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTWLS (logical SSTWLSL3), TBLSTR, SGMCCT (logical SGMCCTL1), MENUPRF, SCHUAL (logical SCHUALL1), MENUCTL, INVDAT (indirect via DAT508)
> **Document Standard:** Business View v2 -- entity names in UPPER_SNAKE with business-term attributes
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Entity | Physical Object | Key | Role in this module |
|---|---|---|---|
| WAITING_LIST_ENTRY | SSTWLS (accessed via logical SSTWLSL3) | School number, creation date, creation time | Read: source of the displayed list (position at school number, forward read to end of file) and of the detail record (re-chain on the full key) |
| STORE | TBLSTR | Store number | Read: store name for the school field and detail; existence check for an entered school |
| COURSE_MASTER | SGMCCT | Course number | Read: course description lookup |
| COURSE_MASTER_BY_SHORT_NAME | SGMCCTL1 (logical on SGMCCT, unique) | Course short name | Read: the lookup path used by the program |
| USER_PROFILE | MENUPRF | User profile (user ID) | Read: chain by sign-on user ID to obtain the user number |
| USER_ACCESS | SCHUAL (accessed via logical SCHUALL1) | User number, store number | Read: the user's default school (default flag 'Y') |
| SCREEN_CONTROL | MENUCTL | Key 1 record | Read: screen header text |
| CURRENT_DATE | INVDAT | Key 1 record | Read (indirect, via DAT508): system date with century |

No entity is written: SST988 is enquiry-only (the only write in the source
is a display-file subfile write-back in the selection path).

## 2. ERD Diagram

> **Figure 4 -- ERD** (rendered image to be created separately:
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    WAITING_LIST_ENTRY }o--|| STORE : "school number"
    WAITING_LIST_ENTRY }o--|| COURSE_MASTER_BY_SHORT_NAME : "course code matches short name"
    COURSE_MASTER ||--|| COURSE_MASTER_BY_SHORT_NAME : "keyed by course short name"
    USER_ACCESS }o--|| USER_PROFILE : "user number"
    USER_ACCESS }o--o| STORE : "default school"

    WAITING_LIST_ENTRY {
        int SWTRNM "school number, key field 1"
        string SWFNAM "first or surname"
        string SWLNAM "middle or last name"
        string SWONAM "other name"
        int SWBDAT "date of birth, DDMMYYYY"
        int SWNUMB "student number"
        string SWCNAM "contact name"
        string SWSHPN "contact number"
        string SWEMIL "e-mail"
        string SWGCNM "course code"
        string SWTRIL "trial lesson flag"
        int SWCLSN "preferred class number"
        string SWSRMK "remark"
        int SWRMVD "remove date, DDMMYYYY"
        int SWMSCD "creation date, key field 2"
        int SWMSCH "creation time, key field 3"
        int SWMTH1 "preferred slot 1 intake month"
        string SWDAY1 "preferred slot 1 day"
        int SWTIM1 "preferred slot 1 start time"
        string SWDAP1 "preferred slot 1 AM or PM"
    }
    STORE {
        int STRNUM "store number, primary key"
        string STRNAM "store name"
    }
    COURSE_MASTER {
        int SGCNUM "course number, primary key"
        string SGCDSC "course description, 40 chars"
        string SGCSNM "course short name, 8 chars"
    }
    COURSE_MASTER_BY_SHORT_NAME {
        string SGCSNM "course short name, unique key"
    }
    USER_PROFILE {
        string MENPRF "user profile, user ID, primary key"
        int MENUSR "user number"
    }
    USER_ACCESS {
        int SCHNUM "user number, key field 1"
        int STRNUM "store number, key field 2"
        string SCHALN "user access level"
        string SCHDFS "default flag"
    }
    SCREEN_CONTROL {
        string CTLNAM "system name"
        string CTLCTR "system name centered, header"
        string CTLSCR "screen name"
    }
    CURRENT_DATE {
        date INVDAT_date "system date with century"
    }
```

Note: WAITING_LIST_ENTRY carries five preferred class slots; the attribute
block above shows slot 1 (SWMTH1/SWDAY1/SWTIM1/SWDAP1 through
SWMTH5/SWDAY5/SWTIM5/SWDAP5) for brevity. The list rows display slots 1-3;
the detail screen shows all five.

## 3. Entity Definitions

### WAITING_LIST_ENTRY (SSTWLS, "Student Waiting List File")

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SSTWLS.pf`); accessed in this
module via logical `SSTWLSL3` (key: school number, creation date and
creation time, both descending). Business terms from the file's column
headings:

| Field | Type | Business term |
|---|---|---|
| SWTRNM | numeric 3 0 | School (key field 1) |
| SWFNAM | char 12 | First/Surname |
| SWLNAM | char 16 | Middle/Last Name |
| SWONAM | char 16 | Other Name |
| SWBDAT | numeric 8 0 | Date Of Birth |
| SWNUMB | numeric 8 0 | Student Number |
| SWCNAM | char 44 | Contact Name |
| SWSHPN | char 8 | Contact Number |
| SWEMIL | char 80 | E-mail |
| SWGCNM | char 8 | Course Code |
| SWTRIL | char 1 | Trail Lesson ? |
| SWCLSN | numeric 8 0 | Class # (preferred) |
| SWSRMK | char 250 | Remark |
| SWRMVD | numeric 8 0 | Remove Date |
| SWMSCD | numeric 8 0 | Creation Date (key field 2) |
| SWMSCH | numeric 6 0 | Creation Time (key field 3) |
| SWMSCM | numeric 5 0 | Creation By |
| SWMSUD | numeric 8 0 | Updated Date |
| SWMSUH | numeric 6 0 | Updated Time |
| SWMSUM | numeric 5 0 | Updated By |
| SWMTH1..SWMTH5 | numeric 6 0 | Month 1..5 (preferred intake month) |
| SWDAY1..SWDAY5 | char 1 | Day 1..5 |
| SWTIM1..SWTIM5 | numeric 4 0 | Time 1..5 (start time) |
| SWDAP1..SWDAP5 | char 2 | AM/PM 1..5 |

### STORE (TBLSTR, "MMS Store Table")

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`), UNIQUE, keyed on
STRNUM. Fields used by this module:

| Field | Type | Business term |
|---|---|---|
| STRNUM | numeric 3 0 | Store Number (primary key) |
| STRNAM | char 30 | Store Name |

### COURSE_MASTER (SGMCCT)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`). Fields used:

| Field | Type | Description |
|---|---|---|
| SGCNUM | numeric 6 0 | Course number (primary key) |
| SGCDSC | char 40 | Course description |
| SGCSNM | char 8 | Course short name |

### COURSE_MASTER_BY_SHORT_NAME (SGMCCTL1)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf`): logical file
over SGMCCT, UNIQUE, keyed on SGCSNM (course short name). This is the access
path the program uses for course validation and detail.

### USER_PROFILE (MENUPRF)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`), UNIQUE, keyed
on MENPRF:

| Field | Type | Business term |
|---|---|---|
| MENPRF | char 10 | User Profile (user ID; the chain key is the sign-on user ID) |
| MENDEF | char 6 | Default Menu |
| MENJBD | char 10 | Default Job Desc |
| MENPRQ | char 10 | Override OutQ |
| MENUJQ | char 10 | Users Override JobQ |
| MENCMP | numeric 3 0 | Default G/L Company |
| MENUSR | numeric 5 0 | User Number (copied to the program's user number) |

### USER_ACCESS (SCHUAL, "User Access Level Control")

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`), UNIQUE, keyed on
SCHNUM + STRNUM; accessed in this module via logical `SCHUALL1` (key: user
number, default flag descending, store number):

| Field | Type | Business term |
|---|---|---|
| SCHNUM | numeric 5 0 | User Number |
| STRNUM | numeric 3 0 | Store Number (the user's school for this access record) |
| SCHALN | numeric 1 0 | User Access Level |
| SCHDFS | char 1 | Default Flag ('Y' = the user's default school record) |

### SCREEN_CONTROL (MENUCTL)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`); key 1 record
chained at start-up:

| Field | Type | Description |
|---|---|---|
| CTLNAM | char 40 | System name |
| CTLCTR | char 40 | System name centered (shown on the list and detail headers) |
| CTLSHT | char 10 | Short name |
| CTLSCR | char 78 | Screen name (shown on the screen-control line) |

### CURRENT_DATE (INVDAT)

System date file, read indirectly: SST988 calls DAT508, which chains INVDAT
(key 1) and converts the date to 8-digit DDMMYYYY with century (DAT508 staged
in `01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg`; DAT508 itself calls DATCHG and
DAT505).

## 4. Relationship Descriptions

1. **WAITING_LIST_ENTRY to STORE (many to one, via school number).** Each
   waiting list entry carries a school number that should match a store
   record. The program resolves the store name for display (list-load school
   echo at start-up, entered-school validation, detail screen); an entered
   school that has no store record raises error 01.
2. **WAITING_LIST_ENTRY to COURSE_MASTER_BY_SHORT_NAME (many to at-most-one,
   via course code).** Each entry carries a course code that should match a
   course master short name. The program resolves the description for detail
   (blank on failure); there is no physical key relationship in the staged
   definitions -- the match is an application-level convention.
3. **COURSE_MASTER to COURSE_MASTER_BY_SHORT_NAME (one to one, logical
   view).** SGMCCTL1 is a unique logical view of SGMCCT keyed on the course
   short name; it is the access path used by all course lookups in this
   module.
4. **USER_ACCESS to USER_PROFILE (many to at-most-one, via user number).**
   The user profile (keyed by user ID) stores the user number; each access
   record carries that user number. The program chains the profile by the
   sign-on user ID to obtain the user number, then chains the access records
   by user number + default flag 'Y'. A user without a profile record gets
   user number 0 and matches no access record.
5. **USER_ACCESS to STORE (many to one, via store number).** Each access
   record points at the school it applies to; the record with default flag
   'Y' supplies the default school shown on the screen.
6. **SCREEN_CONTROL, CURRENT_DATE: independent.** Both are single-record
   reference files used for screen presentation; they have no data
   relationship to the waiting list data.

## 5. Key Design Notes

- The waiting list file is the single source of the displayed list; the
  store table and course master are pure description-lookup sources.
- The search order of the logical file is school number, then creation date
  and creation time (both descending): within a school, newer entries come
  first. The list load positions at the school number and reads forward, so
  each page shows the most recent entries of the school first.
- The creation date + creation time pair acts as the record identity: the
  detail screen re-chains on school + creation date + creation time, so
  paging plus selection can always recover the exact entry.
- The five preferred class slots are repeating groups stored inline (no
  child file). The list rows carry only slots 1-3; the detail screen shows
  all five; the preference filter compares against all five.
- SST988 performs no writes; the ERD is fully read-side.

## 6. Known Gaps and Migration Notes

- **No write side to model.** When this module is modernised as a read-only
  list page, the modelling work is a view over WAITING_LIST_ENTRY joined to
  STORE and COURSE_MASTER, with school authorization applied in the data
  layer, server-side pagination, and a detail page keyed on (school,
  creation date, creation time).
- **The course-code to course-master match is application-level** (no key
  relationship in the staged definitions); a data-quality join in a modern
  schema.
- **DATCHG and DAT505 (cal callees) and INVDAT (file)** are transitive
  dependencies of the date utility; not required for this module's data
  model.
- **The repeating preferred-slot group** (5 slots x 4 fields) is a classic
  1NF violation; a modern schema would use a child table
  WAITING_LIST_PREFERENCE (entry key, slot number, month, day, time, ampm).

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Not rendered in this markdown build (mermaid block above is the source) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial markdown ERD (Business View v2) from staged source SST988.RPG / SST988FM.DSPF and staged file definitions |
