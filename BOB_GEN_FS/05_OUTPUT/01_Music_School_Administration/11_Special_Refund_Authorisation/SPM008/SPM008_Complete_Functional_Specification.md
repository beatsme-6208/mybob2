# SPM008 -- Complete Functional Specification
## Special Refund Authorisation
### Yamaha Music (Asia) -- Music School Administration

**Document Version:** 1.0
**Generated:** December 2026
**Classification:** Internal Technical Reference
**Source Library:** BIBASSRC

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. Validation Rules
10. Business Objects
11. Database Analysis
12. Data Flow
13. User Interface Analysis
14. Reports
15. External Interfaces
16. Error Handling
17. Security
18. Program Call Hierarchy
19. Component Dependency Diagram
20. Logical Architecture
21. Diagram Index
22. Technical Observations

Appendix A: Dependency Inventory
Appendix B: Source Code Reference

---

## Section 1: Executive Summary

The SPM008 module provides a **Special Refund Authorisation** facility for high-authority school staff. It allows an authorised operator to bypass the standard refund restriction mechanism for a named student, provided that student holds an active Accounts Payable (AP) balance. The module is controlled by a CL program (SPM008CL) that enforces authority level before launching the RPG interactive program (SPM008). SPM008 uses a single green screen (SCRN1 in display file SPM008FM) to accept a student number, validate the student against the student master and AP ledger, and then invoke the AP Refund Authorisation subfile (SPM033).

| Source File | Type | Lines | Library |
|---|---|---|---|
| SPM008CL.clp | CL Program | 31 | BIBASSRC/SCSRC |
| SPM008.rpg | OPM RPG (RPG III) | 160 | BIBASSRC/SCSRC |
| SPM008FM.dspf | DDS Display File | 77 | BIBASSRC/SCSRC |
| SPM033.rpg | OPM RPG (RPG III) | 167 | BIBASSRC/SCSRC |
| SPM033FM.dspf | DDS Display File | Unable to determine from source code | BIBASSRC/SCSRC |

**Scope:** This document covers SPM008CL (CL controller), SPM008 (main interactive program), SPM008FM (display file), and SPM033 (AP subfile program). SPM034 (called by SPM033 to process a selection) is documented as an external dependency; source is not available in BIBASSRC.

---

## Section 2: Program Overview

### 2.1 SPM008CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SPM008CL |
| Program Type | OPM CL |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Retrieve user profile, enforce minimum authority level 1 via SGM580, pass store number to SPM008 |
| Entry Parameters | None (retrieves &INNBR from RTVUSRPRF) |
| External Calls | SGM580 (auth check), SPM008 |

### 2.2 SPM008 -- Main Interactive Program

| Attribute | Value |
|---|---|
| Program Name | SPM008 |
| Program Type | OPM RPG (RPG III) |
| Library | BIBASSRC/SCSRC |
| Lines | 160 |
| Purpose | Accept student number on SCRN1; validate student exists, has active AP; check authorisation; invoke SPM033 |
| Subroutines | None explicitly named in source |
| Entry Parameters | 1 -- &INNBR (store number, 5,0) |
| Files Accessed | MENUCTL, SSTMSX, SPMRPHL1, OPTIONS, SPM008FM |
| External Calls | DAT508, DAT507, SST501, SST604, SPM033 |

### 2.3 SPM033 -- AP Refund Authorisation Subfile

| Attribute | Value |
|---|---|
| Program Name | SPM033 |
| Program Type | OPM RPG (RPG III) |
| Library | BIBASSRC/SCSRC |
| Lines | 167 |
| Purpose | Display subfile of active AP records for the student; allow operator to select a record for authorisation via SPM034 |
| Entry Parameters | 3 -- INNUMB (5,0), STUDN (8,0), SNAME (40A) |
| Files Accessed | SPM033FM, MENUCTL, SPMRPHL1, SGMCLS, SGMCCU, SPMRFA, TBLSTR |
| External Calls | DAT507, SPM034 |

### 2.4 SPM008FM -- Display File

| Attribute | Value |
|---|---|
| Object Name | SPM008FM |
| Object Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Lines | 77 |
| Screen Formats | SCRN1 |
| Screen Title (row 2) | Special Refund Authorisation |
| Screen Identifier (row 1, cols 2-7) | SPM008 |

