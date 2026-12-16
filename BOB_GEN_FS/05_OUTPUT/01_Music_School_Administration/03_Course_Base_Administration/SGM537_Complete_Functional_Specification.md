# SGM537 -- Course Base File Maintenance
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Course Base Administration
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are saved separately in the `diagrams\` folder. Each section below
contains a placeholder showing exactly where each diagram should be inserted.

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5. Process Flow | SGM537 main process flow |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 19. Component Dependency Diagram | Component dependency graph |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 18. Program Call Hierarchy | Program call hierarchy |
| Figure 4 | `diagrams\fig4_erd.jpg` | 11. Database Analysis | Entity relationship diagram |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [Validation Rules](#9-validation-rules)
10. [Business Objects](#10-business-objects)
11. [Database Analysis](#11-database-analysis)
12. [Data Flow](#12-data-flow)
13. [User Interface Analysis](#13-user-interface-analysis)
14. [Reports](#14-reports)
15. [External Interfaces](#15-external-interfaces)
16. [Error Handling](#16-error-handling)
17. [Security](#17-security)
18. [Program Call Hierarchy](#18-program-call-hierarchy)
19. [Component Dependency Diagram](#19-component-dependency-diagram)
20. [Logical Architecture](#20-logical-architecture)
21. [Diagram Index](#21-diagram-index)
22. [Technical Observations](#22-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

SGM537CL/SGM537 is the Course Base File Maintenance module for the Yamaha Music (Asia)
AS/400 (JDA) School Administration System. It provides interactive maintenance of the
SGMBSE Course Base Master File, which defines the four-level classification hierarchy used
across all school courses: Base, Sub-Base, Category, and Sub-Category. The module enforces
hierarchical referential integrity, validates Finance Major Account assignments, tracks
creation and update audit trails, and provides search, print, and multiple-selection
utilities for the Course Base classification tree.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SGM537CL | CLP | 31 | BIBASSRC/SCSRC | CL controller -- authentication and program launch |
| SGM537 | RPG OPM | 504 | BIBASSRC/SCSRC | Main maintenance program |
| SGM537FM | DDS DSPF | 165 | BIBASSRC/SCSRC | Display file (SCRN1 maintenance + SCRN2 print prompt) |
| SGMBSE | DDS PF | 24 | BIBASSRC/SCSRC | Course Base Master File (4-part composite key) |

### 1.2 Scope

This document covers all source members directly retrieved from BIBASSRC/SCSRC for the
SGM537 controller group and its full call tree, including callee programs SGM538, SGM539,
SGM540, SGM542, SGM546, SGM580 and all associated screen files. External dependencies
(TBLF03, TBLF04, GL0083, DATE10, DAT507, SBMPGM, MSGJOBQ) are catalogued in Appendix A
but their source code was not available in SCSRC.

---

## 2. Program Overview

### 2.1 SGM537CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SGM537CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Retrieves the AS/400 user profile, calls SGM580 for School User authentication, and passes the authenticated user number to SGM537 |
| Entry Parameters | None (retrieves user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SGM537 (main program) |
| Auth Check | SGM580 called with MINLVL=1; if CANCOD not 'OK', program exits without calling SGM537 |

### 2.2 SGM537 -- Course Base File Maintenance RPG

| Attribute | Value |
|---|---|
| Program Name | SGM537 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 504 |
| Purpose | Provides full CRUD maintenance of SGMBSE Course Base Master records via SCRN1; invokes search, print, and selection sub-programs |
| Entry Parameters | 1 -- school user internal number (&INNBR from SGM537CL) |
| Subroutines | 7 confirmed: mainline, SCRN1 key routing, hierarchical validation, record create/update, PRINT, GETDSC, plus inline SCRN2 flow |
| Files Accessed | SGMBSE (R/W/U/D), SCHUSR (R), MENUCTL (R), TBLFLD (via TBLF03/04), GLMAJR (via GL0083) |
| External Calls | SGM538, SGM539, TBLF03, TBLF04, GL0083, DATE10, DAT507, SGM540, SGM542, SBMPGM, MSGJOBQ |

### 2.3 SGM537FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SGM537FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 165 |
| Record Formats | SCRN1 (maintenance + detail, 24x80 DS3), SCRN2 (print prompt, 24x80 DS3) |
| Screen Title | 'Course Base File Maintenance' (displayed on both SCRN1 and SCRN2) |
| Last Modified | 2002-04-19 by TEECH (from TS comment) |

---

## 3. Functional Specification

### 3.1 SGM537CL -- User Authentication and Program Launch

| Field | Description |
|---|---|
| Function Name | SGM537CL -- Controller |
| Description | Authenticates the user as a registered School User and launches SGM537 |
| Trigger | Called from menu option (YMACA1, Option 1) |
| Inputs | None -- user profile retrieved via RTVUSRPRF |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 with PARM('SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SGM537', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL SGM537 PARM(&INNBR). |
| Outputs | Launches SGM537 with school user internal number |
| Programs Called | SGM580 (auth), SGM537 (main) |
| Error Conditions | If CANCOD not 'OK', program exits silently with no message to user |

### 3.2 SGM537 -- Mainline Processing (Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Opens files, retrieves system date and control data, initialises screen header, then enters the main SCRN1 display loop |
| Trigger | Called by SGM537CL with school user internal number |
| Inputs | INNBR (5,0) -- school user internal number |
| Processing | 1. Chain MENUCTL to get system name (CTLCTR, CTLSCR). 2. CALL DATE10 to get current date (SCDATE). 3. Display SCRN1 in key-entry mode (*IN40=0). 4. Enter main processing loop. |
| Files Used | MENUCTL (chain), SGMBSE (chain/read/write/update/delete), SCHUSR (chain for audit names) |
| Programs Called | DATE10 |

### 3.3 SGM537 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which command key the user pressed on SCRN1 |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | Indicators *IN01 (CF01), *IN03 (CF03), *IN05 (CF05), *IN07 (CF07), *IN40 (detail mode), *IN88/*IN89 (Roll Up/Down) |
| Processing | CF01: EXIT (SETON *INLR). CF03: CALL SGM539 (name search popup). CF05: CALL PRINT subroutine. CF07: Accept -- save record (only in detail mode). RollUp/Down (*IN40=0 only): READ/READP SGMBSE to browse. Enter (*IN40=0): hierarchical validation. Enter (*IN40=1): save via UPDATR. |
| Programs Called | SGM539 (search popup via CF03) |

### 3.4 SGM537 -- Hierarchical Validation and Record Lookup

| Field | Description |
|---|---|
| Function Name | Hierarchical Validation |
| Description | Validates that parent levels of the entered hierarchy key exist in SGMBSE before allowing the child level to be created or accessed |
| Trigger | Enter key pressed on SCRN1 in key-entry mode (*IN40=0) with non-zero Base number |
| Processing | 1. If Base=0: show error "Course Base number is invalid!", loop. 2. CHAIN SGMBSE with (Base,0,0,0). If not found: error. 3. If Sub-Base >0: CHAIN (Base,SubBase,0,0). If not found: error "Sub-Base number is invalid!". 4. If Category >0: CHAIN (Base,SubBase,Category,0). If not found: error "Category number is invalid!". 5. If Sub-Category >0: CHAIN full key. If not found: error "Sub-Category number is invalid!". 6. CHAIN full 4-part key. If not found: EXCPT ADDREC (create skeleton), set *IN60=1 (new record flag). 7. CALL SGM538 to retrieve all 4 description names. 8. Set *IN40=1 (switch to detail mode). |
| Files Used | SGMBSE (chain) |
| Programs Called | SGM538 (retrieve descriptions) |
| Error Codes | MSG(1)..MSG(4) for hierarchy errors |

### 3.5 SGM537 -- Record Create and Update (OVREDT/TAG02 flow)

| Field | Description |
|---|---|
| Function Name | Record Save |
| Description | Validates detail fields (Finance Account, Status) and saves the record via UPDATR; handles cancel logic for new records |
| Trigger | Enter pressed on SCRN1 in detail mode (*IN40=1), or CF07 Accept |
| Processing | 1. If CF01 Cancel: if *IN60=1 (new record) DELET SGMBSE. Return to key-entry. 2. If CF24 Delete: DELET SGMBSE. Return to key-entry. 3. Validate Finance Major Account: if entered, CHAIN GLMAJR. If not found: error "Finance Major Account not valid". If Base-level (SubBase=Cat=SubCat=0) and blank: error "Finance Major Account cannot be blank!". 4. Validate Status: CALL TBLF04. 5. CALL DAT507 to format update date. 6. UPDATR SGMBSE with new field values + audit trail (SGBUID=user, SGBUDT=date). 7. If new record (*IN60=1): also set creation audit fields. Return to key-entry mode. |
| Files Used | SGMBSE (update/delete), GLMAJR (chain), SCHUSR (chain for name) |
| Programs Called | TBLF04 (status validation), DAT507 (date format), GL0083 (Cmd04 search popup) |
| Error Codes | MSG(5) Finance Account invalid, MSG(6) Finance Account blank |

### 3.6 SGM537 Subroutine: PRINT

| Field | Description |
|---|---|
| Function Name | PRINT |
| Description | Displays SCRN2 print prompt and routes to either full-file batch print or selective multi-select print |
| Trigger | CF05 pressed on SCRN1 |
| Processing | 1. Display SCRN2 (print prompt). 2. If CF01: return to SCRN1 without printing. 3. If CF05: CALL SGM542 (multi-select subfile). Return. 4. If Enter: CALL SBMPGM to submit SGM540 as batch job. CALL MSGJOBQ to notify user. Return. |
| Programs Called | SGM540 (batch print via SBMPGM), SGM542 (multi-select print), SBMPGM, MSGJOBQ |

### 3.7 SGM537 Subroutine: GETDSC

| Field | Description |
|---|---|
| Function Name | GETDSC |
| Description | Retrieves the display name for the current record to show in the screen title area |
| Trigger | Called after successful CHAIN in hierarchical validation |
| Processing | Calls SGM538 to retrieve description strings for all four hierarchy levels currently keyed. Populates NAME1-NAME4 fields displayed on SCRN1. |
| Programs Called | SGM538 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SGM537CL) | Verify user identity; gate entry | IBM i user profile | Authenticated user number; go/no-go | SGM580, SCHUSR |
| Screen Controller (SGM537 mainline) | Drive SCRN1/SCRN2 display loop; route command keys | User keystrokes, indicators | Screen display, subroutine calls | MENUCTL, DATE10 |
| Hierarchy Validator | Enforce parent-before-child rules; look up records | 4-part key from SCRN1 | Record found/not-found; error messages | SGMBSE |
| Record Manager | Create, update, delete SGMBSE records; write audit trail | Detail field values from SCRN1 | Updated SGMBSE records | SGMBSE, SCHUSR, GLMAJR, TBLF04, DAT507 |
| Print Router (PRINT) | Display print prompt; dispatch batch or selective print | CF05 from SCRN1 | Batch job submitted or multi-select launched | SGM540, SGM542, SBMPGM, MSGJOBQ |
| Description Retriever (GETDSC) | Fetch classification names for all 4 levels | 4-part hierarchy key | NAME1-NAME4 display strings | SGM538 |
| Search Popup | Interactive name-based search and selection | CF03 from SCRN1 | Selected key returned to SCRN1 | SGM539 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The SGM537 module processes as follows:

1. **SGM537CL** retrieves the AS/400 user profile and calls SGM580 to validate the user as
   a School User with minimum access level 1. If validation fails (CANCOD not 'OK'), the
   program exits silently with no message.
2. On success, SGM537CL calls SGM537 passing the school user internal number.
3. **SGM537** opens MENUCTL and reads system control data, then calls DATE10 for the
   current date.
4. The main screen (SCRN1) is displayed in key-entry mode (*IN40=0). The user enters Course
   Base, Sub-Base, Category, and Sub-Category numbers.
5. **Command key routing:** Cmd01 exits; Cmd03 invokes the SGM539 search/selection subfile;
   Cmd05 invokes the PRINT subroutine; RollUp/Down pages through SGMBSE records.
6. On Enter press, the entered numbers undergo **hierarchical validation** -- each parent
   level must exist in SGMBSE before a child level can be referenced.
7. If validation passes, SGMBSE is chained. If the record does not exist, a new skeleton
   record is written (EXCPT ADDREC).
8. SCRN1 is redisplayed in detail/edit mode (*IN40=1) showing all fields: description,
   short name, status, finance major account, creation and update audit trail.
9. The user edits fields. Status '?' invokes the TBLF03 popup. Cmd04 invokes GL0083 finance
   major search. Cmd24 deletes the record. Cmd07 accepts and saves changes via UPDATR on
   SGMBSE. Cmd01 cancels (deletes new skeleton record if newly created).
10. The cycle returns to the initial key-entry SCRN1.

---

### 5.2 Process Flow Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig1_process_flow.jpg`
> Description: SGM537 Course Base Maintenance main process flow -- authentication through
> key entry, hierarchical validation, detail editing, save/cancel/delete routing.

