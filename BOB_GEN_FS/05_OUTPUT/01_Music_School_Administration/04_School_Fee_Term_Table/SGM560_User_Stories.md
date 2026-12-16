# SGM560 - School Fee Term Table Maintenance
## Legacy Code Reverse Engineering - Business Rules, Requirements, and User Stories
### Version 3.0 | December 2026 | Library: BIBASSRC/SCSRC

---

## Context

**Module:** SGM560 - School Fee Term Table Maintenance
**Primary Program:** SGM560CL (controller), SGM560 (main), SGM561 (search), SGM562 (report)
**System:** Yamaha Music (Asia) AS/400 (JDA) - IBM i (OS/400)

**Source Files Available:**

| File | Type | Lines | Location |
|---|---|---|---|
| SGM560CL | OPM CLP | 31 | BIBASSRC/SCSRC |
| SGM560 | OPM RPG | 366 | BIBASSRC/SCSRC |
| SGM560FM | DDS DSPF | 158 | BIBASSRC/SCSRC |
| SGM561 | OPM RPG | 155 | BIBASSRC/SCSRC |
| SGM561FM | DDS DSPF | 87 | BIBASSRC/SCSRC |
| SGM562 | OPM RPG | 98 | BIBASSRC/SCSRC |
| SGM562RP | DDS PRTF | 141 | BIBASSRC/SCSRC |
| SGMFTM | DDS PF | 14 | BIBASSRC/SCSRC |
| SCHUSR | DDS PF | 12 | BIBASSRC/SCSRC |

---

## Deliverable 1: Business Rules Inventory

| Rule ID | Description | Category | Source | Priority | Testable |
|---|---|---|---|---|---|
| BR-001 | User must be authenticated with minimum access level 1 for program STC505 before accessing fee term maintenance | Authorization | SGM560CL:21-23 | Critical | Yes |
| BR-002 | Program terminates immediately if authentication fails (CANCOD NE OK) - no bypass | Authorization | SGM560CL:23 | Critical | Yes |
| BR-003 | Fee charge code entered on SCRN1 must not be zero | Validation | SGM560:95-99 | Critical | Yes |
| BR-004 | Fee charge code entered on SCRN1 must exist in SGMFTM when looking up for edit/display | Validation | SGM560:102-113 | Critical | Yes |
| BR-005 | Term description (CHRDSC) must not be blank on SCRN2 save | Validation | SGM560:219-223 | High | Yes |
| BR-006 | Starting month (CHRSTR) must be 0 or greater | Validation | SGM560:225-229 | High | Yes |
| BR-007 | Starting month (CHRSTR) must not exceed 12 | Validation | SGM560:231-235 | High | Yes |
| BR-008 | Number of months to charge (CHRMTH) must not be zero | Validation | SGM560:237-241 | High | Yes |
| BR-009 | Charge indicator (CHRIND) must not be blank on SCRN2 save | Validation | SGM560:243-248 | High | Yes |
| BR-010 | Charge indicator must be a valid value from TBLFLD table (key=SFTIND) | Data Integrity | SGM560:266-296 | High | Yes |
| BR-011 | When adding a new record (ADDFLG=A), the fee charge code must not already exist in SGMFTM | Data Integrity | SGM560:310-317 | Critical | Yes |
| BR-012 | Every record write stamps created-by user ID, date (YMD), and time | Workflow | SGM560:344-347 | High | Yes |
| BR-013 | Every record update stamps updated-by user ID, date (YMD), and time | Workflow | SGM560:331-334 | High | Yes |
| BR-014 | Dates are stored in SGMFTM in YMD (8-digit) format and displayed on screens in DMY format | Data Integrity | SGM560:144-156, 325-329 | Medium | Yes |
| BR-015 | Entering ? as the charge indicator triggers a popup search (TBLF03) to select a valid indicator | Workflow | SGM560:266-271 | Medium | Yes |
| BR-016 | Roll Up/Down keys page through SGMFTM records sequentially using READ/READP with SETLL/SETGT repositioning at file boundaries | Workflow | SGM560:71-91 | Low | Yes |
| BR-017 | The batch report (SGM562) has a maximum of 30 detail lines per page before a new header is printed | Workflow | SGM562:54 | Low | Yes |
| BR-018 | User ID is determined from the OS user profile (RTVUSRPRF) - not entered manually | Authorization | SGM560CL:20 | High | Yes |
| BR-019 | Program STC505 is the access control reference name used for authentication | Authorization | SGM560CL:13 | Medium | No |
| BR-020 | Date conversion (YMD to DMY and DMY to YMD) is performed via external program DAT507 | Data Integrity | SGM560:144-156, 325-329 | Medium | Partial |

