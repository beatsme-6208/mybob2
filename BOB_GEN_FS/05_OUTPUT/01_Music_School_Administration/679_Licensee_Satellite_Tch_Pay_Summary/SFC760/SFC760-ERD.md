# Licensee/Satellite Tch Pay Summary

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Tch Pay Summary (SFC760CL / SFC760)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC760CL_LicenseeSatellite_Tch_Pay_Summary)
> **Physical Files:** SFRUAL, SFCMST, MENUCTL, OPTIONS (via MENU16); SFC760FM is a display file (not an entity); SGM580 resolves the user on this module's behalf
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
| USER | (resolved by SGM580; no file read in this module) | Signed-on profile | Supplies the internal user number (INNBR) that drives the allocation scan and identifies the requester to the batch job |
| USER_LICENSEE_ALLOCATION | SFRUAL | Internal user number + licensee ID (key names not visible; field SFULID is the licensee ID) | Pre-fill of Id From/Id To and endpoint authorization |
| LICENSEE_SATELLITE | SFCMST | Licensee/satellite ID (3-digit numeric) | ID existence check and description (SFFRDS) for each range endpoint |
| MENU_CONTROL | MENUCTL (record 1) | Control record no | Screen header/footer caption text (CTLCTR/CTLSCR) |
| SYSTEM_OPTION | OPTIONS (read via MENU16, option 8228) | Option number | Names the job queue the report job is submitted to |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to SFC758JQ) | n/a | User number, Id From, Id To, payroll year/month |

Note: this module writes nothing. The summary listing itself is produced by
SFC758JQ, whose data access is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_LICENSEE_ALLOCATION : "allocates licensee IDs to the user"
    LICENSEE_SATELLITE ||--o{ USER_LICENSEE_ALLOCATION : "allocated licensee ID"
    USER ||--o{ REPORT_JOB_REQUEST : "one request per accepted run"
    USER_LICENSEE_ALLOCATION ||--o{ REPORT_JOB_REQUEST : "range endpoints checked here"
    LICENSEE_SATELLITE ||--o{ REPORT_JOB_REQUEST : "range endpoints must exist"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    MENU_CONTROL ||--o| REPORT_JOB_REQUEST : "caption lines shown on the selection screen"

    USER {
        string PROFILE "signed-on profile (SDS)"
        numeric INNBR "internal user number from SGM580"
    }

    USER_LICENSEE_ALLOCATION {
        numeric USER_KEY "internal user number, key field, name not visible in staged usage"
        numeric SFULID "allocated licensee or satellite ID"
    }

    LICENSEE_SATELLITE {
        numeric ID_KEY "licensee ID, 3 digit key, name not visible in staged usage"
        string SFFRDS "licensee description"
    }

    REPORT_JOB_REQUEST {
        numeric USER_NO "internal user number 5 digit"
        numeric ID_FROM "Id From, 3 digit"
        numeric ID_TO "Id To, 3 digit"
        numeric PAYROLL_YM "teacher payroll YYYYMM, 6 digit"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "target job queue"
    }

    MENU_CONTROL {
        string CTLCTR "header caption, 40 chars"
        string CTLSCR "footer caption, 78 chars"
    }
```

## 3. Entity Definitions

### 3.1 USER (via SGM580)

The signed-on profile (RTVUSRPRF in the controller) resolved by the shared
access check SGM580 into an internal user number, user level and school
number. Only the internal user number is used by this module after entry: it
drives the allocation pre-fill, the endpoint authorization checks, and is the
first parameter handed to SFC758JQ.

### 3.2 USER_LICENSEE_ALLOCATION (SFRUAL)

Rows linking one internal user number to one licensee/satellite ID (field
SFULID). The program SETLL/READE-scans them by user number to derive the
first/last allocated ID (pre-fill) and CHAINs them by (user number, entered
ID) to authorize each range endpoint. The file's DDS is not staged; the key
field names are not visible from usage -- the rest of the layout is "Unable to
determine from source code."

### 3.3 LICENSEE_SATELLITE (SFCMST)

The licensee/satellite/franchise master: one row per ID with a description
(SFFRDS, shown beside the input field). CHAINed three times per pass (both
endpoints at validation, plus the pre-fill lookups). Its DDS is not staged;
beyond the key (3-digit numeric ID) and SFFRDS the layout is "Unable to
determine from source code."

### 3.4 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the screen (staged layout:
CTLNAM, CTLCTR 40, CTLSHT 10, CTLSCR 78, CTLUS1-5). Caption maintenance happens
outside this module.

### 3.5 SYSTEM_OPTION (OPTIONS via MENU16)

Option 8228 resolves to the job-queue name used for SBMJOB. The option's
storage semantics belong to MENU16/OPTIONS, not to this module.

### 3.6 REPORT_JOB_REQUEST (logical)

The parameter set SFC760CL submits with SFC758JQ: internal user number, Id
From, Id To and the teacher payroll year/month, each converted to character
for the command. There is no schedule component in this module.

## 4. Relationship Descriptions

- USER owns USER_LICENSEE_ALLOCATION rows; both range endpoints must match one
  of them (endpoint-only authorization -- IDs strictly between the endpoints
  are not checked here).
- Every allocated ID, and every endpoint, must exist in LICENSEE_SATELLITE;
  the master supplies the on-screen descriptions.
- One accepted run produces one REPORT_JOB_REQUEST; SYSTEM_OPTION supplies the
  queue for every submission; MENU_CONTROL supplies the panel captions.

## 5. Key Design Notes

1. The parameter set is the complete join between this module and SFC758JQ --
   no work file, no member name, no persisted state (unlike the WRKDLC-based
   sibling controllers).
2. The module writes nothing: it is read-only up to the moment of submission.
3. Allocation data drives both convenience (pre-fill) and security (endpoint
   checks) from the same file SFRUAL.

## 6. Known Gaps and Migration Notes

- SFC758JQ (unstaged) defines which teacher pay/commission files are read and
  how the ID range and user number are used -- "Unable to determine from
  source code."
- SFRUAL and SFCMST have no staged DDS; rebuilds must recover their full
  layouts from the live system.
- The allocation check covers only the two endpoints; a rebuild should decide
  whether the whole range must be authorized.
- DATGET/DATCHG are staged as 3-line placeholders; their internal behaviour is
  "Unable to determine from source code."

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD for S679, built from the staged SFC760CL.CLP, SFC760.RPG and SFC760FM.DSPF read end-to-end; no live system access. |