![Figure 1 -- SGM537 Course Base Maintenance Process Flow](diagrams/fig1_process_flow.jpg)

**Figure 1:** SGM537 Course Base Maintenance -- Main Process Flow

---

## 6. Decision Logic

### 6.1 Hierarchy Level Determination

| Condition | Level | Actions |
|---|---|---|
| SubBase=0, Cat=0, SubCat=0 | Base only | Finance Major Account mandatory; *IN31=1 |
| SubBase>0, Cat=0, SubCat=0 | Base + Sub-Base | *IN31=1, *IN32=1 |
| SubBase>0, Cat>0, SubCat=0 | Base + Sub-Base + Category | *IN31=1, *IN32=1, *IN33=1 |
| SubBase>0, Cat>0, SubCat>0 | All four levels | *IN31=1, *IN32=1, *IN33=1, *IN34=1 |

### 6.2 Hierarchical Validation Rules

| Validation | Condition | Error Message |
|---|---|---|
| Base must exist | CHAIN (Base,0,0,0) not found | "Course Base number is invalid!" |
| Sub-Base must exist if entered | CHAIN (Base,SubBase,0,0) not found | "Sub-Base number is invalid!" |
| Category must exist if entered | CHAIN (Base,SubBase,Cat,0) not found | "Category number is invalid!" |
| Sub-Category must exist if entered | CHAIN full key not found | "Sub-Category number is invalid!" |

