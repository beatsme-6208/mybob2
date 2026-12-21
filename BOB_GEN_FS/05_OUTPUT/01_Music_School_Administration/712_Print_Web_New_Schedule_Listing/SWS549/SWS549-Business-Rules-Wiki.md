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