---

## Section 3: Functional Specification

### 3.1 SPM008CL -- CL Controller Flow

| Field | Description |
|---|---|
| Function Name | CL Controller |
| Trigger | Called from menu option (YMACB1 or equivalent) |
| Processing | RTVUSRPRF to get &INNBR (store number); CALL SGM580 with MINLVL=1 to verify user authority; CALL SPM008 passing &INNBR |
| Outputs | Launches SPM008 interactive session |
| Programs Called | SGM580 (authority check), SPM008 (main program) |

### 3.2 SPM008 -- Program Initialisation

| Field | Description |
|---|---|
| Function Name | Program initialisation (1P cycle) |
| Trigger | First cycle of RPG program |
| Processing | Retrieve system date via DAT508; convert date format DMY->YMD via DAT507; chain MENUCTL to retrieve store description; chain OPTIONS with key 8290 to retrieve AUTSTD (authorised student number, stored in CTLQNV); if OPTIONS key 8290 not found, AUTSTD = 0 |
| Outputs | AUTSTD populated; WKDATE set; screen header fields set |
| Files Used | MENUCTL (chain), OPTIONS (chain key 8290) |
| Programs Called | DAT508, DAT507 |

### 3.3 SPM008 -- SCRN1 Display and Accept Loop

| Field | Description |
|---|---|
| Function Name | Main screen loop |
| Trigger | Each iteration after F-spec WORKSTN cycle |
| Processing | Write SCRN1; read SCRN1; evaluate command key indicators. CF01 set (*IN01): go to end-of-job. CF02 set (*IN02): call SST604 with WTNUMB, CLS#, CDTE, 'I' (class enquiry). CF03 set (*IN03): call SST501 to invoke student search popup; returned student number placed in WTNUMB. Neither CF01/02/03: proceed to validation sequence. |
| Outputs | Screen re-displayed or program branches to validation |
| Files Used | SPM008FM (write/read SCRN1) |
| Programs Called | SST501 (student search), SST604 (class enquiry) |

### 3.4 SPM008 -- Accept Processing and Validation

| Field | Description |
|---|---|
| Function Name | Validation sequence on Accept (not CF01/CF02/CF03) |
| Trigger | Operator presses CF07 (Accept) or Enter without a command key |
| Processing | Step 1: If WTNUMB = 0, display ERR,3 and redisplay. Step 2: Chain SSTMSX with key WTNUMB; if not found, display ERR,4 and redisplay. Step 3: READE SPMRPHL1 looking for record with SPRSTF = 'A' (active AP); if none found, display ERR,5 and redisplay. Step 4: If WTNUMB does not equal AUTSTD (the OPTIONS-controlled authorised student), display ERR,6 and redisplay. Step 5: All validations passed -- call SPM033 with INNBR, WTNUMB, WTNAME. |
| Outputs | Either an error message on SCRN1, or launch of SPM033 subfile |
| Files Used | SSTMSX (chain), SPMRPHL1 (read/READE) |
| Programs Called | SPM033 (AP refund subfile) |
| Error Codes | ERR,3 / ERR,4 / ERR,5 / ERR,6 (compile-time array) |

### 3.5 SPM033 -- AP Subfile Display

