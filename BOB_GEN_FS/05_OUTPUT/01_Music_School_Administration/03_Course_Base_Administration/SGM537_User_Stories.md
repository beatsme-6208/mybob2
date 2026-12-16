# SGM537 -- Course Base File Maintenance
## User Stories, Business Rules & Requirements Inventory
**Module:** Course Base Administration  
**Area:** Music School Administration  
**Primary Controller:** SGM537CL  
**Primary Program:** SGM537  
**Library:** BIBASSRC / SCSRC  
**Generated:** December 2026  
**Prompt Version:** 3.0  

---

## Source Files Analyzed

| File | Type | Lines | Location |
|---|---|---|---|
| SGM537CL | CLP (Controller) | 31 | BIBASSRC/SCSRC |
| SGM537 | RPG IV (OPM) | 504 | BIBASSRC/SCSRC |
| SGM537FM | DDS DSPF | 165 | BIBASSRC/SCSRC |
| SGM580 | RPG IV (Auth sub-program) | 149 | BIBASSRC/SCSRC |
| SGM539 | RPG IV (Search subfile) | 278 | BIBASSRC/SCSRC |
| SGM538 | RPG IV (Get descriptions) | 69 | BIBASSRC/SCSRC |
| SGM540 | RPG IV (Batch print) | 91 | BIBASSRC/SCSRC |
| SGM542 | RPG IV (Multi-select) | 510 | BIBASSRC/SCSRC |
| SGMBSE.PF | DDS PF | 24 | BIBASSRC/SCSRC |

---

## Deliverable 1: Business Rules Inventory

| Rule ID | Description | Category | Source | Priority | Testable |
|---|---|---|---|---|---|
| BR-001 | A School User must be authenticated by SGM580 before the Course Base maintenance screen can be accessed. If authentication fails (CANCOD not 'OK'), the program exits without displaying SCRN1. | Authorization | SGM537CL:20-23 | Critical | Yes |
| BR-002 | The minimum access level required to run SGM537 is 1. This is hard-coded as MINLVL=1 in SGM537CL. | Authorization | SGM537CL:6,21 | Critical | Yes |
| BR-003 | The Course Base Number (BSENUM) is mandatory and must be greater than zero for any hierarchy record to be created or maintained. | Validation | SGM537:129-132 | Critical | Yes |
| BR-004 | A Sub-Base record (SBSNUM > 0) cannot be created unless the parent Base record (BSENUM) already exists in SGMBSE. | Data Integrity | SGM537:197-210 | Critical | Yes |
| BR-005 | A Category record (CATNUM > 0) cannot be created unless both the parent Base (BSENUM) and Sub-Base (SBSNUM) records already exist in SGMBSE. | Data Integrity | SGM537:171-193 | Critical | Yes |
| BR-006 | A Sub-Category record (SCTNUM > 0) cannot be created unless Base, Sub-Base, and Category all exist in SGMBSE. | Data Integrity | SGM537:136-166 | Critical | Yes |
| BR-007 | A Finance Major Account (FINCOD) is required for Course Base (Level 1) records. The field cannot be zero/blank at the base level. | Validation | SGM537:402-411 | High | Yes |
| BR-008 | A Finance Major Account code entered for any hierarchy level must exist in the GLMAJR (GL Major Accounts) table. An invalid code prevents saving. | Validation | SGM537:390-399 | High | Yes |
| BR-009 | The Course Base Description (SGBBSD) is required. The program loops back to the detail screen if it is blank. | Validation | SGM537:343 | High | Yes |
| BR-010 | If the Short Name (SGBSNM) is left blank, it defaults to the first characters of the Description (SGBBSD). | Workflow | SGM537:344-346 | Medium | Yes |
| BR-011 | A Base Status code entered as '?' or ' ' invokes the TBLF03 popup to allow the user to select a valid value from the TBLFLD table (table name 'SGBSTS'). | Workflow | SGM537:359-374 | Medium | Yes |
| BR-012 | The Base Status description (BASDSC) is retrieved by calling TBLF04 with TBLNAM='SGBSTS' and the entered status code. | Workflow | SGM537:376-380 | Medium | Yes |
| BR-013 | On Cmd07 (Accept/Save), the system records the current school user internal number as the updater (SGBUID) and the current system time as the update timestamp (SGBUTI). | Data Integrity | SGM537:425-434 | High | Yes |
| BR-014 | On new record creation, the system records the school user internal number as the creator (SGBCID) and the current system time as the creation timestamp (SGBCTI). | Data Integrity | SGM537:227-235 | High | Yes |
| BR-015 | When the user cancels (Cmd01) on a newly created record (indicator *IN60=1), the system deletes the skeleton record from SGMBSE before returning to the key-entry screen. | Data Integrity | SGM537:329-333 | High | Yes |
| BR-016 | Cmd24 (Delete) permanently removes the SGMBSE record. No confirmation prompt is shown. | Workflow | SGM537:337-341 | High | Yes |
| BR-017 | Roll-Up (IN88) advances to the next SGMBSE record sequentially by composite key. | Workflow | SGM537:77-94 | Low | Yes |
| BR-018 | Roll-Down (IN89) retrieves the previous SGMBSE record sequentially by composite key. | Workflow | SGM537:96-112 | Low | Yes |
| BR-019 | The print function submits SGM540 as a batch job via SBMPGM when the user presses Enter on SCRN2 (not Cmd05). The batch submission message is sent via MSGJOBQ. | Workflow | SGM537:458-464 | Low | Yes |
| BR-020 | Selective printing (Cmd05 on SCRN2) calls SGM542 (Course Base Multiple Selection) instead of submitting a batch job. | Workflow | SGM537:466-468 | Low | Yes |

