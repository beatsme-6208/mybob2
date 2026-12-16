# SGM534 -- Opening Hours Header Maintenance
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Opening Hours Administration
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are saved separately in the `diagrams\` folder. Each section below
contains a placeholder showing exactly where each diagram should be inserted.

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5. Process Flow | SGM534 main process flow |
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

SGM534CL/SGM534 is the Opening Hours Header Maintenance module for the Yamaha Music (Asia)
AS/400 (JDA) School Administration System. It provides interactive maintenance of the SGMOPH
Opening Hours Header file, which defines named sets of opening hour schedules for use across
School Operation Hour records. The module supports creating, editing, and deleting opening
hour header records (a header code plus description), cascade-deleting associated detail
records from SGMOPD when a header is removed, enforcing a referential guard against deletion
when the header code is in use by SGMOPN (School Operation Hours), browsing header records by
roll keys, launching the detail maintenance program SGM535 from within, and submitting a
print listing to batch. It is a two-screen module: SCRN1 is the header code entry screen,
SCRN2 is the header detail (description + audit trail) screen.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SGM534CL | CLP | 31 | BIBASSRC/SCSRC | CL controller -- authentication and program launch |
| SGM534 | RPG OPM | 244 | BIBASSRC/SCSRC | Main header maintenance program |
| SGM534FM | DDS DSPF | 110 | BIBASSRC/SCSRC | Display file (SCRN1 code entry + SCRN2 detail) |
| SGMOPH | DDS PF | 11 | BIBASSRC/SCSRC | Opening Hours Header (key: SOPCOD 3A) |
| SGMOPD | DDS PF | 10 | BIBASSRC/SCSRC | Opening Hours Detail (key: SOPCOD + SOPDAY + SOPSTI) |
| SGMOPN | DDS PF | 15 | BIBASSRC/SCSRC | School Operation Hour Master (guard reference only) |
| SCHUSR | DDS PF | 12 | BIBASSRC/SCSRC | School User Master (audit name resolution) |

### 1.2 Scope

This document covers all source members for the SGM534 family and its full call tree,
including callee programs SGM535 (detail maintenance), SGM547 (search popup), SGM536 (batch
report), SGM580 (auth), DATE10 and DAT507 (date utilities), SBMPGM (batch submission). External
dependencies (DATE10, DAT507, DEV500, SBMPGM) are catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 SGM534CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SGM534CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Retrieves the AS/400 user profile, calls SGM580 for School User authentication, and passes the authenticated user number to SGM534 |
| Entry Parameters | None (retrieves user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SGM534 (main program) |
| Auth Check | SGM580 called with MINLVL=1; if CANCOD not 'OK', program exits without calling SGM534 |

### 2.2 SGM534 -- Opening Hours Header Maintenance RPG

| Attribute | Value |
|---|---|
| Program Name | SGM534 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 244 |
| Purpose | Provides create/read/update/delete maintenance of SGMOPH header records via SCRN1/SCRN2; enforces delete guard against SGMOPN; cascade-deletes SGMOPD details on header delete |
| Entry Parameters | 1 -- school user internal number (&INNBR from SGM534CL) |
| Subroutines | PRINT (batch report submission), INITS2 (initialise SCRN2 variables) |
| Files Accessed | SGMOPH (R/W/U/D), SGMOPD (D -- cascade delete), SGMOPN (R -- delete guard), SCHUSR (R -- audit names), MENUCTL (R -- screen header) |
| External Calls | DATE10, DAT507, SGM535 (detail), SGM547 (search popup), SGM536 (batch print via SBMPGM) |

### 2.3 SGM534FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SGM534FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 110 |
| Record Formats | SCRN1 (header code entry, 24x80 DS3), SCRN2 (header detail + audit, 24x80 DS3) |
| Screen Title | 'Opening Hours Header Maintenance' (SCRN1), 'Opening Hour Header Maintenance' (SCRN2) |
| Last Modified | 2000-12-29 by TAYLH (from TS comment in SGM534FM) |

---

## 3. Functional Specification

### 3.1 SGM534CL -- User Authentication and Program Launch

| Field | Description |
|---|---|
| Function Name | SGM534CL -- Controller |
| Description | Authenticates the user as a registered School User and launches SGM534 |
| Trigger | Called from menu option |
| Inputs | None -- user profile retrieved via RTVUSRPRF |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 with PARM('SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SGM534', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL SGM534 PARM(&INNBR). |
| Outputs | Launches SGM534 with school user internal number |
| Programs Called | SGM580 (auth), SGM534 (main) |
| Error Conditions | If CANCOD not 'OK', program exits silently with no message to user |

### 3.2 SGM534 -- Mainline Processing (Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Opens MENUCTL, retrieves system date, then enters the main SCRN1 display loop |
| Trigger | Called by SGM534CL with school user internal number |
| Inputs | INNUMB (5,0) -- school user internal number |
| Processing | 1. CHAIN MENUCTL key=1 to get system name (CTLCTR, CTLSCR). 2. CALL DATE10 to get current date (SCDATE). 3. TIME to get TTIME. 4. Display SCRN1. 5. Enter main command key routing loop. |
| Files Used | MENUCTL (chain), SGMOPH (read/write/update/delete), SGMOPD (delete), SGMOPN (read -- guard), SCHUSR (chain -- audit names) |
| Programs Called | DATE10 |

### 3.3 SGM534 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which command key the user pressed on SCRN1 |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | Indicators *IN(KA)=CF01, *IN(KC)=CF03, *IN(KD)=CF04, *IN(KE)=CF05, *IN(KG)=CF07, *IN88/*IN89 (Roll Up/Down) |
| Processing | CF01: EXIT (SETON LR). CF03: CALL SGM547 (search popup). CF04: Validate code, CALL SGM535. CF05: EXSR PRINT. Roll-Up (*IN88): READ SGMOPH forward with wrap at EOF. Roll-Down (*IN89): READP SGMOPH backward with wrap at BOF. Enter/CF07: validate WOPCOD not blank, then proceed to SCRN2 (SCR01 tag). |
| Programs Called | SGM547 (search popup, CF03), SGM535 (detail maintenance, CF04) |

### 3.4 SGM534 -- SCRN2 Display and Detail Processing

| Field | Description |
|---|---|
| Function Name | SCRN2 Processing |
| Description | Displays SGMOPH header detail (description + audit trail); handles accept, cancel, and delete |
| Trigger | WOPCOD validated on SCRN1 and SCR01 tag reached |
| Inputs | WOPCOD (3A) -- validated header code |
| Processing | 1. EXSR INITS2 (clear SCRN2 variables). 2. CHAIN SGMOPH with WOPCOD. If found: load WOPDSC, call DAT507 to format SOHUDT, load WOHUID/WOHUIT/WOHUTI, resolve SCHUSR for WOHUIT display name; set *IN51=0. If not found: *IN51=1 (new record). 3. EXFMT SCRN2. |
| Files Used | SGMOPH (chain/update/write/delete), SGMOPD (delete -- cascade), SGMOPN (read -- delete guard), SCHUSR (chain -- audit name) |
| Programs Called | DAT507 (date format conversion) |

### 3.5 SGM534 -- SCRN2 Accept and Save

| Field | Description |
|---|---|
| Function Name | Record Save |
| Description | Validates description field and saves the SGMOPH record (update or create) |
| Trigger | Enter pressed on SCRN2 (not CF01, not CF24) |
| Processing | 1. If CF01: if record was locked (*IN51=0, *IN99=0) UNLCK SGMOPH. GOTO START. 2. If CF24 Delete: check SGMOPN for SOPCOD match -- if found, error 04 ("Opening hour code exist in sch operation hour table"). Otherwise: CHAIN SGMOPH, DELET SGMOPH; SETLL/READE SGMOPD loop to cascade-delete all matching detail records. GOTO START. 3. Validate WOPDSC not blank -- if blank error 02. 4. CALL DAT507 to convert SCDATE DMY->YMD for SOHUDT. 5. If existing record (*IN51=0, *IN99=0): UPDATR SGMOPH. If new record (*IN51=1): also set creation fields (SOHCDT, SOHCTI, SOHCID) and WRITER SGMOPH. GOTO START. |
| Error Codes | ERR,2 (description blank), ERR,4 (code in use by SGMOPN) |
| Programs Called | DAT507 |

### 3.6 SGM534 Subroutine: PRINT

| Field | Description |
|---|---|
| Function Name | PRINT |
| Description | Submits SGM536 to batch via SBMPGM |
| Trigger | CF05 pressed on SCRN1 |
| Processing | CALL SBMPGM PARM('SGM536', PGNAME). Returns to SCRN1. |
| Programs Called | SBMPGM (batch submission utility), SGM536 (batch print program) |

### 3.7 SGM534 Subroutine: INITS2

| Field | Description |
|---|---|
| Function Name | INITS2 |
| Description | Clears all SCRN2 variables before each display |
| Trigger | Called at SCR01 tag before EXFMT SCRN2 |
| Processing | MOVEL *BLANK WOPDSC. Z-ADD 0 to all date/time/user fields: SOHCDT, SOHCTI, SOHCID, SOHUDT, SOHUTI, SOHUID. |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SGM534CL) | Verify user identity; gate entry | IBM i user profile | Authenticated user number; go/no-go | SGM580, SCHUSR |
| Screen Controller (SGM534 mainline) | Drive SCRN1/SCRN2 display loop; route command keys | User keystrokes, indicators | Screen display, subroutine calls | MENUCTL, DATE10 |
| Header Code Validator | Check WOPCOD not blank; chain SGMOPH | WOPCOD from SCRN1 | Record found/not-found; error messages | SGMOPH |
| Record Manager | Create, update, delete SGMOPH records; write audit trail | WOPDSC from SCRN2 | Updated SGMOPH records | SGMOPH, SCHUSR, DAT507 |
| Cascade Delete | Delete all SGMOPD detail records for header code | WOPCOD | SGMOPD records removed | SGMOPD |
| Delete Guard | Prevent header delete if SGMOPN uses the code | WOPCOD | Allow/block delete | SGMOPN |
| Print Router (PRINT) | Submit batch print of full SGMOPH listing | CF05 from SCRN1 | Batch job SGM536 submitted | SBMPGM |
| Search Popup | Interactive code-based search and selection | CF03 from SCRN1 | Selected SOPCOD returned to SCRN1 | SGM547 |
| Detail Launcher | Open SGM535 for detail time-slot maintenance | CF04 from SCRN1 | SGM535 called with validated WOPCOD | SGM535 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SGM534CL** retrieves the AS/400 user profile and calls SGM580 to validate the user as
   a School User with minimum access level 1. If validation fails (CANCOD not 'OK'), the
   program exits silently with no message.
2. On success, SGM534CL calls SGM534 passing the school user internal number.
3. **SGM534** chains MENUCTL for the system name, calls DATE10 for the current date and
   TIME for the current time.
4. The main screen (SCRN1) is displayed. WOPCOD entry field is presented on row 10.
5. **Command key routing on SCRN1:** Cmd01 exits; Cmd03 invokes the SGM547 search popup;
   Cmd04 validates the code and launches SGM535 (detail maintenance); Cmd05 invokes the
   PRINT subroutine (batch SGM536); Roll-Up/Down pages through SGMOPH records with wrap.
6. On Enter or Cmd07, WOPCOD is validated not blank. Processing jumps to SCR01 tag.
7. **INITS2** clears SCRN2 variables. SGMOPH is chained. If found, description and audit
   data are loaded; *IN51=0 (existing). If not found, *IN51=1 (new record).
8. **SCRN2** is displayed showing the description field and (for existing records) the last
   updated user, date, and time.
9. **On SCRN2:** Cmd01 cancels (unlocks record if it was locked). Cmd24 Delete: checks
   SGMOPN for in-use guard, then deletes SGMOPH and all SGMOPD cascade records. Enter/Cmd07:
   validates description not blank, formats date via DAT507, writes or updates SGMOPH.
10. Control returns to SCRN1 for the next operation.

---

### 5.2 Process Flow Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig1_process_flow.jpg`
> Description: SGM534 Opening Hours Header Maintenance main process flow -- authentication
> through SCRN1 key routing, SCRN2 detail entry, save/cancel/delete with SGMOPN guard and
> SGMOPD cascade delete.

