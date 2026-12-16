# SGM570 Complete Functional Specification

**Module:** Discount Master Maintenance
**Primary Controller:** SGM570CL
**System:** Yamaha Music (Asia) Pte Ltd -- JDA AS/400
**Source Library:** BIBASSRC/SCSRC
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Executive Summary

The SGM570 module implements the **Discount Master Maintenance** function of the Yamaha Music (Asia) JDA system. It enables authorised School Administration users to create, view, modify, and delete student discount master records. Each discount master record (header) defines a named discount code with a student type classification and an authorised user group. Associated discount detail records (maintained via the companion module SGM571) define the numeric discount bands (level-from, level-to, discount rate%).

The module enforces user-group-based access control: EDU users, HRD users, and general users each see only the discount codes they are authorised to maintain. A tentative-write pattern is used on record creation -- the header record is written immediately and deleted if the user cancels before completing the detail bands.

| Source File | Lines | Type | Purpose |
|---|---|---|---|
| SGM570CL.clp | 28 | CL Program | Controller: authentication gate + call dispatcher |
| SGM570.rpg | 490 | OPM RPG | Main interactive program: header maintenance |
| SGM570FM.dspf | 135 | DDS Display File | Two screen formats: SCRN1 (search/navigate), SCRN2 (detail entry) |

---

## Section 2: Program Overview

### SGM570CL

| Attribute | Value |
|---|---|
| Program Name | SGM570CL |
| Program Type | OPM CL |
| Library | BIBASSRC/SCSRC |
| Created | 31/05/2001 |
| Author | Tay Lai Hoon Janice (TAYLH) |
| Lines | 28 |
| Purpose | Retrieve user profile, call SGM580 for auth, call SGM570 |
| Entry Parameters | None (invoked from menu) |
| External Calls | RTVUSRPRF (system), SGM580 (auth), SGM570 |

### SGM570

| Attribute | Value |
|---|---|
| Program Name | SGM570 |
| Program Type | OPM RPG III |
| Library | BIBASSRC/SCSRC |
| Created | 31/05/2001 |
| Last Modified | 09/09/2010 (TAYLH -- Allow Level From = 0) |
| Author | Tay Lai Hoon Janice (TAYLH) |
| Lines | 490 |
| Purpose | Discount Master Header maintenance: add, modify, delete with user-group filtering |
| Subroutines | 2 (GETNO, INITS2) |
| Entry Parameters | 2 (INNUMB = user number; received from SGM570CL as &INNBR) |
| Files Accessed | 7 (SGM570FM, MENUCTL, SCHUSR, EDUUSR, HRDUSR, SGMDSHL1, SGMDSH, SGMDSD) |
| External Calls | DATE10, DAT507, DEV500, SGM572, SGM571, SGM574CL, TBLF03, TBLF04 |

### SGM570FM

| Attribute | Value |
|---|---|
| File Name | SGM570FM |
| File Type | DDS Display File (WORKSTN) |
| Library | BIBASSRC/SCSRC |
| Last Modified | 09/10/2001 (TAYLH) |
| Record Formats | 2 (SCRN1, SCRN2) |
| Purpose | Screen layouts for Discount Master Maintenance |

---

## Section 3: Functional Specification

### 3.1 Subroutine / Function: SGM570CL Main Logic

| Field | Value |
|---|---|
| Function Name | SGM570CL main |
| Line Number | 1-28 |
| Description | Authentication gate and program dispatcher |
| Trigger | Called from menu (e.g. YMACA1 option 6) |
| Inputs | None (uses system user profile) |
| Processing | 1. RTVUSRPRF to get current user ID (&ASUSR). 2. CALL SGM580 with USRGRP='SCH', MINLVL=1, PRGNM='SGM570'. 3. If &CANCOD != 'OK', GOTO END (terminate). 4. If auth passes, CALL SGM570 PARM(&INNBR). |
| Outputs | Calls SGM570 with user number |
| Files Used | None |
| Programs Called | SGM580 (auth), SGM570 (main) |
| Error Codes | CANCOD != 'OK' terminates silently |

### 3.2 Function: Initialisation (SGM570 startup)

| Field | Value |
|---|---|
| Function Name | Startup / initialise |
| Line Number | 27-50 |
| Description | Determine user type (EDU/HRD/both), load MENUCTL system name, get system date |
| Trigger | Program entry |
| Inputs | INNUMB (user number from CLP) |
| Processing | 1. Chain EDUUSR with INNUMB -- set *IN68 if found. 2. Chain HRDUSR with INNUMB -- set *IN67 if found. 3. If both: set *IN66. 4. OPEN/CHAIN/CLOSE MENUCTL to load system name (CTLCTR). 5. CALL DATE10 to get current date. 6. TIME to get current time. |
| Outputs | *IN66, *IN67, *IN68 set; SCDATE/TTIME loaded |
| Files Used | EDUUSR (read), HRDUSR (read), MENUCTL (read) |
| Programs Called | DATE10 |

### 3.3 Function: SCRN1 -- Search/Navigate Discount Codes

| Field | Value |
|---|---|
| Function Name | SCR01 loop |
| Line Number | 52-179 |
| Description | Display SCRN1; handle navigation, search, print, details, add, roll keys |
| Trigger | Program start and return from SCRN2 or sub-programs |
| Inputs | WDSCDE (discount code entered by user) |
| Processing | Display SCRN1 (DDS record format SCRN1). Clear indicators and error. Branch on command key: KA=end, KB=search popup, KD=maintain details, KE=print, KI=add, 88=roll up, 89=roll down. If Cmd07 (no special key): validate WDSCDE, proceed to GETREC. |
| Outputs | Routes to SCRN2, SGM572, SGM571, SGM574CL, END |
| Files Used | SGMDSH (sequential read for roll keys) |
| Programs Called | SGM572, SGM571, SGM574CL |

### 3.4 Function: Cmd02 -- Search Discount Code Popup (KB)