---

## Deliverable 2: Requirements Document

| Req ID | Title | Description | Source | Priority | Stakeholders |
|---|---|---|---|---|---|
| REQ-001 | School User Authentication Gate | Before the Course Base maintenance screen is displayed, the system must verify the current AS/400 user is registered as a School User with at least access level 1 for program SGM537. | SGM537CL:20-29 | P0 -- Must Have | School Admin, IT Security |
| REQ-002 | 4-Level Course Base Hierarchy Maintenance | The system must allow creation, update, and deletion of Course Base classification records across four hierarchy levels: Base, Sub-Base, Category, and Sub-Category. Each level is identified by a numeric code. | SGM537:18-447 | P0 -- Must Have | Curriculum Team, School Admin |
| REQ-003 | Hierarchical Referential Integrity | A child-level record cannot be saved unless all parent-level records already exist. Sub-Base requires Base; Category requires Base and Sub-Base; Sub-Category requires all three. | SGM537:136-215 | P0 -- Must Have | Curriculum Team, Data Quality |
| REQ-004 | Finance Major Account Assignment | Each Course Base (level 1) record must have a Finance Major Account code assigned. The code must exist in the GL Major Accounts table. | SGM537:390-411 | P0 -- Must Have | Finance, School Admin |
| REQ-005 | Base Status Code Selection and Validation | Each classification node must have a one-character status code. The user may enter '?' to invoke a popup for selection from the system table 'SGBSTS'. The entered value must be validated. | SGM537:359-380 | P1 -- Should Have | School Admin |
| REQ-006 | Audit Trail Recording | Every record creation and update must record the creating/updating school user internal number and system timestamp in SGMBSE fields SGBCID/SGBCTI/SGBCDT and SGBUID/SGBUTI/SGBUDT. | SGM537:227-235, 425-434 | P0 -- Must Have | Audit, Compliance |
| REQ-007 | Course Base Classification Search | The system must provide a subfile-based search screen (SGM539) allowing the user to search and select an existing course base classification record by description or code. | SGM537:59-68, SGM539 | P1 -- Should Have | School Admin |
| REQ-008 | Full Course Base Listing (Batch Print) | The system must allow printing of the entire Course Base Master listing as a batch job (SGM540 submitted via SBMPGM). The user must receive a notification message on submission. | SGM537:453-464 | P2 -- Nice to Have | School Admin, Management |
| REQ-009 | Selective Course Base Print | The system must allow selective printing of chosen Course Base entries via a multi-selection subfile (SGM542 -> SGM546). | SGM537:466-468, SGM542 | P2 -- Nice to Have | School Admin, Management |
| REQ-010 | Sequential Record Navigation | The system must allow the user to scroll forward and backward through SGMBSE records sequentially using Roll-Up and Roll-Down keys. | SGM537:77-112 | P1 -- Should Have | School Admin |
| REQ-011 | Description and Short Name Management | Each Course Base record must have a mandatory Description (SGBBSD, 40 chars) and an optional Short Name (SGBSNM, 8 chars). If Short Name is left blank, it defaults to the description value. | SGM537:343-346 | P0 -- Must Have | Curriculum Team, School Admin |
| REQ-012 | Safe Record Cancellation (New Records) | When a new record key is entered and the user subsequently cancels (Cmd01), the system must delete the skeleton record that was created to hold the key, leaving no orphan records in SGMBSE. | SGM537:329-333 | P0 -- Must Have | Data Quality |

---

## Deliverable 3: Story Inventory (Summary Table)

