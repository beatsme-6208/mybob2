# Reg Fee Details Download By Date
## Entity Relationship Diagram (Business View)
> **Module:** Reg Fee Details Download By Date (SPM170CL / SPM170)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPM170FM, WRKDLC, SYSEMP, GLCNTL, MENUPRF, MENUCTL, TBLSTR, OPTIONS, OPTIONX, MBRROLL, SCHUAL, TBLSTX, MKTSLP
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
| Employee Master | SYSEMP | Company number + staff number (as chained) | Prerequisite: the requester must have an employee record (definition not staged) |
| User Menu Preference | MENUPRF | User profile | Supplies the requester's staff number (and default company) |
| General Ledger Control | GLCNTL | Company number | Supplies the company number used to chain the employee record |
| School Master | TBLSTR | School number (staged JDA definition) | Existence and name lookup for a single-school selection |
| School Status | TBLSTX | School number (as used) | Active-school flag; referenced by change-marked, partly C*-commented filter chains in the staged SGM527/SST632 source (definition not staged) |
| User School Access | SCHUAL | User number + school code | Per-school authorisation record consulted by SGM527 (the SST632 declaration/chain of it is commented out in the staged listing) |
| Sales Team Staff | MKTSLP | User number (as used) | Referenced by the change-marked sales-team loop in the staged SGM527 source (mix of C*-commented and '|' change-marked lines; definition not staged) |
| School Selection Work File | WRKDLC | Store number + department number (staged JDA definition) | Per-run member holding the selected school(s) for the batch job |
| Work File Counter | MBRROLL | Member name (as used) | Next available work-file member name (used by MBRGET; definition not staged) |
| Menu Control | MENUCTL | (no key in staged definition) | Screen title and control string at start-up |
| System Options | OPTIONS | Option number | Option 8228: batch job queue name (read by MENU16) |
| Option Year Range | OPTIONX | Option number (9911/9912) | Allowed from/to year for date validation (read by DAT506; definition not staged) |
| Download Run Request | (in-session) | n/a | The on-screen request: date range, school scope, run date/time |
| Batch Download Job | SPM171JQ (job) | n/a | The submitted batch job that extracts and emails the CSV (not staged) |

## 2. ERD Diagrams