| Field | Description |
|---|---|
| Function Name | AP refund subfile display |
| Trigger | Called from SPM008 after all validations pass |
| Processing | Read SPMRPHL1 for records where SPRSTF='A' and SPRRPA=0; for each qualifying record: retrieve school short name from TBLSTR, course unit name from SGMCLS/SGMCCU, convert creation date via DAT507 (YMD->DMY), retrieve authorisation text from SPMRFA; load into subfile SCRN2. Display subfile on SCRN1. On 'X' selection by operator: call SPM034 with INNUMB, STNUMB, STTYPE, SPRNUM. |
| Outputs | Subfile of active AP records displayed; SPM034 called on selection |
| Files Used | SPMRPHL1 (read), TBLSTR (chain), SGMCLS (chain), SGMCCU (chain), SPMRFA (chain), SPM033FM (write/read), MENUCTL (chain) |
| Programs Called | DAT507, SPM034 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Security Gateway | Enforce minimum authority level 1 | User profile store number | Authorised session | SGM580, MENUCTL |
| Authorisation Config Loader | Retrieve which student number is currently approved for override | OPTIONS file, key 8290 | AUTSTD value | OPTIONS |
| Student Validation | Confirm entered student number is a known student with an active AP balance | Student number (WTNUMB) | Validated WTNUMB and WTNAME | SSTMSX, SPMRPHL1 |
| Special Authority Check | Confirm entered student matches the authorised student number from config | WTNUMB vs AUTSTD | Pass or ERR,6 | OPTIONS |
| AP Record Display | Present active AP records for the student in a subfile | WTNUMB, WTNAME, INNBR | Subfile of active AP records | SPM033, SPM033FM, SPMRPHL1 |
| AP Record Selection | Accept operator's 'X' selection and invoke authorisation processing | Selected SPRNUM | SPM034 called with record details | SPM034 |

---

## Section 5: Process Flow

### 5.1 Process Flow Diagram

![Figure 1 -- Special Refund Authorisation Process Flow](diagrams/fig1_process_flow.jpg)

### 5.2 Numbered Workflow

1. Menu calls SPM008CL.
2. SPM008CL retrieves operator's store number from user profile (RTVUSRPRF).
3. SPM008CL calls SGM580 with MINLVL=1; if the operator does not have authority level 1 or higher, SGM580 terminates the session.
4. SPM008CL calls SPM008, passing the store number.
5. SPM008 (1P cycle): retrieves system date, reads MENUCTL for store description, chains OPTIONS key 8290 to load AUTSTD.
6. SPM008 displays SCRN1 (green-screen title: 'Special Refund Authorisation').
7. Operator enters a student number (or uses CF03 to invoke student search popup SST501).
8. CF01 pressed: program ends and control returns to menu.
9. CF02 pressed: class enquiry (SST604) is invoked for the entered student number.
10. CF07 (Accept) or Enter pressed: validation sequence begins.
11. Validation step 1: if student number field is blank (zero), ERR,3 is shown and screen redisplays.
12. Validation step 2: student number is looked up in the student master (SSTMSX); if not found, ERR,4 is shown.
13. Validation step 3: the AP ledger (SPMRPHL1) is scanned for an active AP record (status = 'A') for this student; if none, ERR,5 is shown.
14. Validation step 4: if the entered student number does not match AUTSTD (the number stored in OPTIONS key 8290), ERR,6 is shown requesting higher authorisation approval.
15. All validations pass: SPM008 calls SPM033 with store number, student number, and student name.
16. SPM033 builds a subfile of active, unprocessed AP records for the student (SPRSTF='A', SPRRPA=0), enriched with school name, course unit name, AP balance, creation date, and authorisation text.
17. Operator enters 'X' next to a record to select it; SPM033 calls SPM034 with the record details.
18. SPM034 processes the authorisation (source not available in BIBASSRC -- exact behaviour is an external dependency).
19. After SPM034 returns, SPM033 refreshes the subfile.
20. Operator presses CF01 (or equivalent) to return; control returns through SPM033 to SPM008 and then to the menu.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| User authority level < 1 (SGM580) | SGM580 terminates; SPM008 is not called |
| CF01 pressed on SCRN1 | End-of-job; return to menu |
| CF02 pressed on SCRN1 | Call SST604 (class enquiry) with current student number |
| CF03 pressed on SCRN1 | Call SST501 (student search popup); populate WTNUMB with result |
| CF07 / Enter: WTNUMB = 0 | Display ERR,3: "Please enter a valid student number !" |
| CF07 / Enter: student not in SSTMSX | Display ERR,4: "Student number does not exist." |
| CF07 / Enter: no active AP record in SPMRPHL1 | Display ERR,5: "Student does not have AP to be authorised for REFUND !" |
| CF07 / Enter: WTNUMB != AUTSTD | Display ERR,6: "Please get HIGHER Authorisation approve for the student !" |
| CF07 / Enter: all validations pass | Call SPM033 (AP refund subfile) |
| OPTIONS key 8290 not found | AUTSTD = 0 (effectively blocks all authorisations) |
| SPM033: SPRSTF = 'A' and SPRRPA = 0 | Load record into subfile |
| SPM033: operator enters 'X' on subfile row | Call SPM034 with INNUMB, STNUMB, STTYPE, SPRNUM |
| SPM033: *IN14 set | Show authorisation text field on subfile row |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Screen idle | SCRN1 displayed, blank student number | Program initialisation | Awaiting input |
| Awaiting input | SCRN1 displayed | Operator types student number | Input received |
| Input received | WTNUMB populated | CF07 or Enter | Validation in progress |
| Validation failed | Error message displayed on SCRN1 | Any validation step fails | Awaiting input (re-display) |
| Validation passed | All 4 checks green | All pass | SPM033 launched |
| Subfile displayed | SPM033 showing AP records | SPM033 loaded | Awaiting subfile selection |
| Record selected | 'X' on subfile row | SPM034 called | Authorisation processing (external) |
| Session ended | *LR set | CF01 on SCRN1 | Program ended |

