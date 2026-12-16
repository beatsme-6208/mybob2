# SGM535 -- Opening Hours Detail Maintenance
## Complete Functional Specification and Logical Design Document

**Version:** 1.0
**Generated:** December 2026
**Project:** Yamaha Music (Asia) AS/400 Reverse Engineering
**Document Standard:** Functional Specification v2.1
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

Appendix A -- Dependency Inventory
Appendix B -- Source Code Listing
Appendix C -- Prompt Version History
Appendix D -- Program Call Matrix

---

## Section 1: Executive Summary

### 1.1 Purpose

SGM535 (Opening Hours Detail Maintenance) allows authorised users to create, update, and delete individual time-slot detail records within an existing opening hours schedule. Each detail record represents one operating slot defined by a header code, a day-of-week code, and a start time.

The module is a two-screen maintenance program. Screen 1 (SCRN1) collects the three-part composite key (opening hour code, day code, start time). Screen 2 (SCRN2) collects the remaining data (end time, opening hour type). The program implements a tentative-write pattern: a skeleton record is written at the transition from SCRN1 to SCRN2, and is either completed on Accept or deleted on Cancel.

### 1.2 Source Files Analyzed

| File | Type | Lines | Library | Notes |
|---|---|---|---|---|
| SGM535CL.clp | CL | 10 | BIBASSRC/SCSRC | Controller program |
| SGM535.rpg | RPG OPM | 404 | BIBASSRC/SCSRC | Main maintenance program |
| SGM535FM.dspf | DDS DSPF | 134 | BIBASSRC/SCSRC | Display file (SCRN1 + SCRN2) |
| SGMOPH.pf | DDS PF | 11 | BIBASSRC/SCSRC | Opening Hours Header |
| SGMOPD.pf | DDS PF | 10 | BIBASSRC/SCSRC | Opening Hours Detail |
| SGM547.rpg | RPG OPM | 165 | BIBASSRC/SCSRC | Opening hour header search popup |
| SGM548.rpg | RPG OPM | 214 | BIBASSRC/SCSRC | Opening hour detail search popup |
| SGM536.rpg | RPG OPM | 107 | BIBASSRC/SCSRC | Batch print report |

### 1.3 Scope

This document covers the SGM535 module family only: the CL controller, the main RPG program, the display file, and the directly accessed physical files. Sub-programs called (DATE10, TBLF03, TBLF04, DEV500, SBMPGM) are documented as external interfaces only.

---

## Section 2: Program Overview

### 2.1 SGM535CL -- Controller

| Attribute | Value |
|---|---|
| Program Name | SGM535CL |
| Program Type | CL |
| Library | BIBASSRC/SCSRC |
| Created | Confirmed from source (%%TS header absent in CL) |
| Last Modified | Unable to determine from source code |
| Author | Unable to determine from source code |
| Lines | 10 |
| Purpose | Declares 3-character opening code variable, calls SGM535 passing the code as a blank initial parameter |
| Entry Parameters | None (invoked from menu) |
| Files Accessed | None |
| External Calls | SGM535 |

### 2.2 SGM535 -- Main Maintenance Program

| Attribute | Value |
|---|---|
| Program Name | SGM535 |
| Program Type | OPM RPG (RPG/400) |
| Library | BIBASSRC/SCSRC |
| Created | 22/12/2000 (confirmed from H-spec header) |
| Last Modified | 29/12/2000 (%%TS date in display file) |
| Author | Tay Lai Hoon Janice (confirmed from header comments) |
| Lines | 404 |
| Purpose | Opening Hours Detail Maintenance -- create, update, delete time-slot detail records for a given opening hour schedule |
| Subroutines | 2 (PRINT, INITS2) |
| Entry Parameters | INCDEA (3A) -- opening hour code passed from SGM535CL |
| Files Accessed | 4 (MENUCTL, SGMOPH, SGMOPD, SGM535FM) |
| External Calls | DATE10, SGM547, SGM548, TBLF03 (x2), TBLF04 (x4), DEV500, SBMPGM |

### 2.3 SGM535FM -- Display File

| Attribute | Value |
|---|---|
| Program Name | SGM535FM |
| Program Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Created | 91/05/17 (original; last modified 20001226) |
| Author | VINCENT (original), TAYLH (last modification) |
| Lines | 134 |
| Purpose | Defines two record formats: SCRN1 (key entry) and SCRN2 (detail entry) |
| Screen Size | 24 x 80, DS3 |
| Record Formats | SCRN1, SCRN2 |

---

## Section 3: Functional Specification

### 3.1 Mainline -- Program Initialisation

| Field | Description |
|---|---|
| Function Name | Mainline Initialisation |
| Trigger | Program entry via CALL from SGM535CL |
| Inputs | INCDEA (3A) -- opening hour code from controller |
| Processing | Open MENUCTL, chain key=1 for screen header; call DATE10 to get current date; initialise WOPDAY and WOPSTI to blanks/zero; if INCDEA not blank, pre-load the opening hour code and look up its description from SGMOPH |
| Outputs | CTLCTR, CTLSCR, SCDATE populated; WOPCOD/WOPDSC pre-filled if code passed |
| Files Used | MENUCTL (read), SGMOPH (read) |
| Programs Called | DATE10 |
| Error Codes | None at this stage |

### 3.2 SCRN1 Processing -- Key Entry Screen

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Entry |
| Trigger | EXFMT SCRN1 at the SCR01 tag |
| Inputs | WOPCOD (3A), WOPDAY (1A), WOPSTI (4,0) |
| Processing | Display screen; read user input; branch to the appropriate command key handler (Cmd01, Cmd02, Cmd03, Cmd05, Roll, Accept/Cmd07) |
| Outputs | Error message in ERROR field; or proceed to GETREC tag |
| Files Used | SGM535FM (I/O) |
| Programs Called | None directly at this point |
| Error Codes | ERR,1 through ERR,6 |

### 3.3 Cmd01 (Return/Exit) on SCRN1

| Field | Description |
|---|---|
| Function Name | Return from SCRN1 |
| Trigger | CF01 key on SCRN1 |
| Inputs | None |
| Processing | GOTO END tag, set LR on, end program |
| Outputs | Program terminates |
| Files Used | None |
| Programs Called | None |

### 3.4 Cmd02 (Search Opening Hour Code)

| Field | Description |
|---|---|
| Function Name | Opening Hour Code Search Popup |
| Trigger | CF02 key on SCRN1 |
| Inputs | WOPCOD (passed to SGM547) |
| Processing | Clear OUTCD1, call SGM547 passing OUTCD1; if no selection made (OUTCD1 blank) return to SCRN1; otherwise populate WOPCOD from returned OUTCD1, chain SGMOPH for description, return to SCRN1 |
| Outputs | WOPCOD, WOPDSC populated |
| Files Used | SGMOPH (chain) |
| Programs Called | SGM547 |

