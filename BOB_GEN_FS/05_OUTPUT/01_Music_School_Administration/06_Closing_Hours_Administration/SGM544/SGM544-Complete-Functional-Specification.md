# Closing Hours Information Maintenance
## Complete Functional Specification

**Module:** Closing Hours Information Maintenance
**Primary Program:** SGM544CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## Table of Contents

1. Executive Summary
2. Module Identity
3. Source Files Inventory
4. How to Access
5. Process Flow and Diagrams
6. Screen Descriptions
7. Screen 1 -- Closing Hour Code and Period Entry
8. Business Rules (embedded from Business Rules Wiki)
9. User Stories (embedded from User Stories document)
10. Screen 2 -- End Date / End Time / Type / Remark
11. Validation Rules
12. Navigation and Command Keys
13. Record Lock Handling
14. Batch Print
15. External Dependencies
16. Database Entities and ERD
17. Error Messages Reference
18. Security and Authorization
19. Process Flow Diagram
20. Modification History
21. Component and Call Hierarchy Diagram
22. Known Gaps and Modernisation Notes
23. Appendix A -- Dependency Availability

---

## 1. Executive Summary

The Closing Hours Information Maintenance module (SGM544CL) allows school administrators to record and maintain the specific periods during which a school location is closed. Each closing hour record is identified by a closing hour code (defined in a separate header module), a start date, and a start time. The detail record captures the end date, end time, closing type, and an optional remark.

The module uses a two-screen pattern. Screen 1 collects the identifying key (code, start date, start time). Screen 2 collects the remaining detail fields. A reference popup is available for selecting the closing type. Record navigation is supported by Roll keys and by two search popups. A batch print facility generates a closing hours report via a submitted background job.

No internal authentication is performed -- access is controlled by the IBM i job profile and menu security.

---

## 2. Module Identity

| Field | Value |
|---|---|
| Module Name | Closing Hours Information Maintenance |
| Primary Program | SGM544CL |
| RPG Main Program | SGM544 |
| Display File | SGM544FM |
| Menu Area | Music School Administration |
| Menu Option Number | 5 (Closing Hour Information) |
| Created By | Tay Lai Hoon Janice (TAYLH) |
| Created On | 22/12/2000 |
| Last Modified | 03/12/2015 (TAYLH -- delete restriction by date) |
| Program Type | OPM RPG (RPG/400, fixed-format) |
| Screen Size | 24x80 (*DS3) |

---

## 3. Source Files Inventory

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM544CL.clp | CL Controller | 10 | Declares &CLCOD=' ', calls SGM544 |
| SGM544.rpg | RPG OPM | 483 | Main two-screen maintenance program |
| SGM544FM.dspf | DDS DSPF | 145 | SCRN1 (code/date/time) + SCRN2 (end date/time/type/remark) |
| SGM544 (sub-programs) | Various | -- | SGM549, SGM550, SGM545, TBLF03, TBLF04, DEV500, SBMPGM, SGM525 |