---

## Section 8: Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | Operator must hold minimum authority level 1 to access the module. | SPM008CL, SGM580 call | -- |
| BR-002 | The authorised student number for override is configured in OPTIONS file key 8290 (CTLQNV field). | SPM008.rpg, 1P cycle | -- |
| BR-003 | If OPTIONS key 8290 is not found, AUTSTD defaults to 0, blocking all special refund authorisations. | SPM008.rpg, 1P cycle | -- |
| BR-004 | Student number must be non-zero before validation proceeds. | SPM008.rpg, validation step 1 | -- |
| BR-005 | Student number must exist in the student master (SSTMSX). | SPM008.rpg, validation step 2 | -- |
| BR-006 | Student must have at least one active AP record (status 'A') in the AP ledger to be eligible for special refund authorisation. | SPM008.rpg, validation step 3 | -- |
| BR-007 | The entered student number must exactly match the authorised student number held in OPTIONS (AUTSTD). Any mismatch requires higher authority approval. | SPM008.rpg, validation step 4 | -- |
| BR-008 | Only AP records with status 'A' (active) and SPRRPA = 0 (not yet reprocessed) are displayed in the subfile. | SPM033.rpg, subfile load | -- |
| BR-009 | Option 8290 in the OPTIONS file is the system switch that enables or disables special refund authorisation for a specific student. Setting it to 0 effectively disables the entire feature. | SPM008.rpg, 1P cycle | -- |
| BR-010 | ERR,1 ("Student type must be entered.") and ERR,2 ("Student type must be 1.") are defined in the compile-time error array but are not triggered by any visible logic path in the supplied source code. | SPM008.rpg, compile-time array | -- |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| V-001 Student number present | WTNUMB = 0 | Display "Please enter a valid student number !" |
| V-002 Student exists | CHAIN SSTMSX: not found | Display "Student number does not exist." |
| V-003 Active AP balance | READE SPMRPHL1 for SPRSTF = 'A': no record found | Display "Student does not have AP to be authorised for REFUND !" |
| V-004 Student matches authorised override | WTNUMB != AUTSTD | Display "Please get HIGHER Authorisation approve for the student !" |
| V-005 Authority level | SGM580 MINLVL=1 fails | SGM580 terminates session before SPM008 is reached |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Student | A registered student at the school | Student number, student name | SSTMSX | Validation step 2 |
| AP Record | An Accounts Payable refund record for a student | Student number, status (A=active), reprocess flag, AP balance (SPRRAA-SPRRDA), creation date, refund number | SPMRPHL1, SPMRFA | Validation step 3; subfile load |
| Authorisation Config | System-level configuration controlling which student is eligible for special refund override | Key 8290, CTLQNV (authorised student number) | OPTIONS | 1P initialisation |
| Store / School | The store associated with the operator's session | Store number, store description | MENUCTL | CL controller, screen header |
| Course Unit | The course unit associated with an AP record | Course unit name | SGMCLS, SGMCCU | SPM033 subfile enrichment |
| Authorisation Text | Supporting text record for the AP refund | Authorisation description | SPMRFA | SPM033 subfile enrichment |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| MENUCTL | PF (master) | Yes | No | No | No | Retrieve store description for screen header |
| OPTIONS | PF (config) | Yes (chain) | No | No | No | Retrieve AUTSTD from key 8290 |
| SSTMSX | LF (student master view) | Yes (chain) | No | No | No | Validate student number exists; retrieve student name |
| SPMRPHL1 | LF on SPMRPH | Yes (read/READE) | No | No | No | Find active AP records for student (SPRSTF='A') |
| SPMRPH | PF (AP base table) | Via LF only | No | Via SPM034 | No | Student Refund Payable master |
| SPM008FM | WORKSTN display file | Yes (read) | Yes (write) | No | No | SCRN1 -- student entry screen |
| SPM033FM | WORKSTN display file | Yes (read) | Yes (write) | No | No | SCRN1 + SCRN2 subfile -- AP record display |
| SGMCLS | PF (class master) | Yes (chain) | No | No | No | Retrieve course unit name for subfile display |
| SGMCCU | PF (course unit) | Yes (chain) | No | No | No | Retrieve course unit name for subfile display |
| SPMRFA | PF (AP authorisation text) | Yes (chain) | No | No | No | Retrieve authorisation text for subfile |
| TBLSTR | PF (school/store table) | Yes (chain) | No | No | No | Retrieve school short name for subfile display |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | RTVUSRPRF | SPM008CL &INNBR | Operator's store number |
| 2 | SPM008CL | SGM580 | Store number, MINLVL=1 (authority check) |
| 3 | SPM008CL | SPM008 | Store number (INNBR) |
| 4 | DAT508 | SPM008 | Current system date |
| 5 | DAT507 | SPM008 | Date converted to YMD format |
| 6 | MENUCTL | SPM008 | Store description for screen header |
| 7 | OPTIONS key 8290 | SPM008 AUTSTD | Authorised student number (or 0 if key absent) |
| 8 | Operator | SPM008FM SCRN1 | Student number (WTNUMB) |
| 9 | SPM008 | SSTMSX | Lookup key: WTNUMB |
| 10 | SSTMSX | SPM008 | Student name (WTNAME) |
| 11 | SPM008 | SPMRPHL1 | Read key: WTNUMB |
| 12 | SPMRPHL1 | SPM008 | SPRSTF status field (checked for 'A') |
| 13 | SPM008 | SPM033 | INNBR, WTNUMB, WTNAME |
| 14 | SPMRPHL1 | SPM033 | Active AP records (SPRSTF='A', SPRRPA=0) |
| 15 | TBLSTR | SPM033 | School short name |
| 16 | SGMCLS + SGMCCU | SPM033 | Course unit name |
| 17 | DAT507 | SPM033 | Creation date converted to DMY |
| 18 | SPMRFA | SPM033 | Authorisation text |
| 19 | SPM033 | SPM033FM SCRN2 | Enriched AP record fields |
| 20 | Operator | SPM033FM SCRN2 | 'X' selection |
| 21 | SPM033 | SPM034 | INNUMB, STNUMB, STTYPE, SPRNUM |