| Field | Value |
|---|---|
| Function Name | Cmd02 search |
| Line Number | 62-75 |
| Description | Invoke SGM572 subfile search filtered by user type |
| Trigger | Cmd02 (KB) pressed on SCRN1 |
| Inputs | *IN67 (HRD), *IN68 (EDU), *IN66 (both) |
| Processing | Set ZUSRTY: 'H' if HRD only, 'E' if EDU only, 'A' if both. CALL SGM572 PARM(XDSCDE, ZUSRTY). If XDSCDE returned != 0, populate WDSCDE and go to GETREC. |
| Outputs | WDSCDE populated from selection |
| Programs Called | SGM572 |

### 3.5 Function: Cmd04 -- Maintain Discount Details (KD)

| Field | Value |
|---|---|
| Function Name | Cmd04 maintain details |
| Line Number | 78-111 |
| Description | Validate discount code and user authorisation, then call SGM571 for detail band maintenance |
| Trigger | Cmd04 (KD) pressed on SCRN1 |
| Inputs | WDSCDE |
| Processing | 1. If WDSCDE=0: error (code must be entered). 2. Chain SGMDSH with WDSCDE -- if not found: error. 3. If SDSUSR='E' and user not EDU: error (not authorised). 4. If SDSUSR='H' and user not HRD: error (not authorised). 5. CALL SGM571 PARM(INNUMB, WDSCDE). |
| Outputs | Calls SGM571 |
| Files Used | SGMDSH (read) |
| Programs Called | SGM571 |
| Error Codes | ERR,1 (code missing), ERR,2 (not found), ERR,13 (not authorised) |

### 3.6 Function: Cmd05 -- Print Discount Listing (KE)

| Field | Value |
|---|---|
| Function Name | Cmd05 print |
| Line Number | 114-117 |
| Description | Submit batch print of discount master listing |
| Trigger | Cmd05 (KE) pressed on SCRN1 |
| Processing | CALL SGM574CL (no parameters). Returns to SCR01. |
| Programs Called | SGM574CL |

### 3.7 Function: Cmd09 -- Add New Record (KI)

| Field | Value |
|---|---|
| Function Name | Cmd09 add |
| Line Number | 120-123 |
| Description | Auto-assign next available discount code and proceed to SCRN2 |
| Trigger | Cmd09 (KI) pressed on SCRN1 |
| Processing | EXSR GETNO (auto-assigns WDSCDE = max existing code + 1 or 1 if empty). Go to GETREC. |
| Subroutine | GETNO (lines 456-464) |

### 3.8 Subroutine: GETNO -- Auto-Assign Next Code

| Field | Value |
|---|---|
| Function Name | GETNO |
| Line Number | 456-464 |
| Description | Determine next available discount code (sequential auto-increment) |
| Processing | SETGT *HIVAL on SGMDSH. READP SGMDSH. If found: WDSCDE = SDSCDE + 1. If not found (file empty): WDSCDE = 1. Set *IN51 (new record flag). |
| Files Used | SGMDSH (read-previous) |

### 3.9 Function: GETREC -- Lock Record and Transition to SCRN2

| Field | Value |
|---|---|
| Function Name | GETREC / RETRY |
| Line Number | 181-264 |
| Description | Obtain exclusive lock on SGMDSH; create tentative record if new; load existing data if found |
| Processing | CHAIN SGMDSH with WDSCDE (lock flag =98). If record locked (*IN98): CALL DEV500 to present wait/retry dialog. If Cmd01 from DEV500: return to SCR01. Else retry. If record not found (*IN99) and *IN51 (new): write tentative SGMDSH header with created date/time/user. If found (N99): load description, short name, student type, user group, resolve student type description via TBLF04 (SDSSTY), resolve user group description via TBLF04 (SDSUSR), convert updated date to display format via DAT507, resolve updated-by name from SCHUSR. |
| Files Used | SGMDSH (read-with-lock, write), SCHUSR (read) |
| Programs Called | DEV500, DAT507, TBLF04 |

### 3.10 Subroutine: INITS2 -- Initialise SCRN2 Variables

| Field | Value |
|---|---|
| Function Name | INITS2 |
| Line Number | 466-489 |
| Description | Zero/blank all SCRN2 working variables before display |
| Processing | Blank WDSUST, WDSSTT, WDSDSC, WDSHRT, WDSSTY, WDSUSR, WDSUIT. Zero VDSUDT, WDSUID, WDSUTI, and all SGMDSH header staging variables. |

### 3.11 Function: SCRN2 -- Maintain Header Detail

| Field | Value |
|---|---|
| Function Name | SCR02 loop |
| Line Number | 268-451 |
| Description | Display SCRN2 for description, short name, student type, user group entry; validate; save |
| Inputs | WDSDSC, WDSHRT, WDSSTY, WDSUSR |
| Processing | Display SCRN2. On KA (Cmd01): cancel -- delete tentative record if new, unlock, return to SCR01. On KY (Cmd24): delete header + all detail bands (cascade), return to SCR01. On Cmd07 (KG): run all validations (3.12 through 3.15), then save. On new record (IN51): call SGM571 for detail bands; if no details created, delete orphan header; auto-assign next code and loop for another add. |
| Files Used | SGMDSH (read-with-lock, update, delete), SGMDSD (read, delete for cascade) |
| Programs Called | DAT507, TBLF03, TBLF04, DEV500, SGM571 |

### 3.12 Validation: Description (WDSDSC)

| Condition | Action |
|---|---|
| WDSDSC is blank | Error: 'Description must be entered.' (*IN22 set) |
| WDSDSC is not blank | Proceed |

### 3.13 Validation: Short Name (WDSHRT)

| Condition | Action |
|---|---|
| WDSHRT is blank | Error: 'Short name must be entered.' (*IN23 set) |
| WDSHRT found in SGMDSHL1 with different SDSCDE | Error: 'Short name already exist in other record.' (*IN23 set) |
| WDSHRT unique or same record | Proceed |

### 3.14 Validation: Student Type (WDSSTY)

