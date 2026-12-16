# SST611 -- Student Movement Table Maintenance
## Complete Functional Specification

**Module:** Student Movement Table Maintenance
**Primary Program:** SST611CL / SST611
**CSV S No:** 11
**Version:** 1.0
**Date:** December 2026
**Status:** Draft

---

## Table of Contents

1. [Module Overview](#1-module-overview)
2. [Business Context](#2-business-context)
3. [System Architecture](#3-system-architecture)
4. [Source File Inventory](#4-source-file-inventory)
5. [Process Flow](#5-process-flow)
6. [Screen Layouts](#6-screen-layouts)
7. [Validation Rules](#7-validation-rules)
8. [Database Design](#8-database-design)
9. [External Dependencies](#9-external-dependencies)
10. [Business Rules Summary](#10-business-rules-summary)
11. [Error Messages](#11-error-messages)
12. [Modification History](#12-modification-history)
13. [Known Gaps and Limitations](#13-known-gaps-and-limitations)
14. [Appendix A - Dependency Availability](#appendix-a---dependency-availability)
15. [Appendix B - Source Member Summary](#appendix-b---source-member-summary)

---

## 1. Module Overview

**Menu Description:** Student Movement Table

**Purpose:** This module maintains the Student Movement Transaction Control Table (SSTMOV). Each record defines a movement transaction type (e.g., class transfer, withdrawal, upgrade) with configurable rules governing how many months backward and forward a movement may be dated, the gap allowed between consecutive movements, whether the student may move to another school, whether an exit reason code is required, what the target class behaviour is, and whether the record is displayed during student movement searches.

**Mode:** Full maintenance -- create, update, delete transaction type codes.

**Access Control:** Authenticated via SGM580 (School User Authentication). Minimum access level 1. School number and user level are passed to the main program.

---

## 2. Business Context

Student movement transactions drive the student class management lifecycle. Each movement type (Transfer, Withdrawal, Upgrade, etc.) has specific rules about how far back or forward it can be applied, whether a physical school transfer is involved, and whether a reason code must be supplied. This table is the central configuration point for all such rules; changes here cascade through every student movement entry screen.

The OPTIONS file (option code 8258) provides the per-EDU-user limit on how many months backward a movement may be backdated. This limit is enforced by SST611 at validation time.

---

## 3. System Architecture

```
SST611CL (Controller CLP)
  |-- SGM580 (School User Authentication)
  |-- SST611 (Main Maintenance RPG)
        |-- SST612 (Movement Transaction Code Search Popup)
        |-- DATE10 (System Date with Century)
        |-- DAT507 (Date Format Conversion)
        |-- DEV500 (Record Lock Handler)
        |-- TBLF03 (Table Field Popup -- Target Class)
        |-- TBLF04 (Table Field Validation -- Target Class)
        |-- CHG001 (Change Log Writer)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow diagram -- SCRN1 code entry through SCRN2 detail maintenance with all command key paths.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph grouped by type (CLP, RPG, DSPF, DB, Utilities).*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy from SST611CL through all called programs.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: Entity relationship diagram for SSTMOV, SSTMTM, OPTIONS, SCHUSR, and MENUCTL.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SST611CL | CLP | 29 | Controller -- auth via SGM580, calls SST611 with &INNBR |
| SST611 | RPG OPM | 465 | Main maintenance -- SCRN1 code entry, SCRN2 detail, CHG001 audit |
| SST611FM | DDS DSPF | 152 | SCRN1 (code entry) + SCRN2 (full detail edit) |
| SST612 | RPG OPM | ~120 | Movement transaction code search popup |
| SST612FM | DDS DSPF | ~90 | Display file for SST612 |
| SSTMOV | DDS PF | 27 | Student Movement Transaction Table (key: SMVTXN 2,0) |
| SSTMOVL1 | DDS LF | ~5 | Logical on SSTMOV keyed by SMVSNM (short name) |
| SSTMTM | DDS PF | 29 | Student Movement Transaction Master (referential check on delete) |
| OPTIONS | DDS PF | ~20 | System Options (option 8258 = max months backward for EDU user) |

---

## 5. Process Flow

### 5.1 Startup

1. SST611CL retrieves the current IBM i user profile via RTVUSRPRF.
2. SGM580 is called with user group 'SCH', minimum level 1, and program name 'SST611'. If authentication fails (&CANCOD <> 'OK'), the controller branches to END without calling SST611.
3. SST611 opens MENUCTL (read once, chained on key=1 for screen header), then opens OPTIONS (chained on key=8258 to retrieve the EDU-user backward month limit into MTHALW). If option 8258 is not found, MTHALW defaults to 0.
4. DATE10 is called to obtain the current date with century. System time is captured via the TIME opcode.

### 5.2 Screen 1 -- Movement Transaction Code Entry (DDS record format: SCRN1)

The screen title reads 'Movement Control Table Maintenance' (green-screen title: 'SST611-1').

- **Cmd 01 (Return):** Exits the program, sets LR.
- **Cmd 02 (Search Txn Code):** Calls SST612 with mode 'M'. If a code is returned, sets WMVTXN and branches to GETREC.
- **Roll Up / Roll Down:** Navigates SSTMOV sequentially. If EOF/BOF, wraps to the first/last record.
- **Field entry:** User types a movement transaction code (2-digit numeric). After Cmd 07 (Accept), the code is validated (must not be zero), then chained against SSTMOV to retrieve its description.

### 5.3 Screen 2 -- Movement Transaction Detail (DDS record format: SCRN2)

The screen title reads 'Movement Control Table Maintenance' (green-screen title: 'SST611-2').

Fields on SCRN2: Description (40A), Short Name (3A), No. of Month Backward (2,0), No. of Month Forward (2,0), Month Gap Between Transactions (2,0), Move to Other School flag (1A Y/N), Exit Reason Required flag (1A Y/N), Target Class flag (1A with popup via '?'), Display Record flag (1A Y/N). Audit fields (Last Updated By, Date, Time) are displayed for existing records only (when indicator *IN51 is OFF).

- **Cmd 01 (Return):** If new record (*IN51 ON), deletes the tentative SSTMOV record and returns to SCRN1.
- **Cmd 07 (Accept):** Runs all validations; if passed, updates the SSTMOV record with the entered values and writes a change log via CHG001 (backward months and forward months are individually logged).
- **Cmd 24 (Delete):** Available only for existing records (N51 DDS condition). Before deleting, scans SSTMTM sequentially for any record where the exit transaction code (SMTXTX) equals WMVTXN. If found, the delete is blocked with ERR,15.

### 5.4 New Record Creation Pattern

When GETREC is reached and the record does not exist in SSTMOV (indicator 99 ON after CHAIN), SST611 writes a tentative record with SMVTXN populated and audit fields set. The record is locked immediately via the CHAIN with the update qualifier (indicator 98 for DEV500 record lock). If the user cancels on SCRN2, the tentative record is deleted. This is the standard tentative-write pattern seen in other SGM/SST modules.

---

## 6. Screen Layouts

### SCRN1 -- Movement Transaction Code Entry

| Row | Col | Content |
|---|---|---|
| 1 | 3 | 'SST611-1' |
| 1 | 18 | CTLCTR (school name from MENUCTL) |
| 1 | 65 | 'Date:' + SCDATE |
| 2 | 18 | 'Movement Control Table Maintenance' |
| 10 | 7 | 'Movement Transaction:' + WMVTXN (input) + WMVDSC (output) |
| 22 | 3 | 'Cmd 01 = Return' |
| 23 | 3 | 'Cmd 02 = Search Txn Code' |
| 23 | 30 | 'Cmd 07 = Accept' |
| 22 | 62 | 'Roll keys to Page' |

### SCRN2 -- Movement Transaction Detail

| Row | Col | Content |
|---|---|---|
| 2 | 18 | 'Movement Control Table Maintenance' |
| 4 | 8 | 'Movement Txn Code.....:' + WMVTXN (output) |
| 6 | 8 | 'Description...........:' + WMVDSC (input) |
| 7 | 8 | 'Short Name............:' + WMVSNM (input) |
| 8 | 8 | 'No. of Month Backward :' + WMVBCK (input) |
| 9 | 8 | 'No. of Month Forward..:' + WMVFWD (input) |
| 10 | 8 | 'Mth Gap Between Txn...:' + WMVGAP (input) |
| 12 | 8 | 'Move to other school..:' + WMVXSH (input Y/N) |
| 13 | 8 | 'Exit Reason Required..:' + WMVRSF (input Y/N) |
| 14 | 8 | 'Target Class..........:' + WMVTGT (input) + WMVTGX (description) |
| 15 | 8 | 'Display rec on search.:' + WMVDSP (input Y/N) |
| 18 | 8 | 'Last Updated By.......:' + WMVUID + WMVUIT (N51 only) |
| 19 | 8 | 'Last Updated Date.....:' + VMVUDT + WMVUTI (N51 only) |
| 23 | 65 | 'Cmd 24 = Delete' (N51 only) |

---

## 7. Validation Rules

| # | Field | Rule | Error |
|---|---|---|---|
| V-001 | Movement Txn Code | Must not be zero | ERR,1: 'Movement txn code must be entered.' |
| V-002 | Description | Must not be blank | ERR,2: 'Description must be entered.' |
| V-003 | Short Name | Must not be blank | ERR,3: 'Short name must be entered.' |
| V-004 | Short Name | Must be unique across all SSTMOV records | ERR,4: 'Short name already exist in other record.' |
| V-005 | Move to Other School | Must not be blank | ERR,5: 'Move to other school flag must be entered.' |
| V-006 | Move to Other School | Must be 'Y' or 'N' | ERR,6: 'Move to other school flag must be ''Y'' or ''N''.' |
| V-007 | Exit Reason Required | Must not be blank | ERR,7: 'Class exist reason code flag must be entered.' |
| V-008 | Exit Reason Required | Must be 'Y' or 'N' | ERR,8: 'Class exist reason code flag must be ''Y'' or ''N''.' |
| V-009 | Target Class | Must not be blank | ERR,9: 'Target class flag must be entered.' |
| V-010 | Target Class | Must be a valid code in TBLFILE partition SMVTGT | ERR,10: 'Target class flag is not valid.' |
| V-011 | Display Record | Must not be blank | ERR,11: 'Display record flag must be entered.' |
| V-012 | Display Record | Must be 'Y' or 'N' | ERR,12: 'Display record flag must be ''Y'' or ''N''.' |
| V-013 | Delete | SSTMTM must not contain any record with exit txn = this code | ERR,15: 'Movement txn exist in student class rec.Not allow to delete.' |
| V-014 | Months Backward (Txn 11) | Cannot exceed 24 months | ERR,16: 'No. of months backward cannot be greater than 24 months.' |
| V-015 | Months Backward (non-11) | Cannot exceed MTHALW limit from OPTIONS 8258 | ERR,14: 'No. of months exceed limit.Pls get approval from account.' |

---

## 8. Database Design

### SSTMOV -- Student Movement Transaction Table
| Field | Type | Description |
|---|---|---|
| SMVTXN | 2,0 | Movement Transaction Code (primary key) |
| SMVDSC | 40A | Description |
| SMVSNM | 3A | Short Name (unique via SSTMOVL1) |
| SMVBCK | 2,0 | Months allowed for backward transaction |
| SMVFWD | 2,0 | Months allowed for forward transaction |
| SMVGAP | 2,0 | Month gap allowed between transactions |
| SMVXSH | 1A | Move to other school flag (Y/N) |
| SMVRSF | 1A | Exit reason code required flag (Y/N) |
| SMVTGT | 1A | Target class flag (validated against TBLFILE SMVTGT) |
| SMVDSP | 1A | Display record on search flag (Y/N) |
| SGLNUM | 6,0 | Provision field (unused) |
| SMVCDT/SMVCTI/SMVCID | Audit | Created date/time/user |
| SMVUDT/SMVUTI/SMVUID | Audit | Updated date/time/user |

### SSTMTM -- Student Movement Transaction Master (read-only reference)
Key fields: SSNUMB (8,0) + SSMCCL (8,0) + SSMCSD (8,0). Contains SMTXTX (exit transaction code) used for delete protection.

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SST612 | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| CHG001 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| OPTIONS | BIBASSRC (file) | Available |
| SCHUSR | BIBASSRC/SCSRC | Available |
| SSTMTM | BIBASSRC/SCSRC | Available |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Authentication required via SGM580 before any screen is shown |
| BR-002 | Movement transaction code 11 has a special maximum backward month limit of 24 |
| BR-003 | For all other codes, the OPTIONS file (8258) provides the per-user backward month limit |
| BR-004 | Short names must be unique across all movement codes |
| BR-005 | A movement code cannot be deleted if any student movement record (SSTMTM) references it as the exit transaction code |
| BR-006 | Target class flag must be a valid code from the TBLFILE reference table (partition SMVTGT) |
| BR-007 | New records follow the tentative-write pattern; partial entries are cleaned up on cancel |
| BR-008 | Changes to backward months and forward months are individually logged via CHG001 |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| ERR,1 | Movement txn code must be entered. |
| ERR,2 | Description must be entered. |
| ERR,3 | Short name must be entered. |
| ERR,4 | Short name already exist in other record. |
| ERR,5 | Move to other school flag must be entered. |
| ERR,6 | Move to other school flag must be 'Y' or 'N'. |
| ERR,7 | Class exist reason code flag must be entered. |
| ERR,8 | Class exist reason code flag must be 'Y' or 'N'. |
| ERR,9 | Target class flag must be entered. |
| ERR,10 | Target class flag is not valid. |
| ERR,11 | Display record flag must be entered. |
| ERR,12 | Display record flag must be 'Y' or 'N'. |
| ERR,13 | Determine who is using movement txn before pressing Cmd 05 |
| ERR,14 | No. of months exceed limit.Pls get approval from account. |
| ERR,15 | Movement txn exist in student class rec.Not allow to delete. |
| ERR,16 | No. of months backward cannot be greater than 24 months. |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 05/06/2001 | TAYLH (Janice Tay) | Initial creation |
| 06/05/2002 | TAYLH | Log record in CHGLOG for maintenance mode |
| 14/07/2004 | TAYLH | Add option 8258 to control EDU user backward month limit |
| 20/07/2004 | TAYLH | Skip transaction code 11 on the general months-backward check |
| 06/09/2004 | TAYLH | Limit backward months specifically for transaction code 11 |

---

## 13. Known Gaps and Limitations

- SST612 source lines were not fully read; full subfile logic assumed from SCRN1 comment pattern.
- The SGLNUM field in SSTMOV is documented as 'provision for future reference' but is never read or written by SST611.
- DEV500 is called for record locking but source is in CTLSRC; the warning message text is 'Determine who is using movement txn before pressing Cmd 05' (ERR,13).

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SST612 | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| CHG001 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## Appendix B -- Source Member Summary

All 9 source members were pre-staged locally in `01_SOURCE_FILE\SST611_Student_Movement_Table\`.
No live AS400 downloads were required for this module.