---

## Section 13: User Interface Analysis

### 13.1 SPM008FM -- SCRN1 (Student Entry Screen)

**Green-screen title (row 2):** 'Special Refund Authorisation'
**Screen identifier (row 1, cols 2-7):** 'SPM008'

| Line | Field | Type | I/O | Description |
|---|---|---|---|---|
| 1 | SPM008 | Constant | O | Screen identifier |
| 2 | Special Refund Authorisation | Constant | O | Screen title |
| Various | Store description | Output | O | From MENUCTL |
| Various | Date | Output | O | Current date from DAT508 |
| Various | WTNUMB | Numeric 8,0 | I | Student number entry field |
| Various | WTNAME | Alpha 40 | O | Student name (populated after lookup) |
| Various | Error message line | Alpha 60 | O | Compile-time error array ERR(n) |

**Command Keys on SCRN1:**
| Key | Function |
|---|---|
| CF01 | Return / Exit -- end program |
| CF02 | Student Class Enquiry (SST604) |
| CF03 | Search Student (SST501 popup) |
| CF07 | Accept -- trigger validation sequence |

### 13.2 SPM033FM -- SCRN2 (AP Subfile)

**Subfile page size (SCRNSZ):** 12 records

| Field | Description |
|---|---|
| SEL | Selection field ('X' to select) |
| School short name | From TBLSTR |
| Course unit name | From SGMCLS + SGMCCU |
| AP balance | SPRRAA - SPRRDA |
| Creation date | Formatted DMY via DAT507 |
| Authorisation text | From SPMRFA (*IN14 controls display) |