| Condition | Action |
|---|---|
| WDSSTY is blank | Error: 'Student type must be entered.' (*IN24 set) |
| WDSSTY is '?' | Invoke TBLF03 popup (partition SDSSTY) for selection |
| After '?' selection, TBLVAL blank | Restore previous ZDSSTY |
| TBLF04 returns TBLYN != 'Y' | Error: 'Student type is not valid.' (*IN24 set) |

### 3.15 Validation: Authorised User Group (WDSUSR)

| Condition | Action |
|---|---|
| WDSUSR is blank | Error: 'Authorised user group must be entered.' (*IN25 set) |
| WDSUSR is '?' | Invoke TBLF03 popup (partition SDSUSR) for selection |
| WDSUSR='E' and user not EDU | Error: 'This user group is only for EDU user.' (*IN25 set) |
| WDSUSR='H' and user not HRD | Error: 'This user group is only for HRD user.' (*IN25 set) |
| TBLF04 returns TBLYN != 'Y' | Error: 'Authorised user group is not valid.' (*IN25 set) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SGM570CL + SGM580) | Gate access; resolve school number and privilege level | System user profile | &INNBR, &STRNUM, &SPELVL | SGM580 |
| Navigation Shell (SGM570 SCR01) | Display search screen; route commands | Keyboard input | Routes to sub-functions | SGMDSH, SGM572 |
| Record Locking (GETREC/RETRY) | Obtain exclusive lock with wait/retry | WDSCDE | Locked record or timeout | DEV500, SGMDSH |
| Header Entry (SGM570 SCR02) | Capture and validate header fields | Keyboard input (SCRN2) | Updated SGMDSH record | TBLF03, TBLF04, DAT507 |
| Auto-Number (GETNO) | Assign next sequential discount code | SGMDSH max key | WDSCDE | SGMDSH |
| Detail Bands (SGM571) | Maintain level-from/level-to/rate% bands | WDSCDE, INNUMB | SGMDSD records created/updated | SGMDSD |
| Batch Print (SGM574CL) | Submit print job for discount listing | None | Background print job | SGM574, SBMPGM |

---

## Section 5: Process Flow

### 5.1 Process Flow Diagram

> **[DIAGRAM PLACEHOLDER -- fig1_process_flow.jpg]**
>
> *Render the following Mermaid flowchart via mermaid.ink and save as `diagrams/fig1_process_flow.jpg`*

```mermaid
flowchart TD
    A[Menu calls SGM570CL] --> B[RTVUSRPRF - get user ID]
    B --> C[SGM580 - auth check SCH]
    C --> D{Auth OK}
    D -- No --> E[Terminate - no screen shown]
    D -- Yes --> F[SGM570 starts]
    F --> G[Identify user type EDU HRD both]
    G --> H[Load MENUCTL system name]
    H --> I[Get system date and time]
    I --> J[SCRN1 - Discount Master Maintenance]
    J --> K{Command key}
    K -- Cmd01 --> L[End program]
    K -- Cmd02 --> M[SGM572 - search popup]
    M --> J
    K -- Cmd04 --> N[Validate code and auth then SGM571 details]
    N --> J
    K -- Cmd05 --> O[SGM574CL - print]
    O --> J
    K -- Cmd07 --> P[Validate discount code]
    P --> Q{Valid code}
    Q -- No --> J
    Q -- Yes --> R[GETREC - lock SGMDSH via DEV500]
    K -- Cmd09 --> S[GETNO - auto-assign next code]
    S --> R
    R --> T[SCRN2 - header detail entry]
    T --> U{Command key}
    U -- Cmd01 --> V[Cancel - delete if new then return to SCRN1]
    V --> J
    U -- Cmd24 --> W[Delete header and all detail bands]
    W --> J
    U -- Cmd07 --> X[Validate all fields]
    X --> Y{All valid}
    Y -- No --> T
    Y -- Yes --> Z[Save SGMDSH record]
    Z --> AA{New record}
    AA -- Yes --> AB[Call SGM571 for detail bands]
    AB --> AC{Details created}
    AC -- No --> AD[Delete orphan header]
    AD --> S
    AC -- Yes --> J
    AA -- No --> J
```

**Numbered Workflow:**

