# Teacher Leave Entitlement Maintenance Day
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Leave Entitlement Maintenance Day (no CLP / STC858)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** STCMLH, STCMLD (via logical STCMLDL1), STCETL, STCMST, STCLVT, EDUUSR, MENUPRF, MENUCTL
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
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

The STC858 module maintains one **Entitlement Period Header** per teacher leave period
and generates two dependent structures for it: one **Monthly Entitlement Detail** row
per calendar month of the period, and one **Entitlement Balance Summary** row per
teacher/leave-type/start-month. Reference data comes from the teacher master, the leave
type master, the education user file and the menu user profile.

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Entitlement Period Header | STCMLH | Teacher Number + Leave Type + Start Date (as used by the program's chains) | Central entity: write, approve, scan for overlaps, void |
| Monthly Entitlement Detail | STCMLD (accessed via logical STCMLDL1) | Not staged; chained on Teacher + Leave Type + Start Date as used | Generated per calendar month on save; voided with the header |
| Entitlement Balance Summary | STCETL | Teacher Number + Leave Type + Start Yr/Mth (as used) | Created on save (entitlement = balance = day count); DELETED on void |
| Teacher Master | STCMST | Teacher Number (unique) | Validation (exists/active) and display name |
| Leave Type Master | STCLVT | Leave Type + Status | Validation (day unit, EDU-authorised group), description, pay attributes copied to details |
| Education User | EDUUSR | User Number (unique) | EDU flag for the running user (authorisation scope check) |
| Menu User Profile | MENUPRF | User Profile (unique) | Staff/user number for all audit stamps (0 when no profile) |
| System Control | MENUCTL | Positional (chain on 1) | Screen header text; read-only |

> **Scope note:** The leave applications that consume these entitlements are worked on
> by other modules (teacher leave application family) and are not accessed by STC858.
> The Entitlement Balance Summary is shared with the Teacher Leave Entitlement Enquiry
> module (STC770).

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names only. The
> physical file names appear in the Entity Overview table and the Entity Definitions
> headings, not in the diagram.

---

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ ENTITLEMENT_PERIOD_HEADER : "each teacher holds entitlement periods per leave type"
    LEAVE_TYPE_MASTER ||--o{ ENTITLEMENT_PERIOD_HEADER : "each period carries a leave type code"
    ENTITLEMENT_PERIOD_HEADER ||--o{ MONTHLY_ENTITLEMENT_DETAIL : "one detail row per calendar month of the period"
    LEAVE_TYPE_MASTER ||--o{ MONTHLY_ENTITLEMENT_DETAIL : "pay attributes copied from the leave type"
    ENTITLEMENT_PERIOD_HEADER ||--o| ENTITLEMENT_BALANCE_SUMMARY : "one balance row per teacher leave type and start month"
    EDUCATION_USER }o--o| ENTITLEMENT_PERIOD_HEADER : "EDU users may process day based entitlements"
    MENU_USER_PROFILE ||--o{ ENTITLEMENT_PERIOD_HEADER : "user number stamped on creation update approval and void"
    ENTITLEMENT_PERIOD_HEADER {
        numeric TeacherNumber FK
        string LeaveType FK
        numeric StartDate
        numeric EndDate
        string UnitOfMeasure
        numeric NoOfDaysEntitled
        string Status
        numeric CreatedBy
        numeric UpdatedBy
        numeric ApprovedBy
        numeric VoidedBy
    }
    MONTHLY_ENTITLEMENT_DETAIL {
        numeric StartDate
        numeric EndDate
        numeric YearMonth
        numeric NoOfDays
        string PayClassCommission
        string DeductTeacherPay
        string PaidReliever
        string Status
        numeric UpdatedBy
    }
    ENTITLEMENT_BALANCE_SUMMARY {
        numeric TeacherNumber FK
        string LeaveType FK
        numeric StartYrMth
        numeric EndYrMth
        string UnitOfMeasure
        numeric Entitlement
        numeric Balance
        numeric Utilised
        numeric Pending
        numeric CarriedForward
        numeric Adjustment
        numeric PreAllocated
        numeric CreatedBy
        numeric UpdatedBy
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
        numeric QuitDate
    }
    LEAVE_TYPE_MASTER {
        string LeaveType PK
        string Status PK
        string Description
        string UnitOfMeasure
        string AuthorisedUserGroup
        string PayClassCommission
        string DeductTeacherPay
        string PaidReliever
    }
    EDUCATION_USER {
        numeric UserNumber PK
        string UserName
    }
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
```

**Figure 4:** STC858 -- Entity Relationship Diagram (business-term entity names).

> **Rendering note:** System Control (MENUCTL) is a start-up/header lookup with no
> meaningful business relationship to the entities above; it is documented in the
> Entity Overview and Definitions but is not drawn.

---

## 3. Entity Definitions

Field tables below are based on the fields referenced by STC858 (RPG and DSPF) and the
staged physical file sources where available. STCMLH, STCMLD, STCETL and STCMLDL1 are
NOT staged; their fields are documented from program usage only.

---

### 3.1 Entitlement Period Header (STCMLH)

**Purpose:** One record per teacher day-based leave entitlement period, with status and
full audit. Central entity of this module.
Source: NOT staged (physical file source not found); fields documented from usage in
STC858.RPG (SMLTC#, SMLLVT, SMLSDT, SMLEDT, SMLUOM, SMLENT, SMLSTS, SMLCID/SMLCDT/
SMLCTI, SMLUID/SMLUDT/SMLUTI, SMLAID/SMLADT/SMLATI, SMLVID/SMLVDT/SMLVTI).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | SMLTC# | Numeric 5,0 | Access path 1 (chain/scan) | The teacher |
| Leave Type | SMLLVT | Character 2 | Access path 2 | CC and LA exempt from same-month and overlap-related checks |
| Start Date | SMLSDT | Numeric 8,0 | Access path 3 (exact chain); year/month derived /100 | Period start |
| End Date | SMLEDT | Numeric 8,0 | -- | Period end |
| Unit of Measure | SMLUOM | Character | -- | D (days) copied from the leave type |
| No. Of Days Entitled | SMLENT | Numeric | -- | Day count (auto-calculated on add) |
| Status | SMLSTS | Character 1 | -- | W = waiting, A = approved, V = void |
| Created Date/Time/By | SMLCDT/SMLCTI/SMLCID | 8,0 / 6,0 / 5,0 | -- | Creation audit |
| Updated Date/Time/By | SMLUDT/SMLUTI/SMLUID | 8,0 / 6,0 / 5,0 | -- | Update audit |
| Approved Date/Time/By | SMLADT/SMLATI/SMLAID | 8,0 / 6,0 / 5,0 | -- | Approval audit (set to the saving user on save) |
| Void Date/Time/By | SMLVDT/SMLVTI/SMLVID | 8,0 / 6,0 / 5,0 | -- | Void audit |

---

### 3.2 Monthly Entitlement Detail (STCMLD, via logical STCMLDL1)

**Purpose:** One row per calendar month an entitlement period spans. Generated on save;
voided (status V) when the period is voided.
Source: NOT staged (physical and logical sources not found; the F-spec applies a rename
keyword); fields documented from usage in the CRTMLD subroutine and the void loop of
STC858.RPG (SMDSDT, SMDEDT, SMDYMN, SMDDAY, SMDCPY, SMDDPY, SMDPAY, SMDSTS, SMDUID,
SMDUDT, SMDUTI).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Start Date | SMDSDT | Numeric 8,0 | Chained on Teacher + Leave Type + Start Date (as used) | First month: actual period start; later months: first of the month |
| End Date | SMDEDT | Numeric 8,0 | -- | Capped at the period end date |
| Year/Month | SMDYMN | Numeric 6,0 | -- | Derived from the detail end date |
| No. Of Days | SMDDAY | Numeric | -- | Full entitlement on the first month, zero thereafter |
| Pay-Class Commission | SMDCPY | Character 1 | -- | Copied from the leave type master |
| Deduct Teacher Pay | SMDDPY | Character 1 | -- | Copied from the leave type master |
| Paid Reliever | SMDPAY | Character 1 | -- | Copied from the leave type master |
| Status | SMDSTS | Character 1 | -- | A on creation, V when voided |
| Updated Date/Time/By | SMDUDT/SMDUTI/SMDUID | 8,0 / 6,0 / 5,0 | -- | Update and void audit |

---

### 3.3 Entitlement Balance Summary (STCETL)

**Purpose:** One balance row per teacher / leave type / entitlement start month, shared
with the Teacher Leave Entitlement Enquiry (STC770). Created on save with entitlement =
balance = the day count and all counters zero; DELETED when the period is voided.
Source: NOT staged; fields documented from usage in the WRTETL block of STC858.RPG
(see also the STC770 module documentation for the same file).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STENUM | Numeric 5,0 | Access path (chain with type + YM) | The teacher |
| Leave Type | STELTY | Character 2 | Access path | Exact-match key |
| Entitlement Start Yr/Mth | STESYM | Numeric 6,0 | Access path | From the period start date |
| Entitlement End Yr/Mth | STEEYM | Numeric 6,0 | -- | From the period end date |
| Unit of Measure | STEUOM | Character | -- | D |
| Entitlement | STEENT | Numeric | -- | Set to the day count at creation |
| Balance | STEBAL | Numeric | -- | Set to the day count at creation |
| Pending | STEPST | Numeric | -- | Zeroed at creation |
| Utilised | STEUTL | Numeric | -- | Zeroed at creation |
| Carried Forward | STECFD | Numeric | -- | Zeroed at creation |
| Adjustment | STEADJ | Numeric | -- | Zeroed at creation |
| Pre-allocated | STEADD | Numeric | -- | Zeroed at creation |
| Start From / To / Threshold | STESFR/STEETO/STETHR | Numeric | -- | Zeroed at creation |
| Created Date/Time/By | STECDT/STECTI/STECBY | 8,0 / 6,0 / 5,0 | -- | Creation audit |
| Updated Date/Time/By | STELUD/STELUT/STELUB | 8,0 / 6,0 / 5,0 | -- | Update audit |

---

### 3.4 Teacher Master (STCMST)

**Purpose:** The teacher register. Chained for existence/activity validation and name
resolution.
Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`
(record text "Teacher Master File", key STCNUM, UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK (UNIQUE) | Chain key |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 (SST508) |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 (SST508) |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 (SST508) |
| Quit Date | STQDAT | Numeric 8,0 | -- | Zero or after today = active |

---

### 3.5 Leave Type Master (STCLVT)

**Purpose:** Leave types with description, unit of measure, authorised user group and
payroll attributes. Read for validation and to copy pay attributes onto the monthly
details.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf` (record text
"Teacher Leave Type Master", key SLVLTY + SLVSTS).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type | SLVLTY | Character 2 | PK (1st) | The leave type code |
| Status | SLVSTS | Character 1 | PK (2nd) | "A" = active (required) |
| Description | SLVDSC | Character 35 | -- | Shown next to the code |
| Unit of Measure | SLVUOM | Character 1 | -- | D = Days (required here), H = Hours |
| Pay-Class Commission | SLVCPY | Character 1 | -- | Copied to monthly details |
| Deduct Teacher Pay | SLVDPY | Character 1 | -- | Copied to monthly details |
| Paid Reliever | SLVRPY | Character 1 | -- | Copied to monthly details |
| Authorised User Group | SLVAUG | Character 1 | -- | "E" required for this EDU module |

---

### 3.6 Education User (EDUUSR)

**Purpose:** Flags whether the running job user is an education user (sets the EDU flag
used by the day-based leave type authorisation check).
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\EDUUSR.pf` (record text
"Education Users", key EDUNUM, UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | EDUNUM | Numeric 5,0 | PK (UNIQUE) | Chained by the staff number from the menu user profile |
| User Name | EDUNAM | Character 30 | -- | Not displayed by this module |

---

### 3.7 Menu User Profile (MENUPRF)

**Purpose:** Resolves the running job user's staff/user number for all audit stamps
(zero when no profile exists).
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (key MENPRF,
UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK (UNIQUE) | Chained by the job user id |
| User Number | MENUSR | Numeric 5,0 | -- | The audit user number used on all writes |

---

### 3.8 System Control (MENUCTL)

**Purpose:** Provides the screen header text (centred system name and footer title).
Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file (CTLSRC).

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screens |
| Screen Title (Footer) | Footer title line shown at row 21 of the screens |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Entitlement Period Header | Teacher Master | STCMLH -> STCMST | Many-to-one | Confirmed from usage | Each period belongs to one teacher; the teacher number is chained for validation and name resolution. |
| R-002 | Entitlement Period Header | Leave Type Master | STCMLH -> STCLVT | Many-to-one | Confirmed from usage | Each period carries a leave type code; the type must be active, day-based and EDU-authorised. |
| R-003 | Entitlement Period Header | Monthly Entitlement Detail | STCMLH -> STCMLD | One-to-many | Confirmed from usage | Saving a period generates one detail row per calendar month it spans; voiding marks the details void. |
| R-004 | Leave Type Master | Monthly Entitlement Detail | STCLVT -> STCMLD | One-to-many, copied attributes | Confirmed from usage | The detail rows carry the leave type's pay attributes (commission, deduct pay, paid reliever). |
| R-005 | Entitlement Period Header | Entitlement Balance Summary | STCMLH -> STCETL | One-to-zero-or-one (as used) | Confirmed from usage | One balance row per teacher/leave type/start month, keyed independently of the header period; created on save, deleted on void. |
| R-006 | Menu User Profile | Entitlement Period Header | MENUPRF -> STCMLH | One-to-many, audit | Confirmed from usage | The profile's user number is stamped on creation, update, approval and void. |
| R-007 | Education User | (access scope) | EDUUSR -> (screen logic) | Scope check, no data link | Confirmed from usage | Presence of the job user's staff number in EDUUSR gates day-based EDU-authorised leave types; no record is written. |
| R-008 | System Control | (screen) | MENUCTL -> (screen) | Many-to-one, read-only | Confirmed from usage | The screens display the centred system name and footer title. No writes are performed. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Three-file write on save | One save touches three files: header write (status W), balance-row creation (if absent), monthly-detail generation, then a header update to status A with the approval stamp. |
| Balance row is period-independent | STCETL is keyed by teacher/leave type/start YEAR-MONTH, while the header is keyed by full start DATE; multiple header periods within one month would share/compete for one balance row (the same-month guard, BR-008, is what normally prevents this). |
| Void deletes the balance row | Voiding does not flag the balance row -- it DELETES it, discarding any utilisation recorded against that entitlement. |
| Names resolved at display time | The teacher display name is built at runtime by the shared name-concatenation utility; no denormalised name is stored. |
| Dates are plain numerics | 8-digit year-month-day values internally; converted to day-month-year for display by the shared date utility. |
| Status descriptions via code table | The loaded record's status code is described through the shared code-table lookup (table "SMLSTS"). |
| CC and LA exemptions | Leave types CC and LA bypass the same-month detail guard and the overlap-scan record skip -- per the 141220 amendment "Skip check 'CC' & 'LA'". |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCMLH / STCMLD / STCETL sources not staged | The physical file definitions were not found in the staged sources; key structures and full field catalogues are documented from program usage only. | Key layout and additional fields undocumented |
| STCMLDL1 logical not staged | The logical over the monthly detail file (with a rename keyword) was not found; its key ordering -- which decides exactly which detail rows the same-month guard and the void loop touch -- is Unable to determine from source code. | Same-month guard and void extent not fully provable |
| No database-level integrity | All links (teacher, leave type, users) are application-enforced only. | Direct database operations can bypass the links |
| Balance row deletion on void | Migration must decide whether to preserve deleted balance history (the live system has already lost it for voided periods). | Historical utilisation gaps |
| MENUCTL structure minimal | The staged MENUCTL definition carries no key field; access is positional (chain on 1). | Confirm structure during migration |
| Staged RPG incomplete | The staged STC858.RPG has no data-definition section and embedded change stamps; it is not the exact compile source. | Verify live program against repaired source |

---

## Diagram File Index

The following diagram file is referenced in Section 2. It is to be rendered separately and
saved in the `diagrams\` folder alongside this document.

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Entity relationship diagram (business-term entity names) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD in Business View v2 -- Mermaid entity names are UPPER_SNAKE business terms only; physical file names appear in metadata, Entity Overview, and Entity Definitions headings only |

---

*End of STC858 ERD -- Business View v2.0*
*Field usage confirmed from local reads of:*
*01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\STC858.RPG and STC858FM.DSPF*
*Staged physical files: _SUBPROGRAMS\STCLVT.pf, _SUBPROGRAMS\EDUUSR.pf, _SUBPROGRAMS\MENUPRF.pf, _SUBPROGRAMS\MENUCTL.pf, SST930_Print_Student_IU_Transaction\STCMST.pf*