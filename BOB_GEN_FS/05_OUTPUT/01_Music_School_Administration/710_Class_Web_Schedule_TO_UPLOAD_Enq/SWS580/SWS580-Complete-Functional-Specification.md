# SWS580 -- Class Web Schedule TO UPLOAD Enq
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A (Embedded ERD) and Section 12.4 |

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

---

## 1. Executive Summary

The Class Web Schedule TO UPLOAD Enquiry module (S No 710) is a read-only
interactive subfile enquiry over school class web schedules that are still waiting
to be uploaded to the web schedule system ("TO UPLOAD"). The Music School
Administration menu offers the option "Class Web Schedule TO UPLOAD Enq" and calls
the RPG program SWS580 directly -- no CLP controller is staged for this module
(batch rule 10.4); access is enforced by the calling menu and IBM i object
authority, and controller behaviour cannot be determined from source code.

The user searches by one school number or one franchise id, together with a
mandatory "Remove Date >=" lower bound that is prefilled with today's system date,
and may narrow the search with optional course, class type and day-of-week
filters. Matching schedules are listed in a 12-row subfile showing school name,
course unit, class number, start date, day code, start time, total course fee
including GST, months covered, publish date and remove date. A listed row can be
marked 'I' to open the schedule detail through the detail program SWS552, and
Cmd 05 hands the enquiry to the web new schedule print program SWS549.

The module is the "to upload" counterpart in the SWS5xx web-schedule family
(sibling S709 School Web Course Enquiry; sibling S711 UPLOADED Web Class Schedule
Enq; the Cmd 05 print target SWS549 is documented under S712). This module updates
no file and submits no batch job.

The "to upload" population itself is decided inside the schedule file and its
access path, which are not staged: which records the schedule file classifies as
"to upload" cannot be determined from source code; the program lists what the file
returns for the search criteria.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SWS580.RPG | RPG OPM | 461 (118 lines commented, column 7 '*'; 0 lines column 7 '-'; 17 lines with stray characters at column 7 or short of column 7 -- all treated as ACTIVE) | 01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq |
| SWS580FM.DSPF | DDS display file | 145 | 01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq |
| (no CLP) | CLP controller | -- | Not staged -- the menu calls SWS580 directly (rule 10.4) |

No companion JQ, PRTF or LF members are staged for this module. No batch job is
submitted anywhere in the staged source (no SBMJOB, no SBMPGM).

### 1.2 Scope

In scope: everything the two staged files do, end to end. Out of scope / not
provable: controller behaviour (no CLP staged); the behaviour of SWS552 (detail
viewer, not staged); the complete key layout, field list and "to upload"
classification of the schedule file (definition not staged); the franchise/school
master (definition not staged); the school authority physical file (only its
logical is staged); the VAT/GST rate table (read by the shared utility GETGST);
the exact menu option number (not present in the staged source). Where a behaviour
cannot be proven from the staged source, this document states exactly: "Unable to
determine from source code."

## 2. Program Overview

### 2.1 Controller: none staged (rule 10.4)

No CLP controller is staged for this module. The Music School Administration menu
calls SWS580 directly, with no parameter list (the program declares no *ENTRY
parameter list). There is no SGM580 or GETUSR authorisation call anywhere in the
staged entry point, and no in-RPG sign-on check. Access is enforced by the calling
menu and IBM i object authority. Any controller behaviour (pre-authorisation, job
setup, date overrides) cannot be determined from source code.

### 2.2 SWS580 (RPG OPM, 461 lines)

The interactive enquiry program. At start-up it chains the screen header control
record (failure not tested), resolves the signed-on user profile to a user number
via the user profile file, looks up the user's school authority record and prefills
the school filter when found, resolves the GST code from system options question
7503, fetches the system date (DATGET, DATCHG, DATE10) and prefills "Remove Date
>=" with today. It then loads the first page of the schedule list (subroutines
NEWOPT / LDSFLE) and runs a main input loop: clear error state, handle Cmd 01
(Return exit), validate the search (school and franchise mutually exclusive; school
or franchise must exist in its master; remove date present, valid DDMMYYYY via
SGM525, within year range via DAT506), handle Cmd 05 (call print program SWS549
with the user number), reload the list when search fields changed, then scan the
loaded subfile rows for selections ('I' calls detail program SWS552; any other
mark raises an error). Two subroutines (NEWOPT = reload; LDSFLE = load rows with
filters, authority check, master enrichment, day-code and fee/GST calculation) plus
helper GETDAY (calendar day-of-week) hold the loading logic. A four-entry message
table sits at the end of the source; entry 04 ("Please enter valid remove date.")
is never referenced (dead -- section 23.3).

### 2.3 SWS580FM (DDS display file, 145 lines)

Three record formats. SCRN1 is the subfile control (search screen): constant titles
"School Class Web Schedule" / "TO UPLOAD" (blinking) / "Enq", program name SWS580,
date and time header (referred from the screen header control record), the
"YMS Sch/Franchise:" school and franchise inputs with the resolved-name output
field, the "Remove Date >=" required input (today prefilled by the program), the
Course / Class Type / Day filter inputs, and the subfile control section (SFLSIZ 13,
SFLPAG 12, KEEP, BLINK, OVERLAY, CHANGE(02), CF01, CF05). SCRN2 is the subfile
row: selection marker (check-validated), school/franchise name, course unit, class
number, start date (pink), day code (blue), start time, total fee (red, edit code
3), months (yellow), publish date, remove date (blue), plus hidden working fields.
SCRN3 is the command key legend ("Cmd 01 = Return", "I = View Detail",
"Cmd 05 = Prt Schedule") and the red error line. The file carries the file-level
PRINT attribute (a family convention); the program contains no print processing.

## 3. Functional Specification

### 3.1 Start-up and screen presentation

1. Read the screen header control record (chain failure not tested; the program
   continues).
2. Resolve the signed-on user profile to a user number; when the profile has no
   entry, the user number is set to 0.
3. Look up the user's school authority record (user number + authority flag 'Y');
   when found, prefill the school filter with the school reference from that
   record.
4. Resolve the GST code from system options question 7503 (blank when absent).
5. Fetch the system date, convert to internal form, and prefill "Remove Date >= "
   with today.
6. Load the first page of the list and display the search screen.

### 3.2 Search validation

- Both school number and franchise id entered: error message 03, both fields
  highlighted, redisplay (search not run).
- School number only: chained against the school master; found shows the school
  name beside the filters; not found shows message 02 and highlights both ID
  fields.
- Franchise id only: chained against the franchise/school master (with the fixed
  secondary key value 100); found shows the location code; not found shows message
  02.
- Both ID fields blank: the resolved-name field is cleared and the search covers
  all schedules.
- Remove date: blank raises message 03 (defect -- message 04 exists for this case
  but is never displayed, section 23.3); the format is checked by the shared
  date-format validator (invalid raises message 03, same defect); the year range is
  checked by the shared year-range utility (its own error text is shown).

### 3.3 List loading (NEWOPT / LDSFLE)

When the list (re)loads: the subfile is cleared, the schedule file is positioned at
its high-values end and read sequentially in remove-date order. Reading stops at the
first schedule whose remove date is earlier than the searched date (the file is
ordered by remove date; the filter therefore lists schedules with remove date on or
after the search date). Per record:

- franchise filter: skip when the schedule's school id differs from the franchise
  id;
- school filter: skip when the schedule's school number differs from the filter;
- master enrichment: class type from the course unit master, course short name from
  the course master, months covered from the fee term master -- each copied on the
  found branch of the nested lookups; blanks otherwise;
- optional course / class type / day filters: skip non-matching schedules (the day
  code is computed from the start date via the inventory calendar, subroutine
  GETDAY);
- authority: only when a school filter is entered, the shared school-access utility
  SGM527 is called for the signed-on user and the schedule's school; schedules at
  schools the user is not authorised for are skipped (hidden);
- school name: school short name from the school master when the schedule's school
  id is 1, otherwise location name from the franchise/school master;
- dates: start, publish and remove dates converted to day/month/year display form;
- fee: total fee = course fee plus GST (rate looked up for the configured GST code
  at the system date; no GST when no valid rate) times the months figure from the
  fee term master;

the row is written to the subfile and the loop reads the next record. The first row
written also marks the list as non-empty.

### 3.4 Row actions and command keys

- Blank marker: the row is ignored.
- 'I': the detail program SWS552 is called with the row's month, school id, school
  number, course unit, start date and start time; the marker is cleared and the
  screen redisplays. What SWS552 shows cannot be determined from source code.
- Any other character: message 01 ("Please select by 'I' only !"), the selection
  column is highlighted, the subfile is repositioned to the offending row and the
  screen redisplays.
- Cmd 01 (F1, Return): ends the module and returns to the menu.
- Cmd 05 (F5): calls the print program SWS549 with the current user number only;
  after it finishes the enquiry redisplays. Validation runs before the command is
  handled, so an invalid search shows its error instead of printing.
- Search fields changed (CHANGE(02)): the list is cleared and reloaded under the
  new criteria before the screen redisplays.

### 3.5 Exit paths

- Cmd 01 (F1, Return): ends the module at any time (house idiom; section 23.2).
- After the detail enquiry (I) or the print program (Cmd 05): the module does not
  end; it redisplays the search screen.

## 4. Logical Application Structure

The program is one interactive RPG with a GOTO-driven main loop and three
subroutines:

- Entry (no parameter list -- the menu calls the program directly): screen header
  chain, user resolution, authority prefill, GST code, system date, remove-date
  prefill, first list load, then the main loop.
- Main loop (START): write the legend, display the search screen, reset the error
  indicators and message, handle Cmd 01, validate the search inputs, handle Cmd 05,
  reload when criteria changed, then scan the subfile rows for selections; repeat.
- NEWOPT (reload): clear the subfile, reposition at the schedule file, invoke LDSFLE.
- LDSFLE (load rows): read loop with filters, authority check, enrichment, fee
  calculation and row write; GETDAY computes the day-of-week code via the inventory
  calendar.

Control passes upward only to the detail enquiry (I) and the print program (Cmd 05)
and back.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The Music School Administration menu option "Class Web Schedule TO UPLOAD Enq"
   calls SWS580 directly (no CLP staged).
2. SWS580 chains the screen header control record, resolves the signed-on profile
   to a user number, prefills the school filter from the user's authority record
   when found, resolves the GST code, fetches the system date and prefills the
   remove date with today.
3. The first page of the schedule list is loaded and the search screen is
   displayed.
4. On every user input the error indicators and message are reset, then:
   - Cmd 01 ends the module;
   - the search inputs are validated (mutual exclusion; school or franchise
     existence; remove date present, format, year range); failures show the
     message, highlight the fields and redisplay;
   - Cmd 05 calls the print program SWS549 with the user number;
   - changed search fields reload the list (step 3 loops back);
   - otherwise the loaded rows are scanned: an invalid marker errors; the first row
     marked 'I' is handed to the detail program SWS552, the marker is cleared and
     the screen redisplays; blank rows are skipped.
5. After the detail enquiry, the print program or the row scan, the loop repeats at
   step 4.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Class Web Schedule TO UPLOAD Enq] --> B[Call SWS580 directly - no CLP staged]
    B --> C[Load header control and resolve user number, prefill school filter when authority record found]
    C --> D[Resolve GST code, fetch system date, prefill remove date with today]
    D --> E[Load first page of schedule list]
    E --> F[Show search screen with list]
    F --> G{User action}
    G -- Cmd 01 Return --> H[End module, return to menu]
    G -- Enter --> V{Validate: one ID only, ID exists, remove date present and valid}
    V -- invalid --> F
    V -- valid --> J{Cmd 05 pressed}
    J -- yes --> K[Call print program SWS549 with user number]
    K --> L{Search fields changed}
    J -- no --> L
    L -- yes --> N[Clear subfile and reload list with new criteria]
    N --> E
    L -- no --> O{List empty}
    O -- yes --> F
    O -- no --> P{Scan selection marks}
    P -- mark other than I --> Q[Message select by I only and redisplay]
    Q --> F
    P -- first row marked I --> R[Call detail program SWS552 with row data]
    R --> S[Clear mark and redisplay]
    S --> F
    P -- no marks --> F