### Figure 4 -- ERD (Business View)
> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| USER_MENU_PREFERENCE : "has"
    GENERAL_LEDGER_CONTROL ||--o| EMPLOYEE_MASTER : "company of"
    USER_MENU_PREFERENCE ||--o| EMPLOYEE_MASTER : "supplies staff number"
    EMPLOYEE_MASTER ||--o{ DOWNLOAD_RUN_REQUEST : "requests"
    DOWNLOAD_RUN_REQUEST ||--|| BATCH_DOWNLOAD_JOB : "submits"
    OPTION_YEAR_RANGE ||--o| DOWNLOAD_RUN_REQUEST : "bounds dates of"
    MENU_CONTROL ||--o| DOWNLOAD_RUN_REQUEST : "titles screen for"
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION_WORK_FILE : "selected in"
    SCHOOL_STATUS ||--|| SCHOOL_MASTER : "flags"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_MASTER : "grants access to"
    USER_SCHOOL_ACCESS }o--|| USER : "granted to"
    SALES_TEAM_STAFF }o--|| USER : "member of"
    WORK_FILE_COUNTER ||--o{ SCHOOL_SELECTION_WORK_FILE : "names members of"
    SYSTEM_OPTIONS ||--o| BATCH_DOWNLOAD_JOB : "configures queue of"
```

## 3. Entity Definitions

### 3.1 Employee Master (SYSEMP)
File definition not staged; fields below are those referenced by the source.
| Field | Type | Business meaning |
|---|---|---|
| Company number | numeric 3 | Key field 1 (from General Ledger Control first record) |
| Staff number | numeric 5 | Key field 2 (from User Menu Preference) |
| Email address | alpha (EMPMAL) | Must be non-blank; delivery address for the CSV |

### 3.2 User Menu Preference (MENUPRF)
| Field | Type | Business meaning |
|---|---|---|
| User profile (MENPRF) | char 10 | Key: signed-in user profile |
| Default menu (MENDEF) | char 6 | Default menu for the user |
| Default job description (MENJBD) | char 10 | Default job description |
| Override output queue (MENPRQ) | char 10 | Output queue override |
| Override job queue (MENUJQ) | char 10 | Job queue override |
| Default G/L company (MENCMP) | numeric 3 | Default general ledger company |
| User number (MENUSR) | numeric 5 | Staff number used to chain the employee record |

### 3.3 General Ledger Control (GLCNTL)
| Field | Type | Business meaning |
|---|---|---|
| Company number (GLCMP#) | numeric 3 | Key: company number |
| Company name (GLCNAM) | char 30 | Company name |
| (remaining fields) | various | Financial control fields (periods, dates, account numbers) -- not used by this module |

### 3.4 School Master (TBLSTR)
Staged JDA definition ("MMS Store Table"); see Key Design Notes.
| Field | Type | Business meaning |
|---|---|---|
| School number (STRNUM) | numeric 3 | Key: school/store number |
| School name (STRNAM) | char 30 | School name shown on the screen name line |
| Manager name (STMNGR) | char 20 | School manager name (used by the multi-select listing) |
| Short name (STSHRT) | char 8 | School short name |
| Region number (REGNUM) | numeric 3 | Region the school belongs to |
| (remaining fields) | various | Address, phone, service center and other store attributes -- not used by this module |

### 3.5 School Status (TBLSTX)
File definition not staged; fields below are those referenced by the source.
| Field | Type | Business meaning |
|---|---|---|
| School number | numeric 3 | School the status record belongs to |
| Active flag (STBSCI) | char 1 | 'Y' = school active; filters the multi-select list and the chain-authority check |

### 3.6 User School Access (SCHUAL)
| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | numeric 5 | Key field 1: staff number |
| School code (STRNUM) | numeric 3 | Key field 2: school/store code |
| User access level (SCHALN) | numeric 1 | Access level for the user at the school |
| Default flag (SCHDFS) | char 1 | Default-school flag |

### 3.7 Sales Team Staff (MKTSLP)
File definition not staged; used by SGM527 for chain-authority checks.
| Field | Type | Business meaning |
|---|---|---|
| User number | numeric (as used) | Staff member of the sales team / staff group |
| Market type | char (as used) | 'C' etc. -- drives which schools a member has access to |

### 3.8 School Selection Work File (WRKDLC)
Staged JDA definition ("Delivery Charge Work File"); shared multi-purpose file.
| Field | Type | Business meaning |
|---|---|---|
| Store number (WSTORE) | numeric 3 | Key field 1: selected school number |
| Department number (WDEPT) | numeric 3 | Key field 2: department (zero for this module's writes) |
| Total charges (WCHARG) | numeric 9 2 | Charge amount (not used by this module) |
| Type D charges (WCAMTD) | numeric 9 2 | Charge amount (not used by this module) |
| Type T charges (WCAMTT) | numeric 9 2 | Charge amount (not used by this module) |
| Type O charges (WCAMTO) | numeric 9 2 | Charge amount (not used by this module) |

### 3.9 Work File Counter (MBRROLL)
File definition not staged; used by MBRGET.
| Field | Type | Business meaning |
|---|---|---|
| Member name | char (as used) | Key: fixed 'M' record |
| Counter | numeric (as used) | Last issued member number; incremented on each call |

### 3.10 Menu Control (MENUCTL)
| Field | Type | Business meaning |
|---|---|---|
| System name (CTLNAM) | char 40 | System name (not keyed in staged definition) |
| Centre title (CTLCTR) | char 40 | Screen centre title |
| Short name (CTLSHT) | char 10 | Short system name |
| Screen name (CTLSCR) | char 78 | Screen control string |
| Fastpath user 01-05 (CTLUS1-5) | char 10 each | Fast-path user entries |

### 3.11 System Options (OPTIONS)
| Field | Type | Business meaning |
|---|---|---|
| Option number (CTLQS#) | numeric 4 | Key: option number (8228 = batch job queue name for this module) |
| Description (CTLQDS) | char 60 | Option description |
| Status (CTLQST) | char 1 | Option status |
| Numeric value (CTLQNV) | numeric 10 3 | Numeric option value |
| Edit code (CTLQED) | char 1 | Edit code |
| Alpha value (CTLQAL) | char 10 | Alpha option value (the job queue name) |

### 3.12 Option Year Range (OPTIONX)
File definition not staged; fields below are those referenced by DAT506.
| Field | Type | Business meaning |
|---|---|---|
| Option number | numeric (9911 / 9912) | Key: 9911 = from year, 9912 = to year |
| Year value | numeric 4 (fixed position in the option value) | Allowed year for date validation |

### 3.13 Download Run Request (in-session)
| Field | Type | Business meaning |
|---|---|---|
| Date from | numeric 8 (DDMMYYYY on screen, YYYYMMDD passed) | Start of the registration fee detail period |
| Date to | numeric 8 (DDMMYYYY on screen, YYYYMMDD passed) | End of the period |
| School mode | char 1 | 'Y' = specific school(s) in the work file, 'N' = all authorised schools |
| Run at date | numeric 6 (+century) | Scheduled run date (blank = immediate) |
| Run at time | numeric 6 (HHMMSS) | Scheduled run time |

### 3.14 Batch Download Job (SPM171JQ)
| Field | Type | Business meaning |
|---|---|---|
| From date | char 8 (YYYYMMDD) | Job parameter 1 |
| To date | char 8 (YYYYMMDD) | Job parameter 2 |
| School mode | char 1 ('Y'/'N') | Job parameter 3 |
| Work-file member name | char 8 | Job parameter 4: the WRKDLC member holding the school selection |

## 4. Relationship Descriptions
- A signed-in User has at most one User Menu Preference record; it supplies the
  staff number that identifies the requester.
- The General Ledger Control company (first record) and the staff number
  together identify the Employee Master record; both must exist for the module
  to run, and the employee record must carry an email address.
- A Download Run Request is created by one Employee (requester) and references
  a date range bounded by the Option Year Range records (9911/9912) and one of
  three school scopes.
- Schools selected by the request are stored as rows of the School Selection
  Work File in a per-run member; the Work File Counter names the members.
- A School can appear in the work file only after passing existence (School
  Master) and, in multi-select mode, active-status (School Status) and
  authorisation (User School Access / Sales Team Staff) filters.
- A User School Access record grants one user access to one school; the school
  access check (SGM527) consults User School Access in its staged active code.
  The Sales Team Staff and School Status chain-authority sections in the staged
  SGM527/SST632 source mix C*-commented lines with '|' marks in columns 1-5
  (change markers, which do not disable a line under the strict fixed-format
  rule), so their effective role is Unable to determine from source code.
- The accepted request submits exactly one Batch Download Job; the System
  Options record 8228 names the job queue it is submitted to.

## 5. Key Design Notes
- The interactive program never reads the registration fee detail tables
  directly in the staged source; it only captures and validates the request
  scope. The batch job program (SPM171JQ, not staged) performs the actual
  extraction and the CSV email delivery.
- The school selection travels to the batch job through the WRKDLC work file
  plus a one-character school-mode parameter ('Y'/'N'), not through the
  program parameters alone.
- WRKDLC is a shared multi-purpose work file; the staged JDA definition
  ("Delivery Charge Work File") differs from this module's usage (only the
  store/school number field is meaningful here; department and charge fields
  are zero).
- The same staged JDA TBLSTR definition is keyed on school number only, while
  the code chains it with a two-field key list (staff number, school number);
  the production definition likely differs (see Known Gaps).
- All run parameters are passed between controller and program as fixed-format
  numeric fields (dates as eight-digit numerics, run time as six-digit
  HHMMSS).

## 6. Known Gaps and Migration Notes
- The exact fields of SYSEMP, TBLSTX, MKTSLP, OPTIONX and MBRROLL are Unable to
  determine from source code (file definitions not staged); the fields shown
  are inferred from how the staged programs reference them.
- The registration fee detail tables consumed by the batch job are not
  represented because SPM171JQ is not staged.
- Migration: the shared work file could be replaced by a module-specific
  selection object with an explicit member lifecycle; the authority lookups
  (User School Access / Sales Team Staff / School Status) could be unified into
  one service; the employee prerequisite could be enforced at sign-on rather
  than by a re-display loop.

## Diagram File Index
| Figure | File | Location in this doc |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 |

## Version History
| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S656 |