---

## Deliverable 2: Requirements Document

| Req ID | Title | Description | Source | Priority | Stakeholders |
|---|---|---|---|---|---|
| REQ-001 | User Authentication | The system must authenticate the user via SGM580 with minimum level 1 for STC505 before allowing access to fee term maintenance | SGM560CL:21-23 | P0-Must Have | School Admin, IT Security |
| REQ-002 | Fee Term Code Lookup | The system must allow users to look up an existing fee term by entering a 2-digit code on SCRN1 | SGM560:95-116 | P0-Must Have | School Admin |
| REQ-003 | Fee Term Code Search | The system must provide a subfile search popup (SGM561) accessible via CF03 to browse and select fee term codes | SGM560:51-60 | P0-Must Have | School Admin |
| REQ-004 | Add New Fee Term Record | The system must allow users to add a new fee term record via CF09 (ADD mode), enforcing uniqueness of the charge code | SGM560:64-69, 310-317 | P0-Must Have | School Admin |
| REQ-005 | Update Existing Fee Term | The system must allow users to update description, starting month, months to charge, and charge indicator for an existing fee term | SGM560:319-335 | P0-Must Have | School Admin |
| REQ-006 | Delete Fee Term Record | The system must allow users to delete a fee term record via CF24 on SCRN2 | SGM560:190-196 | P1-Should Have | School Admin |
| REQ-007 | Charge Indicator Validation | The system must validate the charge indicator against the TBLFLD SFTIND table, with optional popup via ? entry | SGM560:207-296 | P0-Must Have | School Admin |
| REQ-008 | Full Field Validation | The system must validate all 5 mandatory SCRN2 fields (CHRDSC, CHRSTR range 0-12, CHRMTH NE 0, CHRIND not blank, CHRIND valid) before saving | SGM560:219-296 | P0-Must Have | School Admin |
| REQ-009 | Audit Trail Maintenance | The system must record created-by and updated-by (user ID, date, time) on every SGMFTM record write and update | SGM560:325-347 | P0-Must Have | Compliance, School Admin |
| REQ-010 | Audit Trail Display | The system must display creator and updater name (resolved from SCHUSR), date, and time on SCRN2 | SGM560:158-170 | P1-Should Have | School Admin |
| REQ-011 | Batch Report Printing | The system must allow users to print a full listing of all fee term table records via CF05, submitted as a batch job | SGM560:45-49, SGM562 | P1-Should Have | School Admin, Management |
| REQ-012 | Sequential Record Paging | The system must allow users to page forward and backward through SGMFTM records using Roll Up/Down keys on SCRN1 | SGM560:71-91 | P1-Should Have | School Admin |

---

## Deliverable 3: Story Inventory (Markdown Table)

| ID | Title | Role | Priority | Source Program | Lines | Confidence | Status |
|---|---|---|---|---|---|---|---|
| US-001 | Authenticate and Launch | System | P0 | SGM560CL | 20-30 | High | Partial (SGM580 Missing) |
| US-002 | Initialise Fee Term Maintenance Screen | System | P0 | SGM560 | 22-35 | High | Partial (DATE10 Missing) |
| US-003 | Display and Navigate SCRN1 | School Admin User | P0 | SGM560 | 36-50 | High | Confirmed |
| US-004 | Search Fee Term Code via Subfile | School Admin User | P0 | SGM560 / SGM561 | 51-60 | High | Partial (DATE10, DAT507 Missing) |
| US-005 | Enter Fee Term Code Directly | School Admin User | P0 | SGM560 | 93-116 | High | Confirmed |
| US-006 | Add New Fee Term Record | School Admin User | P0 | SGM560 | 64-69, 310-317 | High | Confirmed |
| US-007 | Page Through Fee Term Records | School Admin User | P1 | SGM560 | 71-91 | High | Confirmed |
| US-008 | Display Fee Term Detail on SCRN2 | System | P0 | SGM560 | 117-172 | High | Partial (DAT507 Missing) |
| US-009 | Edit Fee Term Description | School Admin User | P0 | SGM560 | 219-223, 319-335 | High | Confirmed |
| US-010 | Validate and Select Charge Indicator | School Admin User | P0 | SGM560 | 207-296 | Medium | Partial (TBLF03/TBLF04 source MMSRC) |
| US-011 | Save Fee Term Record (Add or Update) | System | P0 | SGM560 | 300-351 | High | Partial (DAT507 Missing) |
| US-012 | Delete Fee Term Record | School Admin User | P1 | SGM560 | 190-196 | High | Confirmed |
| US-013 | Print Fee Term Table Report | School Admin User | P2 | SGM560 / SGM562 | 45-49, full | High | Partial (SBMPGM, DATE10, DAT507 Missing) |

