# List of Classes for Certificate

## Entity Relationship Diagram (Business View)

> **Module:** List of Classes for Certificate (SST545CL / SST545)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, TBLSTR, SGMCCUL1 (over SGMCCU), TBLFLD (via utilities), OPTIONS (via MENU16); SST545FM (display file, not an entity)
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
| MENU_CONTROL | MENUCTL | Record key (chain key not visible in staged definition) | Control record read once at start; its two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS (read via MENU16) | Option number | Option 8228 names the print job queue the class-list job is submitted to |
| STORE | TBLSTR | STRNUM (3-digit store number) | School/store master: existence check for the entered school, Cmd 03 search, store name display |
| COURSE_UNIT | SGMCCU via its short-name view SGMCCUL1 | SGUSNM (8-character short name) | Course unit master: existence check, certificate-type binding, Cmd 04 search, description display |
| CERTIFICATE_TYPE_CODE | TBLFLD (read via TBLF03 / TBLF04) | Table key SGUCTY + code | One-character certificate type codes and descriptions: validity check, '?' stepping, description display |
| CLASS_LIST_PRINT_REQUEST | none -- program variables passed as batch job parameters | n/a | The accepted selection: certificate type, printing year/month, school number text, course unit code |
| CLASS_LISTING | Unable to determine from source code (produced by SST546, not staged) | Unable to determine from source code | The class listing the batch job produces for the accepted criteria |

Read/write summary: every real file in this module is **read-only**. The
module writes no work file; the selection exists only as the four
parameters of the submitted batch job.

## 2. ERD Diagrams

### 2.1 Entity Relationships (this module)