1. Menu calls SGM570CL.
2. SGM570CL retrieves the system user profile (RTVUSRPRF).
3. SGM570CL calls SGM580 to authenticate the user against the School (SCH) user group at minimum level 1.
4. If authentication fails, the program terminates without displaying any screen.
5. SGM570 starts; it identifies whether the user is EDU-type, HRD-type, or general by checking the EDUUSR and HRDUSR tables.
6. The system name (CTLCTR) is loaded from MENUCTL and displayed in the screen header.
7. SCRN1 (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1) is displayed.
8. User enters or browses a discount code and presses a command key.
9. Cmd01 ends the program. Cmd02 invokes SGM572 (search popup). Cmd04 invokes SGM571 (detail bands). Cmd05 submits batch print via SGM574CL. Cmd09 auto-assigns the next code via GETNO.
10. Cmd07 (Accept) validates the entered discount code against SGMDSH.
11. If valid, the record is locked (via DEV500 if already locked by another user).
12. For new records, a tentative header is written to SGMDSH immediately.
13. SCRN2 (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2) is displayed for field entry.
14. Cmd01 cancels; if a new tentative record was written, it is deleted.
15. Cmd24 deletes the header and all associated detail bands (cascade delete).
16. Cmd07 validates all fields; if valid, saves the SGMDSH record.
17. For new records: SGM571 is called for detail band entry. If no bands are created, the orphan header is deleted and the add cycle restarts.
18. For modified records: SGMDSH is updated with new field values, updated date/time/user.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| *IN68 set (EDU) only | ZUSRTY = 'E'; SGM572 shows EDU-only codes |
| *IN67 set (HRD) only | ZUSRTY = 'H'; SGM572 shows HRD-only codes |
| *IN66 set (both) | ZUSRTY = 'A'; SGM572 shows all codes |
| WDSCDE = 0 on Cmd07/SCRN1 | Error ERR,1 shown; redisplay SCRN1 |
| WDSCDE not found in SGMDSH | Error ERR,2 shown; redisplay SCRN1 |
| SDSUSR='E' and user not EDU (Cmd04) | Error ERR,13 shown; block access to SGM571 |
| SDSUSR='H' and user not HRD (Cmd04) | Error ERR,13 shown; block access to SGM571 |
| SGMDSH record locked by another user | DEV500 shown; user may wait (retry) or return |
| *IN98 on CHAIN (lock conflict) and Cmd01 at DEV500 | Return to SCRN1 |
| *IN99 and *IN51 (new + not found) | Write tentative SGMDSH |
| WDSSTY = '?' | Invoke TBLF03 popup (partition SDSSTY) |
| WDSUSR = '?' | Invoke TBLF03 popup (partition SDSUSR) |
| New record after Cmd07 on SCRN2 | Call SGM571 for detail bands |
| SGM571 returns; no SGMDSD records created | Delete orphan header; restart add cycle |
| Cmd24 on SCRN2 | Delete SGMDSH + all SGMDSD for that code |
| Cmd01 on SCRN2 with new record (*IN51) | Delete tentative SGMDSH |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Idle | Program not started | Menu call | Authenticating |
| Authenticating | SGM580 running | CANCOD='OK' | Navigating (SCRN1) |
| Authenticating | SGM580 running | CANCOD != 'OK' | Terminated |
| Navigating | SCRN1 displayed | Cmd01 | Terminated |
| Navigating | SCRN1 displayed | Cmd07 (valid code) | Record Locking |
| Navigating | SCRN1 displayed | Cmd09 | Auto-numbering |
| Auto-numbering | GETNO running | GETNO completes | Record Locking |
| Record Locking | CHAIN in progress | Lock obtained (*IN98=0) | Editing (SCRN2) |
| Record Locking | CHAIN in progress | Lock conflict (*IN98=1) | DEV500 waiting |
| Editing (new record) | SCRN2 displayed, *IN51 set | Cmd01 | Delete tentative + Navigating |
| Editing (new record) | SCRN2 displayed, *IN51 set | Cmd07 (valid) | Saved + SGM571 called |
| Editing (existing) | SCRN2 displayed | Cmd24 | Cascade delete + Navigating |
| Editing (existing) | SCRN2 displayed | Cmd07 (valid) | Updated + Navigating |

---

## Section 8: Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | SGM580 authentication must succeed before any screen is shown. CANCOD != 'OK' terminates immediately. | SGM570CL lines 18-22 | 31/05/2001 |
| BR-002 | User type is determined at startup by checking EDUUSR (EDU) and HRDUSR (HRD). Both may be true simultaneously. | SGM570 lines 32-36 | 31/05/2001 |
| BR-003 | Cmd04 blocks access to SGM571 if the discount code's SDSUSR field does not match the user's authorisation type. | SGM570 lines 92-103 | 31/05/2001 |
| BR-004 | Discount code must exist in SGMDSH before proceeding to SCRN2 (Cmd07) or Cmd04. | SGM570 lines 149-176 | 31/05/2001 |
| BR-005 | Short name must be unique across all discount codes (checked via SGMDSHL1 logical index). | SGM570 lines 310-317 | 31/05/2001 |
| BR-006 | Student type (WDSSTY) must be a valid value in the SDSSTY partition of the table file. '?' invokes interactive selection via TBLF03. | SGM570 lines 320-355 | 31/05/2001 |
| BR-007 | Authorised user group (WDSUSR) must be valid per SDSUSR partition. '?' invokes TBLF03. Setting 'E' requires EDU access; 'H' requires HRD access. | SGM570 lines 358-408 | 31/05/2001 |
| BR-008 | A new discount code is auto-assigned as max(SDSCDE) + 1. If the file is empty, code 1 is assigned. | SGM570 lines 456-464 | 31/05/2001 |
| BR-009 | For new records, the header is written as a tentative record immediately. If the user cancels on SCRN2, the tentative record is deleted. | SGM570 lines 206-218, 274-281 | 31/05/2001 |
| BR-010 | Cascade delete: Cmd24 deletes both the header record from SGMDSH and ALL associated detail bands from SGMDSD. | SGM570 lines 283-294 | 31/05/2001 |
| BR-011 | Orphan prevention: after SGM571 returns for a new record, if no SGMDSD records were created, the header is deleted and the add cycle restarts. | SGM570 lines 442-446 | 31/05/2001 |
| BR-012 | Level From = 0 is explicitly allowed in detail bands (the mandatory check was commented out in Sept 2010). | SGM571 lines 218-220 (commented) | 09/09/2010 |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| V-001 | Discount code is zero on Cmd07/SCRN1 | Error: 'Discount code must be entered.' |
| V-002 | Discount code not found in SGMDSH | Error: 'Discount code is not valid.' |
| V-003 | Description is blank on Cmd07/SCRN2 | Error: 'Description must be entered.' |
| V-004 | Short name is blank on Cmd07/SCRN2 | Error: 'Short name must be entered.' |
| V-005 | Short name exists in another record | Error: 'Short name already exist in other record.' |
| V-006 | Student type is blank | Error: 'Student type must be entered.' |
| V-007 | Student type not in SDSSTY partition | Error: 'Student type is not valid.' |
| V-008 | Authorised user group is blank | Error: 'Authorised user group must be entered.' |
| V-009 | User group not in SDSUSR partition | Error: 'Authorised user group is not valid.' |
| V-010 | WDSUSR='E' and user is not EDU type | Error: 'This user group is only for EDU user.' |
| V-011 | WDSUSR='H' and user is not HRD type | Error: 'This user group is only for HRD user.' |
| V-012 | Cmd04 with SDSUSR='E' and user not EDU | Error: 'You are not authorised user for this discount code.' |
| V-013 | Cmd04 with SDSUSR='H' and user not HRD | Error: 'You are not authorised user for this discount code.' |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Discount Master Header | One record per discount code; defines name, type, user group | SDSCDE, SDSDSC, SDSHRT, SDSSTY, SDSUSR, SDSCDT, SDSCTI, SDSCID, SDSUDT, SDSUTI, SDSUID | SGMDSH, SGMDSHL1 | Add, modify, delete, search |
| Discount Detail Band | One per level range per discount code; defines rate% | SDSCDE (FK), SDSLVF, SDSLVT, SDSRAT | SGMDSD | Maintained via SGM571 |
| School User | Resolves user number to name for audit display | SCHNUM, SCHNAM | SCHUSR | Lookup on updated-by field |
| EDU User | Identifies EDU-type users | EDUNUM | EDUUSR | Type check at startup |
| HRD User | Identifies HRD-type users | HRDNUM | HRDUSR | Type check at startup |
| System Control | Provides system name (CTLCTR) for screen header | CTLCTR | MENUCTL | Loaded once at startup |
| Table File (Student Type) | Reference values for SDSSTY partition | TBLNAM, TBLVAL, TBLDSC | TBLFLD (via TBLF04) | Validate student type |
| Table File (User Group) | Reference values for SDSUSR partition | TBLNAM, TBLVAL, TBLDSC | TBLFLD (via TBLF04) | Validate user group |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGM570FM | DSPF | Y | Y | - | - | Interactive screen I/O |
| MENUCTL | PF | Y | - | - | - | System name (CTLCTR) for screen header |
| SCHUSR | PF | Y | - | - | - | Resolve updated-by user ID to name |
| EDUUSR | PF | Y | - | - | - | Identify EDU-type user at startup |
| HRDUSR | PF | Y | - | - | - | Identify HRD-type user at startup |
| SGMDSHL1 | LF | Y | - | - | - | Short name uniqueness check (key: SDSHRT) |
| SGMDSH | PF | Y | Y | Y | Y | Discount Master Header (main file) |
| SGMDSD | PF | Y | - | - | Y | Discount Detail Bands (cascade delete only) |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | System RTVUSRPRF | &ASUSR | Current user profile name |
| 2 | SGM580 | &INNBR, &STRNUM, &SPELVL | User number, school number, privilege level |
| 3 | SGM570 entry | INNUMB | User number (from &INNBR) |
| 4 | EDUUSR/HRDUSR | *IN68 / *IN67 | User type flags |
| 5 | MENUCTL | CTLCTR | System name for screen header |
| 6 | DATE10 | SCDATE | Current date with century |
| 7 | Keyboard (SCRN1) | WDSCDE | Discount code entered by user |
| 8 | SGM572 | WDSCDE | Code selected from search popup |
| 9 | SGMDSH | SDSDSC, SDSHRT, SDSSTY, SDSUSR, SDSUDT, SDSUTI, SDSUID | Existing header data loaded for SCRN2 |
| 10 | TBLF04 (SDSSTY) | WDSSTT | Student type description |
| 11 | TBLF04 (SDSUSR) | WDSUST | User group description |
| 12 | DAT507 | VDSUDT | Updated date converted to DDMMYYYY for display |
| 13 | SCHUSR | WDSUIT | Updated-by user name |
| 14 | Keyboard (SCRN2) | WDSDSC, WDSHRT, WDSSTY, WDSUSR | User-entered field values |
| 15 | DAT507 | SDSUDT | Date converted to YYYYMMDD for storage |
| 16 | Saved fields | SGMDSH | Updated record written |

