# Chk ECMMBR & all MKTCID Profile
## Entity Relationship Diagram (Business View)
> **Module:** Chk ECMMBR & all MKTCID Profile (SGM683CL; SGM683 not staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (not staged for this module)
> **Physical Files:** none opened by the staged CLP; ECMMBR and MKTCID profiles are
> implied by the menu name only (not staged)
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
| Job Queue Selection | none staged (control record 8228 exchanged with MENU16) | Control key 8228 | Determines the job queue for the submitted check job |
| Submitted Batch Job | n/a (job entry, not a file) | Job name ECM996 | The detached background job that runs the check |
| EC Membership Record | ECMMBR (implied by menu name; NOT staged) | "Unable to determine from source code." | Membership records expected to be checked by ECM996 |
| Marketing ID Profile | MKTCID profile file (implied by menu name; NOT staged) | "Unable to determine from source code." | All marketing ID profiles expected to be checked by ECM996 |

Note: the staged source (SGM683CL.CLP) opens no database files. The EC Membership and
Marketing ID Profile entities are included because the menu name identifies them as the
check subjects; their physical files, keys and layouts are "Unable to determine from
source code." (neither file definition is staged, nor is the check program ECM996).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    JOB_QUEUE_SELECTION ||--o| SUBMITTED_BATCH_JOB : "routes to queue"
    SUBMITTED_BATCH_JOB ||--o{ EC_MEMBERSHIP_RECORD : "checks membership record"
    SUBMITTED_BATCH_JOB ||--o{ MARKETING_PROFILE : "checks marketing id profile"

    JOB_QUEUE_SELECTION {
        string ControlKey
        string QueueDescription
        string QueueStatus
        decimal QueueValue
        date QueueEndDate
        string JobQueueName
    }
    SUBMITTED_BATCH_JOB {
        string JobName
        string Command
        string JobQueue
    }
    EC_MEMBERSHIP_RECORD {
        string LayoutNotDetermined
    }
    MARKETING_PROFILE {
        string LayoutNotDetermined
    }
```

## 3. Entity Definitions

### 3.1 Job Queue Selection (control record 8228, via MENU16)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Decimal (4,0) | Fixed value 8228 passed by SGM683CL (key) |
| Queue description | Char (60) | Received from MENU16; content "Unable to determine from source code." |
| Queue status | Char (1) | Received from MENU16; content "Unable to determine from source code." |
| Queue value | Decimal (10,3) | Received from MENU16; content "Unable to determine from source code." |
| Queue end date | Char (1) | Received from MENU16; content "Unable to determine from source code." |
| Job queue name | Char (10) | The value SGM683CL reuses as the job queue for the submitted job |

The physical file behind control record 8228 is "Unable to determine from source code."
(MENU16 and its files are not staged.)

### 3.2 Submitted Batch Job (job ECM996)

| Field | Type | Business meaning |
|---|---|---|
| Job name | Fixed 'ECM996' | Job name used on SBMJOB (JOB(ECM996)) and on MSGJOBQ |
| Command | Fixed CALL PGM(ECM996) | The command executed by the background job |
| Job queue | Char (10) | The queue name resolved through control record 8228 |

### 3.3 EC Membership Record (ECMMBR)

| Field | Type | Business meaning |
|---|---|---|
| (all fields) | n/a | Layout "Unable to determine from source code." File not staged; check program ECM996 not staged. |

Entity included on the strength of the menu name only ("Chk ECMMBR ...").

### 3.4 Marketing ID Profile (MKTCID)

| Field | Type | Business meaning |
|---|---|---|
| (all fields) | n/a | Layout "Unable to determine from source code." File not staged; check program ECM996 not staged. |

Entity included on the strength of the menu name only ("... & all MKTCID Profile").

## 4. Relationship Descriptions

- **JOB_QUEUE_SELECTION -- SUBMITTED_BATCH_JOB:** the controller reads control record
  8228 through MENU16 and uses the returned 10-character name as the job queue; the
  submitted job is routed to that queue.
- **SUBMITTED_BATCH_JOB -- EC_MEMBERSHIP_RECORD:** per the menu name, the background
  job is expected to check the ECMMBR membership records. The access pattern (file
  name, keys, selection) is "Unable to determine from source code." (ECM996 not staged.)
- **SUBMITTED_BATCH_JOB -- MARKETING_PROFILE:** per the menu name, the background job
  is expected to check all MKTCID profiles. The access pattern is "Unable to determine
  from source code." (ECM996 not staged.)

No other relationships can be established from the staged source; the staged CLP opens
no files and no other programs in the call chain are staged.

## 5. Key Design Notes

- The module is effectively file-less from the staged source's point of view: the
  controller performs one program call (MENU16), one job submission (SBMJOB of
  ECM996), and one message call (MSGJOBQ).
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The Submitted Batch Job is a job entry, not a stored data entity; it is shown in the
  diagram because it is the structural link between the queue selection and the check
  target records.
- The two check-target entities are documented at "menu-name" fidelity only; until
  ECM996, ECMMBR and the MKTCID profile file are staged, no field-level design can be
  stated without guessing.

## 6. Known Gaps and Migration Notes

- **Staging gap (major):** only SGM683CL.CLP is staged. The main program SGM683 (RPG)
  is not staged and is not called by the CLP; the check program ECM996 is not staged;
  MENU16 is not staged.
- The physical files for the EC membership records (ECMMBR) and the marketing ID
  profiles (MKTCID) are not staged; keys, layouts and access patterns are "Unable to
  determine from source code."
- The control file behind record 8228 (probably a system menu/control file) is not
  staged; only the six variable shapes exchanged with MENU16 are known.
- Any ERD refinement requires staging ECM996 (the real consumer of the check-target
  files) and MENU16.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SGM683CL.CLP only (single-file staging) |
