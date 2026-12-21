# Licensee/Satellite PayLst - Email

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite PayLst - Email (SFC809CL / SFC809)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SFCMST, SFRUAL, SFLPRD, MENUPRF, MENUCTL, OPTIONS (read
> via MENU16), SYSEMP (read via SGM670); SFC809FM (display file, not an
> entity)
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
| USER | MENUPRF | User profile (MENPRF) | Signed-in user resolved to an internal user number (MENUSR); drives id defaulting and per-id authorization |
| USER_ACCESS | SFRUAL | User number + licensee/satellite id (key list INUSR#, id) | Licensee user access list: which ids the user may act on; supplies the default id range |
| LICENSEE_SATELLITE | SFCMST | Licensee/satellite id (3-digit numeric, as chained) | Licensee/satellite master; existence check and 40-character description (SFFRDS) display |
| PAYROLL_PERIOD | SFLPRD | Year/month + licensee/satellite id (SFLLID) | Monthly payroll/royalty period rows; data-existence check before accept |
| EMPLOYEE | SYSEMP (read via SGM670) | Company number + staff number | Staff e-mail address (EMPMAL); gates the PDF e-mail option |
| MENU_CONTROL | MENUCTL | Unable to determine from source code (staged definition has no keyed field; chained with key 1) | Control record read once at start; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the target job queue for the pay list job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: id from, id to, year/month, PDF flag, job queue |

Note: this module writes no data file. The only "record" it creates is the
parameter set (REPORT_JOB_REQUEST) handed to the batch job. All reading of
payroll data for the actual list, and the e-mail sending, happen in the batch
job SFC809JQ, which is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_ACCESS : "one user number may hold many authorized ids"
    USER_ACCESS }o--|| LICENSEE_SATELLITE : "authorized id must exist in the master"
    LICENSEE_SATELLITE ||--o{ PAYROLL_PERIOD : "one licensee has monthly payroll rows"
    USER ||--o| EMPLOYEE : "staff record decides the email gate"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ PAYROLL_PERIOD : "month and id range scope the records the batch job reads"

    USER {
        string USER_PROFILE_PK "MENPRF, resolved by CHAIN on the job user"
        numeric INTERNAL_USER_NO "MENUSR 5 0"
    }

    USER_ACCESS {
        numeric USER_NO "INUSR number, first key field used"
        string LICENSEE_ID "SFULID, authorized licensee/satellite id"
    }

    LICENSEE_SATELLITE {
        numeric LICENSEE_ID_PK "chained by the 3-digit id"
        string DESCRIPTION "SFFRDS 40 char"
    }

    PAYROLL_PERIOD {
        numeric YEAR_MONTH "first key part, YYYYMM"
        numeric LICENSEE_ID "SFLLID, second key part"
    }

    EMPLOYEE {
        numeric COMPANY_NO
        numeric STAFF_NO
        string EMAIL_ADDRESS "EMPMAL, presence gates the PDF option"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "CTLCTR"
        string CONTROL_LINE_2 "CTLSCR"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK "8228 for this module"
        string OPTION_VALUE "alpha value used as job queue name"
    }

    REPORT_JOB_REQUEST {
        string ID_FROM "3 char"
        string ID_TO "3 char"
        string YEAR_MONTH "6 char"
        string PDF_FLAG "1 char, X or blank"
        string JOB_QUEUE "from option 8228"
    }
```

The PAYROLL_PERIOD entity's only confirmed attributes are the two key parts
used by this program's key list and scan; the full layouts of SFRUAL, SFCMST
and SFLPRD are Unable to determine from source code (definitions not staged).

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

Menu/user profile file. The screen program chains it with the signed-in job
user (system user id) to obtain the internal user number MENUSR (5,0); if
the profile is absent the number becomes 0. Available (CTLSRC); file
definition staged (MENUPRF.pf in _SUBPROGRAMS). The staged definition also
holds default menu, job description, override outq, override jobq and default
GL company fields, none of which this module touches.

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | User profile (key) |
| MENUSR | numeric 5 0 | Internal user number used against SFRUAL and SYSEMP |

### 3.2 USER_ACCESS (SFRUAL)

Licensee user access list. Chained and scanned with key lists whose key
fields are the internal user number (referenced as INUSR#) and a
licensee/satellite id (SFULID). Supplies the defaulted id range (first and
last authorized id) and the per-id authorization ("You are not authorised to
access this Id" otherwise). File definition not staged: Not found; only the
field names referenced by the program can be documented.

| Field | Type | Business meaning |
|---|---|---|
| INUSR# | numeric (per program use) | Internal user number, first key field |
| SFULID | numeric 3 (per program use) | Authorized licensee/satellite id |

### 3.3 LICENSEE_SATELLITE (SFCMST)

Licensee/satellite master. Chained by the 3-digit id; the 40-character
description field SFFRDS fills the description shown beside each id. File
definition not staged: Not found.

| Field | Type | Business meaning |
|---|---|---|
| (id, name unknown) | numeric 3 as chained | Licensee/satellite id |
| SFFRDS | char 40 | Licensee/satellite description |

### 3.4 PAYROLL_PERIOD (SFLPRD)

Licensee monthly payroll/royalty period file. The program positions with the
key list (year/month, id from) and reads on with the partial key year/month;
the scan stops at the first record whose id (SFLLID) exceeds id to. A month
with at least one record in the requested id range must exist before the
request is accepted. File definition not staged: Not found.

| Field | Type | Business meaning |
|---|---|---|
| (month, name unknown) | numeric 6 as chained | Payroll year/month |
| SFLLID | numeric 3 (per program use) | Licensee/satellite id of the period row |

### 3.5 EMPLOYEE (SYSEMP, via SGM670)

Employee master. The staged email-check utility SGM670 reads the company
number from the company control file (GLCNTL, definition staged in
_SUBPROGRAMS), resolves the signed-in profile to a staff number via MENUPRF,
chains SYSEMP by (company, staff) and returns 'Y' only when the employee's
e-mail address field (EMPMAL) is non-blank. SYSEMP itself: Not found (file
definition not staged).

| Field | Type | Business meaning |
|---|---|---|
| (company, staff) | numeric | Chain key (company 3, staff 5 per SGM670 use) |
| EMPMAL | char (unknown) | E-mail address; presence gates the PDF option |

### 3.6 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, chain with key 1,
close); no MENUCTL field is referenced by name anywhere in the staged
program, except that the file's two same-named control lines (CTLCTR, CTLSCR)
are merged with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 21) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.7 SYSTEM_OPTION (OPTIONS)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder). File definition staged (OPTIONS.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO (CTLQS#) | numeric 4 0 | Option number; 8228 = target job queue for the pay list job (per the controller comment "Get Option Value to determine the Name of the JOBQ") |
| OPTION_VALUE (CTLQAL) | char 10 | Alpha value stored into the job-queue variable |

### 3.8 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SFC809JQ.
No record is written to any file; the values travel as job parameters plus
the job attributes (name PAY_LIST, target queue).

| Field | Type | Business meaning |
|---|---|---|
| ID_FROM | char 3 | Licensee/satellite id from (numeric-to-character conversion in the controller) |
| ID_TO | char 3 | Licensee/satellite id to |
| YEAR_MONTH | char 6 | Teacher payroll year/month as accepted |
| PDF_FLAG | char 1 | PDF e-mail delivery requested (X or blank) |
| JOB_QUEUE | char 10 | Target job queue name (from option 8228) |

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- USER_ACCESS | One-to-many | The user's internal number keys the list of authorized licensee/satellite ids; its first and last entries default the screen range |
| USER_ACCESS -- LICENSEE_SATELLITE | Many-to-one (checked) | Every authorized/entered id must exist in the licensee/satellite master; the master supplies the description |
| LICENSEE_SATELLITE -- PAYROLL_PERIOD | One-to-many | Each licensee can have one payroll/royalty period row per processed month |
| USER -- EMPLOYEE | One-to-one (optional) | The signed-in profile maps to a staff record; a non-blank e-mail address opens the PDF option |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each accept creates one report job request |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- PAYROLL_PERIOD | One-to-many | The accepted month and id range scope the payroll rows the batch job reads and lists (the batch job itself is not staged) |

## 5. Key Design Notes

1. **Pure request-and-submit module.** This module writes no data file at
   all: no master update, no working file, no scratch member. The only
   "record" is the parameter set handed to the batch job.
2. **The batch job owns the payroll output and the e-mail sending.** All
   reading of payroll detail for the list, PDF creation, and mail delivery
   happen in SFC809JQ, which is not staged; the PAYROLL_PERIOD entity is
   shown as a logical consumer read by the interactive program only for the
   existence check.
3. **Application-level authorization only.** The id-range checks against
   SFRUAL and the master-existence checks against SFCMST are all unenforced
   lookups (no DBMS constraints); the pay-roll existence check is likewise a
   read. There is no unique or referential enforcement visible in the staged
   definitions.
4. **Two user-identity sources.** Entry authentication uses SGM580 (school
   user world) in the controller, while the screen program resolves the
   internal user number independently from MENUPRF; the controller does not
   pass its SGM580-returned user number into the screen program.
5. **The e-mail gate is a presence test, not a preference.** SGM670 answers
   only "does this user have any e-mail address"; the module stores nothing
   about the choice beyond the transient X flag.
6. **Job queue target is external configuration.** The value of system
   option 8228 (read via MENU16) determines the batch job queue; it is
   maintained outside this module's source.

## 6. Known Gaps and Migration Notes

- **SFC809JQ is not staged.** The batch job that lists the pay list and sends
  the e-mails is absent from staging; the e-mail half of this module
  (service, recipients, PDF generation, error handling) is Unable to
  determine from source code.
- **SFRUAL, SFCMST and SFLPRD definitions are not staged** (Not found). Only
  field names referenced by the program (INUSR#, SFULID, SFFRDS, SFLLID) and
  the key shapes implied by the program's key lists can be documented; full
  layouts are not claimed.
- **SYSEMP is not staged** (Not found); its use here is second-hand through
  the staged utility SGM670. GLCNTL's definition is staged in _SUBPROGRAMS.
- **Menu control key:** MENUCTL is chained with the literal key 1, but the
  staged MENUCTL definition shows no key field; the key used for the chain is
  Unable to determine from source code.
- **Staged file definitions:** MENUPRF.pf, MENUCTL.pf, OPTIONS.pf and
  GLCNTL.pf in _SUBPROGRAMS; SFC809FM.DSPF is staged with this module.
- **Migration notes:** on a modern platform this module becomes a thin
  request form plus an immediate batch submission; the shared date utilities
  (DAT508, DAT507, SGM525, DAT506) map to native date handling, the
  option-8228 job-queue lookup maps to a configuration setting, and the
  SGM670 e-mail presence test maps to a user-profile attribute check.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email); Business View v2 standard |