---

## Deliverable 4: Detailed User Stories

---

### US-001: Authenticate and Launch

```
Story ID: US-001
Title: Authenticate and Launch Fee Term Maintenance
As a: System (automated startup)
I want to: Retrieve the current OS user profile and verify they are authorised for fee term maintenance
So that: Only users with minimum access level 1 for program STC505 can access the maintenance function

Acceptance Criteria:
- Given any user invokes SGM560CL
- When RTVUSRPRF retrieves the OS user profile as ASUSR
- Then SGM580 is called with SCH, ASUSR, MINLVL=1, PRGNM=STC505
- Given SGM580 returns CANCOD=OK
- Then SGM560 is called with the user number INNBR
- Given SGM580 returns CANCOD != OK
- Then GOTO END - program terminates without displaying any screen

Source Trace:
- Program: SGM560CL
- Lines: 20-30
- CL Labels: END

Files Accessed:
- None directly (SCHUSR and SCHPAL accessed internally by SGM580)

External Calls:
- SGM580 -- Missing -- School user authentication and access level check
- SGM560 -- Available -- Main fee term maintenance program

Business Rules Extracted:
- BR-001: User must have minimum access level 1 for STC505
- BR-002: Immediate termination if CANCOD NE OK
- BR-018: User ID from OS profile via RTVUSRPRF

Priority: P0
Confidence: High
Status: Partial (SGM580 source not available - authentication algorithm cannot be fully traced)
```

---

### US-002: Initialise Fee Term Maintenance Screen

```
Story ID: US-002
Title: Initialise Fee Term Maintenance Screen
As a: System
I want to: Set up the display environment before showing SCRN1 to the user
So that: The screen displays the correct company name, current date, and time

Acceptance Criteria:
- Given SGM560 is called with INNBR
- When program starts
- Then CHRCDE is set to 0, indicator 33 is set ON (protect mode)
- Then MENUCTL is chained by key=1 to get CTLCTR and CTLSCR for screen header
- Then DATE10 is called to get SCDATE (century-inclusive date)
- Then system TIME opcode populates TTIME
- Then SCRN1 is displayed

Source Trace:
- Program: SGM560
- Lines: 22-37
- Tags: START

Files Accessed:
- MENUCTL -- R -- Read record key=1 for screen header

External Calls:
- DATE10 -- Missing -- System date with century

Business Rules Extracted:
- BR-018: User ID from OS profile

Priority: P0
Confidence: High
Status: Partial (DATE10 source not available)
```

---

### US-003: Display and Navigate SCRN1

```
Story ID: US-003
Title: Display SCRN1 and Process Navigation Commands
As a: School Administration User
I want to: See the fee code entry screen and use command keys to navigate to different functions
So that: I can look up, add, search, print, or exit fee term records

Acceptance Criteria:
- Given SCRN1 is displayed
- When CF01 is pressed
- Then program sets LR and ends
- When CF05 is pressed
- Then SBMPGM is called to submit SGM562 as a batch print job
- When CF03 is pressed
- Then SGM561 search subfile is called
- When CF09 is pressed
- Then ADD mode is activated (ADDFLG=A, CHRCDE cleared to 0)
- When Roll keys are pressed
- Then SGMFTM is paged forward (READ) or backward (READP)

Source Trace:
- Program: SGM560
- Lines: 36-50
- Tags: START

Files Accessed:
- SGM560FM SCRN1 -- R/W -- Display and read SCRN1

External Calls:
- SBMPGM -- Missing -- Batch job submission utility (CF05)

Business Rules Extracted:
- BR-016: Roll keys page SGMFTM sequentially

Priority: P0
Confidence: High
Status: Confirmed (SBMPGM Missing - print function partially blocked)
```

---

### US-004: Search Fee Term Code via Subfile (CF03)

