# Studio Income Listing

## Entity Relationship Diagram (Business View)

> **Module:** Studio Income Listing (SPM160CL / SPM160)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), Music School Administration
> **Source Libraries:** BIBASSRC/SCSRC (module), BIBASSRC/CTLSRC and BIBASSRC/MMSRC (shared utilities and work files)
> **Physical Files:** WRKDLC, TBLSTR, MENUPRF, MENUCTL, OPTIONS (read via MENU16), OPTIONX (read via DAT506), SCHUAL and TBLSTX (read via SGM527 / SST632), MBRROLL (read via MBRGET); SPM160FM is a display file, not an entity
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
| USER | MENUPRF | User profile | Supplies the internal user number used for the school-authority check (silent 0 when the profile is not registered) |
| SCHOOL | TBLSTR | School number | School master: existence test and school-name display |
| SCHOOL_AUTHORITY | SCHUAL | User number + school number | Direct school entitlement, evaluated inside SGM527 (also via a sales-team profile in MKTSLP) |
| SCHOOL_STATUS | TBLSTX (not staged) | Unable to determine from source code | School status indicator applied inside SGM527 and the multi-school picker |
| REPORT_SCHOOL_SELECTION | WRKDLC (multi-member, per-invocation member) | School number + department | The school list handed to the batch report job; one record per selected school |
| MEMBER_NAME_SEQUENCE | MBRROLL (not staged) | Unable to determine from source code | Rolling counter that produces the name of the per-invocation work member |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record chained at start; its two caption lines fill the screen |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the target job queue (read via MENU16) |
| SYSTEM_OPTION (year range) | OPTIONX (not staged) | Options 9911 and 9912 | From-year / to-year limits used by the DAT506 year-range check |
| REPORT_JOB_REQUEST | none -- logical parameter set | n/a | The accepted selection handed to the batch job: month, two report flags, scope flag, member name, schedule |
| STUDIO_INCOME | Unable to determine from source code | Unable to determine from source code | The studio income records listed by the batch job SPM161JQ (job not staged) |

