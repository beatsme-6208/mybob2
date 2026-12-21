# Studio Charge Listing
## Entity Relationship Diagram (Business View)
> **Module:** Studio Charge Listing (SRM511CL / SRM511)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, MENUCTL, SCHUAL (via SGM527), MKTSLP (via SGM527, not staged), TBLSTX (via SGM527, not staged), SRM511FM (display, not staged)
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
| School Selection Screen | SRM511FM (display file; staged source is a placeholder stub) | Not applicable | The single screen of the module: school number entry, school name display, status flag, error message area. Layout: Unable to determine from source code. |
| Store/School Master | TBLSTR | Store Number | School number validation and school name display (the "school" selection is keyed against the MMS Store Table). Available (MMSRC; staged extract in _SUBPROGRAMS) |
| Menu Control | MENUCTL | Key field not in staged extract | Screen header record fetched at start (constant key 1). Available (CTLSRC; staged extract in _SUBPROGRAMS, 10 lines) |
| User Access Level Control | SCHUAL | User Number + Store Number | First authority source consulted by SGM527 for the per-school check. Available (staged in _SUBPROGRAMS) |
| Sales Team/Staff File | MKTSLP | Not staged | Second authority source consulted by SGM527 (chain-type 'C' scan). Not found |
| School Status Authority Table | TBLSTX | School number (inferred) | Authority flag checked by SGM527 during the chain-authority scan. Not found |
| Batch Listing Request | (parameter handoff to SRM512) | Not applicable | The school number, JDA user ID and status flag passed to the batch job. SRM512 not staged -- downstream use: Unable to determine from source code. |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_SELECTION_SCREEN {
        numeric SCHOOL_NUMBER "input, school/store number"
        char SCHOOL_NAME "displayed from store table or All Schools text"
        char STATUS_FLAG "input, blank or A"
        char ERROR_MESSAGE "displayed on validation failure"
        date SYSTEM_DATE "retrieved via date utilities"
    }
    STORE_SCHOOL_MASTER {
        numeric STORE_NUMBER "key, 3 digits"
        char STORE_NAME "displayed as school name"
        char ADDRESS_FIELDS "address and retail fields in staged extract"
    }
    MENU_CONTROL {
        char SYSTEM_NAME "system name"
        char SCREEN_NAME "screen name"
        char SHORT_NAME "short name"
    }
    USER_ACCESS_LEVEL {
        numeric USER_NUMBER "key part 1, 5 digits"
        numeric STORE_NUMBER "key part 2, 3 digits"
        numeric ACCESS_LEVEL "user access level"
        char DEFAULT_FLAG "default flag"
    }
    SALES_TEAM_STAFF_FILE {
        numeric USER_NUMBER "user scanned by authority check"
        char MARKETING_TYPE "C = chain authority"
    }
    SCHOOL_STATUS_AUTHORITY {
        numeric SCHOOL_NUMBER "school key, inferred"
        char AUTHORISED_FLAG "Y = authorised"
    }
    BATCH_LISTING_REQUEST {
        numeric SCHOOL_NUMBER "zero when All Schools selected"
        numeric USER_ID "JDA user ID from authority check"
        char STATUS_FLAG "blank or A"
    }
    SCHOOL_SELECTION_SCREEN ||--o| STORE_SCHOOL_MASTER : "validates school number against"
    MENU_CONTROL ||--|| SCHOOL_SELECTION_SCREEN : "supplies screen header to"
    SCHOOL_SELECTION_SCREEN }o--|| USER_ACCESS_LEVEL : "per-school authority check queries"
    USER_ACCESS_LEVEL }o--|| STORE_SCHOOL_MASTER : "grants access level for school"
    SALES_TEAM_STAFF_FILE }o--o{ SCHOOL_STATUS_AUTHORITY : "chain-authority scan joins"
    SCHOOL_STATUS_AUTHORITY }o--|| STORE_SCHOOL_MASTER : "flags authority per school"
    SCHOOL_SELECTION_SCREEN ||--|| BATCH_LISTING_REQUEST : "hands selection to batch job"
