# Add KIOSK Class From Class List
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S640 -- Add KIOSK Class From Class List
> **Primary Program:** KSC501 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S640 "Add KIOSK Class From Class List". The module lets a school administration user
select existing normal classes and push them onto the KIOSK course schedule, with an
upload date (from when the classes appear on the KIOSK) and a remove date (when they are
taken off). For each selected class the system computes the monthly fee, the available
seat count, and the student birth-date range (from the course unit age range), reserves
the KIOSK seats on the class master, and writes one KIOSK class schedule record per
class.

Every rule carries a one-line source evidence reference. Where the staged source cannot
prove a behaviour, the text says "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The KIOSK course schedule (file KSCKLD) is the list of classes exposed to the KIOSK
booking front end. It is populated and maintained by the KSC program family. This module
(S640 / KSC501) is a bulk load tool: instead of entering KIOSK classes one by one, the
user searches the class master (by school, course, course unit, month and/or day),
reviews the candidate list, marks the classes to upload, reviews the computed fee and
seat figures, and accepts. The system then, per accepted class:

- verifies the class still has vacant seats,
- resolves the monthly course fee for the class start date (store-specific fee first,
  all-store fee as fallback),
- reserves the KIOSK seat count on the class master (reserved count increases),
- computes the student birth-date from/to window from the course unit age range,
- writes one active KIOSK class schedule record (status "A") with upload date, remove
  date, fee, day/time, and audit fields.

The program has no CLP wrapper and no program-level authentication call; access control
is by menu and object authority, plus an in-program cross-school authorisation check
(SGM527) for the school of each class.

The program was written 28/12/2018 by Janice Tay and amended several times by TAYLH
(2019-2024); the amendment history is in the RPG header and is reflected in the rules
below and in the Technical Observations of the Functional Specification.

## 2. How to Access This Module

- Menu S640 "Add KIOSK Class From Class List" calls program KSC501 directly.
- There is no CLP wrapper and no program-level authority gate (no SGM580, no GETUSR).
  Access is enforced by the calling menu and IBM i object authority.
- Inside the program, the user must hold school access authority (checked by SGM527)
  for the school entered on the search screen and for the school of every candidate
  class; classes in schools the user is not authorised for are filtered out of the
  candidate list.

## 3. User Stories

Short list; full stories with acceptance criteria are in `KSC501-User-Stories.md`.