| ID | Title | Role | Priority | Source Program | Lines | Confidence | Status |
|---|---|---|---|---|---|---|---|
| US-001 | Authenticate School User Before Maintenance Access | System | P0 | SGM537CL | 1-31 | High | Partial (SGM580 available but DATE10 missing) |
| US-002 | Enter Course Base Classification Key Numbers | School Administrator | P0 | SGM537 | 46-112 | High | Confirmed |
| US-003 | Search and Select Course Base Classification | School Administrator | P1 | SGM537 / SGM539 | 59-68 | High | Confirmed |
| US-004 | Navigate Records with Roll-Up and Roll-Down | School Administrator | P1 | SGM537 | 77-112 | High | Confirmed |
| US-005 | View and Edit Course Base Record Details | School Administrator | P0 | SGM537 | 113-305 | High | Confirmed |
| US-006 | Select Base Status Code via Popup | School Administrator | P1 | SGM537 | 359-374 | Medium | Partial (TBLF03/TBLF04 available in MMSRC) |
| US-007 | Assign Finance Major Account to Base Record | School Administrator | P0 | SGM537 | 385-411 | Medium | Partial (GL0083 missing) |
| US-008 | Save (Accept) Course Base Record | School Administrator | P0 | SGM537 | 417-446 | High | Confirmed |
| US-009 | Delete Course Base Record | School Administrator | P1 | SGM537 | 337-341 | High | Confirmed |
| US-010 | Cancel and Discard New Record | School Administrator | P0 | SGM537 | 329-333 | High | Confirmed |
| US-011 | Print Entire Course Base Master Listing (Batch) | School Administrator | P2 | SGM537 / SGM540 | 453-464 | Low | Partial (SBMPGM/MSGJOBQ missing) |
| US-012 | Print Selective Course Base Listing | School Administrator | P2 | SGM537 / SGM542 | 466-468 | High | Confirmed |

---

## Deliverable 4: Detailed User Stories

---

### US-001: Authenticate School User Before Maintenance Access

```
Story ID: US-001
Title: Authenticate School User Before Maintenance Access
As a: System
I want to: Verify that the AS/400 user launching SGM537CL is a registered
           School User with the minimum access level for program SGM537
So that: Unauthorised users cannot access Course Base maintenance data

Acceptance Criteria:
- Given any AS/400 user launches SGM537CL
  When SGM537CL calls SGM580 with USRGRP='SCH', the current user profile,
       minimum level 1, and program name 'SGM537'
  Then SGM580 returns CANCOD='OK' if the user is authorised,
       or CANCOD not 'OK' if the user is not authorised
- Given CANCOD is not 'OK'
  When the CL checks the condition at line 23
  Then SGM537CL jumps to END and exits without calling SGM537
       (Course Base maintenance screen is never displayed)
- Given CANCOD='OK'
  When the condition passes
  Then SGM537CL calls SGM537 passing the school user internal number (INNBR)

Source Trace:
- Program: SGM537CL
- Lines: 1-31 (full program)
- CL Label: END (line 30 -- exit point)

Files Accessed:
- MENUCTL -- R -- System control data (read by SGM580)
- MENUPRF -- R -- User profile defaults (read by SGM580)
- SCHUSR  -- R -- School User master (read by SGM580)
- SCHUAL  -- R -- School User access level (read by SGM580)
- SCHPAL  -- R -- School Program access level for SGM537 (read by SGM580)

External Calls:
- SGM580  -- Available (BIBASSRC/SCSRC, 149 lines) -- School user auth check
- DATE10  -- Missing (not in BIBASSRC) -- Called by SGM580 for system date
- SGM537  -- Available (BIBASSRC/SCSRC, 504 lines) -- Course Base maintenance RPG

Business Rules Extracted:
- BR-001: IF CANCOD not 'OK' -> EXIT without displaying SCRN1
- BR-002: Minimum access level = 1 (hard-coded MINLVL=1 in SGM537CL line 6)

Priority: P0
Confidence: High
Status: Partial (SGM580 available; DATE10 called by SGM580 is missing)
```

---

### US-002: Enter Course Base Classification Key Numbers

```
Story ID: US-002
Title: Enter Course Base Classification Key Numbers
As a: School Administrator
I want to: Enter a Course Base, Sub-Base, Category, and Sub-Category number
           on the maintenance screen
So that: I can navigate to or create a specific node in the
         Course Base classification hierarchy

Acceptance Criteria:
- Given the program starts or returns to the initial screen
  When SCRN1 is displayed in key-entry mode (indicator *IN40=0)
  Then the four numeric input fields (BSENUM, SBSNUM, CATNUM, SCTNUM)
       are unprotected and accept user input
- Given the user presses Cmd01 (Return)
  When indicator KA is set
  Then the program exits (indicator *INLR set, program terminates)
- Given the user presses Cmd05 (Print)
  When indicator KE is set
  Then the PRINT subroutine is called (US-011/US-012)
- Given the user presses Enter with numbers entered
  When the main validation flow begins at SGM537 line 115
  Then hierarchical validation is performed (US-005)

Source Trace:
- Program: SGM537
- Lines: 18-45 (initialisation), 46-112 (START tag command key routing)
- Subroutine: Mainline (START tag)

Files Accessed:
- MENUCTL -- R -- Read once at startup for CTLCTR and CTLSCR values
- SGMBSE  -- R -- Sequential READ/READP for Roll-Up/Roll-Down navigation

External Calls:
- DATE10 -- Missing -- Called at line 26 to get 10-digit system date with century

Business Rules Extracted:
- BR-017: Roll-Up (IN88) -> READ SGMBSE next record sequentially
- BR-018: Roll-Down (IN89) -> READP SGMBSE previous record sequentially

Priority: P0
Confidence: High
Status: Confirmed (DATE10 is called but only for display -- screen behaviour confirmed)
```

