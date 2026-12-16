# SGM607 -- School Operation Hours Maintenance
## Complete Functional Specification

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module Number:** 08b (S No 7)
**Primary Program:** SGM607CL / SGM607
**System Area:** Music School Administration
**Output Folder:** `05_OUTPUT\01_Music_School_Administration\08_School_Operation_Hours\SGM607\`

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

SGM607 maintains the School Operation Hour Master (SGMOPN), which records the effective opening and closing hour codes for a school for a given start date range. Each record links a school number to an Opening Hour Code (from SGMOPH) and a Closing Hour Code (from SGMCLH), effective from a given start date with an optional end date. The program uses a two-screen flow: SCRN1 captures the school number and start date; SCRN2 captures the opening/closing hour codes and optional end date. A tentative write pattern is used -- the SGMOPN record is written at GETREC before SCRN2 is shown and deleted if the user cancels.

---

## 2. Module Overview

| Attribute | Value |
|---|---|
| Module Name | School Operation Hours Maintenance |
| Primary CL Program | SGM607CL |
| Main RPG Program | SGM607 |
| Display File | SGM607FM |
| Source File | BIBASSRC/SCSRC |
| Created By | Janice Tay (Tay Lai Hoon) |
| Creation Date | 28/05/2003 |
| Program Type | OPM RPG/400 (create/update/delete) |
| Screen Style | 24x80 DS3, two-screen flow (SCRN1 + SCRN2) |
| Authentication | None -- access via IBM i job/menu security only |
| Total Source Lines | CLP: 11L, RPG: 431L, DSPF: 140L |

---

## 3. Source File Inventory

### 3.1 Primary Programs

| Member | Type | Lines | Source File | Description |
|---|---|---|---|---|
| SGM607CL | CLP | 11 | BIBASSRC/SCSRC | Controller -- declares &STR=0 &STRD=0, calls SGM607 (no SGM580 auth) |
| SGM607 | RPG OPM | 431 | BIBASSRC/SCSRC | School Operation Hours Maintenance |
| SGM607FM | DSPF | 140 | BIBASSRC/SCSRC | SCRN1 (school + start date) + SCRN2 (op codes + end date) |

### 3.2 Database Files

| File | Type | Key | Description |
|---|---|---|---|
| SGMOPN | PF | STRNUM (3,0) + STREDT (8,0) | School Operation Hour Master (primary maintenance file) |
| SGMOPH | PF | SOPCOD (3A) | Opening Hours Header (reference validation) |
| SGMCLH | PF | SCLCOD (3A) | Closing Hours Header (reference validation) |
| TBLSTR | PF | Key=school number | School code reference table |
| MENUCTL | PF | Key=1 | Screen header control |

### 3.3 Sub-Programs Called

| Program | Called From | Description |
|---|---|---|
| DATE10 | SGM607 startup | Get system date with century |
| DAT507 | SGM607 date conversion | Convert DMY to/from YMD |
| DAT506 | SGM607 date validation | Validate year range for entered dates |
| SGM525 | SGM607 date validation | Validate DDMMYYYY format |
| SGM612 | SGM607 SCRN1 search | School number search subfile |
| SGM547 | SGM607 SCRN2 Cmd02 | Opening hour code search popup |
| SGM549 | SGM607 SCRN2 Cmd03 | Closing hour code search popup |
| DEV500 | SGM607 GETREC | Record lock dialog |
| SGM613CL | SGM607 Cmd05 | Print controller (via SBMPGM) |

---

## 4. Program Architecture

### 4.1 CL Controller (SGM607CL)

SGM607CL declares &STR (3,0) = 0 and &STRD (8,0) = 0, then calls SGM607 directly. No SGM580 authentication is called. Access security relies entirely on IBM i job and menu-level authority.

### 4.2 RPG Main Program (SGM607)

**Entry Parameters:**
- INSTRM (3,0) -- school number (passed as 0)
- INSTREDT (8,0) -- start date in YMD format (passed as 0)

**Initialisation:**
- Chain MENUCTL for school name.
- Call DATE10 for system date, TIME opcode for current time.
- Position SGMOPN with SETLL for initial navigation.

**SCRN1 Main Loop:**
Accepts school number (WTRNUM) and start date (VTREDT, DDMMYYYY format).

| Command | Action |
|---|---|
| Cmd01 | End program (LR + RETRN) |
| Cmd02 | SGM612 school search popup |
| Cmd05 | Submit SGM613CL batch print via SBMPGM |
| Cmd07 | Validate WTRNUM and VTREDT, then GETREC |
| Roll Up (88) | Forward navigation through SGMOPN |
| Roll Down (89) | Backward navigation through SGMOPN |

**SCRN2 Detail Loop:**
Accepts opening hour code (WOPCOD), closing hour code (WCLCOD), and optional end date (VTRNDT).

| Command | Action |
|---|---|
| Cmd01 | Cancel -- delete tentative if new, return SCRN1 |
| Cmd07 | Validate WOPCOD, WCLCOD, VTRNDT; save SGMOPN |
| Cmd24 | Delete SGMOPN record (N51 -- existing records only) |

---

## 5. Process Flow

![Process Flow Diagram](diagrams/fig1_process_flow.jpg)

```
SGM607CL --> SGM607 (no auth)
  |
  +-> Init (MENUCTL, DATE10)
  |
  +-> [SCRN1 Loop]
        |
        +-- Cmd01 --> LR + RETRN
        +-- Cmd02 --> SGM612 search
        +-- Cmd05 --> SBMPGM (SGM613CL)
        +-- Roll keys --> Navigate SGMOPN
        +-- Cmd07 --> Validate school + date
              |
              +-> GETREC (tentative write if new)
              +-> SCRN2
                    |
                    +-- Cmd01 --> Delete tentative if new, back SCRN1
                    +-- Cmd07 --> Validate codes + end date, UPDATR
                    +-- Cmd24 (N51) --> DELET SGMOPN, back SCRN1