### 3.5 Cmd03 (Search Opening Hour Detail)

| Field | Description |
|---|---|
| Function Name | Opening Hour Detail Search Popup |
| Trigger | CF03 key on SCRN1 |
| Inputs | WOPCOD pre-populated from SCRN1 |
| Processing | Pass WOPCOD as OUTCD1 to SGM548 along with OUTCD2, OUTNM3, OUTCD4; if no selection (OUTCD1 blank after return) go to SCRN1; otherwise populate WOPCOD, WOPDAY, WOPSTI from returned values and jump to GETREC to open SCRN2 in existing-record mode |
| Outputs | WOPCOD, WOPDAY, WOPSTI, WOPDSC populated; SCRN2 shown |
| Files Used | SGMOPH (chain) |
| Programs Called | SGM548 |

### 3.6 Cmd05 (Print File)

| Field | Description |
|---|---|
| Function Name | Submit Batch Print |
| Trigger | CF05 key on SCRN1 |
| Inputs | None |
| Processing | Execute PRINT subroutine (call SBMPGM with program name 'SGM536'); return to SCRN1 |
| Outputs | Batch print job submitted |
| Files Used | None |
| Programs Called | SBMPGM (via PRINT subroutine) |

### 3.7 Roll Up (Indicator 88) -- Navigate Forward

| Field | Description |
|---|---|
| Function Name | Roll Forward Through Details |
| Trigger | ROLLUP key (indicator 88) on SCRN1 |
| Inputs | KEYDTL composite key (WOPCOD, WOPDAY, WOPSTI) |
| Processing | Turn off indicator 55; READ next SGMOPD record; if end-of-file (55 on), reset all key fields to blank/zero, set at KEYDTL, read again; if still EOF, loop does not populate; if record found (N55), populate WOPCOD, WOPDAY, WOPSTI from SGMOPD; return to SCRN1 |
| Outputs | SCRN1 refreshed with next detail record's key fields |
| Files Used | SGMOPD (read) |
| Programs Called | None |

### 3.8 Roll Down (Indicator 89) -- Navigate Backward

| Field | Description |
|---|---|
| Function Name | Roll Backward Through Details |
| Trigger | ROLLDOWN key (indicator 89) on SCRN1 |
| Inputs | KEYDTL composite key |
| Processing | Turn off indicator 55; READP SGMOPD; if BOF (55 on), set key fields to *HIVAL, SETGT, READP; if record found (N55), populate key fields from SGMOPD; return to SCRN1 |
| Outputs | SCRN1 refreshed with previous detail record's key fields |
| Files Used | SGMOPD (read previous) |
| Programs Called | None |

### 3.9 SCRN1 Validation (Accept Path)

| Field | Description |
|---|---|
| Function Name | SCRN1 Input Validation |
| Trigger | Cmd07 (Accept) or no other command key detected (NKG check) |
| Inputs | WOPCOD, WOPDAY, WOPSTI |
| Processing | Validate opening hour code not blank; chain SGMOPH, error if not found. Validate day code not blank; if '?' call TBLF03 for popup then validate via TBLF04 (SZDAYC table). Validate start time not zero; validate start time between 0800 and 2100. If all validations pass, check if Cmd07 was pressed; if not, re-display SCRN1 |
| Outputs | ERROR message on SCRN1, or proceed to GETREC |
| Files Used | SGMOPH (chain), TBLFILE (via TBLF03/TBLF04) |
| Programs Called | TBLF03, TBLF04 |
| Error Codes | ERR,1 ERR,2 ERR,3 ERR,4 ERR,5 ERR,6 |

### 3.10 GETREC -- Transition to SCRN2

| Field | Description |
|---|---|
| Function Name | Record Retrieval and SCRN2 Transition |
| Trigger | Cmd07 on SCRN1 (all validations passed), or Cmd03 search selection |
| Inputs | KEYDTL (WOPCOD + WOPDAY + WOPSTI) |
| Processing | Set indicator 51 (new-record flag). Call INITS2 subroutine to clear SCRN2 fields. Chain SGMOPD by KEYDTL with indicators 99/98: indicator 98 = record locked (call DEV500); indicator 99 = record not found (new). If record found (N99): load end time, type, and type description; clear indicator 51. If not found and indicator 51 on (new record): write skeleton SGMOPD record with SOPCOD, SOPDAY, SOPSTI, blank type |
| Outputs | SCRN2 populated; skeleton record exists in SGMOPD for new-record path |
| Files Used | SGMOPD (chain, write) |
| Programs Called | DEV500 (record lock handler) |

### 3.11 SCRN2 Processing -- Detail Entry Screen

| Field | Description |
|---|---|
| Function Name | SCRN2 Detail Entry |
| Trigger | EXFMT SCRN2 at the SCR02 tag |
| Inputs | WOPETI (4,0 end time), WOPTYP (1A opening hour type) |
| Processing | Display SCRN2 with Cmd01 (Return), Cmd07 (Accept), and conditionally Cmd24 (Delete for existing records only -- N51); clear indicators 24/25 and ERROR |
| Outputs | Action depends on command key pressed |
| Files Used | SGM535FM (I/O) |
| Programs Called | None directly |

### 3.12 Cmd01 (Return/Cancel) on SCRN2

| Field | Description |
|---|---|
| Function Name | Cancel SCRN2 and Roll Back Tentative Record |
| Trigger | CF01 key on SCRN2 |
| Inputs | Indicator 51 (new-record flag), KEYDTL |
| Processing | If indicator 51 is on (new record path): chain SGMOPD by KEYDTL; if found, delete the tentative record. Clear all SCRN1 key display fields. Unlock SGMOPD. Return to SCRN1 |
| Outputs | Tentative SGMOPD record deleted; SCRN1 shown with blank key fields |
| Files Used | SGMOPD (chain, delete, unlock) |
| Programs Called | None |

### 3.13 Cmd24 (Delete) on SCRN2

| Field | Description |
|---|---|
| Function Name | Delete Existing Detail Record |
| Trigger | CF24 key on SCRN2 (only available when N51 -- existing record) |
| Inputs | KEYDTL |
| Processing | Chain SGMOPD by KEYDTL; if found (N99), delete record. Jump to SCRN1 |
| Outputs | SGMOPD record deleted; SCRN1 shown |
| Files Used | SGMOPD (chain, delete) |
| Programs Called | None |

### 3.14 SCRN2 Validation and Accept (Cmd07)

