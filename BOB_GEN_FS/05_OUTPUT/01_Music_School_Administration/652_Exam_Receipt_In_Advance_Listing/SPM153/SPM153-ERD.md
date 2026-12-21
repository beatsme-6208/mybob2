# Exam Receipt In Advance Listing

## Entity Relationship Diagram (Business View)

> **Module:** Exam Receipt In Advance Listing (SPM153CL / SPM153)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, MENUPRF, TBLSTR, WRKDLC, SCHUAL (via SGM527/SST632), OPTIONS (read via MENU16), SYSEMP (via SGM670); SPM153FM (display file, not an entity)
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
| USER | (signed-in user; no file of the module's own -- resolved through MENUPRF) | User ID | Signed-in user; internal user number used in the in-program school authority checks and the e-mail check; submits one report job request per accept |
| USER_PREFERENCE | MENUPRF | MENPRF | Preference record keyed on the user id; supplies the user's internal user number (MENUSR) used in SGM527 authority checks and the SGM670 e-mail check |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; the two same-named control lines fill the screen control lines |
| SCHOOL | TBLSTR | STRNUM | School/store master table; a directly entered school number must exist here, and the school name is displayed from it |
| SCHOOL_AUTHORITY | SCHUAL | SCHNUM + STRNUM | User + school access authority records; checked by SGM527 for a direct entry and inside SST632 for the multi-select list |
| SCHOOL_SELECTION | WRKDLC (per-run member) | WSTORE + WDEPT | The selected school number(s) for this run, written by the screen (direct entry) or by SST632 (multi-select) and handed to the batch job by member name; the only file this module writes |
| SYSTEM_OPTION | OPTIONS (read via MENU16) | Option number | Option 8228 names the job queue for the listing job |
| EMPLOYEE | SYSEMP (read via SGM670) | Unable to determine from source code (file definition not staged; SGM670 chains by company + staff number) | Employee master record; must contain an e-mail address when the Excel download is requested |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: report date, details flag, summary flag, school flag, work file member name, download flag, schedule, job queue |
| EXAM_RECEIPT | Unable to determine from source code | Unable to determine from source code | The examination fee receipt-in-advance records that the batch job SPM154JQ lists for the requested date and school scope |

Note: the only data file this module writes is SCHOOL_SELECTION (the per-run
member of WRKDLC). No master file is updated.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| USER_PREFERENCE : "preference record chained at entry; supplies internal user number"
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"
    USER ||--o| SCHOOL : "direct entry: school must exist and be authorized"
    USER ||--o{ SCHOOL_AUTHORITY : "user holds school access authority records"
    SCHOOL ||--o{ SCHOOL_AUTHORITY : "school appears on the authority records"
    USER ||--o{ SCHOOL_SELECTION : "selections written to the per-run work file member"
    SCHOOL ||--o{ SCHOOL_SELECTION : "selected school numbers are stored here"
    USER ||--o| EMPLOYEE : "employee record must hold the email address for Excel download"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SCHOOL_SELECTION ||--o| REPORT_JOB_REQUEST : "per-run member name travels as a job parameter"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT : "report date and school scope narrow the receipt records read"

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    USER_PREFERENCE {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    SCHOOL {
        numeric SCHOOL_NO PK
        string SCHOOL_NAME
    }

    SCHOOL_AUTHORITY {
        numeric USER_NO PK
        numeric SCHOOL_NO PK
        numeric ACCESS_LEVEL
        string DEFAULT_FLAG
    }

    SCHOOL_SELECTION {
        numeric STORE_NO PK
        numeric DEPT_NO PK
        numeric TOTAL_CHARGES
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    EMPLOYEE {
        numeric COMPANY_NO
        numeric STAFF_NO
        string EMAIL_ADDRESS
    }

    REPORT_JOB_REQUEST {
        string REPORT_DATE
        string DETAILS_FLAG
        string SUMMARY_FLAG
        string SCHOOL_FLAG
        string WORKFILE_MEMBER
        string DOWNLOAD_FLAG
        string SCHEDULE_DATE
        string SCHEDULE_TIME
        string JOB_QUEUE
    }

    EXAM_RECEIPT {
        string RECORD_LAYOUT
    }
```

The attributes of EXAM_RECEIPT are a placeholder: the physical file and its
layout are not staged, so no field names are claimed (see section 6). The
TOTAL_CHARGES attribute of SCHOOL_SELECTION is the only other WRKDLC field
besides the key that this module's file definition carries (a shared file --
see section 5, note 2); it is not written by this module.

## 3. Entity Definitions

### 3.1 USER (signed-in user; no file of the module's own)

The signed-in AS/400 user. There is no entry access check in the staged
source (no SGM580/GETUSR/SGM527 at entry); the user id is read from the
sign-on environment and chained into MENUPRF at start.

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (used as the MENUPRF key at start) |
| INTERNAL_USER_NO | numeric 5 0 | The user's internal user number (from MENUPRF); passed to SGM527 for school authority checks and to SGM670 for the e-mail check |

### 3.2 USER_PREFERENCE (MENUPRF)

User preference file, keyed on the user profile. Chained once at program
start by the user id; the internal user number is taken from the record (or
zero if there is no record). Available (CTLSRC); file definition staged
(MENUPRF.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_ID (MENPRF) | char 10 | Key -- user profile (user id) |
| INTERNAL_USER_NO (MENUSR) | numeric 5 0 | User number used in the school authority and e-mail checks |
| (other fields: MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP) | as staged | Present in the staged file definition but not referenced by this module |

### 3.3 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, conditional chain,
close); no MENUCTL field is referenced by name anywhere in the staged
program, except that the file's two same-named control lines (CTLCTR, CTLSCR)
are merged with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 2) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.4 SCHOOL (TBLSTR)

School/store master table. A directly entered school number must exist here;
on a hit the school name is displayed on the screen. The multi-select list
(SST632) instead lists from the school extension table TBLSTX (see 3.9 note).
Available (MMSRC/CTLSRC); file definition staged (TBLSTR.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| SCHOOL_NO (STRNUM) | numeric 3 0 | Key -- school/store number (the value the user types in the school field) |
| SCHOOL_NAME (STRNAM) | char | School name displayed next to the school field |
| (other fields) | as staged | Present in the staged file definition but not referenced by this module |

### 3.5 SCHOOL_AUTHORITY (SCHUAL)

User + school access authority records ("User Access Level Control"),
keyed on user number + store number. Consulted by the shared authority
program SGM527 (direct entry path) and inside SST632 (multi-select list).
Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_NO (SCHNUM) | numeric 5 0 | Key part 1 -- internal user number |
| SCHOOL_NO (STRNUM) | numeric 3 0 | Key part 2 -- store/school number |
| ACCESS_LEVEL (SCHALN) | numeric 1 0 | User access level for that school |
| DEFAULT_FLAG (SCHDFS) | char 1 | Default flag |

(SGM527 also consults the market/sales-plan and school-extension tables when
SCHUAL has no direct hit; those files are not part of this module's staged
source.)

### 3.6 SCHOOL_SELECTION (WRKDLC, per-run member)

The selected school number(s) for this run. WRKDLC is a shared work file
("Delivery Charge Work File"); the controller allocates a fresh member of it
before the screen opens and overrides the file to that member, so this run's
selections are private. The screen writes a directly entered school (one
record); SST632 writes one record per multi-selected school. The member name
is passed to the batch job on accept; on cancel the member is deleted.
Available; file definition staged (WRKDLC.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| STORE_NO (WSTORE) | numeric 3 0 | Key part 1 -- carries the selected school number in this module's use (column heading "Billing Store" in the shared definition) |
| DEPT_NO (WDEPT) | numeric 3 0 | Key part 2 -- second key field of the shared definition ("Billing Dept"); the staged module source sets only the store field for a direct entry (the department value is Unable to determine from source code) |
| TOTAL_CHARGES (WCHARG) | numeric 9 2 | Part of the shared file layout ("Total Charges"); not written by this module |
| (other fields: WCAMTD, WCAMTT, WCAMTO) | as staged | Part of the shared file layout; not written by this module |

### 3.7 SYSTEM_OPTION (OPTIONS, read via MENU16)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder). File definition staged (OPTIONS.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO | numeric | Option number; 8228 names the job queue for the listing job |
| OPTION_VALUE (CTLQAL) | char 10 | The value stored into the job-queue variable (in the staged OPTIONS definition this is the field labelled alarm-queue-name) |

The business meaning of option 8228 is maintained outside this module's
source.

### 3.8 EMPLOYEE (SYSEMP, read via SGM670)

Employee master record, consulted only when the Excel download is answered
'Y': the shared e-mail check (SGM670) finds the user's employee record (via
the company control record and the staff number from the user preference)
and returns whether an e-mail address is present. File definition NOT staged
(SYSEMP.pf not in staging); the fields below are those referenced in the
staged SGM670 source.

| Field | Type | Business meaning |
|---|---|---|
| COMPANY_NO | as used by SGM670 | Company key part for the lookup (from the company control record GLCNTL, staged) |
| STAFF_NO | as used by SGM670 | Staff number (from the user preference record) |
| EMAIL_ADDRESS (EMPMAL) | as used by SGM670 | Employee e-mail address; must be present for a 'Y' download answer |

### 3.9 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job
SPM154JQ (job EXM_RIA). No record is written to any data file (the school
selection itself lives in the per-run WORKFILE_MEMBER); the remaining values
travel as job parameters plus the job schedule attributes.

| Field | Type | Business meaning |
|---|---|---|
| REPORT_DATE | char 8 | The report date as at, in year-month-day form |
| DETAILS_FLAG | char 1 | "1. Details by School" listing requested (X) |
| SUMMARY_FLAG | char 1 | "2. Summary By School, Exam Grade" listing requested (X) |
| SCHOOL_FLAG | char 1 | 'Y' when school(s) are selected (direct entry or multi-select); 'N' when none |
| WORKFILE_MEMBER | char 10 | Name of the per-run WRKDLC member carrying the selected school number(s) |
| DOWNLOAD_FLAG | char 1 | 'Y' = deliver the data in Excel format by e-mail, 'N' = no |
| SCHEDULE_DATE | char 6 | Job start date (only when a schedule is given) |
| SCHEDULE_TIME | char 6 | Job start time (only when a schedule is given) |
| JOB_QUEUE | char 10 | Target job queue name (from option 8228) |

Note on the multi-select school source: SST632 lists its schools from the
school extension table TBLSTX (selectable indicator) -- TBLSTX.pf is not
staged, so TBLSTX is treated as Not found for this build.

### 3.10 EXAM_RECEIPT (physical file Unable to determine from source code)

The examination fee receipt-in-advance records that the batch job SPM154JQ
reads and lists for the requested report date and school scope. The physical
file is referenced only indirectly (by a program whose source is not staged),
so its name and layout are Unable to determine from source code. The single
diagram attribute RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- USER_PREFERENCE | One-to-one | The preference record is chained once at start by the user id; its internal user number is used in the in-program authority and e-mail checks (zero if no record) |
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is read once when the screen program starts; its two same-named control lines populate the screen control lines |
| USER -- SCHOOL | One-to-one (at entry) | A directly entered school number must exist in the school master and be authorized for the user (SGM527); the school name is then displayed |
| USER -- SCHOOL_AUTHORITY | One-to-many | The user's school access authority records, consulted by SGM527 (direct entry) and by SST632 (multi-select list) |
| SCHOOL -- SCHOOL_AUTHORITY | One-to-many | Each school appears on the authority records of the users authorized for it |
| USER -- SCHOOL_SELECTION | One-to-many (per run) | The user's selection(s) for this run are written to the private per-run work file member by the screen (direct entry) or by SST632 (multi-select) |
| SCHOOL -- SCHOOL_SELECTION | One-to-many | Each selected school number is stored as a record of the per-run work file member |
| USER -- EMPLOYEE | One-to-one | The user's employee record must hold an e-mail address when the Excel download is answered 'Y' (checked via SGM670) |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each Accept by the user creates one report job request carrying the selection and the schedule |
| SCHOOL_SELECTION -- REPORT_JOB_REQUEST | One-to-one | The per-run member name travels as a job parameter so the batch job reads exactly the schools selected for this run |
| REPORT_JOB_REQUEST -- EXAM_RECEIPT | One-to-many | The requested report date and school scope narrow the set of exam receipt-in-advance records the batch job reads and lists (the receipt file itself is not staged) |

## 5. Key Design Notes

1. **Request-and-submit module with a private per-run work file.** Unlike the
   sibling S651 (which writes no data file at all), this module creates a
   per-run member of the shared work file WRKDLC, overrides the file to it,
   writes the school selection(s) there, and hands the member name to the
   batch job. On cancel the member is deleted; all file overrides are cleared
   at the end of the controller.
2. **WRKDLC is a shared file, reused here.** The staged definition of WRKDLC
   is "Delivery Charge Work File" (key billing store + billing department,
   plus four charge fields). This module uses only the store key field to
   carry school numbers; the charge fields are part of the shared layout but
   are not written here.
3. **The batch job owns the data access.** All reading of exam receipt data
   happens in SPM154JQ, which is not staged; the EXAM_RECEIPT entity is shown
   as a logical consumer with an undetermined layout.
4. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source.
5. **Authorization is in-program, not at entry.** There is no entry access
   check in the staged CLP; instead the module enforces school-level
   authorization in-program (SGM527 on a directly entered school; SST632's
   list pre-filtered to selectable, authorized schools). The internal user
   number comes from MENUPRF, not from an access-check return value.
6. **No foreign-key enforcement anywhere.** The preference chain, the school
   master chain, the authority checks, the option lookup, and the job
   submission are all unenforced lookups; all validation in the module is
   user-input validation on the screen.

## 6. Known Gaps and Migration Notes

- **SPM154JQ is not staged.** The physical exam receipt file, its layout, and
  the school scoping of a "no school selected" run cannot be documented; the
  EXAM_RECEIPT entity is therefore a placeholder (Unable to determine from
  source code).
- **SYSEMP.pf and TBLSTX.pf are not staged.** The employee master (used by
  SGM670 for the e-mail check) and the school extension table (used by
  SST632 for the multi-select list) have no staged file definitions; their
  fields are described only as referenced by the staged calling programs, and
  TBLSTX is treated as Not found for this build.
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not
  found for this build); the system-date fetch/conversion behaviour they
  provide is inferred, not verifiable from staged source.
- **Staged file definitions:** MENUCTL.pf, MENUPRF.pf, TBLSTR.pf, WRKDLC.pf,
  SCHUAL.pf, OPTIONS.pf and GLCNTL.pf are staged in _SUBPROGRAMS;
  SPM153FM.DSPF is staged with this module. No other file definitions are
  involved in the staged source.
- **Menu control key:** the file is externally described and chained without
  any visible key field; the key used for the chain is Unable to determine
  from source code.
- **Migration notes:** on a modern platform this module becomes a thin
  request form plus a scheduled batch submission with a per-run selection
  context; the shared date utilities (DATGET, DATCHG, DATE10, DAT505, DAT506,
  DAT507, SGM525, IDATE) map directly to native date/time handling, the
  option-8228 job-queue lookup maps to a configuration setting, and the
  reused WRKDLC work file maps to a dedicated per-run selection table.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing); Business View v2 standard |