![Figure 1 -- SGM534 Opening Hours Header Maintenance Process Flow](diagrams/fig1_process_flow.jpg)

**Figure 1:** SGM534 Opening Hours Header Maintenance -- Main Process Flow

---

## 6. Decision Logic

### 6.1 SCRN1 Code Entry Validation

| Condition | Action |
|---|---|
| WOPCOD blank on Enter/CF07 | ERR,1: "Opening hour code must be entered." -- *IN21=1, return to SCRN1 |
| WOPCOD blank on CF04 | ERR,1: same -- *IN21=1, return to SCRN1 |
| WOPCOD not blank on CF04 | CHAIN SGMOPH -- if not found ERR,3; if found CALL SGM535 |
| WOPCOD not blank on Enter/CF07 | Proceed to SCR01 (SCRN2) |

### 6.2 SGMOPH Record Create vs Update

| Condition | Action |
|---|---|
| CHAIN SGMOPH found | Load description and audit fields; set *IN51=0 (existing); lock record for update |
| CHAIN SGMOPH not found | Leave fields blank; set *IN51=1 (new record) |

### 6.3 Delete Logic

| Step | Condition | Action |
|---|---|---|
| 1 | Read SGMOPN sequentially from *LOVAL | Check if any SGMOPN record has SOPCOD = WOPCOD |
| 2 | If match found | ERR,4: "Opening hour code exist in sch operation hour table." -- block delete |
| 3 | If no match found | CHAIN SGMOPH, DELET SGMOPH |
| 4 | Cascade delete | SETLL SGMOPD with WOPCOD; READE loop deleting all matching SGMOPD records |

