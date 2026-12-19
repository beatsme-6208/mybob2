# Enrolment/Budget Download By Sch
## Entity Relationship Diagram (Business View)

> **Module:** Enrolment/Budget Download By Sch (SEN522CL / SEN522 / SEN523JQ / SEN523)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SEN522FM (DSPF), MENUCTL, MENUPRF, TBLSTR, WRKDBT, WORKFILE (not staged as PF), SGPOST1 (not staged)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

The interactive part of this module touches only control/preference files. The business data
flow lives in the background job: per-school enrolment counts are read from a per-run work file
member, school names are resolved from the store master, and CSV rows are written to a second
per-run work file member that is e-mailed.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used to chain User Preference |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a school user number is retrieved (not used further in staged source) |
| System Control | MENUCTL | control key 1 | Screen header and footer text for SCRN1 |
| School (Store) | TBLSTR | Store Number (STRNUM) | School name lookup for the CSV (chained by SEN523) |
| Enrolment Count Record | WRKDBT (per-run member) | Class Number + Student Number + Student Type (WCLNUM + WSNUMB + WSTYPE, per staged definition) | Per-school enrolment movement/measure values read by SEN523 to build the CSV |
| Enrolment CSV Output | WORKFILE (per-run member) | -- (512-byte fixed records, sequential) | CSV rows written by SEN523; copied to a stream file and e-mailed |
| Download Message | SGPOST1 (per-run member) | -- (not staged) | E-mail message body; copied to a stream file; populator not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves. WRKDBT's staged record
> definition is the "School Debtor Trx" layout; this module repurposes several of those fields
> for enrolment measures (see Key Design Notes).