```
Story ID: US-004
Title: Search Fee Term Code Using Subfile Popup
As a: School Administration User
I want to: Open a search popup showing all fee term codes and select one
So that: I can find a code without knowing its number

Acceptance Criteria:
- Given user presses CF03 on SCRN1
- When SGM561 is called with the current CHRCDE as the starting point
- Then SGM561 displays a pageable subfile of SGMFTM records
- Given user selects a record with X in SGM561
- When SGM561 returns CHRCDE with the selected code (NE 0)
- Then SGM560 branches to TAG01 to load that record into SCRN2

Source Trace:
- Program: SGM560, SGM561
- Lines: 51-60 (SGM560), full (SGM561)
- Tags: KC indicator, NEWOPT/LDSFLE subroutines in SGM561

Files Accessed:
- SGMFTM -- R -- Sequential read in SGM561 LDSFLE

External Calls:
- DATE10 -- Missing -- Called in SGM561 for screen date
- DAT507 -- Missing -- Called in SGM561 to convert update dates

Business Rules Extracted:
- BR-003: If CHRCDE remains 0 after search, return to SCRN1 without navigating

Priority: P0
Confidence: High
Status: Partial (DATE10, DAT507 Missing; SGM561 available but depends on missing utilities)
```

---

### US-005: Enter Fee Term Code Directly (CF07 on SCRN1)

```
Story ID: US-005
Title: Look Up Fee Term by Direct Code Entry
As a: School Administration User
I want to: Type a fee charge code directly into SCRN1 and press CF07 to navigate to its detail
So that: I can quickly access a known fee term record

Acceptance Criteria:
- Given CHRCDE is 0 when CF07 is pressed
- Then ERR,1 is displayed: Fee Charge Code cannot be zero
- Given CHRCDE is non-zero and not found in SGMFTM
- Then ERR,3 is displayed: Fee Charge Code not exist, please check
- Given CHRCDE is non-zero and found in SGMFTM
- Then SCRN2 is loaded with the full record detail

Source Trace:
- Program: SGM560
- Lines: 93-116
- Tags: CF07 (not KG indicator)

Files Accessed:
- SGMFTM -- R -- CHAIN by SFTCHC key

Business Rules Extracted:
- BR-003: CHRCDE must not be 0
- BR-004: Code must exist in SGMFTM

Priority: P0
Confidence: High
Status: Confirmed
```

---

### US-006: Add New Fee Term Record

```
Story ID: US-006
Title: Add a New Fee Term Record
As a: School Administration User
I want to: Create a new fee term code with its full detail
So that: The system has a new charge code available for school fee processing

Acceptance Criteria:
- Given user presses CF09 on SCRN1
- When ADD mode is activated
- Then ADDFLG is set to A, CHRCDE is cleared to 0, SCRN2 is displayed with empty editable fields
- Given user enters all required fields and presses CF07 on SCRN2
- When validation passes
- Then if CHAIN SGMFTM finds an existing record (N10 off) -> ERR,7: Fee Charge Code is already exist, ADD not allow
- Then if no duplicate found -> WRITE new SGMFTM record with all fields and created-by stamps
- Then SCRN1 is redisplayed and ADDFLG is cleared

Source Trace:
- Program: SGM560
- Lines: 64-69, 300-351
- Tags: KI indicator, ADDFLG=A check

Files Accessed:
- SGMFTM -- R (CHAIN dup check), W (WRITE new record)

External Calls:
- DAT507 -- Missing -- Convert SCDATE from DMY to YMD for file storage

Business Rules Extracted:
- BR-011: Code must not already exist when adding
- BR-012: Created-by stamps set on WRITE

Priority: P0
Confidence: High
Status: Partial (DAT507 Missing)
```

---

### US-007: Page Through Fee Term Records (Roll Keys)

```
Story ID: US-007
Title: Page Through Fee Term Records Using Roll Keys
As a: School Administration User
I want to: Page forward or backward through SGMFTM records on SCRN1
So that: I can browse available fee codes without entering a specific code

Acceptance Criteria:
- Given Roll Down (IN88) is pressed on SCRN1
- When READ SGMFTM is performed
- Then if record found -> CHRCDE and CHRDSC are updated from SFTCHC/SFTDSC
- Then if end of file (IN55 on) -> SETLL *ZERO then READ from start
- Given Roll Up (IN89) is pressed
- When READP SGMFTM is performed
- Then if record found -> CHRCDE and CHRDSC are updated
- Then if beginning of file -> MOVEL *HIVAL to CHRCDE, SETGT, READP backward from end

Source Trace:
- Program: SGM560
- Lines: 71-91
- Tags: IN88 (ROLLUP), IN89 (ROLLDOWN)

Files Accessed:
- SGMFTM -- R -- Sequential READ/READP with SETLL/SETGT positioning

Business Rules Extracted:
- BR-016: Roll keys page sequentially with wrap-around at file boundaries

Priority: P1
Confidence: High
Status: Confirmed
```