> **Figure 2 -- Component / entity graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
erDiagram
    MENU_CONTROL ||--|| CLASS_LIST_PRINT_REQUEST : "control lines shown on the selection screen"
    SYSTEM_OPTION ||--|| CLASS_LIST_PRINT_REQUEST : "option 8228 supplies the print job queue"
    CERTIFICATE_TYPE_CODE ||--o{ COURSE_UNIT : "each course unit carries its certificate type"
    CERTIFICATE_TYPE_CODE ||--o| CLASS_LIST_PRINT_REQUEST : "the chosen certificate type"
    STORE |o--o| CLASS_LIST_PRINT_REQUEST : "optional single-school filter"
    COURSE_UNIT |o--o| CLASS_LIST_PRINT_REQUEST : "optional single-course-unit filter"
    CLASS_LIST_PRINT_REQUEST ||--o| CLASS_LISTING : "submitted to the batch class-list job"
```

### 2.2 Data access map

```mermaid
flowchart LR
    subgraph SELECT["Interactive selection SST545"]
        SCR["Selection screen"]
    end
    subgraph CTRL["Controller SST545CL"]
        SBM["Submit batch job"]
    end
    MENUF["MENUCTL"] -- "read once at start" --> SCR
    OPTF["OPTIONS via MENU16"] -- "option 8228 job queue" --> SBM
    TBLSTRF["TBLSTR store master"] -- "school existence, name, Cmd 03 search" --> SCR
    CCU["SGMCCUL1 course unit view"] -- "unit existence, certificate type, Cmd 04 search" --> SCR
    TBLF["TBLFLD code table key SGUCTY via TBLF03 and TBLF04"] -- "certificate type validity and descriptions" --> SCR
    SCR -- "accepted selection: four values" --> SBM
    SBM -- "SBMJOB parameters" --> JOB["Batch job running SST546"]
    JOB -- "class listing output file not staged" --> OUT["Class listing"]
```

## 3. Entity Definitions

### 3.1 MENU_CONTROL (MENUCTL)

| Attribute | Meaning in this module |
|---|---|
| CTLCTR | Control line shown on screen row 1 (never assigned by this program -- displays blank) |
| CTLSCR | Control line shown on screen row 21 (never assigned by this program -- displays blank) |

Read once at start with chain key '1'. No chain key is visible in the
staged file definition, and neither control line is assigned by this
program. Any broader role of this record is Unable to determine from
source code.

### 3.2 SYSTEM_OPTION (OPTIONS, via MENU16)

| Attribute | Meaning in this module |
|---|---|
| 8228 | The job-queue name the class-list batch job is submitted to (returned as the "all jobs" option value) |

### 3.3 STORE (TBLSTR)

| Attribute | Meaning in this module |
|---|---|
| STRNUM | 3-digit school/store number -- the School/Store field value |
| STRNAM | 30-character store name -- displayed beside the number (blanked if the master has no row) |

### 3.4 COURSE_UNIT (SGMCCU, read through view SGMCCUL1)

| Attribute | Meaning in this module |
|---|---|
| SGUNUM | 6-digit course unit number (the view's record key; not used by this module) |
| SGUSNM | 8-character short name -- the Course Unit Code field value; the view's access key |
| SGUDSC | 40-character course unit description -- displayed beside the code |
| SGUCTY | 1-character certificate type the unit belongs to -- compared with the chosen certificate type (mismatch rejected) |

### 3.5 CERTIFICATE_TYPE_CODE (TBLFLD via TBLF03 / TBLF04)

| Attribute | Meaning in this module |
|---|---|
| Table key 'SGUCTY' | Selects the certificate-type rows from the shared code table |
| Code value | One-character certificate type -- the Certificate Type field value |
| Description | Certificate type description -- displayed beside the field |

### 3.6 CLASS_LIST_PRINT_REQUEST (no physical file)

| Attribute | Meaning in this module |
|---|---|
| Certificate type | One character, as accepted |
| Printing year/month | YYYYMM as text, day 01 implied by the validation date |
| School number | 3-digit number as text; '0' = all schools |
| Course unit code | 8-character short name; blank = all units of the certificate type |

Held only in program variables and passed as the four parameters of the
submitted job (job name SST536, program SST546). Nothing is written to disk.

### 3.7 CLASS_LISTING (not staged)

Produced by the batch program SST546 for the accepted criteria. File name,
key, attributes, destination (spool or work file) and school scoping are all
Unable to determine from source code.

## 4. Relationship Descriptions

| # | Relationship | Cardinality | Evidence and business meaning |
|---|---|---|---|
| R1 | CERTIFICATE_TYPE_CODE to COURSE_UNIT | 1 code to many course units | Every course unit master row carries a certificate type (SGUCTY); the screen rejects a unit whose type differs from the chosen code ("Course Unit Code not exist for Certificate Type !") |
| R2 | CERTIFICATE_TYPE_CODE to CLASS_LIST_PRINT_REQUEST | exactly one | The request requires one certificate type; blank or unknown types are rejected before accept |
| R3 | STORE to CLASS_LIST_PRINT_REQUEST | 0 or 1 store | The school filter is optional: number 0 means all schools; a non-zero number must exist in the store master |
| R4 | COURSE_UNIT to CLASS_LIST_PRINT_REQUEST | 0 or 1 course unit | The course unit filter is optional: blank means all units of the certificate type; an entered code must exist and match the certificate type |
| R5 | SYSTEM_OPTION to CLASS_LIST_PRINT_REQUEST | 1 option value per submission | Option 8228 supplies the job queue on which the request becomes a job |
| R6 | CLASS_LIST_PRINT_REQUEST to CLASS_LISTING | 1 request to 0..1 listing output | The controller submits the batch job with the request; the listing itself is produced by SST546 (not staged) |
| R7 | MENU_CONTROL to the selection screen | read once | The control record is chained at start; its two control lines are display fields the program never assigns |

## 5. Key Design Notes

1. **No work file anywhere.** The certificate-selection chain normally
   communicates through work files, but this module writes nothing: the
   selection reaches SST546 purely as SBMJOB parameters. Whether SST546 in
   turn writes a class-list work file consumed by certificate printing is
   Unable to determine from source code.
2. **Certificate type is the binding dimension.** The code table (key
   SGUCTY) validates the type itself, and every course unit must carry that
   same type -- so the course unit master is effectively partitioned by
   certificate type, and this module enforces that partition on screen.
3. **'ALL' sentinels are display/job conventions, not data.** School 0 shows
   "ALL SCH " and a blank unit shows "ALL CRSE "; both are passed on to the
   job as 0 / blank rather than as expanded lists.
4. **The store lookup uses the base master, the course unit lookup uses a
   view.** School numbers are chained directly against TBLSTR; course units
   are chained against SGMCCUL1, the unique short-name logical over SGMCCU,
   because the user enters the short name rather than the unit number.
5. **Shared code table.** Certificate types are not a dedicated file: they
   are rows of the general-purpose code table TBLFLD under key SGUCTY,
   reached only through the shared utilities TBLF03 (next value for '?') and
   TBLF04 (description lookup).
6. **Job naming anomaly (as-coded).** The submitted job is named SST536
   while the program it runs is SST546; the entity model therefore has no
   SST536 program at all.
7. **Year-range gate from options.** The allowed printing years come from the
   year-range utility's own options rows (9911 from-year, 9912 to-year), not
   from any file this module reads directly.

## 6. Known Gaps and Migration Notes

| Gap | Impact for migration | Suggested action |
|---|---|---|
| CLASS_LISTING entity unknown (SST546 not staged) | The actual output of this module cannot be modelled: file, layout, spool vs work file, and school scoping are all unknown | Recover SST546 source or run `DSPOBJD`/`DSPOBJD *OUTQ` evidence on the live system and document the listing |
| Store search utility (TBL009) placeholder only | Its read scope over TBLSTR and its screen behaviour are inferred from the call site | Retrieve TBL009 from MMSRC and verify |
| MENU_CONTROL record purpose | Chain key '1' and blank control lines leave the record's role unexplained | Inspect MENUCTL on the live system |
| No requester identity in the request | The job parameters contain no user identity; audit trail for certificate class listings is limited to the IBM i job entry | Add requester identity to the request in any redesign |
| Job name mismatch SST536 vs SST546 | Job monitoring and retention rules keyed on program name will miss the job | Confirm intended name with operations; align job name and program name |

## 7. Diagram File Index

| Figure | Content | Mermaid source location | Rendered file (to be created separately) |
|---|---|---|---|
| Fig 2 | Entity relationships | section 2.1 | diagrams/fig2_component_graph.jpg |
| Fig 2B | Data access map | section 2.2 | (same figure slot) |

## 8. Version History

| Version | Date | Changes |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD for S666 built from staged source (SST545CL.CLP, SST545.RPG, SST545FM.DSPF plus staged file definitions) |

---

*Document standard: Business View v2 | Built December 2026 from staged source only*
