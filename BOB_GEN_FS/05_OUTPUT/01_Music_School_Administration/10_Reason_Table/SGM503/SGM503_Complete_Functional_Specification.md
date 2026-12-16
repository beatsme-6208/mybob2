# SGM503 -- Reason Table Maintenance
## Complete Functional Specification

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module Number:** 10 (S No 10)
**Primary Program:** SGM503CL / SGM503
**System Area:** Music School Administration
**Output Folder:** `05_OUTPUT\01_Music_School_Administration\10_Reason_Table\SGM503\`

---

## Table of Contents

1. Executive Summary
2. Module Overview
3. Source File Inventory
4. Program Architecture
5. Process Flow
6. Screen Layouts
7. Data Files Used
8. Business Logic
9. Validation Rules
10. Error Handling
11. External Program Calls
12. Security and Authority
13. Modification History
14. Database Design
15. Performance Considerations
16. Known Gaps and Issues
17. Appendix A -- Dependency Availability Matrix
18. Appendix B -- Source Member Summary
19. Appendix C -- Program Call Matrix

---

## 1. Executive Summary

SGM503 maintains the Reason Table (SGMRSN), a shared reference table used by multiple business processes across the School Administration system. The table is partitioned by field name (SRSNAM, 6 characters) and reason code (SRSNUM, 3,0). Each entry has a description and an optional default or protected flag. The module enforces partition-specific numeric ranges, blocks manual entry to the SIDVRS partition, and automatically mirrors changes to SIDVRS for five source partitions. The module also supports a special access level check that grants read-only mode to users below the special level parameter.

---

## 2. Module Overview

| Attribute | Value |
|---|---|
| Module Name | Reason Table Maintenance |
| Primary CL Program | SGM503CL |
| Main RPG Program | SGM503 |
| Display File | SGM503FM |
| Source File | BIBASSRC/SCSRC |
| Created By | Tay Lai Hoon Janice (TAYLH) |
| Creation Date | 20/03/2001 |
| Last Modified | 26/08/2022 (TAYLH -- protect amendment) |
| Program Type | OPM RPG/400 (create/update/delete) |
| Screen Style | 24x80 DS3, two-screen flow (SCRN1 + SCRN2) |
| Authentication | SGM580 (School User, minimum level 1) |
| Total Source Lines | SGM503: ~350L, plus SGM504, SGM505 |

---

## 3. Source File Inventory

### 3.1 Primary Programs

| Member | Type | Lines | Source File | Description |
|---|---|---|---|---|
| SGM503CL | CLP | ~20 | BIBASSRC/SCSRC | Controller -- auth (SGM580) + CALL SGM503 |
| SGM503 | RPG OPM | ~350 | BIBASSRC/SCSRC | Reason Table Maintenance main program |
| SGM503FM | DSPF | ~150 | BIBASSRC/SCSRC | SCRN1 (field name + reason code) + SCRN2 (description + default flag) |
| SGM504 | RPG OPM | ~180 | BIBASSRC/SCSRC | Reason code search popup |
| SGM505 | RPG OPM | ~120 | BIBASSRC/SCSRC | Reason table batch print |

### 3.2 Database Files

| File | Type | Key | Description |
|---|---|---|---|
| SGMRSN | PF | SRSNAM (6A) + SRSNUM (3,0) UNIQUE | Reason Table -- primary maintenance file |
| SCHUAL | PF | Access level lookup | School user access level |
| SCHUALL1 | LF | Keyed by user number | Logical on SCHUAL for access level check |
| MENUCTL | PF | Key=1 | Screen header control |

### 3.3 Sub-Programs Called

| Program | Called From | Description |
|---|---|---|
| SGM580 | SGM503CL | School user authentication |
| SGM504 | SGM503 (Cmd03) | Reason code search popup |
| SBMPGM | SGM503 (Cmd05) | Batch job submission |
| SGM505 | Via SBMPGM | Batch print for SGMRSN |
| DATE10 | SGM503 | Get system date with century |
| DATGET | SGM503 | Get 6-digit system date |
| DEV500 | SGM503 | Record lock dialog |

---

## 4. Program Architecture

### 4.1 CL Controller (SGM503CL)

SGM503CL calls SGM580 with 'SCH', MINLVL=1, PRGNM='SGM503'. On successful auth, calls SGM503 with INNBR and SPELVL.

### 4.2 RPG Main Program (SGM503)

**Entry Parameters:** INUSR# (5,0 user number), SPELVL (1,0 special level)

**Initialisation:**
- Chain MENUCTL for school name.
- Call DATE10 and DATGET for system date.
- Read SCHUALL1 keyed by INUSR# to get SCHALN (access level). If SCHALN < SPELVL, set *IN42 ON (read-only mode).

**SCRN1 Main Loop:**
Accepts field name (WRSFNM) and reason code (WRSNUM).

| Command | Action |
|---|---|
| Cmd01 | End program |
| Cmd03 | SGM504 search popup |
| Cmd05 | SBMPGM (SGM505 batch print) |
| Cmd07 | Validate WRSFNM/WRSNUM, proceed to SCRN2 (GETREC) |
| Roll Up | Forward navigation through SGMRSN |
| Roll Down | Backward navigation through SGMRSN |

**SCRN2 Detail Loop:**
Accepts description (WRSDSC) and default flag (WRSDEF).

| Command | Condition | Action |
|---|---|---|
| Cmd01 | Always | Cancel; delete tentative if new, return SCRN1 |
| Cmd07 | N42 (not read-only) | Validate WRSDSC, check default uniqueness, save |
| Cmd07 | 42 (read-only) | Blocked |
| Cmd24 | N51, N42 | Delete reason code (with SIDVRS sync) |

---

## 5. Process Flow

![Process Flow Diagram](diagrams/fig1_process_flow.jpg)

```
SGM503CL --> SGM580 auth (SCH, MINLVL=1)
  +-- CANCOD != OK --> END
  +-- SGM503 (INUSR#, SPELVL)
        |
        +-> Init (MENUCTL, DATE10, DATGET, SCHUALL1 access check)
        +-> [SCRN1 Loop]
              |
              +-- Cmd01 --> END
              +-- Cmd03 --> SGM504 search
              +-- Cmd05 --> SBMPGM (SGM505)
              +-- Roll keys --> Navigate SGMRSN
              +-- Cmd07 --> Validate WRSFNM, WRSNUM
                    |
                    +-> GETREC (tentative if new, lock if existing)
                    +-> [SCRN2 Loop]
                          |
                          +-- Cmd01 --> Delete tentative if new, back SCRN1
                          +-- Cmd07 (N42) --> Validate WRSDSC, default check
                                +-> Save + SIDVRS sync
                          +-- Cmd24 (N51, N42) --> Delete + SIDVRS note
```

---

## 6. Screen Layouts

### 6.1 SCRN1 -- Reason Table Navigation (DDS record format: SCRN1)

| Field | Description |
|---|---|
| WRSFNM (6A) | Field name -- partition key |
| WRSNUM (3,0) | Reason code |
| ERROR (60A) | Error message |

**Command Keys:** Cmd01 Return, Cmd03 Search, Cmd05 Print, Cmd07 Accept, Roll Up/Down

### 6.2 SCRN2 -- Reason Table Detail (DDS record format: SCRN2)

| Field | Description |
|---|---|
| WRSDSC (40A) | Description (*IN22 error highlight) |
| WRSDEF (1A) | Default flag: Y=default, P=protected, blank=normal |
| WRSFNM / WRSNUM | Display only |
| ERROR (60A) | Error message |

**Command Keys:** Cmd01 Cancel, Cmd07 Accept (N42), Cmd24 Delete (N51 N42)

**Note:** Cmd24 label was commented out in the DDS in August 2022, but the RPG delete logic remains. The key is functionally active but no visible label is shown on SCRN2.

---

## 7. Data Files Used

### 7.1 SGMRSN -- Reason Table

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Field Name | SRSNAM | 6A | First key component -- partition name |
| Reason Code | SRSNUM | 3,0 | Second key component |
| Description | SRSDSC | 40A | Reason description |
| Default Flag | SRSDEF | 1A | Y=default, P=protected, blank=normal |

### 7.2 SCHUALL1 / SCHUAL

Logical on SCHUAL keyed by user number. Used at startup to retrieve SCHALN (access level). If SCHALN < SPELVL, user is placed in read-only mode (*IN42 ON).

---

## 8. Business Logic

### 8.1 Field Name Partitions and Ranges

| Field Name | Range | Notes |
|---|---|---|
| SMTRSN | 1-49 | Music teacher reason codes |
| SSAJRC | 50-99 | Student adjustment reason codes |
| SWFRSN | 100-199 | Waiver reason codes |
| SWARSN | 201-299 | Warning reason codes (200 excluded, March 2007) |
| SPGWRS | 401-599 | Programme warning (400 reserved, July 2008) |
| SIDVRS | Blocked | No manual add/modify; sync only |

### 8.2 SIDVRS Block

Manual entry with SRSNAM = 'SIDVRS' is rejected with: "Not allow to enter new reason code for SIDVRS". SIDVRS records are created/updated only via automatic sync when saving SSAJRC, SMTRSN, SWFRSN, SWARSN, or SPGWRS records.

### 8.3 SIDVRS Synchronisation

When a reason code is saved for SSAJRC, SMTRSN, SWFRSN, SWARSN, or SPGWRS, the same code and description are automatically mirrored to SIDVRS:
- If SIDVRS record exists: UPDATR.
- If SIDVRS record does not exist: WRITER.

This synchronisation was added 09/12/2002 and extended to SWARSN in 2007. Since June 2012, no new SIDVRS records may be created manually.

### 8.4 Tentative Write Pattern

When a new field name + reason code is accepted on SCRN1, a tentative SGMRSN record is written immediately (blank description, blank default flag, *IN51 ON). The user completes the description on SCRN2. Cmd01 cancel deletes the tentative record.

### 8.5 Read-Only Mode (*IN42)

If the user's SCHALN < SPELVL, *IN42 is set ON. The Cmd07 Accept key is blocked on SCRN2 and Cmd24 Delete is blocked. The user can browse and search but cannot modify or delete.

### 8.6 Default Flag Uniqueness

When WRSDEF = 'Y' is set, the program reads all SGMRSN records for the same field name to check for an existing Y flag. If found, the save is rejected: "A Default Value for this reason already exists." Only one default per field name is permitted. Protected (P) records are not checked.

### 8.7 Access Level Change August 2022

The 26/08/2022 amendment (TAYLH) set additional blocks on add/modify for all six partitions (SWARSN, SIDVRS, SPGWRS, SSAJRC, SMTRSN, SWFRSN). The specific implementation details require reading the full 2022 source block.

---

## 9. Validation Rules

| ID | Input | Rule | Error on Fail |
|---|---|---|---|
| V-001 | Field Name | Must not be blank | Error: field name required |
| V-002 | Field Name = SIDVRS | Blocked -- no manual add | "Not allow to enter new reason code for SIDVRS" |
| V-003 | Reason Code (SMTRSN) | Must be 1-49 | Range error |
| V-004 | Reason Code (SSAJRC) | Must be 50-99 | Range error |
| V-005 | Reason Code (SWFRSN) | Must be 100-199 | Range error |
| V-006 | Reason Code (SWARSN) | Must be 201-299 (200 excluded) | Range error |
| V-007 | Reason Code (SPGWRS) | Must be 401-599 (400 reserved) | Range error |
| V-008 | Description (SCRN2) | Must not be blank | "Description must be entered." |
| V-009 | Default Flag = Y | Only one Y allowed per field name | "A Default Value for this reason already exists." |
| V-010 | Record lock | SGMRSN locked by another job | DEV500 dialog |

---

## 10. Error Handling

| Error | Message Text (Verbatim) |
|---|---|
| Field required | (field name must be entered) |
| SIDVRS block | Not allow to enter new reason code for SIDVRS |
| Description blank | Description must be entered. |
| Default duplicate | A Default Value for this reason already exists. |
| Zero field (SPGWRS 400) | Records exist for this Table Field, cannot delete. |
| Record lock | (via DEV500) |

---

## 11. External Program Calls

| Program | Call Point | Key Parameters |
|---|---|---|
| SGM580 | SGM503CL startup | 'SCH', auth check |
| DATE10 | Startup | System date with century |
| DATGET | Startup | 6-digit system date |
| SGM504 | SCRN1 Cmd03 | Reason code search popup |
| SBMPGM | SCRN1 Cmd05 | SGM505 batch print |
| DEV500 | GETREC lock | Record lock dialog |

---

## 12. Security and Authority

Authentication via SGM580. Access level check via SCHUALL1 -- users below SPELVL get read-only mode (*IN42). Object authority: AUT(*EXCLUDE) recommended.

---

## 13. Modification History

| Date | Author | Change |
|---|---|---|
| 20/03/2001 | TAYLH | Initial creation |
| 09/12/2002 | TAYLH | SIDVRS sync for SSAJRC/SMTRSN/SWFRSN |
| 01/03/2007 | TAYLH | Add SWARSN support |
| 13/06/2007 | TAYLH | SWARSN range 200-299 changed to 201-299 |
| 01/07/2008 | TAYLH | Add SPGWRS range 401-599; 400 reserved |
| 19/06/2012 | TAYLH | Block manual SIDVRS additions |
| 13/02/2013 | TAYLH | SIDVRS code 600 for bounced cheque; not deletable |
| 26/08/2022 | TAYLH | Block add/modify for SWARSN/SIDVRS/SPGWRS/SSAJRC/SMTRSN/SWFRSN |

---

## 14. Database Design

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

SGMRSN is a single partitioned table (self-referencing via SRSNAM partition). The SIDVRS partition mirrors other partitions via application-level sync. SCHUALL1/SCHUAL provide the access level check. SGMRSN is consumed externally by all adjustment, waiver, warning, and invoice void processes.

---

## 15. Performance Considerations

The default flag uniqueness check reads all SGMRSN records for a given field name. For large partitions, this could be slow, but the expected partition sizes are small (< 200 records per partition). The SIDVRS sync is a single CHAIN + WRITER or UPDATR, negligible overhead.

---

## 16. Known Gaps and Issues

| # | Description | Severity |
|---|---|---|
| 1 | Cmd24 label commented out in DDS SCRN2 (August 2022) but RPG delete logic still active. Users can delete if they know the key combination. | Medium |
| 2 | SIDVRS delete sync (*IN70 set) does not automatically delete the corresponding SIDVRS record -- orphan risk on source-partition deletion. | Medium |
| 3 | SPGWRS code 400 is reserved but the DDS has no CHECK or constraint. Direct SQL insert of code 400 would succeed. | Low |

---

## 17. Appendix A -- Dependency Availability Matrix

| Program / File | Availability | Location |
|---|---|---|
| SGM580 | Available | BIBASSRC/SCSRC |
| DATE10 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DATGET | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SBMPGM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DEV500 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SGM504 | Available | BIBASSRC/SCSRC |
| SGM505 | Available | BIBASSRC/SCSRC |
| SGMRSN | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SCHUAL | Available | BIBASSRC/SCSRC |
| SCHUALL1 | Available | BIBASSRC/SCSRC |
| MENUCTL | Available (CTLSRC) | BIBASSRC/CTLSRC |

---

## 18. Appendix B -- Source Member Summary

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM503CL | CLP | ~20 | Controller: auth SGM580 SCH MINLVL=1 |
| SGM503 | RPG OPM | ~350 | Main: SCRN1+SCRN2, range checks, SIDVRS sync, default check |
| SGM503FM | DSPF | ~150 | SCRN1 (field name/code) + SCRN2 (description/flag) |
| SGM504 | RPG OPM | ~180 | Search subfile popup |
| SGM505 | RPG OPM | ~120 | Batch print |

---

## 19. Appendix C -- Program Call Matrix

| Caller | Called | Call Point | Purpose |
|---|---|---|---|
| SGM503CL | SGM580 | Startup | Authentication |
| SGM503CL | SGM503 | After auth | Main program |
| SGM503 | DATE10 | Startup | System date |
| SGM503 | DATGET | Startup | 6-digit date |
| SGM503 | SGM504 | SCRN1 Cmd03 | Search popup |
| SGM503 | SBMPGM | SCRN1 Cmd05 | Print submission |
| SGM503 | DEV500 | GETREC lock | Lock handling |
| SBMPGM | SGM505 | Print | Batch print |

---

*End of SGM503 Complete Functional Specification*
*Generated: December 2026*