```

## 6. Decision Logic

| # | Decision | Condition | True Path | False Path |
|---|---|---|---|---|
| D1 | Both IDs entered? | School number and franchise id both non-zero | Error message 03; highlight both ID fields; redisplay | Continue |
| D2 | School-only search | School number entered, franchise blank | Chain the school master: found shows the school name; not found shows message 02 | Continue to the franchise branch |
| D3 | Franchise-only search | Franchise id entered, school blank | Chain the franchise/school master: found shows the location code; not found shows message 02 | Continue |
| D4 | Remove date checks | Blank / invalid format / out-of-range year | Message 03 on blank or invalid format (message 04 dead -- section 23.3); the year-range utility shows its own text; redisplay | Continue |
| D5 | Cmd 01 pressed | Cmd 01 indicator on | End the module, return to menu | Continue |
| D6 | Cmd 05 pressed | Cmd 05 indicator on | Call SWS549 with the user number; continue | Continue |
| D7 | Search criteria changed? | Change indicator on (Enter after edit) | Reload the list, redisplay | Continue to row selection |
| D8 | List empty? | No-row-written flag off | Skip selection processing, redisplay | Scan the rows |
| D9 | Row marker value | blank / I / other | skip / call SWS552, clear mark, redisplay / error message 01, highlight, reposition, redisplay | -- |
| D10 | Remove-date window (per record) | Schedule remove date earlier than the search date | Stop the load (end of list) | Apply the record filters |
| D11 | Franchise / school filter (per record) | Filter set and record differs | Skip the record | Apply the further filters |
| D12 | Course / class type / day filter (per record) | Filter set and record differs | Skip the record | Continue |
| D13 | Authority (per record) | School filter entered and the authority utility returns not-OK | Skip the record (hidden) | Continue |
| D14 | End of file reached? | Read reached end of the schedule file | Finish the loader | Read next record |

## 7. State Transitions

| State | Meaning | Entering Event |
|---|---|---|
| S0 Menu | Module not running | -- (menu shows the option) |
| S1 Initial display | List loaded with today's remove date and prefilled school filter | Menu call (no CLP; access via menu + object authority) |
| S2 Error display | Red message line shown, offending field(s) highlighted | Validation failure (D1, D2-not-found, D3-not-found, D4) or bad marker (D9-other) |
| S3 Reloaded list | List reloaded with new criteria | Criteria change accepted (D7) |
| S4 Detail enquiry | SWS552 running (behaviour not staged) | Row marked I (D9) |
| S5 Print hand-off | SWS549 running (documented under S712) | Cmd 05 (D6) |
| S6 Exit | Module ended, back to menu | Cmd 01 |

Transitions: S0 -> S1 (menu call); S1 -> S2 (invalid input); S2 -> S3 (correction,
valid); S1/S3 -> S4 (I selection); S4 -> S3 (detail enquiry returns, marker
cleared); S1/S3 -> S5 (Cmd 05); S5 -> S1/S3 (print program returns); S1/S2/S3/S4/S5
-> S6 (Cmd 01). No data is written in any state.

## 8. Business Rules (embedded full Business Rules Wiki)

# Class Web Schedule TO UPLOAD Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the "Class Web Schedule TO UPLOAD Enq" module (S No 710, primary program SWS580) of the Yamaha Music (Asia) Music School Administration System. It is written in Business View v2 style: the menu name is used as the title, and the text stays in plain business language -- no RPG field names, indicator numbers or opcode names appear in the prose. Source evidence lines may cite file and line references.

Source basis (all staged locally, no AS/400 connection used):

- `01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580.RPG` -- 461 lines; column-7 audit ground truth: 118 comment lines, 0 commented-out code lines. A change marker in the sequence-number area with a blank column 7 marks ACTIVE code.
- `01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580FM.DSPF` -- display file (search/control screen, result subfile, command/error overlay).
- No CLP controller is staged for this module. The menu calls the RPG program directly; per the batch rule for no-CLP-wrapper modules, the CLP/controller behaviour is "Unable to determine from source code" and access is enforced by the calling menu and IBM i object authority.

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

This module is an online, read-only enquiry over school class web schedules that are still waiting to be uploaded to the web schedule system ("TO UPLOAD"). The user searches by school or by franchise, together with a "Remove Date >=" lower bound (prefilled with today's date), and may narrow the search further by course, class type and day of week. Matching schedules are listed in a scrollable subfile (12 rows per page) showing school name, course unit, class number, start date, day code, start time, total course fee including GST, number of months the fee covers, publish date and remove date. A listed row can be marked with 'I' to open the schedule detail through a detail program, and Cmd05 hands the enquiry to the web-new-schedule print program.

The "TO UPLOAD" scope itself is decided inside the schedule file (SGMWSDL5) and its access path, which are not staged: Unable to determine from source code which records the schedule file classifies as "to upload". The program simply lists what the file returns for the search criteria. (The paired menu option "UPLOADED Web Class Schedule Enq", S No 711 / SWS581, covers the complementary population; it is documented separately.)

| Program | Type | Purpose |
|---|---|---|
| SWS580 | RPG (OPM, fixed format) | Interactive enquiry: start-up defaults, search validation, schedule list building, fee and day enrichment, row-selection handling, print hand-off |
| SWS580FM | Display file (DDS) | Search/control screen (SCRN1), result subfile (SCRN2), command-hint/error overlay (SCRN3) |
| (none) | CLP controller | No CLP staged -- the menu calls SWS580 directly (rule 10.4) |

Program header facts: created 04/12/2023 by Janice Tay, noted "School Class Web Schedule To Upload Enq (NEW)". The display file carries a maintenance stamp of 30 May 2024; the change markers in the RPG sequence area (30054) correspond to that 30 May 2024 change, which blanked/removed the end-time handling and re-sourced the course unit, class number and class type columns from the schedule record.

## 2. How to Access This Module

The module is offered as menu option "Class Web Schedule TO UPLOAD Enq" (S No 710) in the Music School Administration menu (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710). The staged source contains NO CLP wrapper: the menu calls SWS580 directly. No SGM580/GETUSR authorisation call exists in the staged entry point, and there is no in-RPG sign-on check; access is enforced by the calling menu and IBM i object authority. Any controller behaviour (pre-authorisation, job setup, date overrides) cannot be determined from source code because no CLP is staged.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710) | (option number not confirmed from source) | SWS580 (direct RPG call; no CLP staged) |

Green-screen title: the screen shows the constant title "School Class Web Schedule" with the yellow blinking indicator "TO UPLOAD" and "Enq", plus the system date and time in the header, and the constant program name "SWS580" in the corner.

## 3. User Stories

Short list (titles only) -- full stories with acceptance criteria are in `SWS580-User-Stories.md`:

1. US-001 | Open the Enquiry with Today's Defaults
2. US-002 | Search Schedules by School or Franchise and Remove Date
3. US-003 | Narrow the List with Course, Class Type and Day Filters
4. US-004 | Review Fee, Day and Date Details for Each Listed Schedule
5. US-005 | View the Detail of One Listed Schedule
6. US-006 | Print the Web New Schedule Listing from the Enquiry
7. US-007 | Get Clear Feedback When a Search Is Rejected

## 4. Business Rules

### BR-001: The module is read-only
The enquiry never writes to any business file. It reads the schedule file and the master files, and updates only the display subfile and screen fields.
Source: SWS580.RPG -- the program contains no write/update/delete operation against any file; all file access is read or chain, and all other writes are display writes.

### BR-002: Start-up defaults
At start-up the program: (i) reads the standard screen header control record (a chain failure is not tested -- the program continues regardless); (ii) resolves the signed-on user profile to a user number via the user profile file (user number 0 when the profile has no entry); (iii) looks up the user's school authority record (user number combined with authority flag 'Y') and, when found, prefills the school filter with the school number held in that record; (iv) resolves the GST code from system options question 7503 (blank when the option is absent); (v) fetches the system date and prefills "Remove Date >=" with today; (vi) converts the prefilled date to internal form and loads the first page of the list. The business meaning of the authority record beyond the prefill cannot be fully determined from source code (the underlying physical file definition is not staged).
Source: SWS580.RPG lines 71-116 (MENUCTL, MENUPRF, SCHUALL1 and OPTIONS chains; DATGET, DATCHG, DATE10 and DAT507 calls; remove-date prefill from the system date).

### BR-003: School and franchise filters are mutually exclusive
- Both empty: the search covers all schedules (subject to BR-005). The resolved-name field is cleared.
- School number only: the school number is resolved against the school master and the resolved school name is displayed beside the filters. An unknown school number raises message 02.
- Franchise id only: the franchise id is resolved against the franchise/school master (addressed together with a fixed secondary key value of 100) and the resolved location code is displayed. An unknown franchise raises message 02.
- Both entered: the search is not run and message 03 is shown ("Please enter Franise ID or school#.").
Source: SWS580.RPG lines 130-166 (validation blocks); SWS580FM.DSPF row 4 labels "YMS Sch/Franchise:" with school field, separator and franchise field.

### BR-004: Remove date is mandatory and must be valid
The remove date must be entered (it is prefilled with today at start-up). A blank remove date raises message 03 on screen -- note that message 04 ("Please enter valid remove date.") exists in the program's message list but is never displayed for this or any other case (source defect, see Known Gaps). The date format is checked by the shared date-format validator (a real DDMMYYYY date is required; an invalid date raises message 03 on screen, again instead of message 04). The year must fall inside the range allowed by system options; the shared year-range validator returns its own error text, which is shown on the error line.
Source: SWS580.RPG lines 168-199 (blank check, SGM525 format check, DAT506 year-range check); message list at lines 458-461.

### BR-005: Only schedules with remove date on or after the search date are listed
The schedule file is read in remove-date order from the top. Reading stops at the first schedule whose remove date is earlier than the searched remove date. Because the remove date is prefilled with today, the default view shows the schedules that have not yet been removed -- the "to upload" population.
Source: SWS580.RPG lines 288-294 (scan stops when the schedule remove date is less than the searched date).

### BR-006: Franchise filter restricts to the franchise
When a franchise id is entered, only schedules carrying that franchise id are listed; all others are skipped.
Source: SWS580.RPG lines 296-300.

### BR-007: School filter restricts to the school
When a school number is entered, only schedules at that school are listed; all others are skipped.
Source: SWS580.RPG lines 302-306.

### BR-008: School-authority check applies only when a school filter is used
When a school filter is entered, every candidate schedule is checked with the shared school-access authority utility (SGM527) for the signed-on user against the schedule's school; schedules at schools the user is not authorised for are skipped (hidden). When only a franchise filter -- or no filter at all -- is used, this per-school check is NOT applied, so rows for schools outside the user's authority can be listed (see Security and Known Gaps).
Source: SWS580.RPG lines 346-356 (authority utility call gated on the school filter being non-zero).

### BR-009: Optional course, class type and day filters
- Course (up to 8 characters): matched against the course short name resolved for the schedule (from the course master when the master lookups succeed).
- Class type (single character): matched against the class type resolved from the course-unit master.
- Day (single character): matched against the calendar day-of-week code computed from the schedule's start date via the inventory calendar file.
A non-blank filter excludes non-matching schedules; a blank filter is ignored.
Source: SWS580.RPG lines 326-342 (filter comparisons) and lines 438-453 (day-code subroutine using the century and year-month-day key).

### BR-010: Row enrichment from masters
For each listed schedule: the class type is taken from the course-unit master when that master record exists; the course short name is taken from the course master when the nested lookup reaches it; the months figure is taken from the fee-term master when the nested lookup reaches it. The school name column shows the school short name for school-type entries (from the school master, when the schedule's school id is 1) or the location name for franchise entries (from the franchise/school master). When a master lookup fails, the corresponding display field stays blank.
Source: SWS580.RPG lines 308-324 (nested master lookups), lines 358-364 (school name resolution by schedule type).

### BR-011: Total fee = course fee plus GST, times months covered
The displayed total fee is the schedule's course fee increased by GST and multiplied by the number of months the fee covers. The GST rate is looked up (shared GST utility) for the configured GST code at the system date; when no valid rate exists, no GST is added. The GST rate is expressed as a percentage, divided by 100, applied to the course fee, and the result is multiplied by the months figure from the fee-term master ("No. Of Month Charge"). The months figure is also shown in its own column.
Source: SWS580.RPG lines 399-419 (GETGST call, rate divided by 100, fee times rate, fee plus increment, times months); SGMFTM.pf field description "No. Of Month Charge".

### BR-012: Row selection -- 'I' opens the detail
A listed row may be marked with 'I' to view the schedule detail. On Enter, the program scans the loaded rows; the first row marked 'I' is handed to the detail program (SWS552) with the row's month, school id, school number, course unit, start date and start time; the mark is then cleared and the screen redisplays. Any other character in the selection column raises message 01 ("Please select by 'I' only !"), highlights the selection column and redisplays. What the detail screen shows cannot be determined from source code (SWS552 is not staged).
Source: SWS580.RPG lines 222-259 (selection scan, detail call, invalid-mark error); SWS580FM.DSPF SCRN2 selection field with check validation.

### BR-013: Command keys
Cmd01 = Return: the program ends and returns to the menu. Cmd05 = Print Schedule: the web-new-schedule print program (SWS549, documented under S712) is called with the current user number only; after it finishes, the enquiry redisplays. Cmd05 is only processed when the search inputs are valid, because validation runs first and an invalid search redisplays with the error instead. Function keys F1 and F5 are defined on the control record and map to the same command indicators.
Source: SWS580.RPG lines 127-128 (Cmd01), lines 203-209 (Cmd05 calls SWS549 with the user number); SWS580FM.DSPF SCRN3 hint lines and SCRN1 function-key definitions.

### BR-014: Changing a search field reloads the list
When any search field has been changed since the last display (the control record carries a change indicator) and the search inputs validate, the subfile is cleared and the list is reloaded under the new criteria before the screen redisplays.
Source: SWS580.RPG lines 211-217 (changed-criteria branch) and lines 265-279 (reload subroutine: clear subfile, reposition at top of schedule file, load one page); SWS580FM.DSPF change indicator on the control record.

### BR-015: Error presentation and reset
Validation failures place a message on the red error line of the overlay screen and highlight the offending field (the school/franchise row, the remove-date field, the course/class-type/day row, or the selection column). On every redisplay the previous message and all error highlights are cleared before processing.
Source: SWS580.RPG lines 123-124 (message and highlight indicators cleared at each display); SWS580FM.DSPF highlight indicators tied to the error conditions on SCRN1, SCRN2 and SCRN3.

### BR-016: One page of 12 rows, no page handling
The subfile is defined for 12 display rows (subfile capacity 13 records, page size 12). The program loads schedule rows until the file is exhausted or the remove-date window ends, but it has no page-down or overflow logic: only the first 12 matches are visible, and further matches are silently not shown.
Source: SWS580FM.DSPF subfile size/page keywords on the control record; SWS580.RPG load subroutine has no paging branch.

## 5. Process Flow

Numbered walkthrough:

1. Open the module. Read the screen header control record (failure not tested). Resolve the signed-on user profile to a user number (0 when unknown). Look up the user's school authority record; when found, prefill the school filter. Resolve the GST code from system options question 7503. Fetch the system date and prefill "Remove Date >=" with today.
2. Load the first page of the schedule list (step 5 below) and display the search screen with the list.
3. After every Enter: clear the previous error message and highlights. Cmd01 ends the module and returns to the menu.
4. Validate the search: school and franchise must not both be entered; the school number or franchise id must exist in its master; the remove date must be present, a valid DDMMYYYY date, and within the allowed year range. Any failure shows the message, highlights the field and redisplays without running the search.
5. List load (reload subroutine): clear the subfile, position at the top of the schedule file, and read schedules in remove-date order. Stop before the first schedule with remove date earlier than the searched date. Apply the franchise/school filter, then the course/class-type/day filters, then the per-school authority check (only when a school filter is used). Enrich each surviving row: class type and course short name from the masters, calendar day code from the start date, school name from the school or franchise master, start/publish/remove dates converted to display form, and the total fee (course fee plus GST, times months covered). Write each row to the subfile; the first row also marks the list as non-empty.
6. Cmd05: call the print program SWS549 with the user number; continue.
7. Search criteria changed: clear the subfile and go back to step 5.
8. Selection handling: scan the loaded rows. An invalid mark shows message 01 and redisplays. The first row marked 'I' is handed to the detail program SWS552, the mark is cleared, and the screen redisplays. With no marks, the screen redisplays.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module] --> B[Read screen header control and user profile]
    B --> C[Prefill school filter from user authority record when found]
    C --> D[Resolve GST code from options and fetch system date]
    D --> E[Prefill remove date with today]
    E --> F[Load first page of schedule list]
    F --> G[Display search screen with list]
    G --> H{User action after Enter}
    H -->|Cmd 01| X[End and return to menu]
    H -->|Enter| V{Search inputs valid}
    V -->|No| I[Show message and highlight field]
    I --> G
    V -->|Yes| J{Cmd 05 pressed}
    J -->|Yes| K[Call print program SWS549 with user number]
    K --> L{Search fields changed}
    J -->|No| L
    L -->|Yes| N[Clear subfile and reload list with new criteria]
    N --> F
    L -->|No| O{List empty}
    O -->|Yes| G
    O -->|No| P{Scan selection marks}
    P -->|Mark other than I| Q[Message select by I only and redisplay]
    Q --> G
    P -->|First row marked I| R[Call detail program SWS552 with row data]
    R --> S[Clear mark and redisplay]
    S --> G
    P -->|No marks| G
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School and franchise are mutually exclusive | Both school number and franchise id entered | Message 03 shown; search not run |
| School number exists | School number entered but not found in school master | Message 02 shown; search not run |
| Franchise id exists | Franchise id entered but not found in franchise/school master | Message 02 shown; search not run |
| Remove date entered | Remove date blank | Message 03 shown (message 04 is defined but never displayed -- source defect) |
| Remove date format | Remove date not a valid DDMMYYYY date | Message 03 shown (same defect) |
| Remove date year range | Year outside the range allowed by system options | Error text returned by the shared year-range utility is shown |
| Selection mark | Selection column contains a character other than blank or 'I' | Message 01 shown; selection column highlighted; screen redisplays |
| School authority per row | School filter used and user not authorised for a row's school | Row silently skipped (hidden) |

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | Calling menu authority + IBM i object authority for SWS580 | No CLP staged; no SGM580/GETUSR call in the staged entry point (rule 10.4). Controller behaviour: Unable to determine from source code. |
| Run an unfiltered or franchise-filtered search | Same as above | The per-school authority check (SGM527) is NOT applied on this path |
| Run a school-filtered search | Same + per-school authority | Each candidate row is checked with SGM527 for the signed-on user; rows for unauthorised schools are hidden |
| View row detail ('I') | Menu + object authority for SWS552 (when called) | SWS552 not staged; its own access checks unknown |
| Print schedule (Cmd05) | Menu + object authority for SWS549 (when called) | SWS549 called directly with the user number; SWS549's CLP is not on this path |

Risk note: because the school-authority check is gated on the school filter, a user who searches by franchise -- or by nothing -- can see rows (school name, course, fee) for schools outside their authority list. Whether the calling menu blocks this cannot be determined from source code. The start-up prefill of the school filter from the user's authority record (BR-002) narrows the default view but does not prevent clearing it.

## 8. Data Entities

| Business Entity | Physical File | Key / Role |
|---|---|---|
| Web Schedule (list source) | SGMWSDL5 | Not staged. Schedule rows read in remove-date order; carries school id, school number, course, course unit, class number, start date/time, month, type, fee, publish date, remove date, unit type, fee term references |
| Course Unit Master | SGMCCU | Keyed by course unit; supplies class type and course number |
| Course Master | SGMCCT | Keyed by course number; supplies course short name and fee term code |
| Fee Term Master | SGMFTM | Keyed by fee term code; supplies number of months the fee covers |
| School Master | TBLSTR | Keyed by school number; supplies school short name and school name |
| Franchise/School Master | SFCSTR | Not staged. Keyed by franchise id plus fixed secondary value; supplies location code and location name |
| Inventory Calendar | INVCAL | Keyed by century + date; supplies day-of-week code |
| System Options | OPTIONS | Question 7503 holds the GST code |
| User Profile | MENUPRF | Keyed by user profile; supplies the user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | SCHUAL physical file not staged; used only for the start-up school-filter prefill |
| Screen Header Control | MENUCTL | Fixed control record for the standard screen header |
| GST Rate Table | TBLVAT | Not staged; read by the shared GST utility (GETGST) by code, century and date |

## 9. Error Messages

| Message (verbatim from source) | When Shown |
|---|---|
| Please select by 'I' only ! | The selection column of a listed row contains a character other than blank or 'I' |
| School/Franchise ID does not exist, please check. | The entered school number is not found in the school master, or the entered franchise id is not found in the franchise/school master |
| Please enter Franise ID or school#. | Both school number and franchise id were entered; ALSO shown (incorrectly) when the remove date is blank or has an invalid format -- the dedicated remove-date message below is defined but never displayed (source defect) |
| Please enter valid remove date. | Defined in the program's message list but never displayed anywhere in the staged source |

Additionally, a year-range failure shows the error text produced by the shared year-range utility (DAT506), which writes its own message into the error line.

## 10. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SWS549 | Web new schedule print listing (Cmd05); called with the user number | Available (staged in its own module folder under S712) |
| SWS552 | Schedule detail viewer for the 'I' selection | Not found |
| SGM527 | School access authority check per listed row (user + school code, returns Y/N) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date format validation (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation; returns error flag and message | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (staged in _SUBPROGRAMS) |
| DATGET | System date retrieval | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DATE10 | Screen system date with century | Available (staged in _SUBPROGRAMS) |
| GETGST | GST rate lookup for a code at a date (reads TBLVAT) | Available (staged in _SUBPROGRAMS); TBLVAT file not staged |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SGMWSDL5 | Web schedule detail file (list source) | Not found |
| SGMCCU | Course unit master | Available (staged in _SUBPROGRAMS) |
| SGMCCT | Course master file | Available (staged in _SUBPROGRAMS) |
| SGMFTM | School fee term table | Available (staged in _SUBPROGRAMS) |
| TBLSTR | School master (strings) | Available (staged in _SUBPROGRAMS) |
| SFCSTR | Franchise/school string master | Not found |
| INVCAL | Inventory calendar (day-of-week by date) | Available (staged in _SUBPROGRAMS) |
| OPTIONS | System options (question 7503 = GST code) | Available (staged in _SUBPROGRAMS) |
| MENUPRF | User profile to user number | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 | School user authority list (logical over SCHUAL) | Logical staged in _SUBPROGRAMS; SCHUAL physical file Not found |
| MENUCTL | Screen header control | Available (staged in _SUBPROGRAMS) |
| TBLVAT | VAT/GST rates (via GETGST) | Not found |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | The menu calls SWS580 directly. Any controller behaviour (pre-authorisation, job setup, date overrides) cannot be determined from source code. Access is enforced by the calling menu and IBM i object authority. | All |
| Schedule file not staged | SGMWSDL5 (the list source) and its "to upload" classification, key order and field contents cannot be verified from source code. The remove-date ordering assumed by the scan-stop rule is inferred from the file's use. | US-002, US-004 |
| Detail program not staged | SWS552 (the 'I' detail viewer) is not staged; what the detail shows and whether it changes anything cannot be determined from source code. | US-005 |
| Franchise master not staged | SFCSTR resolution details (fields, key meaning of the fixed secondary value 100) cannot be verified from source code. | US-002 |
| Wrong error message for remove date | Blank/invalid remove date shows "Please enter Franise ID or school#." instead of "Please enter valid remove date."; message 04 is never displayed. Users may be misled when their remove date is rejected. | US-007 |
| Authority gap on non-school searches | The per-school authority check (SGM527) runs only when a school filter is used; franchise-only or unfiltered searches can list rows for schools outside the user's authority. | US-002, US-004 |
| 12-row page cap | The subfile shows 12 rows and has no page handling; matches beyond the first 12 are silently not shown. Users may believe the list is complete. | US-002, US-004 |
| Authority prefill partially indeterminate | The start-up prefill of the school filter from SCHUALL1 is traceable in the RPG, but the underlying SCHUAL physical file is not staged; the full meaning of the authority record cannot be determined from source code. | US-001 |
| Commented-out end-time code | The 30 May 2024 change commented out the schedule end-time handling; the end-time column is not on the screen. Noted in FS Technical Observations. | US-004 |
| Staging artefacts | The staged RPG contains corrupted bytes in the sequence-number area (change markers) and one line with a vertical-bar marker; column-7 ground truth verified as 461 lines / 118 comments / 0 commented-out code lines. All statements above treat only column-7 star lines as comments. | All |

## 12. Considerations for Modernisation

1. Replace the indicator-driven main loop and GOTO-based flow with structured, maintainable code (the current flow relies on indicator conventions and fall-through ordering).
2. Add page-down/overflow handling (or a full-file report) so that matches beyond the first 12 rows are visible.
3. Fix the remove-date error mapping so the dedicated message is shown for blank/invalid remove dates.
4. Extend the school-authority check (SGM527) to franchise-filtered and unfiltered searches, or document why the current gap is acceptable.
5. Document or replace the fixed secondary franchise key value (100) used for franchise resolution.
6. Externalise the four embedded error messages into a message file so they can be maintained and translated.
7. Re-express the fee arithmetic (GST percentage division, months multiplier) with explicit rounding and currency handling; the current 2-decimal intermediate arithmetic can lose cents.
8. Investigate the stale-fee-multiplier risk when the fee-term master lookup fails (the multiplier used in the fee total is taken from the raw field rather than the per-row display value).

---
*End of Business Rules Wiki -- Class Web Schedule TO UPLOAD Enq (SWS580, S No 710)*

## 9. User Stories (embedded full User Stories)

# Class Web Schedule TO UPLOAD Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "Class Web Schedule TO UPLOAD Enq" module (S No 710, primary program SWS580). Business View v2 style: plain business language, no RPG field names or indicator numbers in the prose; screen references carry the green-screen title remark. Every acceptance criterion is traceable to the staged source; where the source cannot prove behaviour, the story says "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | Class Web Schedule TO UPLOAD Enq (S No 710) |
| Primary Program | SWS580 (RPG, OPM fixed format) |
| Controller | None staged -- the menu calls SWS580 directly (rule 10.4); controller behaviour: Unable to determine from source code |
| Menu | Music School Administration menu, option "Class Web Schedule TO UPLOAD Enq" (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710) |
| Access Level | Calling menu authority + IBM i object authority; no SGM580/GETUSR check in the staged entry point; per-school authority check (SGM527) only on school-filtered searches |
| Source Files | 01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580.RPG (461 lines), SWS580FM.DSPF; no CLP staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the enquiry with sensible defaults |
| Epic 2: Finding and Browsing Schedules | US-002, US-003, US-004 | Search, filters and list review |
| Epic 3: Detail and Printing | US-005, US-006 | Row detail and schedule printing |
| Epic 4: Error Feedback | US-007 | Validation messages and highlights |

## How to Access This Module

The module is offered as menu option "Class Web Schedule TO UPLOAD Enq" (S No 710) in the Music School Administration menu. The staged source contains no CLP wrapper: the menu calls the RPG program SWS580 directly. Access is enforced by the calling menu and IBM i object authority; no program-level authorisation call exists in the staged entry point.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710) | (option number not confirmed from source) | SWS580 (direct; no CLP staged) |

## Epic 1: Access and Security

### US-001 | Open the Enquiry with Today's Defaults

**As a** school administration user
**I want to** open the Class Web Schedule TO UPLOAD enquiry and immediately see the schedules that are still pending upload
**So that** I can start from a useful default view instead of typing a search every time

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I open the module, when the screen appears, then the "Remove Date >=" field is prefilled with today's system date and the list is already loaded for that date.
- Given my user profile has a school authority record, when the screen appears, then the school filter is prefilled with the school number held in that record.
- Given my user profile has no school authority record, when the screen appears, then the school filter is left blank and the user number used for authority checks is 0.
- Given the signed-on profile has no entry in the user profile file, when the screen appears, then the module still opens (the chain failure is not tested) and no error is shown.
- Given the standard screen header control record cannot be read, when the screen appears, then the module continues without reporting the failure.

Business Rules Covered: BR-002, BR-015

Notes for Business Owners: the business meaning of the authority record beyond the prefill cannot be fully determined from source code (the underlying physical file definition is not staged). The full meaning of the "to upload" classification also cannot be determined from source code (schedule file not staged).

User Interface: Class Web Schedule TO UPLOAD Enq main screen (green-screen title: 'School Class Web Schedule' with 'TO UPLOAD' and 'Enq' indicators). Mode: Key Entry / list display. Fields visible: school number, franchise id, remove date, course, class type, day. Action keys: Cmd01 (Return), Cmd05 (Print Schedule), I (row selection).

## Epic 2: Finding and Browsing Schedules

### US-002 | Search Schedules by School or Franchise and Remove Date

**As a** school administration user
**I want to** list the schedules of one school or one franchise from a chosen remove date onwards
**So that** I can see exactly which classes are still awaiting upload

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I enter a school number only, when I press Enter, then the list shows schedules at that school whose remove date is on or after the entered date, and the resolved school name appears beside the filters.
- Given I enter a franchise id only, when I press Enter, then the list shows schedules carrying that franchise whose remove date is on or after the entered date, and the resolved location code appears beside the filters.
- Given I enter both a school number and a franchise id, when I press Enter, then the search is not run and message "Please enter Franise ID or school#." is shown.
- Given the school number I enter does not exist in the school master, when I press Enter, then message "School/Franchise ID does not exist, please check." is shown.
- Given the franchise id I enter does not exist in the franchise/school master, when I press Enter, then message "School/Franchise ID does not exist, please check." is shown.
- Given I leave both the school and the franchise blank, when I press Enter, then the search covers all schools (subject to the remove-date window).
- Given I use a school filter, when the list is built, then rows for schools I am not authorised for (per the shared school-access authority check) are hidden.
- Given I use a franchise-only or unfiltered search, when the list is built, then no per-school authority check is applied (known gap).
- Given more than 12 schedules match, when the list is displayed, then only the first 12 rows are shown; there is no page handling (known gap).

Business Rules Covered: BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-016

Notes for Business Owners: the remove date is mandatory; a blank or invalid remove date is rejected (with the wrong message -- see US-007). The remove-date ordering of the schedule file is inferred from the scan-stop logic; the file itself is not staged.

User Interface: Class Web Schedule TO UPLOAD Enq main screen (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: Key Entry / list display. Action keys: Cmd01, Cmd05, Enter.

### US-003 | Narrow the List with Course, Class Type and Day Filters

**As a** school administration user
**I want to** add optional filters for course, class type and day of week
**So that** I can focus on the specific kind of class I am checking

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given I enter a course short name of up to 8 characters, when the list is rebuilt, then only rows whose resolved course short name matches are listed.
- Given I enter a class type character, when the list is rebuilt, then only rows whose class type (resolved from the course-unit master) matches are listed.
- Given I enter a day character, when the list is rebuilt, then only rows whose start-date day-of-week code (computed via the inventory calendar) matches are listed.
- Given I leave a filter blank, when the list is rebuilt, then that filter is ignored.
- Given I changed any search field, when I press Enter and validation passes, then the list is cleared and reloaded under the new criteria before the screen redisplays.

Business Rules Covered: BR-009, BR-010, BR-014

Notes for Business Owners: when a master lookup fails for a row, the class-type and course-short-name columns stay blank for that row, so a course or class-type filter can silently exclude such rows.

User Interface: Class Web Schedule TO UPLOAD Enq main screen. Mode: Key Entry. Fields visible: Course, Class Type, Day (row 5 of the screen).

### US-004 | Review Fee, Day and Date Details for Each Listed Schedule

**As a** school administration user
**I want to** read the key business details of each listed schedule in one row
**So that** I can verify dates, fees and coverage without opening the detail

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is listed, then the row shows school name, course unit number, class number, start date, day code, start time, total course fee including GST, months covered, publish date and remove date.
- Given the schedule's course fee, when the row is built, then the displayed total fee equals the course fee plus GST (rate looked up for the configured GST code at the system date) multiplied by the number of months the fee covers.
- Given no valid GST rate exists for the configured code, when the row is built, then no GST is added to the fee.
- Given the schedule's start date, when the row is built, then the day code is the calendar day-of-week for that date.
- Given the schedule's school id is the home-school type, when the row is built, then the school name column shows the school short name; otherwise it shows the franchise/school location name.
- Given the end time of a schedule, when the row is built, then no end time is shown (the end-time handling was commented out by the 30 May 2024 change and no end-time column exists).

Business Rules Covered: BR-010, BR-011, BR-015

Notes for Business Owners: if the fee-term master lookup fails for a row, the months column is blank and the fee multiplier can diverge from the displayed months (stale-value risk noted in the wiki).

User Interface: Class Web Schedule TO UPLOAD Enq result subfile (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: list display (12 rows). Columns: I, School/Franchise, Course Unit, Class#, Start Date, Day, Start Time, Fee, Months, Publish Date, Remove Date.

## Epic 3: Detail and Printing

### US-005 | View the Detail of One Listed Schedule

**As a** school administration user
**I want to** mark a listed row with 'I' and open its detail
**So that** I can inspect the full schedule record behind a listed row

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is marked with 'I', when I press Enter, then the detail program (SWS552) is called with the row's month, school id, school number, course unit, start date and start time.
- Given the detail program returns, when the enquiry redisplays, then the 'I' mark on that row has been cleared.
- Given a row is marked with a character other than blank or 'I', when I press Enter, then message "Please select by 'I' only !" is shown, the selection column is highlighted and the screen redisplays.
- Given several rows are marked, when I press Enter, then only the first marked row is processed.
- Given the detail program, when I ask what it displays or whether it changes data, then the answer is: Unable to determine from source code (SWS552 is not staged).

Business Rules Covered: BR-012, BR-015

Notes for Business Owners: the selection field accepts the check-validated character 'I'; the detail view itself is out of scope of the staged source.

User Interface: Class Web Schedule TO UPLOAD Enq main screen (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: list display + selection. Action keys: Enter (process selection), Cmd01, Cmd05.

### US-006 | Print the Web New Schedule Listing from the Enquiry

**As a** school administration user
**I want to** print the web new schedule listing from this enquiry with Cmd05
**So that** I have a hard copy of the schedule listing for checking

Priority: P2 | Confidence: Medium

Acceptance Criteria:

- Given the search inputs are valid, when I press Cmd05, then the print program (SWS549, documented under S712) is called with the current user number only.
- Given the print program finishes, when control returns, then the enquiry screen redisplays.
- Given the search inputs are invalid, when I press Cmd05, then the print is NOT run; the validation error is shown instead (validation runs before the command is handled).
- Given the print program's own behaviour, when I ask what it prints, then the answer is: Unable to determine from source code (SWS549 is staged as a separate module and documented under S712).

Business Rules Covered: BR-013, BR-015

Notes for Business Owners: the print program receives only the user number -- no school, franchise or date filters are passed, so the printed listing is not pre-filtered by the current enquiry criteria (based on the staged call interface).

User Interface: Class Web Schedule TO UPLOAD Enq main screen. Mode: command. Action key: Cmd05 (Print Schedule), per the hint line on the overlay screen.

## Epic 4: Error Feedback

### US-007 | Get Clear Feedback When a Search Is Rejected

**As a** school administration user
**I want to** see a clear message and highlighted field when my search is rejected
**So that** I know exactly what to correct

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given the previous display produced an error, when the screen redisplays, then the old message and highlights are cleared before processing.
- Given both school and franchise are entered, when I press Enter, then message "Please enter Franise ID or school#." is shown and the school/franchise row is highlighted.
- Given an unknown school number or franchise id, when I press Enter, then message "School/Franchise ID does not exist, please check." is shown.
- Given the remove date is blank, when I press Enter, then a message is shown on the red error line -- but note the message shown is "Please enter Franise ID or school#.", not the dedicated remove-date message (source defect; the dedicated message "Please enter valid remove date." is defined but never displayed).
- Given the remove date is not a valid DDMMYYYY date, when I press Enter, then the same wrong message is shown (same defect).
- Given the remove-date year is outside the allowed range, when I press Enter, then the error text returned by the shared year-range utility is shown.
- Given a selection mark other than 'I', when I press Enter, then message "Please select by 'I' only !" is shown and the selection column is highlighted.

Business Rules Covered: BR-003, BR-004, BR-012, BR-015

Notes for Business Owners: the remove-date message defect can mislead users into thinking their school/franchise entry is the problem. Recommend a correction pass (see Considerations).

User Interface: Class Web Schedule TO UPLOAD Enq overlay screen (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: error line (row 21, red) plus field highlights; hint line shows "Cmd 01 = Return", "I = View Detail", "Cmd 05 = Prt Schedule".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | Controller behaviour (pre-auth, job setup) cannot be determined from source code; access relies on the calling menu and IBM i object authority. | All |
| Schedule file (SGMWSDL5) not staged | The "to upload" classification, key order and field contents cannot be verified from source code. | US-002, US-004 |
| SWS552 not staged | Detail view behaviour cannot be determined from source code. | US-005 |
| SFCSTR not staged | Franchise resolution details cannot be verified from source code. | US-002 |
| Remove-date message defect | Blank/invalid remove date shows the school/franchise message; the dedicated remove-date message is never displayed. | US-007 |
| Authority gap | Per-school authority check only on school-filtered searches; franchise-only/unfiltered searches are not authority-filtered. | US-002, US-004 |
| 12-row page cap | No page handling; matches beyond 12 rows are silently not shown. | US-002, US-004 |
| Print not pre-filtered | Cmd05 passes only the user number to the print program. | US-006 |
| Staging artefacts | Corrupted sequence-area bytes and one vertical-bar change marker in the staged RPG; column-7 ground truth verified 461/118/0. | All |

## Considerations for Modernisation

1. Fix the remove-date error mapping so the dedicated message is shown for blank/invalid remove dates.
2. Add subfile paging (or a full-list report) so matches beyond 12 rows are visible.
3. Extend the school-authority check to franchise-filtered and unfiltered searches.
4. Pass the current enquiry criteria (school/franchise/date) to the print program if a pre-filtered listing is wanted.
5. Replace the indicator-driven flow with structured code and externalise the embedded messages.
6. Re-express the fee arithmetic with explicit rounding; guard the months multiplier against stale values when the fee-term master lookup fails.

---
*End of User Stories -- Class Web Schedule TO UPLOAD Enq (SWS580, S No 710)*

## 9A. Embedded ERD (Business View)

# Class Web Schedule TO UPLOAD Enq
## Entity Relationship Diagram (Business View)

> **Module:** Class Web Schedule TO UPLOAD Enq (SWS580 -- no CLP staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMWSDL5, SGMCCU, SGMCCT, SGMFTM, TBLSTR, SFCSTR, INVCAL, OPTIONS, MENUPRF, SCHUALL1 (over SCHUAL), MENUCTL, TBLVAT (via GETGST)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Web Schedule | SGMWSDL5 | Inferred: remove date leading (the scan stops at the first record with remove date earlier than the search date; full key not staged) | Read-only source of every listed row: school id, school number, course, course unit, class number, start date/time, month, type, fee, publish date, remove date |
| Course Unit Master | SGMCCU | Course unit number | Read-only enrichment: class type and course number per schedule's course unit |
| Course Master | SGMCCT | Course number | Read-only enrichment: course short name and fee term code |
| Fee Term Master | SGMFTM | Fee term code | Read-only enrichment: number of months the fee covers (fee multiplier) |
| School Master | TBLSTR | School number | Read-only: school name resolution for the name column and for school-filter validation |
| Franchise/School Master | SFCSTR | Franchise id + fixed secondary value (100) | Not staged. Read-only: franchise validation and location code/name resolution for franchise-type schedules |
| Inventory Calendar | INVCAL | Century + date (year-month-day, 6 digits) | Read-only: day-of-week code for a schedule's start date |
| System Options | OPTIONS | Question number (7503 = GST code) | Read-only: resolves the GST code used for the fee calculation |
| User Profile | MENUPRF | User profile (signed-on name) | Read-only: resolves the signed-on user to a user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | School number + authority flag ('Y') + school reference | SCHUAL physical file not staged. Read-only: start-up prefill of the school filter from the user's authority record |
| Screen Header Control | MENUCTL | Fixed control record | Fills the standard screen header area once at start; not a business master |
| GST Rate Table | TBLVAT | GST code + century + date | Not staged (read by the shared GETGST utility). Read-only: GST rate valid at the system date |

This module updates no entity. All files are opened read-only; the only writes are to the display subfile.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE {
        numeric school_id
        numeric school_number
        numeric course_unit
        numeric course_number
        numeric class_number
        numeric start_date
        numeric start_time
        numeric schedule_month
        string schedule_type
        numeric course_fee
        numeric publish_date
        numeric remove_date
    }
    COURSE_UNIT_MASTER {
        numeric course_unit_number
        numeric course_number
        string class_type
    }
    COURSE_MASTER {
        numeric course_number
        string course_short_name
        string fee_term_code
    }
    FEE_TERM_MASTER {
        string fee_term_code
        numeric months_charged
    }
    SCHOOL_MASTER {
        numeric school_number
        string school_short_name
        string school_name
    }
    FRANCHISE_SCHOOL_MASTER {
        numeric franchise_id
        string location_code
        string location_name
    }
    CALENDAR {
        numeric century
        numeric date_key
        numeric day_of_week
    }
    SYSTEM_OPTIONS {
        numeric question_number
        string alpha_value
    }
    USER_PROFILE {
        string user_profile
        numeric user_number
    }
    SCHOOL_USER_AUTHORITY {
        numeric school_number
        string authority_flag
        numeric school_reference
    }
    SCREEN_HEADER_CONTROL {
        string screen_header_fields
    }
    GST_RATE_TABLE {
        string gst_code
        numeric century
        numeric rate_date
        numeric gst_rate
    }
    WEB_SCHEDULE }o--|| COURSE_UNIT_MASTER : "course unit refers to master"
    COURSE_UNIT_MASTER }o--|| COURSE_MASTER : "course number refers to master"
    COURSE_MASTER }o--|| FEE_TERM_MASTER : "fee term code refers to master"
    WEB_SCHEDULE }o--|| SCHOOL_MASTER : "school-filtered rows use school master"
    WEB_SCHEDULE }o--|| FRANCHISE_SCHOOL_MASTER : "franchise rows use franchise master"
    WEB_SCHEDULE }o--|| CALENDAR : "start date yields day-of-week code"
    USER_PROFILE ||--o| SCHOOL_USER_AUTHORITY : "profile has authority record"
    SYSTEM_OPTIONS ||--o| GST_RATE_TABLE : "GST code selects rate row"
    SCREEN_HEADER_CONTROL ..> WEB_SCHEDULE : "screen header control chained at start"
```

