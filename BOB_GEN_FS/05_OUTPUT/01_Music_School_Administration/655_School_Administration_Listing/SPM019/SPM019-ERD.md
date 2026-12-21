# School Administration Listing
## Entity Relationship Diagram (Business View)

> **Module:** School Administration Listing (SPM019CL / SPM019)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SPM019FM, MENUCTL, MENUPRF, TBLSTR, WRKDLC, SCHUAL (TBLSTX and MKTSLP are referenced in staged source but their definitions are not staged)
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
| School Master | TBLSTR | STRNUM | Valid school numbers and names; single school is validated against it; list source for the multi-select screen |
| School Status | TBLSTX | (school number, per usage) | Active-school indicator used by the authorisation check (SGM527) and the multi-select list; definition not staged |
| User School Authorization | SCHUAL | SCHNUM + STRNUM | Direct user-to-school access grants, checked by SGM527 |
| Sales Team Staff | MKTSLP | (user, per usage) | Chain-authority records used by SGM527; definition not staged |
| User Menu Preference | MENUPRF | user key (staged definition: MENPRF) | Per-user preference record; created at start-up if missing |
| Selection Work File | WRKDLC | WSTORE | Carries the selected school numbers from the selection screen to the batch report job |
| Menu Control | MENUCTL | record 1 | Screen title and description strings |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o| SCHOOL_STATUS : "has status in"
    USER_SCHOOL_AUTHORIZATION }o--|| SCHOOL_MASTER : "grants access to"
    SALES_TEAM_STAFF }o--o{ SCHOOL_MASTER : "chain authority covers"
    USER_MENU_PREFERENCE ||--o{ USER_SCHOOL_AUTHORIZATION : "identifies user in"
    SCHOOL_MASTER ||--o{ SELECTION_WORK_FILE : "schools copied into"
    SELECTION_WORK_FILE ||--|| BATCH_REPORT_JOB : "supplies school list to"
    MENU_CONTROL ||--|| SELECTION_SCREEN : "titles"
```

Note: BATCH_REPORT_JOB (SPM020JQ) and SELECTION_SCREEN (SPM019FM/SCRN1) are logical
entities of this module, not database files.

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

Staged definition ("MMS Store Table", keyed by STRNUM). Fields relevant to this module:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3 numeric | School (store) number -- the key |
| STRNAM | 30 alpha | School name, displayed on the selection screen |
| STMNGR | 20 alpha | School manager name (shown in the multi-select list) |
| REGNUM | 3 numeric | Region number |
| STRDST | 3 numeric | District number |
| STRTYP | 1 alpha | Store type |
| STPHON | 20 alpha | School phone number |
| STADD1 / STADD2 / STADD3 | 30 alpha | Address lines |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

### 3.2 School Status (TBLSTX)

Not staged. Usage in the staged source (SGM527.rpg, SST632.rpg): the file is chained by
school number; the field STBSCI ('Y' = active) gates both the chain-authority access
decision and inclusion of the school in the multi-select list. Full field list: Unable to
determine from source code.

### 3.3 User School Authorization (SCHUAL)

Staged definition ("User Access Level Control", keyed by SCHNUM + STRNUM):

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5 numeric | User number |
| STRNUM | 3 numeric | School (store) number |
| SCHALN | 1 numeric | User access level |
| SCHDFS | 1 alpha | Default flag |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf.

### 3.4 Sales Team Staff (MKTSLP)

Not staged. Usage in the staged source (SGM527.rpg): records are read per user; the
authority type field (MKSTYP) selects the check that runs, and the current active logic
handles chain authority ('C') by matching the user's schools against the school status
table. An earlier region/district/store authority logic (MKTTEM) exists in commented-out
code. Full field list: Unable to determine from source code.

### 3.5 User Menu Preference (MENUPRF)

Staged definition:

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10 alpha | User profile -- the key |
| MENDEF | 6 alpha | Default menu |
| MENJBD | 10 alpha | Default job description |
| MENPRQ | 10 alpha | Override output queue |
| MENUJQ | 10 alpha | User override job queue |
| MENCMP | 3 numeric | Default G/L company |
| MENUSR | 5 numeric | User number |

Note: the module programs (SPM019, SST632) write user/school fields (INUSR#, STRNUM) into
the user's MENUPRF record; those fields are not in the staged definition. The exact live
record layout used here: Unable to determine from source code.

### 3.6 Selection Work File (WRKDLC)

Staged definition (shared work file, keyed by WSTORE + WDEPT):

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | 3 numeric | School (store) number -- the only field used by this module |
| WDEPT | 3 numeric | Department -- not used by this module |
| WCHARG | 9 numeric (2 decimals) | Total charges -- not used by this module |
| WCAMTD / WCAMTT / WCAMTO | 9 numeric (2 decimals) | Charge amounts by type -- not used by this module |

A temporary member (name from MBRGET) is allocated per run; the controller overrides the
file to that member. On cancel the member is removed; on accept it is kept for the batch
job.

### 3.7 Menu Control (MENUCTL)

Record 1 supplies the screen title "School Administration Listing" and the three
description strings: "(Blank = all)", "(Blank = all authorised schools)" and
"Multi-selected".

## 4. Relationship Descriptions

- SCHOOL_MASTER 1..0/1 SCHOOL_STATUS -- each school may have one status record; a school
  without an active status record is not selectable in multi-select and is not covered by
  chain authority.
- USER_SCHOOL_AUTHORIZATION n..1 SCHOOL_MASTER -- each grant references exactly one school.
- SALES_TEAM_STAFF m..n SCHOOL_MASTER -- a user's chain-authority records cover the schools
  flagged active in the school status table.
- USER_MENU_PREFERENCE 1..n USER_SCHOOL_AUTHORIZATION -- the user key links the user's
  preference record with that user's access grants.
- SCHOOL_MASTER 1..n SELECTION_WORK_FILE -- selected school numbers are copied from the
  school master into the work file (single school by SPM019, multi-school by SST632).
- SELECTION_WORK_FILE 1..1 BATCH_REPORT_JOB -- the batch job receives the work file member
  name as a parameter and reads the school list from it.

## 5. Key Design Notes

- The work file is the bridge between the interactive session and the batch job: the
  controller allocates a member, the selection screen (or the multi-select screen) writes
  school numbers, and the batch job reads them through the member name passed as a
  parameter.
- Two authorisation layers feed one decision: direct grants (SCHUAL) and chain authority
  (MKTSLP with the TBLSTX active flag), consolidated by the SGM527 service.
- The selection screen itself never touches transactional data; it only validates and
  packages parameters (report month, report marks, school scope flag, run date/time).
- The scope flag (single schools in the work file, or all authorised schools) is the only
  link between the screen and how wide the batch report runs.

## 6. Known Gaps and Migration Notes

- TBLSTX, MKTSLP and SPM020JQ are not staged; their internal structure and report output
  are Unable to determine from source code.
- The staged MENUPRF definition does not match the fields the module programs write; the
  live layout must be confirmed before migration.
- Migration: replace the work-file hand-off with a direct job parameter or a query;
  centralise the authorisation service; keep the SCHUAL direct-grant plus chain-authority
  model as the single source of school access.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately (mermaid source in the Business Rules Wiki, section 5) |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above, section 2) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD generated from staged source (S655 takeover build) |