---

### US-008: Display Fee Term Detail on SCRN2

```
Story ID: US-008
Title: Display Full Fee Term Detail on SCRN2 (TAG01 Load)
As a: System
I want to: Load all fee term fields from SGMFTM and resolve creator/updater names before showing SCRN2
So that: The user sees complete detail including human-readable names and DMY-formatted dates

Acceptance Criteria:
- Given TAG01 is reached (via CF07 SCRN1 or CF03 search result or CF09 ADD mode)
- When ADDFLG is not A (edit mode) and CHAIN SGMFTM returns found
- Then all SGMFTM fields are loaded into screen variables
- Then DAT507 converts SFTCDT (YMD) to DMY for CREDTE
- Then DAT507 converts SFTUDT (YMD) to DMY for UPDDTE
- Then SCHUSR is chained by SFTCID to get creator name (CRENAM)
- Then SCHUSR is chained by SFTUID to get updater name (UPDNAM)
- Then TBLFLD is chained by TBLNAM=SFTIND, TBLVAL=SFTIND value to get indicator description (INDDSC)
- Then SCRN2 is displayed

Source Trace:
- Program: SGM560
- Lines: 117-176
- Tags: TAG01, TAG02

Files Accessed:
- SGMFTM -- R -- CHAIN by SFTCHC
- SCHUSR -- R -- CHAIN by user ID for name lookup
- TBLFLD -- R -- CHAIN by KEYFDS (SFTIND table key)

External Calls:
- DAT507 -- Missing -- Date format conversion YMD -> DMY

Business Rules Extracted:
- BR-014: Dates converted YMD (storage) to DMY (display)

Priority: P0
Confidence: High
Status: Partial (DAT507 Missing)
```

---

### US-009: Edit Fee Term Description, Starting Month, and Months

```
Story ID: US-009
Title: Edit Fee Term Core Fields
As a: School Administration User
I want to: Edit the description, starting month, and number of months for a fee term
So that: Fee charging parameters are correctly configured

Acceptance Criteria:
- Given SCRN2 is displayed with existing or empty fields
- When CF07 is pressed
- Then if CHRDSC is blank -> ERR,2: Description cannot be blank
- Then if CHRSTR < 0 -> ERR,4: Starting Month cannot be less than zero
- Then if CHRSTR > 12 -> ERR,5: Starting Month cannot be greater than 12
- Then if CHRMTH = 0 -> ERR,6: Number Of Months charge must specify
- Then if all valid -> proceed to charge indicator validation

Source Trace:
- Program: SGM560
- Lines: 219-241
- Tags: Inline validation before CHRIND check

Files Accessed:
- SGM560FM SCRN2 -- R/W -- CHRDSC (40A B), CHRSTR (2Y0 B), CHRMTH (2S0 B)

Business Rules Extracted:
- BR-005: Description not blank
- BR-006: Starting month >= 0
- BR-007: Starting month <= 12
- BR-008: Months to charge != 0

Priority: P0
Confidence: High
Status: Confirmed
```

---

### US-010: Validate and Select Charge Indicator