---

## Section 13: User Interface Analysis

### SCRN1 (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1)

| Line | Column | Field | Type | I/O | Description |
|---|---|---|---|---|---|
| 1 | 3 | Literal 'SGM570-1' | Const | O | Program identifier |
| 1 | 18 | CTLCTR | 40A | O | System name, reverse image white |
| 1 | 65 | Literal 'Date:' | Const | O | Date label |
| 1 | 71 | SCDATE | 8Y,0 | O | System date, yellow, format dd/mm/yyyy |
| 2 | 18 | Literal 'Discount Master Maintenance' | Const | O | Screen title, reverse image white |
| 2 | 65 | Literal 'Time:' | Const | O | Time label |
| 2 | 71 | TIME | - | O | System time, yellow |
| 8 | 12 | Literal 'Discount Code..:' | Const | O | Input label |
| 8 | 30 | WDSCDE | 2Y,0 | B | Discount code entry field |
| 8 | 35 | WDSDSC | 40A | O | Description (from SGMDSH lookup) |
| 19 | 12 | ERROR | 60A | O | Error message, blinking high-intensity |
| 21 | 3 | CTLSCR | 78A | O | Footer control strip |
| 22 | 3 | 'Cmd 01 = Return' | Const | O | |
| 22 | 35 | 'Cmd 05 = Print File' | Const | O | |
| 22 | 62 | 'Roll keys to Page' | Const | O | Green |
| 23 | 3 | 'Cmd 02 = Search Discount Code' | Const | O | |
| 23 | 35 | 'Cmd 07 = Accept' | Const | O | Pink |
| 24 | 3 | 'Cmd 04 = Mtd Details' | Const | O | |
| 24 | 35 | 'Cmd 09 = Add rec' | Const | O | |

**Function Keys -- SCRN1:**

| Key | Indicator | Function | Condition |
|---|---|---|---|
| CF01 | KA | Return to menu | Always |
| CF02 | KB | Search discount codes via SGM572 | Always |
| CF04 | KD | Maintain detail bands via SGM571 | Always |
| CF05 | KE | Print discount listing (batch) | Always |
| CF07 | KG | Accept (proceed to SCRN2) | Always |
| CF09 | KI | Add new record (auto-number) | Always |
| ROLLUP | 88 | Browse forward through SGMDSH | Always |
| ROLLDOWN | 89 | Browse backward through SGMDSH | Always |

### SCRN2 (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2)