| Field | Description |
|---|---|
| Function Name | SCRN2 Validation and Record Update |
| Trigger | Cmd07 on SCRN2 (all validations passed) |
| Inputs | WOPETI, WOPTYP |
| Processing | Validate end time not zero; validate end time between 0800 and 2200; validate end time >= start time. Validate opening hour type not blank; if '?' call TBLF03 popup then validate via TBLF04 (SOPTYP table). If Cmd07 not pressed (NKG), re-display SCRN2. On Cmd07 with all validations passing: chain SGMOPD again, update record with SOPETI and SOPTYP. Return to SCRN1 |
| Outputs | SGMOPD record updated with end time and type |
| Files Used | SGMOPD (chain, update) |
| Programs Called | TBLF03, TBLF04 |
| Error Codes | ERR,7 ERR,8 ERR,9 ERR,10 ERR,11 |

### 3.15 PRINT Subroutine

| Field | Description |
|---|---|
| Function Name | PRINT |
| Trigger | Cmd05 on SCRN1 |
| Inputs | None |
| Processing | Call SBMPGM with PGM name 'SGM536' to submit batch print job |
| Outputs | Batch print job submitted |
| Programs Called | SBMPGM |

### 3.16 INITS2 Subroutine

| Field | Description |
|---|---|
| Function Name | INITS2 |
| Trigger | Called from GETREC before displaying SCRN2 |
| Inputs | None |
| Processing | Zero WOPETI; blank WOPTYP, ZOPTYP, WOPTYT |
| Outputs | SCRN2 fields cleared ready for input or population |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Access Control | Validate user authority | Menu call | Program launch | SGM535CL, SGM580 (via parent menu -- not in this program) |
| Screen Controller | Manage two-screen flow and command key routing | User keystrokes | Screen transitions | SGM535FM |
| Search Popups | Provide search and selection for codes and details | Partial code/key | Selected code/detail | SGM547, SGM548 |
| Key Validation | Validate opening hour code, day code, start time | SCRN1 inputs | Error or proceed | SGMOPH, TBLF03, TBLF04 |
| Record Management | Tentative write, update, delete, record lock | KEYDTL | SGMOPD record | SGMOPD, DEV500 |
| Reference Lookup | Look up descriptions for day codes and hour types | Table code | Description text | TBLF04, TBLFILE (SZDAYC, SOPTYP partitions) |
| Batch Reporting | Submit print job for Opening Hours report | Cmd05 | Batch job | SBMPGM, SGM536 |
| Navigation | Roll up/down through all detail records | KEYDTL cursor | Adjacent record keys | SGMOPD |

---

## Section 5: Process Flow

### 5.1 Process Flow Diagram

![Figure 1 -- SGM535 Opening Hours Detail Maintenance Process Flow](diagrams/fig1_process_flow.jpg)

### 5.2 Numbered Process Flow Walkthrough

1. User launches Opening Hours Detail Maintenance from the application menu.
2. SGM535CL initialises a blank opening hour code variable and calls SGM535.
3. SGM535 opens the menu control file, retrieves the screen header, and calls DATE10 for the current date.
4. If a code was passed by the controller, it is pre-loaded onto SCRN1 along with its description.
5. SCRN1 is displayed. The user enters an opening hour code, a day code (1-7), and a start time.
6. The user may press Cmd02 to search for a valid opening hour code or Cmd03 to search for an existing detail record. Either search popup returns the selection to SCRN1.
7. The user may press Cmd05 to submit a background print of the entire opening hours file.
8. The user may use the Roll keys to navigate forward or backward through all existing detail records.
9. When the user presses Cmd07 (Accept), all three SCRN1 fields are validated in sequence: opening hour code, day code, start time.
10. If any validation fails, an error message is shown on SCRN1 and the cursor is positioned on the failing field.
11. On successful SCRN1 validation, the program checks whether the detail record already exists in SGMOPD:
    a. If it exists, the record is locked and SCRN2 is opened in existing-record mode (Cmd24 Delete is visible).
    b. If it does not exist, a skeleton record is written to SGMOPD and SCRN2 is opened in new-record mode (Cmd24 not visible).
12. The user enters end time and opening hour type on SCRN2.
13. If the user presses Cmd01 (Return) on SCRN2:
    - For a new record: the skeleton record is deleted; the user is returned to SCRN1 with blank key fields.
    - For an existing record: the existing data is preserved; the user is returned to SCRN1.
14. If the user presses Cmd24 (Delete) on SCRN2 (existing record only), the record is deleted and the user is returned to SCRN1.
15. When the user presses Cmd07 (Accept) on SCRN2, end time and type are validated in sequence.
16. If any SCRN2 validation fails, an error message is shown and the cursor is positioned on the failing field.
17. On successful SCRN2 validation, the program re-chains the SGMOPD record and updates it with the end time and type.
18. The user is returned to SCRN1 to enter or navigate to another record.
19. The user presses Cmd01 on SCRN1 to exit the program.

---

## Section 6: Decision Logic

### 6.1 SCRN1 Command Key Routing

| Condition | Action |
|---|---|
| CF01 pressed | Exit program |
| CF02 pressed | Call SGM547 (opening hour code search); if selection blank, return to SCRN1; otherwise populate code and description |
| CF03 pressed | Call SGM548 (detail search); if selection blank, return to SCRN1; otherwise populate all three key fields and jump to SCRN2 |
| CF05 pressed | Submit batch print job (SGM536 via SBMPGM); return to SCRN1 |
| Roll Up (88) | Read next SGMOPD record; populate key fields; return to SCRN1 |
| Roll Down (89) | Read previous SGMOPD record; populate key fields; return to SCRN1 |
| CF07 pressed | Proceed to SCRN1 validation |
| No recognised key | Re-display SCRN1 (NKG check) |

### 6.2 SCRN1 Validation Logic

| Condition | Error Shown | Indicator Set |
|---|---|---|
| Opening hour code is blank | ERR,1 "Opening hour code must be entered." | IN21 (cursor position) |
| Opening hour code not found in SGMOPH | ERR,2 "Openign hour code is not valid." | IN21 |
| Day code is blank | ERR,3 "Day code must be entered." | IN22 |
| Day code not in SZDAYC table | ERR,4 "Day code must between 1 to 7." | IN22 |
| Start time is zero | ERR,5 "Start time must be entered." | IN23 |
| Start time < 0800 or > 2100 | ERR,6 "Start time must be between 0800 and 2100." | IN23 |

### 6.3 GETREC -- Record Existence Check

| Condition | Action |
|---|---|
| SGMOPD record locked (indicator 98) | Call DEV500; if Cmd01 returned, go to SCRN1; else retry CHAIN |
| SGMOPD record found (N99, N51) | Populate SCRN2 fields from file; clear indicator 51; show SCRN2 in existing-record mode |
| SGMOPD record not found (99 on, 51 on) | Write skeleton record; show SCRN2 in new-record mode |

### 6.4 SCRN2 Command Key Routing