### 6.3 Record Create vs Update

| Condition | Action |
|---|---|
| Full 4-part key CHAIN found | Switch to edit mode (*IN40=1); display existing data |
| Full 4-part key CHAIN not found | EXCPT ADDREC writes skeleton; set *IN60=1 (new record); switch to edit mode |

### 6.4 Finance Major Account Validation

| Condition | Action |
|---|---|
| Field blank, Sub-Base/Cat/SubCat all zero (Base-level) | Error: "Finance Major Account cannot be blank!" |
| Field entered, CHAIN GLMAJR not found | Error: "Finance Major Account not valid, please check!" |
| Field entered, CHAIN GLMAJR found | Display account name (DSC field); allow save |
| Field blank, non-Base-level | Allowed -- no error |

### 6.5 Print Routing Decision

| Key Pressed on SCRN2 | Action |
|---|---|
| Enter | CALL SBMPGM to submit SGM540 to batch; CALL MSGJOBQ to notify user |
| CF05 | CALL SGM542 (multi-select subfile for selective print) |
| CF01 | Return to SCRN1 without printing |

---

## 7. State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Key-entry mode | *IN40=0 | Program start; after save/cancel/delete | Waiting for user input on SCRN1 |
| Detail/edit mode | *IN40=1 | Successful hierarchical validation | SCRN1 redisplayed with detail fields |
| New record pending | *IN60=1 | EXCPT ADDREC written | Detail mode; delete if CF01 cancel |
| Existing record | *IN60=0 | CHAIN found existing record | Detail mode; no skeleton cleanup needed |
| Search mode | n/a | CF03 from key-entry SCRN1 | SGM539 popup; returns selected key |
| Print prompt | n/a | CF05 from SCRN1 | SCRN2 displayed |
| Program exit | *INLR=1 | CF01 on key-entry SCRN1 | Program ends |

---

## 8. Business Rules