This module writes exactly one physical thing: the `WRKDLC` records in its own
work member. Nothing else is updated; the batch job owns all data reading.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accepted run"
    USER ||--o{ SCHOOL_AUTHORITY : "holds school entitlements"
    SCHOOL ||--o{ SCHOOL_AUTHORITY : "is granted to users"
    SCHOOL ||--o| SCHOOL_STATUS : "carries a status indicator"
    REPORT_JOB_REQUEST ||--o{ REPORT_SCHOOL_SELECTION : "carries zero or more school rows"
    SCHOOL ||--o{ REPORT_SCHOOL_SELECTION : "is registered in the request"
    MEMBER_NAME_SEQUENCE ||--o| REPORT_JOB_REQUEST : "supplies the work member name"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ STUDIO_INCOME : "month and school scope select the records listed"
    USER ||--o| MENU_CONTROL : "caption record read once at panel start"

    USER {
        string USER_PROFILE "signed-on profile, key of MENUPRF"
        numeric INTERNAL_USER_NUMBER "MENUSR; 0 when not registered"
        string DEFAULT_MENU
        numeric DEFAULT_COMPANY
    }

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
        numeric REGION_NUMBER
        numeric DISTRICT_NUMBER
        string STORE_TYPE
        char   GL_ACTIVE_FLAG
    }

    SCHOOL_AUTHORITY {
        numeric USER_NUMBER PK
        numeric SCHOOL_NUMBER PK
        numeric USER_ACCESS_LEVEL
        char    DEFAULT_FLAG
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NUMBER PK
        char    STATUS_INDICATOR "must be Y before a school can be offered"
    }

    REPORT_SCHOOL_SELECTION {
        numeric SCHOOL_NUMBER PK "WSTORE, set from the picked school"
        numeric DEPARTMENT PK "WDEPT, left at zero by this module"
        numeric TOTAL_CHARGES "unused by this module"
        numeric TYPE_D_CHARGES "unused by this module"
        numeric TYPE_T_CHARGES "unused by this module"
        numeric TYPE_O_CHARGES "unused by this module"
    }

    MEMBER_NAME_SEQUENCE {
        numeric ROLLING_NUMBER "member name is M plus this number"
    }

    MENU_CONTROL {
        string SYSTEM_NAME
        string SYSTEM_NAME_CENTERED "top screen caption"
        string SCREEN_NAME "bottom screen caption"
    }

    SYSTEM_OPTION {
        numeric OPTION_NUMBER PK "8228 for the print job queue"
        string DESCRIPTION
        string ALPHA_VALUE "job queue name"
        numeric NUMERIC_VALUE
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as text"
        string REPORT_1_FLAG "detail listing"
        string REPORT_2_FLAG "summary listing"
        string SCHOOL_SCOPE_FLAG "Y = use the member list, N = all"
        string WORK_MEMBER_NAME
        string SCHEDULE_DATE "only for a scheduled run"
        string SCHEDULE_TIME "only for a scheduled run"
        string JOB_QUEUE
    }

    STUDIO_INCOME {
        string RECORD_LAYOUT "placeholder -- file and layout not staged"
    }
```

The single attribute of STUDIO_INCOME is a placeholder: the physical file and
its layout are not staged, so no field names are claimed (section 6). The
SCHOOL_STATUS and MEMBER_NAME_SEQUENCE rows come from programs this module
calls indirectly (SGM527 / SST632 and MBRGET); their file definitions are not
staged.

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

User master, chained by the signed-on profile read from the job. The panel
takes only the internal user number; when the profile is missing the number is
set to zero with no message (SPM160.RPG lines 19-20, 39-41).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | User profile (key) |
| MENUSR | numeric 5 0 | Internal user number -- the identity used for school authority |
| MENDEF | char 6 | Default menu (not used here) |
| MENJBD | char 10 | Default job description (not used here) |
| MENPRQ | char 10 | Override output queue (not used here) |
| MENUJQ | char 10 | User's override job queue (not used here; the job queue comes from option 8228) |
| MENCMP | numeric 3 0 | Default general-ledger company (not used here) |

### 3.2 SCHOOL (TBLSTR)

School master (labelled "MMS Store Table" in the file description). Chained by
school number inside the school-validation routine; the school name is
displayed next to the entered number (SPM160.RPG lines 286-293). The file is
keyed on the school number only (TBLSTR.pf line 99) -- the two-field key list
defined in the program is not used by the chain.

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric 3 0 | School number (key) |
| STRNAM | char 30 | School name (displayed on the panel) |
| REGNUM / STRDST | numeric 3 0 | Region / district of the school |
| STRTYP / STRHDO | char | School type; store or office |
| STARYN / STGLYN / STAPYN | char | Active on receivables / general ledger / payables |
| (remaining fields) | as staged | Retail-oriented attributes inherited from the source product; not referenced by this module |

### 3.3 SCHOOL_AUTHORITY (SCHUAL, reached through SGM527)

"User Access Level Control". SGM527 chains it by (internal user number, school
number); a hit answers 'Y' (SGM527.RPG lines 55-59). When there is no direct
row, SGM527 looks for a sales-team profile of type 'C' for the user whose
school passes the TBLSTX status test (SGM527.RPG lines 61-82).

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | numeric 5 0 | User number (key part 1) |
| STRNUM | numeric 3 0 | School number (key part 2) |
| SCHALN | numeric 1 0 | User access level for that school (not evaluated by this module) |
| SCHDFS | char 1 | Default school flag (not used here) |

### 3.4 SCHOOL_STATUS (TBLSTX -- file not staged)

Extended school table used only as a status filter: a school counts as
selectable when its status indicator is 'Y' (SGM527.RPG lines 72-78;
SST632.RPG lines 118-121). Field names and file layout: Unable to determine
from source code.

### 3.5 REPORT_SCHOOL_SELECTION (WRKDLC, one member per invocation)

Multi-member work file ("Delivery Charge Work File" in the file description,
keyed school + department). The controller creates a private member for every
invocation and overrides the file to it; the panel writes one record per
selected school, using only the school field (SPM160.RPG lines 256-272;
SPM160CL.CLP lines 31-33).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | numeric 3 0 | School number -- the only field this module sets |
| WDEPT | numeric 3 0 | Billing department; left at zero, but part of the unique key |
| WCHARG | numeric 9 2 | Total charges -- unused by this module |
| WCAMTD | numeric 9 2 | Type D charges -- unused |
| WCAMTT | numeric 9 2 | Type T charges -- unused |
| WCAMTO | numeric 9 2 | Type O charges -- unused |

Lifecycle: created by `ADDMBR` with a name from `MBRGET`; deleted by `ZAPMBR`
only when the request is cancelled; left in place after an accepted run for the
batch job to consume.

### 3.6 MEMBER_NAME_SEQUENCE (MBRROLL -- file not staged)

The counter file behind `MBRGET`: the program reads a rolling number, adds one
and returns the member name "M" plus that number (MBRGET.RPG lines 2-12). File
layout: Unable to determine from source code.

### 3.7 MENU_CONTROL (MENUCTL)

Menu control file, opened, chained once (record 1), and closed at panel start.
Its caption fields are merged with the same-named display fields and fill the
two screen control lines; nothing else in the file is referenced
(SPM160.RPG lines 35-37; MENUCTL.pf lines 2-10).

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | char 40 | System name (not displayed here) |
| CTLCTR | char 40 | System name, centred -- top control line |
| CTLSCR | char 78 | Screen line caption -- bottom control line |
| CTLUS1-CTLUS5 | char 10 each | Fast-path keys (not used here) |

### 3.8 SYSTEM_OPTION (OPTIONS, through MENU16)

System options table. The controller asks `MENU16` for option **8228** and uses
the alpha value as the job queue for the report job (SPM160CL.CLP lines 46-50;
MENU16.rpg chains OPTIONS by option number).

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | numeric 4 0 | Option number (key); 8228 = print job queue for this listing |
| CTLQDS | char 60 | Option description (returned but unused) |
| CTLQST | char 1 | Option status (returned but unused) |
| CTLQNV | numeric 10 3 | Numeric value (returned but unused) |
| CTLQED | char 1 | Edit code (returned but unused) |
| CTLQAL | char 10 | Alpha value -- the job queue name (placed into an 8-character controller variable) |

The year-range limits used by `DAT506` live in a sibling option file, OPTIONX
(options 9911 and 9912), which is not staged.

### 3.9 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection travels as job parameters plus the job schedule
attributes; nothing is written to disk.

| Field | Type | Business meaning |
|---|---|---|
| REPYMC | char 6 | Report month, as text (YYYYMM) |
| REP1 | char 1 | Report 1 (Details by School, Student/Payer#) requested |
| REP2 | char 1 | Report 2 (Summary By School) requested |
| MTRNUM | char 1 | School scope: 'Y' = the member's school list applies, 'N' = blank school (all) |
| MBR1 | char 8 | Work member name that holds the school rows |
| XSCHDT / XSCHTM | char 6 | Scheduled start date and time (only for a scheduled run) |
| RUNQ | char 8 | Target job queue (from option 8228) |

Notably absent: the requester's internal user number (section 5, note 4).

### 3.10 STUDIO_INCOME (physical file Unable to determine from source code)

The studio income records that the batch job SPM161JQ reads and lists for the
requested month and school scope. The only evidence of this entity is the
submission of the job; its file name, layout and access paths are not staged,
so the single diagram attribute is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- REPORT_JOB_REQUEST | One-to-many | Every accepted run by a user produces one report job request carrying that user's selections (but not the user's number) |
| USER -- SCHOOL_AUTHORITY | One-to-many | A user may hold a row per school; SGM527 answers 'Y' only when such a row (or a qualifying sales-team profile) exists |
| SCHOOL -- SCHOOL_AUTHORITY | One-to-many | Each school can be granted to many users |
| SCHOOL -- SCHOOL_STATUS | One-to-one | A school is selectable only while its status indicator is 'Y' (checked inside SGM527 and the picker) |
| REPORT_JOB_REQUEST -- REPORT_SCHOOL_SELECTION | One-to-many (zero or more) | The request's work member holds one row per selected school; blank-scope requests carry none |
| SCHOOL -- REPORT_SCHOOL_SELECTION | One-to-many | The same school can appear in many concurrent requests, each in its own member |
| MEMBER_NAME_SEQUENCE -- REPORT_JOB_REQUEST | One-to-one | MBRGET mints the member name before the panel opens |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | One configured option (8228) names the queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- STUDIO_INCOME | One-to-many | The month and school scope of the request select the income records the batch job lists (job not staged) |
| USER -- MENU_CONTROL | One-to-one (at start) | The caption record is chained once per panel run and populates the screen control lines |

## 5. Key Design Notes

1. **The work member is the data model.** This module's only persisted artefact
   is a private `WRKDLC` member whose rows are the selected schools. The rest of
   the hand-off is parameter text. Cancelling deletes the member; accepting
   leaves it for the batch job.
2. **The member key is wider than the module needs.** WRKDLC is keyed school +
   department and carries four charge-amount fields inherited from its original
   delivery-charge purpose; this module writes the school number and leaves the
   rest at zero. Duplicate protection is a chain on the school number, so a
   school is registered once.
3. **The school check is two independent steps.** Existence is a plain school
   master lookup (school number only); entitlement is a separate SGM527 call.
   The dead two-field key list inside the panel can mislead a reader into
   thinking the master lookup is user-specific (SPM160.RPG lines 278-280 vs
   286).
4. **No user identity reaches the report.** The submitted parameters are month,
   two report flags, scope flag and member name. A "blank = all authorised
   schools" request therefore has no user context in the job; the actual meaning
   of "all" is defined inside SPM161JQ and is Unable to determine from source
   code.
5. **Everything else is a read-only lookup.** MENUPRF, TBLSTR, MENUCTL, OPTIONS
   and (transitively) SCHUAL, TBLSTX, MKTSLP, OPTIONX and MBRROLL are read-only
   from this module's point of view, and none of the lookups is enforced by any
   referential integrity.
6. **No transactional entity is touched here.** The studio income data itself is
   only touched by the unstaged report job, which is why the ERD shows
   STUDIO_INCOME as a consumer of the request rather than as a table this module
   reads.

## 6. Known Gaps and Migration Notes

- **SPM161JQ is not staged**, so STUDIO_INCOME remains a placeholder entity:
  physical file name, key and layout are Unable to determine from source code.
- **Unstaged file definitions** (referenced by called programs): TBLSTX (school
  status), MKTSLP (sales-team profiles, inside SGM527), MBRROLL (member counter,
  inside MBRGET), OPTIONX (year-range options, inside DAT506), MSGJOBFM (the
  job-queue confirmation screen). Their business role is described from the
  calling code; their layouts are not.
- **DATGET and DATCHG are staged only as placeholder stubs**, so the internal
  date field order behind the schedule date cannot be confirmed from source.
- **Menu control key:** MENUCTL is chained with a constant record selector and
  no visible key field; the exact selection mechanism is Unable to determine
  from source code.
- **Migration notes:** on a modern platform the persistent model collapses to a
  single report-request record (month, report flags, school list as child rows,
  schedule, requester) plus a scheduler entry. WRKDLC, MBRROLL and the
  OPTIONS/OPTIONX lookups become a request table, a sequence and configuration
  respectively; the SCHUAL/TBLSTX authority pair remains the natural source for
  a school-scoped authorisation service.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document (also section 9A of the Complete Functional Specification) |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM160CL_Studio_Income_Listing plus the shared utilities in 01_SOURCE_FILE\_SUBPROGRAMS); Business View v2 standard |