```
Story ID: US-010
Title: Validate Charge Indicator Against TBLFLD Table
As a: School Administration User
I want to: Enter a charge indicator that is validated against the SFTIND table values, with a popup available via ?
So that: Only valid charge indicator values are saved to fee term records

Acceptance Criteria:
- Given CHRIND = ? on SCRN2 CF07
- When TBLF03 is called
- Then popup displays valid SFTIND indicator codes for selection
- Then selected value is returned in TBLVAL and moved to CHRIND
- Given CHRIND is not blank and not ?
- When TBLF04 is called with TBLNAM=SFTIND, TBLVAL=CHRIND
- Then if TBLYN NE Y -> ERR,8: Charge Indicator not exist, please check
- Then if TBLYN = Y -> INDDSC is loaded from TBLDSC for display
- Given CHRIND = blank
- Then ERR,9: Charge Indicator must not be blank

Source Trace:
- Program: SGM560
- Lines: 207-296
- Tags: Inline in SCRN2 CF07 validation

Files Accessed:
- TBLFLD -- R -- CHAIN by KEYFDS (TBLNAM=SFTIND, TBLVAL=CHRIND)

External Calls:
- TBLF03 -- Available (MMSRC) -- Table field popup (charge indicator selection)
- TBLF04 -- Available (MMSRC) -- Table field validation

Business Rules Extracted:
- BR-009: Indicator must be valid TBLFLD SFTIND value
- BR-010: TBLFLD.TBLYN must = Y for valid indicator
- BR-015: ? triggers popup via TBLF03

Priority: P0
Confidence: Medium
Status: Partial (TBLF03/TBLF04 available in MMSRC but not fully analysed in this document)
```

---

### US-011: Save Fee Term Record (Add or Update)

```
Story ID: US-011
Title: Save Fee Term Record with Audit Stamps
As a: System
I want to: Write or update the SGMFTM record after all validations pass
So that: Fee term changes are persisted with a full audit trail

Acceptance Criteria:
- Given all SCRN2 validations pass
- When ADDFLG = A (add mode)
- Then if CHAIN SGMFTM finds existing record -> ERR,7: Code already exists
- Then if no duplicate: Set SFTCHC=CHRCDE, SFTDSC=CHRDSC, SFTSTN=CHRSTR, SFTMNU=CHRMTH, SFTIND=CHRIND
- Then DAT507 converts SCDATE (DMY) to YMD as OTDATE
- Then SFTCTI=TTIME, SFTCDT=OTDATE, SFTCID=INNUMB, SFTUTI=TTIME, SFTUDT=OTDATE, SFTUID=INNUMB
- Then WRITE new SGMFTM record
- When ADDFLG NE A (update mode)
- Then Set SFTCHC, SFTDSC, SFTSTN, SFTMNU, SFTIND from screen fields
- Then SFTUTI=TTIME, SFTUDT=OTDATE, SFTUID=INNUMB
- Then UPDATR existing SGMFTM record

Source Trace:
- Program: SGM560
- Lines: 300-351
- Tags: ADDFLG check, WRITE/UPDATR

Files Accessed:
- SGMFTM -- R (CHAIN dup check), W (WRITE), U (UPDATR)

External Calls:
- DAT507 -- Missing -- Convert SCDATE DMY -> YMD for OTDATE storage

Business Rules Extracted:
- BR-011: No duplicate codes on add
- BR-012: Created stamps on write
- BR-013: Updated stamps on update
- BR-014: Date stored in YMD format

Priority: P0
Confidence: High
Status: Partial (DAT507 Missing)
```

---

### US-012: Delete Fee Term Record (CF24)

```
Story ID: US-012
Title: Delete a Fee Term Record
As a: School Administration User
I want to: Delete the currently displayed fee term record from SGMFTM
So that: Obsolete fee term codes are removed from the system

Acceptance Criteria:
- Given SCRN2 is displayed with a record loaded
- When CF24 is pressed
- Then CHAIN SGMFTM by CHRCDE (indicator 99)
- Then if record found (N99) -> DELET SGMFTM record
- Then CHRCDE is set to zero, CHRDSC is cleared
- Then GOTO START to return to SCRN1

Source Trace:
- Program: SGM560
- Lines: 190-196
- Tags: KY indicator on SCRN2

Files Accessed:
- SGMFTM -- R (CHAIN), D (DELET)

Business Rules Extracted:
- None additional - delete with no soft-delete or archive mechanism

Priority: P1
Confidence: High
Status: Confirmed
```

---

### US-013: Print Fee Term Table Report (CF05)

