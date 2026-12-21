# Generate Satellite Monthly Data

## Entity Relationship Diagram (Business View)

> **Module:** Generate Satellite Monthly Data (SFC781CL / SFC781)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC781CL_Generate_Satellite_Monthly_Data)
> **Physical Files:** SGMTRD, SFRUAL, SFCMST, SFLPRD, SFRDTL, MENUCTL (all read); SGM580 reads MENUPRF/SCHUSR/SCHUAL/SCHPAL on the controller's behalf; SFC781FM is a display file (not an entity); the accepted request is handed to the unstaged batch program SFC751 by SBMJOB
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
| SATELLITE_OUTLET | SFCMST (PF; DDS not staged) | 3-digit outlet id (CHAIN factor WFIDFR/WFIDTO 3S0) | Existence check for From/To ids + outlet name SFFRDS shown on the panel |
| SATELLITE_ID_ENTITLEMENT | SFRUAL (PF; DDS not staged) | starts with internal user number (SETLL factor INNUMB 5S0; KFLD pair user number + id) | Per-user authorized satellite ids; From/To pre-fill; "not authorised" guard |
| SCHOOL_MONTHLY_PROCESSING | SGMTRD (PF; DDS not staged) | current YYMM (CHAIN factor CURYM 6S0) | SGMPRD processing day drives the month-roll default |
| SATELLITE_MONTHLY_DATA | SFLPRD (PF; DDS not staged) | begins with year-month YYYYMM (SETLL factor YYMM 6S0) | "Already processed" guard for the generation month and id range |
| SATELLITE_ROYALTY_DETAIL | SFRDTL (PF; DDS not staged) | begins with year-month YYYYMM (SETLL factor YYMM 6S0) | "Records already created" guard (satellite id + item month SFRAYM) |
| MENU_CONTROL | MENUCTL (PF) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| USER_AUTHORIZATION | MENUPRF + SCHUSR + SCHUAL + SCHPAL (read inside SGM580) | User profile / user no / program name | Entry gate: SCH user, min level 1, program SFC781 |
| BATCH_GENERATION_REQUEST | (no physical file -- 4 text parameters handed to SFC751 by SBMJOB) | n/a | The one accepted run |