## 3. Entity Definitions

### 3.1 Web Schedule (SGMWSDL5)

Read-only. Accessed by positioned read: positioned at the top of the file, then read sequentially in remove-date order; the scan stops at the first record whose remove date is earlier than the searched date. The file definition is NOT staged; the fields below are inferred from their use in the staged program. The "to upload" classification of the records cannot be determined from source code.

| Field | Type | Business meaning |
|---|---|---|
| school id | numeric (3,0 per display copy) | School/franchise identifier of the schedule; value 1 selects the school-name branch (school master) |
| school number | numeric (3,0 per display copy) | Store/school the schedule belongs to; matched against the school filter and checked with the school-authority utility |
| course | numeric (per display copy) | Course reference chained to the course-unit master |
| course unit | numeric (per display copy) | Course unit number shown in the Course Unit column |
| class number | numeric (per display copy) | Class number shown in the Class# column |
| start date | numeric (8,0) | Schedule start date (year-month-day); converted to day/month/year for display; source of the day-of-week code |
| start time | numeric (4,0) | Schedule start time; shown with a colon edit pattern |
| schedule month | numeric (6,0) | Month the schedule belongs to; passed to the detail program |
| schedule type | character (1) | Type code held in a hidden display field |
| course fee | numeric (7,2) | Base course fee; base of the GST/months calculation |
| publish date | numeric (8,0) | Date the schedule was published; shown as Publish Date |
| remove date | numeric (8,0) | Date the schedule is removed; the list only shows rows with remove date on or after the search date |
| unit type | character (1) | Class type stored on the schedule record (fallback display source) |
| fee term reference | numeric (2,0) | Fee term code used to reach the fee-term master |