1. US-001 -- Run the module from menu S640 (menu/object authority only).
2. US-002 -- Enter and validate the KIOSK upload date and remove date.
3. US-003 -- Search candidate classes by school, course, course unit, month and day.
4. US-004 -- Have obviously unsuitable classes filtered out of the candidate list.
5. US-005 -- Select classes to upload and see their fee and seat figures.
6. US-006 -- Adjust the KIOSK seat allocation per class, within the available seats.
7. US-007 -- Accept and write the KIOSK class schedule records with seat reservation.
8. US-008 -- Be protected against concurrent edits of the class master (record lock).
9. US-009 -- Load a second batch with a new upload/remove date window.

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only
The module runs without a CLP wrapper and the RPG contains no authentication call
(neither the school user authority program nor a user group check). Only IBM i object
authority and the calling menu gate access to the program itself.
Source: KSC501.RPG (whole file -- no CALL SGM580 / GETUSR); no CLP staged in
`01_SOURCE_FILE\KSC501_Add_KIOSK_Class_From_Class_List\`.

### BR-002: Cross-School Authorisation Check (SGM527) Applies Twice
The user's school access authority is checked (a) for the school entered on the search
screen -- failure shows "You are not authorised to access this school." and blocks the
search; and (b) for every candidate class found -- classes in schools the user is not
authorised for are silently excluded from the candidate list.
Source: KSC501.RPG lines 407-416 (entry check, SGM527 with user + school, error 07)
and lines 901-908 (per-record check in subroutine LDSFLE, record skipped on "N").

### BR-003: KIOSK Upload Date Is Mandatory, Valid, And On/After Today
The KIOSK upload date must not be blank, must be a valid calendar date in DDMMYYYY
format, must pass the year-range check, and must be on or after the system date
(prior to 02/07/2019 the rule was strictly after; it was relaxed to on-or-after).
Source: KSC501.RPG lines 180-219 (ERR,08 / ERR,11 / ERR,12; active comparison at line
215 IFLT system date; commented-out IFLE line 214 shows the 19/06/2019 version).

### BR-004: KIOSK Remove Date Is Mandatory, Valid, In The Future, And After Upload
The KIOSK remove date must not be blank, must be a valid calendar date, must pass the
year-range/future check (helper SST510 returns its own error text), must be later than
the upload date, and must be strictly after the system date (rule added 03/01/2024).
Source: KSC501.RPG lines 223-267 (ERR,09 / ERR,11 / ERR,10; future check at lines
263-267, ERR,17).

### BR-005: The Search Defaults To The Upload Date's Month
If the user does not enter a year/month on the search screen, the month defaults to the
upload date's month and the candidate window defaults to the first day of that month
through 30 days after. If a month is entered, it must be between 01 and 12 and must
not be before the current system month ("Yr/Month must be greater than system month.").
Source: KSC501.RPG lines 274-282 (default window from upload date month), lines
465-479 (month validation, ERR,03 / ERR,06), lines 515-521 (window rebuild from entered
month).

### BR-006: Only Active Normal Classes Are Candidates
A class appears in the candidate list only if its class status is "A" (active) -- any
other status is skipped (before 11/04/2024 only status "D" was skipped) -- and its class
type is "N" (normal). Classes that cannot be matched to a course unit, a course, or a
class master record are also skipped.
Source: KSC501.RPG lines 796-805 (status check, with 110424 amendment), lines 840-846
(course unit and course chain lookups, skip on miss), lines 823-824 (class master
chain).

### BR-007: The Class Date Window Must Overlap The Upload Window
A candidate class is skipped unless its actual start date is at or after the upload
date and before the remove date, and its actual end date is at or after the upload date
and at or after the remove date. In other words, the class must still be running
throughout the period it would appear on the KIOSK. (The "class actual start date <=
remove date" condition was added 18/04/2023; the end-date-vs-upload-date condition was
added 11/04/2024.)
Source: KSC501.RPG lines 807-814 (skip conditions 020719 / 180423 / 110424).

### BR-008: Classes Already On The KIOSK Are Excluded
If an active KIOSK class schedule record (status "A") already exists for the class, the
class is not offered as a candidate, so a class cannot be loaded onto the KIOSK twice.
Source: KSC501.RPG lines 816-818 (chain on class number + status "A" against the active
KIOSK schedule logical view; skip when found).

### BR-009: Vacant Seats Must Exist
A class is skipped when its seat balance (class size minus current enrolment minus
reserved count) is zero or less. The class release-status filter that used to skip
unreleased classes ("N") was removed on 10/04/2023 and is commented out.
Source: KSC501.RPG lines 827-833 (balance computation and skip), lines 835-838
(commented-out release status check).

### BR-010: The Course Must Be A KIOSK-Enabled Course
When a course short name is entered (mode 1), it must resolve to a course master
record, and the course must exist in the KIOSK course schedule header with status "A"
(active); otherwise "This course not allow for KIOSK class schedule." is shown and the
search is blocked (entry validation, added 12/04/2024). The same gate also runs
per-record inside the candidate-list build (added 12/04/2024): a candidate whose course
has no KIOSK course header record, or whose header status is not "A", is silently
skipped; this also covers mode 2 candidates, since mode 2 has no course field to check
at entry.
Source: KSC501.RPG lines 419-443 (entry check, ERR,18; active), lines 847-853
(per-record check; active, silent skip).

### BR-011: Day Code Validation (Including The "?" Popup)
An entered day-of-week code must exist in the day-code reference table (SZDAYC).
Entering the literal "?" opens the day-code popup to pick a valid code; if the user
cancels the popup, the previous day value is restored. When a day is specified it is
used to match (or, failing forward matches, to walk back to) the class schedule row.
Source: KSC501.RPG lines 483-510 (TBLF03 popup and TBLF04 validation, ERR,04), lines
921-956 (schedule row match / read-back on class number + day).

### BR-012: Course Unit Must Have A Valid Age Range (Selected Rows)
For every selected class, the course unit must have an age group master record (error
"Course unit age group record not found.") and that record must carry a usable age range
(both bounds zero or the upper bound lower than the lower bound is rejected with
"Course unit does not have age range in age group master.").
Source: KSC501.RPG lines 567-583 (SGMCCA chain, ERR,14 / ERR,13, row flagged in the
subfile).

### BR-013: Monthly Fee Is Store-Specific First, All-Store Second; No Fee Means No Load
The KIOSK monthly fee is looked up in the course unit fee table by course unit + school
+ payment period, for a fee record whose effective period contains the class actual
start date; if no store-specific fee matches, the all-store fee (school = zero) is
tried. Fee = tuition + facility + miscellaneous + additional service components, without
GST. If no fee record matches at all (fee stays zero), the class is silently skipped and
no KIOSK record is written for it.
Source: KSC501.RPG subroutine GETFEE, lines 1079-1132; skip on zero fee at lines 611-614.

### BR-014: KIOSK Allocation Cannot Exceed Available Seats
On the review screen the KIOSK seat count defaults to the available seats (class size
minus current enrolment minus reserved count) and is editable; it may be reduced but
not raised. An allocation larger than the available seats is rejected with
"Allocate count to KIOSK cannot > allow count."
Source: KSC501.RPG subroutine CRTLS6 lines 1020-1025 (default allocation = size -
current - reserved), review validation lines 639-648 (ERR,15).

### BR-015: The Class Master Update Is Guarded By A Record Lock Handler
Before reserving seats, the program chains the class master record for the class. When
the record is found (the normal case) it invokes the record lock audit handler (DEV500,
warning message "Determine who is using CLASS Master before re-do.") and then returns
to the first screen, abandoning the remaining writes of the batch; when the chain does
not find the record, the reserved count is increased by the KIOSK allocation and the
class master is updated. DEV500 is staged (JDA "AUDIT RECORD LOCK MESSAGES" handler,
written 28/03/1989): it displays a lock message screen where the user may cancel the
request (Cmd 1, allowed here because the program passes 'Y'), display who holds the
record (Cmd 3, which calls DEV504CL), or retry (Cmd 5). KSC501 does not inspect the
returned key -- after DEV500 returns, control unconditionally goes back to the first
screen. Consequence, as written: for a class whose master record exists (the normal
case) acceptance shows the lock message and stops, and the seat reservation and the
KIOSK record write only execute on the not-found branch. This asymmetry is a critical
source-level finding; see the Functional Specification, Technical Observations.
Source: KSC501.RPG lines 664-684 (chain, DEV500 call, GOTO START, N-not-found update);
DEV500.RPG (staged in 01_SOURCE_FILE\_SUBPROGRAMS, keys 1/3/5, DEV504CL call).

### BR-016: One Active KIOSK Schedule Record Per Class With Full Audit Trail
Each accepted class produces one KIOSK class schedule record: status "A", KIOSK start
date = upload date, KIOSK remove date = remove date, class actual start date, day,
start/end time, monthly fee, course/course unit/short names, payment period, period
months, class number, allocated KIOSK count (also stored as the balance count), and
create and update audit fields = current user, system date and time.
Source: KSC501.RPG lines 685-718 (record build and WRITER), subroutine INTCLD lines
1048-1075 (initialisation).

### BR-017: Student Birth-Date Window Comes From The Course Unit Age Range
For each written class, the birth-date-from (oldest student) is computed by subtracting
the age-range upper bound (in months) from the class actual start date, and the
birth-date-to (youngest student) by subtracting the age-range lower bound (in months)
from the same date. Where the age-range upper bound is 13 or higher, the birth-date-from
is set to zero (unrestricted). The month delta is capped at 999 months (about 83 years).
The 31/07/2019 amendment normalised the computed birth-date-from to the first day of its
month: the computed 6-digit date is copied to a working field, the day of month is set
explicitly to 01, and the result is copied back (active code, lines 1245-1248).
Source: KSC501.RPG subroutine CMPBFD, lines 1179-1289 (230124 amendment for age >= 13;
310719 day normalisation, active day=01 assignment at line 1247).

### BR-018: After A Load, The User Returns To The Date Screen For The Next Batch
After writing the accepted records (or after any interruption), the program returns to
the first screen (upload/remove date entry) so that a further batch with a different
date window can be loaded in the same session. Cmd 01 on any screen ends the program.
Source: KSC501.RPG line 724 (GOTO START after the write loop), lines 170-176 and
632-633 (Cmd 01 exits at START / SCR02).

### BR-019: Two Search Modes Are Available (School/Course/Unit/Month/Day and School/Class Number)
The program supports two search modes: mode 1 (school / course / course unit / month /
day) and mode 2 (school / class number). The mode indicator is initialised to mode 1
every time the search screen is entered (lines 288-290). Cmd 05 swaps the entered
school and class-number values and toggles the mode (lines 384-390); Cmd 04 opens the
"Display Available Searches" overlay (SCRN4) where the user selects a key description,
which is then applied through the same toggle path (subroutine KEYS, lines 1322-1343).
Both commands go through subroutine TOGGLE, which wraps the mode between 1 and 2
(lines 1155-1158) and sets the 41/42 indicators that enable the mode-1 or mode-2 screen
fields. In mode 2 the candidate list is read from SGMCLML4 (store + class number,
line 791) and the school number is validated (lines 525-539).
Source: KSC501.RPG lines 350-356 (Cmd 04, active), 382-390 (Cmd 05, active), 288-290
(mode initialised to 1), 1147-1173 (subroutine TOGGLE), 1317-1343 (subroutine KEYS),
525-540 (mode 2 school validation), 791 (mode 2 candidate read); KSC501FM.DSPF lines
214-218 (Cmd 04 / Cmd 05 legend on SCRN3), 174-187 (mode 2 fields, protected in mode 1).

### BR-020: Internal User Number Comes From The Menu Preference File
The user's internal user number (used for the authorisation checks and written as the
audit user) is resolved by chaining the menu preference file on the signed-on user ID.
When the user has no menu preference record, the internal user number is zero and the
default-school lookup (school-user-all logical, user + "Y") yields no school; the
screen still opens and validation then drives the outcome.
Source: KSC501.RPG lines 113-118 (MENUPRF chain, INUSR# = 0 on miss), lines 117-118
(SCHUALL1 chain for default school).

## 5. Process Flow

> **Figure 1 -- Process Flow** (rendered image to be created separately:
> `diagrams/fig1_process_flow.jpg`)

```mermaid
flowchart TD
    A[Menu S640 Add KIOSK Class From Class List] --> B[KSC501 direct, no CLP]
    B --> C[Resolve internal user number and default school]
    C --> D[Screen 0: enter KIOSK upload date and remove date]
    D --> E{Dates valid: upload >= today, remove in future and after upload}
    E -- no --> D
    E -- yes --> F[Screen 1: search by school, course, unit, month, day]
    F --> G{School exists and user authorised for it}
    G -- no --> F
    G -- yes --> H{Course entered: valid and KIOSK-enabled and active}
    H -- no --> F
    H -- yes --> I[Build candidate class list]
    I --> J[Skip inactive, non-normal, date-mismatched, already-on-KIOSK, zero-vacancy classes]
    J --> K{Candidate list not empty}
    K -- no --> F
    K -- yes --> L{User marks classes with X, no age range errors}
    L -- error --> F
    L -- ok --> M[Build review list: fee lookup, default KIOSK count = available seats]
    M --> N{Review screen: KIOSK count within available seats}
    N -- no --> M
    N -- yes --> O[Cmd 07 Accept: per class, lock-check class master, reserve seats, write KIOSK record]
    O --> P[Return to Screen 0 for next batch or Cmd 01 to end]