```

## 3. Entity Definitions

### 3.1 School Selection Screen (SRM511FM display file -- NOT STAGED)

The staged SRM511FM.DSPF is a placeholder stub (243 bytes), so the record layout, field
positions, labels and colours are: Unable to determine from source code. The fields below
are inferred from how the staged program uses them (parameter declarations and calculation
operations only).

| Field | Type | Business meaning |
|---|---|---|
| School Number (XTDSTR) | Numeric, entered by user | School/store number to list charges for; blank means All Schools |
| School Name (XTDSTT) | Char 30, output | Store name copied from the store table on a successful lookup, or the text "All Schools" when the number is blank |
| Status Flag (XSTSF) | Char 1, input | Status selection; only blank or 'A' accepted |
| Error Message (ERROR) | Char, output | Error text copied from the program's message table on validation failure |
| Command Key (XCMDKY) | Char 2, input/output | Carries the key pressed (return 'KA' or confirm 'KG') between screen and controller |
| User Number (INNUMB / USRID) | Char 50 | The JDA user ID returned by the authority check at module entry; passed to the authority check |
| System Date (QDATE, SYSDAT) | Date fields | Current system date retrieved via the date utilities (DMY system format; with century) |

Record format name as staged in the program listing: SCRN1 (the EXFMT operation names it).

### 3.2 Store/School Master (TBLSTR)

Staged extract (TBLSTR.pf, BIBASSRC/MMSRC; "MMS Store Table", UNIQUE). The extract carries
address, commission, service-centre and retail fields; only the fields used by this module
are listed.

| Field | Type | Business meaning |
|---|---|---|
| Store Number (STRNUM, key) | Numeric 3, zoned | The school/store number; the key the screen validation chains on |
| Store Name (STRNAM) | Char 30 | Displayed as the school name after a successful lookup |
| Address and retail fields (STADD1..3, STZIP, etc.) | Various | Not used by this module; full layout in the staged extract |

### 3.3 Menu Control (MENUCTL)

Staged extract (MENUCTL.pf, BIBASSRC/CTLSRC, 10 lines; key field not in the extract).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | Char 40 | System name |
| Centered System Name (CTLCTR) | Char 40 | System name centered |
| Short Name (CTLSHT) | Char 10 | Short name |
| Screen Name (CTLSCR) | Char 78 | Screen name; the module chains the record with constant key 1 (screen header record) |
| Fast-Path User 01..05 (CTLUS1..CTLUS5) | Char 10 each | Fast-path user slots |

### 3.4 User Access Level Control (SCHUAL)

Staged definition (SCHUAL.pf + logical views SCHUALL1.lf, SCHUALL2.lf in _SUBPROGRAMS;
"User Access Level Control", UNIQUE).

| Field | Type | Business meaning |
|---|---|---|
| User Number (SCHNUM, key part 1) | Numeric 5 | The JDA user ID whose access is being checked |
| Store Number (STRNUM, key part 2) | Numeric 3 | The school/store the access applies to |
| User Access Level (SCHALN) | Numeric 1 | The access level granted |
| Default Flag (SCHDFS) | Char 1 | Default flag (SCHUALL1 orders by it descending) |

SGM527 chains SCHUAL on User Number + Store Number; a hit means the user is authorised for
that school (authority flag 'Y' returned to the screen program).

### 3.5 Sales Team/Staff File (MKTSLP) -- NOT STAGED

Not found in staging. Fields inferred from the staged SGM527 source only:

| Field | Type | Business meaning |
|---|---|---|
| User Number (scan start key) | Numeric | The JDA user ID; SGM527 positions on it and reads forward |
| Marketing Type (MKSTYP) | Char 1 | 'C' = chain authority record (the only type SGM527 acts on; region/district/store variants are commented out) |
| Other fields | Unknown | Unable to determine from source code. |

### 3.6 School Status Authority Table (TBLSTX) -- NOT STAGED

Not found in staging. Fields inferred from the staged SGM527 source only:

| Field | Type | Business meaning |
|---|---|---|
| School Number (chain key) | Numeric | Chained on the selected school number |
| Authorised Flag (STBSCI) | Char 1 | 'Y' = school authorisation flag set; only 'Y' grants access in the scan |
| Other fields | Unknown | Unable to determine from source code. |

### 3.7 Batch Listing Request (parameter handoff to SRM512) -- SRM512 NOT STAGED

Not a file: the three parameters the controller passes to batch program SRM512 when it
submits the job.

| Field | Type | Business meaning |
|---|---|---|
| School Number (ZTDSTR) | Numeric 3 (controller char 3) | The selected school number; zero/blank when All Schools was selected |
| JDA User ID (ZUSRID) | Char 5 (controller) | The user ID returned by the entry authority check (SGM580) |
| Status Flag (XSTSF) | Char 1 | Blank or 'A' |

What SRM512 does with these parameters (files read, sort order, print layout): Unable to
determine from source code.

## 4. Relationship Descriptions

- School Selection Screen to Store/School Master (lookup): the entered school number is
  chained against the store table; not-found blocks the selection with "school number is not
  valid."; found supplies the displayed store name.
- Menu Control to School Selection Screen (1:1): the screen header record (constant key 1)
  is fetched at start; the display mapping of its fields is: Unable to determine from source
  code (display file not staged).
- School Selection Screen to User Access Level Control (authority query): for a non-blank
  school number, the per-school check queries the access-level control keyed on the user's
  JDA user ID and the store number; a hit grants access.
- User Access Level Control to Store/School Master (many-to-one): each access-level record
  references one store number; the store table remains the master the record points at.
- Sales Team/Staff File to School Status Authority Table (chain-authority scan): when no
  access-level record exists, SGM527 scans the sales team/staff file for chain-type ('C')
  records of the user and, for each, checks the school status authority table for the
  selected school; an authorised flag ('Y') grants access.
- School Status Authority Table to Store/School Master (many-to-one): the authority flag is
  stored per school number.
- School Selection Screen to Batch Listing Request (handoff): on confirm, the selected school
  number, the user's JDA user ID and the status flag are handed to the controller, which
  submits them to batch job SRM512. Downstream use: Unable to determine from source code.

## 5. Key Design Notes

1. The module is a selection-and-submission shell: the data model covers only the selection
   gates. The studio charge listing itself is produced by SRM512 (not staged).
2. "School" and "store" are the same entity in this family: the school number is keyed
   against the MMS Store Table (TBLSTR) and the User Access Level Control (SCHUAL).
3. Authorisation is two-tier: module entry (SGM580, school environment) and per-school
   (SGM527, via SCHUAL or the chain-authority scan). A blank school number bypasses the
   second tier entirely (All Schools).
4. The batch handoff is a fixed three-parameter record with job name SRM512; the job queue
   is configuration data (menu option 8228), not source.
5. The staged SRM511.RPG listing contains only H, F, E and C specifications -- no I-spec or
   D-spec field definitions -- so field lengths and types beyond the parameter declarations
   and opcode usage are inferred: Unable to determine from source code.

## 6. Known Gaps and Migration Notes

| Gap | Detail |
|---|---|
| SRM511FM not staged | SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Screen entity is inferred from program usage only |
| SRM512 not staged | Batch listing entity: files read, layout, print behaviour all Unknown |
| SGM526 not staged | School search program (Cmd 02) is a placeholder stub; search behaviour: Unable to determine from source code. |
| MKTSLP not found | Sales team/staff file structure inferred from SGM527 usage only |
| TBLSTX not found | School status authority table structure inferred from SGM527 usage only |
| MENUCTL extract partial | 10-line extract; key field not visible; the module chains it with constant key 1 |
| No field definitions in staged RPG listing | SRM511.RPG staging omits I-spec/D-spec sections; field types inferred from PARM declarations and opcodes |
| SCHUALL2 key order | SCHUALL2 orders STRNUM before SCHNUM (SCHUALL1 orders SCHNUM, SCHDFS desc, STRNUM); neither view is used by the SRM511 call path |

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 12, module S720) |