# Merge Student Relief Pay To AdjPay
## Business Rules Wiki

**Module:** Merge Student Relief Pay To AdjPay
**Primary Program:** SST216
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

The final step in the Student Leave Application workflow. Merges school-head-authorised student relief payment records (status 'S') into an adjustment payroll batch. Created 12/01/2026. Amended 07/04/2026 to change the logic file lookup field. No CLP -- direct RPG call. No SGM580 authentication. User identity and school resolved from MENUPRF and SCHUALL1. The merge to the payroll batch is performed by SST217.

**Note:** Part of the Student Leave Application family (SST205-SST216), all created Dec 2025 -- Jan 2026 by Janice Tay / TAYLH. This program was amended 07/04/2026.

| Program | Type | Purpose |
|---|---|---|
| SST216 | RPG OPM | Main merge controller; selects payroll batch and calls SST217 to merge |
| SST217 | RPG OPM | Performs the actual merge of leave records into the payroll adjustment batch |
| STC543 | RPG OPM | Creates a new payroll adjustment batch header (Cmd09) |
| STC544 | RPG OPM | Searches existing payroll batches (Cmd03) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST216 (direct call, no CLP) |

No SGM580 authentication. User school and payroll data resolved internally.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Select Payroll Batch and Merge Relief Records | P0 |
| US-002 | Create a New Adjustment Batch | P1 |
| US-003 | Search for an Existing Batch | P2 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number from MENUPRF -> SCHUALL1 (keyed by user# + default school flag 'Y').

### BR-002: Processing Month from SGMTRD
Current payroll month (PYYMM) derived from SGMTRD using current YYYYMM key. If current day >= payroll processing day, PYYMM advances to next month. Year rollover: if month > 12, add 88 (OPM RPG year arithmetic). Error 11 if SGMTRD record not found.

### BR-003: Existing Batch Pre-Selected on Load
On startup, STCPRHL1 is scanned for a batch matching PYYMM, owned by this user (STPCID = INUSR#), status 'N' (New), and type '6' (Student Leave Relief). If found, PBTH# is pre-populated.

### BR-004: Processing Year/Month Displayed
Current PYYMM displayed. User can manually change.

### BR-005: Cmd03 Searches Existing Batches (STC544)
Cmd03 calls STC544 to search for an existing adjustment batch. If a batch is returned (ZBTH# != 0), it is set as PBTH#.

### BR-006: Cmd09 Creates New Adjustment Batch (STC543)
Cmd09 calls STC543 to create a new payroll adjustment batch of type '6' (Student Leave Relief). If STC543 returns CMDKEY='KG', the new batch number is captured. If not, error 13.

### BR-007: Payroll Batch Validations
Batch number must not be zero (error 03). Batch must exist in STCPRH (error 06). Batch status must be 'N' (New) (error 07). Batch month must match current PYYMM (error 09). Batch type must be '6' (Student Leave Relief) (error 10).

### BR-008: School Authority Check
SCHUAL keyed by user# + school number checked before merge.

### BR-009: Leave Records Must Exist (Status 'S')
SSTLVDL2 keyed by status 'S' + school + date. If no records found, error 12.

### BR-010: Merge via SST217
SST217 is called with PYYMM and PBTH#. SST217 merges all 'S' (SH Authorised) leave records for the school into the payroll adjustment batch and updates their status.

### BR-011: Amendment 07/04/2026
Changed logic file lookup field in KPRH key (CURYM replaced by PYYMM as the year/month key field for STCPRHL1 lookup).

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST216 called directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DAT508 and DAT507]
    C --> D[Get payroll date from SGMTRD, compute PYYMM]
    D --> E[Pre-select existing batch from STCPRHL1]
    E --> F[Display SCR01]
    F --> G{User action}
    G -- KA Exit --> H[End]
    G -- KC Search Batch STC544 --> F
    G -- KI Create New Batch STC543 --> I{STC543 returns KG}
    I -- No --> J[Error 13, return]
    I -- Yes --> K[Display SCR02 batch header screen]
    K --> L[Validate batch STCPRH]
    L --> M[Check SSTLVDL2 for S records SCHUAL check]
    M --> N[Call SST217 PYYMM PBTH#]
    N --> F
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule |
|---|---|
| Payroll Year/Month | Must be found in SGMTRD (error 11) |
| Batch Number | Must not be zero (error 03); must exist in STCPRH (error 06) |
| Batch Status | Must be 'N' (New) (error 07) |
| Batch Month | Must match current PYYMM (error 09) |
| Batch Type | Must be '6' (Student Leave Relief) (error 10) |
| Leave Records | At least one 'S' record must exist for school (error 12) |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | Direct call; user identity from MENUPRF |
| School authority | SCHUAL keyed by user# + school# |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Status + School + Date |
| Payroll Batch Header | STCPRH | Read | Batch number |
| Payroll Batch Header L1 | STCPRHL1 | Read | PYYMM + School (pre-select) |
| Teacher Payroll Date | SGMTRD | Read | YYYYMM |
| School-User Allocation | SCHUAL / SCHUALL1 | Read | User + School |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Error | Message |
|---|---|
| ERR 01 | Payroll Year/Mth must not be blank. |
| ERR 02 | Leave Application# is not exist, please check. |
| ERR 03 | Payroll Batch# must not be BLANK. |
| ERR 04 | Student General Payment record not exist, please check. |
| ERR 05 | Pls check who is accessing student before pressing Cmd 05. |
| ERR 06 | Payroll Batch# is not EXIST, please check. |
| ERR 07 | Batch# is not 'NEW Adjustment Batch', access not allowed. |
| ERR 08 | You have no authority to access the Payroll Batch. |
| ERR 09 | Payroll Batch selected is not for current Payroll period. |
| ERR 10 | Payroll Batch is NOT for Student leave relief payment. |
| ERR 11 | Payroll payment date for current month not found. |
| ERR 12 | Student leave record waiting for payment request not found. |
| ERR 13 | Payroll Batch# is creation is cancelled. |
| ERR 14 | Payroll Batch# created by you and zero amt exist. |

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST217 | Merge leave records to payroll batch | Available |
| STC543 | Create new adjustment batch | Available |
| STC544 | Search existing batches | Available |
| DAT508 | Date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| SST217 source not analysed | Exact merge logic and fields updated not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