---

### US-003: Search and Select Course Base Classification

```
Story ID: US-003
Title: Search and Select Course Base Classification
As a: School Administrator
I want to: Invoke a subfile search screen to browse and select an existing
           Course Base classification record
So that: I do not need to know the numeric codes -- I can search by
         description and select the record I want

Acceptance Criteria:
- Given SCRN1 is displayed in key-entry mode (*IN40=0)
  When the user presses Cmd03 (Course Base Search)
  Then SGM539 is called with the current SGBSNM as a search hint
- Given SGM539 returns a selected record
  When OUT01-OUT04 are returned (Base, Sub-Base, Category, Sub-Category numbers)
  Then SGM538 (GETDSC subroutine) is called to retrieve descriptions
       for all four levels
- Given SGM538 returns descriptions
  When the GETDSC subroutine completes
  Then NAME1-NAME4 are populated and the program loops to START
       (SCRN1 is redisplayed with the selected numbers and their descriptions)

Source Trace:
- Program: SGM537
- Lines: 59-68 (KC / Cmd03 block)
- Subroutine: GETDSC (lines 472-482)

Files Accessed:
- SGMBSE -- R -- Read by SGM539 to populate search subfile

External Calls:
- SGM539 -- Available (BIBASSRC/SCSRC, 278 lines) -- Course Base classification search subfile
- SGM538 -- Available (BIBASSRC/SCSRC, 69 lines) -- Get hierarchy descriptions from SGMBSE

Business Rules Extracted:
- (None -- this is navigation only; no validation rules triggered in this path)

Priority: P1
Confidence: High
Status: Confirmed
```

---

### US-004: Navigate Records with Roll-Up and Roll-Down

```
Story ID: US-004
Title: Navigate Records with Roll-Up and Roll-Down
As a: School Administrator
I want to: Page through Course Base records forward (Roll-Up) or backward
           (Roll-Down) sequentially from my current position
So that: I can browse the full hierarchy without knowing specific key numbers

Acceptance Criteria:
- Given SCRN1 is displayed in key-entry mode (*IN40=0, indicator *IN41=1)
  When the user presses Roll-Up (page-down key, IN88)
  Then SGMBSE is read sequentially (READ opcode); if end-of-file is reached
       (*IN55=1), the file wraps to the first record (SETLL from key 0,0,0,0)
- Given SCRN1 is displayed in key-entry mode
  When the user presses Roll-Down (page-up key, IN89)
  Then SGMBSE is read in reverse (READP opcode); if beginning-of-file (*IN55=1),
       the file wraps to the last record (SETGT from key 999,999,999,999)
- Given either roll operation completes
  When the new current record is set
  Then BSENUM-SCTNUM are updated and SGM538 (GETDSC) is called for descriptions;
       SCRN1 loops to START

Source Trace:
- Program: SGM537
- Lines: 77-112 (IN88 and IN89 blocks)
- Subroutine: Mainline (START tag)

Files Accessed:
- SGMBSE -- R -- READ (forward) or READP (backward) sequential navigation

External Calls:
- SGM538 -- Available -- Called via GETDSC subroutine after each navigation step

Business Rules Extracted:
- BR-017: Roll-Up reaches end-of-file -> wrap to first SGMBSE record
- BR-018: Roll-Down reaches beginning-of-file -> wrap to last SGMBSE record

Priority: P1
Confidence: High
Status: Confirmed
```

---

### US-005: View and Edit Course Base Record Details

