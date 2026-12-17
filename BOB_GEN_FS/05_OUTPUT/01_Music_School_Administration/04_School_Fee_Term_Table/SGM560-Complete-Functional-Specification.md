# School Fee Term Code Maintenance
## Complete Functional Specification

**Module:** School Fee Term Code Maintenance
**Primary Program:** SGM560CL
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
7. Screen 1 -- Fee Term Code Entry
8. Business Rules (embedded from Business Rules Wiki)
9. User Stories (embedded from User Stories document)
10. Screen 2 -- Fee Term Detail Maintenance
11. Validation Rules
12. Navigation and Command Keys
13. Charge Indicator Reference Popup
14. Audit Trail
15. Batch Print
16. External Dependencies
17. Database Entities and ERD
18. Error Messages Reference
19. Security and Authorization
20. Modification History
21. Component and Call Hierarchy Diagram
22. Known Gaps and Modernisation Notes
23. Appendix A -- Dependency Availability

---

## 1. Executive Summary

The School Fee Term Code Maintenance module (SGM560CL) allows authenticated school administrators to maintain the fee term codes that define the charging schedules used by the school. Each fee term record specifies a starting month, the number of months to charge, and a charge indicator code that classifies the fee type.

The module uses a two-screen pattern. Screen 1 collects the fee term code for lookup or new entry. Screen 2 displays and allows editing of all detail fields. A search popup is available for navigating codes. A charge indicator popup is accessible by entering '?' in the charge indicator field. Roll keys allow sequential navigation through all records. Batch reporting is available via Cmd 05. Full audit trail (created by, created date/time, updated by, updated date/time) is maintained for every record.

Authentication is mandatory: SGM580 is called from the controller before the main program is invoked.

---

## 2. Module Identity

| Field | Value |
|---|---|
| Module Name | School Fee Term Code Maintenance |
| Primary Program | SGM560CL |
| RPG Main Program | SGM560 |
| Display File | SGM560FM |
| Search Subfile Program | SGM561 |
| Batch Report Program | SGM562 |
| Menu Area | Music School Administration |
| Menu Option Number | 2 (School Fee Term Code Maintenance) |
| Program Type | OPM RPG (RPG/400, fixed-format) |
| Screen Size | 24x80 (*DS3) |

---

## 3. Source Files Inventory

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM560CL.clp | CL Controller | 31 | Authenticates via SGM580; retrieves user number; calls SGM560 |
| SGM560.rpg | RPG OPM | 366 | Main two-screen maintenance program |
| SGM560FM.dspf | DDS DSPF | 158 | SCRN1 (code entry) + SCRN2 (detail maintenance with audit) |
| SGM561.rpg | RPG OPM | 155 | Fee term code search subfile |
| SGM561FM.dspf | DDS DSPF | 87 | Search subfile display file |
| SGM562.rpg | RPG OPM | 98 | Batch fee term table report |
| SGM562RP.prtf | DDS PRTF | 141 | Printer file for SGM562 |
| SGMFTM.pf | DDS PF | 14 | School Fee Term Table (master file) |
| SCHUSR.pf | DDS PF | 12 | School User Master (audit name resolution) |

**AS/400 Files Downloaded This Session:** None. All source files were already staged locally in `01_SOURCE_FILE\04_School_Fee_Term_Table\` prior to this session.

---

## 4. How to Access

| Menu | Menu Number | Called Program | Parameter |
|---|---|---|---|
| Music School Administration | 2 | SGM560CL | (none) |

The SGM560CL controller:
1. Retrieves the IBM i user profile name using RTVUSRPRF.
2. Calls SGM580 for authentication (school user, minimum access level 1, program reference 'STC505').
3. If authentication fails (CANCOD is not 'OK'), the controller goes to END and the program terminates without displaying any screens.
4. On successful authentication, calls SGM560 passing the authenticated user number (INNBR).

---

## 5. Process Flow and Diagrams

### Process Flow Diagram

```mermaid
flowchart TD
    A[SGM560CL called from menu] --> B[RTVUSRPRF - get IBM i user profile]
    B --> C[Call SGM580 - authenticate school user at min level 1]
    C --> D{CANCOD = OK}
    D -- No --> E[GO END - program terminates]
    D -- Yes --> F[Call SGM560 with INNBR user number]
    F --> G[Open MENUCTL - get school name]
    G --> H[Call DATE10 - get current date with century]
    H --> I[Display Screen 1]
    I --> J{Command key on Screen 1}
    J -- Cmd01 --> K[Exit - set LR on]
    J -- Cmd02 --> L[Call SGM561 - fee term code search popup]
    L --> I
    J -- Cmd05 --> M[PRINT subroutine - SBMPGM calls SGM562]
    M --> I
    J -- Roll keys --> N[READ or READP SGMFTM - navigate records]
    N --> I
    J -- Cmd07 --> O[Validate Screen 1 - fee term code]
    O --> P{Validation passed}
    P -- No --> I
    P -- Yes --> Q[CHAIN SGMFTM by fee term code]
    Q --> R{Record found}
    R -- Yes --> S[Load all fields to Screen 2 - edit mode]
    R -- No --> T[Blank Screen 2 - add mode, set ADDFLG=A]
    S --> U[Resolve user IDs to names via SCHUSR]
    U --> V[Display Screen 2]
    T --> V
    V --> W{Command key on Screen 2}
    W -- Cmd01 --> I
    W -- Cmd24 --> X[DELETE SGMFTM record - return to Screen 1]
    X --> I
    W -- Cmd07 --> Y[Validate Screen 2 fields]
    Y --> Z{Validation passed}
    Z -- No --> V
    Z -- Yes --> AA{Add or update}
    AA -- Add --> AB[Stamp audit - WRITE SGMFTM]
    AA -- Update --> AC[Stamp audit - CHAIN then UPDATR SGMFTM]
    AB --> I
    AC --> I
