# SGM544 -- Closing Hours Information Maintenance
## Business Rules Wiki

> **Module:** SGM544CL / SGM544 -- Closing Hours Information Maintenance
> **System:** Yamaha Music (Asia) Pte Ltd -- JDA AS/400 System
> **Library:** BIBASSRC / SCSRC
> **Date Analysed:** December 2026
> **Status:** Confirmed from source code

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [User Stories](#2-user-stories)
3. [Business Rules](#3-business-rules)
4. [Process Flows](#4-process-flows)
5. [Validation Rules](#5-validation-rules)
6. [Data Entities](#6-data-entities)
7. [External Interfaces](#7-external-interfaces)
8. [Security and Authorization](#8-security-and-authorization)
9. [Error Messages](#9-error-messages)
10. [Outstanding Questions](#10-outstanding-questions)
11. [Business Rule Summary Map](#11-business-rule-summary-map)

---

## 1. System Overview

### Purpose

SGM544CL/SGM544 is an **interactive OPM RPG maintenance program** for managing Closing Hours detail records. It allows users to create, view, update, and delete individual closing hour time-slot entries under a given Closing Hours header code. The program uses a two-screen flow: SCRN1 captures the Closing Hour Code, Start Date and Start Time (the composite key); SCRN2 captures End Date, End Time, Closing Type, and an optional Remark.

The module is part of the School Administration subsystem and maintains the SGMCLD (Closing Hours Details) physical file, with SGMCLH (Closing Hours Header) used for code validation and description lookup.

### Programs Analysed

| File | Type | Lines | Notes |
|---|---|---|---|
| SGM544CL | CLP | 10 | Controller -- declares &CLCOD=' ', calls SGM544 |
| SGM544 | RPG OPM | 483 | Main Closing Hours Details Maintenance program |
| SGM544FM | DDS DSPF | 145 | Display file: SCRN1 (code/date/time entry) + SCRN2 (end date/time/type) |
| SGM545CL | CLP | 6 | CLP wrapper -- calls SGM545 for batch print |
| SGM545 | RPG OPM | 121 | Batch report: prints all SGMCLH/SGMCLD records |
| SGM545RP | DDS PRTF | 155 | Printer file for SGM545 |
| SGM549 | RPG OPM | 161 | Closing Hours Header search subfile (Cmd02) |
| SGM549FM | DDS DSPF | 82 | Display file for SGM549 |
| SGM550 | RPG OPM | 236 | Closing Hours Detail search subfile (Cmd03) |
| SGM550FM | DDS DSPF | 107 | Display file for SGM550 |
| SGMCLH | DDS PF | 11 | Closing Hours Header (key: SCLCOD 3A) |
| SGMCLD | DDS PF | 14 | Closing Hours Details (key: SCLCOD + SCLSDT + SCLSTI) |
| SGMCLDL1 | DDS LF | 3 | Logical view on SGMCLD keyed by SCLSDT + SCLEDT |

### Amendment History

| Date | Author | Change |
|---|---|---|
| 29/12/2000 | TAYLH | Initial creation |
| 01/06/2005 | TAYLH | Add fields in SGMCLD (type, desc) |
| 24/11/2005 | TAYLH | Add '?' beside Closing Type for popup lookup |
| 16/02/2006 | TAYLH | Renamed SCDDSC to SCLREM |
| 03/12/2015 | TAYLH | Not allow delete if start date of closing code is in the past (IN71 guard) |

---

## 2. User Stories

### US-001: Create a New Closing Hours Detail Record

**As a** school administrator,
**I want** to enter a new closing time-slot for a Closing Hours code,
**so that** the system knows when the school is closed on a specific date and time range.

| Attribute | Value |
|---|---|
| Actor | School Administrator |
| Trigger | User enters Closing Hour Code + Start Date + Start Time on SCRN1, presses Cmd07 |
| Pre-condition | Closing Hour Code exists in SGMCLH |
| Main Flow | 1. Enter WCLCOD, VCLSDT (DDMMYYYY), WCLSTI on SCRN1. 2. Press Cmd07. 3. System validates all three fields. 4. System writes tentative SGMCLD record. 5. SCRN2 displayed for end date/time/type/remark. 6. Press Cmd07 to save. |
| Post-condition | New SGMCLD record written with SCLCOD + SCLSDT + SCLSTI as key |
| Business Rules | BR-001, BR-002, BR-003, BR-004, BR-005, BR-006 |

---

### US-002: Update an Existing Closing Hours Detail Record

**As a** school administrator,
**I want** to update the end date, end time, closing type, or remark of an existing closing hour record,
**so that** I can correct or extend closing hour details.

| Attribute | Value |
|---|---|
| Actor | School Administrator |
| Trigger | User navigates to an existing record (via Cmd03 search or Roll keys), presses Cmd07 on SCRN2 |
| Pre-condition | Record exists in SGMCLD with the matching composite key |
| Main Flow | 1. Find record via Cmd03 (SGM550 search) or Roll keys. 2. GETREC chains SGMCLD. 3. DEV500 handles record lock if locked. 4. SCRN2 displayed with existing data. 5. User modifies fields and presses Cmd07. 6. System validates and UPDATR SGMCLD. |
| Post-condition | SGMCLD record updated: SCLEDT, SCLETI, SCLTYP, SCLREM |
| Business Rules | BR-007, BR-008, BR-009, BR-010, BR-011 |

---

### US-003: Delete a Closing Hours Detail Record

**As a** school administrator,
**I want** to delete a closing hour detail record that is no longer needed,
**so that** the system does not apply incorrect closing restrictions.

| Attribute | Value |
|---|---|
| Actor | School Administrator |
| Trigger | User presses Cmd24 on SCRN2 |
| Pre-condition | Record exists; Start Date > SYSDAT (IN71 must be set) |
| Main Flow | 1. Navigate to record. 2. On SCRN2 press Cmd24. 3. System checks IN71 (future start date). 4. If allowed: CHAIN SGMCLD, DELET SGMCLD. 5. Return to SCRN1. |
| Restriction | Delete is only shown when N51 and IN71 are both set (SCRN2 CF24 conditional) |
| Business Rules | BR-012 |

---

### US-004: Search for Closing Hours Records

**As a** school administrator,
**I want** to search for a Closing Hours header code or a specific closing time-slot,
**so that** I can quickly locate records without scrolling manually.

| Attribute | Value |
|---|---|
| Actor | School Administrator |
| Trigger | Cmd02 (SGM549 header search) or Cmd03 (SGM550 detail search) |
| Pre-condition | SGMCLH/SGMCLD contain records |
| Main Flow | Cmd02: Calls SGM549, returns OUTCD1 (closing code). Cmd03: Calls SGM550 with OUTCD1+OUTNM2+OUTNM3+OUTCD4, returns code/start date/start time. |
| Post-condition | WCLCOD/VCLSDT/WCLSTI populated from search result |
| Business Rules | BR-013 |

---

### US-005: Print Closing Hours Listing

**As a** school administrator,
**I want** to print the full list of Closing Hours header and detail records,
**so that** I have a physical or spooled copy for review.

| Attribute | Value |
|---|---|
| Actor | School Administrator |
| Trigger | Cmd05 on SCRN1 |
| Pre-condition | SGMCLH/SGMCLD contain records |
| Main Flow | EXSR PRINT calls CALL 'SBMPGM' PARM('SGM545'), which submits SGM545 as a batch job. SGM545 reads all SGMCLH records, for each chains SGMCLD, converts dates/times, looks up SCLTYP description via TBLF04, and writes report lines to SGM545RP. |
| Post-condition | Spooled report file generated |
| Business Rules | BR-014 |

---

## 3. Business Rules

### BR-001: Closing Hour Code Must Be Entered and Valid

| Field | Value |
|---|---|
| Rule ID | BR-001 |
| Type | Validation |
| Condition | WCLCOD = *BLANK triggers ERR,1. CHAIN SGMCLH fails (IN96 = 1) triggers ERR,2. |
| System Behavior | *IN21 set, ERROR message displayed, GOTO SCR01. User must correct. |
| Source Location | SGM544 L180-192 |
| Error Messages | ERR,1 = "Opening hour code must be entered." ERR,2 = "Openign hour code is not valid." (note: typo in source, preserved verbatim) |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-002: Start Date Must Be Entered, Valid Format, and in Valid Year Range

| Field | Value |
|---|---|
| Rule ID | BR-002 |
| Type | Validation |
| Condition | VCLSDT = *ZEROS: ERR,3. CALL SGM525 returns ERRFDT='Y': ERR,4 (invalid DDMMYYYY). CALL DAT506 returns ERRFDT='Y': year out of range. |
| System Behavior | *IN22 set, ERROR message displayed, GOTO SCR01. |
| Source Location | SGM544 L194-227 |
| Error Messages | ERR,3 = "Start date must be entered." ERR,4 = "Start date is invalid." |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-003: Start Time Must Be Between 0800 and 2030

| Field | Value |
|---|---|
| Rule ID | BR-003 |
| Type | Validation |
| Condition | WCLSTI = *ZEROS: ERR,5. WCLSTI < 0800 OR WCLSTI > 2030: ERR,6. |
| System Behavior | *IN23 set, ERROR message displayed, GOTO SCR01. |
| Source Location | SGM544 L229-239 |
| Error Messages | ERR,5 = "Start time must be entered." ERR,6 = "Start time must be between 0800 and 2030." |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-004: End Date Must Be Entered, Valid, and >= Start Date

| Field | Value |
|---|---|
| Rule ID | BR-004 |
| Type | Validation |
| Condition | VCLEDT = *ZEROS: ERR,7. SGM525 fails: ERR,8. DAT506 fails: year out of range. WCLEDT < WCLSDT: ERR,9. |
| System Behavior | *IN24 set, ERROR message displayed, GOTO SCR02. |
| Source Location | SGM544 L350-389 |
| Error Messages | ERR,7 = "End date must be entered." ERR,8 = "End date is invalid." ERR,9 = "End date must be >= start date." |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-005: End Time Must Be Between 0830 and 2100 and >= Start Time

| Field | Value |
|---|---|
| Rule ID | BR-005 |
| Type | Validation |
| Condition | WCLETI = *ZEROS: ERR,10. WCLETI < 0830 OR WCLETI > 2100: ERR,11. WCLETI < WCLSTI: ERR,12. |
| System Behavior | *IN25 set, ERROR message displayed, GOTO SCR02. |
| Source Location | SGM544 L392-407 |
| Error Messages | ERR,10 = "End time must be entered." ERR,11 = "End time must be between 0830 and 2100." ERR,12 = "End time must be >= Start time." |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-006: Closing Type Must Be Entered and Valid

| Field | Value |
|---|---|
| Rule ID | BR-006 |
| Type | Validation |
| Condition | WCLTYP = *BLANK: ERR,14. TBLF04 returns TBLYN <> 'Y': ERR,15. WCLTYP = '?' triggers TBLF03 popup for selection. |
| System Behavior | *IN26 set, ERROR message displayed, GOTO SCR02. Valid type codes stored in TBLFILE under partition 'SCLTYP' (P=Public Holiday, Y=YMS Holiday). |
| Source Location | SGM544 L410-443 |
| Error Messages | ERR,14 = "Closing type must be entered." ERR,15 = "Closing type is not valid." |
| Date | 2005-06-01 (amended to add type field) |
| Stakeholders | School administrators |

---

### BR-007: Tentative Record Write on SCRN1 Accept

| Field | Value |
|---|---|
| Rule ID | BR-007 |
| Type | Data Management |
| Condition | Record not found (IN99=1) AND IN51=1 (new record path) |
| System Behavior | Program writes a tentative SGMCLD record with SCLCOD+SCLSDT+SCLSTI filled, SCLEDT/SCLETI/SCLTYP/SCLREM left at default. Record is locked by the job. |
| Source Location | SGM544 L309-317 (block 99 51 DO...ENDDO) |
| Risk | If user presses Cmd01 on SCRN2, tentative record is deleted (DELET SGMCLD) during Cmd01 handler. |
| Date | 2000-12-29 |
| Stakeholders | School administrators, Data integrity |

---

### BR-008: Record Lock Handling via DEV500

| Field | Value |
|---|---|
| Rule ID | BR-008 |
| Type | Concurrency |
| Condition | CHAIN SGMCLD with *LOCK fails (IN98 = 1) -- record locked by another user |
| System Behavior | CALL DEV500 with program name 'SGM544', file name 'SGMCLD', CMD01='Y', WRNMSG=ERR,13. If user presses '1' (Cmd01), GOTO SCR01. Otherwise GOTO RETRY to chain again. |
| Source Location | SGM544 L252-271 (GETREC/RETRY section) |
| Error Messages | ERR,13 = "Determine who is using subject no. before pressing Cmd 05" |
| Date | 2000-12-29 |
| Stakeholders | Multi-user environments |

---

### BR-009: Tentative Record Cancelled on SCRN2 Cmd01

| Field | Value |
|---|---|
| Rule ID | BR-009 |
| Type | Data Management |
| Condition | KA (Cmd01) pressed on SCRN2 AND IN51 = 1 (tentative new record) |
| System Behavior | CHAIN SGMCLD by KEYDTL; if found (N99): DELET SGMCLD. Fields reset. UNLCK SGMCLD. GOTO SCR01. |
| Source Location | SGM544 L327-341 |
| Date | 2000-12-29 |
| Stakeholders | Data integrity |

---

### BR-010: Date Format Conversion -- Internal YMD, Display DMY

| Field | Value |
|---|---|
| Rule ID | BR-010 |
| Type | Date Handling |
| Condition | All date fields stored internally as YYYYMMDD (8-digit numeric). Display format is DDMMYYYY. |
| System Behavior | DAT507 called with INFORM='DMY' OTFORM='YMD' before store. DAT507 called with INFORM='YMD' OTFORM='DMY' before display. Edit word '  /  /    ' applied on screen for visual formatting. |
| Source Location | SGM544 L113-117, L222-226, L283-287, L377-381 |
| Date | 2000-12-29 |
| Stakeholders | All users |

---

### BR-011: Closing Type Description Lookup via TBLF04

| Field | Value |
|---|---|
| Rule ID | BR-011 |
| Type | Reference Data |
| Condition | Per SGMCLD record, SCLTYP is validated and described |
| System Behavior | CALL TBLF04 with TBLNAM='SCLTYP' and TBLVAL=SCLTYP. Returns TBLDSC (35A) and TBLYN (Y/N). TBLDSC is displayed in WCLTYT field on SCRN2. Known values: 'P'=Public Holiday, 'Y'=YMS Holiday. |
| Source Location | SGM544 L292-303, L429-442 |
| Date | 2005-06-01 |
| Stakeholders | School administrators |

---

### BR-012: Delete Protected by Start Date Guard (IN71)

| Field | Value |
|---|---|
| Rule ID | BR-012 |
| Type | Delete Protection |
| Condition | SCLSDT > SYSDT8 (start date is in the future) |
| System Behavior | *IN71 is set when SCLSDT > SYSDT8. SCRN2 CMD24 is only shown when N51 (existing record) AND IN71 (future start date). If start date is in the past, Cmd24 is hidden and delete is blocked. |
| Source Location | SGM544 L275-278; SGM544FM SCRN2 L80: N51 71 CF24 |
| Date | 2015-12-03 (amended by TAYLH) |
| Stakeholders | Data integrity, Audit |

---

### BR-013: Header Code Description Auto-populated from SGMCLH

| Field | Value |
|---|---|
| Rule ID | BR-013 |
| Type | Reference Data |
| Condition | WCLCOD is entered or selected |
| System Behavior | CHAIN SGMCLH using WCLCOD. If found (N99): MOVEL SCLDSC -> WCLDSC. Description displayed on SCRN1 beside the code for user confirmation. |
| Source Location | SGM544 L61-64, L87-88, L185-186 |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-014: Report Submission via SBMPGM (Batch)

| Field | Value |
|---|---|
| Rule ID | BR-014 |
| Type | Reporting |
| Condition | Cmd05 (KE) pressed on SCRN1 |
| System Behavior | EXSR PRINT calls CALL 'SBMPGM' PARM('SGM545'). SGM545 is submitted as a batch job. It reads all SGMCLH records, for each uses SETLL+READE on SGMCLD by SCLCOD, and prints header + detail lines to SGM545RP. Date fields converted DMY via DAT507. Type description fetched via TBLF04. |
| Source Location | SGM544 L463-466; SGM545 L67-120 |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-015: Roll Keys for Sequential Navigation

| Field | Value |
|---|---|
| Rule ID | BR-015 |
| Type | Navigation |
| Condition | Roll Up (IN88) or Roll Down (IN89) keys pressed on SCRN1 |
| System Behavior | Roll Up: READ SGMCLD (forward). EOF (IN55): reset to *LOVAL, SETLL, READ again. Roll Down: READP SGMCLD (backward). EOF (IN55): reset to *HIVAL, SETGT, READP again. Date converted to DMY before display. |
| Source Location | SGM544 L129-175 |
| Date | 2000-12-29 |
| Stakeholders | School administrators |

---

### BR-016: System Date Obtained via DATE10 + DAT507 Conversion

| Field | Value |
|---|---|
| Rule ID | BR-016 |
| Type | Date Initialisation |
| Condition | Program startup |
| System Behavior | CALL 'DATE10' returns SCDATE (DDMMYYYY, 8A). CALL DAT507 with INFORM='DMY' OTFORM='YMD' converts SCDATE to SYSDT8 (YYYYMMDD, 8N) for internal date comparisons. SCDATE is used directly for screen display. |
| Source Location | SGM544 L46-55 |
| Date | 2000-12-29 |
| Stakeholders | All users, Date guard BR-012 |

---

## 4. Process Flows

### Process: SGM544 Main Flow

```
SGM544CL invoked (&CLCOD = ' ')
  |
  +-- CALL SGM544(&CLCOD)
        |
        +-- Init: OPEN/CHAIN MENUCTL (key=1) -> CTLCTR, CTLSCR
        |   +-- CALL DATE10 -> SCDATE (DDMMYYYY)
        |   +-- CALL DAT507 (DMY->YMD) -> SYSDT8 (YYYYMMDD)
        |   +-- MOVEL INCDEA -> WCLCOD (from parm, initially blank)
        |   +-- If WCLCOD not blank: CHAIN SGMCLH -> WCLDSC
        |
        +-- SCR01 loop (EXFMT SCRN1)
        |   +-- KA (Cmd01): GOTO END (LR set, program ends)
        |   +-- KB (Cmd02): CALL SGM549 -> OUTCD1 (selected code)
        |   +-- KC (Cmd03): CALL SGM550 -> OUTCD1+OUTNM2+OUTNM3 (code+startdt+starttime)
        |   +-- KE (Cmd05): EXSR PRINT -> CALL SBMPGM('SGM545')
        |   +-- Roll Up (88): READ SGMCLD forward; wrap at EOF
        |   +-- Roll Down (89): READP SGMCLD backward; wrap at BOF
        |   +-- KG (Cmd07): validate WCLCOD -> VCLSDT -> WCLSTI
        |       +-- SGM525 (date format check) + DAT506 (year range check)
        |       +-- DAT507 (DMY->YMD) -> WCLSDT
        |
        +-- GETREC: CHAIN SGMCLD by KEYDTL (*LOCK)
        |   +-- If locked (IN98): CALL DEV500 -> retry or SCR01
        |   +-- If exists (N99): load end date/time/type/remark; IN71 guard check
        |   +-- If new (IN99+IN51): WRITER SGMCLD (tentative)
        |
        +-- SCR02 loop (EXFMT SCRN2)
            +-- KA (Cmd01) + IN51: DELET tentative SGMCLD, UNLCK, GOTO SCR01
            +-- KY (Cmd24) + IN71: CHAIN + DELET SGMCLD confirmed delete
            +-- KG (Cmd07): validate VCLEDT -> WCLETI -> WCLTYP
                +-- TBLF03 popup (if WCLTYP='?')
                +-- TBLF04 validate type code
                +-- DAT507 (DMY->YMD) -> WCLEDT
                +-- CHAIN SGMCLD, UPDATR (update mode)
                +-- GOTO SCR01
```

---

## 5. Validation Rules

| Validation | Condition | Action on Failure |
|---|---|---|
| Closing Hour Code blank | WCLCOD = *BLANK | *IN21 set, ERR,1 displayed, GOTO SCR01 |
| Closing Hour Code invalid | CHAIN SGMCLH fails (IN96) | *IN21 set, ERR,2 displayed, GOTO SCR01 |
| Start Date blank | VCLSDT = *ZEROS | *IN22 set, ERR,3 displayed, GOTO SCR01 |
| Start Date format | SGM525 returns 'Y' | *IN22 set, ERR,4 displayed, GOTO SCR01 |
| Start Date year range | DAT506 returns 'Y' | *IN22 set, GOTO SCR01 |
| Start Time blank | WCLSTI = *ZEROS | *IN23 set, ERR,5 displayed, GOTO SCR01 |
| Start Time range | WCLSTI < 0800 or > 2030 | *IN23 set, ERR,6 displayed, GOTO SCR01 |
| End Date blank | VCLEDT = *ZEROS | *IN24 set, ERR,7 displayed, GOTO SCR02 |
| End Date format | SGM525 returns 'Y' | *IN24 set, ERR,8 displayed, GOTO SCR02 |
| End Date year range | DAT506 returns 'Y' | *IN24 set, GOTO SCR02 |
| End Date >= Start Date | WCLEDT < WCLSDT | *IN24 set, ERR,9 displayed, GOTO SCR02 |
| End Time blank | WCLETI = *ZEROS | *IN25 set, ERR,10 displayed, GOTO SCR02 |
| End Time range | WCLETI < 0830 or > 2100 | *IN25 set, ERR,11 displayed, GOTO SCR02 |
| End Time >= Start Time | WCLETI < WCLSTI | *IN24 set, ERR,12 displayed, GOTO SCR02 |
| Closing Type blank | WCLTYP = *BLANK | *IN26 set, ERR,14 displayed, GOTO SCR02 |
| Closing Type invalid | TBLF04 returns TBLYN <> 'Y' | *IN26 set, ERR,15 displayed, GOTO SCR02 |

---

## 6. Data Entities

### Entity: Closing Hours Header (SGMCLH)

**Type:** Physical File (DDS PF) | **Key:** SCLCOD (3A, UNIQUE)

| Field | Type | Description |
|---|---|---|
| SCLCOD | 3A | Closing Hour Code (primary key) |
| SCLDSC | 40A | Description |
| SLHCDT | 8,0 | Created Date (YYYYMMDD) |
| SLHCTI | 6,0 | Created Time |
| SLHCID | 5,0 | Created By (User#) |
| SLHUDT | 8,0 | Updated Date (YYYYMMDD) |
| SLHUTI | 6,0 | Updated Time |
| SLHUID | 5,0 | Updated By (User#) |

---

### Entity: Closing Hours Details (SGMCLD)

**Type:** Physical File (DDS PF) | **Key:** SCLCOD + SCLSDT + SCLSTI (composite, UNIQUE)

| Field | Type | Description |
|---|---|---|
| SCLCOD | 3A | Closing Hour Code (FK to SGMCLH) |
| SCLSDT | 8,0 | Start Date (YYYYMMDD) |
| SCLSTI | 4,0 | Start Time (HHMM, 0800-2030) |
| SCLEDT | 8,0 | End Date (YYYYMMDD) |
| SCLETI | 4,0 | End Time (HHMM, 0830-2100) |
| SCLTYP | 1A | Closing Type (P=Public Holiday, Y=YMS Holiday) |
| SCLREM | 40A | Remark (renamed from SCDDSC on 16/02/2006) |

---

### Entity: Closing Hours Details Logical View (SGMCLDL1)

**Type:** Logical File (DDS LF) | **Key:** SCLSDT + SCLEDT | **Physical File:** SGMCLD

Used for date-range based access (e.g. reporting by date range). Not directly used by SGM544 but available for other consumers.

---

## 7. External Interfaces

### Program Calls

| Called Program | Caller | Purpose | Available |
|---|---|---|---|
| SGM544 | SGM544CL | Main maintenance program | Yes -- BIBASSRC/SCSRC |
| DATE10 | SGM544, SGM545 | Get system date DDMMYYYY | Yes -- BIBASSRC/CTLSRC |
| DAT507 | SGM544, SGM545 | Convert date DMY/YMD | Yes -- BIBASSRC/CTLSRC |
| DAT506 | SGM544 | Validate year range | Yes -- BIBASSRC/CTLSRC |
| SGM525 | SGM544 | Validate DDMMYYYY date format | Yes -- BIBASSRC/SCSRC |
| SGM549 | SGM544 | Closing Hours Header search subfile | Yes -- BIBASSRC/SCSRC |
| SGM550 | SGM544 | Closing Hours Detail search subfile | Yes -- BIBASSRC/SCSRC |
| DEV500 | SGM544 | Record lock handler | Yes -- BIBASSRC/CTLSRC |
| TBLF03 | SGM544 | Table popup for Closing Type selection | Yes -- BIBASSRC/MMSRC |
| TBLF04 | SGM544, SGM545 | Table value validation and description | Yes -- BIBASSRC/MMSRC |
| SBMPGM | SGM544 | Submit batch print job (SGM545) | Yes -- BIBASSRC/CTLSRC |
| SGM545 | SBMPGM (batch) | Print Closing Hours listing | Yes -- BIBASSRC/SCSRC |

---

### File Interfaces

| File | Source Library | Operation | Purpose |
|---|---|---|---|
| SGMCLH | BIBASSRC/SCSRC | CHAIN (read-only) | Header code validation and description |
| SGMCLD | BIBASSRC/SCSRC | CHAIN + WRITER + UPDATR + DELET + READ + READP | Main maintenance target file |
| SGMCLDL1 | BIBASSRC/SCSRC | Not used by SGM544 directly | Alternate access path (available for reports) |
| MENUCTL | BIBASSRC/CTLSRC | CHAIN key=1 | Screen header control (CTLCTR, CTLSCR) |
| TBLFILE | BIBASSRC/MMSRC | Via TBLF03/TBLF04 | Closing Type reference codes (SCLTYP partition) |

---

## 8. Security and Authorization

SGM544CL passes &CLCOD=' ' (blank) as the opening Closing Hour Code. No authentication or access-level check is performed within SGM544. The program uses standard IBM i job-level authority for file access.

User identity is obtained from PSDS positions 254-263 (QUSER) for display purposes in screen header. No user-specific data filtering or authority validation is applied by the program itself.

DEV500 (record lock handler) provides concurrent-user protection but not access control.

---

## 9. Error Messages

| # | ERR Table | Message Text | Indicator Set | Location |
|---|---|---|---|---|
| 1 | ERR,1 | Opening hour code must be entered. | *IN21 | SCRN1 |
| 2 | ERR,2 | Openign hour code is not valid. *(typo -- source verbatim)* | *IN21 | SCRN1 |
| 3 | ERR,3 | Start date must be entered. | *IN22 | SCRN1 |
| 4 | ERR,4 | Start date is invalid. | *IN22 | SCRN1 |
| 5 | ERR,5 | Start time must be entered. | *IN23 | SCRN1 |
| 6 | ERR,6 | Start time must be between 0800 and 2030. | *IN23 | SCRN1 |
| 7 | ERR,7 | End date must be entered. | *IN24 | SCRN2 |
| 8 | ERR,8 | End date is invalid. | *IN24 | SCRN2 |
| 9 | ERR,9 | End date must be >= start date. | *IN24 | SCRN2 |
| 10 | ERR,10 | End time must be entered. | *IN25 | SCRN2 |
| 11 | ERR,11 | End time must be between 0830 and 2100. | *IN25 | SCRN2 |
| 12 | ERR,12 | End time must be >= Start time. | *IN24 | SCRN2 |
| 13 | ERR,13 | Determine who is using subject no. before pressing Cmd 05 | (DEV500 WRNMSG) | GETREC |
| 14 | ERR,14 | Closing type must be entered. | *IN26 | SCRN2 |
| 15 | ERR,15 | Closing type is not valid. | *IN26 | SCRN2 |

**Note:** ERR,2 contains a typo ("Openign" instead of "Opening") -- this is preserved verbatim from the source code.

---

## 10. Outstanding Questions

| # | Question | Impact |
|---|---|---|
| 1 | What are the valid SCLTYP codes in the TBLFILE SCLTYP partition? Source comments show P=Public Holiday and Y=YMS Holiday -- are there others? | Needed to fully document BR-006 type validation |
| 2 | SGMCLDL1 (keyed by SCLSDT+SCLEDT) is defined but SGM544 does not reference it. What program reads it? | Needed for complete dependency mapping |
| 3 | The SCRN1 title bar shows "Closing Hours Informatin Maintenance" (typo in display file L33) and SCRN2 shows "Closing Hours Information Mainte-nance" (line-wrapped). Are these cosmetic only? | Low impact -- cosmetic only |
| 4 | The SGM544FM SCRN2 shows Remark field (*IN27 indicator) but IN27 is never set/reset in SGM544.RPG. Is IN27 used by another caller? | Need to determine if remark field highlight has any gate condition |
| 5 | SGM549 can call SGM550 inline (option 'I' in the subfile). How does this interact with SGM544's separate Cmd03 SGM550 call? | Needed for correct user story on search flow |

---

## 11. Business Rule Summary Map

| BR ID | Category | Location | Rule Summary |
|---|---|---|---|
| BR-001 | Validation | SGM544 L180-192 | Closing Hour Code must be entered and valid in SGMCLH |
| BR-002 | Validation | SGM544 L194-227 | Start Date must be entered, valid DDMMYYYY, valid year range |
| BR-003 | Validation | SGM544 L229-239 | Start Time must be 0800-2030 |
| BR-004 | Validation | SGM544 L350-389 | End Date must be entered, valid, >= Start Date |
| BR-005 | Validation | SGM544 L392-407 | End Time must be 0830-2100 and >= Start Time |
| BR-006 | Validation | SGM544 L410-443 | Closing Type must be entered and in TBLFILE SCLTYP partition |
| BR-007 | Data Management | SGM544 L309-317 | Tentative SGMCLD record written at SCRN1 Cmd07 |
| BR-008 | Concurrency | SGM544 L252-271 | Record lock handled by DEV500 with retry option |
| BR-009 | Data Management | SGM544 L327-341 | Tentative record deleted on SCRN2 Cmd01 cancel |
| BR-010 | Date Handling | SGM544 L113-117 | Dates stored YYYYMMDD, displayed DDMMYYYY via DAT507 |
| BR-011 | Reference Data | SGM544 L292-303 | Closing Type description from TBLF04 (SCLTYP partition) |
| BR-012 | Delete Protection | SGM544 L275-278 | Delete only allowed when Start Date > SYSDAT (IN71) |
| BR-013 | Reference Data | SGM544 L61-64 | Header description auto-populated from SGMCLH |
| BR-014 | Reporting | SGM544 L463-466 | Cmd05 submits SGM545 batch print via SBMPGM |
| BR-015 | Navigation | SGM544 L129-175 | Roll Up/Down for sequential SGMCLD navigation with wrap |
| BR-016 | Date Initialisation | SGM544 L46-55 | System date from DATE10, converted to YYYYMMDD via DAT507 |