| ID | Rule | Source | Date |
|---|---|---|---|
| BR-001 | User must be a registered School User with access level >= 1 | SGM537CL -- SGM580 call | Confirmed from source |
| BR-002 | The minimum access level (1) is hardcoded in SGM537CL | SGM537CL -- MINLVL=1 | Confirmed from source |
| BR-003 | Sub-Base cannot be referenced without a valid Base record | SGM537 hierarchical validation | Confirmed from source |
| BR-004 | Category cannot be referenced without valid Base and Sub-Base | SGM537 hierarchical validation | Confirmed from source |
| BR-005 | Sub-Category cannot be referenced without valid Base, Sub-Base, and Category | SGM537 hierarchical validation | Confirmed from source |
| BR-006 | A new record skeleton is written immediately on key validation; it is deleted on CF01 cancel | SGM537 EXCPT ADDREC / DELET | Confirmed from source |
| BR-007 | Finance Major Account must exist in GLMAJR if entered | SGM537 CHAIN GLMAJR | Confirmed from source |
| BR-008 | Finance Major Account is mandatory for Base-level records (SubBase=Cat=SubCat=0) | SGM537 FINCOD blank check | Confirmed from source |
| BR-009 | Status code is validated against TBLFLD (partition SGBSTS) via TBLF04 | SGM537 CALL TBLF04 | Confirmed from source |
| BR-010 | Short name auto-fills from first 8 characters of description if left blank | SGM537 SGBSNM default | Confirmed from source |
| BR-011 | Audit trail (created by/date/time, updated by/date/time) is recorded on every save | SGM537 UPDATR with SGBCID/SGBUDT etc. | Confirmed from source |
| BR-012 | Delete is immediate with no confirmation prompt | SGM537 CF24 -> DELET | Confirmed from source |
| BR-013 | Full-file print is submitted to batch job queue | SGM537 PRINT subroutine -> SBMPGM | Confirmed from source |
| BR-014 | Selective print uses multi-select subfile SGM542 | SGM537 PRINT subroutine -> SGM542 | Confirmed from source |
| BR-015 | Roll-up/Roll-down on SCRN1 (key-entry mode only) pages through all SGMBSE records | SGM537 *IN88/*IN89 | Confirmed from source |
| BR-016 | Roll-up wraps from last record to first | SGM537 READ SGMBSE EOF -> SETLL *LOVAL | Confirmed from source |
| BR-017 | Roll-down wraps from first record to last | SGM537 READP SGMBSE BOF -> SETGT *HIVAL | Confirmed from source |
| BR-018 | Detail-mode key fields (Base/Sub-Base/Cat/SubCat) are display-only (DSPATR(PR)) | SGM537FM *IN40 conditioning | Confirmed from source |
| BR-019 | Cmd24 (Delete) is only available in detail mode (*IN40=1) on existing records | SGM537FM -- CF24 conditioned on *IN40 | Confirmed from source |
| BR-020 | Description field SGBBSD accepts up to 40 characters | SGMBSE PF definition | Confirmed from source |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Base number non-zero | BSENUM = 0 | MSG(1): "Course Base number is invalid!" -- return to SCRN1 |
| V-002 | Base record exists | CHAIN (Base,0,0,0) not found | MSG(1): same error |
| V-003 | Sub-Base record exists (if SubBase > 0) | CHAIN (Base,SubBase,0,0) not found | MSG(2): "Sub-Base number is invalid!" |
| V-004 | Category record exists (if Cat > 0) | CHAIN (Base,SubBase,Cat,0) not found | MSG(3): "Category number is invalid!" |
| V-005 | Sub-Category record exists (if SubCat > 0) | CHAIN full key not found | MSG(4): "Sub-Category number is invalid!" |
| V-006 | Finance Account exists in GLMAJR (if entered) | CHAIN GLMAJR not found | MSG(5): "Finance Major Account not valid, please check!" |
| V-007 | Finance Account not blank (Base-level only) | Base-level + FINCOD = 0 | MSG(6): "Finance Major Account cannot be blank!" |
| V-008 | Status code valid (via TBLF04) | TBLF04 returns invalid | Status description blank (no blocking error from SGM537 itself) |
| V-009 | Short name default | SGBSNM blank | Auto-filled from first 8 characters of SGBBSD |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Course Base Classification | Four-level hierarchy node (Base/Sub-Base/Category/Sub-Category) | SGBNUM, SGBSBS, SGBCAT, SGBSCT, SGBBSD, SGBSNM, SGBSTS, SGBMAJ, audit fields | SGMBSE | Full CRUD; hierarchy validation; audit trail |
| School User | Registered system user with access level | SCHNUM, SCHNAM | SCHUSR | Auth via SGM580; audit trail name resolution |
| Finance Major Account | GL account for classification financial reporting | GLMAC1, GLMNAM | GLMAJR | Finance account validation on save |
| Reference Table Entry | Status code lookup values | TBLNAM='SGBSTS', TBLVAL, TBLDSC | TBLFLD | Status code popup (TBLF03) and validation (TBLF04) |
| System Control | Screen header data | CTLCTR, CTLSCR | MENUCTL | Screen header display on SCRN1 and SCRN2 |

---

## 11. Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMBSE | PF (UNIQUE 4-part key) | Yes | Yes (EXCPT ADDREC) | Yes (UPDATR) | Yes (DELET) | Course Base Master -- central data store |
| SCHUSR | PF (UNIQUE key: SCHNUM) | Yes | No | No | No | School User -- auth (via SGM580) + audit name display |
| MENUCTL | PF (no key) | Yes | No | No | No | System control -- screen header data |
| GLMAJR | PF (UNIQUE key: GLMAC1) | Yes | No | No | No | GL Major Accounts -- finance account validation |
| TBLFLD | PF (UNIQUE key: TBLNAM+TBLVAL) | Yes (via TBLF03/04) | No | No | No | Reference table -- status code validation |
| WRKBSE | PF | Yes (via SGM542) | Yes (via SGM542) | No | No | Multi-select work file for selective print |

### 11.1 SGMBSE -- Course Base Master File (Key Fields)

| Field | Type | Length | Key | Description |
|---|---|---|---|---|
| SGBNUM | Numeric | 3,0 | PK1 | Course Base Number |
| SGBSBS | Numeric | 3,0 | PK2 | Sub-Base Number |
| SGBCAT | Numeric | 3,0 | PK3 | Category Number |
| SGBSCT | Numeric | 3,0 | PK4 | Sub-Category Number |
| SGBBSD | Character | 40 | -- | Course Base Description |
| SGBSNM | Character | 8 | -- | Short Name (auto-fill from SGBBSD if blank) |
| SGBSTS | Character | 1 | -- | Status Code (validated against TBLFLD partition SGBSTS) |
| SGBMAJ | Numeric | 4,0 | -- | Finance Major Account (FK to GLMAJR.GLMAC1) |
| SGBCDT | Numeric | 8,0 | -- | Created Date (YYYYMMDD) |
| SGBCTI | Numeric | 6,0 | -- | Created Time (HHMMSS) |
| SGBCID | Numeric | 5,0 | -- | Created By (FK to SCHUSR.SCHNUM) |
| SGBUDT | Numeric | 8,0 | -- | Updated Date (YYYYMMDD) |
| SGBUTI | Numeric | 6,0 | -- | Updated Time (HHMMSS) |
| SGBUID | Numeric | 5,0 | -- | Updated By (FK to SCHUSR.SCHNUM) |

### 11.2 ERD Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig4_erd.jpg`
> Description: Entity relationship diagram for SGMBSE and its related files -- SCHUSR,
> TBLFLD, GLMAJR, MENUCTL -- with business field names.

![Figure 4 -- SGM537 Entity Relationship Diagram](diagrams/fig4_erd.jpg)

**Figure 4:** SGM537 Entity Relationship Diagram

---

## 12. Data Flow

### 12.1 Course Base Maintenance Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | IBM i user profile | SGM537CL | User ID (&ASUSR) retrieved via RTVUSRPRF |
| 2 | SGM537CL | SGM580 | PARM: user ID, MINLVL=1, program name 'SGM537' |
| 3 | SGM580 | SGM537CL | CANCOD ('OK' or not), &INNBR (user internal number), &USRLVL |
| 4 | SGM537CL | SGM537 | PARM: &INNBR (school user internal number) |
| 5 | MENUCTL | SGM537 | CTLCTR (centred system name), CTLSCR (screen title) |
| 6 | DATE10 | SGM537 | SCDATE (current date, YYYYMMDD format) |
| 7 | SCRN1 (user input) | SGM537 | BSENUM, SBSNUM, CATNUM, SCTNUM (hierarchy keys) |
| 8 | SGMBSE | SGM537 | Full record fields for display in detail mode |
| 9 | SGM537 | SGMBSE | New/updated record (EXCPT ADDREC, UPDATR, DELET) |
| 10 | GLMAJR | SGM537 | Account name (GLMNAM) for display alongside FINCOD |
| 11 | SGM537 | SCHUSR | Chain on user number to get display name for audit trail |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Course Base File Maintenance Screen (SGM537FM)

**DDS Record Format:** SCRN1 | **Screen Size:** 24 x 80 DS3

| Row | Col | Field | Type | I/O | Description |
|---|---|---|---|---|---|
| 1 | 2 | (literal) | -- | O | 'SGM537-1' (program ID) |
| 1 | 19 | CTLCTR | 40A | O | School system name (centred, from MENUCTL) |
| 1 | 65 | (literal) | -- | O | 'Date:' |
| 1 | 71 | SCDATE | 8Y,0 | O | Current date, formatted DD/MM/YYYY |
| 2 | 19 | (literal) | -- | O | 'Course Base File Maintenance' (screen title) |
| 2 | 71 | TIME | -- | O | Current time |
| 4 | 12 | (literal) | -- | O | 'Course Base Number....:' |
| 4 | 35 | BSENUM (SGBNUM) | Numeric | B | Course Base Number entry; protected in detail mode (*IN40) |
| 4 | 39 | NAME1 | 40A | O | Base description name (from SGM538) |
| 5 | 12 | (literal) | -- | O | 'Sub-Base Number.......:' |
| 5 | 35 | SBSNUM (SGBSBS) | Numeric | B | Sub-Base Number entry |
| 5 | 39 | NAME2 | 40A | O | Sub-Base description name |
| 7 | 12 | (literal) | -- | O | 'Category Number.......:' |
| 7 | 35 | CATNUM (SGBCAT) | Numeric | B | Category Number entry |
| 7 | 39 | NAME3 | 40A | O | Category description name |
| 8 | 12 | (literal) | -- | O | 'Sub-Category Number..:' |
| 8 | 35 | SCTNUM (SGBSCT) | Numeric | B | Sub-Category Number entry |
| 8 | 39 | NAME4 | 40A | O | Sub-Category description name |
| 10 | 3 | TITLE | 20A | O | Level title shown in detail mode (*IN40) |
| 10 | 24 | SGBBSD | 40A | B | Description field (yellow, editable in detail mode) |
| 10 | 65 | SGBSNM | 8A | B | Short Name (yellow, editable in detail mode) |
| 12 | 35 | BSESTS | 1A | B | Status Code (shown in detail mode; '?' triggers TBLF03 popup) |
| 12 | 37 | (literal '?') | -- | O | Hint indicator for status lookup |
| 12 | 39 | BASDSC | 15A | O | Status description (from TBLF03/04) |
| 13 | 35 | FINCOD | 4Y,0 | B | Finance Major Account code |
| 13 | 40 | DSC | 30A | O | Finance account name (from GLMAJR via GL0083) |
| 15-19 | 35 | Audit fields | Mixed | O | CREUSR/CRENAM/CREDTE/CRETIM, UPDUSR/UPDNAM/UPDDTE/UPDTIM |
| 20 | 10 | ERROR | 60A | O | Error message field (red, blinking) |
| 21 | 2 | CTLSCR | 78A | O | Screen footer (from MENUCTL) |

#### SCRN1 Function Keys

| Key | Indicator | Function | Condition |
|---|---|---|---|
| CF01 | *IN01 | Return / Exit / Cancel | Always available |
| CF02 | *IN02 | (unused in key-entry mode) | Only in detail mode (*IN40) |
| CF03 | *IN03 | Course Base Search popup (SGM539) | Only in key-entry mode (N40) |
| CF04 | *IN04 | Finance Major Account search (GL0083) | Only in detail mode (*IN40) |
| CF05 | *IN05 | Print File / Print Prompt (SCRN2) | Only in key-entry mode (N40) |
| CF07 | *IN07 | Accept / Save record | Available in both modes |
| CF08 | *IN08 | (reserved) | Only in detail mode (*IN40) |
| CF24 | *IN24 | Delete record | Only in detail mode (*IN40) on existing record |
| ROLLUP | *IN88 | Page forward through SGMBSE | Only in key-entry mode (*IN41=1) |
| ROLLDOWN | *IN89 | Page backward through SGMBSE | Only in key-entry mode (*IN41=1) |

#### SCRN1 Indicators

| Indicator | Meaning |
|---|---|
| *IN40 | Detail/edit mode active (1=detail, 0=key-entry) |
| *IN41 | Roll keys enabled (set when *IN40=0) |
| *IN31 | Base level active (shown when Base>0) |
| *IN32 | Sub-Base level active |
| *IN33 | Category level active |
| *IN34 | Sub-Category level active |
| *IN21 | Error condition on BSENUM (highlight field) |
| *IN22 | Error condition on status (BSESTS) |
| *IN23 | Error condition on BSESTS (PC/RI) |
| *IN24 | Error condition on FINCOD |
| *IN60 | New record flag (skeleton not yet saved by user) |
| *IN99 | Record not found on CHAIN (EOF/NF indicator) |
| *IN55 | End of file on READ/READP |

### 13.2 SCRN2 -- Print Prompt Screen (SGM537FM)

**DDS Record Format:** SCRN2 | **Screen Size:** 24 x 80 DS3

| Row | Col | Field/Literal | Description |
|---|---|---|---|
| 1 | 2 | (literal 'SGM537-2') | Program identifier |
| 1 | 18 | CTLCTR | School system name (from MENUCTL) |
| 1 | 65-70 | 'Date:' + SCDATE | Current date |
| 2 | 18 | (literal) | 'Course Base File Maintenance' |
| 8 | 10 | (literal) | 'Enter To Print entire file or Cmd05 to selection Course Base' |
| 14 | 21 | (literal) | 'Job will be submitted to batch.' (blinking, pink) |
| 21 | 2 | CTLSCR | Screen footer from MENUCTL |
| 22 | 2 | (literal) | 'Cmd 01 = Return' |

---

## 14. Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Course Base Master Report (full listing) | Enter on SCRN2 | SGM540 (batch, via SBMPGM) | All SGMBSE records with descriptions, status codes, finance accounts |
| Course Base Selective Listing | CF05 on SCRN2 | SGM542 (interactive multi-select subfile) | User-selected SGMBSE records only |

---

## 15. External Interfaces

### 15.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Parameters | Availability |
|---|---|---|---|---|
| SGM580 | SGM537CL | School User authentication | 'SCH', user ID, MINLVL=1, &INNBR, &USRLVL, 'SGM537', &CANCOD, &STRNUM, &SPELVL | Available (BIBASSRC/SCSRC) |
| SGM537 | SGM537CL | Main maintenance program | &INNBR (school user internal number) | Available (BIBASSRC/SCSRC) |
| SGM538 | SGM537 | Retrieve hierarchy descriptions | 4-part key; returns NAME1-NAME4 | Available (BIBASSRC/SCSRC) |
| SGM539 | SGM537 | Course Base name search popup | Returns selected key | Available (BIBASSRC/SCSRC) |
| SGM540 | SGM537 (via SBMPGM) | Batch print -- full Course Base listing | Submitted as batch job | Available (BIBASSRC/SCSRC) |
| SGM542 | SGM537 | Multi-select subfile for selective print | Work file WRKBSE | Available (BIBASSRC/SCSRC) |
| DATE10 | SGM537 | Retrieve current date with century | Returns 8-digit date YYYYMMDD | Not found in BIBASSRC/SCSRC (CTLSRC) |
| DAT507 | SGM537 | Date format conversion (YMD/DMY) | Input date, format code; returns formatted date | Not found in BIBASSRC/SCSRC (CTLSRC) |
| TBLF03 | SGM537 | Status code lookup popup (TBLFLD) | Partition name 'SGBSTS'; returns selected code | Available (BIBASSRC/MMSRC) |
| TBLF04 | SGM537 | Status code validation | Partition + code; returns description | Available (BIBASSRC/MMSRC) |
| GL0083 | SGM537 | Finance Major Account search popup | Returns selected account code | Not found in BIBASSRC |
| SBMPGM | SGM537 | Batch job submission utility | Job name, program, parameters | Not found in BIBASSRC (CTLSRC) |
| MSGJOBQ | SGM537 | Batch job notification message | Job queue, message text | Not found in BIBASSRC (CTLSRC) |

### 15.2 Display Files

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM537FM | SGM537 | SCRN1 (maintenance), SCRN2 (print prompt) | Main user interface |

---

## 16. Error Handling

No MONITOR blocks or MONMSG handlers are present in SGM537CL, SGM537, or SGM537FM source
code. Error handling is performed exclusively via inline indicator checks (*IN99 for CHAIN
not-found, *IN55 for READ end-of-file) and direct ERROR field display on screen.

The six error messages embedded in the RPG source (MSG array) are the only system-generated
user-facing error texts confirmed from source:

| ID | Message Text | Trigger Condition |
|---|---|---|
| MSG(1) | "Course Base number is invalid!" | Base number zero or CHAIN (Base,0,0,0) not found |
| MSG(2) | "Sub-Base number is invalid!" | CHAIN (Base,SubBase,0,0) not found |
| MSG(3) | "Category number is invalid!" | CHAIN (Base,SubBase,Cat,0) not found |
| MSG(4) | "Sub-Category number is invalid!" | CHAIN full 4-part key not found (defined but not currently triggered per source) |
| MSG(5) | "Finance Major Account not valid, please check!" | CHAIN GLMAJR not found |
| MSG(6) | "Finance Major Account cannot be blank!" | Base-level record, FINCOD = 0 |

---

## 17. Security

| Security Check | Mechanism | Description |
|---|---|---|
| School User authentication | SGM537CL calls SGM580 with MINLVL=1 | User must be a registered School User with access level >= 1. If not, program exits silently before SCRN1 appears. |
| Access level minimum | MINLVL=1 hardcoded in SGM537CL | The required minimum access level is a fixed compile-time constant in SGM537CL. It cannot be changed without a source code modification. |
| No field-level security | None identified | Any authenticated user can create, update, or delete any Course Base record including top-level Base records with Finance Major Account assignments. No supervisor-level override check is present. |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig3_call_hierarchy.jpg`
> Description: SGM537 program call hierarchy from SGM537CL through all callee programs.

![Figure 3 -- SGM537 Program Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

**Figure 3:** SGM537 Program Call Hierarchy

### Call Hierarchy Table

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (YMACA1) | User | SGM537CL |
| 1 | SGM537CL | Menu | SGM580, SGM537 |
| 2 | SGM580 | SGM537CL | (internal -- auth against SCHUSR) |
| 2 | SGM537 | SGM537CL | SGM538, SGM539, TBLF03, TBLF04, GL0083, DATE10, DAT507, SGM540 (via SBMPGM), SGM542, SBMPGM, MSGJOBQ |
| 3 | SGM538 | SGM537 | (internal -- reads SGMBSE) |
| 3 | SGM539 | SGM537 | (internal -- search subfile) |
| 3 | TBLF03 | SGM537 | (internal -- status popup, reads TBLFLD) |
| 3 | TBLF04 | SGM537 | (internal -- status validation, reads TBLFLD) |
| 3 | GL0083 | SGM537 | (external -- not in BIBASSRC) |
| 3 | DATE10 | SGM537 | (external -- not in SCSRC) |
| 3 | DAT507 | SGM537 | (external -- not in SCSRC) |
| 3 | SGM540 | SGM537 (via SBMPGM) | (batch print) |
| 3 | SGM542 | SGM537 | (multi-select subfile) |
| 3 | SBMPGM | SGM537 | (external -- batch submitter) |
| 3 | MSGJOBQ | SGM537 | (external -- batch notification) |

---

## 19. Component Dependency Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig2_component_graph.jpg`
> Description: SGM537 component dependency graph showing all programs and files,
> grouped by layer (presentation, business logic, data access).

![Figure 2 -- SGM537 Component Dependency Graph](diagrams/fig2_component_graph.jpg)

**Figure 2:** SGM537 Component Dependency Graph

| Component | Depends On |
|---|---|
| SGM537CL | SGM580, SGM537 |
| SGM537 | SGM537FM, SGMBSE, SCHUSR, MENUCTL, GLMAJR, SGM538, SGM539, TBLF03, TBLF04, GL0083, DATE10, DAT507, SGM540, SGM542, SBMPGM, MSGJOBQ |
| SGM538 | SGMBSE |
| SGM539 | SGM537FM (via own FM), SGMBSE |
| SGM540 | SGMBSE (batch report) |
| SGM542 | SGMBSE, WRKBSE |
| SGM580 | SCHUSR, SCHPAL |

---

## 20. Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation Layer | SGM537FM (SCRN1, SCRN2), SGM539FM, SGM542FM | All user-facing 5250 screens; colour-coded field display; command key routing |
| Business Logic Layer | SGM537 (mainline, PRINT, GETDSC subroutines), SGM537CL | Hierarchical validation, record state management, print routing, auth gating |
| Validation Layer | SGM537 inline validation, TBLF03, TBLF04, GL0083 | Finance account existence check, status code validation, hierarchy parent checks |
| Data Access Layer | SGM537 F-specs (CHAIN, READ, UPDATR, DELET, EXCPT), SGM538, DATE10, DAT507 | Direct file I/O operations against SGMBSE, SCHUSR, MENUCTL, GLMAJR, TBLFLD |
| Database Layer | SGMBSE, SCHUSR, MENUCTL, GLMAJR, TBLFLD, WRKBSE | Physical files; UNIQUE constraints on SGMBSE and SCHUSR; application-enforced FK |

---

## 21. Diagram Index

| Figure | File | Section | Type | Description |
|---|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5. Process Flow | Flowchart TD | SGM537 main process flow -- auth through key entry, validation, edit, save |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 19. Component Dependency | Graph LR | Component dependency graph -- programs and files |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 18. Program Call Hierarchy | Flowchart TD | Program call hierarchy from menu through all callee programs |
| Figure 4 | `diagrams\fig4_erd.jpg` | 11. Database Analysis | ERD | Entity relationship diagram -- SGMBSE and related files |

---

## 22. Technical Observations

### 22.1 Code Complexity

| Metric | Value | Assessment |
|---|---|---|
| Total source lines | 504 (RPG) + 31 (CL) + 165 (DDS) = 700 | Medium complexity |
| Subroutines | 7 confirmed in SGM537 | Well-structured for OPM RPG |
| External program calls | 13 unique programs called | High coupling to external utilities |
| Indicators used | ~20 (*IN21-24, *IN31-34, *IN40, *IN41, *IN55, *IN60, *IN88-89, *IN99, *INLR) | Typical OPM RPG indicator density |
| Hard-coded constants | MINLVL=1 in SGM537CL; 'SGBSTS' partition name; 'SCH' user group code | Low -- 3 identified |
| Missing dependencies | 5 external programs (DATE10, DAT507, GL0083, SBMPGM, MSGJOBQ) | Medium migration risk |

### 22.2 Notable Patterns

1. **Two-pass display pattern:** SGM537 uses a two-phase screen design -- the first EXFMT
   display is in key-entry mode (fields unprotected), and after validation and record lookup,
   the same SCRN1 is redisplayed in detail-edit mode (indicator *IN40=1 protects the key
   fields and reveals the detail fields). This is a classic OPM RPG screen pattern.

2. **EXCPT ADD then re-CHAIN:** When a new record key is entered, the program creates a
   skeleton record immediately via EXCPT ADDREC, then chains back to retrieve it for display.
   This allows the subsequent UPDATR (update) path to work uniformly for both new and
   existing records. The new-record indicator *IN60 is used to handle the cancel (delete)
   case.

3. **Indicator-driven hierarchy depth:** The four indicators *IN31-*IN34 are used as a 4-bit
   display mask driven by MOVEA operations. The screen uses conditioned DSATTRs (PC/PR) to
   show/hide fields based on which hierarchy level is active.

4. **CABEQ early-exit pattern:** Parent-level validation uses CABEQ (compare and branch
   equal) to jump directly to START if a required parent is zero, avoiding nested IF/END
   structures -- a typical early RPG IV fixed-format style.

5. **MSG and AR arrays:** Error messages and titles are stored in hard-coded compile-time
   arrays (MSG, AR) embedded in the source after the `**` delimiter. This is a fixed-format
   RPG pattern for inline constant data.

### 22.3 Missing Documentation

The following external dependencies are referenced in the source but source code was not
available in BIBASSRC/SCSRC or BIBASSRC/MMSRC:

- **DATE10** -- system date program (available in BIBASSRC/CTLSRC)
- **DAT507** -- date format converter (available in BIBASSRC/CTLSRC)
- **GL0083** -- finance major search popup (not found in BIBASSRC)
- **SBMPGM** -- batch job submitter (available in BIBASSRC/CTLSRC)
- **MSGJOBQ** -- batch message notification (available in BIBASSRC/CTLSRC)

The TBLFLD table content (valid values for partition 'SGBSTS') is a data dependency that
could not be determined from source code alone.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| SGMBSE | PF (UNIQUE 4-part key) | Available | SGM537, SGM538, SGM540, SGM542 | Course Base Master File |
| SCHUSR | PF (UNIQUE key: SCHNUM) | Available | SGM537, SGM580 | School User Master |
| MENUCTL | PF (no key) | Available (CTLSRC) | SGM537 | System control data |
| GLMAJR | PF (UNIQUE key: GLMAC1) | Available (FASRC) | SGM537 | GL Major Accounts |
| TBLFLD | PF (UNIQUE key: TBLNAM+TBLVAL) | Available (MMSRC) | SGM537 (via TBLF03/04) | Reference table |
| WRKBSE | PF | Available | SGM542 | Multi-select work file |
| SCHPAL | PF | Available | SGM580 | School Program Access Level |
| INVDPT | PF | Available (MMSRC) | SGM537FM (REF) | DDS reference file |

### A.2 Programs

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| SGM580 | RPG | Available | SGM537CL | School User auth |
| SGM537 | RPG | Available | SGM537CL | Main program |
| SGM538 | RPG | Available | SGM537 | Description retrieval |
| SGM539 | RPG | Available | SGM537 | Search popup |
| SGM540 | RPG | Available | SGM537 (batch) | Batch print |
| SGM542 | RPG | Available | SGM537 | Multi-select print |
| DATE10 | RPG | Available (CTLSRC) | SGM537 | System date utility |
| DAT507 | RPG | Available (CTLSRC) | SGM537 | Date format conversion |
| TBLF03 | RPG | Available (MMSRC) | SGM537 | Status lookup popup |
| TBLF04 | RPG | Available (MMSRC) | SGM537 | Status validation |
| GL0083 | RPG | Not found in BIBASSRC | SGM537 | Finance account search popup |
| SBMPGM | CLP | Available (CTLSRC) | SGM537 | Batch job submission |
| MSGJOBQ | RPG | Available (CTLSRC) | SGM537 | Batch job notification |

### A.3 Display Files

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| SGM537FM | DSPF | Available | SGM537 | Main display file (SCRN1, SCRN2) |
| SGM539FM | DSPF | Available | SGM539 | Search popup display file |
| SGM542FM | DSPF | Available | SGM542 | Multi-select display file |

### A.4 Printer Files

| Object | Type | Available | Referenced By | Notes |
|---|---|---|---|---|
| (none confirmed) | -- | -- | -- | SGM540 uses an unconfirmed printer file |

### A.5 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 8 | 8 | 0 |
| Programs | 13 | 12 | 1 (GL0083) |
| Display Files | 3 | 3 | 0 |
| Printer Files | 1 | Unknown | Unknown |
| **Total** | **25** | **24** | **1** |

---

## Appendix B: Source Code Listing

Source code for all retrieved members is catalogued below. Full verbatim source for each
member is available on request from BIBASSRC on the live AS/400 system. Source was
retrieved live via IBM i Developer mode (search_qsys + read_member) from BIBASSRC/SCSRC.

### B.1 Source File Index

| Section | File | Lines | Type | Library |
|---|---|---|---|---|
| B.1 | SGM537CL | 31 | CLP | BIBASSRC/SCSRC |
| B.2 | SGM537 | 504 | RPG OPM | BIBASSRC/SCSRC |
| B.3 | SGM537FM | 165 | DDS DSPF | BIBASSRC/SCSRC |
| B.4 | SGMBSE | 24 | DDS PF | BIBASSRC/SCSRC |
| B.5 | SGM538 | -- | RPG OPM | BIBASSRC/SCSRC |
| B.6 | SGM539 | -- | RPG OPM | BIBASSRC/SCSRC |
| B.7 | SGM540 | -- | RPG OPM | BIBASSRC/SCSRC |
| B.8 | SGM542 | -- | RPG OPM | BIBASSRC/SCSRC |
| B.9 | SGM580 | 149 | RPG OPM | BIBASSRC/SCSRC |

> **Note:** Full verbatim source code is available via live read from BIBASSRC/SCSRC using
> `read_member`. This document intentionally omits the raw source to keep the file size
> manageable. Retrieve source on demand using the IBM i Developer mode tools.

---

## Appendix C: Prompt Version History

| Version | Date | Changes |
|---|---|---|
| 1.0 | -- | Initial prompt with 22 sections |
| 2.0 | 2026-07-02 | Added: dependency analysis workflow, source code embedding requirements, professional formatting specs, multi-file merging guidance |
| 2.1 | 2026-07-16 | Added: Appendix D -- Program Call Matrix |
| 2.2 | December 2026 | MD format with diagram placeholders -- diagrams stored as separate .jpg files in diagrams\ folder |

---

## Appendix D: Program Call Matrix

### D.1 SGM537CL (2 called programs)

| # | Called Program |
|---|---|
| 1 | SGM580 |
| 2 | SGM537 |

### D.2 SGM537 (11 called programs)

| # | Called Program |
|---|---|
| 1 | SGM538 |
| 2 | SGM539 |
| 3 | TBLF03 |
| 4 | TBLF04 |
| 5 | GL0083 |
| 6 | DATE10 |
| 7 | DAT507 |
| 8 | SGM540 (via SBMPGM) |
| 9 | SGM542 |
| 10 | SBMPGM |
| 11 | MSGJOBQ |

### D.3 SGM580 (1 called program)

| # | Called Program |
|---|---|
| 1 | SCHUSR (file access -- not a program call) |

### D.4 SGM539 (2 called programs)

| # | Called Program |
|---|---|
| 1 | DATE10 |
| 2 | DAT507 |

### D.5 SGM542 (2 called programs)

| # | Called Program |
|---|---|
| 1 | DATE10 |
| 2 | DAT507 |

### D.6 Summary Statistics

| Caller | Called Count |
|---|---|
| SGM537CL | 2 |
| SGM537 | 11 |
| SGM580 | 0 (file access only) |
| SGM539 | 2 |
| SGM542 | 2 |
| **Total unique called** | **13** |

---

*End of SGM537 Complete Functional Specification (MD format)*
*Source: BIBASSRC/SCSRC -- retrieved live from AS/400*
*Diagrams saved separately in `diagrams\` folder -- see Diagram Index (Section 21)*