```
Story ID: US-005
Title: View and Edit Course Base Record Details
As a: School Administrator
I want to: View the full details of a Course Base record (description, short name,
           status, finance major account, audit trail) and edit the editable fields
So that: I can maintain accurate course classification data for the school system

Acceptance Criteria:
- Given the user has entered valid hierarchy numbers and pressed Enter
  When hierarchical validation passes (BR-003 through BR-006)
  Then SGMBSE is chained by composite key
- Given the CHAIN succeeds (record exists)
  When SCRN1 is redisplayed in detail/edit mode (*IN40=1)
  Then the key fields are protected (DSPATR PR) and all detail fields are shown:
       Description (SGBBSD), Short Name (SGBSNM), Status (BSESTS + BASDSC),
       Finance Major Account (FINCOD + DSC), and the full audit trail
       (Creator user, name, date, time; Updater user, name, date, time)
- Given the CHAIN fails (new record, *IN99=1, *IN60=1)
  When EXCPT ADDREC writes the skeleton record
  Then SCRN1 is displayed in edit mode with blank description/short name fields
       ready for first-time entry
- Given BSENUM=0
  When validation at line 129-132 runs
  Then ERROR field is set to MSG,1 ('Course Base number is invalid!')
       and the program loops back to START

Source Trace:
- Program: SGM537
- Lines: 113-305 (validation, OVREDT tag, record retrieval and display)

Files Accessed:
- SGMBSE  -- R/W -- CHAIN (lookup) and EXCPT ADDREC (create new skeleton)
- SCHUSR  -- R   -- CHAIN by SGBCID/SGBUID to retrieve creator/updater names
- TBLFLD  -- R   -- CHAIN by TBLNAM='SGBSTS'+TBLVAL to get status description
- GLMAJR  -- R   -- CHAIN by FINCOD to get finance major account name

External Calls:
- DAT507 -- Missing -- Called at lines 291-303 to convert dates from YMD to DMY
            for display of creation and update dates

Business Rules Extracted:
- BR-003: BSENUM=0 -> ERROR MSG,1 'Course Base number is invalid!'
- BR-004: SBSNUM>0 AND BSENUM not in SGMBSE -> ERROR MSG,1
- BR-005: CATNUM>0 AND (BSENUM or SBSNUM not in SGMBSE) -> ERROR MSG,1 or MSG,2
- BR-006: SCTNUM>0 AND any parent missing -> ERROR MSG,1/2/3
- BR-014: New record -> SGBCID=INNUMB, SGBCTI=system time, SGBCDT=current date

Priority: P0
Confidence: High
Status: Partial (DAT507 missing -- date display on audit trail fields affected)
```

---

### US-006: Select Base Status Code via Popup

```
Story ID: US-006
Title: Select Base Status Code via Popup
As a: School Administrator
I want to: Enter '?' in the Base Status field to invoke a lookup popup that shows
           all valid status codes from the system table
So that: I can select a valid status code without having to memorise the codes

Acceptance Criteria:
- Given SCRN1 is in edit mode (*IN40=1) and the user enters '?' or leaves
  status blank in the BSESTS field
  When the validation at SGM537 line 359 runs
  Then SGM537 calls TBLF03 with TBLNAM='SGBSTS' and blank TBLVAL
       to display the table field selection popup
- Given the user selects a value in the TBLF03 popup
  When TBLF03 returns TBLVAL not blank and not '?'
  Then BSESTS is updated to the selected value
- Given the user cancels the TBLF03 popup (returns blank)
  When TBLVAL is blank or '?'
  Then BSESTS reverts to its previous value (XSESTS)
- Given any BSESTS value is present (new or selected)
  When SGM537 calls TBLF04 with TBLNAM='SGBSTS' and the BSESTS value
  Then TBLDSC (the status description) is returned and displayed in BASDSC

Source Trace:
- Program: SGM537
- Lines: 359-380 (status field validation and popup logic)
- Subroutine: Mainline (TAG02 flow)

Files Accessed:
- TBLFLD -- R -- Accessed via TBLF03/TBLF04 for status code lookup and validation

External Calls:
- TBLF03 -- Available (BIBASSRC/MMSRC, 241 lines) -- Table field value selection popup
- TBLF04 -- Available (BIBASSRC/MMSRC, 57 lines) -- Table field value validation

Business Rules Extracted:
- BR-011: BSESTS='?' or ' ' -> call TBLF03 for SGBSTS table popup
- BR-012: After any BSESTS entry -> call TBLF04 to retrieve TBLDSC into BASDSC

Priority: P1
Confidence: Medium
Status: Partial (TBLF03/TBLF04 available in MMSRC; exact error return path of
        TBLF04 cannot be determined without reading TBLF04 source fully)
```

---

### US-007: Assign Finance Major Account to Base Record