| Condition | Action |
|---|---|
| CF01 pressed | If indicator 51 on (new record): delete skeleton SGMOPD; return to SCRN1 |
| CF01 pressed | If indicator 51 off (existing record): unlock SGMOPD; return to SCRN1 |
| CF24 pressed (N51 only) | Chain SGMOPD; delete if found; return to SCRN1 |
| CF07 pressed | Proceed to SCRN2 validation |
| No recognised key | Re-display SCRN2 (NKG check) |

### 6.5 SCRN2 Validation Logic

| Condition | Error Shown | Indicator Set |
|---|---|---|
| End time is zero | ERR,7 "End time must be entered." | IN24 |
| End time < 0800 or > 2200 | ERR,8 "End time must be between 0800 and 2200." | IN24 |
| End time < Start time | ERR,9 "End time must be >= Start time." | IN24 |
| Opening hour type is blank | ERR,10 "Open hour type must be entered." | IN25 |
| Opening hour type not in SOPTYP table | ERR,11 "Opend hour type is not valid." | IN25 |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Program Idle | Before SCRN1 | Program entry | SCRN1 displayed |
| SCRN1 Key Entry | SCRN1 active | Any input | Validation or command routing |
| New Record Pending | IN51 = ON; skeleton SGMOPD written | GETREC on new key | SCRN2 new-record mode |
| Existing Record Locked | IN51 = OFF; SGMOPD chain succeeded | GETREC on existing key | SCRN2 existing-record mode |
| Record Lock Conflict | IN98 = ON | CHAIN with conflict | DEV500 dialog; retry or SCRN1 |
| SCRN2 Active | SCRN2 displayed | SCRN2 entry | Validation or command routing |
| Record Deleted | SGMOPD deleted via Cmd24 | Cmd24 on SCRN2 | SCRN1 shown |
| Record Cancelled | Skeleton deleted via Cmd01 on new record | Cmd01 on SCRN2 (N51 on) | SCRN1 shown with blank fields |
| Record Saved | SGMOPD updated | Cmd07 SCRN2 all validations pass | SCRN1 shown |
| Program Exit | LR set | Cmd01 on SCRN1 | Program ends |

---

## Section 8: Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | Opening hour code must be entered before proceeding to SCRN2 | SGM535.rpg validation block | 2000 |
| BR-002 | Opening hour code must exist in the SGMOPH header file | SGM535.rpg CHAIN SGMOPH, ind 96 | 2000 |
| BR-003 | Day code must be entered | SGM535.rpg validation block | 2000 |
| BR-004 | Day code must be a valid code from the SZDAYC reference table (codes 1-7) | SGM535.rpg TBLF04 call, SZDAYC partition | 2000 |
| BR-005 | Start time must be entered (non-zero) | SGM535.rpg validation block | 2000 |
| BR-006 | Start time must be between 0800 and 2100 | SGM535.rpg start time range check | 2000 |
| BR-007 | End time must be entered (non-zero) | SGM535.rpg SCRN2 validation | 2000 |
| BR-008 | End time must be between 0800 and 2200 | SGM535.rpg end time range check | 2000 |
| BR-009 | End time must be greater than or equal to start time | SGM535.rpg WOPETI IFLT WOPSTI check | 2000 |
| BR-010 | Opening hour type must be entered | SGM535.rpg SCRN2 validation | 2000 |
| BR-011 | Opening hour type must be a valid code from the SOPTYP reference table | SGM535.rpg TBLF04 call, SOPTYP partition | 2000 |
| BR-012 | The composite key (code + day + start time) uniquely identifies each detail record; UNIQUE keyword enforced at file level | SGMOPD.pf UNIQUE keyword | 2000 |
| BR-013 | For a new record, a skeleton record is written at SCRN1 Accept and deleted if the user cancels at SCRN2 | SGM535.rpg GETREC + Cmd01 SCRN2 logic | 2000 |
| BR-014 | Cmd24 (Delete) is only available on SCRN2 when in existing-record mode (N51 indicator) | SGM535FM.dspf N51 CF24 keyword | 2000 |
| BR-015 | A locked record (concurrent access conflict) must be resolved via DEV500 before the user can proceed | SGM535.rpg ind 98 DEV500 call | 2000 |
| BR-016 | The '?' character entered in day code or opening hour type field triggers a lookup popup (TBLF03) | SGM535.rpg IFEQ '?' branches | 2000 |
| BR-017 | The batch print (Cmd05) is submitted asynchronously via SBMPGM; the user is not blocked while the report runs | SGM535.rpg PRINT subroutine | 2000 |
| BR-018 | The error message text "Openign hour code is not valid." (ERR,2) contains a source-code typo; the system behaviour is correct | SGM535.rpg compile-time array | 2000 |
| BR-019 | The error message text "Opend hour type is not valid." (ERR,11) contains a source-code typo; the system behaviour is correct | SGM535.rpg compile-time array | 2000 |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Opening hour code not blank | WOPCOD = *BLANK | Display ERR,1; set IN21; re-display SCRN1 |
| Opening hour code valid | WOPCOD not found in SGMOPH (IN96 on) | Display ERR,2; set IN21; re-display SCRN1 |
| Day code not blank | WOPDAY = *BLANK | Display ERR,3; set IN22; re-display SCRN1 |
| Day code valid | WOPDAY not found in TBLFILE/SZDAYC (TBLYN != 'Y') | Display ERR,4; set IN22; re-display SCRN1 |
| Start time not zero | WOPSTI = *ZEROS | Display ERR,5; set IN23; re-display SCRN1 |
| Start time in range | WOPSTI < 0800 or WOPSTI > 2100 | Display ERR,6; set IN23; re-display SCRN1 |
| End time not zero | WOPETI = *ZEROS | Display ERR,7; set IN24; re-display SCRN2 |
| End time in range | WOPETI < 0800 or WOPETI > 2200 | Display ERR,8; set IN24; re-display SCRN2 |
| End time >= start time | WOPETI < WOPSTI | Display ERR,9; set IN24; re-display SCRN2 |
| Opening hour type not blank | WOPTYP = *BLANK | Display ERR,10; set IN25; re-display SCRN2 |
| Opening hour type valid | WOPTYP not found in TBLFILE/SOPTYP (TBLYN != 'Y') | Display ERR,11; set IN25; re-display SCRN2 |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Opening Hour Schedule | A named schedule grouping opening hour detail records | Code (3A), Description (40A) | SGMOPH | Looked up on SCRN1 entry; code drives the detail relationship |
| Opening Hour Detail | A single operating time-slot within a schedule | Code, Day Code, Start Time, End Time, Hour Type | SGMOPD | Created/updated/deleted by SGM535 |
| Day Code Reference | Reference table partitioned by SZDAYC; maps day codes 1-7 to descriptions | Day code (1A), Description (35A) | TBLFILE (SZDAYC partition) | Validated on SCRN1; description displayed |
| Hour Type Reference | Reference table partitioned by SOPTYP; defines valid opening hour types | Type code (1A), Description (35A) | TBLFILE (SOPTYP partition) | Validated on SCRN2; description displayed |
| Menu Control | System-wide screen header control data | Control Centre name (40A), Screen text (78A) | MENUCTL | Read once at program start |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| MENUCTL | PF | Yes | No | No | No | Retrieve screen header (CTLCTR, CTLSCR); key=1 |
| SGMOPH | PF | Yes | No | No | No | Validate opening hour code and retrieve description; keyed by SOPCOD |
| SGMOPD | PF | Yes | Yes | Yes | Yes | Main data store; keyed by SOPCOD+SOPDAY+SOPSTI; full CRUD |
| TBLFILE | PF (via TBLF03/TBLF04) | Yes | No | No | No | Reference table for day codes (SZDAYC) and hour types (SOPTYP) |

