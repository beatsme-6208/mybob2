# Teacher Leave Application Enquiry
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Teacher Leave Application Enquiry (STC730; controller STC730CL staged)
> **Menu:** Music School Administration -- Teacher Leave Administration
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** STC730FM, MENUCTL, STCAPLL2, STCMST, STCETLL2, STCLVT
> **Document Standard:** Business View v2 -- entity names show both business term and table name
> **Version:** 2.0 | December 2026

> **Note on physical file definitions:** No PF source definitions were staged for
> STCAPLL2, STCMST, STCETLL2, or STCLVT. Field lists and types below are derived from
> the staged RPG usage (field lengths/decimals from the field references) and the
> staged display file labels. Note: the module does not open MENUPRF -- the school
> user number is passed in from the controller (SGM580 resolution).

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

Five database files (plus the display file) are accessed by the STC730 module. The
central entity is the **Leave Application** record, accessed through the keyed view
STCAPLL2. All access is read-only.

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| Leave Application (STCAPLL2) | STCAPLL2 | SCSRC | Central -- SETLL + relative READ for the list |
| Teacher Master (STCMST) | STCMST | SCSRC | Teacher name parts + quit date |
| Leave Entitlement (STCETLL2) | STCETLL2 | SCSRC | HL/MC balance hours (validity window sum) |
| Leave Type (STCLVT) | STCLVT | SCSRC | Leave type description |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. Each entity
> is named in the format `BusinessName_TABLE` so that both the business meaning and
> the physical file name are visible in the rendered diagram.

### Figure 1 -- Core Structure: Application and Teacher

```mermaid
erDiagram
    LeaveApplication_STCAPLL2 {
        num TeacherNumber FK
        num ApplicationNumber PK
        char LeaveType
        num StartDate
        num EndDate
        num StartTime
        num Hours
        char DayHourFlag
        char Reason
        char ApplicationStatus
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
        char FirstName
        char LastName
        char QuitDate
    }
    TeacherMaster_STCMST ||--o{ LeaveApplication_STCAPLL2 : "raises applications"
```

### Figure 2 -- Entitlement and Leave Type

```mermaid
erDiagram
    LeaveEntitlement_STCETLL2 {
        char EntitlementType
        num TeacherNumber FK
        num ValidFromYM
        num ValidToYM
        num BalanceHours
    }
    LeaveType_STCLVT {
        char LeaveTypeCode PK
        char LeaveDescription
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
    }
    TeacherMaster_STCMST ||--o{ LeaveEntitlement_STCETLL2 : "holds entitlement"
    LeaveApplication_STCAPLL2 }o--|| LeaveType_STCLVT : "leave type"
```

> **Rendering note:** The diagram is split into two blocks to stay within the size
> limit for separately renderable Mermaid blocks. Figure 2 re-declares TeacherMaster
> (TeacherNumber only) and LeaveApplication (for the type relationship) so each block
> renders independently.

---

## 3. Entity Definitions

Each table shows the business field name, the physical file field name, data type, key
designation, and a note. Types are derived from the staged RPG usage; PF definitions
were not staged where noted.

### 3.1 Leave Application (STCAPLL2)

**Purpose:** One record per teacher leave application. The central data store for this
module; accessed via keyed view 2; SETLL on the teacher number; read-only here.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | MTCHR# (key field, not read as a record field) | Numeric 5,0 (inferred) | Key part 1 (inferred) | SETLL key |
| Application Number | SAPPNO | Numeric 8,0 | -- | Shown on list; passed to STC731 |
| Leave Type | SAPLVT | Character 2 | -- | Displayed; filters the list (records of other types are skipped) |
| Application Start Date | SAPSDT | Numeric 8,0 | Key (inferred) | From-date filter (one-sided); displayed DMY |
| Application End Date | SAPEDT | Numeric 8,0 | -- | Displayed DMY |
| Start Time | SAPSTM | Numeric 4,0 | -- | HHMM; displayed with ' : ' |
| Hours | SAPTHR | Numeric 4,2 (070122; was 3,0) | -- | Displayed on list |
| Day/Hour Flag | SAPLDH | Character 1 | -- | Mapped to the list label: H shows Hour, D shows Day, other values show blank |
| Reason | SAPRMK | Character 22 | -- | Displayed on list |
| Application Status | SAPSTS | Character 1 | -- | Filter (applied during read) |
| (subfile keys) | SCCCS# (6,0), SCLSDT (8,0), APPSQ# (3,0) | hidden | -- | Hidden subfile fields on SCRN2 |

**Key design facts:**
- SETLL is performed with the single key element MTCHR# (teacher number)
- The exact key definition of STCAPLL2 is Unable to determine from source code (PF
  source not staged)