---

## Section 14: Reports

No printer files or reports are generated by this module. This is an interactive authorisation screen only.

---

## Section 15: External Interfaces

### 15.1 Program Calls

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SPM008CL | Authority level check | Store number, MINLVL=1 |
| DAT508 | SPM008 | Retrieve current system date | None documented |
| DAT507 | SPM008, SPM033 | Date format conversion (DMY<->YMD) | Date fields |
| SST501 | SPM008 | Student search popup | WTNUMB (returned) |
| SST604 | SPM008 | Class enquiry for student | WTNUMB, CLS#, CDTE, 'I' |
| SPM033 | SPM008 | AP refund authorisation subfile | INNBR (5,0), WTNUMB (8,0), WTNAME (40A) |
| SPM034 | SPM033 | Process selected AP record authorisation | INNUMB (5,0), STNUMB (8,0), STTYPE, SPRNUM |

### 15.2 Display Files

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SPM008FM | SPM008 | SCRN1 | Student number entry and validation messages |
| SPM033FM | SPM033 | SCRN1 (header) + SCRN2 (subfile) | AP record subfile display and selection |

### 15.3 Database Files

| File | Access Type | Subroutine / Phase |
|---|---|---|
| MENUCTL | Read (chain) | 1P initialisation |
| OPTIONS | Read (chain, key 8290) | 1P initialisation |
| SSTMSX | Read (chain, key WTNUMB) | Validation step 2 |
| SPMRPHL1 | Read (READE, key WTNUMB) | Validation step 3 |
| SPMRPHL1 | Read (sequential) | SPM033 subfile load |
| TBLSTR | Read (chain) | SPM033 subfile enrichment |
| SGMCLS | Read (chain) | SPM033 subfile enrichment |
| SGMCCU | Read (chain) | SPM033 subfile enrichment |
| SPMRFA | Read (chain) | SPM033 subfile enrichment |

---

## Section 16: Error Handling

### 16.1 Compile-Time Error Array (SPM008)

The error messages are stored in a compile-time array (60 characters each) and displayed on SCRN1.

| Index | Message (verbatim from source) | Trigger |
|---|---|---|
| ERR,1 | Student type must be entered. | Defined but no trigger visible in supplied source |
| ERR,2 | Student type must be 1. | Defined but no trigger visible in supplied source |
| ERR,3 | Please enter a valid student number ! | WTNUMB = 0 |
| ERR,4 | Student number does not exist. | CHAIN SSTMSX: not found |
| ERR,5 | Student does not have AP to be authorised for REFUND ! | No active AP record in SPMRPHL1 |
| ERR,6 | Please get HIGHER Authorisation approve for the student ! | WTNUMB != AUTSTD |

### 16.2 Notes

- ERR,1 and ERR,2 are dead code paths in the visible source -- they are defined but never assigned as the active error. This may indicate removed logic or a development artefact.
- No MONITOR/ON-ERROR blocks exist (OPM RPG -- not supported).
- No file error handling subroutines (INFSR) are present in the visible source.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Minimum authority level 1 | SGM580 called by SPM008CL | Operator must hold at least authority level 1; insufficient authority terminates before SPM008 runs |
| Authorised student lock | OPTIONS key 8290 (AUTSTD) | Only the single student number stored in OPTIONS may receive special refund authorisation; all others are blocked with ERR,6 |
| Feature disable-by-config | OPTIONS key 8290 absent | If key 8290 is not present in OPTIONS, AUTSTD = 0, disabling all special authorisations |