### 6.4 Save Logic (SCRN2 Enter)

| Condition | Action |
|---|---|
| WOPDSC blank | ERR,2: "Description must be entered." -- *IN22=1, return to SCRN2 |
| Existing record (*IN51=0, *IN99=0) | CALL DAT507 to format date; UPDATR SGMOPH (update only audit and description fields) |
| New record (*IN51=1) | CALL DAT507 twice (for created date and updated date); set all creation + update audit fields; WRITER SGMOPH |

### 6.5 Roll Navigation

| Key | Action |
|---|---|
| Roll-Up (*IN88) | READ SGMOPH forward; if EOF (*IN55=1) wrap: MOVEL *BLANKS WOPCOD, SETLL *LOVAL, READ from start |
| Roll-Down (*IN89) | READP SGMOPH backward; if BOF (*IN55=1) wrap: MOVEL *HIVAL WOPCOD, SETGT *HIVAL, READP from end |

---

## 7. State Transitions

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| SCRN1 code entry | (initial) | Program start; after any SCRN2 action; after search/detail return | Waiting for user input on SCRN1 |
| SCRN2 existing record | *IN51=0 | CHAIN SGMOPH found | SCRN2 with description and audit trail visible |
| SCRN2 new record | *IN51=1 | CHAIN SGMOPH not found | SCRN2 with blank description; no audit trail shown |
| Record locked | *IN99=0 (after chain) | CHAIN SGMOPH found | SGMOPH locked; must UNLCK on CF01 cancel |
| Search mode | n/a | CF03 from SCRN1 | SGM547 popup; returns selected SOPCOD |
| Detail mode | n/a | CF04 from SCRN1 (valid code) | SGM535 launched with WOPCOD |
| Program exit | *INLR=1 | CF01 on SCRN1 (top level) | Program ends |

---

## 8. Business Rules