**AS/400 Files Downloaded This Session:** None. All source files were already staged locally in `01_SOURCE_FILE\06_Closing_Hours_Administration\` prior to this session.

---

## 4. How to Access

| Menu | Menu Number | Called Program | Parameter |
|---|---|---|---|
| Music School Administration | 5 | SGM544CL | (none) |

The SGM544CL controller declares a 3-character closing code variable as blank and passes it directly to SGM544. The controller does not call any authentication program.

---

## 5. Process Flow and Diagrams

### Process Flow Diagram

```mermaid
flowchart TD
    A[SGM544CL called from menu] --> B[Declare closing code as blank]
    B --> C[Call SGM544]
    C --> D[Open MENUCTL - get school name and footer]
    D --> E[Call DATE10 - get current date with century]
    E --> F[Call DAT507 - convert to YYYYMMDD]
    F --> G[Display Screen 1]
    G --> H{Command key}
    H -- Cmd01 --> I[Exit - set LR on]
    H -- Cmd02 --> J[Call SGM549 - closing code search popup]
    J --> G
    H -- Cmd03 --> K[Call SGM550 - detail record search popup]
    K --> M[Navigate to GETREC - load existing record]
    H -- Cmd05 --> L[PRINT subroutine - call SBMPGM with SGM545]
    L --> G
    H -- Roll keys --> N[Navigate SGMCLD forward or backward]
    N --> G
    H -- Cmd07 --> O[Validate Screen 1 fields]
    O --> P{Validation passed}
    P -- No --> G
    P -- Yes --> Q[CHAIN SGMCLD by composite key]
    Q --> R{Record locked}
    R -- Yes --> S[Call DEV500 - lock warning]
    S --> Q
    R -- No --> M
    M --> T{Record found}
    T -- No --> U[Tentative WRITE to SGMCLD]
    T -- Yes --> V[Check start date after today - set IN71]
    U --> W[Display Screen 2]
    V --> W
    W --> X{Command key on Screen 2}
    X -- Cmd01 --> Y{New record tentative}
    Y -- Yes --> Z[DELETE tentative record]
    Z --> G
    Y -- No --> ZA[UNLOCK SGMCLD]
    ZA --> G
    X -- Cmd24 --> ZB[DELETE record - only if IN71 on]
    ZB --> G
    X -- Cmd07 --> ZC[Validate Screen 2 fields]
    ZC --> ZD{Validation passed}
    ZD -- No --> W
    ZD -- Yes --> ZE[CHAIN SGMCLD for update - UPDATR]
    ZE --> G