**Security Risk Note:** The authorised student number (AUTSTD) is stored as a plain numeric value in the OPTIONS file. Any operator with write access to OPTIONS can change which student is authorised without audit trail. This is a data integrity and audit risk.

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (YMACB1 or equivalent) | -- | SPM008CL |
| 1 | SPM008CL | Menu | SGM580, SPM008 |
| 2 | SGM580 | SPM008CL | (authority check -- source not analysed here) |
| 2 | SPM008 | SPM008CL | DAT508, DAT507, SST501, SST604, SPM033 |
| 3 | DAT508 | SPM008 | (date retrieval -- CTLSRC utility) |
| 3 | DAT507 | SPM008, SPM033 | (date conversion -- CTLSRC utility) |
| 3 | SST501 | SPM008 | (student search popup -- source not in scope) |
| 3 | SST604 | SPM008 | (class enquiry -- source not in scope) |
| 3 | SPM033 | SPM008 | DAT507, SPM034 |
| 4 | SPM034 | SPM033 | (AP authorisation processing -- source not found in BIBASSRC) |

**Call Hierarchy Diagram:**

![Figure 3 -- Program Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## Section 19: Component Dependency Diagram

![Figure 2 -- Component Dependency Graph](diagrams/fig2_component_graph.jpg)

| Component | Depends On |
|---|---|
| SPM008CL (CL controller) | SGM580, SPM008, MENUCTL, RTVUSRPRF |
| SPM008 (main RPG) | SPM008FM, MENUCTL, OPTIONS, SSTMSX, SPMRPHL1, DAT508, DAT507, SST501, SST604, SPM033 |
| SPM033 (AP subfile) | SPM033FM, SPMRPHL1, TBLSTR, SGMCLS, SGMCCU, SPMRFA, MENUCTL, DAT507, SPM034 |
| SPM034 (AP authorisation) | Source not available in BIBASSRC |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation Layer | SPM008FM (SCRN1), SPM033FM (SCRN1 + SCRN2 subfile) | Green-screen display files for student entry and AP subfile |
| Security / Access Control Layer | SGM580 (authority check), OPTIONS (key 8290 AUTSTD) | Authority enforcement and feature configuration |
| Business Logic Layer | SPM008 (validation sequence, flow control), SPM033 (subfile load and selection) | Core validation rules, AP record eligibility filtering, operator interaction |
| External Service Layer | DAT508, DAT507 (date utilities), SST501 (student search), SST604 (class enquiry), SPM034 (AP authorisation processing) | Supporting services called for date, search, and authorisation execution |
| Data Access Layer | SSTMSX, SPMRPHL1, OPTIONS, MENUCTL, TBLSTR, SGMCLS, SGMCCU, SPMRFA | All database reads performed via key-chain or sequential read operations |
| Database Layer | SPMRPH (via SPMRPHL1), SSTMSX base PF, OPTIONS PF, MENUCTL PF, TBLSTR PF, SGMCLS PF, SGMCCU PF, SPMRFA PF | Physical file tables holding all persistent data |

---

## Section 21: Diagram Index

| Figure | Description | File |
|---|---|---|
| Fig 1 | Process flow -- full SPM008 session from menu call to authorisation | diagrams/fig1_process_flow.jpg |
| Fig 2 | Component dependency graph -- CLP/RPG/DSPF/DB/Util grouped | diagrams/fig2_component_graph.jpg |
| Fig 3 | Program call hierarchy -- SPM008CL -> SPM008 -> SPM033 -> SPM034 | diagrams/fig3_call_hierarchy.jpg |
| Fig 4 | ERD -- database file relationships for the SPM008 domain | diagrams/fig4_erd.jpg |

---

## Section 22: Technical Observations

### Code Complexity

| Metric | Value | Assessment |
|---|---|---|
| Total source lines (all 4 files) | ~435 | Moderate |
| Subroutines (SPM008) | 0 named | All logic is mainline cycle -- no BEGSR blocks |
| Validation steps | 4 sequential | Linear; no nested conditions |
| External calls (SPM008) | 5 | Moderate coupling |
| External calls (SPM033) | 2 | Low coupling |

### Dead Code

- ERR,1 and ERR,2 are defined in the compile-time array but have no trigger path visible in SPM008.rpg. These may be remnants of an earlier version that validated student type.

### Hard-coded Values

- OPTIONS key 8290 -- the specific key identifying the special refund authorisation config is hard-coded.
- SPRSTF = 'A' -- the active AP record status code is hard-coded as the character 'A'.
- SPRRPA = 0 -- the unprocessed AP flag value is hard-coded as zero.
- Subfile page size 12 (SCRNSZ = 12 in SPM033).

### Security Concern

- The authorised student number (AUTSTD from OPTIONS CTLQNV) is a single system-wide value. Only one student at a time can be pre-authorised for special refund override. This is a significant operational constraint: staff must remember to update OPTIONS before each use, and must reset it after, or any operator with authority level 1 could authorise refunds for that student.

### Single Point of Failure

- If OPTIONS key 8290 is inadvertently deleted or set to 0, the entire special refund authorisation feature is silently disabled. There is no alert or indicator to the operator that the feature is inactive before they attempt to use it -- they would see ERR,6 for any student entered.

### Missing Source

- SPM034 is called by SPM033 to process the actual AP authorisation. Its source is not in BIBASSRC/SCSRC. The exact processing (what fields are updated, what records are written) cannot be confirmed from the available source.

### Obsolete Techniques

- OPM RPG III with cycle-based processing; no ILE features.
- Compile-time error arrays instead of message file references.
- Indicator-driven screen logic (*IN01, *IN02, *IN03, *IN07).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| MENUCTL | PF | Available | SPM008, SPM033 | Store master |
| OPTIONS | PF | Available | SPM008 | Config file; key 8290 = AUTSTD |
| SSTMSX | LF | Available | SPM008 | View on student master (SSTSM base PF) |
| SPMRPHL1 | LF on SPMRPH | Available | SPM008, SPM033 | AP ledger view keyed STNUMB+SPRSTF+SPRSTR |
| SPMRPH | PF | Available (inferred from LF) | Via SPMRPHL1 | Base AP table; source not separately staged |
| TBLSTR | PF | Available | SPM033 | School/store short name table |
| SGMCLS | PF | Available | SPM033 | Course class master |
| SGMCCU | PF | Available | SPM033 | Course unit master |
| SPMRFA | PF | Not found in BIBASSRC/SCSRC | SPM033 | AP authorisation text; runtime object only |

### A.2 Programs

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| SGM580 | CL/RPG auth | Available (SCSRC) | SPM008CL | Authority level check |
| DAT508 | OPM RPG | Available (CTLSRC) | SPM008 | Date retrieval utility |
| DAT507 | OPM RPG | Available (CTLSRC) | SPM008, SPM033 | Date conversion DMY<->YMD |
| SST501 | OPM RPG | Available (SCSRC) | SPM008 | Student search popup |
| SST604 | OPM RPG | Available (SCSRC) | SPM008 | Class enquiry |
| SPM033 | OPM RPG | Available (SCSRC) | SPM008 | AP subfile program (analysed in this document) |
| SPM034 | OPM RPG | Not found in BIBASSRC | SPM033 | AP authorisation processing; source absent |

### A.3 Display Files

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| SPM008FM | DSPF | Available (SCSRC) | SPM008 | SCRN1 student entry |
| SPM033FM | DSPF | Available (SCSRC) | SPM033 | SCRN1 header + SCRN2 subfile |

### A.4 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 9 | 8 | 1 (SPMRFA -- not in SCSRC; runtime object) |
| Programs | 7 | 6 | 1 (SPM034 -- not found) |
| Display Files | 2 | 2 | 0 |
| **Total** | **18** | **16** | **2** |

---

## Appendix B: Source Code Reference

Source files are staged locally at:

```
01_SOURCE_FILE\SPM_Special_Refund_Authorisation\
  SPM008CL.clp     (31 lines)
  SPM008.rpg       (160 lines)
  SPM008FM.dspf    (77 lines)
  SPM033.rpg       (167 lines)

01_SOURCE_FILE\_SUBPROGRAMS\
  DAT507.rpg       (available -- CTLSRC utility)
  DAT508.rpg       (available -- CTLSRC utility)
```

Live source is available in BIBASSRC on the IBM i connection. Use `read_member` to retrieve any file not staged locally.

---

*End of SPM008 Complete Functional Specification*
*Generated: December 2026 -- Session 24*
*Source: BIBASSRC/SCSRC (live IBM i connection)*