| ID | Rule | Source | Date |
|---|---|---|---|
| BR-001 | User must be a registered School User with access level >= 1 | SGM534CL -- SGM580 call with MINLVL=1 | Confirmed from source |
| BR-002 | The minimum access level (1) is hardcoded in SGM534CL | SGM534CL -- MINLVL=1 literal | Confirmed from source |
| BR-003 | Opening Hour Code must not be blank before proceeding to SCRN2 | SGM534 -- WOPCOD blank check | Confirmed from source |
| BR-004 | Opening Hour Code is a 3-character alphanumeric identifier | SGMOPH.SOPCOD 3A PK | Confirmed from source |
| BR-005 | A header record can only be deleted if it is not referenced by any SGMOPN record | SGM534 -- SGMOPN read loop guard (03125 modification stamp December 2003) | Confirmed from source |
| BR-006 | Deleting a header cascades to delete all associated detail records in SGMOPD | SGM534 -- SETLL/READE SGMOPD loop on CF24 | Confirmed from source |
| BR-007 | Description (SOPDSC) is mandatory; cannot be blank on save | SGM534 -- WOPDSC blank check on SCRN2 | Confirmed from source |
| BR-008 | A new header record is created by WRITER SGMOPH; no skeleton/tentative write exists | SGM534 -- WRITER on *IN51=1 path | Confirmed from source |
| BR-009 | Update audit trail (updated by, date, time) is recorded on every save | SGM534 -- SOHUDT/SOHUTI/SOHUID always set before UPDATR/WRITER | Confirmed from source |
| BR-010 | Creation audit fields (SOHCDT/SOHCTI/SOHCID) are set only on the first save (new record) | SGM534 -- *IN51=1 branch | Confirmed from source |
| BR-011 | The last updated user display name is resolved from SCHUSR at SCRN2 load time | SGM534 -- CHAIN SCHUSR with SOHUID | Confirmed from source |
| BR-012 | Roll-Up on SCRN1 wraps from the last record to the first | SGM534 -- READ SGMOPH EOF: SETLL *LOVAL | Confirmed from source |
| BR-013 | Roll-Down on SCRN1 wraps from the first record to the last | SGM534 -- READP SGMOPH BOF: SETGT *HIVAL | Confirmed from source |
| BR-014 | The batch print (Cmd05) submits SGM536 to run in the background | SGM534 PRINT subroutine -- CALL SBMPGM | Confirmed from source |
| BR-015 | Cmd04 on SCRN1 launches the detail time-slot maintenance program SGM535 | SGM534 -- CF04 -> CALL SGM535 | Confirmed from source |
| BR-016 | Date fields are stored in YYYYMMDD numeric format; display requires DAT507 conversion | SGM534 -- CALL DAT507 YMD<->DMY on every read and write | Confirmed from source |
| BR-017 | A record lock is held on SGMOPH when SCRN2 is displayed with an existing record | SGM534 -- CHAIN SGMOPH with *A (auto-lock) in F-spec | Confirmed from source |
| BR-018 | The record lock is released on CF01 cancel only if the record was locked | SGM534 -- N51N99: UNLCK SGMOPH | Confirmed from source |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Opening hour code not blank (SCRN1 Enter/CF07) | WOPCOD = *BLANKS | ERR,1 "Opening hour code must be entered." |
| V-002 | Opening hour code not blank (SCRN1 CF04) | WOPCOD = *BLANKS | ERR,1 same |
| V-003 | Opening hour code exists in SGMOPH (CF04 path) | CHAIN SGMOPH not found | ERR,3 "Opening hour code is not valid." |
| V-004 | Description not blank (SCRN2 save) | WOPDSC = *BLANKS | ERR,2 "Description must be entered." |
| V-005 | Header not referenced by SGMOPN (delete guard) | SGMOPN SOPCOD = WOPCOD found | ERR,4 "Opening hour code exist in sch operation hour table." |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Opening Hours Header | Named schedule code and description | SOPCOD, SOPDSC, audit fields | SGMOPH | Full CRUD; guard check; cascade delete |
| Opening Hours Detail | Individual day/time/type slots for a header | SOPCOD, SOPDAY, SOPSTI, SOPETI, SOPTYP | SGMOPD | Cascade delete on header delete; maintained by SGM535 |
| School Operation Hour | Record linking a school's operational period to an opening hour code | SOPCOD (reference) | SGMOPN | Read-only delete guard |
| School User | Registered system user with access level | SCHNUM, SCHNAM | SCHUSR | Auth via SGM580; audit trail name resolution |
| System Control | Screen header data | CTLCTR, CTLSCR | MENUCTL | Screen header display on SCRN1 and SCRN2 |

---

## 11. Database Analysis

### 11.1 SGMOPH -- Opening Hours Header File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | Character 3 | PK | UNIQUE key; entered on SCRN1 |
| Description | SOPDSC | Character 40 | -- | Mandatory; entered and edited on SCRN2 |
| Created Date | SOHCDT | Numeric 8,0 | -- | YYYYMMDD; set on first WRITER only |
| Created Time | SOHCTI | Numeric 6,0 | -- | HHMMSS; set on first WRITER only |
| Created By | SOHCID | Numeric 5,0 | FK | References SCHUSR.SCHNUM |
| Updated Date | SOHUDT | Numeric 8,0 | -- | YYYYMMDD; updated on every save |
| Updated Time | SOHUTI | Numeric 6,0 | -- | HHMMSS; updated on every save |
| Updated By | SOHUID | Numeric 5,0 | FK | References SCHUSR.SCHNUM; displayed as name on SCRN2 |