| Line | Column | Field | Type | I/O | Description |
|---|---|---|---|---|---|
| 1 | 3 | Literal 'SGM570-2' | Const | O | Program identifier |
| 1 | 18 | CTLCTR | 40A | O | System name |
| 1 | 71 | SCDATE | 8Y,0 | O | Date display |
| 4 | 8 | 'Discount Code.....:' | Const | O | |
| 4 | 28 | WDSCDE | 2Y,0 | O | Discount code (output only on SCRN2) |
| 6 | 8 | 'Description.......:' | Const | O | |
| 6 | 28 | WDSDSC | 40A | B | Description input; *IN22 highlights on error |
| 8 | 8 | 'Short Name........:' | Const | O | |
| 8 | 28 | WDSHRT | 4A | B | Short name input; *IN23 highlights on error |
| 10 | 8 | 'Student Type......:' | Const | O | |
| 10 | 28 | WDSSTY | 2A | B | Student type input; *IN24 on error |
| 10 | 31 | '?' | Const | O | Blue -- hint for '?' popup |
| 10 | 36 | WDSSTT | 35A | O | Student type description from TBLF04 |
| 12 | 8 | 'Authorised User Group:' | Const | O | |
| 12 | 31 | WDSUSR | 1A | B | User group input; *IN25 on error |
| 12 | 33 | '?' | Const | O | Blue -- hint for '?' popup |
| 12 | 36 | WDSUST | 35A | O | User group description from TBLF04 |
| 15 | 8 | 'Last Updated By...:' | Const | O | N51 (not new) |
| 15 | 28 | WDSUID | 5Y,0 | O | Updated-by user ID; N51 |
| 15 | 40 | WDSUIT | 30A | O | Updated-by user name; N51 |
| 16 | 8 | 'Last Updated Date:' | Const | O | N51 |
| 16 | 28 | VDSUDT | 8Y,0 | O | Updated date dd/mm/yyyy; N51 |
| 16 | 40 | WDSUTI | 6Y,0 | O | Updated time hh:mm:ss; N51 |
| 21 | 12 | ERROR | 60A | O | Error message |
| 23 | 2 | 'Cmd 01 = Return' | Const | O | |
| 23 | 31 | 'Cmd 07 = Accept' | Const | O | Pink |
| 23 | 65 | 'Cmd 24 = Delete' | Const | O | Red; N51 (not new) |

**Function Keys -- SCRN2:**

| Key | Indicator | Function | Condition |
|---|---|---|---|
| CF01 | KA | Cancel and return to SCRN1 | Always |
| CF07 | KG | Accept and save | Always |
| CF24 | KY | Delete header + all bands | N51 (existing records only) |

**Color Coding:**

| Color | Attribute | Usage |
|---|---|---|
| WHITE | Normal | Labels, screen titles |
| YELLOW/HI | DSPATR(HI) | Date and time display |
| PINK | - | 'Cmd 07 = Accept' label; student type/user group description |
| RED | - | 'Cmd 24 = Delete' label; error messages on SCRN1 |
| BLUE | - | '?' popup hints; search results |
| RI | Reverse image | Screen title, system name |
| BL+HI | Blinking | Error message field |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Discount Master Listing | Cmd05 on SCRN1 | SGM574CL (batch) via SGM574 and SGM574RP | All discount master header records with detail bands |

---

## Section 15: External Interfaces

### Program Calls

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SGM570CL | School user authentication | 'SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL |
| SGM570 | SGM570CL | Main interactive program | &INNBR |
| DATE10 | SGM570 | Get current date with century | SCDATE (8,0 out) |
| DAT507 | SGM570 | Convert date between formats (DMY/YMD) | INDATE, INFORM, OTFORM, OTDATE |
| SGM572 | SGM570 | Discount code search popup (user-filtered) | XDSCDE (2,0 out), ZUSRTY (1A in) |
| SGM571 | SGM570 | Discount detail band maintenance | INNUMB, XDSCDE |
| SGM574CL | SGM570 | Batch print of discount listing | None |
| DEV500 | SGM570 | Record lock wait/retry dialog | CMDKEY, PGMNAM, FILNAM, CMD01, WRNMSG |
| TBLF03 | SGM570 | Interactive table value selection popup | TBLNAM (6A in), TBLVAL (6A out) |
| TBLF04 | SGM570 | Table value validation and description lookup | TBLNAM, TBLVAL, TBLDSC (35A out), TBLYN (1A out) |

### Display Files

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM570FM | SGM570 | SCRN1, SCRN2 | Discount Master Maintenance screens |

### File Operations

| File | Operation | Subroutine / Location |
|---|---|---|
| MENUCTL | OPEN, CHAIN (key=1), CLOSE | Startup |
| EDUUSR | CHAIN (key=INNUMB) | Startup |
| HRDUSR | CHAIN (key=INNUMB) | Startup |
| SGMDSH | CHAIN (read-only), CHAIN (with lock), WRITE, UPDATR, DELET | GETREC, RETRY, SCR02, Cmd24, GETNO |
| SGMDSHL1 | CHAIN (key=WDSHRT) | Short name uniqueness check |
| SGMDSD | SETLL+READE (cascade delete) | Cmd24 |
| SCHUSR | CHAIN (key=SDSUID) | Load updated-by name |

---

## Section 16: Error Handling

There are no MONITOR/ON-ERROR blocks in the OPM RPG source. Error handling is entirely indicator-driven.