![Figure 4 -- SGM535 Entity Relationship Diagram](diagrams/fig4_erd.jpg)

### 11.1 SGMOPH Physical File

| Field | Type | Length | Key | Description |
|---|---|---|---|---|
| SOPCOD | Char | 3 | PK | Opening Hour Code |
| SOPDSC | Char | 40 | -- | Description |
| SOHCDT | Packed | 8,0 | -- | Created Date |
| SOHCTI | Packed | 6,0 | -- | Created Time |
| SOHCID | Packed | 5,0 | -- | Created By (user ID) |
| SOHUDT | Packed | 8,0 | -- | Last Updated Date |
| SOHUTI | Packed | 6,0 | -- | Last Updated Time |
| SOHUID | Packed | 5,0 | -- | Last Updated By (user ID) |

### 11.2 SGMOPD Physical File

| Field | Type | Length | Key | Description |
|---|---|---|---|---|
| SOPCOD | Char | 3 | PK (1 of 3) | Opening Hour Code (FK to SGMOPH) |
| SOPDAY | Char | 1 | PK (2 of 3) | Day Code |
| SOPSTI | Packed | 4,0 | PK (3 of 3) | Start Time (HHMM) |
| SOPETI | Packed | 4,0 | -- | End Time (HHMM) |
| SOPTYP | Char | 1 | -- | Opening Hour Type |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | SGM535CL | SGM535 | INCDEA (3A blank opening hour code) |
| 2 | MENUCTL | SGM535 work area | CTLCTR (screen header), CTLSCR (screen footer) |
| 3 | DATE10 | SCDATE | Current date in DDMMYYYY format |
| 4 | SGMOPH | WOPDSC | Opening hour description for pre-loaded code |
| 5 | User SCRN1 | WOPCOD, WOPDAY, WOPSTI | Three-part composite key input |
| 6 | SGM547 (via Cmd02) | WOPCOD, WOPDSC | Selected opening hour code and its description |
| 7 | SGM548 (via Cmd03) | WOPCOD, WOPDAY, WOPSTI | Selected detail record key fields |
| 8 | TBLF04 (SZDAYC) | WOPDAT | Day code description (e.g. "Monday") |
| 9 | TBLF04 (SOPTYP) | WOPTYT | Hour type description |
| 10 | SGM535 | SGMOPD | Skeleton record written (SOPCOD+SOPDAY+SOPSTI; blank type) |
| 11 | User SCRN2 | WOPETI, WOPTYP | End time and hour type input |
| 12 | TBLF03/TBLF04 (SOPTYP) | WOPTYP, WOPTYT | Type selected/validated from popup |
| 13 | SGM535 | SGMOPD | Record updated (SOPETI, SOPTYP written) |
| 14 | SGM535 (Cmd01 SCRN2 N51) | SGMOPD | Skeleton record deleted |
| 15 | SGM535 (Cmd24) | SGMOPD | Record deleted |

---

## Section 13: User Interface Analysis

### 13.1 SCRN1 -- Key Entry Screen

**Screen identifier:** Row 1 cols 3-9: 'SGM535-1'
**Screen title:** Row 2 cols 18-57: '    Opening Hours Detail Maintenance    '
**Green-screen title:** 'Opening Hours Detail Maintenance' (DDS row 2 literal)

| Line | Column | Field | Type | I/O | Description |
|---|---|---|---|---|---|
| 1 | 3 | Literal 'SGM535-1' | Const | O | Screen identifier |
| 1 | 18 | CTLCTR | 40A | O | Menu control centre name (reverse image) |
| 1 | 65 | Literal 'Date:' | Const | O | Date label |
| 1 | 71 | SCDATE | 8Y,0 | O | System date DDMMYYYY (edit word: DD/MM/YYYY) |
| 2 | 18 | Literal title | Const | O | 'Opening Hours Detail Maintenance' |
| 2 | 65 | Literal 'Time:' | Const | O | Time label |
| 2 | 71 | TIME | -- | O | System time (DDS TIME keyword) |
| 7 | 11 | Literal 'Opening Hour Code:' | Const | O | Field label |
| 7 | 31 | WOPCOD | 3A | B | Opening hour code (input/output) |
| 7 | 38 | WOPDSC | 40A | O | Description (lookup result) |
| 9 | 11 | Literal 'Day Code..........:' | Const | O | Field label |
| 9 | 31 | WOPDAY | 1A | B | Day code (1-7 or '?') |
| 9 | 33 | Literal '?' | Const | O | Hint for popup (blue) |
| 9 | 38 | WOPDAT | 35A | O | Day description (lookup result) |
| 11 | 11 | Literal 'Start Time.......:..' | Const | O | Field label |
| 11 | 31 | WOPSTI | 4Y,0 | B | Start time HHMM |
| 19 | 12 | ERROR | 60A | O | Error message (blinking, high intensity) |
| 21 | 3 | CTLSCR | 78A | O | Screen footer from MENUCTL |
| 22 | 3 | Cmd key legends | Const | O | Cmd 01 Return; Cmd 03 Search Detail; Cmd 05 Print |
| 23 | 3 | Cmd key legends | Const | O | Cmd 02 Search Code; Cmd 07 Accept; Roll keys to Page |

**Function Keys -- SCRN1:**

| Key | Indicator | Function | Condition |
|---|---|---|---|
| CF01 | KA | Return / Exit program | Always active |
| CF02 | KB | Search Opening Hour Code (call SGM547) | Always active |
| CF03 | KC | Search Opening Hour Detail (call SGM548) | Always active |
| CF05 | KE | Submit batch print (SGM536 via SBMPGM) | Always active |
| CF07 | KG | Accept -- trigger SCRN1 validation | Always active |
| ROLLUP | IN88 | Navigate to next detail record | Always active |
| ROLLDOWN | IN89 | Navigate to previous detail record | Always active |

### 13.2 SCRN2 -- Detail Entry Screen