```

---

## 6. Screen Layouts

### 6.1 SCRN1 -- School Operation Hours (green-screen title: 'School Operation Maintenance', DDS record format: SCRN1)

| Field | Type | Usage | Description |
|---|---|---|---|
| WTRNUM | 3Y,0 | Input | School number (*IN21 highlight on error) |
| VTREDT | 8Y,0 | Input | Start date DDMMYYYY (*IN22 highlight on error) |
| ERROR | 60A | Output | Error message (red) |

**Command Keys:** Cmd01 Return, Cmd02 School Search, Cmd05 Print, Cmd07 Accept, Roll Up/Down

### 6.2 SCRN2 -- School Operation Hours Detail (green-screen title: 'School Operation Maintenance', DDS record format: SCRN2)

| Field | Type | Usage | Description |
|---|---|---|---|
| WTRNUM | 3Y,0 | Output | School number (display only) |
| VTREDT | 8Y,0 | Output | Start date (display only) |
| WOPCOD | 3A | Input | Opening hour code (*IN23 highlight) |
| WCLCOD | 3A | Input | Closing hour code (*IN24 highlight) |
| VTRNDT | 8Y,0 | Input | End date DDMMYYYY (optional, *IN25 highlight) |
| ERROR | 60A | Output | Error message (red) |

**Command Keys:** Cmd01 Cancel, Cmd02 Opening Hours Search, Cmd03 Closing Hours Search, Cmd07 Accept, Cmd24 Delete (N51)

---

## 7. Data Files Used

### 7.1 SGMOPN -- School Operation Hour Master

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| School Number | STRNUM | 3,0 | First key component |
| Effective Start Date | STREDT | 8,0 | Second key component (YMD) |
| Opening Hour Code | SOPCOD | 3A | References SGMOPH |
| Closing Hour Code | SCLCOD | 3A | References SGMCLH |
| End Date | STRNDT | 8,0 | Optional end date (0 = no end date) |
| Created Date | SOPCDT | 8,0 | Audit: creation date (YMD) |
| Created Time | SOPCTI | 6,0 | Audit: creation time |
| Created By | SOPCID | 5,0 | Audit: created by user number |
| Updated Date | SOPUDT | 8,0 | Audit: last update date |
| Updated Time | SOPUTI | 6,0 | Audit: last update time |
| Updated By | SOPUID | 5,0 | Audit: last updated by user number |

### 7.2 SGMOPH / SGMCLH

SGMOPH (key: SOPCOD 3A) and SGMCLH (key: SCLCOD 3A) are read-only reference files. The program chains each to validate the codes entered on SCRN2.

### 7.3 TBLSTR

School code reference table. Chained at SCRN1 Cmd07 to verify WTRNUM is a valid school code.

---

## 8. Business Logic

### 8.1 Two-Screen Flow with Tentative Write

SCRN1 captures school number and start date. On Cmd07, the program validates both and then executes GETREC:
- If the WTRNUM+WTREDT combination does not exist in SGMOPN: a tentative record is written immediately with blank opening/closing codes and zero end date. *IN51 is set ON (new record flag).
- If the record already exists: it is locked and existing values are loaded for editing.
- SCRN2 is then displayed.

### 8.2 Date Handling

All dates entered on screen are in DDMMYYYY format (via VTREDT and VTRNDT). The program:
1. Validates format via SGM525 (checks calendar validity).
2. Validates year range via DAT506.
3. Converts DMY to YMD via DAT507 for storage in SGMOPN.
Stored dates (STREDT, STRNDT) are always in YMD (YYYYMMDD) format.

### 8.3 Roll Navigation

Roll Up (IN88) reads forward through SGMOPN. If EOF, it wraps to the first record. Roll Down (IN89) reads backward. If BOF, it wraps to the last record.

### 8.4 No Application Authentication

SGM607CL does not call SGM580. There is no programme-level check of which school the user is authorised to maintain. All school operation hour records are accessible to any IBM i user who can access the menu option.

---

## 9. Validation Rules

| ID | Input | Rule | Error on Fail |
|---|---|---|---|
| V-001 | School Number | Must be non-zero | ERR,1 "School code must be entered." |
| V-002 | School Number | Must exist in TBLSTR | ERR,2 "School code is not valid." |
| V-003 | Start Date | Must be non-zero | ERR,3 "Start date must be entered." |
| V-004 | Start Date | Must be valid DDMMYYYY (SGM525) | ERR,4 "Start date is invalid." |
| V-005 | Start Date | Year must be in valid range (DAT506) | DAT506 error message |
| V-006 | Opening Hour Code | Must not be blank AND must exist in SGMOPH | ERR,5 "Opening hour code is not valid." |
| V-007 | Closing Hour Code | Must not be blank AND must exist in SGMCLH | ERR,6 "Closing hour code is not valid." |
| V-008 | End Date (if provided) | Must be valid DDMMYYYY (SGM525) | ERR,7 "End date is invalid." |
| V-009 | End Date (if provided) | Year must be in valid range (DAT506) | DAT506 error message |
| V-010 | End Date (if provided) | Must be >= Start Date | ERR,8 "End date must be >= start date." |

---

## 10. Error Handling

| Index | Message Text (Verbatim) |
|---|---|
| ERR,1 | School code must be entered. |
| ERR,2 | School code is not valid. |
| ERR,3 | Start date must be entered. |
| ERR,4 | Start date is invalid. |
| ERR,5 | Opening hour code is not valid. |
| ERR,6 | Closing hour code is not valid. |
| ERR,7 | End date is invalid. |
| ERR,8 | End date must be >= start date. |
| ERR,09 | Determine who is using subject no. before pressing Cmd 05 |

**Record Lock (DEV500):** When SGMOPN returns a lock at GETREC or RETRY, DEV500 is called. User may press '1' to cancel or any other key to retry indefinitely.

**Opening Hour Code Quirk (lines 339-346):** The validation for WOPCOD applies both the blank check and the CHAIN check without an ELSE, meaning both errors can fire independently on the same cycle. This is a known source code pattern.

---

## 11. External Program Calls

| Program | Call Point | Key Parameters |
|---|---|---|
| DATE10 | Startup | SCDATE (OUT) |
| DAT507 | Date conversion | DMY/YMD conversion |
| DAT506 | Date validation | Year range check |
| SGM525 | Date validation | DDMMYYYY format check |
| SGM612 | SCRN1 Cmd02 | School number search |
| SGM547 | SCRN2 Cmd02 | Opening hour code search |
| SGM549 | SCRN2 Cmd03 | Closing hour code search |
| DEV500 | GETREC lock | Record lock dialog |
| SGM613CL | SCRN1 Cmd05 (via SBMPGM) | Print job |

---

## 12. Security and Authority

No application-level authentication. Access is controlled entirely by IBM i object authority and menu security. Any user with authority to run SGM607CL can maintain operation hours for any school. This is an identified security gap -- see Section 16.

---

## 13. Modification History

| Date | Author | Change |
|---|---|---|
| 28/05/2003 | TAYLH | Initial creation |

---

## 14. Database Design

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

| Relationship | Type | Key |
|---|---|---|
| TBLSTR to SGMOPN | Reference | STRNUM validated against TBLSTR at entry |
| SGMOPH to SGMOPN | Reference | SOPCOD validated against SGMOPH; stored in SGMOPN |
| SGMCLH to SGMOPN | Reference | SCLCOD validated against SGMCLH; stored in SGMOPN |

---

## 15. Performance Considerations

- SGMOPN is likely a small file (one record per school per effective date). Sequential navigation via roll keys is negligible in performance terms.
- DAT506 and DAT507 are called dynamically per date entry -- trivial overhead.

---

## 16. Known Gaps and Issues

| # | Description | Severity |
|---|---|---|
| 1 | No SGM580 authentication. Any school user can maintain any school's operation hours. | High |
| 2 | DATE10, DAT507, DAT506 missing from BIBASSRC (CTLSRC available). | Informational |
| 3 | DEV500 missing from BIBASSRC (CTLSRC available). | Informational |
| 4 | Opening hour code validation at SCRN2 lines 339-346 fires both blank and not-found errors independently (no ELSE clause). | Low |
| 5 | Tentative write orphan risk on job crash. | Medium |

---

## 17. Appendix A -- Dependency Availability Matrix

| Program / File | Availability | Location |
|---|---|---|
| DATE10 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DAT507 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DAT506 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DEV500 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SGM525 | Available | BIBASSRC/SCSRC |
| SGM612 | Available | BIBASSRC/SCSRC |
| SGM547 | Available | BIBASSRC/SCSRC |
| SGM549 | Available | BIBASSRC/SCSRC |
| SGM613CL | Available | BIBASSRC/SCSRC |
| SBMPGM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SGMOPN | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGMOPH | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGMCLH | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| TBLSTR | Available (MMSRC) | BIBASSRC/MMSRC |
| MENUCTL | Available (CTLSRC) | BIBASSRC/CTLSRC |

---

## 18. Appendix B -- Source Member Summary

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM607CL | CLP | 11 | Controller: no auth, CALL SGM607 |
| SGM607 | RPG OPM | 431 | Main program: SCRN1 + SCRN2, full CRUD |
| SGM607FM | DSPF | 140 | SCRN1 (school/date) + SCRN2 (op codes/end date) |

---

## 19. Appendix C -- Program Call Matrix

| Caller | Called | Call Point | Purpose |
|---|---|---|---|
| SGM607CL | SGM607 | Startup | Main program |
| SGM607 | DATE10 | Startup | System date |
| SGM607 | DAT507 | Date entry | Format conversion |
| SGM607 | DAT506 | Date entry | Year range validation |
| SGM607 | SGM525 | Date entry | Format validation |
| SGM607 | SGM612 | SCRN1 Cmd02 | School search |
| SGM607 | SBMPGM | SCRN1 Cmd05 | Print submission |
| SGM607 | SGM547 | SCRN2 Cmd02 | Opening hour search |
| SGM607 | SGM549 | SCRN2 Cmd03 | Closing hour search |
| SGM607 | DEV500 | GETREC lock | Lock handling |

---

*End of SGM607 Complete Functional Specification*
*Generated: December 2026*