### 11.2 SGMOPD -- Opening Hours Detail File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | Character 3 | PK1 | Links to SGMOPH header |
| Day Code | SOPDAY | Character 1 | PK2 | Day identifier; maintained by SGM535 |
| Start Time | SOPSTI | Numeric 4,0 | PK3 | HHMM format |
| End Time | SOPETI | Numeric 4,0 | -- | HHMM format |
| Opening Hour Type | SOPTYP | Character 1 | -- | Maintained by SGM535; validated against TBLFLD |

### 11.3 SGMOPN -- School Operation Hour Master (guard reference)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK1 | Identifies which school |
| Operation Start Date | STREDT | Numeric 8,0 | PK2 | YYYYMMDD |
| Operation End Date | STRNDT | Numeric 8,0 | -- | YYYYMMDD; optional |
| Opening Hour Code | SOPCOD | Character 3 | -- | FK reference to SGMOPH; presence blocks SGMOPH delete |
| Closing Hour Code | SCLCOD | Character 3 | -- | FK reference to SGMCLH |

---

### 11.4 ERD Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig4_erd.jpg`
> Description: Entity relationship diagram showing SGMOPH (central), its parent-child
> relationship to SGMOPD, the delete guard reference from SGMOPN, and the audit trail
> link to SCHUSR.

![Figure 4 -- SGM534 Entity Relationship Diagram](diagrams/fig4_erd.jpg)

**Figure 4:** SGM534 -- Entity Relationship Diagram

---

## 12. Data Flow

### 12.1 Opening Hours Header Maintenance Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i user profile | SGM580 auth check; MENUCTL chain; DATE10 call | Authenticated user number; screen header; current date |
| SCRN1 display | (none) | EXFMT SCRN1 -- display code entry field | WOPCOD from user |
| Code search (CF03) | (none initially) | CALL SGM547 -- user selects from popup | WOPCOD filled from search result |
| Detail launch (CF04) | WOPCOD | CHAIN SGMOPH to validate; CALL SGM535 | SGM535 runs for time-slot detail maintenance |
| Print (CF05) | (none) | CALL SBMPGM with 'SGM536' | SGM536 submitted as batch job |
| SCRN2 load | WOPCOD | CHAIN SGMOPH; DAT507 date format; CHAIN SCHUSR for name | WOPDSC, WOHUID, WOHUIT, VOHUDT |
| SCRN2 save | WOPDSC | Validate; DAT507 DMY->YMD; UPDATR or WRITER SGMOPH | Updated/created SGMOPH record |
| SCRN2 delete | WOPCOD | SGMOPN guard read; DELET SGMOPH; READE loop SGMOPD | SGMOPH and all SGMOPD records for code removed |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Opening Hours Header Code Entry (SGM534FM, record format: SCRN1)

**Screen identifier:** `SGM534-1` (column 3, row 1, WHITE)
**Title:** `Opening Hours Header Maintenance` (row 2, columns 18-62, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'SGM534-1' | Literal | Program identifier |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image, WHITE) |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, EDTWRD('  /  /    '), YELLOW |
| 2 | 18 | 'Opening Hours Header Maintenance' | Literal | Reverse Image WHITE |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 10 | 22 | 'Opening Hour Code:' | Literal | WHITE |
| 10 | 42 | WOPCOD (3A) | Input/Output | User entry; *IN21: Reverse Image + Position Cursor |
| 19 | 12 | ERROR (60A) | Output | Error message, BLINK + HIGHLIGHT |
| 21 | 3 | CTLSCR (78A) | Output | Screen footer from MENUCTL |
| 22 | 3 | 'Cmd 01 = Return' | Literal | WHITE |
| 22 | 37 | 'Cmd 04 = Mtd Details' | Literal | YELLOW |
| 22 | 62 | 'Cmd 05 = Print File' | Literal | WHITE |
| 23 | 3 | 'Cmd 03 = Search Opening Hr Code' | Literal | WHITE |
| 23 | 37 | 'Cmd 07 = Accept' | Literal | PINK |
| 23 | 62 | 'Roll keys to Page' | Literal | GREEN |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit program (SETON LR) |
| CF03 | KC | Search opening hour code popup (SGM547) |
| CF04 | KD | Launch detail maintenance (SGM535) |
| CF05 | KE | Print file (SBMPGM -> SGM536) |
| CF07 | KG | Accept (proceed to SCRN2) |
| ROLLUP | *IN88 | Page forward through SGMOPH records |
| ROLLDOWN | *IN89 | Page backward through SGMOPH records |

---

### 13.2 SCRN2 -- Opening Hours Header Detail (SGM534FM, record format: SCRN2)

