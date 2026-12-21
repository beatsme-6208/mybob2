# Generate Licensee Monthly Data

## Entity Relationship Diagram (Business View)

> **Module:** Generate Licensee Monthly Data (SFC752CL / SFC752)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC752CL_Generate_Licensee_Monthly_Data)
> **Physical Files:** SFCMST, SFRUAL, SFLPRD, SFRDTL, SGMTRD, MENUCTL (all read-only here); OPTIONS is read by MENU16 on the controller's behalf; SFC752FM is a display file (not an entity)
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
| LICENSEE_OR_SATELLITE | SFCMST | Licensee/satellite id (3 digits) | Proves the typed id exists; supplies the 40-char description SFFRDS |
| USER_LICENSEE_ACCESS | SFRUAL | User number + licensee/satellite id | Which licensee ids the operator's user number may use; seeds and validates the range |
| MONTHLY_PERIOD_REGISTER | SFLPRD | Year/month (first key field, name unknown) + licensee id | A row for an id + month means that month is already processed |
| MONTHLY_DATA_DETAIL | SFRDTL | Year/month (SFRAYM) + licensee id (SFRLID) | The generated monthly detail rows; presence blocks a repeat run |
| PROCESSING_DAY_SETUP | SGMTRD | Processing Yr/Mth SGMYMN | Payroll processing day SGMPRD drives the default month (SGMRYD royalty day is not read) |
| OPERATOR_USER | MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580 | User profile / internal user number | Authorization and the internal user number used as the access-list key |
| MENU_CONTROL | MENUCTL (record 1) | Control record 1 | Header and control-line captions on the panel |
| SYSTEM_OPTION | OPTIONS (read via MENU16, option 8228) | Option number | Intended target job queue -- value resolved but never applied |
| GENERATION_JOB_REQUEST | (no physical file -- the four parameters handed to SFC751) | n/a | Id from, id to, "actual" year/month, generate year/month |

This module **writes nothing**: all seven file specifications in SFC752.RPG
(lines 13-19) are input-only. The rows this panel looks for in
MONTHLY_PERIOD_REGISTER and MONTHLY_DATA_DETAIL are created elsewhere --
"Unable to determine from source code." (the batch job SFC751 is not staged).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD** (mermaid source; no image rendered in this markdown-only build)

```mermaid
erDiagram
    OPERATOR_USER ||--o{ USER_LICENSEE_ACCESS : "access rows registered against the user number"
    LICENSEE_OR_SATELLITE ||--o{ USER_LICENSEE_ACCESS : "id appears in the access list"
    LICENSEE_OR_SATELLITE ||--o{ MONTHLY_PERIOD_REGISTER : "one register row per licensee per month"
    LICENSEE_OR_SATELLITE ||--o{ MONTHLY_DATA_DETAIL : "generated rows per licensee per month"
    MONTHLY_PERIOD_REGISTER ||--o{ MONTHLY_DATA_DETAIL : "same licensee and month means already produced"
    PROCESSING_DAY_SETUP ||--o| GENERATION_JOB_REQUEST : "payroll processing day drives the default month"
    USER_LICENSEE_ACCESS ||--o{ GENERATION_JOB_REQUEST : "endpoints seed and validate the requested range"
    SYSTEM_OPTION ||--o| GENERATION_JOB_REQUEST : "option 8228 names the intended job queue but is not applied"
    MENU_CONTROL ||--o| GENERATION_JOB_REQUEST : "caption lines shown on the request panel"

    OPERATOR_USER {
        numeric INNUMB "internal user number from SGM580"
        string ASUSR "signed-on profile passed to SGM580"
        numeric USRLVL "user access level returned, unused"
    }

    LICENSEE_OR_SATELLITE {
        numeric WFIDFR "requested range start id"
        numeric WFIDTO "requested range end id"
        string SFFRDS "licensee description shown on screen"
    }

    USER_LICENSEE_ACCESS {
        numeric SFULID "licensee id granted to the user"
    }

    MONTHLY_PERIOD_REGISTER {
        numeric SFLLID "licensee id already registered for the month"
    }

    MONTHLY_DATA_DETAIL {
        numeric SFRAYM "year and month of the generated row"
        numeric SFRLID "licensee id of the generated row"
    }

    PROCESSING_DAY_SETUP {
        numeric SGMYMN "processing year and month - key"
        numeric SGMPRD "payroll processing day of month"
        numeric SGMRYD "royalty processing day of month - unused here"
        string SGMDSC "description"
    }

    GENERATION_JOB_REQUEST {
        string ID_FROM "id from as character 3"
        string ID_TO "id to as character 3"
        string ACTYM "actual year month - duplicate of YYMM"
        string YYMM "generate year month yyyymm"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "target job queue - resolved but not used"
    }

    MENU_CONTROL {
        string CTLCTR "centred system name caption"
        string CTLSCR "screen caption line"
        string CTLNAM "system name copied to XGFNAM and never shown"
    }
```

## 3. Entity Definitions

### 3.1 LICENSEE_OR_SATELLITE (SFCMST)

The franchise/licensee master: one row per licensee or satellite id, carrying at
least the 40-character description `SFFRDS`. This program chains it for the two
range endpoints (SFC752.RPG lines 114-117 for the defaults, 142 and 165 for the
accepted values). Added to the program by the 2015 change; its DDS is not
staged, so the full layout is "Unable to determine from source code." Other
staged programs of the same family (SFC659, SFC667, SFC742, SFC753, SXM626 and
others) read the same file, which confirms its role as the master.

### 3.2 USER_LICENSEE_ACCESS (SFRUAL)