**Screen identifier:** Row 1 cols 3-9: 'SGM535-2'
**Screen title:** Row 2 cols 18-57: '    Opening Hours Detail Maintenance    '
**Green-screen title:** 'Opening Hours Detail Maintenance' (DDS row 2 literal, same as SCRN1)

| Line | Column | Field | Type | I/O | Description |
|---|---|---|---|---|---|
| 1 | 3 | Literal 'SGM535-2' | Const | O | Screen identifier |
| 1 | 18 | CTLCTR | 40A | O | Menu control centre name |
| 1 | 65-78 | Date/Time | -- | O | Date and system time |
| 7 | 31 | WOPCOD | 3A | O | Opening hour code (read-only, yellow) |
| 7 | 38 | WOPDSC | 40A | O | Description (read-only, pink) |
| 9 | 31 | WOPDAY | 1A | O | Day code (read-only) |
| 9 | 38 | WOPDAT | 35A | O | Day description (read-only) |
| 11 | 31 | WOPSTI | 4Y,0 | O | Start time (read-only) |
| 13 | 11 | Label 'End Time.........:' | Const | O | End time label (note: DDS has two literals at row 13) |
| 13 | 31 | WOPETI | 4Y,0 | B | End time HHMM (input) |
| 15 | 11 | Label 'Opening Hour Type:' | Const | O | Hour type label |
| 15 | 31 | WOPTYP | 1A | B | Hour type code (input) |
| 15 | 33 | Literal '?' | Const | O | Hint for type popup (blue) |
| 15 | 38 | WOPTYT | 35A | O | Hour type description (lookup result) |
| 21 | 12 | ERROR | 60A | O | Error message (blinking, high intensity) |
| 22 | 2 | CTLSCR | 78A | O | Screen footer |
| 23 | 2-65 | Cmd key legends | Const | O | Cmd 01 Return; Cmd 07 Accept; Cmd 24 Delete (conditional) |

**Function Keys -- SCRN2:**

| Key | Indicator | Function | Condition |
|---|---|---|---|
| CF01 | KA | Return / Cancel; delete skeleton if new record | Always active |
| CF07 | KG | Accept -- trigger SCRN2 validation | Always active |
| CF24 | KY | Delete existing record | N51 (existing record only) |

**DDS Indicators Used:**

| Indicator | Usage |
|---|---|
| IN21 | Cursor position on WOPCOD (SCRN1); set when WOPCOD fails validation |
| IN22 | Cursor position on WOPDAY (SCRN1); set when WOPDAY fails validation |
| IN23 | Cursor position on WOPSTI (SCRN1); set when WOPSTI fails validation |
| IN24 | Cursor position on WOPETI (SCRN2); set when WOPETI fails validation |
| IN25 | Cursor position on WOPTYP (SCRN2); set when WOPTYP fails validation |
| IN51 | New-record flag; ON = skeleton record written (delete on cancel); OFF = existing record |
| IN55 | EOF/BOF indicator for Roll processing on SGMOPD |
| IN88 | ROLLUP key; activates roll-forward navigation |
| IN89 | ROLLDOWN key; activates roll-backward navigation |
| IN96 | CHAIN SGMOPH result; OFF = found, ON = not found (code invalid) |
| IN98 | CHAIN SGMOPD result code 2 (record lock -- calls DEV500) |
| IN99 | CHAIN SGMOPD result (not found) or end-of-operation status |
| KA | CF01 key detected |
| KB | CF02 key detected |
| KC | CF03 key detected |
| KE | CF05 key detected |
| KG | CF07 key detected |
| KY | CF24 key detected |
| LR | Last record (program termination) |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Opening Hours Report | Cmd05 on SCRN1 (async via SBMPGM) | SGM536 (uses SGM536RP printer file) | Prints all opening hour header and detail records; header/detail/footer layout confirmed from SGM536.rpg source |

---

## Section 15: External Interfaces

### 15.1 Program Calls

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM535 | SGM535CL | Main maintenance program | OPCOD (3A, blank initial value) |
| DATE10 | SGM535 | Retrieve current date with century (DDMMYYYY format) | SCDATE (8,0 out) |
| SGM547 | SGM535 | Opening hour header search popup | OUTCD1 (3A in/out) |
| SGM548 | SGM535 | Opening hour detail search popup | OUTCD1 (3A), OUTCD2 (1A), OUTNM3 (4,0), OUTCD4 (1A) |
| TBLF03 | SGM535 | Reference table selection popup | TBLNAM (6A in), TBLVAL (6A in/out) |
| TBLF04 | SGM535 | Reference table code validation and description lookup | TBLNAM (6A in), TBLVAL (6A in), TBLDSC (35A out), TBLYN (1A out) |
| DEV500 | SGM535 | Record lock handler | CMDKEY (1A out), PGMNAM (10A in), FILNAM (10A in), CMD01 (1A in), WRNMSG (60A in) |
| SBMPGM | SGM535 (PRINT subroutine) | Submit batch print job | PGNAME (10A literal 'SGM536') |

### 15.2 Display Files

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM535FM | SGM535 | SCRN1, SCRN2 | Key entry and detail entry screens |
| SGM547FM | SGM547 | SCRN1, SCRN2, SCRN3 | Opening hour header search subfile display |
| SGM548FM | SGM548 | SCRN1, SCRN2 | Opening hour detail search subfile display |

### 15.3 Database Files

| File | Operation | Program | Subroutine |
|---|---|---|---|
| MENUCTL | OPEN, CHAIN, CLOSE | SGM535 | Mainline |
| SGMOPH | CHAIN (read-only) | SGM535 | Mainline, Cmd02, Cmd03, GETREC, Validation |
| SGMOPD | CHAIN, WRITE, UPDATE, DELETE, READ, READP | SGM535 | Multiple |
| TBLFILE | READ (via TBLF03/TBLF04) | SGM535 | Validation blocks |

---

## Section 16: Error Handling

### 16.1 Application Error Messages

| ID | Message Text (verbatim) | Trigger | Note |
|---|---|---|---|
| ERR,1 | "Opening hour code must be entered." | WOPCOD is blank | -- |
| ERR,2 | "Openign hour code is not valid." | WOPCOD not in SGMOPH | Typo in source: "Openign" |
| ERR,3 | "Day code must be entered." | WOPDAY is blank | -- |
| ERR,4 | "Day code must between 1 to 7." | WOPDAY not in SZDAYC table | Missing "be" in message |
| ERR,5 | "Start time must be entered." | WOPSTI = 0 | -- |
| ERR,6 | "Start time must be between 0800 and 2100." | WOPSTI out of range | -- |
| ERR,7 | "End time must be entered." | WOPETI = 0 | -- |
| ERR,8 | "End time must be between 0800 and 2200." | WOPETI out of range | -- |
| ERR,9 | "End time must be >= Start time." | WOPETI < WOPSTI | -- |
| ERR,10 | "Open hour type must be entered." | WOPTYP is blank | -- |
| ERR,11 | "Opend hour type is not valid." | WOPTYP not in SOPTYP table | Typo in source: "Opend" |
| ERR,12 | "Determine who is using subject no. before pressing Cmd 05" | Record lock conflict (passed to DEV500) | Unusual text; references "subject no." which is not applicable here -- possible copy-paste from another module |

