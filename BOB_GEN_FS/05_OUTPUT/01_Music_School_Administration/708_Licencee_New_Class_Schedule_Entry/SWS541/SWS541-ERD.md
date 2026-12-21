# Licencee New Class Schedule Entry

## Entity Relationship Diagram (Business View)

> **Module:** Licencee New Class Schedule Entry (SWS541CL / SWS541)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMWSD, SFCSTR, SFCMST, MENUCTL (all read-only);
> SWS541FM (display file, not an entity); BLSTR, CHUAL, GMCCUL1 (F-spec
> lines commented out in the staged source -- not live declarations)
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
| WEB_CLASS_SCHEDULE | SGMWSD | (SGWMTH 6 0, SGWSID 3 0, SGWSTR 3 0, SGWCUN 8A, SGWDTE 8 0, SGWSTM 4 0) | WMT Class Schedule rows (the web-published new class schedule). Looked up on accept by the key prefix (schedule month, franchise ID, school number) to decide between the add program (no row) and the existing-record program (row present). Definition staged (SGMWSD.pf) |
| LICENCEE_SCHOOL | SFCSTR | (franchise ID, school number -- chained by the 2-part key list; definition not staged) | Licencee/satellite school master. School existence check under the keyed franchise; school description fill (field observed as SFLOCD in the staged SFC667 source) |
| FRANCHISE | SFCMST | franchise ID (chained by the 3-digit franchise field; definition not staged) | Franchise master. Franchise ID existence check; franchise description fill (field observed as SFFRDS in the staged SFC667 source) |
| SCHEDULE_ENTRY_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted header handed to SWS542/SWS543: internal user number, web upload year/month, franchise ID, school number, and the A/B flag on the add path |
| MENU_CONTROL | MENUCTL | chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate); on a hit the two screen control lines are filled from it by name |

Note: this module writes no master data file. The staged screen program
only chains and reads. The schedule rows themselves (including the web
publish date and web remove date) are created or changed by SWS542/SWS543,
which are not staged: Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE ||--o{ LICENCEE_SCHOOL : "one franchise runs many licensee schools"
    LICENCEE_SCHOOL ||--o{ WEB_CLASS_SCHEDULE : "one school has schedule rows per month, course unit, date and start time"
    SCHEDULE_ENTRY_REQUEST }o--|| FRANCHISE : "the keyed franchise must exist in the franchise master"
    SCHEDULE_ENTRY_REQUEST }o--|| LICENCEE_SCHOOL : "the keyed school must exist under the keyed franchise"
    SCHEDULE_ENTRY_REQUEST |o--o| WEB_CLASS_SCHEDULE : "the accepted month, franchise and school select the schedule rows"
    MENU_CONTROL ||--o| SCHEDULE_ENTRY_REQUEST : "control lines read once at start, not a gate"

    FRANCHISE {
        numeric FRANCHISE_ID_PK "FID 3 0, chained; definition not staged"
        string FRANCHISE_DESCRIPTION "SFFRDS, shown beside the Franchise ID field on a hit"
    }

    LICENCEE_SCHOOL {
        numeric FRANCHISE_ID_PK "first key part (observed in SFC667 as the franchise work id)"
        numeric SCHOOL_NO_PK "second key part (observed in SFC667 as the school location number)"
        string SCHOOL_SHORT_NAME "SFLOSN, 8A, observed in the staged SFC667 source"
        string SCHOOL_DESCRIPTION "SFLOCD, shown beside the School / Store field on a hit"
        numeric CREATED_BY "SFLCID, audit, observed in the staged SFC667 source"
        numeric UPDATED_BY "SFLUID, audit, observed in the staged SFC667 source"
    }

    WEB_CLASS_SCHEDULE {
        numeric SCHEDULE_MONTH_PK "SGWMTH 6 0, schedule YYYYMM, first key field"
        numeric FRANCHISE_ID_PK "SGWSID 3 0, second key field, matched by the Franchise ID"
        numeric SCHOOL_NO_PK "SGWSTR 3 0, third key field, matched by the School / Store"
        string COURSE_UNIT_CODE_PK "SGWCUN 8A, fourth key field"
        numeric SCHEDULE_DATE_PK "SGWDTE 8 0, fifth key field"
        numeric START_TIME_PK "SGWSTM 4 0, sixth key field"
        numeric END_TIME "SGWETM 4 0"
        decimal COURSE_FEE "SGWFEE 7 2"
        decimal GST_RATE "SGWGST 5 2"
        char SCHOOL_TYPE "SGWTYP 1A"
        char RECORD_STATUS "SGWSTS 1A"
        numeric CLASS_NO "SGWCLS 8 0, added 05 Dec 2023, key of logical file SGMWSDL6"
        numeric WEB_PUBLISH_DATE "SGWPDT 8 0, added 28 Sept 2007"
        numeric WEB_REMOVE_DATE "SGWRDT 8 0, added 28 Sept 2007"
        numeric CREATED_BY "SGWCID 5 0, audit"
        numeric UPDATED_BY "SGWUID 5 0, audit"
    }

    SCHEDULE_ENTRY_REQUEST {
        numeric INTERNAL_USER_NO "INNUMB 5 0, from the SGM580 access check"
        numeric SCHEDULE_MONTH "SCHPYM 6 0, the Web Upload Yr/Mth"
        numeric FRANCHISE_ID "FID 3 0"
        numeric SCHOOL_NO "SCHSTR 3 0"
        char DISPATCH_FLAG "1A, 'A' on the add path (no record), 'B' on the existing-record path"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR, fills the screen control line at row 1"
        string SCREEN_NAME "CTLSCR, fills the screen control line at row 21"
    }