The entitlement table between an internal user number and the licensee/satellite
ids that user may work with. The program uses it three ways: SETLL/READE for all
rows of the user to derive the default range (lines 103-112), and two keyed
chains -- user number + Id From, user number + Id To -- as the authority check
(lines 136, 158). The only field referenced by name is `SFULID`; the DDS is not
staged.

### 3.3 MONTHLY_PERIOD_REGISTER (SFLPRD)

Read with `SETLL`/`READE` on a 6-digit year/month key, so the first key field of
the file is a year/month (field name unknown -- DDS not staged). Each row
references a licensee id `SFLLID`. A row for an id inside the requested range is
treated as "this licensee's data for that month has already been processed"
(ERR,8). The same file is read by the downstream family members SFC703, SFC707,
SFC776, SFC809 and STC687 (staged), which is consistent with a monthly
licensee-period register; the RPG header's 2016 note "Add fields in SFLPRD"
records field additions that this program does not use.

### 3.4 MONTHLY_DATA_DETAIL (SFRDTL)

The generated monthly detail records: `SFRAYM` (year/month) and `SFRLID`
(licensee id) are the two fields this program reads. Presence for the month and
a licensee inside the range means the records exist already (ERR,9). Written by
the generation job -- "Unable to determine from source code."

### 3.5 PROCESSING_DAY_SETUP (SGMTRD)

"Teacher Payroll/Royalty Processing Dates File" (staged DDS `_SUBPROGRAMS\SGMTRD.pf`):
keyed by `SGMYMN` (processing Yr/Mth) with `SGMPRD` (payroll processing day),
`SGMRYD` (royalty processing day), `SGMDSC` and created/updated audit fields.
SFC752 chains the current month's record once at start-up and uses only
`SGMPRD`; a missing record produces ERR,10 and leaves the processing day at 0.

### 3.6 OPERATOR_USER (MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580)

Outside the module: `SFC752CL` hands the signed-on profile to `SGM580`, which
resolves it to an internal user number and decides the access level. The panel
receives only the internal user number (`INNUMB`) and uses it as the SFRUAL key.

### 3.7 MENU_CONTROL (MENUCTL)

Record 1 (chained at line 55, return indicator never tested) supplies `CTLCTR`
(row 1 caption) and `CTLSCR` (row 21 caption) to the screen; `CTLNAM` is copied
into `XGFNAM`, which is never displayed. Staged DDS shows RMENUCTL with CTLNAM,
CTLCTR, CTLSHT, CTLSCR and CTLUS1-5, but no key field, so the CHAIN key itself
is "Unable to determine from source code."

### 3.8 SYSTEM_OPTION (OPTIONS via MENU16)

Option 8228 is read by the controller through MENU16 and is intended to name the
job queue; the SBMJOB that follows does not use it (BR-05 of the wiki).

### 3.9 GENERATION_JOB_REQUEST (logical)

The hand-off to the batch job: four character values -- id from, id to, "actual"
year/month and generate year/month -- submitted as `CALL PGM(SFC751)` with job
name SFC751. No persistent request record exists: if the operator cancels or the
checks fail, there is nothing to clean up.

## 4. Relationship Descriptions

- OPERATOR_USER owns 0..n USER_LICENSEE_ACCESS rows. Zero rows means no default
  range and, in practice, no usable request at all.
- LICENSEE_OR_SATELLITE is referenced by USER_LICENSEE_ACCESS, and is the entity
  the requested range selects: every id between From and To, whether or not the
  user is entitled to it, is inside the request.
- For each licensee there is at most one MONTHLY_PERIOD_REGISTER row and 0..n
  MONTHLY_DATA_DETAIL rows per month; both are used as existence tests only
  ("already produced"), never as data sources.
- PROCESSING_DAY_SETUP influences only the default value of the request's month;
  it is not re-read for the month the operator actually enters.
- GENERATION_JOB_REQUEST is the transient entity that ties the whole request
  together and is consumed by SFC751 (not staged).

## 5. Key Design Notes

1. Two independent "already produced" registers are tested for the same
   condition (SFLPRD and SFRDTL) with near-identical scan code; a hit in either
   one rejects the entire range.
2. Entitlement is modelled as a per-user list of licensee ids, but the request
   is a closed range -- the model and the request shape do not match, which is
   the root of the endpoint-only authorization gap.
3. Nothing is persisted by this module, so the entity links above are all
   read-side; the write-side of MONTHLY_PERIOD_REGISTER and MONTHLY_DATA_DETAIL
   belongs to SFC751.
4. The request carries the month twice ("actual" and "generate"); for the
   licensee variant they are always equal, so one of the two parameters is
   redundant as produced by this module.

## 6. Known Gaps and Migration Notes

- SFC751 (unstaged) owns the creation of MONTHLY_PERIOD_REGISTER /
  MONTHLY_DATA_DETAIL rows and any per-id entitlement re-check -- "Unable to
  determine from source code."
- SFLPRD, SFRDTL, SFCMST and SFRUAL DDSs are not staged; key structures are
  inferred from SETLL/CHAIN/READE usage in this and sibling programs. A rebuild
  should re-derive them from the live system before any schema work.
- MENUCTL's staged DDS shows no key field although the program chains it -- the
  physical key is unknown here.
- SYSTEM_OPTION 8228 can be retired or honoured; today it is documentation only.
- PROCESSING_DAY_SETUP's royalty day (SGMRYD) exists but is unused here; decide
  explicitly whether royalty processing has its own cut-off in a rebuild.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg -- not rendered (markdown-only build) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | First Business View ERD for S672, built from SFC752CL.CLP, SFC752.RPG, SFC752FM.DSPF plus the staged MENUCTL.PF and SGMTRD.PF layouts and the staged SGM580/DAT506/DAT507/DAT508/SGM525 utilities for call contracts. |