### 16.2 System Error Handling

| Mechanism | Description |
|---|---|
| Record Lock (IN98) | Chain with result code 2 indicator 98; invokes DEV500 for user dialog |
| EOF/BOF on Roll | Indicator 55 wraps navigation gracefully; no crash |
| No MONITOR blocks | OPM RPG -- no structured exception handling |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level authentication | Calling menu (not in this program) | SGM535CL does not call SGM580; security is applied at the menu level before this program is invoked |
| Record lock handling | DEV500 | Prevents simultaneous update of the same SGMOPD record by two users |
| Cmd24 Delete guard | DDS N51 condition | Delete command only appears on SCRN2 when in existing-record mode |

**Security Risk Note:** No explicit user authentication (SGM580) is performed within SGM535CL or SGM535. The program relies entirely on the calling menu to enforce access control. Any user who can directly CALL SGM535CL bypasses all access restrictions.

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (YMACA1 or equivalent) | User | SGM535CL |
| 1 | SGM535CL | Menu | SGM535 |
| 2 | SGM535 | SGM535CL | DATE10, SGM547, SGM548, TBLF03, TBLF04, DEV500, SBMPGM |
| 3 | SGM547 | SGM535 (Cmd02) | DATE10, MENUCTL |
| 3 | SGM548 | SGM535 (Cmd03) | DATE10, MENUCTL |
| 3 | TBLF03 | SGM535 (day code and type popups) | TBLFILE |
| 3 | TBLF04 | SGM535 (day code and type validation) | TBLFILE |
| 3 | DEV500 | SGM535 (record lock) | External -- available in CTLSRC |
| 3 | SBMPGM | SGM535 PRINT subroutine | SGM536 (batch job) |
| 4 | SGM536 | SBMPGM (batch) | SGMOPH, SGMOPD, SGM536RP |

![Figure 3 -- SGM535 Program Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## Section 19: Component Dependency Diagram

![Figure 2 -- SGM535 Component Dependency Diagram](diagrams/fig2_component_graph.jpg)

### 19.1 Textual Dependency Map

| Component | Depends On |
|---|---|
| SGM535CL (CL Controller) | SGM535 |
| SGM535 (RPG Main) | SGM535FM, MENUCTL, SGMOPH, SGMOPD, DATE10, SGM547, SGM548, TBLF03, TBLF04, DEV500, SBMPGM |
| SGM547 (Header Search) | SGM547FM, MENUCTL, SGMOPH, DATE10 |
| SGM548 (Detail Search) | SGM548FM, MENUCTL, SGMOPH, SGMOPD, DATE10 |
| SGM536 (Batch Print) | SGM536RP, MENUCTL, SGMOPH, SGMOPD |
| TBLF03 / TBLF04 | TBLFILE (reference table) |
| DEV500 | External (CTLSRC) -- source not in SCSRC |
| DATE10 | External (CTLSRC) -- source not in SCSRC |
| SBMPGM | External (CTLSRC) -- source not in SCSRC |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation Layer | SGM535FM (SCRN1, SCRN2), SGM547FM, SGM548FM | 24x80 green-screen display files; two record formats per file |
| Business Logic Layer | SGM535 (main RPG program) | Two-screen flow control, tentative-write pattern, navigation, delete guard |
| Validation Layer | SGM535 (validation blocks), TBLF04 (SZDAYC and SOPTYP) | Input validation for all 5 user-entered fields; reference table checks |
| Reference Data Layer | TBLF03 (popup), TBLF04 (validation), TBLFILE | Generic reference table service; partitioned by table name |
| Data Access Layer | SGMOPH (read), SGMOPD (full CRUD), MENUCTL (read) | Direct file I/O via OPM RPG F-spec operations |
| Database Layer | SGMOPH, SGMOPD | Physical files; SGMOPD has UNIQUE composite key |
| Utility Layer | DATE10, DEV500, SBMPGM | Date utility, record lock handler, batch submission |
| Batch Layer | SGM536, SGM536RP | Background printing of all opening hours data |
| Search Layer | SGM547, SGM548 | Interactive popup programs for code and detail selection |

---

## Section 21: Diagram Index

| Figure | Description | File |
|---|---|---|
| fig1_process_flow.jpg | SCRN1/SCRN2 two-screen process flow with all command key routes | diagrams\fig1_process_flow.jpg |
| fig2_component_graph.jpg | Component dependency graph grouped by type (CLP/RPG/DSPF/DB/Util) | diagrams\fig2_component_graph.jpg |
| fig3_call_hierarchy.jpg | SGM535CL to SGM535 to all callee programs | diagrams\fig3_call_hierarchy.jpg |
| fig4_erd.jpg | ERD: SGMOPH/SGMOPD/TBLFILE/MENUCTL relationships | diagrams\fig4_erd.jpg |

---

## Section 22: Technical Observations

### 22.1 Code Complexity

| Metric | Value | Assessment |
|---|---|---|
| Total source lines | 404 (RPG) + 134 (DDS) + 10 (CL) | Medium complexity |
| Subroutines | 2 (PRINT, INITS2) | Low modularity |
| Indicators used | 15 unique indicators | Medium complexity |
| External program calls | 8 distinct programs | Medium coupling |
| File operations | 4 files; full CRUD on SGMOPD | Standard for maintenance program |
| Validation rules | 11 distinct validation checks across 2 screens | Thorough validation |

### 22.2 Notable Patterns

- **Tentative-write pattern:** Skeleton record written on SCRN1 Accept; deleted on SCRN2 Cancel. This is a common pattern in this codebase. Risk: if the job terminates abnormally between SCRN1 Accept and SCRN2 Accept, an orphan skeleton record (SOPETI=0, SOPTYP=blank) will remain in SGMOPD.
- **Roll navigation:** Unusual feature for a maintenance program; allows the user to browse all detail records without returning to a search screen.
- **ERR,12 anomaly:** The error message text "Determine who is using subject no. before pressing Cmd 05" appears to have been copied from another module. The reference to "subject no." is not applicable to opening hours detail. This message is passed to DEV500 as the warning text for record lock conflicts.

### 22.3 Known Typos in Error Messages

The following error messages contain confirmed source-code typos (verbatim preservation -- do not correct):

| ERR | Typo | Correct Form |
|---|---|---|
| ERR,2 | "Openign hour code is not valid." | "Opening hour code is not valid." |
| ERR,11 | "Opend hour type is not valid." | "Opening hour type is not valid." |

### 22.4 Hard-coded Values

| Value | Location | Purpose |
|---|---|---|
| 0800 | SGM535.rpg start and end time range checks | Minimum allowed time |
| 2100 | SGM535.rpg start time range check | Maximum allowed start time |
| 2200 | SGM535.rpg end time range check | Maximum allowed end time |
| 'SGM536' | PRINT subroutine SBMPGM call | Batch print program name |
| 'SZDAYC' | TBLF03/TBLF04 calls for day code | Table name partition for day codes |
| 'SOPTYP' | TBLF03/TBLF04 calls for hour type | Table name partition for opening hour types |
| 1 | MENUCTL CHAIN key | Always chains record 1 for screen header |

### 22.5 Missing Dependencies (High Migration Risk)

| Program | Library | Risk |
|---|---|---|
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC); critical for date display |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC); critical for concurrent access |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC); required for batch print |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC); required for popups |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC); required for validation |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMOPH | PF | Available | Opening Hours Header; BIBASSRC/SCSRC |
| SGMOPD | PF | Available | Opening Hours Detail; BIBASSRC/SCSRC |
| MENUCTL | PF | Available (CTLSRC) | Screen header control file |
| TBLFILE | PF | Available (MMSRC) | Generic reference table |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM535CL | CLP | Available | BIBASSRC/SCSRC |
| SGM535 | RPG OPM | Available | BIBASSRC/SCSRC |
| SGM547 | RPG OPM | Available | BIBASSRC/SCSRC; opening hour header search |
| SGM548 | RPG OPM | Available | BIBASSRC/SCSRC; opening hour detail search |
| SGM536 | RPG OPM | Available | BIBASSRC/SCSRC; batch print |
| DATE10 | RPG/Util | Available (CTLSRC) | Date utility with century |
| TBLF03 | RPG OPM | Available (MMSRC) | Reference table popup |
| TBLF04 | RPG OPM | Available (MMSRC) | Reference table validation |
| DEV500 | RPG/Util | Available (CTLSRC) | Record lock handler |
| SBMPGM | CL/Util | Available (CTLSRC) | Batch job submission utility |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM535FM | DSPF | Available | BIBASSRC/SCSRC; two record formats SCRN1+SCRN2 |
| SGM547FM | DSPF | Available | BIBASSRC/SCSRC; header search subfile |
| SGM548FM | DSPF | Available | BIBASSRC/SCSRC; detail search subfile |