```

**Diagram Placeholder:**
![Process Flow - Closing Hours Information Maintenance](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

### Screen 1 -- Closing Hour Code and Period Entry (SGM544-1)

Screen 1 collects the identifying key for a closing hour record. It is the entry point for all interactions: creating new records, updating existing ones, navigating records, and accessing search popups.

| Row | Col | Label | Field | Type | Notes |
|---|---|---|---|---|---|
| 1 | 3 | SGM544-1 | (literal) | | Screen ID |
| 1 | 18 | (school name) | CTLCTR | Output | From MENUCTL record 1 |
| 1 | 65 | Date: | SCDATE | Output | Current date DDMMYYYY (from DATE10) |
| 2 | 18 | Closing Hours Information Maintenance | (literal) | | Note: title contains "Informatin" typo in DDS |
| 7 | 11 | Closing Hour Code: | WCLCOD | Input/Output | 3A |
| 7 | 38 | (description) | WCLDSC | Output | Retrieved from SGMCLH |
| 9 | 11 | Start Date: | VCLSDT | Input | 8Y0 displayed as DD/MM/YYYY |
| 11 | 11 | Start Time: | WCLSTI | Input | 4Y0 displayed as HH:MM |
| 19 | 12 | (error message) | ERROR | Output | Flashing, highlighted |
| 21 | 3 | (screen footer) | CTLSCR | Output | From MENUCTL record 1 |
| 22-23 | | Command key legends | | | Cmd01, Cmd02, Cmd03, Cmd05, Cmd07, Roll |

**Command Keys -- Screen 1:**

| Key | Label | Action |
|---|---|---|
| Cmd 01 (F1) | Return | Exit the program |
| Cmd 02 (F2) | Srch Clsing Hr Cde | Open SGM549 closing code search popup |
| Cmd 03 (F3) | Srch Clsing Hr Info | Open SGM550 detail record search popup |
| Cmd 05 (F5) | Print File | Submit SGM545 batch report via SBMPGM |
| Cmd 07 (F7) | Accept | Validate and proceed to Screen 2 |
| Roll Up (F8) | Roll keys to Page | Move to next record in SGMCLD |
| Roll Down (F7-alt) | Roll backward | Move to previous record in SGMCLD |

---

## 7. Screen 2 -- End Date / End Time / Type / Remark (SGM544-2)

Screen 2 is displayed after Screen 1 is accepted. It shows the key fields (code, start date, start time) as read-only output, and allows entry of the remaining detail: end date, end time, closing type, and remark.

| Row | Col | Label | Field | Type | Notes |
|---|---|---|---|---|---|
| 1 | 3 | SGM544-2 | (literal) | | Screen ID |
| 1 | 18 | (school name) | CTLCTR | Output | From MENUCTL |
| 7 | 11 | Closing Hour Code: | WCLCOD | Output | Yellow; read-only on Screen 2 |
| 7 | 38 | (description) | WCLDSC | Output | Pink; read-only |
| 9 | 11 | Start Date: | VCLSDT | Output | Read-only; DDMMYYYY display |
| 11 | 11 | Start Time: | WCLSTI | Output | Read-only; HH:MM display |
| 13 | 11 | End Date: | VCLEDT | Input | 8Y0 as DD/MM/YYYY |
| 15 | 11 | End Time: | WCLETI | Input | 4Y0 as HH:MM |
| 17 | 11 | Closing Type: | WCLTYP | Input | 1A; '?' opens TBLF03 popup |
| 17 | 33 | ? | (literal) | | Blue; hints that '?' activates popup |
| 17 | 35 | (type description) | WCLTYT | Output | Returned by TBLF04 lookup |
| 19 | 11 | Remark: | WCDDSC | Input | 40A; optional free text |
| 21 | 12 | (error message) | ERROR | Output | Flashing, highlighted |

**Command Keys -- Screen 2:**

| Key | Label | Condition | Action |
|---|---|---|---|
| Cmd 01 (F1) | Return | Always | Cancel; delete tentative record if new |
| Cmd 07 (F7) | Accept | Always | Validate and save |
| Cmd 24 (F24) | Delete | Only if start date > today (*IN71 and not *IN51) | Delete the record and return to Screen 1 |

---

## 8. Business Rules

The following business rules govern this module. Refer to `SGM544-Business-Rules-Wiki.md` for the full narrative for each rule.

| Rule | Title | Screen | Condition |
|---|---|---|---|
| BR-001 | Closing Hour Code Must Be Entered | Screen 1 | Blank code |
| BR-002 | Closing Hour Code Must Exist in Header File | Screen 1 | Code not in SGMCLH |
| BR-003 | Start Date Must Be Entered | Screen 1 | Zero start date |
| BR-004 | Start Date Must Be a Valid Calendar Date | Screen 1 | SGM525 validation fails |
| BR-005 | Start Date Must Be Within Acceptable Year Range | Screen 1 | DAT506 validation fails |
| BR-006 | Start Time Must Be Between 08:00 and 20:30 | Screen 1 | Zero or outside 0800-2030 |
| BR-007 | End Date Must Be Entered | Screen 2 | Zero end date |
| BR-008 | End Date Must Be a Valid Calendar Date | Screen 2 | SGM525 validation fails |
| BR-009 | End Date Must Be Within Acceptable Year Range | Screen 2 | DAT506 validation fails |
| BR-010 | End Date Must Be On or After Start Date | Screen 2 | End date less than start date |
| BR-011 | End Time Must Be Between 08:30 and 21:00 and Not Before Start Time | Screen 2 | Zero, outside range, or less than start time |
| BR-012 | Delete Permitted Only When Start Date Is After Today | Screen 2 | *IN71 controls Cmd 24 visibility |
| BR-013 | Cmd 01 Cancel Cleans Up Tentative Record | Screen 2 | New record (*IN51 is ON) |
| BR-014 | Code Search via SGM549 Popup | Screen 1 | Cmd 02 |
| BR-015 | Detail Search via SGM550 Popup | Screen 1 | Cmd 03 |
| BR-016 | Closing Type Must Be Entered | Screen 2 | Blank closing type |
| BR-017 | Closing Type Must Be Valid; Popup Available for '?' | Screen 2 | TBLF04 validation; TBLF03 popup |
| BR-018 | Print Triggered via Cmd 05 | Screen 1 | Cmd 05 |
| BR-019 | Roll Keys Navigate Detail Records | Screen 1 | Roll Up / Roll Down |

---

## 9. User Stories

The following user stories define the expected behaviour of this module from the user's perspective. Refer to `SGM544-User-Stories.md` for full acceptance criteria.

| Story | Title | Priority | Key Business Rules |
|---|---|---|---|
| US-001 | Enter a New Closing Hour Record | P0 | BR-001 to BR-011, BR-013, BR-016, BR-017 |
| US-002 | Update an Existing Closing Hour Record | P0 | BR-002, BR-007 to BR-011, BR-016, BR-017 |
| US-003 | Delete a Closing Hour Record | P1 | BR-012, BR-013 |
| US-004 | Search for a Closing Hour Code | P1 | BR-014 |
| US-005 | Search for a Closing Hour Detail Record | P1 | BR-015 |
| US-006 | Select a Closing Type Using the Reference Popup | P0 | BR-016, BR-017 |
| US-007 | Print the Closing Hours Report | P2 | BR-018 |
| US-008 | Navigate Records Using Roll Keys | P2 | BR-019 |

---

## 10. Validation Rules

| Field | Rule | Error Number | Error Message |
|---|---|---|---|
| Closing Hour Code | Must not be blank | ERR,01 | Opening hour code must be entered. |
| Closing Hour Code | Must exist in SGMCLH | ERR,02 | Openign hour code is not valid. |
| Start Date | Must not be zero | ERR,03 | Start date must be entered. |
| Start Date | Must be valid DDMMYYYY | ERR,04 | Start date is invalid. |
| Start Date | Must be within year range | (from DAT506) | (message text supplied by DAT506) |
| Start Time | Must not be zero | ERR,05 | Start time must be entered. |
| Start Time | Must be 0800-2030 | ERR,06 | Start time must be between 0800 and 2030. |
| End Date | Must not be zero | ERR,07 | End date must be entered. |
| End Date | Must be valid DDMMYYYY | ERR,08 | End date is invalid. |
| End Date | Must be within year range | (from DAT506) | (message text supplied by DAT506) |
| End Date | Must be >= Start Date | ERR,09 | End date must be >= start date. |
| End Time | Must not be zero | ERR,10 | End time must be entered. |
| End Time | Must be 0830-2100 | ERR,11 | End time must be between 0830 and 2100. |
| End Time | Must be >= Start Time | ERR,12 | End time must be >= Start time. |
| Closing Type | Must not be blank | ERR,14 | Closing type must be entered. |
| Closing Type | Must be valid code in SCLTYP table | ERR,15 | Closing type is not valid. |

**Source Code Typos (verbatim):** ERR,01 reads "Opening" (not "Closing"); ERR,02 reads "Openign" (misspelled "Opening" and wrong header word). These are present in the compiled program.

---

## 11. Navigation and Command Keys

### Screen 1

| Command | Indicator | Action |
|---|---|---|
| Cmd 01 (KA) | | Exit -- set LR on |
| Cmd 02 (KB) | | SGM549 search popup -- returns code and description |
| Cmd 03 (KC) | | SGM550 detail search popup -- returns code, start date, start time; navigates to GETREC |
| Cmd 05 (KE) | | PRINT subroutine -- SBMPGM calls SGM545 |
| Cmd 07 (KG) | | Accept -- validate Screen 1 fields, proceed to GETREC/Screen 2 |
| Roll Up (88) | | READ SGMCLD -- advance to next record |
| Roll Down (89) | | READP SGMCLD -- move to previous record |

### Screen 2

| Command | Indicator | Action |
|---|---|---|
| Cmd 01 (KA) | | Cancel -- delete tentative record (*IN51) if new; UNLOCK; return to Screen 1 |
| Cmd 07 (KG) | | Accept -- validate Screen 2; CHAIN for update; UPDATR; return to Screen 1 |
| Cmd 24 (KY) | *IN71 and not *IN51 | Delete -- CHAIN SGMCLD; DELETE; return to Screen 1 |

---

## 12. Record Lock Handling

When SGM544 chains SGMCLD with the composite key and encounters a locked record (*IN98 is ON), the DEV500 record lock handler is called with:

| Parameter | Value |
|---|---|
| Program Name | 'SGM544' |
| File Name | 'SGMCLD' |
| CMD01 (allow cancel) | 'Y' |
| Warning Message | ERR,13: "Determine who is using subject no. before pressing Cmd 05" |

DEV500 returns CMDKEY = '1' (cancel) or any other value (retry). On cancel, control goes to SCR01. On retry, the CHAIN is reattempted via the RETRY tag.

**Note:** ERR,13 message text references "Cmd 05" which is the print key -- this is a copy-paste error from a related module. The lock occurs on the GETREC CHAIN, which is unrelated to Cmd 05.

---

## 13. Batch Print

The PRINT subroutine in SGM544 calls SBMPGM with parameter 'SGM545' (10 characters) to submit the closing hours batch report to the job queue. No date range or other parameters are passed. The report is submitted with the SBMPGM default job queue configuration.

---

## 14. External Dependencies

| Program or File | Purpose | Availability |
|---|---|---|
| SGMCLH | Closing Hour Header (validation and description) | Available -- BIBASSRC/SCSRC |
| SGMCLD | Closing Hour Detail (full CRUD) | Available -- BIBASSRC/SCSRC |
| MENUCTL | Screen header control file | Available -- BIBASSRC/CTLSRC |
| SGM549 | Closing hour code search popup | Available -- BIBASSRC/SCSRC |
| SGM550 | Closing hour detail search popup | Available -- BIBASSRC/SCSRC |
| SGM545 | Batch closing hours report | Available -- BIBASSRC/SCSRC |
| SGM525 | Date validity check (DDMMYYYY) | Available -- BIBASSRC/SCSRC |
| TBLF03 | Reference table selection popup | Available -- BIBASSRC/MMSRC |
| TBLF04 | Reference table description lookup | Available -- BIBASSRC/MMSRC |
| SBMPGM | Batch job submission utility | Available -- BIBASSRC/CTLSRC |
| DEV500 | Record lock handler | Available -- BIBASSRC/CTLSRC |
| DATE10 | Current date with century | **Not found in BIBASSRC -- HIGH migration risk** |
| DAT507 | Date format conversion (DMY/YMD) | **Not found in BIBASSRC -- HIGH migration risk** |
| DAT506 | Year range validation | **Not found in BIBASSRC -- HIGH migration risk** |

---

## 15. Database Entities and ERD

Refer to `SGM544-ERD.md` for the full entity relationship diagram and attribute descriptions.

**Entity Summary:**

| Entity | File | Key Fields | Access Type |
|---|---|---|---|
| Closing Hour Header | SGMCLH | SCLCOD (3A) | Read-only |
| Closing Hour Detail | SGMCLD | SCLCOD + SCLSDT + SCLSTI | Full CRUD |
| Screen Header Control | MENUCTL | Record 1 | Read-only |
| Closing Type Reference | TBLFILE (SCLTYP) | TBLNAM + TBLVAL | Read via TBLF03/TBLF04 |

**ERD Diagram Placeholder:**
![ERD - Closing Hours Information Maintenance](diagrams/fig_erd.jpg)

---

## 16. Error Messages Reference

| Number | Message Text | Trigger |
|---|---|---|
| ERR,01 | Opening hour code must be entered. | Closing code blank on Screen 1 (source text has wrong keyword "Opening") |
| ERR,02 | Openign hour code is not valid. | Closing code not in SGMCLH (source text has typo "Openign") |
| ERR,03 | Start date must be entered. | Start date zero |
| ERR,04 | Start date is invalid. | SGM525 date validation fails |
| ERR,05 | Start time must be entered. | Start time zero |
| ERR,06 | Start time must be between 0800 and 2030. | Start time out of range |
| ERR,07 | End date must be entered. | End date zero |
| ERR,08 | End date is invalid. | SGM525 end date validation fails |
| ERR,09 | End date must be >= start date. | End date before start date |
| ERR,10 | End time must be entered. | End time zero |
| ERR,11 | End time must be between 0830 and 2100. | End time out of range |
| ERR,12 | End time must be >= Start time. | End time less than start time |
| ERR,13 | Determine who is using subject no. before pressing Cmd 05 | Record lock on SGMCLD (message text references wrong key -- copy error from related module) |
| ERR,14 | Closing type must be entered. | Closing type blank |
| ERR,15 | Closing type is not valid. | Closing type not in SCLTYP reference table |

---

## 17. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access module | IBM i job profile + menu authority | No internal authentication program called |
| Read closing hour codes | Object read authority to SGMCLH | Required for code validation |
| Maintain closing hour details | Object update/delete authority to SGMCLD | Required for create, update, delete |
| Delete records | Object delete authority to SGMCLD + start date after today | Business rule restricts delete to future-dated records only |
| Submit print job | Authority to SBMPGM and job queue | Required for Cmd 05 print trigger |

---

## 18. Modification History

| Date | Author | Description |
|---|---|---|
| 22/12/2000 | TAYLH | Program created (original release) |
| 29/12/2000 | TAYLH | Initial refinements |
| 01/06/2005 | TAYLH | Added fields in SGMCLD: closing type (SCLTYP) and description (now SCLREM) |
| 24/11/2005 | TAYLH | Added '?' prompt beside Closing Type field on Screen 2 |
| 16/02/2006 | TAYLH | Renamed SCDDSC to SCLREM (remark field) |
| 03/12/2015 | TAYLH | Restricted delete function -- Cmd 24 only shown when start date is after today (*IN71 guard) |

---

## 19. Component and Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> SGM544CL
    SGM544CL --> SGM544
    SGM544 --> MENUCTL[(MENUCTL\nScreen Header Control)]
    SGM544 --> DATE10[DATE10\nCurrent Date Utility]
    SGM544 --> DAT507[DAT507\nDate Format Conversion]
    SGM544 --> DAT506[DAT506\nYear Range Validation]
    SGM544 --> SGM525[SGM525\nDate Validity Check]
    SGM544 --> SGM549[SGM549\nClosing Code Search Popup]
    SGM544 --> SGM550[SGM550\nDetail Record Search Popup]
    SGM544 --> DEV500[DEV500\nRecord Lock Handler]
    SGM544 --> TBLF03[TBLF03\nReference Table Popup]
    SGM544 --> TBLF04[TBLF04\nReference Table Lookup]
    SGM544 --> SBMPGM[SBMPGM\nBatch Job Submission]
    SBMPGM --> SGM545[SGM545\nBatch Closing Hours Report]
    SGM544 --> SGMCLH[(SGMCLH\nClosing Hour Header)]
    SGM544 --> SGMCLD[(SGMCLD\nClosing Hour Detail)]
```