```
Story ID: US-007
Title: Assign Finance Major Account to Base Record
As a: School Administrator
I want to: Assign a valid Finance Major Account code to a Course Base record,
           optionally using a search popup (Cmd04) to find the correct code
So that: Course Base entries are linked to the correct General Ledger major
         account for financial reporting

Acceptance Criteria:
- Given SCRN1 is in edit mode (*IN40=1)
  When the user presses Cmd04 (Finance Major Account Search)
  Then GL0083 is called with the current FINCOD value
       and returns the selected finance major code
- Given a FINCOD value is entered (non-zero)
  When the validation at SGM537 lines 390-399 runs
  Then GLMAJR is chained by FINCOD;
       if found, GLMNAM (account name) is retrieved and displayed in DSC
- Given FINCOD is not zero AND is not found in GLMAJR
  When validation fails (*IN99=1 after CHAIN)
  Then ERROR is set to MSG,5 ('Finance Major Account not valid, please check!');
       indicator *IN24 is set (highlight finance field); program loops to TAG02
- Given the record is a base-level record (SBSNUM=0, CATNUM=0, SCTNUM=0)
  AND FINCOD=0
  When validation at lines 402-411 runs
  Then ERROR is set to MSG,6 ('Finance Major Account cannot be blank!');
       indicator *IN24 is set; program loops to TAG02

Source Trace:
- Program: SGM537
- Lines: 385-411 (Cmd04 routing and finance major validation)
- Subroutine: Mainline (TAG02 flow)

Files Accessed:
- GLMAJR -- R -- CHAIN by FINCOD to validate and retrieve account name

External Calls:
- GL0083 -- Missing (not in BIBASSRC) -- Finance Major Account search popup;
            called at lines 386-388 when user presses Cmd04 (KD indicator)

Business Rules Extracted:
- BR-007: Base-level record + FINCOD=0 -> ERROR MSG,6 (Finance Major cannot be blank)
- BR-008: FINCOD not zero AND not in GLMAJR -> ERROR MSG,5 (Finance Major not valid)

Priority: P0
Confidence: Medium
Status: Partial (GL0083 missing -- Cmd04 search popup cannot be fully documented;
        finance major validation against GLMAJR is confirmed from source)
```

---

### US-008: Save (Accept) Course Base Record

```
Story ID: US-008
Title: Save (Accept) Course Base Record
As a: School Administrator
I want to: Confirm and save changes to a Course Base record by pressing Cmd07
So that: The updated or newly created Course Base data is persisted in SGMBSE
         with an accurate audit trail

Acceptance Criteria:
- Given SCRN1 is in edit mode and all validations have passed
  When the user presses Cmd07 (Accept, indicator KG)
  Then SGBSTS (status), SGBMAJ (finance major), SGBUTI (update time),
       and SGBUID (school user number) are set from screen/parameter values
- Given the update date is set
  When DAT507 is called at line 428-434 with the current display date
       in DMY format, requesting conversion to YMD format
  Then SGBUDT is set to the YMD date value
- Given all SGMBSE update fields are set
  When UPDATR SGMBSE executes at line 437
  Then the SGMBSE record is updated in the database
- Given the update is complete
  When the program loops back
  Then SCRN1 returns to key-entry mode (*IN40=0) with the saved record's
       hierarchy description names (NAME1-NAME4) displayed

Source Trace:
- Program: SGM537
- Lines: 417-446 (KG / Cmd07 block)
- Subroutine: Mainline (TAG02 flow)

Files Accessed:
- SGMBSE -- U -- UPDATR (update record) with new SGBSTS, SGBMAJ, SGBUTI, SGBUID, SGBUDT

External Calls:
- DAT507 -- Missing -- Called at lines 428-434 to convert display date DMY -> SGBUDT YMD

Business Rules Extracted:
- BR-013: Cmd07 -> SGBUID=INNUMB (school user), SGBUTI=system time, SGBUDT=current date (YMD)

Priority: P0
Confidence: High
Status: Partial (DAT507 missing -- update date conversion affected; UPDATR confirmed)
```

---

### US-009: Delete Course Base Record

```
Story ID: US-009
Title: Delete Course Base Record
As a: School Administrator
I want to: Delete a Course Base classification record using Cmd24 (Delete)
So that: Obsolete or erroneous classification entries are permanently removed
         from the SGMBSE master file

Acceptance Criteria:
- Given SCRN1 is in edit mode (*IN40=1) displaying an existing record
  When the user presses Cmd24 (Delete, indicator KY)
  Then DELET SGMBSE executes immediately at line 339 without any confirmation
       prompt
- Given the deletion is complete
  When the program loops back
  Then SCRN1 returns to key-entry mode (*IN40=0) with no record displayed

Source Trace:
- Program: SGM537
- Lines: 337-341 (KY / Cmd24 block)
- Subroutine: Mainline (TAG02 flow)

Files Accessed:
- SGMBSE -- D -- DELET (delete current record from physical file)

External Calls:
- None

Business Rules Extracted:
- BR-016: Cmd24 -> DELET SGMBSE immediately, no confirmation required

Priority: P1
Confidence: High
Status: Confirmed
Notes: No confirmation dialog is implemented in source. Deletion is immediate
       and irreversible from within this program. This is a risk for modernisation
       -- a confirmation step should be considered.
```

---

### US-010: Cancel and Discard New Record