### A.4 Printer Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM536RP | PRTF | Available | BIBASSRC/SCSRC; used by SGM536 batch print |

### A.5 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 4 | 4 | 0 |
| Programs | 10 | 10 (3 in CTLSRC, 2 in MMSRC) | 0 |
| Display Files | 3 | 3 | 0 |
| Printer Files | 1 | 1 | 0 |
| **Total** | **18** | **18** | **0** |

**Note:** All dependencies are available. Programs in CTLSRC and MMSRC are considered available per the project dependency rule.

---

## Appendix B: Source Code Listing

### B.1 File Index

| Section | File | Lines | Type |
|---|---|---|---|
| B.1 | SGM535CL.clp | 10 | CL Controller |
| B.2 | SGM535.rpg | 404 | OPM RPG Main |
| B.3 | SGM535FM.dspf | 134 | DDS Display File |
| B.4 | SGMOPH.pf | 11 | DDS Physical File |
| B.5 | SGMOPD.pf | 10 | DDS Physical File |

### B.2 SGM535CL (10 lines) -- CL Controller

```
/*===================================================================*/
             PGM
             DCL        VAR(&OPCOD) TYPE(*CHAR) LEN(3) VALUE(' ')

/*===================================================================*/
/*   Opening Hours Details Maintenance                               */
/*===================================================================*/

             CALL       PGM(SGM535) PARM(&OPCOD)
 END:        ENDPGM
```

### B.3 SGM535FM (134 lines) -- DDS Display File

Source available in staged file: `01_SOURCE_FILE\05_Opening_Hours_Administration\SGM535FM.dspf`

### B.4 SGMOPH (11 lines) -- Opening Hours Header PF

```
     A                                      UNIQUE
     A          R RSGMOPH                   TEXT('Opening Hrs Header')
     A            SOPCOD         3          COLHDG('Opening Hr Code')
     A            SOPDSC        40          COLHDG('Description')
     A            SOHCDT         8  0       COLHDG('Created Date')
     A            SOHCTI         6  0       COLHDG('Created Time')
     A            SOHCID         5  0       COLHDG('Created By')
     A            SOHUDT         8  0       COLHDG('Updated Date')
     A            SOHUTI         6  0       COLHDG('Updated Time')
     A            SOHUID         5  0       COLHDG('Updated By')
     A          K SOPCOD
```

### B.5 SGMOPD (10 lines) -- Opening Hours Detail PF

```
     A                                      UNIQUE
     A          R RSGMOPD                   TEXT('Opening Hrs Details')
     A            SOPCOD         3          COLHDG('Opening Hr Code')
     A            SOPDAY         1          COLHDG('Day Code')
     A            SOPSTI         4  0       COLHDG('Start Time')
     A            SOPETI         4  0       COLHDG('End Time')
     A            SOPTYP         1          COLHDG('Open Hour Type')
     A          K SOPCOD
     A          K SOPDAY
     A          K SOPSTI
```

---

## Appendix C: Prompt Version History

| Version | Date | Changes |
|---|---|---|
| 1.0 | December 2026 | Initial 22-section functional specification generated from staged source files; all source facts confirmed from live BIBASSRC/SCSRC members |
| 2.0 | December 2026 | Re-generated as Markdown (.md) format with diagram placeholders; source re-read to verify all details |

---

## Appendix D: Program Call Matrix

### D.1 SGM535CL (1 called program)

| # | Called Program |
|---|---|
| 1 | SGM535 |

### D.2 SGM535 (8 called programs)

| # | Called Program | Purpose |
|---|---|---|
| 1 | DATE10 | Get current date with century |
| 2 | SGM547 | Opening hour header search popup |
| 3 | SGM548 | Opening hour detail search popup |
| 4 | TBLF03 | Reference table popup (day code and type) |
| 5 | TBLF04 | Reference table validation (day code and type) |
| 6 | DEV500 | Record lock handler |
| 7 | SBMPGM | Submit batch print job |
| (batch) | SGM536 | Batch print program (invoked via SBMPGM) |

### D.3 Summary Statistics

| Caller | Called Count |
|---|---|
| SGM535CL | 1 |
| SGM535 | 8 (direct) |
| **Total unique** | **9** |

### D.4 Unique Called Programs

DATE10, SGM547, SGM548, TBLF03, TBLF04, DEV500, SBMPGM, SGM536