- The read has no To-date stop; it runs to the end of the teacher's records

### 3.2 Teacher Master (STCMST)

**Purpose:** Teacher reference data. Chained for the selected teacher; provides the
name parts assembled by SST508 and the quit date. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key) | Numeric 5,0 | PK | Chained on MTCHR# |
| First Name | STFNAM | Character 12 | -- | SST508 input |
| Last Name | STLNAM | Character 16 | -- | SST508 input |
| Other Names | STONAM | Character 16 | -- | SST508 input |
| Quit Date | STQDAT | Numeric 8,0 | -- | YYYYMMDD; displayed DMY (blank when absent) |

### 3.3 Leave Entitlement (STCETLL2)

**Purpose:** Teacher leave entitlement balances (keyed view 2). Read (SETLL + relative
READ) to sum the HL and MC balances valid at the current year-month. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Entitlement Type | (key field via LTYPE) | Character 2 | Key part 1 (inferred) | 'HL' and 'MC' iterated |
| Teacher Number | MTCHR# (key field via RTRTCH) | Numeric 5,0 | Key part 2 (inferred) | From the RTRTCH KLIST (LTYPE, MTCHR#) |
| Valid From (year-month) | STESYM | Numeric 6,0 | -- | YYYYMM window start |
| Valid To (year-month) | STEEYM | Numeric 6,0 | -- | YYYYMM window end |
| Balance Hours | STEBAL | Numeric 5,2 | -- | Added into BALHL / BALMC |

### 3.4 Leave Type (STCLVT)

**Purpose:** Leave type register with descriptions. Chained when a leave type is
entered to display its description.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type Code | (key) | Character 2 | PK | Chain key (inferred) |
| Leave Description | SLVDSC | Character 35 | -- | Displayed on SCRN1 row 6 |

### 3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Chained on 1 at start-up. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header of SCRN1 |
| Screen Title | CTLSCR | Character 78 | Footer of SCRN3 |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints visible from staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Teacher Master | STCAPLL2 -> STCMST | Many-to-one | Confirmed | The application is scoped to a teacher; STC730 SETLLs the application file on the teacher and chains the teacher master for name + quit date. |
| R-002 | Leave Entitlement | Teacher Master | STCETLL2 -> STCMST | Many-to-one | Confirmed | Entitlement records are keyed (type, teacher); STC730 uses the RTRTCH KLIST (LTYPE, MTCHR#) to position and sum the balances. |
| R-003 | Leave Application | Leave Type | STCAPLL2 -> STCLVT | Many-to-one | Confirmed | SAPLVT references the leave type code; STC730 chains STCLVT to display SLVDSC (the same field also filters the list). |
| R-004 | Leave Application | System Control | STCAPLL2 -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1/SCRN3 display CTLCTR and CTLSCR from MENUCTL. Read at program start; no writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Keyed-view access pattern | STC730 uses STCAPLL2 (keyed view 2 of the leave application file) with SETLL on the teacher number followed by relative reads; the base file is not opened directly in this program. |
| Key structure inferred | PF sources for STCAPLL2/STCETLL2 not staged; the SETLL key (MTCHR#) and the RTRTCH KLIST (LTYPE, MTCHR#) are the only evidence of key composition. |
| Read-only module | No write, update, or delete operations exist in STC730; all relationships are consumed for display only. |
| Dates as plain numeric | Application and quit dates are YYYYMMDD (8-digit) numerics; entitlement windows are YYYYMM (6-digit) numerics; display conversion via DAT507. |
| Balance window logic | Balances are summed only for entitlement records whose [STESYM, STEEYM] window includes the current year-month (CURYM), computed from the system date. |
| School user from controller | The module receives the school user number as a parameter (INNUMB) resolved by SGM580 in the CLP; no MENUPRF chain is performed here. |
| Detail delegation | The module holds no detail screen; 'I' selections delegate to STC731 with the school user number and application number. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| No staged PF definitions | STCAPLL2, STCMST, STCETLL2, STCLVT have no staged source; field names/types are derived from RPG and DSPF usage only. Exact key definitions and additional fields are Unknown. | Migration planning needs the real file definitions |
| Detail program not staged | STC731 was not staged; the detail screens and their rules are undocumented in this set. | Functional gap in the documentation set |
| Invalid selection marks persist | An invalid selection character stays on the row until corrected; only the I mark is cleared (after the detail call). | Minor usability gap |
| No FK constraints at database level | All referential integrity is application-enforced and, in this module, only consumed read-only. | Integration risk in full system context |

---

*End of STC730 ERD -- Business View v2.0*
*Physical field names and types derived from local reads of:*
*01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\STC730.RPG*
*01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\STC730FM.DSPF*
*PF definitions not staged -- marked (inferred) where derived from usage*