Note: this module is completely read-only -- it writes no database records.
The accepted request only creates a batch job; all data creation happens
inside the unstaged batch program SFC751.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SATELLITE_OUTLET ||--o{ SATELLITE_ID_ENTITLEMENT : "one row per entitled user and outlet -- inferred, unprovable from staged DDS"
    SATELLITE_OUTLET ||--o{ SATELLITE_MONTHLY_DATA : "processed monthly rows per outlet -- inferred, unprovable from staged DDS"
    SATELLITE_OUTLET ||--o{ SATELLITE_ROYALTY_DETAIL : "royalty detail rows per outlet -- inferred, unprovable from staged DDS"
    SCHOOL_MONTHLY_PROCESSING ||--o| BATCH_GENERATION_REQUEST : "processing day shifts the default generation month"
    USER_AUTHORIZATION ||--o| BATCH_GENERATION_REQUEST : "SGM580 gate must return OK"
    MENU_CONTROL ||--o| BATCH_GENERATION_REQUEST : "caption lines shown on the panel"
    BATCH_GENERATION_REQUEST }o--|| SATELLITE_MONTHLY_DATA : "already-processed guard by month and outlet range"
    BATCH_GENERATION_REQUEST }o--|| SATELLITE_ROYALTY_DETAIL : "records-already-created guard by month and item month"
    BATCH_GENERATION_REQUEST ||--o| SFC751_JOB : "SBMJOB with four text params, job name SFC751"

    SATELLITE_OUTLET {
        numeric SAT_ID "3-digit satellite outlet id"
        string SFFRDS "40-char outlet name shown on panel"
    }

    SATELLITE_ID_ENTITLEMENT {
        numeric USER_NUM "internal JDA user number, leading key part"
        numeric SAT_ID "satellite id SFULID"
    }

    SCHOOL_MONTHLY_PROCESSING {
        numeric YYMM "current year-month, key"
        numeric SGMPRD "TeacherPayroll and Royalty processing day"
    }

    SATELLITE_MONTHLY_DATA {
        numeric YYMM "generation year-month, leading key part"
        numeric SFLLID "satellite id of the processed row"
    }

    SATELLITE_ROYALTY_DETAIL {
        numeric YYMM "generation year-month, leading key part"
        numeric SFRLID "satellite id of the detail row"
        numeric SFRAYM "item year-month carried by the row"
    }

    USER_AUTHORIZATION {
        string USER_PROFILE "signed-on profile from RTVUSRPRF"
        numeric USRSCH "internal JDA user number"
        numeric USRLVL "access level from SCHUAL and SCHPAL"
        string CANCOD "OK or NO"
    }

    BATCH_GENERATION_REQUEST {
        numeric FROM_ID "Satellite Id From, 3 digits"
        numeric TO_ID "Satellite Id To, 3 digits"
        numeric GEN_YM "Generation year-month YYYYMM, 6 digits"
        numeric ITEM_YM "Item year-month YYYYMM, 6 digits"
    }

    SFC751_JOB {
        string JOB_NAME "SFC751"
        string PARAMS "four text values, from to gen item"
        string CONTENT "not staged -- unable to determine from source code"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption"
        string CONTROL_LINE_2 "footer caption"
    }
```

## 3. Entity Definitions

### 3.1 SATELLITE_OUTLET (SFCMST)

The franchise master for satellite outlets: one row per outlet, keyed by the
3-digit id the user types. This module chains it read-only for the From and
To ids (SFC781.RPG lines 116-119, 145-152, 169-176); a hit fills the name
field SFFRDS (40A) shown beside each id on the panel. The full record layout
and file key/DDS are "Unable to determine from source code." (file not
staged; the same file is used across the SFC family, e.g. S678/SFC753).

### 3.2 SATELLITE_ID_ENTITLEMENT (SFRUAL)

Per-user satellite entitlement list: which satellite ids a given internal
user may work with. The panel SETLLs it with the 5-digit user number and
walks it to end-of-file for the From/To pre-fill (lines 104-112), and chains
it with the (user number, id) pair for the From and To authorization checks
(KUAL1/KUAL2, lines 139-143, 162-167). The satellite id field is SFULID.
Full key structure and record layout: "Unable to determine from source
code." (DDS not staged; the SETLL/CHAIN factors indicate the key starts with
the user number).

### 3.3 SCHOOL_MONTHLY_PROCESSING (SGMTRD)

The school's monthly master record, chained once at start-up with the
current YYMM (line 81). Field SGMPRD carries the TeacherPayroll/Royalty
Processing Day (line 82); a missing record shows ERR,10 (lines 83-87).
Layout and remaining fields: "Unable to determine from source code."

### 3.4 SATELLITE_MONTHLY_DATA (SFLPRD)

Monthly satellite data in its processed state. SETLL by the generation
YYYYMM (line 285) proves the key begins with year-month; the scan tests
SFLLID (satellite id) against the From..To range (lines 287-291) to refuse
re-generation (ERR,8). A commented-out earlier CHAIN (lines 281-282) and the
200516 change note "Add fields in SFLPRD" indicate this file was extended
when the range-scan guard was introduced. Remaining layout: "Unable to
determine from source code."

### 3.5 SATELLITE_ROYALTY_DETAIL (SFRDTL)

Royalty detail records per satellite and month. SETLL by the generation
YYYYMM (line 303) proves the key begins with year-month; the scan tests
SFRLID (satellite id) in range and SFRAYM (item year-month) equal to the
entered Item month (lines 307-313) to refuse re-creation (ERR,9). The same
file is the monthly-data existence probe in sibling module S678/SFC753.
Remaining layout: "Unable to determine from source code."

### 3.6 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the panel (SFC781.RPG line
55; DSPF REFFLD references at lines 20 and 27). Layout maintenance happens
outside this module.

### 3.7 USER_AUTHORIZATION (MENUPRF/SCHUSR/SCHUAL/SCHPAL via SGM580)

The controller's gate: SGM580 resolves the signed-on profile in MENUPRF to
the internal JDA user number, reads SCHUSR/SCHUAL for the user's access
level and SCHPAL for the program access level of 'SFC781', and answers with
cancel code 'OK'/no. The four files are read inside SGM580 (staged), never
by this module directly.

### 3.8 BATCH_GENERATION_REQUEST (logical)

The parameter set handed to SFC751 on F7: Satellite Id From, Satellite Id
To, Generation Year/Month and Item Year/Month, all converted to 3/3/6/6-
character text by the controller (SFC781CL.CLP lines 59-63, 67-68). There is
no persistent request record -- nothing survives the program except the
submitted job.

## 4. Relationship Descriptions

- SATELLITE_OUTLET to SATELLITE_ID_ENTITLEMENT / SATELLITE_MONTHLY_DATA /
  SATELLITE_ROYALTY_DETAIL are INFERRED 1-to-many (entitlement rows,
  processed rows and detail rows each reference an outlet id). They cannot
  be proven from staged DDS because none of the file layouts is staged; the
  panel uses only the id fields SFFRDS/SFULID/SFLLID/SFRLID.
- A BATCH_GENERATION_REQUEST references one SATELLITE_OUTLET at each
  endpoint (validated ids), is conditioned by one
  SCHOOL_MONTHLY_PROCESSING row (the processing-day month roll), and is
  refused if it intersects existing SATELLITE_MONTHLY_DATA or
  SATELLITE_ROYALTY_DETAIL rows for the generation month.
- USER_AUTHORIZATION precedes any BATCH_GENERATION_REQUEST: without cancel
  code 'OK' from SGM580 the panel is never shown, and without SFRUAL rows
  for the endpoints no request can be accepted.
- MENU_CONTROL only decorates the panel.
- On accept the request produces exactly one SFC751_JOB via SBMJOB; what
  that job does to the entities above is "Unable to determine from source
  code." (SFC751 not staged).

## 5. Key Design Notes

1. The module is a pure reader plus one job submission: six input files,
   zero writes; the only side effect is the detached batch job.
2. The two duplicate guards are intentionally decoupled: SFLPRD blocks a
   month already in the processed state, SFRDTL blocks a month whose detail
   records already exist for the item month -- both scanned per satellite id
   across the whole range, not just the endpoints.
3. The generation engine is shared: the same SFC751 job is submitted by the
   licensee twin S672 (SFC752CL) with the identical four-parameter shape,
   so SFC751's contract is the only cross-module coupling in this module.
4. The entitlement entity (SFRUAL) makes this module stricter than its
   sibling S678/SFC753, which has no per-outlet check at all.

## 6. Known Gaps and Migration Notes

- SFC751 and the DDS of SFCMST, SFRUAL, SGMTRD, SFLPRD, SFRDTL are not
  staged: entity attributes beyond the id/name/month fields above, full
  keys and the generation semantics are "Unable to determine from source
  code." Rebuild requirements must recover these from the live system.
- The endpoint-only entitlement check (From and To in SFRUAL, nothing in
  between) is a design gap a migration could close cheaply by validating the
  whole range.
- The staged SFC781.RPG I-spec is missing the definitions of the C-spec
  fields (ERROR, CURYM, DAY, MTH, PDAY, SCDATE, TTIME, WFRDSC, WTODSC,
  ERRFDT, XYYMM, ZYYMM, XCENT, XDATE, CURDTE, XGFNAM); their lengths/types
  are recoverable only from the display file and usage, where stated.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC781CL.CLP 72 lines, SFC781.RPG 343 lines, SFC781FM.DSPF 80 lines). |
