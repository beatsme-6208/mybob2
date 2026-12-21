# SWS549 -- Print Web New Schedule Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- Web New Schedule Data Model | diagrams/fig4_erd.jpg | to be rendered separately | sections 12.4 and 9A |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded full Business Rules Wiki)
9. User Stories (embedded full User Stories)
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

The "Print Web New Schedule Listing" module (S No 712) prints a pre-upload checking listing of the NEW web class schedules held for one school and one web upload year/month. The menu calls the CLP controller SWS549CL, which retrieves the signed-on user profile and runs the shared school-user authority check (SGM580, group 'SCH', minimum level 1, program name 'SWS549' -- the program's own name, no family quirk). Only when the authority utility returns cancel code 'OK' does the controller call the print program SWS549 with the 5-digit school-user number returned by the authority utility; any other cancel code ends the module silently.

The print program shows a selection screen ("Print Web New Classes Listing") where the user enters the Web Upload Year/Mth, the Franchise ID, the School/Store number and an optional Record Status filter (blank = all, A = active, C = upload completed), optionally using Cmd02 (authorised YMS store search via SGM526) or Cmd03 (franchise store search via SFC667). Cmd05 (Confirm Print) runs a validation chain (month present, franchise present and existing, school present and existing under the franchise, status valid), then reads the web class schedule file (SGMWSD) from the top of the entered month, keeps the records of the selected franchise and school, enriches each record from the course unit, course and fee term masters, computes the fee columns (course fee, GST amount, monthly amount, total amount = monthly amount times months charged) and writes a spooled report with page header, school break headings, detail rows and a footer.

The module is strictly read-only (no business file is written, updated or deleted) and submits no batch job: the CLP contains no SBMJOB and every call is synchronous inside the user's job. Notable source findings: the program contains an orphan Cmd04 handler calling the un-staged SWS551 while the screen defines no Cmd04 key; the Cmd03 search falls through into validation/printing without redisplaying; the months multiplier can retain the previous record's value when master lookups fail; messages 02 and 04 are dead; there is no per-school authority check for the selected school. The print file definition (SWS549RPO) is not staged, so the exact printout layout cannot be determined from source code.

### 1.1 Source Files Analyzed

| File | Size | Lines | Role |
|---|---|---|---|
| 01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549CL.CLP | 1713 B | 32 | CLP controller: authority gate and call chain |
| 01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549.RPG | 16784 B | 381 | Print program (OPM fixed format). Column-7 ground truth: 91 comment lines, 0 commented-out lines; 58 sequence-area lines carry a corrupted high byte (all on comment lines, no business meaning) |
| 01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549FM.DSPF | 4706 B | 82 | Selection screen (record SCRN1), keys CF01/CF02/CF03/CF05 |
| 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf | 1799 B | 30 | Web class schedule file definition ("WMT Class Schedule") |
| 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf | 6752 B | -- | Store master definition ("MMS Store Table") |
| 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf | 1237 B | 19 | Course unit master definition |
| 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf | 1686 B | 24 | Course master definition |
| 01_SOURCE_FILE\_SUBPROGRAMS\SGMFTM.pf | 958 B | 14 | School fee term table definition |
| 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf | 664 B | -- | Screen header control file definition |
| 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg | 6915 B | 149 | Authority utility (interface consulted for the CLP contract) |

Not staged: SWS551 (Cmd04 target), SFCMST and SFCSTR file definitions, SWS549RPO printer file. SGM526's local copy in _SUBPROGRAMS is a 3-line stub; the program is Available per the master inventory.

### 1.2 Scope

In scope: the S712 menu entry (SWS549CL -> SGM580 -> SWS549), the selection screen behaviour, the validation chain, the print run and its data sources. Out of scope: internals of SGM526, SFC667 and SWS551; the S710 module (SWS580), which is documented separately but calls this print program directly from its Cmd05; the physical print layout (printer file not staged).

## 2. Program Overview

### 2.1 SWS549CL.CLP -- controller

A 32-line controller. It declares the interface variables (flag, user-number IN nbr, minimum level 1, name, command, store number, special level, signed-on user profile ASUSR, program name PRGNM with value 'SWS549', user level, cancel code CANCOD, current month), then: (1) RTVUSRPRF retrieves the signed-on user profile into ASUSR; (2) CALL SGM580 with parameters 'SCH', ASUSR, minimum level 1, IN nbr (output), user level (output), PRGNM, CANCOD (in/out), store number (in/out), special level (in/out); (3) IF CANCOD is not 'OK' then GOTO END -- the module ends silently, the print program is never called and no message is written; (4) CALL PGM(SWS549) PARM(IN nbr) -- the print program receives the 5-digit school-user number returned by SGM580; (5) END: ENDPGM. There is no SBMJOB, no error message, no cleanup and no date override anywhere in the CLP.

### 2.2 SWS549.RPG -- print program

381 lines of OPM fixed-format RPG. Header block (commented out): program SWS549, created 29/05/2009 by TEECH, requirement "Web New classes Schedule Listing (Combine) / Pre-Upload Checking Listing"; one logged change: 061223 TAYLH "Recompile due to SGMWSD add class#". Files declared: display file SWS549FM (workstation), MENUCTL (disk, update-capable), keyed disk files SGMWSD, SGMCCT, SGMCCU, TBLSTR, SGMFTM, SFCSTR, SFCMST, and printer file SWS549RPO; a 60-character error-message table ERR (16 entries) is declared by a table specification and populated by literal lines at the end of the source. Entry parameter: IN nbr (5-digit user number). Main flow: initialise, then a screen loop (EXFMT) driven by command keys; the print subroutine PRTDTA performs the month-bounded read-equal scan of SGMWSD with status and franchise/school filters, master enrichment, fee computation and report writes; subroutines INIT (start-up), OVRFLW (page overflow), GETSCH/GETFRC (school-name resolution). The program contains no D-spec section: working fields are referenced by name in calculations only (family-wide source style, also present in SGM580 and SWS580).

### 2.3 SWS549FM.DSPF -- selection screen

Display file for the selection screen (green-screen title: "Print Web New Classes Listing"; constant program name "SWS549" in the corner). Record SCRN1: input fields Web Upload Yr/Mth (6-digit numeric, blank-allowed, hint "( YYYYMM )"), Franchise ID (3-digit numeric), School/Store (3-digit numeric), Records Status (1 alphabetic, blank-allowed, legend "A=Active Records, C=Upload Completed, blank=All Records"); output fields franchise name (40) and school/store name (35), a 60-character red error line, system date (with edit word "  /  /    ") and time, screen header control fields referenced from MENUCTL; error-highlighting controls on the month, franchise, school and status fields; command legends Cmd 01 = Return, Cmd 02 = Srch YMS Store, Cmd 03 = Srch Franchise Store, Cmd 05 = Confirm Print; function keys CF01, CF02, CF05, CF03 defined (no CF04). File attributes: 24x80, change-indicator default, message line at row 24, roll up/down, print-capable. Maintenance stamps: 2009-07-22 TEECH (current build); earlier 1991/1997 stamps from the reused panel.

## 3. Functional Specification

### 3.1 Controller -- authority gate (SWS549CL)

The signed-on user profile is checked against the school-user authority for group 'SCH' with minimum access level 1 and program name 'SWS549'. SGM580 returns the school-user ID (the 5-digit user number), the user access level, the cancel code and the store/special-level parameters. When the cancel code is not 'OK' the module ends immediately and silently. When it is 'OK', the print program is called with the school-user number.

### 3.2 Initialisation (subroutine INIT)

On entry the program: (i) opens, chains (single control record; the not-found indicator is never tested) and closes MENUCTL -- the standard screen header control; (ii) calls DATE10 to fetch the system date with century; (iii) calls DAT507 to convert that date from DMY to YMD into an internal working value; (iv) zeroes the print line counter and the print sequence counter. A start-up statement also resets indicator 35 once; no active line ever sets indicator 35 (dead).

### 3.3 Selection screen loop

Each round: the screen is written with the current field values, error indicators 21-26 are reset and the error line is cleared. Command handling (family command-key idiom, corroborated by the screen legends and the CF01/CF02/CF03/CF05 keys): Cmd01 (Return) ends the module; Cmd02 runs the YMS store search and redisplays; Cmd03 runs the franchise store search and then falls through into the validation chain without redisplaying; a Cmd04 handler exists (see 3.6) but the screen defines no Cmd04 key; when Cmd05 was not pressed the screen is simply redisplayed. When Cmd05 was pressed the validation chain runs (3.7), then the print run (3.8), then the footer, then the module ends.

### 3.4 Cmd02 -- Search YMS Store

The school filter is cleared; the authorised-school search utility SGM526 is called with the user number and the current school field, returning the user's name and a school number. When the returned school number is not zero it becomes the School/Store filter. The school name is resolved from the store master (chain by school number; name stays blank when the store is missing). The screen is redisplayed.

### 3.5 Cmd03 -- Search Franchise Store

The franchise/school enquiry SFC667 is called with the current franchise ID and store number fields. When the returned store number is not zero it becomes the School/Store filter. The franchise name is resolved from the franchise master (chain by franchise ID) and the school name from the franchise store master (chain by franchise ID + school number); unresolved names stay blank. The command block ends WITHOUT a GOTO back to the screen -- control falls through into the validation/print chain with whatever values are on screen (source anomaly; see 23.2).

### 3.6 Cmd04 handler -- orphaned

The program contains a handler commented "Cmd 04 = Enquiry Schedule" that calls SWS551 with the user number and the Web Upload Year/Mth value. The display file defines no CF04 key and the screen shows no Cmd04 legend; SWS551 itself is not staged. Whether this handler is reachable from the keyboard, and what SWS551 does, cannot be determined from source code.

### 3.7 Validation chain

Applied when the flow reaches the validation block (Cmd05, or the Cmd03 fall-through):

1. Web Upload Year/Mth zero -> message 01 "Web Upload Yr/Mth must not be blank !", month field highlighted, redisplay.
2. Franchise ID zero -> message 15 "Franchise ID must not be blanks !", franchise field highlighted, redisplay.
3. Franchise master does not contain the franchise ID -> message 16 "Franchise ID not exist, please check !", redisplay. (This check runs for every non-zero franchise ID, including the Yamaha value 1.)
4. School/Store zero -> the text "All Schools" is shown as the resolved school name, school field highlighted, redisplay. (The school filter is effectively mandatory; message 02 "School must not be blank !" exists but is never used.)
5. Franchise ID = 1 (Yamaha): store master must contain the school, otherwise message 03 "School not exist, please check !". Any other franchise ID: the franchise master is checked again (redundant), then the franchise store master must contain the school under the franchise ID, otherwise message 03.
6. Record Status not blank and not 'A' and not 'C' -> message 12 "Record status is not valid, please check !", status field highlighted, redisplay.
7. Status display mapping: 'A' -> "ACTIVE", 'C' -> "UPLOADED" (message 14 text), blank -> "ALL". Where the mapped value appears on the printout cannot be determined from source code.

### 3.8 Cmd05 -- print run (subroutine PRTDTA)

State setup: school counter zeroed, first-record flag cleared. The schedule file SGMWSD is positioned at the entered Web Upload Year/Mth and read with read-equal in key order (the key starts with Schedule YYYYMM), stopping at the end of the month's records. Per record:

1. Status filter: blank accepts every record; otherwise the record's status must equal the filter, else the record is skipped.
2. Franchise/school filter: the record's school ID must equal the entered franchise ID and the record's school number must equal the entered school number, else the record is skipped. (Both values are guaranteed non-zero by validation, so every printed schedule matches both.)
3. Date/day: the schedule date is converted from YMD to DMY for printing (DAT507); the day code 1-7 is mapped to MONDAY..SUNDAY (message table entries 05-11), any other code leaves the day blank.
4. Breaks: for the first record, a page header and a school break heading are written and the line counter is reset; when the school number changes, a new school break heading is written. The school name on the heading is resolved from the store master when the record's school type is 1 (Yamaha) or from the franchise store master otherwise (subroutines GETSCH / GETFRC).
5. Enrichment: the course unit master is chained by the record's course unit value -- on a miss the course unit short name stays blank; on a hit the course description is taken and the course master is chained by the course number -- on a miss the course short name stays blank; on a hit the fee term master is chained by the course's fee term code and the months figure is set from "No. Of Month Charge". The months figure is NOT reset between records: a failed lookup can leave the previous record's value in place (source defect).
6. Fees: GST amount = course fee x (GST rate / 100), half-adjusted; monthly amount = course fee + GST amount; total amount = (course fee + GST amount) x months figure.
7. Output: sequence counter incremented; page-overflow check; the detail row is written; the line counter is incremented.

After the loop the module writes the report footer and ends.

### 3.9 Page overflow handling (subroutine OVRFLW)

Before each detail row (and once after the loop, before the footer) the overflow check runs: when indicator 01 is on, a new page header is written, indicator 01 is turned off and the line counter is reset. The source comment states a maximum of 30 lines per page. Which mechanism sets indicator 01 (the printer file's overflow indicator, defined in the unstaged PRTF member) cannot be determined from the staged source.

### 3.10 School-name resolution (subroutines GETSCH / GETFRC)

GETSCH (Yamaha school, school type/id = 1): chains the store master by the schedule's school number and takes the store name. GETFRC (franchise): chains the franchise store master by school ID + school number and takes the location description. A miss leaves the name blank; the miss indicators are not tested further at the break-heading call sites.

## 4. Logical Application Structure

| Component | Kind | Purpose |
|---|---|---|
| SWS549CL | CLP | Authority gate + call chain |
| SWS549 main | calculation | Screen loop, command dispatch, validation chain, end-of-job |
| INIT (subroutine) | subroutine | Start-up: screen header control, system date, counters |
| PRTDTA (subroutine) | subroutine | Print run: month-bounded scan, filters, enrichment, fee math, report writes |
| OVRFLW (subroutine) | subroutine | Page overflow check, header rewrite, line counter reset |
| GETSCH (subroutine) | subroutine | Yamaha school name resolution (store master) |
| GETFRC (subroutine) | subroutine | Franchise school name resolution (franchise store master) |
| KEYS1 / KEYS2 | key lists | Franchise ID + school number; school ID + school number (both used) |
| KEYSTR / FETCHR | key lists | Defined but never used (dead) |
| ERR | message table | 16 x 60-character entries: error texts, day names, display values |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option S712 calls SWS549CL. The signed-on profile is retrieved and checked by SGM580 (group SCH, min level 1, program SWS549).
2. Cancel code other than 'OK': silent end. 'OK': CALL SWS549 with the school-user number.
3. INIT: screen header control record, system date, counters.
4. Selection screen displayed. Cmd01 ends. Cmd02 runs the YMS store search, resolves the school name, redisplays. Cmd03 runs the franchise store search, resolves both names, falls through. Any other key redisplays.
5. Cmd05: validation chain (month, franchise present + existing, school present + existing, status valid). Failure: message + field highlight + redisplay.
6. Success: print run -- read SGMWSD from the top of the entered month; filter by status, franchise ID and school number; per record convert date, map day name, resolve breaks and names, enrich from masters, compute fees, write detail row; handle page overflow.
7. After the last record: footer, end.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls SWS549CL] --> B[Retrieve signed-on user profile]
    B --> C[SGM580 authority check group SCH]
    C --> D{Cancel code OK}
    D -- no --> E[End silently without printing]
    D -- yes --> F[Call SWS549 with user number]
    F --> G[Initialise and show selection screen]
    G --> H{User command}
    H -- Cmd02 --> I[SGM526 authorised YMS store search]
    I --> J[Resolve school name and redisplay]
    J --> G
    H -- Cmd03 --> K[SFC667 franchise store search]
    K --> L[Resolve franchise and school names]
    L --> M[Validation chain]
    H -- other keys --> G
    H -- Cmd05 --> M
    M --> N{All checks pass}
    N -- no --> O[Show message and highlight field]
    O --> G
    N -- yes --> P[Read web schedules for the entered month]
    P --> Q{Record matches franchise, school and status}
    Q -- no --> P
    Q -- yes --> R[Enrich from masters and compute fees]
    R --> S[Write header, break and detail rows]
    S --> T{More records}
    T -- yes --> Q
    T -- no --> U[Write footer and end]
```

## 6. Decision Logic

| # | Decision point | Condition | Yes branch | No branch |
|---|---|---|---|---|
| D1 | CLP authority result | Cancel code = 'OK' | Call SWS549 with the user number | End silently |
| D2 | Cmd02 school return | Returned school number not zero | Becomes the school filter | Filter stays zero |
| D3 | Cmd03 store return | Returned store number not zero | Becomes the school filter | Filter unchanged |
| D4 | Month check | Month value zero | Message 01, highlight, redisplay | Continue |
| D5 | Franchise check | Franchise ID zero | Message 15, highlight, redisplay | Continue |
| D6 | Franchise existence | Franchise master chain misses | Message 16, redisplay | Continue |
| D7 | School check | School/Store zero | Show "All Schools", highlight, redisplay | Continue |
| D8 | School existence | Yamaha: store master miss; franchise: franchise store master miss | Message 03, redisplay | Continue |
| D9 | Status filter validity | Status not blank/A/C | Message 12, highlight, redisplay | Continue |
| D10 | Cmd05 pressed | Cmd05 key indicator off | Redisplay screen | Run print run |
| D11 | Record status filter | Filter blank | Accept record | Record status must equal filter, else skip |
| D12 | Record franchise/school match | School ID = franchise ID AND school number = school number | Print candidate | Skip record |
| D13 | Course unit master | Chain hits | Take description; chain course master | Course unit short name stays blank |
| D14 | Course master | Chain hits | Take course short name; chain fee term master | Course short name stays blank |
| D15 | Fee term master | Chain hits | Months figure set from No. Of Month Charge | Months figure keeps its previous value (defect) |
| D16 | Break logic | First record or school number changed | Write break heading with resolved school name | Detail row only |
| D17 | Overflow check | Indicator 01 on | Rewrite page header, reset line counter | Continue |

## 7. State Transitions

| Current state | Trigger | Next state |
|---|---|---|
| Controller running | Authority OK / not OK | Print program shown / module ends silently |
| Selection screen displayed | Cmd01 | Module ends |
| Selection screen displayed | Cmd02 | Store search -> screen redisplayed |
| Selection screen displayed | Cmd03 | Franchise store search -> validation chain (no redisplay) |
| Selection screen displayed | Cmd05 | Validation chain |
| Selection screen displayed | any other key | Screen redisplayed |
| Validation failed | message shown | Screen redisplayed with the offending field highlighted |
| Validation passed | print run | Report written (header, breaks, details) -> footer -> module ends |
| Print run | page limit reached | New page header, line counter reset, details continue |
| Print run | end of month's records | Footer written, module ends |

## 8. Business Rules (embedded full Business Rules Wiki)

# Print Web New Schedule Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the "Print Web New Schedule Listing" module (S No 712, controller SWS549CL, primary program SWS549) of the Yamaha Music (Asia) Music School Administration System. It is written in Business View v2 style: the menu name is used as the title, and the text stays in plain business language -- no RPG field names, indicator numbers or opcode names appear in the prose. Source evidence lines may cite file and line references.

Source basis (all staged locally, no AS/400 connection used):

- `01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549CL.CLP` -- 32-line controller. Retrieves the signed-on user profile, calls the school-user authority utility (SGM580) for group 'SCH' with minimum access level 1 and program name 'SWS549' (the program's own name -- no family quirk), and calls the print program with the user number returned by the authority check only when the authority check returns 'OK'.
- `01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549.RPG` -- 381 lines; column-7 audit ground truth: 91 comment lines, 0 commented-out code lines. A change marker in the sequence-number area with a blank column 7 marks ACTIVE code. 58 lines carry a corrupted high byte in the sequence area; all 58 are comment lines and carry no business meaning.
- `01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549FM.DSPF` -- display file for the selection screen (green-screen title: "Print Web New Classes Listing").
- Companion file definitions staged locally under `01_SOURCE_FILE\_SUBPROGRAMS\`: SGMWSD (web class schedule), SGMCCU (course unit master), SGMCCT (course master), SGMFTM (school fee term table), TBLSTR (MMS store table), MENUCTL (screen header control).

Every statement below is traceable to staged source. Where the source cannot prove something, the document says exactly: "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Security and Authorization
8. Data Entities
9. Error Messages
10. External Interfaces
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

This module prints a listing of the NEW (pre-upload) web class schedules for one school, for one web upload year/month, so that administration staff can check the schedules before they are uploaded to the web schedule system. The user opens a selection screen, picks the Web Upload Year/Month, the Franchise ID, the School/Store number and an optional Record Status filter (A = active records, C = upload completed, blank = all records), optionally using a store search (Cmd02, authorised YMS stores) or a franchise store search (Cmd03), and then confirms the print with Cmd05. The program then reads the web class schedule file for the entered month, keeps only the schedules that belong to the selected franchise and school (and, if a status filter was entered, only those with a matching record status), resolves course, fee-term and school-name information from the masters, computes the fee columns (course fee, GST amount, monthly amount, total amount) and writes a spooled print file with a page header, a school break heading per school, detail rows and a footer.

The program header records the requirement as "Web New classes Schedule Listing (Combine) / Pre-Upload Checking Listing", created 29/05/2009 by TEECH; the only logged change is a recompile dated 061223 by TAYLH "due to SGMWSD add class#". The print file definition (SWS549RPO) is not staged, so the exact column layout of the printout cannot be determined from source code.

| Program | Type | Purpose |
|---|---|---|
| SWS549CL | CLP controller | Authority gate: signed-on profile to SGM580 (group SCH, min level 1, program SWS549); calls SWS549 with the user number when the check returns 'OK' |
| SWS549 | RPG (OPM, fixed format) | Interactive selection screen plus the print run: filters, validation, schedule selection, fee computation, print file writes |
| SWS549FM | Display file (DDS) | Selection screen (SCRN1): filters, resolved names, error line, command legends |

No batch job is submitted anywhere: the CLP contains no SBMJOB, and the RPG performs every call synchronously inside the user's job, writing the report directly to the printer file.

## 2. How to Access This Module

The module is offered as menu option "Print Web New Schedule Listing" (S No 712) in the Music School Administration menu (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 712). The menu calls the CLP controller SWS549CL.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 712) | (option number not confirmed from source) | SWS549CL (CLP controller; calls SGM580 then SWS549) |

Green-screen title: the screen shows the constant program name "SWS549" in the corner and the heading "Print Web New Classes Listing", with the system date and time in the header and the command legends "Cmd 01 = Return", "Cmd 02 = Srch YMS Store", "Cmd 03 = Srch Franchise Store" and "Cmd 05 = Confirm Print".

A second entry path exists outside this module's menu: the sibling module "Class Web Schedule TO UPLOAD Enq" (S No 710 / SWS580) calls the print program SWS549 directly (RPG only, no CLP) with the current user number when the user presses its Cmd05. On that path the SGM580 authority check of this module's CLP is bypassed; authorisation for that path is enforced by SWS580's own entry (which has no CLP wrapper -- see the S710 documents).

## 3. User Stories

Short list (titles only) -- full stories with acceptance criteria are in `SWS549-User-Stories.md`:

1. US-001 | Pass the School-User Authority Check
2. US-002 | Exit Silently When Authority Is Denied
3. US-003 | Open the Print Screen with Today's Date
4. US-004 | Search the Authorised YMS Stores
5. US-005 | Search the Franchise Stores
6. US-006 | Enter the Print Scope Filters
7. US-007 | Print the Web New Schedule Listing
8. US-008 | Trust What the Listing Covers
9. US-009 | See Fee and GST Columns per Schedule
10. US-010 | Get a Message When a Mandatory Filter Is Missing
11. US-011 | Get a Message When a Franchise or School Does Not Exist
12. US-012 | Get a Message When the Record Status Filter Is Invalid

## 4. Business Rules

### BR-001: Access is gated by a school-user authority check before the print program runs
The controller retrieves the signed-on user profile, passes it with group 'SCH', minimum access level 1 and program name 'SWS549' to the shared school-user authority utility (SGM580), and calls the print program with the 5-digit school-user number the utility returns -- only when the utility's cancel code is 'OK'. If the cancel code is anything else, the module ends immediately.
Source: SWS549CL.CLP lines 21-30 (RTVUSRPRF; CALL SGM580 with 'SCH', profile, min level 1, program SWS549; cancel-code test; CALL SWS549 with the returned user number); SGM580 interface (staged in _SUBPROGRAMS: returns the school-user ID, the access level and the cancel code 'OK'/'NO').

### BR-002: The module is read-only
The module never writes, updates or deletes a business file. It reads the web class schedule file and the master files, writes only to the screen and to the print file.
Source: SWS549.RPG -- every file operation is a read, a chain, a set-position/read-equal scan or a write to the screen or the printer file; no update or delete operation appears anywhere in the 381 lines.

### BR-003: Start-up initialisation
At start-up the program: (i) reads the standard screen header control record (a chain failure is not tested -- the program continues regardless); (ii) fetches the system date with century and converts it to internal form; (iii) resets the print line counter and the print sequence counter.
Source: SWS549.RPG lines 191-211 (MENUCTL chain at start-up; DATE10 call; DAT507 conversion DMY to YMD; line and sequence counters zeroed).

### BR-004: Cmd02 searches the authorised YMS stores
When the user presses Cmd02, the program clears the school filter, calls the authorised-school search utility (SGM526) with the user number and the current school field, and receives the user's name and a school number; when the returned school number is not zero it becomes the School/Store filter; the school name is resolved from the store master when present. The screen is then redisplayed.
Source: SWS549.RPG lines 55-68 (SGM526 call; school number test; store-master chain; GOTO START). SGM526's own source is a stub in staging (Available per the master inventory); its internal behaviour is documented in its own module.

### BR-005: Cmd03 searches the franchise stores
When the user presses Cmd03, the program calls the franchise/school enquiry (SFC667), which returns a franchise ID and a store number; when the store number is not zero it becomes the School/Store filter; the franchise name is resolved from the franchise master and the store's location name from the franchise store master. After this search the program does NOT redisplay the selection screen -- it falls through directly into the validation and print path.
Source: SWS549.RPG lines 71-89 (SFC667 call; store-number test; franchise-master chain; franchise-store-master chain; block ends without a GOTO back to the screen). SFC667 is staged in its own module folder (Available).

### BR-006: A Cmd04 schedule-enquiry handler exists but has no screen key
The program contains a handler that calls the schedule enquiry program SWS551 with the user number and the Web Upload Year/Mth, commented "Cmd 04 = Enquiry Schedule". However, the display file defines only the function keys Cmd01, Cmd02, Cmd03 and Cmd05, and the screen shows no Cmd04 legend. Whether this handler can be reached from the keyboard cannot be determined from source code, and SWS551 itself is not staged: Unable to determine from source code.
Source: SWS549.RPG lines 91-97 (handler and SWS551 call); SWS549FM.DSPF (function-key definitions CF01/CF02/CF05/CF03 and legends Cmd 01/02/03/05 only).

### BR-007: The Web Upload Year/Month is mandatory
When the user confirms the print without an entered Web Upload Year/Month (value zero), the message "Web Upload Yr/Mth must not be blank !" is shown on the red error line, the month field is highlighted, and the screen is redisplayed.
Source: SWS549.RPG lines 99-103 (zero test on the month value, message 01, field highlight, GOTO START); SWS549FM.DSPF (month field with edit hint "( YYYYMM )" and highlight control).

### BR-008: The Franchise ID is mandatory and must exist
A zero Franchise ID raises "Franchise ID must not be blanks !" (month-of-entry field highlighted). When the franchise master does not contain the entered ID, the message "Franchise ID not exist, please check !" is raised. The franchise-master lookup runs for every non-zero franchise ID, including the Yamaha value 1, and is repeated later in the validation chain for non-Yamaha IDs (a redundant double check).
Source: SWS549.RPG lines 105-118 (zero test, message 15; franchise-master chain, message 16) and lines 136-143 (repeated franchise-master chain in the non-Yamaha branch).

### BR-009: The School/Store is mandatory and must exist under the franchise
A zero School/Store stops the run: the text "All Schools" is displayed as the resolved school name, the school field is highlighted and the screen is redisplayed -- a school can never be left blank, even though the record-status filter supports all records. For Franchise ID 1 (Yamaha), the school must exist in the store master, otherwise "School not exist, please check !". For any other franchise ID, the school must exist in the franchise store master under the entered franchise ID, otherwise "School not exist, please check !".
Source: SWS549.RPG lines 120-154 (zero test showing the "All Schools" text; Yamaha branch chains the store master; franchise branch chains the franchise master and the franchise store master).

### BR-010: The Record Status filter accepts blank, A or C only
The status filter may be blank (all records), 'A' (active records) or 'C' (upload completed); any other value raises "Record status is not valid, please check !" and the screen is redisplayed. For display purposes the program maps A to "ACTIVE", C to "UPLOADED" and blank to "ALL". Where that mapped value appears on the printout cannot be determined from source code (the print file definition is not staged).
Source: SWS549.RPG lines 156-175 (validity test with message 12; status display mapping); SWS549FM.DSPF (status field with the legend "A=Active Records, C=Upload Completed, blank=All Records").

### BR-011: Cmd05 confirms the print run; every other key path redisplays the screen
Only the Cmd05 (Confirm Print) key continues into validation and printing. When no other handler acted, any key press redisplays the selection screen without processing.
Source: SWS549.RPG line 164 (test for the Cmd05 key; otherwise GOTO START); SWS549FM.DSPF (legend "Cmd 05 = Confirm Print").

### BR-012: The print run reads the web schedules of the entered month only
The schedule file is read from the top of the entered Web Upload Year/Month in schedule-month order and stops when no further record exists for that month. Only schedules whose schedule month equals the entered month are read.
Source: SWS549.RPG lines 232-234 (set-position and read-equal on the schedule month) and line 339 (end-of-data test stops the loop). SGMWSD is the "WMT Class Schedule" file whose key starts with "Schedule YYYYMM" (definition staged in _SUBPROGRAMS).

### BR-013: Only schedules of the selected franchise and school are printed
For every candidate record: when a franchise ID is set, the record's school ID must equal the entered franchise ID, and the record's school number must equal the entered School/Store; records that do not match both are skipped. Because BR-007 to BR-009 guarantee both values are non-zero before the run, every printed schedule belongs to the selected franchise and school.
Source: SWS549.RPG lines 244-255 (school-ID and school-number comparisons against the entered values; non-matching records are skipped).

### BR-014: The record-status filter is applied during the run
When the status filter is blank, every schedule of the selected school is a candidate; when it is 'A' or 'C', only records whose record status equals the filter are printed.
Source: SWS549.RPG lines 237-242 (blank status accepts all; otherwise the record status must equal the filter, else the record is skipped).

### BR-015: Per-record course enrichment
For each candidate schedule the program resolves: the course unit number and short name from the course unit master (left blank when that master record is missing); the course description from the same master; the course short name from the course master; and the number of months the fee covers from the fee term master via the course's fee term code. When a master lookup fails the related display value stays blank -- but the months figure is NOT reset between records, so a failed lookup can leave the previous record's months value in place (source defect, see Known Gaps).
Source: SWS549.RPG lines 308-320 (course unit master chain; nested course master and fee term master chains; blanking on misses; no reset of the months figure).

### BR-016: Fee arithmetic per schedule
The GST amount is the schedule's course fee multiplied by the GST rate percentage divided by 100 (half-adjusted); the monthly amount is the course fee plus the GST amount; the total amount is (course fee plus GST amount) multiplied by the number of months the fee covers.
Source: SWS549.RPG lines 322-331 (GST rate divided by 100; fee multiplied by that rate; monthly amount = fee plus GST; total = monthly amount times the months figure).

### BR-017: Date and day display on the report
Each schedule date is converted from internal form (year/month/day) to printed form (day/month/year). The schedule day code 1 to 7 prints as MONDAY through SUNDAY; any other day code leaves the day column blank.
Source: SWS549.RPG lines 257-285 (DAT507 conversion YMD to DMY; day-code mapping to the MONDAY..SUNDAY entries of the message table).

### BR-018: Report break structure and pagination
The first printed record triggers a page header and a school break heading. A change of school number starts a new school break heading; the school name is taken from the store master when the schedule's school type is 1 (Yamaha school) and from the franchise store master (location name) otherwise. Page overflow (the source comment states a maximum of 30 lines per page) causes a new page header and a line-counter reset. The footer is written once after the last record. A sequence counter increments by one for every printed detail row.
Source: SWS549.RPG lines 287-306 (first-record and school-change break logic with the school-name resolution case); lines 215-223 (overflow test, header rewrite, counter reset); lines 177-182 (footer after the print subroutine); lines 333-336 (sequence and line counters).

### BR-019: The exact print layout cannot be determined
The print file (SWS549RPO) definition is not staged. The column layout, page dimensions, header/footer text and spooling behaviour of the printout cannot be determined from source code; only the record types the program writes (header, school break, detail, footer) and the values it supplies are visible.
Source: SWS549.RPG line 21 (printer file declaration only); no print file member staged in the module folder.

## 5. Process Flow

Walkthrough of a normal print run:

1. The menu calls the CLP controller. The signed-on user profile is retrieved and checked against the school-user authority (group SCH, minimum level 1, program SWS549).
2. If the authority check does not return 'OK', the module ends silently. Otherwise the print program is called with the school-user number returned by the authority utility.
3. The program initialises (screen header control record, system date, print counters) and displays the selection screen showing the Web Upload Year/Mth, Franchise ID, School/Store, resolved franchise name, resolved school name and Record Status.
4. The user may use Cmd02 (authorised YMS store search) or Cmd03 (franchise store search) to fill the school filter, and types the month, franchise ID, school number and status filter.
5. Cmd05 (Confirm Print) runs the validation chain: month present, franchise ID present and existing, school present, school existing under the franchise, status filter valid. A failure shows the matching message on the red error line, highlights the offending field and redisplays the screen.
6. On success the program reads the web class schedule file for the entered month, keeps the records of the selected franchise and school (and status), and for each: converts the date, maps the day name, resolves course unit, course and fee-term information, computes the fee columns, handles the page and school breaks, and writes the detail row to the print file.
7. After the last record the footer is written and the module ends.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls SWS549CL] --> B[Retrieve signed-on user profile]
    B --> C[SGM580 authority check group SCH]
    C --> D{Cancel code OK}
    D -- no --> E[End silently without printing]
    D -- yes --> F[Call SWS549 with user number]
    F --> G[Initialise and show selection screen]
    G --> H{User command}
    H -- Cmd02 --> I[SGM526 authorised YMS store search]
    I --> J[Resolve school name and redisplay]
    J --> G
    H -- Cmd03 --> K[SFC667 franchise store search]
    K --> L[Resolve franchise and school names]
    L --> M[Validation chain]
    H -- other keys --> G
    H -- Cmd05 --> M
    M --> N{All checks pass}
    N -- no --> O[Show message and highlight field]
    O --> G
    N -- yes --> P[Read web schedules for the entered month]
    P --> Q{Record matches franchise, school and status}
    Q -- no --> P
    Q -- yes --> R[Enrich from masters and compute fees]
    R --> S[Write header, break and detail rows]
    S --> T{More records}
    T -- yes --> Q
    T -- no --> U[Write footer and end]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Authority check (CLP) | Signed-on user must pass the SGM580 school-user check for group SCH, min level 1, program SWS549 | Cancel code other than 'OK': module ends silently, no screen, no message |
| Month present (BR-007) | Web Upload Year/Mth not zero | Message "Web Upload Yr/Mth must not be blank !"; month field highlighted; redisplay |
| Franchise ID present (BR-008) | Franchise ID not zero | Message "Franchise ID must not be blanks !"; franchise field highlighted; redisplay |
| Franchise exists (BR-008) | Franchise master contains the entered ID | Message "Franchise ID not exist, please check !"; redisplay |
| School present (BR-009) | School/Store not zero | Text "All Schools" shown as resolved name; school field highlighted; redisplay |
| School exists (BR-009) | Store master (Yamaha, franchise 1) or franchise store master (franchise) contains the school under the franchise | Message "School not exist, please check !"; redisplay |
| Status valid (BR-010) | Record Status is blank, 'A' or 'C' | Message "Record status is not valid, please check !"; status field highlighted; redisplay |

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School-user authority via SGM580 (group SCH, minimum level 1, program name SWS549) | Enforced in the CLP controller before the print program is called; the cancel code must be 'OK' |
| Use the module | Same as above | The print program itself performs NO authority check -- it trusts the controller |
| Print for any school | Same as above | The program validates that a franchise and school exist, but does NOT check the user's authority for the selected school (contrast: sibling module S710 checks per-school authority when a school filter is used) |

Risk note: on the SWS549CL entry path, a user who passes the SGM580 check can select ANY franchise and school combination -- the program verifies existence only, not the user's authority for that school. Message 04 ("You're not authorised to this school records !") exists in the message table but is never referenced by any active line (dead message -- see Known Gaps). On the SWS580 Cmd05 entry path (S710), the print program is called directly and even the SGM580 gate is bypassed; that path's authorisation is enforced by SWS580's own entry.

## 8. Data Entities

| Business Entity | Physical File | Key / Role in this module |
|---|---|---|
| Web Class Schedule | SGMWSD | The printed population: key starts with Schedule YYYYMM, then School ID, School Number, Course Unit Code, Schedule Date, Start Time. Supplies fee, GST rate, record status, day code, school type, web publish/remove dates |
| Store Master | TBLSTR | Keyed by Store Number; supplies the Yamaha school name (Store Name) |
| Franchise Master | SFCMST | Keyed by Franchise ID; supplies the franchise description. Definition not staged -- field names inferred from usage |
| Franchise Store Master | SFCSTR | Keyed by Franchise ID + School Number; supplies the franchise store location name. Definition not staged -- field names inferred from usage |
| Course Unit Master | SGMCCU | Keyed by Course Unit; supplies description, short name and course number |
| Course Master | SGMCCT | Keyed by Course Number; supplies course short name and fee term code |
| Fee Term Master | SGMFTM | Keyed by Fee Term Code; supplies "No. Of Month Charge" (months the fee covers) |
| Screen Header Control | MENUCTL | Fixed control record for the standard screen header; read once at start-up, failure untested |

## 9. Error Messages

Messages quoted verbatim from the program's message table (60-character entries, 16 entries):

| Message (verbatim from source) | When Shown |
|---|---|
| "Web Upload Yr/Mth must not be blank !" | Cmd05 pressed with the Web Upload Year/Mth zero |
| "School must not be blank !" | Defined but never displayed by any active line (dead message) |
| "School not exist, please check !" | Entered school not found in the store master (Yamaha) or franchise store master (franchise) |
| "You're not authorised to this school records !" | Defined but never displayed by any active line (dead message) |
| "MONDAY" ... "SUNDAY" (entries 05-11) | Not errors: printed day names mapped from the schedule day code |
| "Record status is not valid, please check !" | Record Status filter is not blank, 'A' or 'C' |
| "All Schools" | Not an error text: shown as the resolved school name when the School/Store filter is zero (the field is highlighted and the screen redisplays) |
| "UPLOADED" | Not an error text: display value mapped from record status 'C' |
| "Franchise ID must not be blanks !" | Cmd05 pressed with the Franchise ID zero |
| "Franchise ID not exist, please check !" | Franchise master does not contain the entered franchise ID |

The red error line on the screen shows the message; the offending input field is highlighted (reverse image / protected colour) while the screen waits for correction.

## 10. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | SWS549CL (CLP) | School-user authority check: group 'SCH', signed-on profile, min level 1, program 'SWS549'; returns school-user ID, access level, cancel code | Available (SCSRC; also staged in _SUBPROGRAMS) |
| SGM526 | SWS549 (Cmd02) | Authorised school number search; returns user name and the selected school number | Available (SCSRC per master inventory; local staged copy is a stub) |
| SFC667 | SWS549 (Cmd03) | Franchise/school enquiry; returns franchise ID and store number | Available (SCSRC; staged in its own module folder) |
| SWS551 | SWS549 (Cmd04 handler) | Schedule enquiry | Not found |
| DATE10 | SWS549 (init) | System date with century | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| DAT507 | SWS549 (init, print run) | Date format conversion (DMY to YMD at init; YMD to DMY per record) | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| SWS549 | SWS580 (S710 Cmd05) | Reverse interface: the sibling enquiry module calls this print program directly with the user number | Available (this module) |

### Database Files Used

| File | Access | Purpose | Availability |
|---|---|---|---|
| SGMWSD | Read (set-position + read-equal by month) | Web class schedule -- the printed population | Available (definition staged in _SUBPROGRAMS) |
| TBLSTR | Chain | Store master -- Yamaha school name | Available (MMSRC; definition staged in _SUBPROGRAMS) |
| SFCMST | Chain | Franchise master -- franchise description | Not found (definition not staged) |
| SFCSTR | Chain | Franchise store master -- store location name | Not found (definition not staged) |
| SGMCCU | Chain | Course unit master -- description, short name, course number | Available (definition staged in _SUBPROGRAMS) |
| SGMCCT | Chain | Course master -- course short name, fee term code | Available (definition staged in _SUBPROGRAMS) |
| SGMFTM | Chain | Fee term master -- months the fee covers | Available (definition staged in _SUBPROGRAMS) |
| MENUCTL | Chain (start-up) | Screen header control record | Available (CTLSRC; definition staged in _SUBPROGRAMS) |
| SWS549RPO | Write (printer file) | The spooled print listing | Not found (definition not staged) |

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Authority scope | The module checks the user's school-user authority at entry but never checks authority for the SELECTED school; any authorised user can print any school's listing. Message 04 for this purpose exists but is dead code | US-001, US-002 |
| Silent authority failure | A failed authority check ends the module with no message -- users get no feedback | US-002 |
| Cmd03 fall-through | After a franchise store search the program does not redisplay; it proceeds into validation and printing with whatever month/franchise values are on screen | US-005, US-007 |
| Cmd04 orphan handler | A schedule-enquiry handler (SWS551) exists in the program but the screen defines no Cmd04 key; SWS551 is not staged | -- |
| Months-figure staleness | When the course/fee-term lookups fail for a schedule, the months figure keeps the previous schedule's value, so that schedule's total amount can be computed with the wrong months figure | US-009 |
| "All Schools" message misuse | Leaving the school blank shows "All Schools" as an error; the wording suggests all-schools printing is supported, but the school filter is in fact mandatory | US-010 |
| Dead messages | Messages 02 ("School must not be blank !") and 04 ("You're not authorised to this school records !") are never displayed | US-010, US-011 |
| Print layout unknown | The print file definition is not staged; the exact printout columns, header/footer text and spooling behaviour cannot be confirmed | US-008, US-009 |
| Redundant franchise check | The franchise master is checked twice for non-Yamaha IDs (harmless but wasteful) | US-011 |
| Sibling entry bypass | S710's Cmd05 calls this print program directly, bypassing the SGM580 gate | US-001 |
| Source corruption | 58 sequence-area lines carry a corrupted high byte; all are comment lines with no business meaning (staging artefact) | -- |

## 12. Considerations for Modernisation

1. Add a per-school authority check for the selected franchise/school (the dead message 04 exists for exactly this purpose) and a visible message on authority failure at the CLP gate.
2. Redisplay the selection screen after the Cmd03 franchise store search so the user can review the resolved values before printing.
3. Reset the months figure per schedule record to eliminate the stale-multiplier defect.
4. Remove the orphan Cmd04 handler or restore the screen key and legend, and either stage SWS551 or delete the dead path.
5. Stage the print file definition (SWS549RPO) so the report layout can be documented and re-platformed.
6. Replace the 60-character inline message table with a message file; retire the dead messages 02 and 04 or wire them to their intended checks.
7. Consolidate the duplicated franchise-master validation and the dead key-list definitions.
8. Unify the two entry paths (menu CLP and the S710 Cmd05 direct call) so the authority gate is applied consistently.

---

*End of Business Rules Wiki -- Print Web New Schedule Listing (SWS549, S No 712)*

## 9. User Stories (embedded full User Stories)

# Print Web New Schedule Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document contains the user stories for the "Print Web New Schedule Listing" module (S No 712, controller SWS549CL, primary program SWS549) of the Yamaha Music (Asia) Music School Administration System, written in Business View v2 style. Every story is traceable to the staged sources (SWS549CL.CLP, SWS549.RPG, SWS549FM.DSPF and the companion file definitions staged in _SUBPROGRAMS); where the source cannot prove something, the document says exactly: "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | Print Web New Schedule Listing (S No 712) |
| Primary Program | SWS549 (RPG, OPM fixed format, 381 lines) |
| Controller | SWS549CL (CLP: SGM580 authority gate, group SCH, min level 1, program SWS549) |
| Menu | Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 712) |
| Access Level | School-user group 'SCH', minimum access level 1 (per CLP and SGM580); no per-school authority check inside the module |
| Source Files | SWS549CL.CLP (1713 B), SWS549.RPG (16784 B), SWS549FM.DSPF (4706 B); companion definitions SGMWSD/SGMCCU/SGMCCT/SGMFTM/TBLSTR/MENUCTL staged in _SUBPROGRAMS |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001, US-002 | Authority gate at the CLP controller |
| Epic 2: Selecting What to Print | US-003, US-004, US-005, US-006 | Selection screen, store searches, filters |
| Epic 3: Printing the Listing | US-007, US-008, US-009 | The print run and its output |
| Epic 4: Validation Feedback | US-010, US-011, US-012 | Mandatory filters and error messages |

## How to Access This Module

The module is offered as menu option "Print Web New Schedule Listing" (S No 712) in the Music School Administration menu. The menu calls the CLP controller SWS549CL, which checks the signed-on user against the school-user authority (group 'SCH', minimum level 1, program name 'SWS549') and then calls the print program SWS549 with the school-user number returned by the authority check.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 712) | (option number not confirmed from source) | SWS549CL (controller; calls SGM580 then SWS549) |

Green-screen title: the selection screen shows "SWS549" in the corner, the heading "Print Web New Classes Listing", the system date and time, and the command legends "Cmd 01 = Return", "Cmd 02 = Srch YMS Store", "Cmd 03 = Srch Franchise Store", "Cmd 05 = Confirm Print".

## Epic 1: Access and Security

### US-001 | Pass the School-User Authority Check

As a school administration user
I want to open the module only after the system has confirmed my school-user authority
So that unauthorised staff cannot reach the web schedule printing function

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I open the module from the menu, when the controller runs, then my signed-on user profile is checked against the school-user authority for group 'SCH' with minimum access level 1 and program name 'SWS549'.
- Given the authority check returns 'OK', when it completes, then the print program is called with my 5-digit school-user number and the selection screen appears.
- Given the print program is running, then I note it performs no further authority check of its own -- it trusts the controller.

Business Rules Covered: BR-001

Notes for Business Owners: On the alternative entry path (sibling module S710, "Class Web Schedule TO UPLOAD Enq", Cmd05), the print program is called directly and this authority gate is bypassed; that path's authorisation is enforced by S710's own entry.

### US-002 | Exit Silently When Authority Is Denied

As a user without sufficient school-user authority
I want the module to close when the authority check fails
So that I cannot reach any data -- but note that the system gives me no message explaining why

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the authority check returns any cancel code other than 'OK', when the controller processes the result, then the module ends immediately without calling the print program.
- Given the authority failure, then no message, no screen and no error text is shown -- the exit is silent (the CLP contains no error handling).
- Given the silent exit, then business owners should be aware that users receive no feedback and may retry repeatedly.

Business Rules Covered: BR-001

Notes for Business Owners: The silent failure is a usability risk; a visible "not authorised" message would require a small change to the controller.

## Epic 2: Selecting What to Print

### US-003 | Open the Print Screen with Today's Date

As a school administration user
I want the selection screen to show the current system date when it opens
So that I know the session date while choosing the web upload month

Priority: P2 | Confidence: High

Acceptance Criteria:
- Given the print program starts, when it initialises, then it fetches the system date (century included) and shows it in the screen header with the time.
- Given start-up, then the program also reads the standard screen header control record (a missing record is not reported) and resets the print line and sequence counters.
- Given the screen is displayed, then the Web Upload Year/Mth, Franchise ID, School/Store and Record Status fields are ready for entry, and the franchise name and school name areas are blank.

Business Rules Covered: BR-003

User Interface: Print Web New Schedule Listing selection screen (green-screen title: "Print Web New Classes Listing"), key-entry mode; fields: Web Upload Year/Mth (YYYYMM), Franchise ID, School/Store, Record Status; resolved-name areas: franchise name, school name; red error line; command legends Cmd01/Cmd02/Cmd03/Cmd05.

### US-004 | Search the Authorised YMS Stores

As a school administration user
I want to search my authorised YMS stores with Cmd02
So that I can pick a school without typing its number

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I press Cmd02, when the search runs, then the authorised-school search utility is called with my user number and the current school field.
- Given the search returns a non-zero school number, then that number becomes the School/Store filter and the school name is resolved from the store master and shown beside the filter.
- Given the search returns zero, then the school filter stays zero and the school name stays blank.
- Given the search completes, then the selection screen is redisplayed with the updated values.

Business Rules Covered: BR-004

Notes for Business Owners: The search utility (SGM526) is Available but its source is a stub in staging; its internal search behaviour is documented in its own module.

### US-005 | Search the Franchise Stores

As a school administration user
I want to search the franchise stores with Cmd03
So that I can fill the franchise and school filters from the franchise store list

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I press Cmd03, when the search runs, then the franchise/school enquiry (SFC667) is called with the current franchise ID and store number fields.
- Given the enquiry returns a non-zero store number, then that number becomes the School/Store filter; the franchise name is resolved from the franchise master and the store location name from the franchise store master.
- Given the search completes, then -- unlike Cmd02 -- the program does NOT redisplay the selection screen; it proceeds directly into the validation and print path with whatever values are on screen (source behaviour, flagged as a risk).
- Given the franchise or store master records are missing, then the corresponding resolved name stays blank.

Business Rules Covered: BR-005

Notes for Business Owners: The Cmd03 fall-through is a source-level anomaly: users are not given a chance to review the resolved values before a print can start.

### US-006 | Enter the Print Scope Filters

As a school administration user
I want to enter the Web Upload Year/Mth, Franchise ID, School/Store and Record Status filters
So that the listing covers exactly the school, month and record status I want to check

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the selection screen, then I can enter the Web Upload Year/Mth (format YYYYMM), the Franchise ID, the School/Store number and an optional Record Status.
- Given the Record Status field, then the screen legend states "A=Active Records, C=Upload Completed, blank=All Records".
- Given I leave the Record Status blank, then all record statuses are candidates for the print.
- Given the screen is shown, then the franchise name and school name areas display the resolved names once a search or validation succeeds.

Business Rules Covered: BR-006, BR-010, BR-011

Notes for Business Owners: The program contains a "Cmd 04 = Enquiry Schedule" handler (SWS551) but the screen defines no Cmd04 key and shows no legend for it; whether that handler is reachable from the keyboard cannot be determined from source code.

## Epic 3: Printing the Listing

### US-007 | Print the Web New Schedule Listing

As a school administration user
I want to confirm the print with Cmd05
So that I get a pre-upload checking listing of the new web class schedules for the selected school and month

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given all mandatory filters pass validation, when I press Cmd05, then the program reads the web class schedule file for the entered Web Upload Year/Mth and writes the print file.
- Given the print run, then the first record produces a page header and a school break heading; each change of school number produces a new school break heading with the school name.
- Given the print run finishes, then a report footer is written and the module ends; the page header is rewritten automatically when the page limit is reached (the source comment states a maximum of 30 lines per page).
- Given any key other than Cmd05 is pressed on the selection screen, then the screen simply redisplays without printing.

Business Rules Covered: BR-007, BR-008, BR-009, BR-010, BR-011, BR-012, BR-018

User Interface: same selection screen; Cmd05 legend "Cmd 05 = Confirm Print" (red).

### US-008 | Trust What the Listing Covers

As a school administration user
I want the listing to contain only the schedules of the franchise and school I selected, for the month I entered
So that my pre-upload check is not polluted with other schools' or months' schedules

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the entered Web Upload Year/Mth, then only schedule records whose schedule month equals that value are read; reading stops at the end of that month's records.
- Given the entered Franchise ID and School/Store, then a schedule is printed only when its school ID equals the franchise ID AND its school number equals the school number; all other records are skipped.
- Given the Record Status filter, then blank prints every status, 'A' prints only active records and 'C' prints only upload-completed records.
- Given the school name on the school break heading, then it is taken from the store master for Yamaha school-type records and from the franchise store master for franchise records.

Business Rules Covered: BR-012, BR-013, BR-014, BR-018

Notes for Business Owners: Because the month, franchise and school are all mandatory, every printed schedule matches all three filters; there is no "all schools" print (the "All Schools" text in the program is an error display, not a mode).

### US-009 | See Fee and GST Columns per Schedule

As a school administration user
I want each printed schedule to show the course fee, the GST amount, the monthly amount and the total amount
So that I can check the fee values before the schedules are uploaded to the web

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given a printed schedule, then the GST amount equals the course fee times the GST rate percentage divided by 100 (half-adjusted).
- Given a printed schedule, then the monthly amount equals the course fee plus the GST amount.
- Given a printed schedule, then the total amount equals the monthly amount times the number of months the fee covers, where that months figure comes from the fee term master via the course's fee term code.
- Given the course unit, course or fee term master record is missing, then the related display value stays blank -- but the months figure is NOT reset and can retain the previous schedule's value (source defect); in that case the total amount for the affected schedule cannot be trusted.
- Given the exact print layout (column positions, header/footer text), then it cannot be determined from source code because the print file definition is not staged.

Business Rules Covered: BR-015, BR-016, BR-017, BR-019

Notes for Business Owners: The months-figure staleness defect mirrors a known defect in the sibling module S710; schedules whose masters are incomplete should be re-checked after the masters are corrected.

## Epic 4: Validation Feedback

### US-010 | Get a Message When a Mandatory Filter Is Missing

As a school administration user
I want a clear message when I try to print without the mandatory filters
So that I know exactly which field to fill in

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the Web Upload Year/Mth is zero, when I press Cmd05, then "Web Upload Yr/Mth must not be blank !" is shown on the red error line, the month field is highlighted and the screen redisplays.
- Given the Franchise ID is zero, when I press Cmd05, then "Franchise ID must not be blanks !" is shown and the franchise field is highlighted.
- Given the School/Store is zero, when I press Cmd05, then the text "All Schools" is displayed as the resolved school name and the school field is highlighted (the wording is misleading -- the school filter is mandatory; the dedicated message "School must not be blank !" exists but is never shown).
- Given any validation failure, then no printing takes place and the screen is redisplayed with the error.

Business Rules Covered: BR-007, BR-008, BR-009

### US-011 | Get a Message When a Franchise or School Does Not Exist

As a school administration user
I want a clear message when the franchise or school I entered does not exist
So that I can correct the identifiers before printing

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the Franchise ID is not in the franchise master, when I press Cmd05, then "Franchise ID not exist, please check !" is shown and the screen redisplays.
- Given Franchise ID 1 (Yamaha) and the school number is not in the store master, when I press Cmd05, then "School not exist, please check !" is shown.
- Given any other franchise ID and the school is not in the franchise store master under that franchise, when I press Cmd05, then "School not exist, please check !" is shown.
- Given the franchise master check, then note it is performed twice for non-Yamaha franchise IDs (redundant but harmless).

Business Rules Covered: BR-008, BR-009

Notes for Business Owners: Message 04 ("You're not authorised to this school records !") exists in the message table but is never displayed -- the program verifies existence only, never the user's authority for the selected school.

### US-012 | Get a Message When the Record Status Filter Is Invalid

As a school administration user
I want a clear message when I type an invalid Record Status value
So that I do not get an empty or wrong listing because of a typo

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the Record Status is not blank, 'A' or 'C', when I press Cmd05, then "Record status is not valid, please check !" is shown and the status field is highlighted.
- Given the Record Status is blank, then all records are candidates; given 'A', only active records; given 'C', only upload-completed records.
- Given the status filter is valid, then the program maps it for display as ACTIVE ('A'), UPLOADED ('C') or ALL (blank); where that mapped value appears on the printout cannot be determined from source code (the print file definition is not staged).

Business Rules Covered: BR-010

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Per-school authority | No check that the user is authorised for the selected franchise/school; message 04 for this purpose is dead code | US-001, US-011 |
| Silent authority failure | A failed authority check exits the module with no message | US-002 |
| Cmd03 fall-through | After a franchise store search the program proceeds into validation/printing without redisplaying the screen | US-005 |
| Cmd04 orphan handler | A schedule-enquiry handler exists but the screen defines no Cmd04 key; SWS551 is not staged | US-006 |
| Months-figure staleness | Failed master lookups leave the previous schedule's months figure, corrupting that schedule's total amount | US-009 |
| "All Schools" wording | The school-blank error shows "All Schools", suggesting a mode that does not exist | US-010 |
| Dead messages | Messages 02 and 04 are never displayed | US-010, US-011 |
| Print layout unknown | The print file definition is not staged; the exact printout cannot be confirmed | US-008, US-009 |
| Sibling entry bypass | S710's Cmd05 calls this print program directly, bypassing the SGM580 gate | US-001 |

## Considerations for Modernisation

1. Add a per-school authority check for the selected franchise/school (wire the dead message 04) and a visible message on authority failure at the controller.
2. Redisplay the selection screen after the Cmd03 franchise store search.
3. Reset the months figure per schedule record to remove the stale-multiplier defect.
4. Remove or complete the orphan Cmd04 path (stage SWS551 or delete the handler).
5. Stage the print file definition so the report layout can be documented and re-platformed.
6. Replace the inline message table with a message file; retire or wire the dead messages 02 and 04.
7. Unify the two entry paths (menu CLP and the S710 Cmd05 direct call) so the authority gate is applied consistently.

---

*End of User Stories -- Print Web New Schedule Listing (SWS549, S No 712)*

## 9A. Embedded ERD (Business View)

# Print Web New Schedule Listing
## Entity Relationship Diagram (Business View)

> **Module:** Print Web New Schedule Listing (SWS549CL / SWS549)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMWSD, TBLSTR, SFCMST, SFCSTR, SGMCCU, SGMCCT, SGMFTM, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Web Class Schedule | SGMWSD | Schedule Month + School ID + School Number + Course Unit Code + Schedule Date + Start Time | The printed population: read from the top of the entered Web Upload Month; supplies fee, GST rate, day code, record status, school type and web dates |
| Store Master | TBLSTR | Store Number | Yamaha school name source (Store Name) for school-type schedules and for the Cmd02 store search |
| Franchise Master | SFCMST | Franchise ID | Franchise description source (validated existence of the entered Franchise ID). Definition not staged -- fields inferred from usage |
| Franchise Store Master | SFCSTR | Franchise ID + School Number | Franchise store location name source for the Cmd03 search and franchise school break headings. Definition not staged -- fields inferred from usage |
| Course Unit Master | SGMCCU | Course Unit | Supplies course description, course unit short name and course number for each schedule |
| Course Master | SGMCCT | Course Number | Supplies course short name and fee term code |
| Fee Term Master | SGMFTM | Fee Term Code | Supplies "No. Of Month Charge" -- the number of months the course fee covers |
| Screen Header Control | MENUCTL | Fixed control record | Standard screen header control; read once at start-up, chain failure untested |

## 2. ERD Diagrams

### Figure 4 -- Web New Schedule Data Model

> **Figure 4 -- Web New Schedule Data Model**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE {
        string ScheduleMonth PK "Schedule YYYYMM, print scan key"
        string SchoolId "Franchise value, 1 means Yamaha"
        string SchoolNumber "School or store number"
        string SchoolName "School name as held on the schedule"
        string CourseUnit "Course unit number"
        date ScheduleDate "Schedule date, internal YMD"
        string ScheduleDay "Day code 1 to 7"
        string StartTime "Schedule start time"
        string EndTime "Schedule end time"
        decimal CourseFee "Course fee"
        decimal GstRate "GST rate in percent"
        string SchoolType "School type flag"
        string RecordStatus "A active, C upload completed"
        date WebPublishDate "Web publish date"
        date WebRemoveDate "Web remove date"
        string CourseUnitCode "Course unit code"
        string ClassNumber "Class number"
    }
    STORE {
        string StoreNumber PK "Store number"
        string StoreName "Store name"
    }
    FRANCHISE {
        string FranchiseId PK "Franchise ID, definition not staged"
        string FranchiseDescription "Franchise description, inferred from usage"
    }
    FRANCHISE_STORE {
        string FranchiseId PK "Franchise ID, definition not staged"
        string StoreNumber "School number, definition not staged"
        string LocationDescription "Location name, inferred from usage"
    }
    COURSE_UNIT {
        string CourseUnit PK "Course unit number"
        string CourseNumber "Course number"
        string Description "Course unit description"
        string ShortName "Course unit short name"
    }
    COURSE {
        string CourseNumber PK "Course number"
        string CourseDescription "Course description"
        string CourseShortName "Course short name"
        string FeeTermCode "Fee term code"
    }
    FEE_TERM {
        string FeeTermCode PK "Fee term code"
        string FeeTermDescription "Fee term description"
        string StartingMonth "Starting month"
        string MonthsCharged "No. of month charge"
    }
    SCREEN_HEADER {
        string ControlRecord "Fixed screen header control record"
    }
    COURSE ||--o{ COURSE_UNIT : "contains course units"
    FEE_TERM ||--o{ COURSE : "prices courses"
    COURSE_UNIT ||--o{ WEB_SCHEDULE : "scheduled by course unit"
    FRANCHISE ||--o{ FRANCHISE_STORE : "has stores"
    WEB_SCHEDULE }o--|| FRANCHISE : "belongs to franchise"
    WEB_SCHEDULE }o--|| STORE : "Yamaha school name source"
    WEB_SCHEDULE }o--|| FRANCHISE_STORE : "franchise school name source"
```

## 3. Entity Definitions

### 3.1 Web Class Schedule (SGMWSD)

File text: "WMT Class Schedule". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf`. Key order: Schedule Month, School ID, School Number, Course Unit Code, Schedule Date, Start Time.

| Field | Type | Business meaning |
|---|---|---|
| SGWMTH | 6 0 | Schedule YYYYMM -- first key field; the print run scans this month only |
| SGWSID | 3 0 | School ID -- holds the franchise value; 1 means Yamaha school |
| SGWSTR | 3 0 | School Number -- matched against the entered School/Store filter |
| SGWSNM | 40 | School Name as held on the schedule |
| SGWCRS | 6 0 | Course Unit -- chain key into the Course Unit Master |
| SGWDTE | 8 0 | Schedule Date (internal YMD); printed as DMY |
| SGWDAY | 1 0 | Schedule Day code 1-7; printed as MONDAY..SUNDAY |
| SGWSTM | 4 0 | Schedule Start Time |
| SGWETM | 4 0 | Schedule End Time |
| SGWFEE | 7 2 | Course Fee -- base of the fee computation |
| SGWGST | 5 2 | GST Rate in percent; divided by 100 at print time |
| SGWTYP | 1 | School Type -- 1 selects the Yamaha store-master name path |
| SGWSTS | 1 | Record Status -- matched against the Record Status filter (A/C) |
| SGWCDT | 8 0 | Created Date |
| SGWCTI | 6 0 | Created Time |
| SGWCID | 5 0 | Created By |
| SGWUDT | 8 0 | Updated Date |
| SGWUTI | 6 0 | Updated Time |
| SGWUID | 5 0 | Updated By |
| SGWPDT | 8 0 | Web Publish Date |
| SGWRDT | 8 0 | Web Remove Date |
| SGWCUN | 8 | Course Unit Code |
| SGWCLS | 8 0 | Class Number -- added by the 061223 change noted in the program header |

### 3.2 Store Master (TBLSTR)

File text: "MMS Store Table". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3S 0 | Store Number -- key; the entered School/Store value |
| STRNAM | 30 | Store Name -- shown as the resolved school name (Cmd02 search and Yamaha school break headings) |

### 3.3 Franchise Master (SFCMST)

Definition NOT staged -- field names below are inferred from usage in SWS549.RPG only: Unable to determine from source code for anything beyond these usages.

| Field | Type | Business meaning |
|---|---|---|
| Franchise ID (used as chain key FID) | numeric | Franchise identifier; validated for existence before printing |
| SFFRDS | character | Franchise description -- shown as the resolved franchise name |

### 3.4 Franchise Store Master (SFCSTR)

Definition NOT staged -- field names below are inferred from usage in SWS549.RPG only: Unable to determine from source code for anything beyond these usages.

| Field | Type | Business meaning |
|---|---|---|
| Franchise ID (chain key part 1, FID) | numeric | Franchise identifier combined with the school number |
| School Number (chain key part 2, SCHSTR or record SGWSTR) | numeric | Store/school number within the franchise |
| SFLOCD | character | Location description -- shown as the resolved school name for franchise schedules and break headings |

### 3.5 Course Unit Master (SGMCCU)

File text: "Course Unit Master". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | 6 0 | Course Unit -- key; chained with the schedule's course unit value |
| SGUDSC | 40 | Description -- printed as the course name column |
| SGUSNM | 8 | Short Name -- printed course unit short name |
| SGCNUM | 6 0 | Course Number -- chain key into the Course Master |

### 3.6 Course Master (SGMCCT)

File text: "Course Master File". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM | 6 0 | Course Number -- key |
| SGCSNM | 8 | Course Short Name -- printed course short name |
| SGCFTM | 2 0 | Fee Term Code -- chain key into the Fee Term Master |

### 3.7 Fee Term Master (SGMFTM)

File text: "School Fee Term Table". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMFTM.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| SFTCHC | 2 0 | Fee Term Code -- key |
| SFTMNU | 2 0 | No. Of Month Charge -- the months multiplier of the total amount |
| SFTDSC | 40 | Fee Term Description |
| SFTSTN | 2 0 | Starting Month |

### 3.8 Screen Header Control (MENUCTL)

File text: screen header control file. Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`. The program opens, chains the single fixed control record and closes it at start-up; the chain-failure indicator is never tested, so a missing control record is silently ignored. The screen references two of its fields (screen control counter and screen control field) for the standard header area.

## 4. Relationship Descriptions

1. COURSE contains COURSE_UNIT: each course unit belongs to one course (SGMCCU.SGCNUM -> SGMCCT.SGCNUM, chain, not-found tolerated).
2. FEE_TERM prices COURSE: each course carries one fee term code (SGMCCT.SGCFTM -> SGMFTM.SFTCHC, chain, not-found tolerated); the fee term supplies the months multiplier.
3. COURSE_UNIT schedules WEB_SCHEDULE: each schedule references one course unit (SGMWSD.SGWCRS -> SGMCCU.SGUNUM, chain, not-found tolerated).
4. FRANCHISE has FRANCHISE_STORE: a franchise owns many stores (logical; both masters keyed by franchise id + school number).
5. WEB_SCHEDULE belongs to FRANCHISE: the schedule's school ID holds the franchise value; the print filter requires equality with the entered Franchise ID.
6. WEB_SCHEDULE -- STORE: when the schedule's school type is 1 (Yamaha), the school name comes from the store master via the school number.
7. WEB_SCHEDULE -- FRANCHISE_STORE: for franchise records the school break heading name comes from the franchise store master via school ID + school number.
8. SCREEN_HEADER has no data relation to the schedule data; it only fills the standard screen header.

## 5. Key Design Notes

1. The scan is month-bounded: SGMWSD's key starts with Schedule YYYYMM, so the set-position/read-equal on the entered month reads exactly that month's records in key order and stops at the end of the month.
2. School ID doubles as the franchise value: 1 means Yamaha (store-master name path), any other value is a franchise id (franchise-store-master name path). The same dual meaning drives the validation branches and the break-heading name resolution.
3. The record-status filter domain is blank/A/C; the print loop compares the filter against the schedule's record status only when the filter is not blank.
4. GST is stored as a percentage on the schedule (e.g. 7.00) and divided by 100 at print time (half-adjusted); the months multiplier comes from the fee term master, not from the schedule.
5. SFCMST and SFCSTR definitions are not staged; their field names (franchise description, location description) are inferred from usage in SWS549.RPG and must be confirmed before migration.
6. The RPG contains no definition section: working fields (error text, resolved names, day name, months figure, fee accumulators) are referenced by name in calculations only; their sizes/types are not declared in the staged source (family-wide source style, also present in SGM580 and SWS580).
7. The print file SWS549RPO is declared as a printer file only; its record formats (header, school break, detail, footer) are defined in the unstaged PRTF member.

## 6. Known Gaps and Migration Notes

1. SFCMST, SFCSTR and SWS549RPO definitions are not staged: "Unable to determine from source code" for their exact field layouts, lengths and the printout column structure.
2. SWS551 (Cmd04 schedule enquiry target) is not staged; the relationship between the web schedule data and that enquiry cannot be determined from source code.
3. The sibling modules S710 (SGMWSDL5 list file) and S711 reference other access paths of the same schedule data; the exact relationship between SGMWSD and those views cannot be determined from the staged source of this module.
4. MENUCTL is a shared screen-header control file; its record content is fixed housekeeping, not business data.
5. The months multiplier is not stored per schedule: any migration that keeps fee totals must recompute them from the fee term master, and must handle the stale-multiplier defect documented in the wiki.

## 7. Diagram File Index

| Figure | File name | Mermaid source location |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Business Rules Wiki section 5; FS section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | FS section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | FS section 19 |
| Figure 4 -- Web New Schedule Data Model | diagrams/fig4_erd.jpg | This document, section 2; FS section 12.4 and 9A |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS549 (S No 712), built from staged SWS549CL.CLP + SWS549.RPG + SWS549FM.DSPF and the companion file definitions staged in _SUBPROGRAMS (SGMWSD, TBLSTR, SGMCCU, SGMCCT, SGMFTM, MENUCTL) |

---

*End of ERD -- Print Web New Schedule Listing (SWS549, S No 712)*

## 10. Validation Rules

| # | Validation point | Condition checked | On failure (message / screen effect) | Recovery |
|---|---|---|---|---|
| V1 | Authority gate (CLP) | SGM580 cancel code = 'OK' for group SCH, min level 1, program SWS549 | Silent module end -- no message, no screen | User must obtain the proper school-user authority |
| V2 | Month present | Web Upload Year/Mth not zero | Message 01 "Web Upload Yr/Mth must not be blank !"; month field highlighted; redisplay | User enters YYYYMM |
| V3 | Franchise present | Franchise ID not zero | Message 15 "Franchise ID must not be blanks !"; franchise field highlighted; redisplay | User enters the franchise ID |
| V4 | Franchise exists | Franchise master chain hit | Message 16 "Franchise ID not exist, please check !"; redisplay | User corrects the ID |
| V5 | School present | School/Store not zero | Text "All Schools" shown as resolved name; school field highlighted; redisplay | User enters the school number |
| V6 | School exists | Yamaha (franchise 1): store master hit; other: franchise store master hit under the franchise | Message 03 "School not exist, please check !"; redisplay | User corrects the school number |
| V7 | Status filter valid | Record Status blank, 'A' or 'C' | Message 12 "Record status is not valid, please check !"; status field highlighted; redisplay | User corrects or blanks the filter |
| V8 | Cmd05 gate | Cmd05 key pressed | Any other key redisplays the screen without processing | User presses Cmd05 |

Note: messages 02 ("School must not be blank !") and 04 ("You're not authorised to this school records !") are defined in the message table but never displayed (dead messages -- section 23.3).

## 11. Business Objects

| Object | Kind | Role |
|---|---|---|
| SWS549CL | CLP program | Controller / authority gate |
| SWS549 | RPG program | Selection screen + print run |
| SWS549FM (SCRN1) | Display file record | Selection screen |
| ERR | Message table (16 entries) | Error texts, day names, display values |
| SGMWSD | Physical file | Web class schedule -- printed population |
| TBLSTR | Physical file | Store master -- Yamaha school names |
| SFCMST | Physical file | Franchise master -- franchise descriptions (definition not staged) |
| SFCSTR | Physical file | Franchise store master -- store location names (definition not staged) |
| SGMCCU | Physical file | Course unit master |
| SGMCCT | Physical file | Course master |
| SGMFTM | Physical file | Fee term master -- months multiplier |
| MENUCTL | Physical file | Screen header control record |
| SWS549RPO | Printer file | Spooled report (definition not staged) |

## 12. Database Analysis

### 12.1 Files and access

| File | Access in SWS549.RPG | Purpose |
|---|---|---|
| SGMWSD | Set-position + read-equal by schedule month; keyed chain fields | The printed population: web class schedules of the entered month |
| TBLSTR | Chain by school number | Yamaha school name (Cmd02 resolution, validation, break headings) |
| SFCMST | Chain by franchise ID (twice in the validation chain) | Franchise existence and franchise description |
| SFCSTR | Chain by franchise ID + school number | Franchise store location name (Cmd03 resolution, validation, break headings) |
| SGMCCU | Chain by course unit value | Course description, course unit short name, course number |
| SGMCCT | Chain by course number | Course short name, fee term code |
| SGMFTM | Chain by fee term code | Number of months the fee covers |
| MENUCTL | Open + chain + close at start-up | Screen header control record (failure untested) |
| SWS549RPO | Write (printer file) | Header, school break, detail and footer rows |

### 12.2 Keys and ordering (definitions staged except SFCMST/SFCSTR)

- SGMWSD key order: Schedule Month (6), School ID (3), School Number (3), Course Unit Code (8), Schedule Date (8), Start Time (4). The month-bounded read-equal scan relies on this key order.
- TBLSTR key: Store Number. SGMCCU key: Course Unit. SGMCCT key: Course Number. SGMFTM key: Fee Term Code.
- SFCMST / SFCSTR definitions are not staged; their key shapes (franchise ID; franchise ID + school number) are inferred from the chain key lists used in SWS549.RPG: Unable to determine from source code for anything beyond these usages.

### 12.3 Field usage (from the staged definitions)

- SGMWSD: Schedule Month (scan key), School ID (franchise filter, Yamaha test), School Number (school filter), Course Unit (master chain), Schedule Date (printed date), Schedule Day (printed day name), Course Fee (fee base), GST Rate (GST computation), School Type (name-resolution branch), Record Status (status filter). The remaining schedule fields (times, web dates, class number, audit fields) are read with the record but their print placement cannot be determined from source code.
- TBLSTR: Store Name (resolved school name).
- SGMCCU: Description (course name column value), Short Name, Course Number.
- SGMCCT: Course Short Name, Fee Term Code.
- SGMFTM: No. Of Month Charge (months multiplier), description fields unused by this module.

### 12.4 ERD (Business View)

> **Figure 4 -- Web New Schedule Data Model**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE {
        string ScheduleMonth PK "Schedule YYYYMM, print scan key"
        string SchoolId "Franchise value, 1 means Yamaha"
        string SchoolNumber "School or store number"
        string SchoolName "School name as held on the schedule"
        string CourseUnit "Course unit number"
        date ScheduleDate "Schedule date, internal YMD"
        string ScheduleDay "Day code 1 to 7"
        string StartTime "Schedule start time"
        string EndTime "Schedule end time"
        decimal CourseFee "Course fee"
        decimal GstRate "GST rate in percent"
        string SchoolType "School type flag"
        string RecordStatus "A active, C upload completed"
        date WebPublishDate "Web publish date"
        date WebRemoveDate "Web remove date"
        string CourseUnitCode "Course unit code"
        string ClassNumber "Class number"
    }
    STORE {
        string StoreNumber PK "Store number"
        string StoreName "Store name"
    }
    FRANCHISE {
        string FranchiseId PK "Franchise ID, definition not staged"
        string FranchiseDescription "Franchise description, inferred from usage"
    }
    FRANCHISE_STORE {
        string FranchiseId PK "Franchise ID, definition not staged"
        string StoreNumber "School number, definition not staged"
        string LocationDescription "Location name, inferred from usage"
    }
    COURSE_UNIT {
        string CourseUnit PK "Course unit number"
        string CourseNumber "Course number"
        string Description "Course unit description"
        string ShortName "Course unit short name"
    }
    COURSE {
        string CourseNumber PK "Course number"
        string CourseDescription "Course description"
        string CourseShortName "Course short name"
        string FeeTermCode "Fee term code"
    }
    FEE_TERM {
        string FeeTermCode PK "Fee term code"
        string FeeTermDescription "Fee term description"
        string StartingMonth "Starting month"
        string MonthsCharged "No. of month charge"
    }
    SCREEN_HEADER {
        string ControlRecord "Fixed screen header control record"
    }
    COURSE ||--o{ COURSE_UNIT : "contains course units"
    FEE_TERM ||--o{ COURSE : "prices courses"
    COURSE_UNIT ||--o{ WEB_SCHEDULE : "scheduled by course unit"
    FRANCHISE ||--o{ FRANCHISE_STORE : "has stores"
    WEB_SCHEDULE }o--|| FRANCHISE : "belongs to franchise"
    WEB_SCHEDULE }o--|| STORE : "Yamaha school name source"
    WEB_SCHEDULE }o--|| FRANCHISE_STORE : "franchise school name source"
```

## 13. Data Flow

| Step | Source | Destination | Content |
|---|---|---|---|
| 1 | Signed-on profile (RTVUSRPRF) | SGM580 | User profile for the authority check |
| 2 | SGM580 | SWS549CL -> SWS549 | School-user number (5-digit), cancel code 'OK' gate |
| 3 | User keystrokes | Screen fields | Month, franchise ID, school number, status filter |
| 4 | SGM526 (Cmd02) | Screen | Selected school number, user name |
| 5 | SFC667 (Cmd03) | Screen | Franchise ID, store number |
| 6 | TBLSTR / SFCMST / SFCSTR | Screen resolved-name areas | School/store name, franchise description |
| 7 | SGMWSD (month scan) | Print run | Candidate schedules of the entered month |
| 8 | SGMCCU / SGMCCT / SGMFTM | Print run | Course description, short names, months multiplier |
| 9 | Fee computation | Print run | GST amount, monthly amount, total amount |
| 10 | Print run | SWS549RPO | Header, school break, detail, footer rows |

## 14. User Interface Analysis

Screen: Print Web New Schedule Listing selection screen (green-screen title: "Print Web New Classes Listing"; constant program name "SWS549" in the corner), record SCRN1, mode: key entry / print prompt.

| Area | Field | Business meaning | Entry behaviour |
|---|---|---|---|
| Row 1-2 | Program name + heading | "SWS549" corner label; "Print Web New Classes Listing" heading | Output only |
| Row 1-2 | Date / Time | System date (edit word "  /  /    ") and time | Output only, highlighted |
| Row 7 | Web Upload Yr/Mth..: (hint "( YYYYMM )") | The web upload month to print | Numeric, 6 digits, blank-allowed; highlighted (reverse image / protected colour) when the month check fails |
| Row 9 | Franchise ID.......: | The franchise the school belongs to (1 = Yamaha) | Numeric, 3 digits, blank-allowed; highlighted when the franchise check fails |
| Row 9 | Franchise name (40) | Resolved franchise description | Output only, pink |
| Row 10 | School / Store ....: | The school/store to print | Numeric, 3 digits, blank-allowed; highlighted when the school check fails |
| Row 10 | School name (35) | Resolved school/store name | Output only, blue |
| Row 12 | Records Status.....: | Blank = all, A = active, C = upload completed | 1 alphabetic, blank-allowed; highlighted when the status check fails |
| Row 20 | Error line (60) | Red error message line | Output only, red |
| Row 21-23 | Command legends | Cmd 01 = Return; Cmd 02 = Srch YMS Store; Cmd 03 = Srch Franchise Store; Cmd 05 = Confirm Print | Output only |
| Header | Screen control fields | Standard header fields referenced from the MENUCTL control file | Output only |

Action keys: Cmd01 (F1) return; Cmd02 (F2) YMS store search; Cmd03 (F3) franchise store search; Cmd05 (F5) confirm print. The screen defines no Cmd04 key although the program contains a Cmd04 handler (section 23.2).

## 15. Reports

Report: the spooled Web New Schedule Listing produced by printer file SWS549RPO. The printer file definition is not staged: the exact column layout, page dimensions, header/footer text and spooling behaviour cannot be determined from source code. What the staged program supplies is:

| Report element | Written when | Values supplied by the program |
|---|---|---|
| Page header | First record, and after every page overflow | (Layout defined in the unstaged PRTF; the program re-issues the header write on overflow) |
| School break heading | First record and every school-number change | School name: store-master store name (school type 1) or franchise-store location description |
| Detail row | Every printed schedule | Sequence number (per printed row); schedule date (DMY form); day name (MONDAY..SUNDAY from the day code); course description; course unit short name; course short name; course fee; GST amount; monthly amount (fee + GST); months figure; total amount (monthly amount x months) |
| Footer | Once after the last record | (Layout defined in the unstaged PRTF) |

The status display mapping (ACTIVE / UPLOADED / ALL) is computed by the program; where it appears on the printout cannot be determined from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Where staged |
|---|---|---|---|---|
| SWS549CL.CLP | RTVUSRPRF (system) | RTNUSRPRF(ASUSR) | Retrieve signed-on user profile | System command |
| SWS549CL.CLP | SGM580 | 'SCH', ASUSR, min level 1, IN nbr (out), user level (out), PRGNM='SWS549', CANCOD (in/out), store number (in/out), special level (in/out) | School-user authority check | Available (SCSRC; also staged in _SUBPROGRAMS) |
| SWS549CL.CLP | SWS549 | IN nbr | Run the print program with the school-user number | This module |
| SWS549.RPG | DATE10 | SCDATE | System date with century | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| SWS549.RPG | DAT507 | date in/out, DMY->YMD (init) and YMD->DMY (per record) | Date format conversion | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| SWS549.RPG | SGM526 | IN nbr (user), OUT name (50), school (in/out), school number (30) | Cmd02 authorised school search | Available (SCSRC per master inventory; local copy is a stub) |
| SWS549.RPG | SFC667 | Franchise ID, store number (30) | Cmd03 franchise store enquiry | Available (SCSRC; staged in its own module folder) |
| SWS549.RPG | SWS551 | IN nbr, month value | Cmd04 schedule enquiry (orphaned handler) | Not found |
| SWS580.RPG (S710) | SWS549 | User number (INUSR#) | Reverse interface: sibling enquiry Cmd05 prints via this program | This module |

### 16.2 Display Files

| File | Record | Use |
|---|---|---|
| SWS549FM | SCRN1 | The selection screen (all fields, legends, error line) |
| MENUCTL (file, referenced fields) | Control record fields | Screen header control fields referenced by SCRN1 (screen control counter and screen control field); the file itself is chained read-only at start-up |

## 17. Error Handling

- Message mechanism: a 60-character message table with 16 entries (entries 01-16), declared by a table specification and populated by literal lines at the end of the source; messages are moved into the 60-character screen error line by entry number.
- Error presentation: the red error line shows the message; the offending field is highlighted (reverse image / protected colour) via its field-level error indicator; indicators 21-26 are reset to off at the start of every screen round and the error line is cleared.
- Authority failure: silent -- the CLP jumps to its end label without any message when SGM580 does not return 'OK'.
- Master lookup failures during the print run: display values stay blank (course unit short name, course short name); the months figure is NOT reset (stale-value defect, section 23.3).
- Break-heading name resolution: a store/franchise-store miss leaves the name blank; the miss indicators are not tested further.
- MENUCTL start-up chain: the not-found indicator is never tested -- a missing control record is silently ignored.
- Dead messages: entry 02 ("School must not be blank !") and entry 04 ("You're not authorised to this school records !") are never referenced by any active line.

## 18. Security

- Entry gate: SGM580 school-user authority check, group 'SCH', signed-on user profile, minimum access level 1, program name 'SWS549' (own name -- no family quirk); the print program is called only when the cancel code is 'OK', receiving the school-user number returned by SGM580.
- The print program itself performs NO authority check: it trusts the controller. It validates that the franchise and school exist, but never that the user is authorised for them; message 04 for that purpose is dead code.
- Sibling entry path: SWS580 (S710) Cmd05 calls SWS549 directly (RPG, no CLP) with the user number -- this bypasses the SGM580 gate entirely; that path's authorisation is enforced by SWS580's own entry (no CLP wrapper -- see the S710 documents).
- IBM i object authority on the program and file objects applies in addition (standard platform behaviour).
- No passwords or plain-text secrets appear in any staged source of this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu option S712] --> CLP[SWS549CL controller]
    CLP --> RTV[RTVUSRPRF system command]
    CLP --> SGM580[SGM580 authority check]
    SGM580 -- cancel code OK --> SWS549[SWS549 print program]
    SWS580 -- cancel code not OK --> SILENT[Silent end without printing]
    SWS549 --> DATE10[DATE10 system date]
    SWS549 --> DAT507[DAT507 date conversion]
    SWS549 --> SGM526[SGM526 Cmd02 YMS store search]
    SWS549 --> SFC667[SFC667 Cmd03 franchise store search]
    SWS549 --> SWS551[SWS551 Cmd04 orphan handler]
    SWS580[SWS580 sibling module S710] -- Cmd05 direct call --> SWS549
```

| Level | Program | Role |
|---|---|---|
| 0 | SWS549CL | Controller (authority gate) |
| 1 | SGM580 | Authority utility (Available, SCSRC) |
| 1 | SWS549 | Print program |
| 2 | DATE10, DAT507 | Date utilities (Available, CTLSRC) |
| 2 | SGM526 | YMS store search (Available, SCSRC; local stub) |
| 2 | SFC667 | Franchise store enquiry (Available, SCSRC) |
| 2 | SWS551 | Schedule enquiry (Not found; orphaned handler) |
| reverse | SWS580 (S710) | Calls SWS549 directly from its Cmd05 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SWS549[SWS549 print program] --> FM[SWS549FM selection screen]
    SWS549 --> MUCTL[MENUCTL screen header control file]
    SWS549 --> WSD[SGMWSD web class schedule file]
    SWS549 --> STR[TBLSTR store master]
    SWS549 --> FMST[SFCMST franchise master]
    SWS549 --> FSSTR[SFCSTR franchise store master]
    SWS549 --> CCU[SGMCCU course unit master]
    SWS549 --> CCT[SGMCCT course master]
    SWS549 --> FTM[SGMFTM fee term master]
    SWS549 --> RPO[SWS549RPO printer file]
    SWS549 --> D10[DATE10]
    SWS549 --> D507[DAT507]
    SWS549 --> G526[SGM526]
    SWS549 --> FC667[SFC667]
    SWS549 --> S551[SWS551 not staged]
    CLP[SWS549CL controller] --> G580[SGM580]
    CLP --> SWS549
```

## 21. Logical Architecture

| Layer | Component | Responsibility |
|---|---|---|
| Controller | SWS549CL | Authentication/authorisation gate; parameter hand-off |
| Presentation | SWS549FM SCRN1 | Filter entry, resolved names, error line, command legends |
| Application | SWS549 main + INIT/OVRFLW/PRTDTA/GETSCH/GETFRC | Command dispatch, validation, scan, enrichment, fee math, report writes |
| Shared services | SGM580, DATE10, DAT507, SGM526, SFC667, SWS551 | Authority, dates, store/franchise/schedule searches |
| Data | SGMWSD, TBLSTR, SFCMST, SFCSTR, SGMCCU, SGMCCT, SGMFTM, MENUCTL | Read-only business data |
| Output | SWS549RPO | Spooled Web New Schedule Listing |

## 22. Diagram Index

| Figure | File name | Location |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Sections 5.2 and 9A (embedded wiki section 5) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | Section 19 |
| Figure 4 -- Web New Schedule Data Model | diagrams/fig4_erd.jpg | Sections 12.4 and 9A (embedded ERD) |

## 23. Technical Observations

### 23.1 Code Complexity

381 fixed-format lines, one screen record, one read-equal scan loop; no subfiles, no multi-member files, no dynamic SQL. The most complex block is the record filter inside PRTDTA (lines 244-255), a nested IF/ELSE structure whose combined condition (franchise zero AND school zero) is unreachable after validation (both values are guaranteed non-zero), so in practice every record must match both the franchise and the school. The validation chain (lines 99-175) is a straight sequence of test-and-bail blocks.

### 23.2 Notable Patterns

- Command-key idiom (family convention): the program tests the command-key indicators KA (Cmd01, Return), KB (Cmd02, YMS store search), KC (Cmd03, franchise store search), KD (Cmd04, enquiry handler) and KE (Cmd05, confirm print), corroborated by the screen legends and the CF01/CF02/CF03/CF05 keywords -- the same idiom documented for sibling modules S710/S711. The display file defines NO CF04 key and the screen shows no Cmd04 legend, yet the KD handler calls SWS551: an orphaned path whose keyboard reachability cannot be determined from source code.
- Cmd03 fall-through: the KC (Cmd03) block ends without a GOTO back to the screen (line 89 ENDDO, then straight into the KD/validation blocks), so a franchise store search proceeds directly into validation and printing with the current screen values. Cmd02, by contrast, redisplays (line 67).
- Message table: E-spec table ERR (16 entries x 60 chars) populated by literal lines at the end of the source; messages selected by entry number. Entries 13 ("All Schools") and 14 ("UPLOADED") are display values, not errors; entries 02 and 04 are dead.
- Fee math idiom: GST rate percentage divided by 100 (half-adjusted), multiplied by the fee; months multiplier from the fee term chain; identical pattern documented in sibling S710 (including the stale-multiplier defect).
- Page overflow: indicator 01 tested in OVRFLW; header rewrite + line-counter reset; source comment "Max 30 line". The indicator's setter lives in the unstaged PRTF definition.

### 23.3 Missing Documentation

- No D-spec (definition) section exists in the staged RPG: working fields (error line, resolved names, day name, months figure, fee accumulators) are referenced by name only; their sizes/types are not declared in the staged source (family-wide style, also in SGM580 and SWS580).
- Printer file SWS549RPO, franchise masters SFCMST/SFCSTR and program SWS551 are not staged: Unable to determine from source code for their layouts and behaviour.
- No job description, printer customising object or menu documentation is staged.

### 23.4 Commented-out / removed code

Column-7 audit ground truth: 381 lines, 91 lines with column 7 '*', 0 lines with column 7 '-'. There is therefore NO commented-out code in this program. Dead ACTIVE code (all verified against column 7):

| Item | Lines | Status |
|---|---|---|
| KEYSTR key list (user number + school) | 35-37 | Defined, never referenced -- dead |
| FETCHR key list (user number + school) | 39-41 | Defined, never referenced -- dead |
| USERID field (signed-on user id, SDS positions 254-263) | 27 | Defined, never referenced -- dead |
| Indicator 35 reset | 32 | Reset once at start-up; no active line ever sets or tests indicator 35 |
| Message entries 02 and 04 | 367, 369 | Defined in the message table; referenced by no active line |
| Duplicate SFCMST chain | 112 and 137 | The franchise master is chained twice for non-Yamaha franchise IDs -- redundant |
| Corrupted high bytes (0x9A) in the sequence area | 58 lines | Staging artefact; every affected line is a comment line (column 7 '*'), no business meaning |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Availability |
|---|---|---|
| SGMWSD | Web class schedule (printed population) | Available (definition staged in _SUBPROGRAMS) |
| TBLSTR | Store master -- Yamaha school names | Available (MMSRC; definition staged in _SUBPROGRAMS) |
| SFCMST | Franchise master -- franchise descriptions | Not found |
| SFCSTR | Franchise store master -- store location names | Not found |
| SGMCCU | Course unit master | Available (definition staged in _SUBPROGRAMS) |
| SGMCCT | Course master | Available (definition staged in _SUBPROGRAMS) |
| SGMFTM | Fee term master -- months multiplier | Available (definition staged in _SUBPROGRAMS) |
| MENUCTL | Screen header control record | Available (CTLSRC; definition staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check (called by the CLP) | Available (SCSRC; also staged in _SUBPROGRAMS) |
| SGM526 | Authorised school number search (Cmd02) | Available (SCSRC per master inventory; local staged copy is a stub) |
| SFC667 | Franchise/school enquiry (Cmd03) | Available (SCSRC; staged in its own module folder) |
| SWS551 | Schedule enquiry (Cmd04 orphan handler) | Not found |
| DATE10 | System date with century | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| SWS549CL | CLP controller (this module) | Available (this module's staged folder) |
| SWS549 | Print program (this module) | Available (this module's staged folder) |

### A.3 Display Files

| File | Purpose | Availability |
|---|---|---|
| SWS549FM | Selection screen (SCRN1) | Available (this module's staged folder) |

### A.4 Printer Files

| File | Purpose | Availability |
|---|---|---|
| SWS549RPO | Spooled Web New Schedule Listing | Not found |

### A.5 Summary

| Category | Available | Not found |
|---|---|---|
| Database files | 6 (SGMWSD, TBLSTR, SGMCCU, SGMCCT, SGMFTM, MENUCTL) | 2 (SFCMST, SFCSTR) |
| Programs | 6 (SGM580, SGM526, SFC667, DATE10, DAT507 + the module's own SWS549CL/SWS549) | 1 (SWS551) |
| Display files | 1 (SWS549FM) | 0 |
| Printer files | 0 | 1 (SWS549RPO) |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SWS549CL.CLP | 32 | 01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549CL.CLP |
| SWS549.RPG | 381 | 01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549.RPG |
| SWS549FM.DSPF | 82 | 01_SOURCE_FILE\SWS549CL_Print_Web_New_Schedule_Listing\SWS549FM.DSPF |
| SGMWSD.pf | 30 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf |
| TBLSTR.pf | -- | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| SGMCCU.pf | 19 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf |
| SGMCCT.pf | 24 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf |
| SGMFTM.pf | 14 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMFTM.pf |
| MENUCTL.pf | -- | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SGM580.rpg | 149 | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg |

Full text of every member is in the staged source folders listed above; this document does not reproduce source listings.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 functional specification for SWS549 (S No 712), built from the staged SWS549CL.CLP + SWS549.RPG + SWS549FM.DSPF and the companion definitions staged in _SUBPROGRAMS; sections 8/9/9A embed the full Business Rules Wiki, User Stories and ERD produced with this document; built per S401_S450_DOC_BUILD_INSTRUCTIONS.md (shared standard) and S601_S765_DOC_BUILD_INSTRUCTIONS.md (batch rules) |

## Appendix D: Program Call Matrix

### SWS549CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School-user authority check (group SCH, min level 1, program SWS549) | Available (SCSRC; also staged in _SUBPROGRAMS) |
| SWS549 | Run the print program with the school-user number (only when CANCOD = 'OK') | This module |

### SWS549.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century (INIT) | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| DAT507 | Date conversion DMY->YMD (INIT) and YMD->DMY (per printed record) | Available (CTLSRC; also staged in _SUBPROGRAMS) |
| SGM526 | Cmd02 authorised YMS store search | Available (SCSRC per master inventory; local staged copy is a stub) |
| SFC667 | Cmd03 franchise store enquiry | Available (SCSRC; staged in its own module folder) |
| SWS551 | Cmd04 schedule enquiry (orphaned handler -- no screen key defined) | Not found |

### Reverse interface (caller outside this module)

| CALL target | Purpose | Where staged |
|---|---|---|
| SWS549 | SWS580 (S710) Cmd05 calls this print program directly with the user number -- no CLP, no SGM580 gate on that path | This module |

---

*End of Functional Specification -- Print Web New Schedule Listing (SWS549, S No 712)*