```
Story ID: US-013
Title: Print Full Fee Term Table Listing as Batch Report
As a: School Administration User
I want to: Submit a batch print job that produces a listing of all fee term records
So that: Management has a printed copy of all configured fee terms

Acceptance Criteria:
- Given CF05 is pressed on SCRN1
- When CALL SBMPGM is made with PGMNAM=SGM562
- Then SGM562 runs as a batch job
- Then SGM562 reads all SGMFTM records sequentially
- Then for each record: DAT507 converts SFTCDT and SFTUDT from YMD to DMY
- Then DETAIL record is written to SGM562RP printer file
- Then after every 30 detail lines a new HEADER is printed
- Then FOOTER with END OF REPORT is printed at end

Source Trace:
- Program: SGM560 (lines 45-49), SGM562 (all)
- Subroutines: INIT, OVRFLW, PRTDTA in SGM562

Files Accessed:
- SGMFTM -- R -- Sequential READ all records
- SGM562RP -- W -- HEADER, DETAIL, FOOTER records printed
- MENUCTL -- R -- Read key=1 for company name in report header

External Calls:
- SBMPGM -- Missing -- Batch job submission (invokes SGM562)
- DATE10 -- Missing -- Called in SGM562 INIT for report header date
- DAT507 -- Missing -- Called in SGM562 PRTDTA for date conversion

Business Rules Extracted:
- BR-017: Max 30 lines per page before new header

Priority: P2
Confidence: High
Status: Partial (SBMPGM, DATE10, DAT507 Missing)
```

---

## Deliverable 5: Story Map (Grouped by Functional Area)

### Epic 1: Authentication and Access Control (SGM560CL)

- US-001: Authenticate and Launch

### Epic 2: Fee Term Code Lookup and Navigation (SGM560 SCRN1)

- US-002: Initialise Fee Term Maintenance Screen
- US-003: Display and Navigate SCRN1
- US-004: Search Fee Term Code via Subfile
- US-005: Enter Fee Term Code Directly
- US-007: Page Through Fee Term Records

### Epic 3: Fee Term Record Maintenance (SGM560 SCRN2)

- US-006: Add New Fee Term Record
- US-008: Display Fee Term Detail on SCRN2
- US-009: Edit Fee Term Description, Starting Month, and Months
- US-010: Validate and Select Charge Indicator
- US-011: Save Fee Term Record (Add or Update)
- US-012: Delete Fee Term Record

### Epic 4: Reporting (SGM562)

- US-013: Print Fee Term Table Report

---

## Deliverable 6: Dependency Heatmap

| External Program | Called By | Stories Blocked | Count |
|---|---|---|---|
| SGM580 | SGM560CL | US-001 | 1 |
| DATE10 | SGM560, SGM561, SGM562 | US-002, US-004, US-013 | 3 |
| DAT507 | SGM560, SGM561, SGM562 | US-004, US-008, US-011, US-013 | 4 |
| SBMPGM | SGM560 | US-013 | 1 |

---

## Deliverable 7: Gap Analysis

| Story ID | Missing Program | Impact | Recommendation |
|---|---|---|---|
| US-001 | SGM580 | Cannot verify full authentication algorithm - access level check logic unknown | Document as external interface; obtain SGM580 source for complete analysis |
| US-002 | DATE10 | Screen date display format with century cannot be verified | Document as utility dependency; obtain DATE10 source |
| US-004 | DAT507 | Date format conversion in search subfile cannot be traced | Document as external interface; obtain DAT507 source |
| US-008 | DAT507 | Created/updated date display format (YMD->DMY) is assumed but not traced through DAT507 | Confirm date conversion behavior when DAT507 is available |
| US-011 | DAT507 | Date storage format (DMY->YMD) for file write cannot be verified | High risk - incorrect date conversion would corrupt SGMFTM dates |
| US-013 | SBMPGM, DATE10, DAT507 | Batch report submission, date display, and date conversion all blocked | Obtain all 3 program sources; test batch job submission separately |

---

## Notes on Modernisation Risk

1. **High risk - TAG/GOTO flow**: SGM560 uses 11 GOTO statements and 4 TAGs (START, END, TAG01, TAG02) for flow control. This is tightly coupled logic that must be preserved exactly during modernisation.
2. **Medium risk - date format dependency**: All date handling depends on external programs DATE10 and DAT507 (both missing). Incorrect conversion would corrupt SGMFTM creation/update date fields.
3. **Medium risk - authentication**: SGM580 is fully external and missing. Any modernisation must replicate its access level logic from scratch.
4. **Medium risk - indicator logic**: 10+ indicators used for field protection (IN33), error highlighting (IN21-IN25), EOF detection (IN55), pagination (IN88/IN89), and general purpose (IN99). Full indicator trace required before refactoring.
5. **Low risk - table field validation**: TBLF03/TBLF04 are available in BIBASSRC/MMSRC. Their interfaces are known from the PLIST definitions in SGM560.
6. **Low risk - report**: SGM562 is a simple sequential read with no complex business logic. Modernisation to SQL-based report is straightforward once date conversion is resolved.
