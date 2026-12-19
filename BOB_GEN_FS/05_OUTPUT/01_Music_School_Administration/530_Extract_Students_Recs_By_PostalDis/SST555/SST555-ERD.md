# Extract Students Recs By Postal Dis
## Entity Relationship Diagram (Business View)

> **Module:** Extract Students Recs By Postal Dis (SST555CL / SST555 / SST555JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SST555FM (DSPF), MENUCTL, MENUPRF, TBLSTR, MKTPSC, WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX, SGPOST1
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

The interactive part of this module touches control/preference files and six per-run
selection work files (the chosen base/course/course-unit scope, the chosen store, and the
postal list). The record writers (not staged) fill the per-run student record files; the
background job builds the e-mail message file and copies the per-run output file to the CSV
stream file.

| Business Entity | Physical File | Key | Role in this module | Staged? |
|---|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used for SGM580 authentication and the User Preference chain | System |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a 5-digit user number is retrieved but used only by the commented-out store check (BR-003) | CTLSRC (def not staged) |
| System Control | MENUCTL | control key 1 | Screen title, centred name, and footer shown on SCRN1 | CTLSRC |
| Store | TBLSTR | Store Number | Validates the single school entry and displays the store short name (SST555) | Staged (_SUBPROGRAMS) |
| Postal Sector | MKTPSC | (not staged) | Source of the "all sectors" list (sector description copied into the per-run postal list) | Not staged |
| Base Selection | WRKBSE (per-run member) | (not staged) | Per-run selection list by Course Base (built by the unstaged SST558/SST557) | Not staged |
| Course Selection | WRKDPT (per-run member) | (repurposed layout) | Per-run selection list by Course Code (built by the staged SST640 / unstaged SST560) | Staged (_SUBPROGRAMS; "Vendor/Dept/Sub Dept as Key" layout, repurposed) |
| Course Unit Selection | WRKTER (per-run member) | (not staged) | Per-run selection list by Course Unit (built by the unstaged SST559/SST561) | Not staged |
| School Selection | WRKDLC (per-run member) | Billing Store (WSTORE) | Per-run single-store selection written by SST555 | Staged (_SUBPROGRAMS; "Delivery Charge Work File" layout, repurposed) |
| Postal List | WRKIMG (per-run member) | (not staged) | Per-run list of postal sectors -- all sectors from the postal table, or the hand-picked set | Not staged |
| Student Extract Record | WRKDEM (per-run member) | (not staged) | Per-run store student records written by the unstaged writers | Not staged |
| Extract Output | SCGIRX (per-run member) | (not staged) | Per-run store student records output; copied to the CSV stream file by the job | Not staged |
| Download Message | SGPOST1 (per-run member) | (not staged) | E-mail message body; created and copied by the job | Not staged |

---

## 2. ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves. The seven per-run
> work files (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX) and MKTPSC/SGPOST1
> are not staged as definitions; their attributes are inferred from usage in
> SST555/SST555CL/SST555JQ and the CPYTOIMPF parameters.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string UserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenFooter
    }
    STORE {
        string StoreNumber PK
        string StoreName
        string StoreShortName
    }
    POSTAL_SECTOR {
        string SectorDescription
    }
    SCHOOL_SELECTION {
        string SelectedStore "Billing Store"
    }
    BASE_SELECTION {
        string BaseEntry "per-run list"
    }
    COURSE_SELECTION {
        string CourseEntry "per-run list"
    }
    COURSE_UNIT_SELECTION {
        string UnitEntry "per-run list"
    }
    POSTAL_LIST {
        string PostalEntry "per-run list"
    }
    STUDENT_EXTRACT_RECORD {
        string RecordFields "per unstaged writers"
    }
    EXTRACT_OUTPUT {
        string OutputRecord "CSV source"
    }
    DOWNLOAD_MESSAGE {
        string MessageBody
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
    STORE ||--o| SCHOOL_SELECTION : "the entered school becomes the per-run selection"
    STORE ||--o{ STUDENT_EXTRACT_RECORD : "has zero or more extracted students"
    POSTAL_SECTOR ||--o{ POSTAL_LIST : "each sector can appear in the per-run list"
    POSTAL_LIST }o--|| STUDENT_EXTRACT_RECORD : "scopes the extracted records"
    STUDENT_EXTRACT_RECORD }o--|| EXTRACT_OUTPUT : "each record appears in the output"
    EXTRACT_OUTPUT ||--o| DOWNLOAD_MESSAGE : "the output is attached to the email"
```

> **Rendering note:** The three per-run dimension selection files (Base, Course, Course
> Unit) have no provable field-level relationship to the other entities from the staged
> source -- the programs that populate them (SST558/SST557, SST560, SST559/SST561) are not
> staged -- and are therefore described in the entity definitions and design notes rather
> than drawn with relationships.

---

## 3. Entity Definitions

### 3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SST555CL
retrieves it (RTVUSRPRF) for SGM580 authentication, and SST555 reads the profile name
(SDS columns 254-263) to chain the User Preference record. No business attributes are
stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

### 3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SST555 chains it by user profile
name at startup and retrieves a 5-digit user number (INUSR# = MENUSR when found, 0 when
not). The retrieved value is used only by the commented-out store-authorization check
(BR-003); the staged source never uses it otherwise. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| User Number | Numeric 5,0 (MENUSR, from source usage) | Retrieved at startup; only referenced by the commented-out SGM527 check |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen title, centred name, and footer for SCRN1. Opened, chained on key 1,
and closed at startup of SST555. Source library: BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Footer | Char (CTLSCR) | Bottom-of-screen footer on SCRN1 |

### 3.4 Store (TBLSTR)

**Purpose:** The store master. SST555 chains it on the entered school number to validate
the school (ERR,11 if missing) and to display the store short name. Definition staged in
_SUBPROGRAMS; source library BIBASSRC/MMSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Store Number | (chain key, from INSTR) | 3-digit store code entered on SCRN1 |
| Store Name | (from source usage) | Store name |
| Store Short Name | (STSHRT) | Displayed next to the School field on SCRN1 (WTRNAM) |

### 3.5 Postal Sector (MKTPSC)

**Purpose:** The postal sector table. When "Print All Postal Sector" is selected, SST555
reads every sector record and copies the sector description (MSPDIS) into the per-run
postal list (WRKIMG). Definition not staged; the attribute names are inferred from usage in
SST555.

| Field | Type | Business meaning |
|---|---|---|
| (sector key) | (not staged) | Chain/read key of the postal table |
| Sector Description | (MSPDIS, from source usage) | Copied into the per-run postal list record (WCNUMB field) |

### 3.6 Base Selection (WRKBSE, per-run member)

**Purpose:** Per-run work file holding the selected base scope for the "by Course Base"
path. Created and overridden by the controller; populated by the unstaged SST558 (school/
base selection) and consumed by the unstaged writer SST557. Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| (base entries) | (not staged) | The chosen base selection list; layout Unable to determine from source code |

### 3.7 Course Selection (WRKDPT, per-run member)

**Purpose:** Per-run work file holding the selected course scope for the "by Course Code"
path. Created and overridden by the controller; populated by the staged course selection
screen SST640 and consumed by the unstaged writer SST560. Physical file: WRKDPT (staged in
_SUBPROGRAMS; staged layout is "Vendor/Dept/Sub Dept as Key" -- repurposed here).

| Field | Type | Business meaning |
|---|---|---|
| (course entries) | (staged layout fields) | The chosen course selection list under the repurposed layout; exact field usage Unable to determine from source code |

### 3.8 Course Unit Selection (WRKTER, per-run member)

**Purpose:** Per-run work file holding the selected course-unit scope for the "by Course
Unit" path. Created and overridden by the controller; populated by the unstaged SST559 and
consumed by the unstaged writer SST561. Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| (course unit entries) | (not staged) | The chosen course-unit selection list; layout Unable to determine from source code |

### 3.9 School Selection (WRKDLC, per-run member)

**Purpose:** Per-run selection work file: when a single store is chosen, its number is
written under Billing Store (WSTORE) by SST555. SST555CL creates the member; SST555 writes
it; the controller removes it on both the accept and cancel paths. Physical file: WRKDLC
(staged in _SUBPROGRAMS; staged layout is the "Delivery Charge Work File" -- repurposed
here).

| Field | Type | Business meaning |
|---|---|---|
| Selected Store | Numeric 3,0 (WSTORE, key) | The chosen single school number |

### 3.10 Postal List (WRKIMG, per-run member)

**Purpose:** Per-run list of postal sectors. For "Print All Postal Sector", SST555 clears
the member and writes one record per sector in the postal table (sector description copied
into the record's number field, WCNUMB). For "To Select Postal Sector", the unstaged
SST556 is the picker that fills the list. Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Postal Entry | (WCNUMB, from source usage) | Holds the postal sector description copied from the postal table |

### 3.11 Student Extract Record (WRKDEM, per-run member)

**Purpose:** Per-run work file holding the store student records written by the unstaged
writers (SST557/SST560/SST561). The background job re-overrides this member and removes it
at the end. Definition not staged; the row layout is defined by the unstaged writers and is
Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (record fields) | (not staged) | Student records for the selected scope; layout Unable to determine from source code |

### 3.12 Extract Output (SCGIRX, per-run member)

**Purpose:** Per-run work file holding the store student records output written by the
unstaged writers. The background job re-overrides this member and copies it to the CSV
stream file (PC-ASCII, LF-delimited, ENQ X'05' field delimiter, period decimal point).
Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Output Record | (not staged) | One output row per extracted record; the CSV source; layout per the unstaged writers |

### 3.13 Download Message (SGPOST1, per-run member)

**Purpose:** Per-run work file holding the e-mail message body. SST555JQ creates and
overrides the member, and copies it to the message stream file (CRLF-delimited, fixed
length). Who populates it is Unable to determine from source code (presumed DEV584 or an
unstaged helper). Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Message Body | (not available) | Text copied to the e-mail message stream file; layout Unable to determine from source code |

---

## 4. Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SST555 chains User Preference on the logged-on user profile. If no record exists, the retrieved user number is set to zero. |
| R-002 | System Control | (selection screen) | MENUCTL -> SCRN1 | One-to-one, read-only | Confirmed | SST555 chains the single System Control record and displays its centred name and footer. |
| R-003 | Store | School Selection | TBLSTR -> WRKDLC (per-run member) | One-to-one per run, application-enforced (chain by store) | Confirmed | SST555 chains the store master on the entered school number; on a match the number is written to the per-run WRKDLC member under the store key. |
| R-004 | Store | Student Extract Record | TBLSTR <- WRKDEM (per-run member) | One-to-many, application-enforced | Unable to determine | The writers (not staged) are presumed to scope the extracted student records to the selected store(s); no chain in the staged source proves the linkage. |
| R-005 | Postal Sector | Postal List | MKTPSC -> WRKIMG (per-run member) | One-to-many, application-enforced (sequential copy) | Confirmed (usage) | For "all sectors", SST555 reads every postal table record and copies the sector description into the per-run list. |
| R-006 | Postal List | Student Extract Record | WRKIMG (per-run member) -> WRKDEM (per-run member) | Many-to-one (the list scopes the records) | Unable to determine | The writers (not staged) consume the per-run postal list; the field-level linkage is not provable from the staged source. |
| R-007 | Student Extract Record | Extract Output | WRKDEM (per-run member) -> SCGIRX (per-run member) | One-to-many / one-to-one | Unable to determine | Both files are written by the unstaged writers and handled together by the job; the exact relationship is not provable from the staged source. |
| R-008 | Extract Output | Download Message | SCGIRX <-> SGPOST1 | -- | Unable to determine | Both feed the e-mail (attachment and body), but no field-level relationship is provable from the staged source. |
| R-009 | Base / Course / Course Unit Selection | Student Extract Record | WRKBSE / WRKDPT / WRKTER (per-run members) -> WRKDEM (per-run member) | One-to-many (the selected dimension scopes the records) | Unable to determine | The pickers (SST558/SST640/SST559) fill the selection lists and the writers (SST557/SST560/SST561) consume them; none of the writers is staged. |
| R-010 | System User | (authentication) | *USRID -> SGM580 (call) | One-to-one, application-enforced | Confirmed | SST555CL authenticates the logged-on user (school code 'SCH', minimum level 1, program 'SST555') before anything else. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Per-run work members isolate concurrent runs | SST555CL creates seven per-run members (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX) during the interactive run; SST555JQ re-overrides WRKDEM/SCGIRX, creates SGPOST1, and removes its three members at the end. All overrides are cleared (DLTOVR FILE(*ALL)) on every path. On cancel, the WRKDEM/SCGIRX member removals are commented out in the controller (080812), so those two members are left in place until reused or purged. |
| WRKDLC/WRKDPT are repurposed layouts | WRKDLC is the "Delivery Charge Work File" and WRKDPT is the "Vendor/Dept/Sub Dept as Key" layout; this module reuses a single key field of each to carry the selected store / course scope. |
| Writers run in the interactive job | Unlike the sibling download modules, the record writers (SST557/SST560/SST561) are called from SST555 (the user's interactive job); the background job only performs the final step (SST562) and the e-mail. The interactive run therefore takes as long as the writers take. |
| No locking in the interactive part | SST555 chains TBLSTR read-only and writes only the per-run selection members (WRKDLC) and the per-run postal list (WRKIMG). |
| MENUPRF user number unused | The retrieved 5-digit user number is referenced only by the commented-out SGM527 store check (BR-003). |
| CSV uses a control-character field delimiter | The SCGIRX-to-stream-file copy uses FLDDLM(X'05') (ENQ) rather than a comma, with LF record delimiters and period decimal point. |
| File definitions missing from staging | MKTPSC, WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, and MENUPRF definitions are not staged; TBLSTR, WRKDLC, and WRKDPT definitions are staged in _SUBPROGRAMS (the latter two as repurposed layouts). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Dimension pickers and writers not staged | SST556, SST557, SST558, SST559, SST560, SST561 are absent. | The dimension selection mechanics, the record selection criteria, and the WRKDEM/SCGIRX row layout (hence the CSV column list) cannot be documented. |
| Final extract step not staged | SST562 (called by the job with the To Yr/Mth) is absent. | Its role in the final data preparation is Unable to determine from source code. |
| Email helpers not staged | DEV584, DEV568, SMLFTPC1 are absent; recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour is Unable to determine from source code. |
| Work file definitions not staged | WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, and MKTPSC have no staged definitions. | ERD attributes for these entities are limited to what usage in the staged programs proves. |
| Store authorization disabled in staged source | The SGM527 check is commented out (BR-003). | Migration must decide to restore the check or enforce school scoping elsewhere. |
| Non-standard CSV delimiter | ENQ (X'05') field delimiter rather than comma. | Migration to a standard CSV format is a compatibility decision. |
| No database-level integrity | As with the rest of this system, all relationships are application-enforced only. | Migration must re-implement any checks in the target. |