```

## 6. Validation Rules

| # | Rule | Screen | Error text (from source) |
|---|---|---|---|
| V01 | KIOSK upload date not blank | Date entry | Kiosk upload date must not be blank. |
| V02 | Upload date valid DDMMYYYY | Date entry | Invalid Date keyed in ! |
| V03 | Upload date within year range | Date entry | Invalid Date keyed in ! |
| V04 | Upload date on or after system date | Date entry | Kiosk upload date must be >= system date. |
| V05 | KIOSK remove date not blank | Date entry | Kiosk remove date to must not be blank. |
| V06 | Remove date valid DDMMYYYY | Date entry | Invalid Date keyed in ! |
| V07 | Remove date year range / future | Date entry | (text supplied by helper SST510) |
| V08 | Remove date after upload date | Date entry | Kiosk remove date cannot be EARLIER than Kiosk upload date. |
| V09 | Remove date greater than system date | Date entry | Kiosk remove date must be greater than system date. |
| V10 | School number entered and exists in school table | Search | Please enter valid school number. |
| V11 | User authorised for entered school (SGM527) | Search | You are not authorised to access this school. |
| V12 | Course short name resolves to a course | Search | Please enter valid course. |
| V13 | Course exists in KIOSK course header, status A | Search | This course not allow for KIOSK class schedule. |
| V14 | Course unit short name resolves to a unit | Search | Please enter valid course unit. |
| V15 | Month between 01 and 12 | Search | Please enter valid month. |
| V16 | Month not before current system month | Search | Yr/Month must be greater than system month. |
| V17 | Day code valid in day-code table | Search | Please enter valid day code. |
| V18 | Selected course unit has age group record | Selection | Course unit age group record not found. |
| V19 | Selected course unit has usable age range | Selection | Course unit does not have age range in age group master. |
| V20 | KIOSK count within available seats | Review | Allocate count to KIOSK cannot > allow count. |
| V21 | Class master record not locked by another user | Accept | Determine who is using CLASS Master before re-do. |

Note: the "to" in V05 is the verbatim wording from the source (typo preserved).

## 7. Data Entities

Business names; physical file name in parentheses.

- Class Master (SGMCLS) -- classes, seat size, current enrolment, reserved count; updated in this module.
- Class Schedule (SGMCLJ / SGMCLJL1) -- per-class schedule rows: day, start/end time, studio, teacher.
- Class Master Search Logical (SGMCLM / SGMCLML1 / SGMCLML4) -- search-key views over the class master used to build the candidate list.
- Course Master (SGMCCT / SGMCCTL1) -- courses and course short names.
- Course Unit Master (SGMCU / SGMCUL1) -- course units and unit short names.
- Course Unit Additional Info (SGMCCA) -- age range per course unit.
- Course Unit Fee (SGMCUF) -- monthly fee per course unit / school / period, with effective date window.
- School Fee Term Table (SGMFTM) -- period months per course (payment period -> number of months).
- KIOSK Course Schedule Header (KSCCSH) -- courses enabled for the KIOSK, with status.
- KIOSK Class Schedule (KSCKLD / KSCKLDL1) -- the KIOSK class list; written by this module.
- Teacher Master (STCMST) -- teacher names (first/last/other) for display.
- School User All Logical (SCHUALL1) -- user-to-default-school resolution.
- Menu Preference (MENUPRF) -- signed-on user ID to internal user number.
- Screen Control (MENUCTL) -- screen header.
- School Table (TBLSTR) -- valid school numbers.
- GST/Invoice Date (INVDAT) -- current GST date (retrieved at start-up; not otherwise used for logic in this module).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose in this module |
|---|---|
| DAT508 | Get system date (DDMMYYYY) |
| DAT507 | Date format conversion (DMY to YMD and YMD to DMY) |
| SGM525 | Calendar date validity (DDMMYYYY) |
| DAT506 | Date year-range validation |
| SST510 | Remove date year-range / future validation (supplies its own error text) |
| SGM526 | School number search popup (Cmd 02) |
| SWS562 | Course unit short name search (Cmd 03) |
| SWS561 | Course code short name search (Cmd 06) |
| SGM527 | School access authority check (entry and per candidate record) |
| TBLF03 | Day-code popup ("?" key) |
| TBLF04 | Day-code table validation |
| ARR004 | Teacher name assembly (first + last + other) |
| DATCHG | Date format conversion (YMD to MDY, MDY to YMD) |
| DATE06 | Subtract months from a date (birth-date computation) |
| DAT512 | Build 8-digit YYYYMMDD from century + 6-digit date |
| DEV500 | Record lock handler for the class master at accept time |
| SGM601 | Class detail popup (active; "I" selection on a candidate row, line 590) |

### Database Files Used

| File | Access |
|---|---|
| KSCKLD (with KSCKLDL1) | Read (dedupe check) and Write (new KIOSK records) |
| SGMCLS | Read + Update (reserved count) |
| SGMCLM / SGMCLML1 / SGMCLML4 | Read (candidate search) |
| SGMCLJ / SGMCLJL1 | Read (schedule rows) |
| SGMCCT / SGMCCTL1 | Read |
| SGMCU / SGMCCUL1 | Read |
| SGMCCA | Read |
| SGMCUF | Read |
| SGMFTM | Read |
| KSCCSH | Read (course gate) |
| STCMST | Read (teacher names) |
| SCHUALL1 | Read (default school) |
| MENUPRF | Read (internal user number) |
| MENUCTL | Read (screen header) |
| TBLSTR | Read (school validity) |
| INVDAT | Read (current GST date) |

## 9. Security and Authorization

- No program-level gate: the module is called directly from the menu with no CLP and no
  SGM580/GETUSR call; IBM i object authority and the menu are the access control.
- In-program school authorisation (SGM527) is enforced twice (BR-002): on the entered
  search school and per candidate class.
- Audit: every KIOSK record written carries create and update user (internal user
  number from MENUPRF), system date, and time.
- Concurrency: the class master write is preceded by a record lock handler call
  (BR-015); on the locked-record path the program aborts back to the first screen.

## 10. Error Messages

Verbatim from the source (KSC501.RPG lines 1348-1366):

| # | Text |
|---|---|
| 01 | Please enter valid school number. |
| 02 | Please enter valid course unit. |
| 03 | Please enter valid month. |
| 04 | Please enter valid day code. |
| 05 | Please enter valid course. |
| 06 | Yr/Month must be greater than system month. |
| 07 | You are not authorised to access this school. |
| 08 | Kiosk upload date must not be blank. |
| 09 | Kiosk remove date to must not be blank. |
| 10 | Kiosk remove date cannot be EARLIER than KIOSK upload date. |
| 11 | Invalid Date keyed in ! |
| 12 | Kiosk upload date must be >= system date. |
| 13 | Course unit does not have age range in age group master. |
| 14 | Course unit age group record not found. |
| 15 | Allocate count to KIOSK cannot > allow count. |
| 16 | Determine who is using CLASS Master before re-do. |
| 17 | Kiosk remove date must be greater than system date. |
| 18 | This course not allow for KIOSK class schedule. |

## 11. Known Gaps and Business Risks

1. **Class-master update asymmetry (BR-015).** As written, the reserved-count increase
   executes only when the class master chain does NOT find the record; on the found
   (normal) path the program calls DEV500 and returns to the first screen. The internal
   behaviour of DEV500 is not staged here, so the net effect (whether seats are ever
   reserved, and whether writes are silently abandoned) is: Unable to determine from
   source code. This is the single biggest data-integrity question in the module and
   should be confirmed with the source owner.
2. **Silent skips.** Classes with no resolvable monthly fee (BR-013) and classes that
   fail the many candidate filters (BR-006..BR-009) are skipped without any on-screen
   message; a user can accept a batch that produces fewer KIOSK records than selected.
3. **No program-level authentication (BR-001).** Only menu/object authority plus the
   SGM527 school checks protect the module; there is no per-program access level.
4. **Partial batch on lock abort (BR-015/BR-016).** If the accept-time processing
   interrupts (lock path returns to start), earlier classes in the same acceptance may
   already have been written with no rollback; only the dedupe check (BR-008) prevents
   a simple reload from duplicating.
5. **Search helper SWS562 (course unit short name search) is not staged** in
   01_SOURCE_FILE, so its selection behaviour is: Unable to determine from source
   code. The physical definitions of KSCCSH (KIOSK course header) and SGMCU (course
   unit master) are also not staged; their field detail is taken from usage in
   KSC501.RPG only.
6. **Mode 2 school validation message mismatch.** In mode 2 (school / class number,
   BR-019) a school number that is not in the school table raises the "Please enter
   valid course unit." text (message index ERR,2, line 535) -- a message/index mismatch
   in the staged source.

## 12. Considerations for Modernisation

1. Replace the fixed-format subfile screens with a paged grid; keep the two date
   screens as a single header with the class grid below.
2. Centralise date rules (upload/remove) into one validation service instead of four
   separate helper calls (SGM525, DAT506, SST510, system-date compare).
3. Make the class-master reservation atomic with the KIOSK write (single transaction /
   DB constraint) and surface lock errors per row instead of aborting the whole batch.
4. Add a "skipped classes" summary so users can see why a selected class was not loaded
   (no fee, no vacancy, already on KIOSK).
5. The mode-2 (school/class number) search and the Cmd 04 / Cmd 05 key toggles are
   functional (BR-019); modernise or retire them deliberately, and fix the mode-2
   school validation message index (Known Gap 6).
6. Keep the KSCCSH course gate at entry and per candidate record (already the case)
   and document the KIOSK enabled-course list as master data.

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2; generated from staged source KSC501.RPG (1,366 lines) and KSC501FM.DSPF (362 lines), S640 batch. |
