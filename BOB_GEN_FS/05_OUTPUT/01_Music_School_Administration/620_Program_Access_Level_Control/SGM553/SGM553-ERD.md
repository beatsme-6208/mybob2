# Program Access Level Control
## Entity Relationship Diagram (Business View)
> **Module:** Program Access Level Control (SGM553CL / SGM553)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHPAL, MENUCTL, MENUPRF, SCHUSR, SCHUAL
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
| Program Access Level | SCHPAL | Program name | The maintained table: one row per program with its required access level |
| User Access Level | SCHUAL | User number + school number | The user's access level, compared against the program level by the authority check |
| School User | SCHUSR | User number | Registered school users; existence check at entry |
| Menu User Profile | MENUPRF | User profile (AS/400 ID) | Maps the signed-in AS/400 user to the internal school user number |
| Menu Control | MENUCTL | Control key | System name (centered) and screen name shown in the screen header |

The first entity is owned by this module. The remaining four are context entities:
they are read by the entry authority check (SGM580, staged in `_SUBPROGRAMS`) that
guards the module, and their layout is documented here from the staged file
definitions so the authorisation logic is fully traceable.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MENU_USER_PROFILE ||--|| SCHOOL_USER : "maps signed-in user to"
    SCHOOL_USER ||--o{ USER_ACCESS_LEVEL : "holds level per school"
    USER_ACCESS_LEVEL ||--o{ PROGRAM_ACCESS_LEVEL : "checked against at entry"
    MENU_CONTROL ||--o| PROGRAM_ACCESS_LEVEL : "headers the maintenance screen"

    MENU_USER_PROFILE {
        string UserProfile "AS/400 user ID, key"
        int UserNumber "internal school user number"
        string DefaultMenu
        string DefaultJobDescription
        int DefaultGLCompany
    }
    SCHOOL_USER {
        int UserNumber "key"
        string UserName
        string UserPassword
        date CreatedDate
        time CreatedTime
        int CreatedBy
        date UpdatedDate
        time UpdatedTime
        int UpdatedBy
    }
    USER_ACCESS_LEVEL {
        int UserNumber "with school number, key"
        int SchoolNumber
        int UserAccessLevel
        string DefaultFlag "Y row supplies the level"
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName "key"
        int ProgramAccessLevel
        int SpecialAccessLevel
        date CreatedDate
        time CreatedTime
        int CreatedBy
        date UpdatedDate
        time UpdatedTime
        int UpdatedBy
    }
    MENU_CONTROL {
        string SystemName
        string SystemNameCentered
        string ShortName
        string ScreenName
    }
```

## 3. Entity Definitions

### 3.1 Program Access Level (SCHPAL)

The table maintained by this module. Unique on program name.

| Field | Type | Business meaning |
|---|---|---|
| Program name (SCHPGM) | Char 8 | The controlled program (key) |
| Program Access Level (SCHPCL) | Numeric 1 0 | Minimum user access level required to run the program |
| Special Access Level (SCHPSL) | Numeric 1 0 | Special access level for the program (returned to the caller by the authority check; consumer not traceable in staged source) |
| Created Date (SCPCDT) | Numeric 8 0 | Date the row was created |
| Created Time (SCPCDI) | Numeric 6 0 | Time the row was created |
| Created By (SCPCID) | Numeric 5 0 | User number that created the row |
| Updated Date (SCPUDT) | Numeric 8 0 | Date the row was last updated |
| Updated Time (SCPCTI) | Numeric 6 0 | Time the row was last updated |
| Updated By (SCPUID) | Numeric 5 0 | User number that last updated the row |

### 3.2 User Access Level (SCHUAL)

Read by the entry authority check; not modified by this module.

| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | Numeric 5 0 | School user (key part 1) |
| School number (STRNUM) | Numeric 3 0 | School the level applies to (key part 2) |
| User Access Level (SCHALN) | Numeric 1 0 | The user's access level for the school |
| Default Flag (SCHDFS) | Char 1 | 'Y' marks the row whose level is used by the authority check |

### 3.3 School User (SCHUSR)

Read by the entry authority check; not modified by this module.

| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | Numeric 5 0 | Internal school user number (key) |
| User Name (SCHNAM) | Char 30 | Display name of the school user |
| User Password (SCHPAS) | Char 12 | Stored password (loaded by the authority check; no password pass is made from this module) |
| Created/Updated Date, Time, By (SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID) | various | Audit fields for the user master row |

### 3.4 Menu User Profile (MENUPRF)

Read by the entry authority check; not modified by this module.

| Field | Type | Business meaning |
|---|---|---|
| User profile (MENPRF) | Char 10 | Signed-in AS/400 user ID (key) |
| User Number (MENUSR) | Numeric 5 0 | Internal school user number the profile maps to |
| Default Menu (MENDEF) | Char 6 | Default menu for the user |
| Default Job Description (MENJBD) | Char 10 | Default job description |
| Override Outq (MENPRQ) | Char 10 | User's override output queue |
| Override JobQ (MENUJQ) | Char 10 | User's override job queue |
| Default GL Company (MENCMP) | Numeric 3S 0 | Default general ledger company |

### 3.5 Menu Control (MENUCTL)

Read by the main program for the screen header (and by the authority check).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | Char 40 | System name |
| System Name Centered (CTLCTR) | Char 40 | Centered header line shown at the top of the screen |
| Short Name (CTLSHT) | Char 10 | Short system name |
| Screen Name (CTLSCR) | Char 78 | Screen name shown in the header |
| FastPath Users 01-05 (CTLUS1..CTLUS5) | Char 10 each | Fastpath user assignments (not used by this module) |

## 4. Relationship Descriptions

- **MENU_USER_PROFILE -- SCHOOL_USER:** the signed-in AS/400 user ID (profile key)
  maps one-to-one to an internal school user number; the authority check fails if
  either side is missing.
- **SCHOOL_USER -- USER_ACCESS_LEVEL:** a school user can hold one access level row
  per school; the row flagged 'Y' (default) supplies the user's access level used in
  every comparison.
- **USER_ACCESS_LEVEL -- PROGRAM_ACCESS_LEVEL:** at entry to any school program, the
  user's level is compared with the program's level for the calling program name.
  This is a many-to-many logical check (one user level against many program rows
  over time), not a physical key relationship.
- **MENU_CONTROL -- PROGRAM_ACCESS_LEVEL (display only):** the single menu control
  record supplies the system name (centered) and screen name shown on the
  maintenance screen; it has no data relationship to the table.

## 5. Key Design Notes

- This module is the maintenance front end for a single entity, the program access
  level table. All other entities shown are part of the entry authorisation context
  (SGM580) and are read-only here.
- The program access level table is UNIQUE on program name: a program can be
  controlled by at most one row.
- The user number returned by the authority check (5 digits) matches the width of
  the created-by/updated-by fields of the program access level table and is passed
  to the add/change sub-screen (SGM554), indicating it is the audit identity for
  changes (the write itself is in SGM554, not staged).
- The table guards its own maintenance screen: the entry check looks up 'SGM553' in
  the table, so a row for 'SGM553' controls who can maintain the table.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.

## 6. Known Gaps and Migration Notes

- SGM554 (add/change), SGM555 (search) and SGM556 (print) are not staged; any
  entities they use beyond SCHPAL are "Unable to determine from source code."
- The consumer of the special access level field (SGM580 returns it to the caller;
  this controller ignores it) is "Unable to determine from source code."
- No change-history entity exists for access level changes in the staged source;
  migration to a modern RBAC design should add an audit trail table.
- MENUCTL fields beyond those shown (control values used by other modules) are not
  documented here as they are not used by this module.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SGM553CL.CLP, SGM553.RPG, SGM553FM.DSPF, SCHPAL.pf, and the staged SGM580 authority check (SGM580.rpg/SGM580FM.dspf) |