```

**Diagram Placeholder:**
![Process Flow - School Fee Term Code Maintenance](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

### Screen 1 -- Fee Term Code Entry (SGM560-1)

Screen 1 is the entry point. The user enters a fee term code to look up an existing record or presses Cmd 07 to begin adding a new one. Roll keys allow sequential browsing.

| Row | Col | Label | Field | Type | Notes |
|---|---|---|---|---|---|
| 1 | 3 | SGM560-1 | (literal) | | Screen ID |
| 1 | 18 | (school name) | CTLCTR | Output | From MENUCTL record 1 |
| 1 | 65 | Date: | SCDATE | Output | Current date DDMMYYYY |
| 2 | 18 | School Fee Term Code Maintenance | (literal) | | Screen title |
| 7 | 11 | Fee Term Code: | CHRCDE | Input/Output | 2Y0 |
| 7 | 38 | (description) | CHRDSC | Output | Retrieved from SGMFTM |
| 19 | 12 | (error) | ERROR | Output | Flashing, highlighted |
| 21 | 3 | (screen footer) | CTLSCR | Output | From MENUCTL record 1 |

**Command Keys -- Screen 1:**

| Key | Label | Action |
|---|---|---|
| Cmd 01 (F1) | Return | Exit the program |
| Cmd 02 (F2) | Search Fee Term | Open SGM561 search popup |
| Cmd 05 (F5) | Print File | Submit SGM562 batch report via SBMPGM |
| Cmd 07 (F7) | Accept | Validate code and proceed to Screen 2 |
| Roll Up (F8) | Roll keys to Page | Move to next record in SGMFTM |
| Roll Down | Roll backward | Move to previous record in SGMFTM |

---

## 7. Screen 2 -- Fee Term Detail Maintenance (SGM560-2)

Screen 2 is displayed after a successful Screen 1 Accept. It shows all fee term fields plus a full audit trail section.

| Row | Col | Label | Field | Type | Notes |
|---|---|---|---|---|---|
| 1 | 3 | SGM560-2 | (literal) | | Screen ID |
| 7 | 11 | Fee Term Code: | CHRCDE | Output | Read-only on Screen 2 |
| 9 | 11 | Description: | CHRDSC | Input | 40A; mandatory |
| 11 | 11 | Starting Month: | CHRSTR | Input | 2Y0; 0-12 |
| 13 | 11 | No. of Months Charge: | CHRMTH | Input | 2Y0; must not be zero |
| 15 | 11 | Charge Indicator: | CHRIND | Input | 1A; '?' opens TBLF03 popup |
| 15 | 35 | (indicator description) | CHRDES | Output | From TBLF04 lookup |
| (audit section) | | Created Date: | CREDAT | Output | DDMMYYYY from SFTCDT |
| (audit section) | | Created Time: | CRETI | Output | HHMMSS from SFTCTI |
| (audit section) | | Created By: | CRENAM | Output | Name from SCHUSR using SFTCID |
| (audit section) | | Updated Date: | UPDDAT | Output | DDMMYYYY from SFTUDT |
| (audit section) | | Updated Time: | UPDTI | Output | HHMMSS from SFTUTI |
| (audit section) | | Updated By: | UPDNAM | Output | Name from SCHUSR using SFTUID |

**Command Keys -- Screen 2:**

| Key | Label | Condition | Action |
|---|---|---|---|
| Cmd 01 (F1) | Return | Always | Return to Screen 1 without saving |
| Cmd 07 (F7) | Accept | Always | Validate and save (add or update) |
| Cmd 24 (F24) | Delete | Edit mode only (not new) | Delete the record and return to Screen 1 |

---

## 8. Business Rules

The following business rules govern this module. Refer to `SGM560-Business-Rules-Wiki.md` for the full narrative.

| Rule | Title | Screen | Condition |
|---|---|---|---|
| BR-001 | User Authentication Is Mandatory | Startup | SGM580 must return CANCOD='OK' |
| BR-002 | Minimum Access Level 1 Required | Startup | Via SGM580 with MINLVL=1 |
| BR-003 | Fee Term Code Must Not Be Zero | Screen 1 | CHRCDE = 0 |
| BR-004 | Fee Term Code Must Exist for Update or View | Screen 1 | CHRCDE not in SGMFTM |
| BR-005 | Roll Keys Navigate SGMFTM Sequentially | Screen 1 | Roll Up / Roll Down |
| BR-006 | Search Popup Returns Selected Code to Screen 1 | Screen 1 | Cmd 02 (SGM561) |
| BR-007 | Description Is Mandatory | Screen 2 | Blank CHRDSC |
| BR-008 | Starting Month Must Be Between 0 and 12 | Screen 2 | CHRSTR outside 0-12 |
| BR-009 | Number of Months to Charge Must Not Be Zero | Screen 2 | CHRMTH = 0 |
| BR-010 | Charge Indicator Must Not Be Blank | Screen 2 | Blank CHRIND |
| BR-011 | Charge Indicator Must Be a Valid Code from TBLFLD | Screen 2 | TBLF04 returns TBLYN not 'Y' |
| BR-012 | Audit Trail -- Created Timestamp and User Stamped on New Record | Screen 2 | Add mode |
| BR-013 | Audit Trail -- Updated Timestamp and User Stamped on Every Save | Screen 2 | Both add and update |
| BR-014 | Duplicate Fee Term Codes Are Not Permitted on Add | Screen 2 | ADDFLG='A' and code already in SGMFTM |
| BR-015 | Entering '?' Opens the Charge Indicator Popup | Screen 2 | CHRIND = '?' |

---

## 9. User Stories

The following user stories define the expected behaviour of this module from the user's perspective. Refer to `SGM560_User_Stories.md` for full acceptance criteria.

| Story | Title | Priority | Key Business Rules |
|---|---|---|---|
| US-001 | Authenticate Before Accessing Fee Term Table | P0 | BR-001, BR-002 |
| US-002 | Navigate the Fee Term Code Entry Screen | P0 | BR-003, BR-004, BR-005, BR-006 |
| US-003 | Search for a Fee Term Code by Description | P1 | BR-006 |
| US-004 | Add a New Fee Term Code | P0 | BR-007 to BR-015 |
| US-005 | Maintain an Existing Fee Term Record | P0 | BR-007 to BR-013 |
| US-006 | Delete a Fee Term Code | P1 | (Cmd 24) |
| US-007 | Print the Fee Term Table Report | P2 | (Cmd 05 / SGM562) |

---

## 10. Validation Rules

| Field | Rule | Error | Error Message |
|---|---|---|---|
| Fee Term Code | Must not be zero | ERR,1 | Fee Charge Code cannot be zero ! |
| Fee Term Code | Must exist in SGMFTM (edit mode) | ERR,3 | Fee Charge Code not exist, please check ! |
| Fee Term Code | Must NOT exist in SGMFTM (add mode) | ERR,7 | Fee Charge Code is already exist, \<ADD\> not allow ! |
| Description | Must not be blank | ERR,2 | Description cannot be blank ! |
| Starting Month | Must not be less than zero | ERR,4 | Starting Month cannot be less than zero ! |
| Starting Month | Must not exceed 12 | ERR,5 | Starting Month cannot be greater than 12 ! |
| Months to Charge | Must not be zero | ERR,6 | Number Of Months charge must specify ! |
| Charge Indicator | Must not be blank | ERR,9 | Charge Indicator must not be blank ! |
| Charge Indicator | Must be in SFTIND reference table | ERR,8 | Charge Indicator not exist, please check ! |

---

## 11. Navigation and Command Keys

### Screen 1

| Command | Action |
|---|---|
| Cmd 01 | Exit the program (set LR) |
| Cmd 02 | Open SGM561 search subfile popup; selected code returned to CHRCDE |
| Cmd 05 | PRINT subroutine -- SBMPGM submits SGM562 batch report |
| Cmd 07 | Accept -- validate CHRCDE; CHAIN SGMFTM; proceed to Screen 2 |
| Roll Up | READ SGMFTM -- advance to next record |
| Roll Down | READP SGMFTM -- move to previous record; SETGT/SETLL used at boundaries |

### Screen 2

| Command | Action |
|---|---|
| Cmd 01 | Return to Screen 1 without saving |
| Cmd 07 | Accept -- validate all Screen 2 fields; write (add) or update (edit) |
| Cmd 24 | Delete the current fee term record; return to Screen 1 |

---

## 12. Charge Indicator Reference Popup

When the user enters '?' in the Charge Indicator (CHRIND) field on Screen 2, the TBLF03 program is called with table name 'SFTIND'. The user can select a code from the interactive list. The selected code is returned to CHRIND. TBLF04 is then called to retrieve and display the description.

If the user does not enter '?', the entered code is validated directly by TBLF04. If TBLF04 returns TBLYN = 'Y', the description is populated. If not, ERR,8 is shown.

---

## 13. Audit Trail

SGM560 maintains a complete audit trail for every fee term record:

| Action | Fields Updated |
|---|---|
| New record (add) | SFTCDT (created date), SFTCTI (created time), SFTCID (created user ID), SFTUDT (updated date), SFTUTI (updated time), SFTUID (updated user ID) |
| Existing record update | SFTUDT (updated date), SFTUTI (updated time), SFTUID (updated user ID) |

Dates are stored in YYYYMMDD (YMD) format in the file. Display on Screen 2 uses DAT507 to convert to DDMMYYYY (DMY) format. The user ID (SFTCID / SFTUID) is the numeric user number passed in from the controller (INNBR from SGM580 authentication), not the IBM i user profile name. The user name is displayed by chaining SCHUSR with the numeric ID.

---

## 14. Batch Print

The PRINT subroutine in SGM560 calls SBMPGM with parameter 'SGM562' (10 characters) to submit the fee term table batch report. No date range or filter parameters are passed. The report lists all fee term codes with their descriptions, starting months, months to charge, and charge indicators. The report allows 30 detail lines per page before a new header is printed.

---

## 15. External Dependencies

| Program or File | Purpose | Availability |
|---|---|---|
| SGMFTM | School Fee Term Table (full CRUD) | Available -- BIBASSRC/SCSRC |
| SCHUSR | School User Master (audit name resolution) | Available -- BIBASSRC/SCSRC |
| MENUCTL | Screen header control file | Available -- BIBASSRC/CTLSRC |
| SGM561 | Fee term code search subfile | Available -- BIBASSRC/SCSRC |
| SGM562 | Batch fee term table report | Available -- BIBASSRC/SCSRC |
| TBLF03 | Charge indicator selection popup | Available -- BIBASSRC/MMSRC |
| TBLF04 | Charge indicator description lookup | Available -- BIBASSRC/MMSRC |
| TBLFLD | Charge indicator reference table (SFTIND partition) | Available -- BIBASSRC/MMSRC |
| SGM580 | School user authentication | **Not found in BIBASSRC -- HIGH migration risk** |
| DATE10 | Current date with century | **Not found in BIBASSRC -- HIGH migration risk** |
| DAT507 | Date format conversion (DMY/YMD) | **Not found in BIBASSRC -- HIGH migration risk** |
| SBMPGM | Batch job submission utility | **Not found in BIBASSRC -- HIGH migration risk** |

---

## 16. Database Entities and ERD

Refer to `SGM560-ERD.md` for the full entity relationship diagram and attribute descriptions.

**Entity Summary:**

| Entity | File | Key Fields | Access Type |
|---|---|---|---|
| School Fee Term | SGMFTM | SFTCHC (2,0) | Full CRUD |
| School User Master | SCHUSR | SCHNUM (5,0) | Read-only (audit name resolution) |
| Charge Indicator Reference | TBLFLD (SFTIND partition) | TBLNAM + TBLVAL | Read via TBLF03/TBLF04 |
| Screen Header Control | MENUCTL | Record 1 | Read-only |

**ERD Diagram Placeholder:**
![ERD - School Fee Term Code Maintenance](diagrams/fig_erd.jpg)

---

## 17. Error Messages Reference

| Error | Indicator Set | Message Text |
|---|---|---|
| ERR,1 | *IN21 | Fee Charge Code cannot be zero ! |
| ERR,2 | *IN22 | Description cannot be blank ! |
| ERR,3 | *IN21 | Fee Charge Code not exist, please check ! |
| ERR,4 | *IN23 | Starting Month cannot be less than zero ! |
| ERR,5 | *IN23 | Starting Month cannot be greater than 12 ! |
| ERR,6 | *IN24 | Number Of Months charge must specify ! |
| ERR,7 | *IN21 | Fee Charge Code is already exist, \<ADD\> not allow ! |
| ERR,8 | *IN25 | Charge Indicator not exist, please check ! |
| ERR,9 | *IN25 | Charge Indicator must not be blank ! |

---

## 18. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access module | School user account with minimum access level 1 for program STC505 | Enforced by SGM580 called from SGM560CL |
| Add / Update / Delete records | Same as access -- no additional role check | No second-level authorisation within SGM560 |
| Submit batch report | Same as access | No separate authorisation for Cmd 05 |

**Note:** SGM580 source is not in BIBASSRC. The exact authentication logic (CANCOD values, USRLVL hierarchy, what happens if the user is not registered) cannot be verified from available source.

---

## 19. Modification History

The SGM560 source header records the following modification history:

| Date | Author | Description |
|---|---|---|
| (original) | TAYLH | Program created |
| 29/12/2000 | TAYLH | Initial refinements |
| 01/06/2005 | TAYLH | Added fields in SGMCLD (type, desc) -- refers to related module; actual SGM560 field additions per Business Rules Wiki |
| 24/11/2005 | TAYLH | Added '?' prompt beside Charge Indicator field |
| 16/02/2006 | TAYLH | Renamed SCDDSC to SCLREM (remark field in related module) |

---

## 20. Component and Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> SGM560CL
    SGM560CL --> SGM580[SGM580\nSchool User Authentication]
    SGM560CL --> SGM560
    SGM560 --> MENUCTL[(MENUCTL\nScreen Header Control)]
    SGM560 --> DATE10[DATE10\nCurrent Date Utility]
    SGM560 --> DAT507[DAT507\nDate Format Conversion]
    SGM560 --> SGM561[SGM561\nFee Term Code Search Subfile]
    SGM560 --> TBLF03[TBLF03\nCharge Indicator Popup]
    SGM560 --> TBLF04[TBLF04\nCharge Indicator Lookup]
    SGM560 --> SBMPGM[SBMPGM\nBatch Job Submission]
    SBMPGM --> SGM562[SGM562\nBatch Fee Term Report]
    SGM560 --> SGMFTM[(SGMFTM\nSchool Fee Term Table)]
    SGM560 --> SCHUSR[(SCHUSR\nSchool User Master)]
    SGM560 --> TBLFLD[(TBLFLD\nCharge Indicator Reference)]
```

