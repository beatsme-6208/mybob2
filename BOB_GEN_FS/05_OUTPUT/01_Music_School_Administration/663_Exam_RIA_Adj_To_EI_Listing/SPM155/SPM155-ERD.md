# Exam RIA Adj To EI Listing

## Entity Relationship Diagram (Business View)

> **Module:** Exam RIA Adj To EI Listing (SPM155CL / SPM155)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (module), BIBASSRC/CTLSRC and BIBASSRC/MMSRC (shared utilities and work files, as applicable)
> **Physical Files:** WRKDLC, TBLSTR, SCHUAL (via SGM527), MENUPRF, MENUCTL, OPTIONS (via MENU16), MBRROLL (via MBRGET), SPM155FM (display file, not an entity)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | MENUPRF | User profile | Signed-on profile resolved to an internal user number; drives the school-authority question |
| USER_SCHOOL_LIST | TBLSTR | School number | School master used to prove the typed school exists and to display its name |
| SCHOOL_AUTHORITY | SCHUAL (read by SGM527) | User number + school number | Answers whether the user may access a school (Y/N) |
| PENDING_JOB_MEMBER | WRKDLC (multi-member, unique) | School number + department number | Private per-request member; one record per selected school, only the school number is set here |
| MEMBER_NAME_SEQUENCE | MBRROLL (read by MBRGET) | Fixed single record | Hands out the next work-member name for the request |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Single record read at start; supplies the two screen control lines |
| SYSTEM_OPTION | OPTIONS (read by MENU16) | Option number | Option 8228 supplies the target job queue name |
| REPORT_JOB_REQUEST | no physical file (parameter set) | n/a | The accepted selection handed to the batch job, plus schedule attributes |
| EXAM_RECEIPT_IN_ADVANCE | Unable to determine from source code | Unable to determine from source code | Source records the batch job adjusts from (SPM156JQ not staged) |
| EXAM_INCOME_LEDGER | Unable to determine from source code | Unable to determine from source code | Destination of the adjustment listed by the batch job (SPM156JQ not staged) |

