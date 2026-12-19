# GIRO eDDA Confirmed A/C Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** GIRO eDDA Confirmed A/C Enquiry (SPM227CL / SPM227)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SSTWGHL1, SSTWGHL2, SSTWGD, SGMCLS, SSTMST, TBLSTR, SCHUALL1, MENUPRF, MENUCTL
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
| eDDA Confirmed Account (by student) | SSTWGHL1 | Student Number + Type | Primary subfile source (key modes 1 and 3) |
| eDDA Confirmed Account (by account) | SSTWGHL2 | GIRO Account Number | Alternate index of the same records (key mode 2) |
| Waiting List Detail | SSTWGD | Batch Number | Maps a batch number to its waiting-list class |
| Class Master | SGMCLS | Class Number | Provides the class's school number (mode 3 filter) |
| Student Master | SSTMST | Student Number | Validates the student number; supplies name parts |
| Store | TBLSTR | Store Number | Validates the school number; supplies the short name |
| User School Authorisation | SCHUALL1 | User Number + Default Flag + Store Number | The signed-on user's school |
| Menu User Preference | MENUPRF | Menu Profile (user ID) | The signed-on user's user number |
| System Control | MENUCTL | Control key (record 1) | System name for the header and command line |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EDDA_CONFIRMED_ACCOUNT }o--|| STUDENT_MASTER : "belongs to"
    EDDA_CONFIRMED_ACCOUNT ||--o| WAITING_LIST_DETAIL : "batch maps to"
    WAITING_LIST_DETAIL }o--|| CLASS_MASTER : "class of"
    CLASS_MASTER }o--|| STORE : "runs at school"
    USER_SCHOOL_AUTH }o--|| STORE : "authorised for school"
    MENU_USER_PREFERENCE ||--o| USER_SCHOOL_AUTH : "user number of"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    EDDA_CONFIRMED_ACCOUNT {
        int BatchNumber "Batch of the eDDA run"
        int StudentNumber "Student the eDDA belongs to"
        string RecordStatus "Status character from SWGSTS table"
        int StudentType "Type, default 1"
        string BankBranchCode "Bank branch code"
        string BankCode "Bank code"
        string GiroAccount "GIRO account number"
        string PayeeName "Payee name on the account"
        int EDDACreationDate "eDDA creation date, YMD"
    }
    STUDENT_MASTER {
        int StudentNumber "Student number"
        string FirstName "First name"
        string MiddleName "Middle or last name"
        string LastName "Last or maiden name"
    }
    WAITING_LIST_DETAIL {
        int BatchNumber "Waiting list batch number"
        int ClassName "Waiting list class"
    }
    CLASS_MASTER {
        int ClassNumber "Class number"
        int SchoolNumber "School the class belongs to"
        string ClassStatus "Class status"
    }
    STORE {
        int StoreNumber "School/store number"
        string StoreShortName "Short name shown on screen"
        string StoreName "Full store name"
    }
    USER_SCHOOL_AUTH {
        int UserNumber "User number"
        int SchoolNumber "Authorised school"
    }
    MENU_USER_PREFERENCE {
        string UserId "Signed-on user ID"
        int UserNumber "User number used for school lookup"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "GIRO eDDA Confirmed Account Enquiry"
    }
```

## 3. Entity Definitions

### 3.1 eDDA Confirmed Account (SSTWGHL1 / SSTWGHL2)

The physical file definitions are not staged; the fields below are the business
meaning of the fields used by the program and display file. SSTWGHL1 and
SSTWGHL2 are two access paths to the confirmed eDDA account records (one
keyed by student number and type, the other keyed by GIRO account number).

| Field | Type | Business meaning |
|---|---|---|
| Batch Number (SWBNUM) | 8-digit | Batch number of the eDDA run |
| Student Number (SWGNUM) | 8-digit | Student the eDDA belongs to |
| Bank Branch Code (SWGBKC) | 4-char | Bank branch code |
| Bank Code (SWGBRC) | 3-char | Bank code |
| GIRO Account (SWGACC) | 11-char | GIRO account number |
| Payee Name (SWGNAM) | 10-char | Payee name on the account |
| Record Status (SWGSTS) | 1-char | Status character (table SWGSTS via TBLF04) |
| eDDA Creation Date (SWEDDD) | 8-digit | Date the eDDA was created (YYYYMMDD; shown DDMMYYYY) |

Keys: SSTWGHL1 keyed by (Student Number, Type); SSTWGHL2 keyed by GIRO
Account Number (inferred from the RPG SETLL usage).

### 3.2 Waiting List Detail (SSTWGD)

| Field | Type | Business meaning |
|---|---|---|
| Batch Number (SWBNUM) | 8-digit | Waiting list batch (the file key used by this module) |
| Class Name (SWCLNM) | 8-digit | The waiting-list class for the batch |

### 3.3 Class Master (SGMCLS)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf` (Class Master).

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | 8-digit | Class number (key) |
| STRNUM | 3-digit | Store (school) number the class belongs to |
| SGUNUM | 6-digit | Course unit number |
| SCLSTS | 1-char | Class status |
| SCLCDT / SCLUDT | 8-digit | Created / updated date |