**Screen identifier:** `SGM534-2` (column 3, row 1, WHITE)
**Title:** `Opening Hour Header Maintenance` (row 2, columns 18-62, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'SGM534-2' | Literal | Program identifier |
| 1 | 18 | CTLCTR (40A) | Output | System name centred |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, YELLOW |
| 2 | 18 | 'Opening Hour Header Maintenance' | Literal | Reverse Image WHITE |
| 7 | 8 | 'Opening Hour Code:' | Literal | WHITE |
| 7 | 28 | WOPCOD (3A) | Output | Display only on SCRN2 |
| 9 | 8 | 'Description......:' | Literal | WHITE |
| 9 | 28 | WOPDSC (40A) | Input/Output | Description field; *IN22: Reverse Image + PC |
| 12 | 8 | 'Last Updated By..:' | Literal | WHITE (N51 -- hidden for new records) |
| 12 | 28 | WOHUID (5Y,0) | Output | Updater user number (N51 -- hidden for new) |
| 12 | 40 | WOHUIT (30A) | Output | Updater user name from SCHUSR (N51, BLUE) |
| 13 | 8 | 'Last Updated Date:' | Literal | WHITE (N51) |
| 13 | 28 | VOHUDT (8Y,0) | Output | Formatted updated date (N51) |
| 13 | 40 | WOHUTI (6Y,0) | Output | Updated time (N51) |
| 21 | 12 | ERROR (60A) | Output | Error message, BLINK + HIGHLIGHT |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer from MENUCTL |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 34 | 'Cmd 07 = Accept' | Literal | PINK |
| 23 | 65 | 'Cmd 24 = Delete' | Literal | RED |

#### SCRN2 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Cancel; unlock SGMOPH if locked; return to SCRN1 |
| CF07 | KG | Accept/Save |
| CF24 | KY | Delete header + cascade delete SGMOPD (guarded by SGMOPN check) |

#### SCRN2 Indicators

| Indicator | Meaning |
|---|---|
| *IN51=1 | New record (CHAIN SGMOPH not found); hides audit trail fields |
| *IN51=0 | Existing record (CHAIN SGMOPH found); shows audit trail fields |
| *IN22=1 | Input error on WOPDSC -- Reverse Image + Position Cursor |

---

## 14. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Opening Hours Header Listing | SGM536 | Cmd05 on SCRN1 -> SBMPGM | Batch print | Full listing of all SGMOPH records. Submitted to batch job queue via SBMPGM. Report format defined in SGM536RP printer file. |

---

## 15. External Interfaces

### 15.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | SGM534CL | School User authentication gate (MINLVL=1) | Available (BIBASSRC/SCSRC) |
| DATE10 | SGM534 mainline | Retrieve current date with century (SCDATE) | Available (BIBASSRC/CTLSRC) |
| DAT507 | SGM534 (SCRN2 load and save) | Date format conversion YMD<->DMY | Available (BIBASSRC/CTLSRC) |
| SGM547 | SGM534 (CF03) | Opening Hours code search popup | Available (BIBASSRC/SCSRC) |
| SGM535 | SGM534 (CF04) | Opening Hours detail time-slot maintenance | Available (BIBASSRC/SCSRC) |
| SBMPGM | SGM534 (PRINT subroutine) | Batch job submission utility for SGM536 | Available (BIBASSRC/CTLSRC) |
| DEV500 | (not called by SGM534) | Record lock handler -- called by SGM535 | Missing (not in BIBASSRC) |

### 15.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SGM534FM | SGM534 | Main display file (SCRN1 + SCRN2) |
| SGM547FM | SGM547 | Search popup display file |
| SGM535FM | SGM535 | Detail time-slot maintenance display file |

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Opening hour code must be entered." | WOPCOD blank on SCRN1 Enter/CF04/CF07 | SCRN1 row 19, *IN21=1 |
| ERR,2 | "Description must be entered." | WOPDSC blank on SCRN2 save | SCRN2 row 21, *IN22=1 |
| ERR,3 | "Opening hour code is not valid." | CHAIN SGMOPH not found on CF04 path | SCRN1 row 19, *IN21=1 |
| ERR,4 | "Opening hour code exist in sch operation hour table." | SGMOPN contains matching SOPCOD on CF24 delete | SCRN2 row 21, *IN22=1 |

All error messages are stored in a compile-time array (ERR, 12 elements, 60 chars each).
Error indicator *IN21 is used for SCRN1 errors; *IN22 is used for SCRN2 errors. Both
indicators trigger DSPATR(RI) and DSPATR(PC) on the offending field.

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth check in SGM534CL (MINLVL=1) | User must be a registered School User |
| Access level | MINLVL=1 hardcoded in SGM534CL | Cannot be changed without source code modification |
| Record locking | SGMOPH opened with *A (auto-lock) in F-spec | Record is locked on CHAIN in SCRN2 mode; unlocked on CF01 cancel |
| Delete confirmation | None | CF24 on SCRN2 immediately deletes SGMOPH and all SGMOPD records for the code |
| Cascade delete | Automatic | No user warning that detail records will also be deleted |
| Password storage | SCHUSR.SCHPAS stores plain text | Critical security risk -- not addressed by SGM534 |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig3_call_hierarchy.jpg`
> Description: SGM534 program call hierarchy from SGM534CL through to all callee programs.

![Figure 3 -- SGM534 Program Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

**Figure 3:** SGM534 -- Program Call Hierarchy

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SGM534CL | SGM580 | School User authentication | Program entry |
| SGM534CL | SGM534 | Main maintenance program | After auth success |
| SGM534 | DATE10 | Get current date | Mainline startup |
| SGM534 | SGM547 | Opening hour code search popup | CF03 on SCRN1 |
| SGM534 | SGM535 | Detail time-slot maintenance | CF04 on SCRN1 (valid code) |
| SGM534 | SBMPGM | Submit SGM536 to batch | CF05 on SCRN1 (PRINT subroutine) |
| SGM534 | DAT507 | Date format conversion | SCRN2 load (YMD->DMY); SCRN2 save (DMY->YMD) |
| SGM547 | (internal) | Search popup -- no further external calls | -- |
| SGM535 | DEV500 | Record lock handler | (called by SGM535 -- Missing from BIBASSRC) |

---

## 19. Component Dependency Diagram

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig2_component_graph.jpg`
> Description: SGM534 component dependency graph showing all programs, files, and utilities.

![Figure 2 -- SGM534 Component Dependency Diagram](diagrams/fig2_component_graph.jpg)

**Figure 2:** SGM534 -- Component Dependency Diagram

| Component | Type | Role | Availability |
|---|---|---|---|
| SGM534CL | CLP | Controller | Available |
| SGM534 | RPG OPM | Main program | Available |
| SGM534FM | DSPF | Display file | Available |
| SGM535 | RPG OPM | Detail maintenance | Available |
| SGM535CL | CLP | Detail controller | Available |
| SGM535FM | DSPF | Detail display file | Available |
| SGM536 | RPG OPM | Batch report | Available |
| SGM536RP | PRTF | Printer file | Available |
| SGM547 | RPG OPM | Search popup | Available |
| SGM547FM | DSPF | Search popup display | Available |
| SGM580 | RPG OPM | Auth gate | Available |
| SGMOPH | PF | Opening Hours Header | Available |
| SGMOPD | PF | Opening Hours Detail | Available |
| SGMOPN | PF | School Operation Hour (guard) | Available |
| SCHUSR | PF | School User Master | Available |
| MENUCTL | PF | System Control | Available (CTLSRC) |
| DATE10 | RPG OPM | Date utility | Available (CTLSRC) |
| DAT507 | RPG OPM | Date format utility | Available (CTLSRC) |
| SBMPGM | CLP/RPG | Batch submission | Available (CTLSRC) |
| DEV500 | RPG OPM | Record lock handler | Missing (not in BIBASSRC) |

---

## 20. Logical Architecture

SGM534CL/SGM534 follows the standard JDA two-tier architecture common to the Yamaha
Music (Asia) system:

**Tier 1 -- Controller (CLP):** SGM534CL handles authentication (SGM580) and program
invocation only. No business logic lives in the CLP.

**Tier 2 -- Maintenance Program (OPM RPG):** SGM534 contains all screen logic, file I/O,
business rule enforcement, and sub-program calls. It is a monolithic OPM RPG program
with two embedded subroutines (PRINT and INITS2). There are no procedures or modules.

**Supporting Programs:** SGM547 (search popup), SGM535 (detail maintenance), SGM536 (batch
report) are called dynamically as OPM programs from SGM534.

**Shared Utilities:** DATE10, DAT507, SBMPGM are shared CTLSRC utilities called dynamically.
DEV500 (called by SGM535) is confirmed missing from BIBASSRC.

---

## 21. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5.2 | SGM534 main process flow |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 19 | Component dependency graph |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 18 | Program call hierarchy |
| Figure 4 | `diagrams\fig4_erd.jpg` | 11.4 | Entity relationship diagram |

---

## 22. Technical Observations

### 22.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 244 |
| Subroutines | 2 (PRINT, INITS2) |
| External program calls | 7 (DATE10, DAT507 x2, SGM547, SGM535, SBMPGM, [DAT507 on save]) |
| Files accessed | 5 (SGMOPH, SGMOPD, SGMOPN, SCHUSR, MENUCTL) |
| Indicators used | *IN21, *IN22, *IN51, *IN55, *IN88, *IN89, *IN91, *IN95, *IN96, *IN99, *INLR, KA, KC, KD, KE, KG, KY |
| Error messages | 4 |
| Screen formats | 2 (SCRN1, SCRN2) |

### 22.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Delete guard (03125 modification) | The SGMOPN read loop protecting against deletion of codes in use was added in a 03125 modification stamp (December 2003). The original code (commented out) used a simpler direct chain on the existing record. The new guard reads the entire SGMOPN file sequentially looking for any matching SOPCOD. |
| Cascade delete | No transaction wrapping -- if the job terminates between DELET SGMOPH and the SGMOPD loop, partial orphaned detail records may remain. |
| Record locking | SGMOPH is opened with *A (auto-lock). The lock is held across the SCRN2 display. This can cause contention if two users attempt to edit the same code simultaneously. |
| MENUCTL not explicitly opened | Unlike SGM537, SGM534 chains MENUCTL without an explicit OPEN/CLOSE. The MENUCTL F-spec is defined without UC (unlock capability flag), meaning the file is opened at program activation. |
| No confirmation on delete | CF24 on SCRN2 immediately deletes with no prompt. The SGMOPN guard is the only protection, and it checks usage in SGMOPN only -- not in any other file that may reference SOPCOD. |
| Typo note | Error message ERR,4 reads "Opening hour code exist in sch operation hour table." -- the verb "exist" should be "exists". Preserved verbatim as it appears in source. |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| SGM534FM DDS REF(*LIBL/TBLBYR) | TBLBYR is referenced in the DDS file-level REF keyword. No TBLBYR physical file was found in BIBASSRC. This may be a legacy DDS reference used only for field attribute inheritance; it does not affect runtime unless a REF-qualified field is used. No such fields appear in SGM534FM. |
| DEV500 | Record lock handler called by SGM535 (detail program). Not found in BIBASSRC. All other SGM535 dependencies are available. |
| DATE10, DAT507, SBMPGM | External utilities in BIBASSRC/CTLSRC. Available on live system but not staged in SCSRC. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SGMOPH | BIBASSRC/SCSRC | PF | Opening Hours Header (primary entity) | Available |
| SGMOPD | BIBASSRC/SCSRC | PF | Opening Hours Detail (cascade delete target) | Available |
| SGMOPN | BIBASSRC/SCSRC | PF | School Operation Hour (delete guard reference) | Available |
| SCHUSR | BIBASSRC/SCSRC | PF | School User Master (audit names, auth) | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header) | Available (CTLSRC) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SGM534CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SGM534 | BIBASSRC/SCSRC | RPG OPM | Main maintenance | Available |
| SGM535CL | BIBASSRC/SCSRC | CLP | Detail controller | Available |
| SGM535 | BIBASSRC/SCSRC | RPG OPM | Detail maintenance | Available |
| SGM536 | BIBASSRC/SCSRC | RPG OPM | Batch report | Available |
| SGM547 | BIBASSRC/SCSRC | RPG OPM | Search popup | Available |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| DATE10 | BIBASSRC/CTLSRC | RPG OPM | Date utility | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format | Available (CTLSRC) |
| SBMPGM | BIBASSRC/CTLSRC | CLP/RPG | Batch submit | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | RPG OPM | Record lock handler (SGM535) | Missing from BIBASSRC |
| GL0083 | Unknown | RPG OPM | GL search popup | Not applicable (not called by SGM534) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SGM534FM | BIBASSRC/SCSRC | SGM534 | Available |
| SGM547FM | BIBASSRC/SCSRC | SGM547 | Available |
| SGM535FM | BIBASSRC/SCSRC | SGM535 | Available |
| SGM580FM | BIBASSRC/SCSRC | SGM580 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| SGM536RP | BIBASSRC/SCSRC | SGM536 | Available |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 5 | 0 | 5 |
| Programs | 10 | 1 (DEV500) | 11 |
| Display Files | 4 | 0 | 4 |
| Printer Files | 1 | 0 | 1 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| SGM534CL | CLP | 31 | Unknown | TAYLH | Controller |
| SGM534 | RPG OPM | 244 | 03125 (Dec 2003) | TAYLH | Main program; 03125 = SGMOPN delete guard added |
| SGM534FM | DDS DSPF | 110 | 20001229 | TAYLH | 2 record formats: SCRN1, SCRN2 |
| SGM535CL | CLP | 10 | Unknown | -- | Detail controller |
| SGM535 | RPG OPM | 404 | Various | TAYLH | Detail time-slot maintenance |
| SGM535FM | DDS DSPF | 134 | Unknown | -- | Detail display file |
| SGM536 | RPG OPM | 107 | Unknown | -- | Batch report |
| SGM536RP | DDS PRTF | 131 | Unknown | -- | Printer file |
| SGM547 | RPG OPM | 165 | Unknown | -- | Search popup |
| SGM547FM | DDS DSPF | 82 | Unknown | -- | Search display file |
| SGMOPH | DDS PF | 11 | Unknown | -- | Opening Hours Header |
| SGMOPD | DDS PF | 10 | Unknown | -- | Opening Hours Detail |
| SGMOPN | DDS PF | 15 | Unknown | -- | School Operation Hour Master |
| SCHUSR | DDS PF | 12 | Unknown | -- | School User Master |

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source files in SGM534_Opening_Hours_Administration\ |