### Figure 4 -- Enrolment/Budget Download By Sch ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenTitleFooter
    }
    SCHOOL {
        string StoreNumber PK
        string StoreName
    }
    ENROLMENT_COUNT_RECORD {
        string SchoolNumber
        string BudgetStudents
        string LastMonthStudents
        string NewEnrolment
        string Withdrawal
        string GraduationCompletion
        string TransferIn
        string TransferOut
        string ConversionIn
        string ConversionOut
        string LastYearStudents
    }
    ENROLMENT_CSV_OUTPUT {
        string CsvRow512 "fixed 512-byte records"
    }
    DOWNLOAD_MESSAGE {
        string Note "SGPOST1 definition not staged"
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
    SCHOOL ||--o{ ENROLMENT_COUNT_RECORD : "has zero or more count records in the per-run member"
    ENROLMENT_COUNT_RECORD }o--|| ENROLMENT_CSV_OUTPUT : "each qualifying record becomes one CSV row"
```

> **Rendering note:** No relationship between the Download Message (SGPOST1) and the other
> entities is provable from the staged source; it is shown as a standalone entity.

---

## 3. Entity Definitions

### 3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SEN522 reads the
profile name (SDS columns 254-263) to chain the User Preference record. No business attributes
are stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

### 3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SEN522 chains it by user profile name
at startup and retrieves a numeric value (5 digits) described in the source as the user number.
The staged source never uses this value after retrieval, so its business meaning in this module
is Unable to determine from source code. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| School User Number | Numeric 5,0 (from source usage) | Retrieved at startup; no further use visible in staged source |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained on key 1, and closed during startup of
both SEN522 (interactive) and SEN523 (batch writer). Source library: BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char 40 (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Title Footer | Char 78 (CTLSCR) | Bottom-of-screen footer on SCRN1 |

### 3.4 School (Store) (TBLSTR)

**Purpose:** The JDA store master ("MMS Store Table"). SEN523 chains it on the school number to
resolve the human-readable school name for the CSV. Source library: BIBASSRC/MMSRC. Read-only.
Only two fields are used by this module.

| Field | Type | Business meaning |
|---|---|---|
| Store Number | Packed 3,0 (STRNUM, UNIQUE key) | School code; chain key from WRKDBT.WTRNUM |
| Store Name | Char 30 (STRNAM) | School name shown in the CSV "School Name" column |

### 3.5 Enrolment Count Record (WRKDBT, per-run member)

**Purpose:** A shared multi-member work file (staged record format RWRKDBT, "School Debtor Trx
File") used in this module as a per-run scratch file: SEN523JQ creates a per-run member and
overrides WRKDBT to it (shared access), SEN523 scans it record by record, and the member is
removed (ZAPMBR) at the end. The staged definition's field business meanings are the "debtor trx"
ones; this module REPURPOSES several of those physical fields as enrolment measures (see mapping
below). Who populates the per-run member is Unable to determine from source code (presumed
SEN524, not staged).

| Field | Type | Business meaning in this module | Staged COLHDG (original meaning) |
|---|---|---|---|
| School Number | Packed 3,0 (WTRNUM) | School code, chained to the store master | Store Number |
| Class Number | Numeric 8,0 (WCLNUM) | (part of the staged file key; not used by SEN523) | Class Number |
| Teacher Number | Numeric 5,0 (WCJTCH) | (not used by SEN523) | Teacher Number |
| Student Number | Numeric 8,0 (WSNUMB) | (part of the staged file key; not used by SEN523) | Student Number |
| Student Start Date | Numeric 8,0 (WSMCSD) | (not used by SEN523) | Student Start Date |
| Student End Date | Numeric 8,0 (WSMCED) | (not used by SEN523) | Student End Date |
| Home Tel Number | Char 20 (WSTELH) | (not used by SEN523) | Home Tel Number |
| Office Tel Number | Char 20 (WSTELF) | (not used by SEN523) | Office Tel Number |
| Payment Item Code | Numeric 6,0 (WITEMN) | (not used by SEN523) | Payment Item Code |
| Course Base Number | Numeric 3,0 (WGBNUM) | (not used by SEN523) | Course Base Number |
| Item YYYYMM From | Numeric 6,0 (WFYYMM) | (not used by SEN523) | Item YYYYMM From |
| Item YYYYMM To | Numeric 6,0 (WTYYMM) | (not used by SEN523) | Item YYYYMM To |
| Budget No. Of Students | Packed 9,2 (WITAMT) | Budget headcount for the school | Item Amount (original meaning) |
| Last Mth No. Of Student | Packed 9,2 (WITGST) | Last month's active student count | Item GST Amount (original meaning) |
| New Enrolment | Packed 9,2 (WAINVA) | New enrolments / total intake | Term Advance Inv (original meaning) |
| Withdrawal | Packed 9,2 (W00AMT) | Withdrawals | 0-30 days (original meaning) |
| Graduation/Completion | Packed 9,2 (W31AMT) | Graduations/completions | 31-60 days (original meaning) |
| Transfer In | Packed 9,2 (W61AMT) | Transfers in | 61-90 days (original meaning) |
| Transfer Out | Packed 9,2 (W91AMT) | Transfers out | 91-120 days (original meaning) |
| Conversion In | Packed 9,2 (W121MT) | Conversions in | 121-150 days (original meaning) |
| Conversion Out | Packed 9,2 (W151MT) | Conversions out | 151-180 days (original meaning) |
| Last Yr Rpt YM Students | Packed 9,2 (W181MT) | Same-month-last-year active count | >181 days (original meaning) |
| Student Type | Char 1 (WSTYPE) | (part of the staged file key; not used by SEN523) | Student Type |

### 3.6 Enrolment CSV Output (WORKFILE, per-run member)

**Purpose:** The per-run output work file. SEN523 writes 512-byte fixed records to it: one title
row, one column-header row, one row per qualifying school, and one total row. SEN523JQ copies
the member to a stream file (PC-ASCII, LF-delimited) which is e-mailed as a CSV attachment.
Definition not staged as a separate PF; the layout is defined by the O-spec of SEN523.

| Field | Type | Business meaning |
|---|---|---|
| CSV Row | Char 512 (fixed) | Quoted, comma-separated columns: School Name, School, Last Mth No. Of Student, New Enrolment, Withdrawl, Graduation/Completion, Transfer In, Transfer Out, Conversion In, Conversion Out, Number Of Students, %, Last Yr Rpt YM Students, %, Budget No. Of Students, % |

### 3.7 Download Message (SGPOST1, per-run member)

**Purpose:** Per-run work file holding the e-mail message body. SEN523JQ creates and overrides a
per-run member, copies it to a stream file (CRLF-delimited), and passes that file to the e-mail
delivery helper. Definition not staged; the populator of the member is not in the staged source;
its field layout is Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (not available) | -- | Definition SGPOST1 not found in staged source |

---

## 4. Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SEN522 chains User Preference (MENUPRF) on the logged-on user profile name. If no record exists, the retrieved user number is set to zero (source lines 38-40). |
| R-002 | System Control | (selection screen / writer) | MENUCTL -> SCRN1 / SEN523 | One-to-one, read-only | Confirmed | SEN522 and SEN523 chain the single System Control record and display its centred name and footer. |
| R-003 | School | Enrolment Count Record | TBLSTR -> WRKDBT (per-run member) | One-to-many, application-enforced (chain by school number) | Confirmed (usage) | SEN523 chains TBLSTR on each WRKDBT record's school number (WTRNUM). A school may have zero, one, or many count records in the per-run member; a missing store record leaves the name blank. The WRKDBT staged key (WCLNUM + WSNUMB + WSTYPE) is not the school number -- the school relationship is by field value, not by key. |
| R-004 | Enrolment Count Record | Enrolment CSV Output | WRKDBT -> WORKFILE (per-run member) | Many-to-one (each qualifying record produces one CSV row) | Confirmed (usage) | SEN523 writes one ADDRC3 detail row per qualifying WRKDBT record, plus shared title/header/total rows. |
| R-005 | Enrolment CSV Output | Download Message | WORKFILE <-> SGPOST1 | -- | Unable to determine | Both feed the e-mail (attachment and body) but no field-level relationship is provable from the staged source. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Per-run work members isolate concurrent jobs | SEN523JQ obtains a unique member name (MBRGET) and adds/overrides WRKDBT, SGPOST1, and WORKFILE members for the duration of the job, then removes the overrides and the WRKDBT/SGPOST1 members. The WORKFILE member removal is commented out (301224 temporary stop), so WORKFILE members accumulate. |
| WRKDBT fields are repurposed | The staged WRKDBT definition is the "School Debtor Trx" layout. This module reads the same physical fields (WITAMT, WITGST, WAINVA, W00AMT, W31AMT, W61AMT, W91AMT, W121MT, W151MT, W181MT) as enrolment measures. Migration must not assume the staged COLHDG meanings apply here. |
| No locking in the interactive part | SEN522 performs no CHAIN/READ with update on any business file; the interactive program cannot conflict with other users. |
| School key is not the file key | WRKDBT's staged key is WCLNUM + WSNUMB + WSTYPE; SEN523 scans the member sequentially (SETLL *LOVAL then READ) and uses WTRNUM only for the name lookup. |
| MENUPRF chain result unused | The retrieved 5-digit user number is not referenced anywhere else in the staged SEN522 source. |
| File definitions missing from staging | MENUPRF, WORKFILE, and SGPOST1 definitions are not staged; TBLSTR and WRKDBT definitions are staged (MMSRC / _SUBPROGRAMS respectively). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| WRKDBT/SGPOST1 populators not staged | The per-run members are created empty by ADDMBR; who fills them (presumed SEN524) is not in the staged source. | The source data for every CSV value cannot be confirmed; migration planning requires the populator |
| WORKFILE / SGPOST1 definitions not staged | Only the SEN523 O-spec (512-byte rows) and the stream-file copy parameters prove the output shape. | ERD attributes for the output/message are limited to what usage proves |
| E-mail delivery helpers not staged | SMLFTPC1, DEV567, DEV584, DEV568 are absent; recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour is Unable to determine from source code |
| Month derivation unstaged | SEN524 derives the previous/lower report months shown on the CSV. | The relationship between the entered month and the printed month cannot be documented |
| No database-level integrity | As with the rest of this system, any relationships are application-enforced only. | Migration must re-implement any checks in the target |

---

*End of SEN522 ERD -- Business View v2.0*
*Source confirmed from local reads of: 01_SOURCE_FILE\SEN522_Enrolment_Budget_Download_By_Sch\SEN522.RPG, SEN522CL.CLP, SEN522FM.DSPF, SEN523.RPG, SEN523JQ.CLP; TBLSTR.pf and WRKDBT.pf from 01_SOURCE_FILE\_SUBPROGRAMS\*