### 3.2 Course Unit Master (SGMCCU)

Read-only. Chained by course unit number ("Course Unit Master", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| course unit number | packed (6,0) | Key; the schedule's course unit is matched against it |
| course number | packed (6,0) | Course the unit belongs to; key for the course-master lookup |
| class type | character (1) | Class type shown in the row (and matched by the class-type filter) |
| short name | character (8) | Unit short name (not used by this module) |

### 3.3 Course Master (SGMCCT)

Read-only. Chained by course number ("Course Master File", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| course number | packed (6,0) | Key |
| course short name | character (8) | Course short name used by the course filter and hidden on the row |
| fee term code | packed (2,0) | Fee term code used to reach the fee-term master |
| course description | character (40) | Description (not displayed by this module) |

### 3.4 Fee Term Master (SGMFTM)

Read-only. Chained by fee term code ("School Fee Term Table", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| fee term code | packed (2,0) | Key |
| number of months charged | packed (2,0) | Multiplier applied to the GST-inclusive fee; also shown in the row's months column |

### 3.5 School Master (TBLSTR)

Read-only. Chained by school number (staged definition, "School Master strings").

| Field | Type | Business meaning |
|---|---|---|
| school number | per staged definition | Key; the entered school filter is matched against it |
| school name | character (per staged definition) | Shown beside the filters when the school filter resolves |
| school short name | character (per staged definition) | Shown in the row's school column for school-type schedules |

### 3.6 Franchise/School Master (SFCSTR)

NOT STAGED. Inferred use: chained by the franchise id together with a fixed secondary key value (100) for franchise validation, and by (school id, school number) for franchise-type row enrichment. Fields inferred from use:

| Field | Type | Business meaning |
|---|---|---|
| franchise id | numeric | Key (first part); matched against the entered franchise filter |
| location code | character (inferred) | Shown beside the filters when the franchise filter resolves |
| location name | character (inferred) | Shown in the row's school column for franchise-type schedules |

### 3.7 Inventory Calendar (INVCAL)

Read-only. Chained by century + date ("Inventory Calendar File", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| current date century | packed (1,0) | Key (first part); 0 before year 2000, 1 from 2000 |
| current date ymd | packed (6,0) | Key (second part); date as year-month-day (6 digits) |
| day/week | packed (1,0) | Day-of-week code matched by the day filter |

### 3.8 System Options (OPTIONS)

Read-only. Chained by question number (staged definition).

| Field | Type | Business meaning |
|---|---|---|
| question number | packed (4,0) | Key; question 7503 holds the GST code |
| alpha value | character (10) | GST code (2 characters used) passed to the GST utility |

### 3.9 User Profile (MENUPRF)

Read-only. Chained by user profile (staged definition).

| Field | Type | Business meaning |
|---|---|---|
| user profile | character (10) | Key; the signed-on user name |
| user number | packed (5,0) | Resolved user number used by the school-authority utility |

### 3.10 School User Authority (SCHUALL1 over SCHUAL)

Logical file staged; physical file SCHUAL NOT STAGED. Chained by (user number, authority flag 'Y') at start-up only.

| Field | Type | Business meaning |
|---|---|---|
| school number | per logical key | First key part; matched against the user number |
| authority flag | per logical key (descending) | Second key part; 'Y' selects the authority record |
| school reference | per logical key | Third key part; its value prefills the school filter |

### 3.11 Screen Header Control (MENUCTL)

Read-only. Chained once at start by a constant; failure is not tested. Supplies the standard screen header fields referenced by the display file. Not a business master.

### 3.12 GST Rate Table (TBLVAT, via GETGST)

Physical file NOT staged; read by the shared GETGST utility. Looked up by GST code + century + system date; supplies the GST rate (percentage) valid at that date. When no row exists, the utility returns rate 0 and validity 'N', and the module adds no GST.

## 4. Relationship Descriptions

1. WEB_SCHEDULE to COURSE_UNIT_MASTER: each schedule's course reference is chained to the course-unit master; when the master record exists, the class type comes from it. The lookup is nested inside the course-unit chain, so a missing course-unit record also blocks the course and fee-term lookups for that row.
2. COURSE_UNIT_MASTER to COURSE_MASTER: the course number from the course-unit master is chained to the course master; when found, the course short name is taken from it.
3. COURSE_MASTER to FEE_TERM_MASTER: the fee term code from the course master is chained to the fee-term master; when found, the months-charged figure is used as the fee multiplier.
4. WEB_SCHEDULE to SCHOOL_MASTER: school-filtered rows are validated against the school master at search time (existence check) and enriched with the school short name when the schedule's school id is 1.
5. WEB_SCHEDULE to FRANCHISE_SCHOOL_MASTER: franchise-filtered searches validate the franchise id against this master; franchise-type rows take their location name from it. File not staged.
6. WEB_SCHEDULE to CALENDAR: the schedule start date is converted to a century + date key and chained to the inventory calendar to obtain the day-of-week code used by the day filter.
7. USER_PROFILE to SCHOOL_USER_AUTHORITY: the signed-on user's profile is resolved to a user number and chained (with flag 'Y') to the authority list; the found record prefills the school filter.
8. SYSTEM_OPTIONS to GST_RATE_TABLE: the GST code from options question 7503 selects the GST rate row valid at the system date.
9. SCREEN_HEADER_CONTROL to WEB_SCHEDULE: non-identifying dashed relationship -- the control record only supplies the screen header at start-up.

## 5. Key Design Notes

1. The schedule file (SGMWSDL5) is not staged; its key order (remove date leading) is inferred from the scan-stop logic, and its "to upload" classification cannot be determined from source code.
2. The nested master lookups mean a row's class type, course short name and months figure are only populated when the whole chain of masters resolves; otherwise the fields stay blank while the row is still listed.
3. The fee multiplier used in the fee total is taken from the raw fee-term field rather than the per-row display value; when the fee-term lookup fails, the multiplier can retain the previous row's value (stale-value risk).
4. The franchise master is addressed with a fixed secondary key value (100); its business meaning cannot be determined from source code.
5. All date conversions run through the shared date utilities (DATGET, DATCHG, DATE10, DAT507); display dates are day/month/year, stored dates are year/month/day numbers.
6. GST is computed per run (the rate lookup inputs are constant), then applied to every row; no GST is added when the rate is invalid.

## 6. Known Gaps and Migration Notes

1. SGMWSDL5, SFCSTR, SCHUAL and TBLVAT are not staged: their full definitions cannot be verified. Migrations must re-derive the schedule file key order and the "to upload" selection from the live system.
2. SWS552 (detail program) and SWS549 (print program) are external to this entity model; SWS549 reads a different schedule file (SGMWSD, also not staged) -- the relationship between SGMWSDL5 and SGMWSD cannot be determined from source code.
3. The school-authority entity (SCHUAL) is only consulted for the start-up prefill; per-row authority uses the SGM527 utility, whose file access is documented with that program.
4. No referential integrity is enforced by this module; missing master records simply leave display fields blank.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS580 (S No 710), built from staged SWS580.RPG + SWS580FM.DSPF; no CLP staged |

---
*End of ERD -- Class Web Schedule TO UPLOAD Enq (SWS580, S No 710)*

## 10. Validation Rules

| # | Validation point | Condition checked | On failure (message / screen effect) | Recovery |
|---|---|---|---|---|
| V1 | School and franchise mutual exclusion | Both school number and franchise id entered | Message 03 "Please enter Franise ID or school#." on the red line; both ID fields highlighted; list not reloaded | User clears one of the two; the check re-runs on the next Enter |
| V2 | School number existence (school-only search) | School number must exist in the school master | Message 02 "School/Franchise ID does not exist, please check."; both ID fields highlighted; redisplay | User corrects the number |
| V3 | Franchise id existence (franchise-only search) | Franchise id must exist in the franchise/school master | Message 02; both ID fields highlighted; redisplay | User corrects the id |
| V4 | Remove date present | Remove date must not be blank/zero | Message 03 shown -- DEFECT: message 04 "Please enter valid remove date." exists for this case but is never displayed (section 23.3); the remove-date field is highlighted | User enters a date |
| V5 | Remove date format | Must be a valid DDMMYYYY date (shared date-format validator) | Message 03 shown -- same defect; the remove-date field is highlighted | User corrects the date |
| V6 | Remove date year range | Year within the range allowed by system options (shared year-range utility) | Error text returned by the utility is shown; the remove-date field is highlighted | User corrects the date |
| V7 | Row selection marker | Must be blank or 'I' | Message 01 "Please select by 'I' only !"; the selection column is highlighted; the subfile is repositioned to the offending row; redisplay | User corrects or clears the marker |

Notes:

- The red message line and all error highlights are cleared at the start of every
  display round, so only the latest error is ever visible.
- V2/V3 are skipped when both ID fields are blank (blank = search all).
- V4-V6 run before Cmd 05 is handled, so printing never runs on an invalid search.
- No validation exists on the SWS552 or SWS549 return paths; whatever those programs
  do is their own business (Unable to determine from source code).

## 11. Business Objects

| Object | Kind | Source / origin | Purpose in this module |
|---|---|---|---|
| Web schedule record | Business master data (read-only) | Schedule file (not staged) | Every listed row: school, course, class, dates, fee |
| Course unit / course / fee term masters | Business master data (read-only) | Staged master files | Row enrichment: class type, course short name, months covered |
| School / franchise masters | Business master data (read-only) | School master staged; franchise/school master not staged | Search validation (existence) and school-name resolution |
| Inventory calendar | Reference data (read-only) | Staged | Day-of-week code for a schedule's start date |
| System options | Control data (read-only) | Staged | Question 7503 supplies the GST code |
| User profile / school user authority | Control data (read-only) | Staged | User number resolution and start-up school-filter prefill |
| Screen header record | Control data | Staged | Standard screen header area, read once at start |
| Search criteria | Session input | Search screen | School / franchise / remove date / course / class type / day |
| Listed rows (subfile) | Session working data | Loaded from the schedule file | Browsable result list; carries hidden working copies of the row values |
| Session user number | Session input | Resolved at start-up from the signed-on profile | Authority checks and hand-off to SWS552 / SWS549 |

## 12. Database Analysis

### 12.1 Files and access

| File | Declared capability | Access operations in source | Written? |
|---|---|---|---|
| Schedule file (list source) | Keyed, input | SETLL at high values once per load, then sequential READ to the remove-date-window end or end of file | No |
| Course unit master | Keyed, input | CHAIN per listed row | No |
| Course master | Keyed, input | CHAIN per listed row (nested) | No |
| Fee term master | Keyed, input | CHAIN per listed row (nested) | No |
| School master | Keyed, input | CHAIN once per school-only search; CHAIN per school-type row for name resolution | No |
| Franchise/school master | Keyed, input | CHAIN once per franchise-only search; CHAIN per franchise-type row for name resolution | No |
| Inventory calendar | Keyed, input | CHAIN per row (day-code computation) | No |
| System options | Keyed, input | CHAIN once at start (question 7503) | No |
| User profile | Keyed, input | CHAIN once at start | No |
| School user authority | Keyed, input | CHAIN once at start (user number + flag 'Y') | No |
| Screen header control | Update-capable declaration, but only CHAIN is ever coded | OPEN / CHAIN / CLOSE at start (failure not tested) | No |
| SWS580FM (display file) | Work station | EXFMT of the search screen each round; subfile row write (load), chain/read (selection scan), update (marker clear / error reposition) | n/a (display) |

No file is opened for update in practice; the module is strictly read-only.

### 12.2 Keys and ordering (inferred -- file definitions not staged)

- The schedule file is positioned at high values and read forward, and the load
  stops at the first record with remove date earlier than the search date: the file
  is ordered by remove date. The exact direction of the ordering and the complete
  key layout cannot be determined from source code; only the scan-stop rule is
  proven by the staged program.
- Course unit master: chained by course unit number (staged definition).
- Course master: chained by course number (staged definition).
- Fee term master: chained by fee term code (staged definition).
- School master: chained by school number (staged definition).
- Franchise/school master: chained by franchise id plus fixed secondary value 100
  (validation) and by school id + school number (row enrichment); definition not
  staged.
- Inventory calendar: chained by century + date (staged definition).
- Screen header control: chained by a fixed control-record key.

### 12.3 Field usage (inferred from program usage only)

See the embedded ERD (section 9A) for the field-level business definitions. Two
inferred points deserve emphasis:

- The nested master lookups are found-branch copies: a row's class type, course
  short name and months figure are populated only when the whole chain of masters
  resolves; when a lookup fails the fields stay blank while the row is still
  listed.
- The fee multiplier in the total-fee calculation is taken from the raw fee-term
  field rather than the per-row display value: when the fee-term lookup fails for a
  row, the multiplier can retain the previous row's value (stale-value risk --
  section 23.5).

### 12.4 ERD (Business View)

Full entity definitions, relationship descriptions and design notes: section 9A
(embedded ERD, verbatim from SWS580-ERD.md). Mermaid source (same as section 9A):

```mermaid
erDiagram
    WEB_SCHEDULE {
        numeric school_id
        numeric school_number
        numeric course_unit
        numeric class_number
        numeric start_date
        numeric start_time
        numeric schedule_month
        numeric course_fee
        numeric publish_date
        numeric remove_date
    }
    COURSE_UNIT_MASTER {
        numeric course_unit_number
        numeric course_number
        string class_type
    }
    COURSE_MASTER {
        numeric course_number
        string course_short_name
        string fee_term_code
    }
    FEE_TERM_MASTER {
        string fee_term_code
        numeric months_charged
    }
    SCHOOL_MASTER {
        numeric school_number
        string school_short_name
    }
    FRANCHISE_SCHOOL_MASTER {
        numeric franchise_id
        string location_code
        string location_name
    }
    WEB_SCHEDULE }o--|| COURSE_UNIT_MASTER : "course unit refers to master"
    COURSE_UNIT_MASTER }o--|| COURSE_MASTER : "course number refers to master"
    COURSE_MASTER }o--|| FEE_TERM_MASTER : "fee term code refers to master"
    WEB_SCHEDULE }o--|| SCHOOL_MASTER : "school rows use school master"
    WEB_SCHEDULE }o--|| FRANCHISE_SCHOOL_MASTER : "franchise rows use franchise master"
```

## 13. Data Flow

| Step | Input | Processing | Output |
|---|---|---|---|
| 1 | Menu selection | Menu calls SWS580 directly (no CLP staged) | Enquiry starts |
| 2 | Signed-on profile | User profile chain; authority-record chain; options chain; date utilities | User number, prefilled school filter, GST code, today's remove date |
| 3 | Search criteria | Position schedule file, apply window/filter/authority tests per record, enrich from masters, compute day code and fee+GST | Subfile rows on screen |
| 4 | Enter with edited criteria | Re-validate and reload | New row set, or error line + highlighted fields |
| 5 | Row marker 'I' | CALL SWS552 (user number, month, school id, school number, course unit, start date, start time) | Detail enquiry runs (not staged); on return the marker is cleared and the screen redisplays |
| 6 | Cmd 05 | CALL SWS549 (user number) | Print listing runs (S712); on return the enquiry redisplays |
| 7 | Cmd 01 at any point | Exit idiom: end the program | Return to menu, no data changed |

No output flows to any file, spool file, job queue or message queue anywhere in the
module.

## 14. User Interface Analysis

### 14.1 Search screen (SCRN1 with SCRN2 subfile rows, SCRN3 legend)

Green-screen titles: 'School Class Web Schedule' with the blinking 'TO UPLOAD' and
'Enq' indicators; program name 'SWS580' in the corner.

| Screen area | Content | Type | Behaviour |
|---|---|---|---|
| Top row | Program name; screen header (referred from the control record); Date and Time (highlighted yellow) | Output | Header refreshed each display round |
| Row 2 | Titles: School Class Web Schedule / TO UPLOAD (blinking) / Enq | Output | Constant |
| Row 4 | "YMS Sch/Franchise:" school number input, franchise id input (edit code Z), resolved name output (30 chars) | Input / Output | School and franchise are mutually exclusive (V1); existence checks V2/V3; highlight indicators on failure |
| Row 5 | "Remove Date >= :" required input (today prefilled), Course (8), Class Type (1), Day (1) filter inputs | Input | Remove date validated V4-V6; filters optional; highlight indicators on failure |
| Rows 7-8 | Column headers: I / School/Franchise / Course Unit / Class# / Start Date / Day / Time / Fee / Pay Mth / Publish Date / Remove Date | Output | Constant |
| List | Subfile, 12 rows per page: selection marker, school/franchise name, course unit, class number, start date (pink), day (blue), start time, total fee (red), months (yellow), publish date, remove date (blue) | Output / Input | Loaded from the schedule file (section 3.3); hidden fields carry the row's working values |
| Sel column | 1-character check field per row | Input | Validated (V7): 'I' opens the detail, any other mark errors |
| Legend (SCRN3) | "Cmd 01 = Return", "I = View Detail", "Cmd 05 = Prt Schedule" | Output | Written before every screen display |
| Error line | 60-character red message line (screen line 21) | Output | Cleared each round; shows the latest error |

### 14.2 Command keys

| Key | Handling | Notes |
|---|---|---|
| Cmd 01 (F1, Return) | Enabled (CF01); the exit idiom near the top of each round ends the program | Advertised in the legend |
| Enter | CHANGE(02): a change to the search criteria reloads the list; unchanged criteria fall through to the row-selection scan | |
| Cmd 05 (F5) | Enabled (CF05); calls the print program SWS549 with the user number | Advertised in the legend |

### 14.3 Input readiness and locking

Failed fields are highlighted (reverse image / color) until the next validation
round; on a bad selection marker the subfile is repositioned to the offending row.
The screen uses KEEP and the display file sets CHGINPDFT(CS), the family convention
that maps the function-key indicators to the command-key indicators used by the
program (section 23.2).

## 15. Reports

None produced by this program. The display file carries the file-level PRINT
attribute (a family convention), but the program contains no print operation and no
printer file is staged; Cmd 05 delegates printing to SWS549, whose listing is
documented under S712. This module is a pure screen enquiry.

## 16. External Interfaces

| Interface | Direction | Purpose | Availability |
|---|---|---|---|
| SWS549 | Outbound call (Cmd 05) | Web new schedule print listing; receives the user number only | Available (staged with S712) |
| SWS552 | Outbound call (on 'I' selection) | Schedule detail viewer; receives user number, month, school id, school number, course unit, start date, start time | Not found |
| SGM527 | Outbound call (per row, school-filtered searches only) | School access authority check (user number, school code; returns Y/N) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Outbound call | Date format validation (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Outbound call | Year-range validation; returns error flag and message | Available (staged in _SUBPROGRAMS) |
| DAT507 | Outbound call (start-up, per search, three times per listed row) | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DATGET / DATCHG / DATE10 | Outbound calls (start-up) | System date retrieval and conversion | Available (staged in _SUBPROGRAMS) |
| GETGST | Outbound call (once per load cycle) | GST rate lookup for the configured code at the system date (reads the VAT rate table) | Available (staged in _SUBPROGRAMS); the VAT rate table is not staged |

No batch job submission (no SBMJOB, no SBMPGM), no job-queue message (no MSGJOBQ),
no data-queue or API interface anywhere in the staged source.

## 17. Error Handling

| Situation | Detection | Response |
|---|---|---|
| Both school and franchise entered | Value comparison | Message 03 on the red line; both ID fields highlighted; redisplay |
| School number not in the school master | Chain not-found indicator | Message 02; both ID fields highlighted; redisplay |
| Franchise id not in the franchise/school master | Chain not-found indicator | Message 02; both ID fields highlighted; redisplay |
| Remove date blank | Zero-value test | Message 03 (message 04 dead -- section 23.3); remove-date field highlighted; redisplay |
| Remove date invalid format | Shared format validator flag | Message 03 (same defect); remove-date field highlighted; redisplay |
| Remove date year out of range | Shared year-range utility | Utility's own error text shown; remove-date field highlighted; redisplay |
| Row marker not blank / 'I' | Value comparison | Message 01; selection column highlighted; subfile repositioned to the row; redisplay |
| "Please enter valid remove date." (message 04) | -- | DEAD: defined in the message table but referenced by no active line; it can never be shown |
| Screen header record not found | Chain not-found indicator | NOT HANDLED: the program proceeds without any message (house pattern; section 23.4) |
| SWS552 / SWS549 called programs | Call only | Whatever they report is their own business; on return this program redisplays (Unable to determine from source code for their internals) |

Error texts (verbatim, message table at the end of the source, lines 458-461):
"Please select by 'I' only !", "School/Franchise ID does not exist, please check.",
" Please enter Franise ID or school#.", " Please enter valid remove date." (dead).

## 18. Security

| Layer | Control | Detail |
|---|---|---|
| Entry gate | Calling menu + IBM i object authority | No CLP staged; no SGM580/GETUSR call in the staged entry point (rule 10.4). Controller behaviour: Unable to determine from source code |
| Session | User number resolution | The signed-on profile is resolved to a user number at start-up (0 when unknown); used for authority checks and call hand-offs |
| Start-up prefill | School authority record | The user's authority record (user number + flag 'Y') prefills the school filter when found; clearing the field allows an unfiltered search |
| Per-record | School-access authority utility | Only when a school filter is entered: SGM527 checks the signed-on user against each row's school; unauthorised rows are hidden |
| Data protection | Read-only | No file is written anywhere in the module |

Risk: the per-record authority check is gated on the school filter. A user who
searches by franchise -- or by nothing -- can see rows (school name, course, fee)
for schools outside the user's authority list. Whether the calling menu blocks this
cannot be determined from source code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> RPG[SWS580 enquiry programme - called directly, no CLP staged]
    RPG --> DGET[DATGET system date]
    RPG --> DCHG[DATCHG date conversion]
    RPG --> D10[DATE10 screen date with century]
    RPG --> D507A[DAT507 date conversions - start-up and validation]
    RPG --> D525[SGM525 date format validation]
    RPG --> D506[DAT506 year range validation]
    RPG --> D527[SGM527 school authority check - school-filtered searches]
    RPG --> GST[GETGST rate lookup]
    RPG --> P549[SWS549 print listing - Cmd 05]
    RPG --> P552[SWS552 detail viewer - Not found]
```

All calls are synchronous. There is no batch layer: the module never submits a job.

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> RPG[SWS580 RPG programme]
    RPG --> DSPF[SWS580FM display file]
    RPG --> HDR[MENUCTL screen header file]
    RPG --> PROF[MENUPRF user profile file]
    RPG --> AUTH[SCHUALL1 school user authority logical]
    RPG --> OPT[OPTIONS system options]
    RPG --> SCH[Schedule file - Not found]
    RPG --> MAST[Course unit, course and fee term masters]
    RPG --> STR[TBLSTR school master and SFCSTR franchise master - latter Not found]
    RPG --> CAL[INVCAL inventory calendar]
    RPG --> DATEU[DATGET, DATCHG, DATE10, DAT507, DAT506, SGM525 date utilities]
    RPG --> GST[GETGST rate utility]
    RPG --> AUTH2[SGM527 school authority utility]
    RPG --> P549[SWS549 print listing]
    RPG --> P552[SWS552 detail viewer - Not found]
```

## 21. Logical Architecture

The module follows the family's standard two-part pattern (no controller in this
case):

1. **Presentation + logic (SWS580):** one RPG programme with a GOTO-driven main loop
   (START tag) and three subroutines -- NEWOPT (clear, position, invoke the
   loader), LDSFLE (read loop, filters, authority check, enrichment, fee
   calculation, row write) and GETDAY (calendar day-of-week). Error handling is
   inline at each validation point; the exit path converges on the END tag (set
   last record, return).
2. **Data (read-only):** the schedule list source, three course masters for
   enrichment, the school and franchise masters for name resolution, the inventory
   calendar, the options / user / authority control files, and the shared screen
   header control record.

Cross-cutting concerns: date handling is entirely delegated to the shared date
utilities; screen layout entirely to SWS580FM; the subfile pattern (control record,
row format, legend record) is the house standard for list enquiries; the
CHGINPDFT(CS) command-key mapping is the family convention (section 23.2).

## 22. Diagram Index

| Figure | File | Mermaid source | Status |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Section 5.2 | to be rendered separately |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | Section 20 | to be rendered separately |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | Section 19 | to be rendered separately |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 9A (Embedded ERD) and Section 12.4 | to be rendered separately |

## 23. Technical Observations

These observations are recorded exactly as found in the staged source; they are
anomalies and house idioms, not prescriptions.

### 23.1 Staging layout and comment classification

The staged RPG uses a non-standard column layout: some change identifiers occupy
columns 1-6 (e.g. a line starting '30054C'), file and input specs sit one column
left of the house standard, and the message table at the end of the source is
left-aligned from column 1. Classification follows the column-7 rule exclusively: a
line is commented only when column 7 is '*' or '-'. For SWS580.RPG: 461 lines, 118
commented (column 7 '*'), 0 with column 7 '-', 326 with column 7 blank, plus 17
lines carrying stray characters at column 7 or short of column 7 -- all treated as
ACTIVE. Corrupted high bytes (change-mark and sequence-area artefacts) occur on a
handful of lines; they render as replacement characters and carry no business
meaning.

### 23.2 The command-key idiom (KA / KE / 02)

The display file sets CHGINPDFT(CS) (family convention). Under that convention the
function-key indicators map to the command-key indicators the program tests:

- Line 128 'KA GOTO END' -- Cmd 01 (F1, Return): ends the module at the top of each
  display round. The same idiom appears across the family and is corroborated by
  the legend "Cmd 01 = Return" and CF01 on the screen.
- Line 206 'KE DO' block -- Cmd 05: calls the print program SWS549. Corroborated by
  the legend "Cmd 05 = Prt Schedule" and CF05.
- Line 214 '02 DO' block -- CHANGE(02): the control-record change indicator; when a
  search field was edited, the list is reloaded.

### 23.3 Commented-out and dead logic (all verified against column 7)

| Item | Lines | Status |
|---|---|---|
| End-time load (schedule end time to the row) | 397 | Commented out by the 30 May 2024 change (marker '30054C', column 7 '*'); no end-time column exists on the screen -- end time is never displayed |
| Message 04 "Please enter valid remove date." | 461 | DEAD: defined in the message table but referenced by no active line; blank/invalid remove date shows message 03 instead (lines 170, 186) |
| Row display fields reset before master lookups | 308-313 | ACTIVE (change marker '30054C'): the class type, course short name, course unit and class number are re-sourced per row from the schedule record and masters |
| Working field set from the authority record when not found | 80 | Set but never read by any other active line -- an effectively dead working field |

### 23.4 Tested and untested not-found indicators

- MENUCTL chain (line 72): the not-found indicator (99) is never tested after the
  chain; if the screen header record is missing, the program continues silently.
  House pattern shared with sibling modules, but still a gap.
- MENUPRF chain (line 75): handled -- user number set to 0 when not found (line
  77).
- SCHUALL1 chain (line 79): handled -- a not-found record sets the working field to
  0 (line 80, dead -- section 23.3); the school filter simply stays blank.
- OPTIONS chain (line 84): handled -- GST code set blank when not found.
- TBLSTR / SFCSTR validation chains (lines 147, 159): handled -- message 02 paths.
- Master chains in the loader (lines 314, 317, 320): handled -- found-branch
  copies; blanks stay blank.
- TBLSTR / SFCSTR name chains (lines 359, 362): handled -- name stays blank.
- INVCAL chain (line 451): handled -- day code stays blank.

### 23.5 Fee multiplier stale-value risk

The total-fee calculation multiplies by the raw fee-term field rather than the
per-row display value (line 419). When the fee-term master lookup fails for a row,
the per-row months field is reset (line 308) but the raw field can retain the
previous row's value, so the displayed fee can use a stale multiplier while the
months column shows blank. Flagged, documented, not "fixed" in the narrative.

### 23.6 Authority gap on non-school searches

The per-row authority utility call (lines 347-355) is gated on the school filter
being entered. Franchise-only and unfiltered searches skip the check entirely, so
rows for schools outside the user's authority can be listed. Whether the calling
menu blocks this cannot be determined from source code.

### 23.7 Subfile capacity and page handling

The subfile holds 13 records with a page size of 12 (display-file keywords SFLSIZ
0013 / SFLPAG 0012). The loader has no page-down or overflow branch: only the
first 12 matching rows are visible; further matches are silently not shown. The
saved row count (line 432) bounds the selection scan to the rows actually loaded.

### 23.8 Loose transcription lines

Line 274 (a compact SETOF covering indicators 50, 51 and 55) and line 225 (the
selection-scan DO control line) use loose column alignment relative to the house
standard. They are read in the family's transcription style: the compact SETOF
resets the subfile-clear, rows-written and read-end indicators; the DO line
iterates the loaded rows one by one. Flagged, not corrected.

### 23.9 File capability declarations

MENUCTL is declared update-capable but is only ever chained (read). All other files
are declared keyed-input and only chain / read / setll operations are coded; there
are no write, update or delete operations against any file anywhere in the program.

### 23.10 Date handling

All dates are 8-digit year-month-day numbers. Today is fetched once per session
(DATGET + DATCHG + DATE10), converted once (DAT507 DMY to YMD) into the working
date, and prefills the remove date. The remove date is converted per search (DAT507
DMY to YMD) into the internal form used by the scan-stop comparison. Row display
dates are converted per row (three DAT507 calls per accepted row, YMD to DMY).

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SWS580 | Menu | Interactive enquiry programme (this module; no CLP staged) | Available -- staged with this module |
| SWS549 | SWS580 (Cmd 05) | Web new schedule print listing (receives the user number only) | Available (staged with S712) |
| SWS552 | SWS580 (on 'I' selection) | Schedule detail viewer | Not found |
| SGM527 | SWS580 (per row, school-filtered searches) | School access authority check (user number + school code; Y/N) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SWS580 | Date format validation (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SWS580 | Year-range validation; returns error flag and message | Available (staged in _SUBPROGRAMS) |
| DAT507 | SWS580 | Date format conversion (start-up, per search, three times per row) | Available (staged in _SUBPROGRAMS) |
| DATGET | SWS580 | System date retrieval | Available (staged in _SUBPROGRAMS) |
| DATCHG | SWS580 | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DATE10 | SWS580 | Screen system date with century | Available (staged in _SUBPROGRAMS) |
| GETGST | SWS580 | GST rate lookup for a code at a date (reads the VAT rate table) | Available (staged in _SUBPROGRAMS); the VAT rate table is not staged |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SWS580FM | SWS580 | Enquiry screen (display file: SCRN1 / SCRN2 / SCRN3) | Available -- staged with this module |
| Schedule file (list source) | SWS580 | Web schedule rows to list (read-only, keyed sequential) | Not found (definition not staged; fields inferred from usage) |
| Course unit master | SWS580 | Class type and course number per row | Available (staged in _SUBPROGRAMS) |
| Course master | SWS580 | Course short name and fee term code per row | Available (staged in _SUBPROGRAMS) |
| Fee term master | SWS580 | Months covered per row | Available (staged in _SUBPROGRAMS) |
| School master | SWS580 | School name resolution and school-filter validation | Available (staged in _SUBPROGRAMS) |
| Franchise/school master | SWS580 | Franchise validation and location name resolution | Not found (definition not staged) |
| Inventory calendar | SWS580 | Day-of-week code per row | Available (staged in _SUBPROGRAMS) |
| System options | SWS580 | GST code (question 7503) | Available (staged in _SUBPROGRAMS) |
| User profile | SWS580 | User number resolution | Available (staged in _SUBPROGRAMS) |
| School user authority | SWS580 | Start-up school-filter prefill | Logical staged in _SUBPROGRAMS; the physical file behind it Not found |
| Screen header control | SWS580 | Screen header record | Available (staged in _SUBPROGRAMS) |
| VAT rate table | via GETGST | GST rate per code and date | Not found |

### A.3 Not-found summary

SWS552 (the detail viewer opened by the 'I' selection), the schedule file (list
source), the franchise/school master, the school authority physical file and the
VAT/GST rate table are not staged. Everything else this module calls or reads is
staged in the shared sub-program staging area or with this module.

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced in the
staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SWS580.RPG | RPG | 01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580.RPG |
| SWS580FM.DSPF | DSPF | 01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580FM.DSPF |

Full text is in the staged source folder. Modification history as staged: created
by Janice Tay 04/12/2023 ("School Class Web Schedule To Upload Enq (NEW)"); the
display file carries a maintenance stamp of 30 May 2024 (TAYLH), matching the
'30054' change markers in the RPG sequence area; older display-file maintenance
stamps (1991 VINCENT, 2011 QPGMR) are present. Commented-out code is catalogued in
section 23.3.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 461 lines, 118 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| DATGET | SWS580 | Outbound call (start-up) | System date retrieval (once per session) |
| DATCHG | SWS580 | Outbound call (start-up) | Date format conversion with century (once per session) |
| DATE10 | SWS580 | Outbound call (start-up) | Screen system date with century (once per session) |
| DAT507 | SWS580 | Outbound call | Date format conversion: once at start-up (working date), once per search (remove date DMY to YMD), three times per accepted row (start, publish, remove display dates YMD to DMY) |
| SGM525 | SWS580 | Outbound call | Date format validation of the remove date (per search) |
| DAT506 | SWS580 | Outbound call | Year-range validation of the remove date (per search); writes its own error text |
| SWS549 | SWS580 | Outbound call (Cmd 05) | Web new schedule print listing; receives the user number only -- no school, franchise or date filters are passed |
| SWS552 | SWS580 | Outbound call (on 'I' selection) | Schedule detail viewer; receives user number, month, school id, school number, course unit, start date, start time. Program Not found in staging |
| SGM527 | SWS580 | Outbound call | School access authority check per candidate row, only when a school filter is entered |
| GETGST | SWS580 | Outbound call | GST rate lookup per load cycle (code + century + system date) |

Total CALL statements traced: 14 in SWS580 (DATGET x1, DATCHG x1, DATE10 x1,
DAT507 x5, SGM525 x1, DAT506 x1, SWS549 x1, SWS552 x1, SGM527 x1, GETGST x1), all
synchronous; no SBMJOB, no SBMPGM, no MSGJOBQ -- no asynchronous job submission
anywhere.

### D.2 File I/O

| File | Program | Access |
|---|---|---|
| SWS580FM | SWS580 | EXFMT search screen (SCRN1) each round; legend (SCRN3) written before display; subfile rows (SCRN2) written on load, chained/read during the selection scan, updated to clear a marker or reposition on a bad mark |
| MENUCTL | SWS580 | OPEN / CHAIN (single control record, not-found indicator untested) / CLOSE at start |
| MENUPRF | SWS580 | CHAIN by the signed-on profile once at start |
| SCHUALL1 | SWS580 | CHAIN by user number + 'Y' once at start |
| OPTIONS | SWS580 | CHAIN by question 7503 once at start |
| Schedule file | SWS580 | SETLL at high values then READ loop with scan-stop on the remove-date window, on every load; no update operation exists in the source |
| Course unit / course / fee term masters | SWS580 | CHAIN per listed row (nested found-branches) |
| School master | SWS580 | CHAIN once per school-only search; CHAIN per school-type row for name resolution |
| Franchise/school master | SWS580 | CHAIN once per franchise-only search; CHAIN per franchise-type row for name resolution |
| Inventory calendar | SWS580 | CHAIN per row (day-code computation) |