**Diagram Placeholder:**
![Component and Call Hierarchy](diagrams/fig2_component_graph.jpg)

---

## 20. Known Gaps and Modernisation Notes

| Area | Detail | Risk Level |
|---|---|---|
| Tentative-write orphan risk | Record written at end of Screen 1; orphaned if job crashes before Screen 2 | Medium |
| Source code typos in error messages | ERR,01 and ERR,02 show "Opening" instead of "Closing"; ERR,02 also has "Openign" | Low (cosmetic) |
| Delete blocked for past-dated records | Cannot be corrected within this module; requires DFU or admin | Low |
| No internal authentication | No SGM580 call -- access controlled by menu only | Medium |
| DATE10, DAT507, DAT506 not in BIBASSRC | Missing date utilities are HIGH-risk for modernisation | HIGH |
| *IN27 indicator never SET | Remark field highlight on Screen 2 never activates | Low |
| DEV500 error message text incorrect | ERR,13 references "Cmd 05" but fires on record lock during CHAIN, not on Cmd 05 | Low |

---

## 21. Appendix A -- Dependency Availability

| Program / File | Source Location | Availability |
|---|---|---|
| SGM544CL | BIBASSRC/SCSRC | Available |
| SGM544 | BIBASSRC/SCSRC | Available |
| SGM544FM | BIBASSRC/SCSRC | Available |
| SGMCLH | BIBASSRC/SCSRC | Available |
| SGMCLD | BIBASSRC/SCSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SGM549 | BIBASSRC/SCSRC | Available |
| SGM550 | BIBASSRC/SCSRC | Available |
| SGM545 | BIBASSRC/SCSRC | Available |
| SGM525 | BIBASSRC/SCSRC | Available |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | Unknown | Not found in BIBASSRC |
| DAT507 | Unknown | Not found in BIBASSRC |
| DAT506 | Unknown | Not found in BIBASSRC |