```
Story ID: US-010
Title: Cancel and Discard New Record
As a: School Administrator
I want to: Cancel out of the detail edit screen without saving, and have the
           system clean up any skeleton record that was auto-created
So that: Accidentally entered key numbers do not leave orphan records in SGMBSE

Acceptance Criteria:
- Given SCRN1 is in edit mode (*IN40=1) with a NEW record (*IN60=1)
  When the user presses Cmd01 (Return/Cancel, indicator KA)
  Then DELET SGMBSE executes at line 330 to remove the skeleton record
       created by EXCPT ADDREC
- Given the deletion completes
  When *IN40 is reset to '01' (key-entry mode) and hierarchy indicators (SAV4)
       are restored
  Then the program loops to START and SCRN1 is redisplayed in key-entry mode
- Given SCRN1 is in edit mode with an EXISTING record (*IN60=0)
  When the user presses Cmd01
  Then the record is NOT deleted; the program simply restores hierarchy indicators
       and loops to START (no data is changed)

Source Trace:
- Program: SGM537
- Lines: 328-333 (KA / Cmd01 block within TAG02)
- Subroutine: Mainline (TAG02 flow)

Files Accessed:
- SGMBSE -- D -- Conditional DELET only when *IN60=1 (new record was created)

External Calls:
- None

Business Rules Extracted:
- BR-015: Cmd01 on new record (*IN60=1) -> DELET SGMBSE (remove skeleton) before returning

Priority: P0
Confidence: High
Status: Confirmed
```

---

### US-011: Print Entire Course Base Master Listing (Batch)

```
Story ID: US-011
Title: Print Entire Course Base Master Listing (Batch)
As a: School Administrator
I want to: Submit a batch print job to produce a complete listing of all
           Course Base Master records
So that: Management can review the full course classification hierarchy
         without interrupting interactive processing

Acceptance Criteria:
- Given SCRN1 is in key-entry mode and user presses Cmd05 (Print)
  When the PRINT subroutine displays SCRN2 (print prompt screen)
  Then the message 'Enter To Print entire file or Cmd05 to selection Course Base'
       is shown with 'Job will be submitted to batch.' instruction
- Given the user presses Enter on SCRN2 (not KA, not KE)
  When SBMPGM is called at line 460 with PGMNAM='SGM540  '
  Then SGM540 is submitted as a batch job to print the full SGMBSE listing
- Given the batch job is submitted
  When MSGJOBQ is called at line 462 with PGMNAM
  Then the user receives a notification message confirming the batch submission

Source Trace:
- Program: SGM537
- Lines: 453-464 (PRINT subroutine, Enter path)
- Subroutine: PRINT (lines 453-470)

Files Accessed:
- SGM537FM (SCRN2) -- R -- Print prompt screen display

External Calls:
- SBMPGM  -- Missing (not in BIBASSRC) -- Batch job submission utility
- MSGJOBQ -- Missing (not in BIBASSRC) -- Job queue message notification utility
- SGM540  -- Available (BIBASSRC/SCSRC, 91 lines) -- The batch print program

Business Rules Extracted:
- BR-019: PRINT + Enter -> SBMPGM submits SGM540 to batch; MSGJOBQ sends notification

Priority: P2
Confidence: Low
Status: Partial (SBMPGM and MSGJOBQ are missing -- batch submission mechanics unverifiable)
```

---

### US-012: Print Selective Course Base Listing

```
Story ID: US-012
Title: Print Selective Course Base Listing
As a: School Administrator
I want to: Select specific Course Base entries from a subfile and print only
           those selected entries
So that: I can produce targeted reports for specific classifications without
         printing the entire master file

Acceptance Criteria:
- Given SCRN2 (print prompt) is displayed
  When the user presses Cmd05 (KE indicator)
  Then SGM542 (Course Base Multiple Selection) is called
- Given SGM542 is running
  When the user selects entries using 'X' in the selection subfile
  Then selections are written to the WRKBSE work file
- Given entries are selected and the user accepts (Cmd07 in SGM542)
  When SGM542 calls SGM546
  Then SGM546 prints the selected WRKBSE entries to SGM546RP (printer report)
- Given the print is complete
  When SGM542 returns to SGM537
  Then control returns to the PRINT subroutine and the user is returned to
       key-entry SCRN1

Source Trace:
- Program: SGM537
- Lines: 466-468 (PRINT subroutine, KE path)
- Subroutine: PRINT (lines 453-470)

Files Accessed:
- WRKBSE  -- R/W/D -- Used by SGM542 for selection storage and by SGM546 for print
- SGMBSE  -- R     -- Read by SGM542 to populate selection subfile

External Calls:
- SGM542 -- Available (BIBASSRC/SCSRC, 510 lines) -- Course Base Multiple Selection
- SGM546 -- Available (BIBASSRC/SCSRC, 101 lines) -- Selective print (called by SGM542)

Business Rules Extracted:
- BR-020: PRINT + Cmd05 -> SGM542 for multi-select; SGM546 called by SGM542 for printing

Priority: P2
Confidence: High
Status: Confirmed
```