This module updates exactly one file: `WRKDLC` (add-only, in the member created
for the request). Everything else it touches is read-only.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "control lines read once at panel start"
    USER ||--o{ USER_SCHOOL_LIST : "typed school proved to exist here"
    USER ||--o{ SCHOOL_AUTHORITY : "one authority row per user and school"
    USER_SCHOOL_LIST ||--o{ SCHOOL_AUTHORITY : "school referenced by the authority row"
    USER ||--o{ REPORT_JOB_REQUEST : "one request per accepted panel run"
    MEMBER_NAME_SEQUENCE ||--o{ PENDING_JOB_MEMBER : "supplies the member name"
    PENDING_JOB_MEMBER ||--o{ REPORT_JOB_REQUEST : "member name is the school-scope payload"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT_IN_ADVANCE : "month and school scope select the records to list"
    EXAM_RECEIPT_IN_ADVANCE }o--o{ EXAM_INCOME_LEDGER : "adjustment pairing performed by the unstaged batch job"

    USER {
        string USER_PROFILE "PK MENPRF - signed-on profile"
        numeric INTERNAL_USER_NO "MENUSR - used by every school check"
        string DEFAULT_MENU "MENDEF - not used here"
    }

    USER_SCHOOL_LIST {
        numeric SCHOOL_NO "PK STRNUM - 3 digit"
        string SCHOOL_NAME "STRNAM - shown beside the school field"
    }

    SCHOOL_AUTHORITY {
        numeric INTERNAL_USER_NO "PK SCHNUM"
        numeric SCHOOL_NO "PK STRNUM"
        numeric ACCESS_LEVEL "SCHALN"
        string DEFAULT_FLAG "SCHDFS"
    }

    PENDING_JOB_MEMBER {
        string MEMBER_NAME "member created by ADDMBR"
        numeric SCHOOL_NO "WSTORE - the only field this module sets"
        numeric DEPT_NO "WDEPT - part of the key, left zero here"
    }

    MEMBER_NAME_SEQUENCE {
        numeric NEXT_SEQUENCE "counter behind the member name"
    }

    MENU_CONTROL {
        string CONTROL_LINE_CENTERED "CTLCTR - row 1"
        string CONTROL_LINE_SCREEN "CTLSCR - row 22"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "PK 8228"
        string OPTION_VALUE "CTLQAL - job queue name"
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as text"
        string REPORT_1_FLAG "details by school and student number"
        string REPORT_2_FLAG "summary by school"
        string SCHOOL_SCOPE_MODE "Y selected schools, N all authorised"
        string WORK_MEMBER_NAME "pointer to the school rows"
        string RUN_AT_DATE "schedule start date"
        string RUN_AT_TIME "schedule start time"
        string JOB_QUEUE "from option 8228"
    }

    EXAM_RECEIPT_IN_ADVANCE {
        string RECORD_LAYOUT "not staged"
    }

    EXAM_INCOME_LEDGER {
        string RECORD_LAYOUT "not staged"
    }
```

The single attribute shown for EXAM_RECEIPT_IN_ADVANCE and EXAM_INCOME_LEDGER is
a placeholder: the batch job that reads them (SPM156JQ) is not staged, so no
file name or field name is claimed for either entity.

---

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

The signed-on AS/400 profile, resolved to the internal user number that every
school-authority call in this module uses. The profile id comes from the job
description (program status data, positions 254-263). A profile that is not in
this file is **not reported as an error**: the internal user number simply
becomes 0 (SPM155.RPG lines 18-19, 38-40).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | User profile -- key |
| MENUSR | numeric 5 0 | Internal user number; passed to the school-authority service and used for the school look-up |
| MENDEF / MENJBD / MENPRQ / MENUJQ | char | Default menu, job description, override output queue, user job queue -- present in the file, not used by this module |
| MENCMP | numeric 3 0 | Default general-ledger company -- not used by this module |

### 3.2 USER_SCHOOL_LIST (TBLSTR)

The school master ("MMS Store Table"). In this module it answers one question --
does the typed school number exist -- and supplies the school name for display.
The staged record format is keyed on school number alone; the panel does declare
a two-field key list (user number + school number) but no operation in the panel
names it, so no user filter is applied through this file
(SPM155.RPG lines 277-285; TBLSTR.pf key line).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric 3 0 | School (store) number -- key |
| STRNAM | char 30 | School name, shown beside the school field on acceptance |
| (other fields) | as staged | The staged file carries the full store master (address, commission, service centre and related attributes); none is referenced by this module |

### 3.3 SCHOOL_AUTHORITY (SCHUAL, reached through SGM527)

User access-level control: one row per user and school. This module never reads
the file directly; it calls the shared service `SGM527` with (internal user
number, school number) and takes a Y/N answer, where anything other than 'Y' is
reported as "You are not authorised to access this school." The service itself
also consults the extended school table and a sales-team/staff table, neither of
which is staged.

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | numeric 5 0 | Internal user number -- part of key |
| STRNUM | numeric 3 0 | School number -- part of key |
| SCHALN | numeric 1 0 | User access level for that school |
| SCHDFS | char 1 | Default-school flag |

### 3.4 PENDING_JOB_MEMBER (WRKDLC)

A multi-member, unique-keyed work file used across the system as the "pending
job" hand-off. For this module the controller allocates one brand-new member per
invocation, overrides the file to it for the whole job step, and only that
member is ever read or written. The panel writes at most one record per school
(single-school mode) and the multi-school picker writes one per selected school.
Only the school number is set by this module; the charge-summary fields exist in
the record format but are left at their default values
(SPM155.RPG lines 255-271; WRKDLC.pf).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | numeric 3 0 | Billing store / school number -- first key field; the only field this module populates |
| WDEPT | numeric 3 0 | Billing department -- second key field; not set by this module |
| WCHARG | numeric 9 2 | Total charges -- unrelated legacy use of the same record format |
| WCAMTD / WCAMTT / WCAMTO | numeric 9 2 | Type D / T / O charge amounts -- unrelated legacy use |
| (member name) | char 8 | Supplied by MBRGET, created by ADDMBR, deleted by ZAPMBR on cancel |

### 3.5 MEMBER_NAME_SEQUENCE (MBRROLL, reached through MBRGET)

A single-record counter file used by `MBRGET` to hand out the next work-member
name (an 'M' plus a sequence number). The file itself is not staged; its
behaviour is inferred from the MBRGET source, which chains the record, adds one
and either writes or updates it.

| Field | Type | Business meaning |
|---|---|---|
| (counter record) | Unable to determine from source code | Sequence behind the generated member name |

### 3.6 MENU_CONTROL (MENUCTL)

The menu/system control record. The panel opens the file, chains one record, and
closes it again; the two same-named fields fill the two screen control lines. No
key field is visible in the source, so the key used for the chain is "Unable to
determine from source code."

| Field | Type | Business meaning |
|---|---|---|
| CTLCTR | char 40 | Centred system/control name -- screen row 1, reverse image |
| CTLSCR | char 78 | Screen control/footer line -- screen row 22 |
| CTLNAM / CTLSHT / CTLUS1-5 | char | System name, short name, fastpaths -- present, not used here |

### 3.7 SYSTEM_OPTION (OPTIONS, reached through MENU16)

The system options table, read through the shared lookup program `MENU16`, which
chains the option number and returns its description, status, numeric value,
edit flag and alpha value. This module uses option **8228** and takes the alpha
value as the batch job queue name; the controller holds it in an 8-character
variable although the table field is 10 characters long.

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | numeric 4 0 | Option number -- key; 8228 = the job queue used by this family of listing controllers |
| CTLQDS | char 60 | Option description (not used here) |
| CTLQST | char 1 | Option status (not used here) |
| CTLQNV | numeric 10 3 | Numeric option value (not used here) |
| CTLQED | char 1 | Edit-code flag (not used here) |
| CTLQAL | char 10 | Alpha option value -- the job queue name handed to SBMJOB |

### 3.8 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to `SPM156JQ`. Nothing is
written to disk by this module apart from the school rows in the work member; the
rest of the request travels as job parameters plus job schedule attributes.

| Field | Type | Business meaning |
|---|---|---|
| REPORT_MONTH | char 6 (from a 6-digit number) | Reporting month in YYYYMM form, never later than the current month |
| REPORT_1_FLAG | char 1 | "1. Details by School,Student Number" requested |
| REPORT_2_FLAG | char 1 | "2. Summary By School" requested |
| SCHOOL_SCOPE_MODE | char 1 | 'Y' = specific schools are registered in the member, 'N' = all authorised schools |
| WORK_MEMBER_NAME | char 8 | The private member holding the selected school rows |
| RUN_AT_DATE | numeric 6 0 | Scheduled start date; zero means run immediately |
| RUN_AT_TIME | numeric 6 0 | Scheduled start time; only meaningful with a date |
| JOB_QUEUE | char 8 | Queue resolved from option 8228 (job name is RIAEI_EI) |

### 3.9 EXAM_RECEIPT_IN_ADVANCE and EXAM_INCOME_LEDGER (both unstaged)

The two business record sets the reports are about: examination receipts held in
advance, and the income line the receipts are adjusted into. Both names are
business labels chosen for this document; **no physical file name, layout or
relationship between them can be established from the staged source**, because
the only program that touches them (SPM156JQ) is not staged. They are included
so that the diagram shows where the request lands, with one placeholder
attribute each.

---

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- MENU_CONTROL | Read-once, no enforced key | One control record is chained at panel start to fill the two screen control lines |
| USER -- USER_SCHOOL_LIST | Existence check | A typed school number must exist in the school table; the name is then displayed. The user is not part of the key that is actually used |
| USER -- SCHOOL_AUTHORITY | One-to-many, via SGM527 | The authority service answers Y/N for this user and school; only 'Y' is accepted |
| USER_SCHOOL_LIST -- SCHOOL_AUTHORITY | Reference | The authority row is per school; there is no referential integrity between the files |
| USER -- REPORT_JOB_REQUEST | One-to-many | Every accepted panel run creates one request for that user |
| MEMBER_NAME_SEQUENCE -- PENDING_JOB_MEMBER | Allocation | Each invocation gets one freshly created member; only a cancelled run's member is deleted again |
| PENDING_JOB_MEMBER -- REPORT_JOB_REQUEST | One-to-one by name | The request carries the member name; the member carries the school rows |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | Configuration | Option 8228 supplies the queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- EXAM_RECEIPT_IN_ADVANCE | Selection | The month and the school scope select which receipt records the batch job lists; unverifiable (job not staged) |
| EXAM_RECEIPT_IN_ADVANCE -- EXAM_INCOME_LEDGER | Adjustment pairing | The business pairing implied by the module name and screen title; unverifiable from staged source |

---

## 5. Key Design Notes

1. **The work member is the interface.** There is no request table and no log:
   the persistent output of this module is a member of `WRKDLC` containing up to
   one record per selected school, plus a submitted job whose only pointer to
   that data is the member name.
2. **A generic work file is being reused.** `WRKDLC`'s record format is a
   delivery-charge layout (store, department, charge amounts). This module uses
   only the store field; the department field is part of the unique key but is
   never set, so the key is effectively school number with department 0.
3. **Authorisation is split across two files.** "Does the school exist" is
   answered by `TBLSTR`; "may this user see it" is answered by `SGM527` over
   `SCHUAL` (plus two unstaged tables). The panel's declared user+school key list
   is never used, so nothing in the school look-up itself is user-scoped.
4. **All money data lives elsewhere.** Neither exam receipts nor exam income are
   touched here; the module's only data-level job is to certify and persist a
   scope.
5. **Nothing is enforced after acceptance.** Validation happens once, in the
   panel. By the time the batch job runs, the month, flags and school list are
   taken as given.

---

## 6. Known Gaps and Migration Notes

- **SPM156JQ not staged.** The report's source files, layout, sorting, totals
  and cleanup of the work member cannot be documented; the two entities in 3.9
  are placeholders -- "Unable to determine from source code."
- **MBRROLL not staged.** The member-name counter file's record format is unknown
  even though the utility that uses it is staged.
- **TBLSTX and MKTSLP not staged.** Both are read by the shared authority/picker
  services, so the full authority rule (active-school flag, sales-team/staff
  access) is only partially verifiable.
- **DATGET and DATCHG are staged only as 3-line placeholders** and are therefore
  treated as "Not found" for this build: the system-date fetch and format
  conversion they perform are inferred from their call signatures, not proven.
- **MENUCTL chain key unknown.** The file is externally described and chained
  without a visible key field: "Unable to determine from source code."
- **Migration.** `WRKDLC` + MBRGET/ADDMBR/ZAPMBR + the member-name sequence file
  collapse into one request table with a request id; `MENUPRF`/`SCHUAL` become an
  application role/scope model; `OPTIONS` option 8228 becomes a queue/worker
  configuration entry; the two placeholder entities become real facts only when
  the report program is recovered.

---

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |
| Figure 1 -- Process flow | diagrams/fig1_process_flow.jpg (to be rendered separately) | section 5 of the Business Rules Wiki and section 5 of the functional specification |
| Figure 2 -- Component dependency | diagrams/fig2_component_graph.jpg (to be rendered separately) | section 20 of the functional specification |
| Figure 3 -- Call hierarchy | diagrams/fig3_call_hierarchy.jpg (to be rendered separately) | section 19 of the functional specification |

No rendered images are produced for this module (markdown-only build).

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM155CL_Exam_RIA_Adj_To_EI_Listing plus _SUBPROGRAMS); Business View v2 standard; entity names are business terms in UPPER_SNAKE, physical file names shown only in the metadata block, entity overview and entity definition headings. |
