# Class Relief Special Approval
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Class Relief Special Approval (STC812 -- no CL controller)
> **Menu:** Music School Administration -- Teacher Payroll / Class Relief
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** OPTIONS, MENUCTL, MENUPRF, SGMTRD, STCRELL4, STCMST, STCAPL, STCCNT, STCREX
> **Document Standard:** Business View v2 -- entity names show both business term and table name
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

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| SystemOption_OPTIONS | OPTIONS | BIBASSRC/SCSRC | Provides OPTION 8310 (max days backward for eligibility window) |
| MenuControl_MENUCTL | MENUCTL | BIBASSRC/SCSRC | Session context -- school name for display |
| UserProfile_MENUPRF | MENUPRF | BIBASSRC/SCSRC | Maps OS user profile (QUSER) to internal user number |
| PayrollProcessingDate_SGMTRD | SGMTRD | BIBASSRC/SCSRC | Payroll period end date calculation |
| ClassReliefRecord_STCRELL4 | STCRELL4 (logical) | BIBASSRC/SCSRC | Source of class relief records for the approval list |
| TeacherMaster_STCMST | STCMST | BIBASSRC/SCSRC | Teacher name retrieval for both on-leave and relief teacher |
| LeaveApplication_STCAPL | STCAPL | BIBASSRC/SCSRC | Leave application -- provides approval level type (SAPLVT) |
| TeacherContract_STCCNT | STCCNT | BIBASSRC/SCSRC | Teacher contract -- determines if teacher is on fixed-pay contract |
| ClassReliefApproval_STCREX | STCREX | BIBASSRC/SCSRC | Approval record -- read and updated when approval is stamped |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    ClassReliefRecord_STCRELL4 {
        int ApplicationNumber PK
        int SequenceNumber PK
        int SchoolNumber
        string ReliefPayFlag
        int LeaveApplicationDate
        int ReliefDate
        int OnLeaveTeacherNumber FK
        int ReliefTeacherNumber FK
        decimal ReliefTeacherRate
    }

    TeacherMaster_STCMST {
        int TeacherNumber PK
        string FirstName
        string LastName
    }

    TeacherContract_STCCNT {
        int TeacherNumber PK
        int ContractStartDate PK
        int ContractEndDate
    }

    LeaveApplication_STCAPL {
        int ApplicationNumber PK
        string ApprovalLevelType
    }

    ClassReliefApproval_STCREX {
        int ApplicationNumber PK
        int SequenceNumber PK
        int ApprovalDate
        int ApprovalTime
        int ApproverUserNumber
    }

    ClassReliefRecord_STCRELL4 ||--o| ClassReliefApproval_STCREX : "approval stamped on"
    ClassReliefRecord_STCRELL4 }|--|| TeacherMaster_STCMST : "on-leave teacher"
    ClassReliefRecord_STCRELL4 }|--|| TeacherMaster_STCMST : "relief teacher"
    ClassReliefRecord_STCRELL4 ||--o| LeaveApplication_STCAPL : "leave application type"
    TeacherMaster_STCMST ||--o{ TeacherContract_STCCNT : "teacher has contracts"
```

---

## 3. Entity Definitions

### 3.1 SystemOption_OPTIONS

**Purpose:** Read-only lookup for system-wide configuration. OPTION 8310 provides the
maximum number of days backward from today for which a leave application date is eligible
for special approval.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Key | Key=8310 | Numeric | PK | Fixed lookup key |
| Option Value (days) | CTLQNV | Numeric | -- | Days backward; stored as a numeric value |

---

### 3.2 MenuControl_MENUCTL

**Purpose:** Read at startup (key=1) for school name display on SCRN1.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Session Key | Key=1 | Numeric | PK | Fixed |
| School Name | CTLCTR | Character | -- | Displayed in reverse image |

---

### 3.3 UserProfile_MENUPRF

**Purpose:** Maps the OS-level user profile name (QUSER from SDS) to the system's
internal user number (MENUSR). The internal user number is used for STCREX update and
SGM527 authority checks.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| OS User Profile | QUSER (from SDS) | Character(10) | PK | Key for CHAIN |
| Internal User Number | MENUSR | Numeric(5) | -- | Stored as INUSR# |

---

### 3.4 PayrollProcessingDate_SGMTRD

**Purpose:** Provides the day-of-month cutoff used to calculate the payroll period end
date (WLYMD8). If not found, falls back to day 31 of the current month.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | CURYM | Numeric(6) | PK | YYYYMM |
| Processing Day | SGMPRD | Numeric(2) | -- | Day of month |

---

### 3.5 ClassReliefRecord_STCRELL4

**Purpose:** A logical file over the class relief table, keyed on status 'C'. Provides
the source records for the approval subfile. Each record represents one class relief
episode requiring potential special approval.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SCAPP# | Numeric(8) | PK | Links to STCAPL and STCREX |
| Sequence Number | SCASEQ | Numeric(3) | PK | |
| School Number | SCCSTR | Numeric(3) | -- | Used for school filter |
| Course Unit | SCCCS# | Numeric(6) | -- | Displayed in subfile |
| Absence Type | SCRSC | Character(8) | -- | Displayed in subfile |
| Leave Application Date | SCLADT | Numeric(8) | -- | YMD; eligibility window filter |
| Relief Date | SCRDTE | Numeric(8) | -- | YMD; payroll period filter |
| Relief Pay Flag | SCRPAY | Character(1) | -- | 'N' = not payable, excluded |
| On-Leave Teacher Number | SCMTC# | Numeric(5) | FK | Links to STCMST |
| Relief Teacher Number | SCRTC# | Numeric(5) | FK | Links to STCMST, STCCNT |
| Relief Teacher Rate | SCRRER | Decimal(2) | -- | Compared to approved rate |
| Relief Day | SCRDAY | Character(1) | -- | Displayed in subfile |
| Record Status | SCRSTS | Character(1) | -- | Must be 'C' |

---

### 3.6 TeacherMaster_STCMST

**Purpose:** Provides teacher name fields for both the on-leave teacher (SCMTC#) and
the relief teacher (SCRTC#). Name is built by SST508 from STFNAM/STLNAM/STONAM.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key) | Numeric(5) | PK | Looked up twice per subfile row |
| First Name | STFNAM | Character(12) | -- | |
| Last Name | STLNAM | Character(16) | -- | |
| Other Name | STONAM | Character(16) | -- | |

---

### 3.7 LeaveApplication_STCAPL

**Purpose:** Provides the approval level type (SAPLVT) for the leave application, used
in the YAPLVT field displayed on the subfile.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SCAPP# | Numeric(8) | PK | Keyed via SCAPP# |
| Approval Level Type | SAPLVT | Character(2) | -- | Displayed in subfile (column YAPLVT) |

---

### 3.8 TeacherContract_STCCNT

**Purpose:** Used by CHKTCT and CHKMTC subroutines to determine whether a teacher
(relief or on-leave) is on a fixed-pay contract on a specific date. Contract records are
scanned by teacher number; the relief date (SCRDTE) or leave application date (SCLADT)
is checked against contract start/end dates.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | SCRTC# / SCMTC# | Numeric(5) | PK | Scanned via SETLL+READE |
| Contract Start Date | STNSDT | Numeric(8) | -- | YMD |
| Contract End Date | STNEDT | Numeric(8) | -- | YMD; 0 treated as 99999999 (open-ended) |

---

### 3.9 ClassReliefApproval_STCREX

**Purpose:** Stores the approval record for each class relief application. Updated (not
inserted) when an administrator approves a record. The composite key is application# +
sequence#.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | YCAPP# | Numeric(8) | PK | Composite key |
| Sequence Number | YCASQ# | Numeric(3) | PK | Composite key |
| Approval Date | SXPADT | Numeric(8) | -- | Stamped at approval |
| Approval Time | SXPATI | Numeric(6) | -- | Stamped at approval |
| Approver User Number | SXPAID | Numeric(5) | -- | INUSR# at approval time |

---

## 4. Relationship Descriptions

### 4.1 ClassReliefRecord_STCRELL4 --> ClassReliefApproval_STCREX

- **Cardinality:** One-to-zero-or-one (each relief record may have at most one approval record)
- **How enforced:** CHAIN STCREX using KREX (YCAPP# + YCASQ#); if found, approval data is read; UPDATE applied.
- **Status:** Confirmed.

### 4.2 ClassReliefRecord_STCRELL4 --> TeacherMaster_STCMST (two relationships)

- **Cardinality:** Many-to-one (many relief records may reference the same teacher)
- **On-leave teacher:** CHAIN STCMST with SCMTC#.
- **Relief teacher:** CHAIN STCMST with SCRTC#.
- **Status:** Confirmed.

### 4.3 ClassReliefRecord_STCRELL4 --> LeaveApplication_STCAPL

- **Cardinality:** Many-to-one (many relief sequences per leave application)
- **How enforced:** CHAIN STCAPL with SCAPP#.
- **Status:** Confirmed.

### 4.4 TeacherMaster_STCMST --> TeacherContract_STCCNT

- **Cardinality:** One-to-many (one teacher may have many contract periods)
- **How enforced:** SETLL+READE STCCNT by teacher number; contract date range checked.
- **Status:** Confirmed.

### 4.5 ClassReliefApproval_STCREX --> ClassReliefRecord_STCRELL4

- **Note:** STCREX is also read to get the existing approved rate (SXRRER) for comparison with the current relief rate (SCRRER). This is a data dependency, not just an approval status check.

---

## 5. Key Design Notes

1. STC812 uses a subfile (SCRN2 = SFL, SCRN1 = SFLCTL) with page size 12 and subfile size 13 (13th slot used as overflow indicator).
2. STCREX is both read and updated: read to get the prior approved rate (SXRRER), updated to stamp approval date/time/user. This dual-purpose use means STCREX must exist for the relief record before the module runs.
3. The rate comparison (SCRRER > SXRRER) is the primary eligibility check for special approval (BR-006). This compares the current relief rate on STCRELL4 against the previously approved rate on STCREX.
4. CHKTCT and CHKMTC are identical subroutines that check contract status for the relief teacher (SCRTC#) and the on-leave teacher (SCMTC#) respectively, using the relief date vs leave date for the contract period comparison.
5. The INFDS data structure captures SFLLOC (subfile page location) for scroll position preservation on reload.
6. No CL controller is present -- this module is called directly. MENUCTL is opened/closed manually in the RPG mainline.

---

## 6. Known Gaps and Migration Notes

| Gap | Impact | Recommendation |
|---|---|---|
| SGM527 not staged | Per-record school authority check unavailable | Stage and document SGM527 |
| TBL009 not staged | School lookup program unavailable | Stage and document TBL009 |
| STC732 not staged | Detail view program unavailable | Stage and document STC732 |
| SST508 not staged | Teacher name building unavailable | Stage and document SST508 |
| STCRELL4 DDL not staged | Logical file over unknown physical file; full field list from RPG usage | Obtain DDL and base PF from AS/400 |
| STCREX DDL not staged | Approval table structure derived from RPG only | Obtain DDL |
| No FK constraints | All entity relationships enforced by application code | Add constraints during modernisation |
| Concurrent update risk | STCREX opened as UF; no explicit locking strategy visible | Implement optimistic locking or serialisation |

---

*End of Entity Relationship Diagram*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC812_Class_Relief_Special_Approval\*