---

## Deliverable 5: Story Map (Grouped by Functional Area)

```
## Epic: SGM537 -- Course Base Administration

### Authentication & Access Control
- US-001: Authenticate School User Before Maintenance Access

### Core Record Maintenance
- US-002: Enter Course Base Classification Key Numbers
- US-005: View and Edit Course Base Record Details
- US-008: Save (Accept) Course Base Record
- US-009: Delete Course Base Record
- US-010: Cancel and Discard New Record

### Record Navigation & Search
- US-003: Search and Select Course Base Classification
- US-004: Navigate Records with Roll-Up and Roll-Down

### Field-Level Validation & Lookup
- US-006: Select Base Status Code via Popup
- US-007: Assign Finance Major Account to Base Record

### Reporting
- US-011: Print Entire Course Base Master Listing (Batch)
- US-012: Print Selective Course Base Listing
```

---

## Deliverable 6: Dependency Heatmap

| External Program | Called By | Stories Blocked / Partial | Count |
|---|---|---|---|
| DATE10 | SGM537 (line 26), SGM539, SGM540, SGM580 | US-001 (partial), US-002 (partial) | 2 |
| DAT507 | SGM537 (lines 231-235, 291-303, 428-434), SGM539, SGM540 | US-005 (audit trail dates), US-008 (save date conversion) | 2 |
| GL0083 | SGM537 (lines 386-388, Cmd04) | US-007 (Fin Major search popup) | 1 |
| SBMPGM | SGM537 (line 460) | US-011 (batch print submission) | 1 |
| MSGJOBQ | SGM537 (line 462) | US-011 (batch notification) | 1 |

---

## Deliverable 7: Gap Analysis

| Story ID | Missing Program | Impact | Recommendation |
|---|---|---|---|
| US-001 | DATE10 | SGM580 (called by SGM537CL) uses DATE10 for screen date display. Authentication logic itself is not blocked -- only the date header on the auth screen. | Document DATE10 as a system-level date utility; interface contract is: no parms in, 10-char date out |
| US-005 | DAT507 | The audit trail fields (creation date, update date) are displayed in DD/MM/YYYY format via DAT507. Without this program, date fields would display raw YMD numeric values. | Document DAT507 as a date format converter: INDATE(8), INFORM(3 e.g. 'YMD'), OTFORM(3 e.g. 'DMY'), UPDDTD(8). Equivalent can be implemented in modern language. |
| US-007 | GL0083 | The Cmd04 (Finance Major Account Search) popup cannot be invoked. The user must know the finance major account code to type it in directly. Finance Major validation against GLMAJR is still confirmed. | Document GL0083 as an external finance module interface. PARM: FINCOD(4,0). Requires GL module source analysis. |
| US-011 | SBMPGM | The batch print job for SGM540 cannot be submitted. The interactive path (Enter on SCRN2) is completely blocked without SBMPGM. | Document SBMPGM as a batch job submission utility. PARM: PGMNAM(10). Equivalent would be a SBMJOB CL command or REST API call in a modern system. |
| US-011 | MSGJOBQ | The batch submission notification message cannot be sent. | Document MSGJOBQ as a job queue message utility. PARM: PGMNAM(10). |

---

## Notes on Modernisation Risk

1. **Immediate Delete Without Confirmation (US-009):** Cmd24 deletes the SGMBSE record
   immediately without any confirmation prompt. This is a known legacy UI pattern that
   poses a data-loss risk. Modernisation should add a confirmation dialog.

2. **Hard-Coded Minimum Access Level (BR-002):** MINLVL=1 is hard-coded in SGM537CL line 6.
   If access level requirements change, a source code change and recompile is required.

3. **Inline Error Messages (MSG Array):** All six error messages are stored as a compile-time
   array in the RPG source (lines 499-504). Changes require source code modifications.

4. **Date Utilities as External Programs (DATE10, DAT507):** System date and date conversion
   are implemented as external program calls rather than built-in functions. These are common
   legacy IBM i utility programs; modern RPGLE would use built-in date/time functions.

5. **Finance Major Account Linkage (BR-007/BR-008):** Finance Major Account is mandatory only
   for base-level (Level 1) records. Sub-base and lower levels may optionally have a finance
   code but it is not enforced. Modernisation teams should clarify this business rule with
   the Finance stakeholder.

6. **No Cascading Delete Protection:** When a base-level record is deleted (US-009), the
   source code does not check whether child records (sub-base, category, sub-category) exist
   in SGMBSE. This could leave orphan hierarchy records. This is a data integrity risk
   not addressed in the current implementation.