### 3.4 Student Master (SSTMST)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SSTMST.pf` (Student Master
File).

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | 8-digit | Student number (key; the CHAIN key used by this module) |
| SSFNAM | 12-char | First name (surname) |
| SSLNAM | 16-char | Middle or last name |
| SSONAM | 16-char | Last or maiden name |

The name parts are concatenated into a display name by SST508.

### 3.5 Store (TBLSTR)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (MMS Store Table).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3-digit | Store (school) number (key) |
| STRNAM | 30-char | Store name |
| STSHRT | 8-char | Short name (shown on screen) |
| REGNUM | 3-digit | Region number |

### 3.6 User School Authorisation (SCHUALL1)

Logical file over the school authorisation file, staged in
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf`; keys: user number, default flag
(descend), store number.

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5-digit | User number |
| SCHDFS | 1-char | Default flag |
| STRNUM | 3-digit | Authorised store (school) number |

### 3.7 Menu User Preference (MENUPRF)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10-char | User profile (key; the signed-on user ID) |
| MENUSR | 5-digit | User number (used to find the user's school) |
| MENDEF | 6-char | Default menu |

### 3.8 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

## 4. Relationship Descriptions

- **EDDA_CONFIRMED_ACCOUNT }o--|| STUDENT_MASTER ("belongs to")**: each eDDA
  record carries a student number that references the student master; the name
  is resolved for display (blank when the student is not found).
- **EDDA_CONFIRMED_ACCOUNT ||--o| WAITING_LIST_DETAIL ("batch maps to")** and
  **WAITING_LIST_DETAIL }o--|| CLASS_MASTER ("class of")**: in key mode 3 the
  record's batch number is looked up in the waiting-list detail to find its
  class, and the class is chained in the class master to obtain the school.
- **CLASS_MASTER }o--|| STORE ("runs at school")**: the class's school number
  references the store; mode 3 keeps only lines whose class school equals the
  entered school.
- **USER_SCHOOL_AUTH }o--|| STORE ("authorised for school")** and
  **MENU_USER_PREFERENCE ||--o| USER_SCHOOL_AUTH ("user number of")**: the
  signed-on user ID is mapped to a user number, then to the user's school,
  which is the default start school for the search.
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the
  system control file provides the header name and command-line text.

## 5. Key Design Notes

- The eDDA confirmed account data is kept in two indexed files (by student and
  by account) that mirror each other; this is the OPM pattern of physical
  indexes instead of secondary keys.
- The record status is a character decoded through a business table (SWGSTS)
  looked up by TBLF04; the default status is "E".
- The module is read-only against every file.
- The mode-3 school filter joins eDDA record to waiting-list detail to class
  master to store -- a three-step derivation per candidate line.

## 6. Known Gaps and Migration Notes

- SSTWGHL1, SSTWGHL2 and SSTWGD definitions are not staged; field names/types
  are from the RPG/DSPF usage and the keys are inferred from the SETLL usage.
- The relationship between SSTWGHL1 and SSTWGHL2 (same underlying records, two
  indexes) is inferred; not provable from the staged source.
- Migration: the two eDDA index files map to one table with composite indexes
  on (student_number, type) and (giro_account); the batch-to-class-to-school
  derivation becomes a SQL join with server-side school filtering.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (SPM227.RPG, SPM227CL.clp, SPM227FM.DSPF; SGMCLS.pf, SSTMST.pf, TBLSTR.pf, SCHUALL1.lf, MENUPRF.pf, MENUCTL.pf definitions) for S564 |