| Error | Source | Meaning |
|---|---|---|
| ERR,1 | SGM570 error table | Discount code must be entered. |
| ERR,2 | SGM570 error table | Discount code is not valid. |
| ERR,3 | SGM570 error table | Description must be entered. |
| ERR,4 | SGM570 error table | Short name must be entered. |
| ERR,5 | SGM570 error table | Short name already exist in other record. |
| ERR,6 | SGM570 error table | Student type must be entered. |
| ERR,7 | SGM570 error table | Student type is not valid. |
| ERR,8 | SGM570 error table | Authorised user group must be entered. |
| ERR,9 | SGM570 error table | Authorised user group is not valid. |
| ERR,10 | SGM570 error table | Determine who is using discount cde before pressing Cmd 05. |
| ERR,11 | SGM570 error table | This user group is only for EDU user. |
| ERR,12 | SGM570 error table | This user group is only for HRD user. |
| ERR,13 | SGM570 error table | You are not authorised user for this discount code. |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Program entry gate | SGM580 called from SGM570CL | User must be in the SCH user group at minimum privilege level 1. If not authorised, program terminates before any screen is displayed. |
| User type identification | EDUUSR / HRDUSR table chains | Determines whether user is EDU, HRD, both, or general; restricts visible and maintainable discount codes accordingly. |
| Discount code ownership | SDSUSR field on SGMDSH | Cmd04 and WDSUSR setting 'E' or 'H' enforce that only the matching user type can maintain specific discount codes. |
| Record locking | DEV500 called on lock conflict | Prevents simultaneous update; user is informed and offered a retry or cancel. |
| School number resolution | SGM580 returns &STRNUM | The school number is resolved at authentication; not modifiable by the user. |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (YMACA1) | - | SGM570CL |
| 1 | SGM570CL | Menu | SGM580, SGM570 |
| 2 | SGM580 | SGM570CL | (auth utility -- source not analysed) |
| 2 | SGM570 | SGM570CL | DATE10, DAT507, SGM572, SGM571, SGM574CL, DEV500, TBLF03, TBLF04 |
| 3 | SGM572 | SGM570 | (discount code search subfile) |
| 3 | SGM571 | SGM570 | (detail band maintenance -- separate module) |
| 3 | SGM574CL | SGM570 | (batch print controller) |
| 3 | DEV500 | SGM570 | (record lock dialog) |
| 3 | TBLF03 | SGM570 | (interactive table selection) |
| 3 | TBLF04 | SGM570 | (table value validation) |
| 3 | DATE10 | SGM570 | (date utility -- CTLSRC) |
| 3 | DAT507 | SGM570 | (date conversion -- CTLSRC) |

---

## Section 19: Component Dependency Diagram

> **[DIAGRAM PLACEHOLDER -- fig2_component_graph.jpg]**
>
> *Render the following Mermaid graph via mermaid.ink and save as `diagrams/fig2_component_graph.jpg`*

```mermaid
graph LR
    subgraph CLP
        A[SGM570CL]
        B[SGM574CL]
    end
    subgraph RPG
        C[SGM570]
        D[SGM572]
        E[SGM571]
        F[SGM574]
    end
    subgraph DSPF
        G[SGM570FM]
        H[SGM572FM]
    end
    subgraph DB
        I[SGMDSH PF]
        J[SGMDSD PF]
        K[SGMDSHL1 LF]
        L[MENUCTL PF]
        M[SCHUSR PF]
        N[EDUUSR PF]
        O[HRDUSR PF]
    end
    subgraph Util
        P[SGM580]
        Q[DATE10]
        R[DAT507]
        S[DEV500]
        T[TBLF03]
        U[TBLF04]
    end
    A --> P
    A --> C
    C --> G
    C --> I
    C --> J
    C --> K
    C --> L
    C --> M
    C --> N
    C --> O
    C --> Q
    C --> R
    C --> D
    C --> E
    C --> B
    C --> S
    C --> T
    C --> U
    D --> H
    B --> F
```

| Component | Depends On |
|---|---|
| SGM570CL | SGM580 (auth), SGM570 (main) |
| SGM570 | SGM570FM, MENUCTL, SCHUSR, EDUUSR, HRDUSR, SGMDSHL1, SGMDSH, SGMDSD, DATE10, DAT507, SGM572, SGM571, SGM574CL, DEV500, TBLF03, TBLF04 |
| SGM572 | SGM572FM, MENUCTL, SGMDSH |
| SGM571 | SGM571FM, MENUCTL, HRDUSR, EDUUSR, SGMDSH, SGMDSD, DATE10, DAT507, DEV500, SGM572, SGM573, SGM574CL, TBLF04 |
| SGM574CL | SGM574, SBMPGM |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation Layer | SGM570FM (SCRN1, SCRN2) | Green-screen display file; two record formats for navigation and detail entry |
| Business Logic Layer | SGM570 (RPG) | Navigation, validation, record creation/update/delete, user-type filtering, orphan prevention |
| Validation Layer | SGM570 (inline), TBLF04, TBLF03 | Field-level validation; table-driven reference validation; short name uniqueness via SGMDSHL1 |
| Data Access Layer | SGMDSH, SGMDSD, SCHUSR, EDUUSR, HRDUSR, SGMDSHL1 | Direct RPG record-level access via CHAIN, READ, WRITE, UPDATR, DELET |
| Security Layer | SGM570CL + SGM580 | Pre-entry authentication; user type determination (EDU/HRD/general) |
| External Services | DATE10, DAT507 (CTLSRC), DEV500, TBLF03, TBLF04, SBMPGM | Date utilities, record lock dialog, table lookup, batch submission |

---

## Section 21: Diagram Index

> **[DIAGRAM PLACEHOLDER -- fig3_call_hierarchy.jpg]**
>
> *Render the following Mermaid flowchart via mermaid.ink and save as `diagrams/fig3_call_hierarchy.jpg`*

```mermaid
flowchart TD
    MENU[Menu YMACA1] --> CLP[SGM570CL]
    CLP --> AUTH[SGM580 auth]
    CLP --> MAIN[SGM570]
    MAIN --> D10[DATE10]
    MAIN --> D507[DAT507]
    MAIN --> S72[SGM572 search]
    MAIN --> S71[SGM571 details]
    MAIN --> S74[SGM574CL print]
    MAIN --> DEV[DEV500 lock]
    MAIN --> TF3[TBLF03 select]
    MAIN --> TF4[TBLF04 validate]
    S74 --> S74R[SGM574 report]
```

| Figure | Description | File |
|---|---|---|
| fig1_process_flow.jpg | Full process flow from menu call to save (all command key routes) | diagrams/fig1_process_flow.jpg |
| fig2_component_graph.jpg | Component dependency graph (CLP/RPG/DSPF/DB/Util layers) | diagrams/fig2_component_graph.jpg |
| fig3_call_hierarchy.jpg | Program call hierarchy tree | diagrams/fig3_call_hierarchy.jpg |
| fig4_erd.jpg | Entity Relationship Diagram (SGMDSH/SGMDSD/SCHUSR/EDUUSR/HRDUSR) | diagrams/fig4_erd.jpg |