```

## 3. Entity Definitions

### 3.1 WEB_CLASS_SCHEDULE (SGMWSD)

Physical file SGMWSD, record name RSGMWSD, text "WMT Class Schedule", input
(externally described, keyed), definition staged (SGMWSD.pf in
_SUBPROGRAMS). This is the master of the web-published new class schedule
rows. Key (6 fields): schedule month (SGWMTH, 6 0, "Schedule YYYYMM"),
franchise/school ID (SGWSID, 3 0, "School ID"), school number (SGWSTR, 3 0,
"School Number"), course unit code (SGWCUN, 8A, "Course Unit Code"),
schedule date (SGWDTE, 8 0) and start time (SGWSTM, 4 0). In this module the
file is CHAINed by the 3-field key prefix (month, franchise ID, school
number) on the accept path only: the not-found indicator routes to the add
program (flag 'A'), a hit routes to the existing-record program (flag 'B').
Other fields: end time (SGWETM, 4 0), course fee (SGWFEE, 7 2), GST rate
(SGWGST, 5 2), school type (SGWTYP, 1A), record status (SGWSTS, 1A),
creation and update audit pairs (SGWCDT/SGWCTI/SGWCID,
SGWUDT/SGWUTI/SGWUID), web publish date (SGWPDT, 8 0) and web remove date
(SGWRDT, 8 0) -- the latter two added on 28 Sept 2007 "for user to
ADD/Remove Web published record" per the staged modification history -- and
class number (SGWCLS, 8 0), added on 05 Dec 2023 ("Recompile due to SGMWSD
add class#"). A companion logical file SGMWSDL6 (staged, SGMWSDL6.lf) is
keyed on the class number (SGWCLS); it is not referenced by this module.

### 3.2 LICENCEE_SCHOOL (SFCSTR)

Physical file SFCSTR, input, externally described, keyed by a 2-part key
(franchise ID, school number), chained in this module by the key list
(FID, SCHSTR). The definition is Not found (not staged). Field meanings
observed from the staged SFC667 source: school short name (SFLOSN, 8A),
school description (SFLOCD, shown beside the School/Store field on a hit in
both this module and SFC667), school location (SFMLOC), creation/update
audit fields (SFLCDT, SFLCTI, SFLCID, SFLUDT, SFLUDI, SFLUID). In this
module: existence check for the keyed/searched school under the keyed
franchise (miss: "Licencee School/Store not exist, please check !") and
description fill on a hit. The same file is the school list behind the Cmd
02 search (SFC667 reads it sequentially, filtered by the user's
authorization data).

### 3.3 FRANCHISE (SFCMST)

Physical file SFCMST, input, externally described, keyed by the franchise
ID, chained in this module by the 3-digit franchise field. The definition
is Not found (not staged). Field observed: franchise description (SFFRDS,
shown beside the Franchise ID field on a hit; the same field is used by
SFC667). In this module: existence check for the keyed franchise (miss:
"Franchise ID not exist, please check !") and description fill on a hit.

### 3.4 SCHEDULE_ENTRY_REQUEST (no physical file -- logical parameter set)

The accepted header as passed out of the entry screen. Members: internal
user number (INNUMB, 5 0, from the SGM580 access check), web upload
year/month (SCHPYM, 6 0), franchise ID (FID, 3 0), school number (SCHSTR,
3 0) -- these four are passed to both downstream programs -- and the
dispatch flag (1A): 'A' when the WMT Class Schedule lookup found no row
(passed to SWS542 with the other four), 'B' when the lookup found a row
(the flag is set in the program, but only the four parameters are passed to
SWS543). The business meaning of the flag values is Unable to determine
from source code (SWS542/SWS543 not staged); the dispatch condition
(record absent versus present) is proven from the staged source.

### 3.5 MENU_CONTROL (MENUCTL)

Physical file MENUCTL, input, optionally declared (IF), unkeyed in the
staged F-spec. Chained once at start on the literal key 1; the miss
indicator (99) is never tested, so the chain is not a gate. On a hit the
same-named fields merge into the display file's two control lines (CTLCTR
at row 1, CTLSCR at row 21, both declared in the DSPF with REFFLD to
MENUCTL). The staged F-spec declares no key field; the chain key structure
is Unable to determine from source code. Available (CTLSRC).

## 4. Relationship Descriptions

- FRANCHISE 1..n LICENCEE_SCHOOL: the licensee school master is keyed by
  franchise ID plus school number, so each school row belongs to exactly
  one franchise, and a franchise can run many licensee schools (proven by
  the 2-part chain key used in this module and in SFC667).
- LICENCEE_SCHOOL 1..n WEB_CLASS_SCHEDULE: every WMT Class Schedule row
  carries the franchise ID (second key field) and the school number (third
  key field), so each row belongs to one school; one school accumulates
  many rows across months, course units, dates and start times.
- SCHEDULE_ENTRY_REQUEST n..1 FRANCHISE / LICENCEE_SCHOOL: the accepted
  header must resolve to one existing franchise and one existing school
  under that franchise; the validation checks (BR-007, BR-008) enforce
  these before the request is handed down.
- SCHEDULE_ENTRY_REQUEST 0..n WEB_CLASS_SCHEDULE: the accept-time lookup
  selects zero or more rows by the 3-field key prefix; zero rows route to
  the add program, one or more rows route to the existing-record program.
  How SWS542/SWS543 handle the selected rows is Unable to determine from
  source code.
- MENU_CONTROL 1..0..1 SCHEDULE_ENTRY_REQUEST: the control record is read
  once at start for the screen chrome; it carries no scheduling data and
  its miss does not stop the run.

## 5. Key Design Notes

- The accept-time decision is an existence test on a 3-field key prefix of
  a 6-field key: the program asks "does this school have any WMT Class
  Schedule row for this month under this franchise?" and branches on the
  answer. The row-level detail (course unit, date, time) is the domain of
  the downstream programs (not staged).
- The web publish date and web remove date on each schedule row (added 28
  Sept 2007) are the publication switches for the web site; this module
  only triggers the downstream screens that maintain the rows. The
  class-number field and its logical file (SGMWSDL6, key SGWCLS) were added
  05 Dec 2023.
- The entry screen is read-only: four CHAINs (menu control, franchise,
  school, schedule) and no update opcodes. All writes, if any, happen in
  SWS542/SWS543 (Unable to determine from source code).
- The non-licencee sibling (SWS537, menu S706) is documented separately;
  the three file declarations commented out in the staged SWS541 source
  (BLSTR, CHUAL, GMCCUL1) belong to that family's school-based variant and
  are not part of this module's data model.
- The MENUCTL chain is screen-chrome plumbing, not data: same-named field
  merging (REFFLD) fills the two control lines.

## 6. Known Gaps and Migration Notes

- SFCSTR and SFCMST definitions are not staged: key field names (beyond the
  observed 2-part and 1-part keys) and full field lists are Unable to
  determine from source code.
- The exact meaning of SGWSID ("School ID" per the staged COLHDG) in the
  licencee context -- it is matched by the program's Franchise ID field --
  is Unable to determine from source code; the field label in the staged
  definition says "School ID" while this module chains it with the
  franchise ID.
- SWS542/SWS543 file usage (which rows they insert or update, how they set
  the web publish/remove dates) is Unable to determine from source code.
- On migration: the 3-field-prefix existence branch is a candidate for an
  explicit "add" versus "open" user choice; the licencee school and
  franchise masters are shared with the SFC667 search and the whole SFC
  licensee family, so they must be modelled once.
- The commented-out CHUAL declaration means the user-school access entity
  of the non-licencee variant is intentionally (or by drift) absent here;
  restoring it would add a USER_SCHOOL relationship to this model.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | section 2 of this document (and FS section 9A / 12.7) |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2; built from staged source SWS541CL.CLP, SWS541.RPG, SWS541FM.DSPF, SGMWSD.pf, SGMWSDL6.lf and the staged SFC667 source (interface read); entity names in business terms per the user mandate |