**Diagram Placeholder:**
![Component and Call Hierarchy](diagrams/fig2_component_graph.jpg)

---

## 21. Known Gaps and Modernisation Notes

| Area | Detail | Risk Level |
|---|---|---|
| SGM580 not in BIBASSRC | Authentication program missing -- logic unverifiable | HIGH |
| DATE10, DAT507, SBMPGM not in BIBASSRC | Three date and batch utilities missing | HIGH |
| Starting month allows 0 | Validation checks IFLT 0 (not IFLE 0); may be intentional | Low |
| Numeric user IDs in audit trail | SFTCID/SFTUID are 5-digit numbers, not IBM i profile names | Medium |
| Fee Term Code cannot be corrected | Delete and re-add required; no rename/change key facility | Medium |
| No second-level authorisation | Any authenticated user can delete any fee term record | Medium |

---

## 22. Appendix A -- Dependency Availability

| Program / File | Source Location | Availability |
|---|---|---|
| SGM560CL | BIBASSRC/SCSRC | Available |
| SGM560 | BIBASSRC/SCSRC | Available |
| SGM560FM | BIBASSRC/SCSRC | Available |
| SGM561 | BIBASSRC/SCSRC | Available |
| SGM561FM | BIBASSRC/SCSRC | Available |
| SGM562 | BIBASSRC/SCSRC | Available |
| SGM562RP | BIBASSRC/SCSRC | Available |
| SGMFTM | BIBASSRC/SCSRC | Available |
| SCHUSR | BIBASSRC/SCSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLFLD | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SGM580 | Unknown | Not found in BIBASSRC |
| DATE10 | Unknown | Not found in BIBASSRC |
| DAT507 | Unknown | Not found in BIBASSRC |
| SBMPGM | Unknown | Not found in BIBASSRC |