---

## Appendix D: Program Call Matrix

### D.1 SGM534CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SGM534', &CANCOD, &STRNUM, &SPELVL | School User authentication |
| 2 | SGM534 | &INNBR | Main maintenance program |

### D.2 SGM534 (7 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DATE10 | SCDATE | Get current date with century |
| CF03 | SGM547 | INCODE (3A) | Opening hour code search popup |
| CF04 | SGM535 | WOPCOD (3A) | Detail time-slot maintenance |
| PRINT subroutine | SBMPGM | 'SGM536', PGNAME | Submit batch print |
| SCR01 (SCRN2 load) | DAT507 | SOHUDT, 'YMD', 'DMY', VOHUDT | Format updated date for display |
| SCRN2 save | DAT507 | SCDATE, 'DMY', 'YMD', OTDATE | Convert screen date DMY to YMD for storage |
| SCRN2 save (new) | DAT507 | SCDATE, 'DMY', 'YMD', OTDATE | Convert created date |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 9 (SGM534CL, SGM534, SGM535CL, SGM535, SGM536, SGM547, SGM580, DATE10, DAT507, SBMPGM) |
| Programs available | 9 of 10 (DEV500 missing -- called by SGM535) |
| Total database files | 5 |
| Total display files | 4 |
| Total printer files | 1 |

---

*End of SGM534 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SGM534_Opening_Hours_Administration\*
*Document standard: Business View v2 | December 2026*