---

## Section 22: Technical Observations

### Code Complexity

| Metric | Value | Assessment |
|---|---|---|
| Total source lines | ~656 (CLP+RPG+DDS) | Moderate |
| Subroutines | 2 (GETNO, INITS2) | Low modularity; logic primarily inline |
| Indicator usage | 10+ (*IN21-25, 51, 55, 58-59, 66-68, 88-89, 96-99) | High coupling; indicators shared between SCRN1 and SCRN2 flows |
| CALL statements | 10 (DATE10, DAT507 x4, SGM572, SGM571, SGM574CL, DEV500, TBLF03, TBLF04 x4) | High external dependency |
| GOTO statements | 15+ | OPM spaghetti flow; difficult to trace without indicator state |
| Hard-coded values | 'SGM570', 'SGMDSH', 'SGM571', 'SDSSTY', 'SDSUSR', 'DMY', 'YMD', 'E', 'H', 'A' | Multiple magic strings |

### Duplicate Logic

- TBLF04 called twice on SCR01 path (lines 230-237, 244-251) for student type and user group description loading.
- TBLF04 called twice again on SCR02 path (lines 342-354, 394-406) for validation -- identical structure.
- DAT507 called in both GETREC (for display conversion) and SCR02 (for storage conversion).

### Hard-coded Values

- Partition names 'SDSSTY' and 'SDSUSR' for TBLF03/TBLF04 calls.
- User type codes 'E' (EDU), 'H' (HRD), 'A' (all) for SGM572 filtering.
- Date format codes 'DMY' and 'YMD'.
- Program name 'SGM570' and file name 'SGMDSH' passed to DEV500.

### Performance Concerns

- TBLF04 called four times per SCRN2 cycle (twice on enter, twice on accept) -- each is a dynamic CALL.
- DAT507 called multiple times per SCRN2 cycle for date conversions.
- DEV500 adds latency on lock contention.

### Obsolete Techniques

- OPM RPG III with indicators; no ILE features (no procedures, no activation groups).
- GOTO-based flow control throughout; no structured loops for navigation.
- MOVE/MOVEL for all string assignments.
- Packed date/time fields (SDSCDT 8,0) instead of native DATE data type.

### Missing Documentation

- SGM580: source not in BIBASSRC/SCSRC (always-available utility per project rules -- CTLSRC).
- DEV500: source not in BIBASSRC/SCSRC (always-available utility -- CTLSRC).
- DATE10, DAT507: always-available in CTLSRC.
- TBLF03, TBLF04: always-available in MMSRC.
- SGM572 source: in _SUBPROGRAMS (staged).
- SGM571 source: in module folder (staged).
- SGM574CL + SGM574: in _SUBPROGRAMS (staged).
- EDUUSR.pf, HRDUSR.pf: in _SUBPROGRAMS (staged).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMDSH | PF | Available | Discount Master Header; key SDSCDE (2,0) |
| SGMDSD | PF | Available | Discount Detail Bands; composite key SDSCDE+SDSLVF |
| SGMDSHL1 | LF | Available | Logical index on SGMDSH keyed by SDSHRT (short name) |
| MENUCTL | PF | Available | Menu control file; key 1 |
| SCHUSR | PF | Available | School User Master; key SCHNUM |
| EDUUSR | PF | Available | EDU user identification; key EDUNUM |
| HRDUSR | PF | Available | HRD user identification; key HRDNUM |
| TBLFLD | PF | Available (MMSRC) | Table file backing TBLF03/TBLF04 lookups |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM570CL | CLP | Available | Controller |
| SGM570 | RPG | Available | Main program |
| SGM580 | RPG | Available (CTLSRC) | Auth utility; always available |
| SGM572 | RPG | Available | Discount code search popup |
| SGM571 | RPG | Available | Discount detail band maintenance |
| SGM574CL | CLP | Available | Print controller |
| SGM574 | RPG | Available | Print program |
| DEV500 | RPG | Available (CTLSRC) | Record lock dialog |
| DATE10 | RPG | Available (CTLSRC) | Date utility |
| DAT507 | RPG | Available (CTLSRC) | Date conversion |
| TBLF03 | RPG | Available (MMSRC) | Interactive table selection |
| TBLF04 | RPG | Available (MMSRC) | Table value validation/lookup |
| SBMPGM | CLP | Available (CTLSRC) | Batch job submission (used by SGM574CL) |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM570FM | DSPF | Available | SCRN1 + SCRN2 |
| SGM572FM | DSPF | Available | SGM572 search subfile |
| DEV500FM | DSPF | Available | Record lock dialog screen |

### A.4 Printer Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM574RP | PRTF | Available | Discount listing report format |

### A.5 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files (PF/LF) | 8 | 8 | 0 |
| Programs (RPG/CLP) | 13 | 13 | 0 |
| Display Files | 3 | 3 | 0 |
| Printer Files | 1 | 1 | 0 |
| **Total** | **25** | **25** | **0** |

---

## Appendix B: Source Code Listing

### File Index

| Section | File | Lines | Type |
|---|---|---|---|
| B.1 | SGM570CL.clp | 28 | OPM CL |
| B.2 | SGM570.rpg | 490 | OPM RPG III |
| B.3 | SGM570FM.dspf | 135 | DDS Display File |

*Source code available in: `01_SOURCE_FILE/07_Student_Discount_Master/`*

---

## Appendix C: Modification History

| Date | Author | Program | Change |
|---|---|---|---|
| 31/05/2001 | Tay Lai Hoon Janice (TAYLH) | SGM570 | Initial creation |
| 01/06/2001 | Tay Lai Hoon Janice (TAYLH) | SGM571 | Initial creation (companion module) |
| 09/09/2010 | TAYLH | SGM571 | Allow Level From = 0 (mandatory check commented out) |
