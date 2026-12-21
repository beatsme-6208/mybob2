# KIOSK Class Maintenance
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S641 -- KIOSK Class Maintenace (screen title: "KIOSK Class Maintenance")
> **Primary Program:** KSC504 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S641 "KIOSK Class Maintenace" (program KSC504, screen title "KIOSK Class Maintenance").
The module lets a school administration user review the classes that are (or will be)
published on the KIOSK course schedule, and maintain the KIOSK remove date and the
KIOSK balance (reserved seat count) per class. When the user presses Cmd 07
("Update and Upload to KIOSK"), the program updates the KIOSK class list and the
class master reserved count, and synchronises the KIOSK course schedule file
(update, delete, or add via KSC510).

Every rule carries a one-line source evidence reference (line numbers refer to the
staged `KSC504.RPG`, 961 lines). Where the staged source cannot prove a behaviour,
the text says "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. Screens And Commands
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Change Markers and Modification History
12. Version History

## 1. System Overview

KSC504 is an interactive OPM RPG program (961 lines, written 15/01/2019 by Janice
Tay, amendments by TAYLH 2019-2025) with no CLP wrapper. It:

- Displays a subfile list of KIOSK class list records (file KSCKLD) filtered by
  school, course code, publish date range and record status.
- Lets the user open the maintenance detail screen for a selected record and edit
  the KIOSK remove date and the KIOSK balance count.
- On "Update and Upload to KIOSK" (Cmd 07 on the detail screen): updates the
  KIOSK class list (remove date, balance, allocated count, status, audit fields),
  adjusts the class master reserved count, and synchronises the KIOSK course
  schedule (file KSCKSD) -- updating, deleting, or adding (via program KSC510) the
  schedule record.

## 2. How to Access This Module

The user opens menu S641 "KIOSK Class Maintenace". The menu starts program KSC504
directly; there is no CLP wrapper staged and the RPG contains no program-level
authentication call (no SGM580, no GETUSR). Access is therefore gated by the menu
and IBM i object authority only (see BR-001). School-level access is additionally
checked inside the program via the cross-school authority check (SGM527).

## 3. Screens And Commands

**Screen 1 -- KIOSK Class Maintenance list (SCRN1 control, SCRN2 subfile,
SCRN3 subfile command):**

| Item | Detail |
|---|---|
| School | 3-digit input; blank means all authorised schools (lookup text DSC 01) |
| Course Code | 8-char short-name input with course description echo; blank means all courses (DSC 02) |
| Publish Date From / To | DDMMYYYY date pair (system date is shown in the screen header) |
| Or Rec Sts | 1-char record status: 'A' = Active, 'I' = Inactive, blank = all (DSC 03); text echo from status table; defaults to 'A' |
| Subfile rows | selection code (M/L), school, publish date, remove date, class number, course unit, day, start time, peak flag, class date, allocated/registered/balance counts, record status |
| Cmd 01 | Return (exit the program) |
| Cmd 02 | School search (cycles the user's authorised schools) |
| Cmd 03 | Course search (cycles course short names) |
| Cmd 07 (list) | Labelled "Cmd 07 = Accept" on the subfile command area (stale label from the 19/06/2019 change); the RPG main loop has no Cmd 07 handler, so it has no effect on the list screen |
| Row code 'M' | Maintain Schedule Details (opens the detail screen) |
| Row code 'L' | View Class Details (class info popup via SGM601) |

**Screen 2 -- Maintain KIOSK Class Schedule (SCRN4):**

| Item | Detail |
|---|---|
| Display-only fields | school, school name, course unit, unit description, course short name, day (+ day text), start/end time, payment period, class number, class type, KIOSK allocated/balance counts, class publish date, birth-date from/to, class date, created/updated by (date/time/user/name), record status text, class size counts (max/active/reserved) |
| Editable fields (only when the edit condition of BR-015 holds) | Remove Date, KIOSK balance count |
| Cmd 01 | Return to the list screen |
| Cmd 03 | View Class Details (class info popup via SGM601) |
| Cmd 07 | Update and Upload to KIOSK (shown only when the record is editable) |

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only
The module runs without a CLP wrapper and the RPG contains no authentication call
(neither SGM580 nor GETUSR). Only IBM i object authority and the calling menu gate
access to the program itself.
Source: KSC504.RPG (whole file -- no CALL SGM580 / GETUSR); no CLP staged in
`01_SOURCE_FILE\KSC504_KIOSK_Class_Maintenace\`.

### BR-002: Internal User Number Comes From The Menu Preference File
The signed-on user ID is looked up in the menu user preference file to obtain the
internal user number. If the user has no menu preference record, the internal user
number is treated as zero (which makes the school search and the cross-school
authority checks fail or return nothing). The internal user number is also written
to all update audit fields.
Source: KSC504.RPG lines 73-75 (CHAIN MENUPRF by USERID; not-found sets user
number to 0), line 882, line 894, line 917 (audit user = internal user number).

### BR-003: The User's Default School Is Picked Up At Start-Up
If the user's school authorisation list holds a record with the default flag 'Y',
that school number is pre-filled in the School field at start-up (and the school
name is resolved from the school table). Otherwise the School field starts blank.
Source: KSC504.RPG lines 52-54 (key = user number + 'Y'), lines 77-82.

### BR-004: The Record Status Filter Defaults To 'A' (Active)
At start-up the "Or Rec Sts" field is initialised to 'A' (Active) and its text
echo is resolved from the status value table. The user may change it to 'I'
(Inactive) or blank it for all records.
Source: KSC504.RPG lines 104-105, lines 116-118 (status table lookup, table name
SZSTSF).

### BR-005: School Search Cycles The User's Authorised Schools
Cmd 02 calls the authorised-school search (SGM526) with the internal user number;
holding Cmd 02 cycles through the schools the user is authorised for. Each selected
school replaces the School field and forces a re-search of the list.
Source: KSC504.RPG lines 140-149.

### BR-006: Course Search Cycles Course Short Names
Cmd 03 calls the course short-name search (SWS561) with the internal user number
and the current course code as a starting point. When a course is returned, its
number and description are resolved from the course control file and the list is
re-searched. If the returned short name is not found in the course control file,
the Course Code field is cleared.
Source: KSC504.RPG lines 153-172.

### BR-007: The School Filter Must Be Entered, Must Exist, And The User Must Be Authorised For It
Before any search the program validates the School field: it must not be blank
("Please enter valid school number."); the school number must exist in the school
table (same message); and the cross-school authority check (SGM527) must return OK
for the user + school, otherwise "You are not authorised to access this school."
is shown and the field is highlighted. The search does not run until all three
checks pass.
Source: KSC504.RPG lines 175-200 (ERR 01, ERR 03, SGM527 call).

### BR-008: The Course Filter Is Optional; If Entered It Must Exist
A blank Course Code means "all courses" (screen text DSC 02). If a course short
name is entered, it must exist in the course control file, otherwise "Please enter
valid course code." is shown and the field is highlighted.
Source: KSC504.RPG lines 203-216 (ERR 02).

### BR-009: At Least One Of Publish Date From / To / Record Status Must Be Specified
If Publish Date From, Publish Date To and the Record Status are all blank, the
search is rejected with "Please enter publish date from & date to or status."
Source: KSC504.RPG lines 219-225 (ERR 04, fields 22 and 23 highlighted).

### BR-010: The Publish Date Pair Is Entered Together And Each Date Must Be Valid
If a To date is entered without a From date, "Please enter publish date from." is
shown; if a From date is entered without a To date, "Please enter Publish date to"
is shown. Each entered date must be a valid DDMMYYYY date ("Date must be in
DDMMYYYY format." via SGM525) and must pass the year-range check (DAT506 supplies
its own message). The To date must be on or after the From date ("Publish date to
must be >= Publish date from.").
Source: KSC504.RPG lines 228-309 (ERR 05-08, SGM525 and DAT506 calls, date
conversion via DAT507).

### BR-011: The Record Status Must Be 'A', 'I' Or Blank; Choosing Inactive Clears The Dates
The status must be a valid code in the status value table (table SZSTSF, checked
via TBLF04); otherwise "Please enter 'A'-Active, 'I'-Inactive or blank for all."
is shown. If the status is 'I' (Inactive), both publish dates are cleared and the
list is re-searched immediately, so an Inactive search ignores dates.
Source: KSC504.RPG lines 312-332 (TBLF04 check, ERR 17), lines 334-341 (change
marker 180619: date fields zeroed and immediate re-load for status 'I').

### BR-012: List Filters
The KIOSK class list is scanned from the selected school forward and a record is
displayed only when all of the following hold:

1. Record status equals the chosen status (blank status = all records).
   Source: KSC504.RPG lines 414-417.
2. When both publish dates are entered: the record's KIOSK remove date is after
   the publish-from date AND the class start date is on or before the
   publish-to date. (The 18/06/2019 change replaced the earlier "remove date is
   not on/before publish-to" test with the "class start date is after
   publish-to" test.)
   Source: KSC504.RPG lines 419-426 (change marker 180619 line 423).
3. When a school is selected: records of other schools are not displayed (the
   search stops at the next school). When the School field is blank (all schools),
   every record's school is individually checked with SGM527 and records in
   schools the user is not authorised for are silently skipped.
   Source: KSC504.RPG lines 428-431 (school stop), lines 433-443 (per-record
   SGM527 check).
4. When a course code is entered, the record's course short name must match.
   Source: KSC504.RPG lines 445-448.

### BR-013: On The First Display The Publish Date Fields Are Auto-Filled With The Displayed Range
On the very first list load only, the program remembers the earliest class start
date and the latest KIOSK remove date among the displayed records and fills the
Publish Date From / To fields with that range (DDMMYYYY). Subsequent user
re-searches use whatever the user has in those fields.
Source: KSC504.RPG lines 485-508 (first-time min/max tracking), lines 514-531
(range written back to the screen date fields).

### BR-014: Row Selection Codes -- 'M' Maintain, 'L' View Class Details
On each displayed subfile row the user may enter a selection code: 'M' opens the
Maintain Schedule Details screen for that record; 'L' displays the class
information popup (SGM601) for the row's class number. The selection code is
cleared after processing, and the subfile row is written back.
Source: KSC504.RPG lines 353-373; KSC504FM.DSPF lines 114, 121-123 (screen
prompts "'L' = View Class Details", "'M' = Maint Schedule Details").

### BR-015: The Detail Screen Is Editable Only For An Active Record With A Future Remove Date
The detail screen (SCRN4) chains the KIOSK class list by class number plus status
'A' (key list KCLS, added by the 11/09/2025 change). The Remove Date and the
KIOSK balance fields are editable only when the record is found AND its KIOSK
remove date is after the system date AND its status is 'A' (the 18/09/2021 change
removed the earlier additional requirement that the balance be greater than
zero). In every other case the screen is display-only and Cmd 07 is not shown.
Source: KSC504.RPG lines 61-64 (key list KCLS), lines 575-600 (edit indicator
set/not-set; change marker 180921 at line 597-598 removed the balance>0 test);
KSC504FM.DSPF lines 225-230 (Remove Date editable only under the edit indicator),
lines 184-190 (balance editable under the same indicator), line 241 (Cmd 07
prompt under the same indicator).

### BR-016: Remove Date Validation On The Detail Screen
When the record is editable, the new Remove Date must: not be blank ("Kiosk
remove date to must not be blank."); be a valid DDMMYYYY date ("Date must be in
DDMMYYYY format." via SGM525); pass the year-range check (DAT506); be on or after
the class publish date ("Remove date must be >= Publish date."); and be on or
after the system date ("Remove date must be >= System date.").
Source: KSC504.RPG lines 721-768 (ERR 09, 08, 13, 14).

### BR-017: The New KIOSK Balance May Not Exceed The Available Seats
If the KIOSK balance is changed, the program computes available seats as: class
maximum size minus active count minus reserved count minus waiting count (all from
the class master counts program SGM695). If the new balance exceeds the available
seats, "New Kiosk balance > balance count in class master." is shown and the
update is blocked. (The 12/08/2021 change removed the waiting count from the
class master reserved-count formula, but the waiting count is still deducted in
this availability check.)
Source: KSC504.RPG lines 771-782 (ERR 11); change marker 120821 at line 890
(ADD waiting to reserved removed from the class master update).

### BR-018: If The Remove Date Is Today, The Balance Must Be Zero
If the new Remove Date equals the system date and the KIOSK balance is not zero,
"Remove date is today, balance must be zero." is shown and the update is blocked.
Source: KSC504.RPG lines 784-791 (ERR 15).

### BR-019: Update And Upload Is Blocked While A KIOSK Registration Is In Process
On the first Cmd 07 for a detail screen, if the record already exists on the
KIOSK course schedule and its KIOSK reserve count is greater than zero, "KIOSK
reserve count >0. KIOSK reg is in process.Pls chk." is shown and the update is
blocked for that screen session (the check is not repeated after the first
attempt).
Source: KSC504.RPG lines 811-822 (ERR 12, "Skip chk" indicator set after the
first attempt).

### BR-020: Class Master Lock Handling With Retry Or Unlock
When Cmd 07 is accepted, the class master record is chained. If it is locked by
another job, the shared lock/message program (DEV500) displays a warning
("Determine who is using class master before pressing Cmd 05.") and asks the user
to retry or unlock. If the user retries, the chain is attempted again; if the user
unlocks, the record is unlocked and the update is abandoned (back to the detail
screen with no write).
Source: KSC504.RPG lines 824-846 (ERR 18, DEV500 call, RETRY loop, UNLCK on
unlock answer).

### BR-021: KIOSK Class List Update
The KIOSK class list record (chained by class number + status 'A') is updated only
when the remove date or the balance actually changed. The update writes: new
remove date, new balance, allocated count = new balance + registered count; if
the new remove date equals the system date OR the new balance is zero, the
record status is set to 'I' (Inactive) and the stored remove date is set to the
system date; and the updated-by date/time/user audit fields.
Source: KSC504.RPG lines 862-885 (UPDREC subroutine; inactivate condition at
lines 875-876: new remove date = system date OR new balance = 0; line 878,
change marker 020719: on inactivation the stored remove date is set to the
system date).

### BR-022: Class Master Reserved Count Absorbs The New KIOSK Balance
The class master record is updated with: reserved count = existing reserved count
plus the new KIOSK balance (the waiting count is no longer added, change of
12/08/2021), and the updated-by date/time/user audit fields.
Source: KSC504.RPG lines 887-896 (change marker 120821 at line 890).

### BR-023: KIOSK Course Schedule Upload (Existing Record)
If the class already has a KIOSK course schedule record and the remove date or
balance changed: when the new balance is zero OR the new remove date is today,
the schedule record is deleted (the class drops off the KIOSK); otherwise the
schedule record is updated with the allocated count, the new balance, a reset
KIOSK reserve count (zero), and the updated-by date/time/user audit fields.
Source: KSC504.RPG lines 902-921 (UPLDG subroutine; delete condition at lines
908-909: new balance = 0 OR new remove date = system date; change marker 190619
at line 909 added the remove-date part of the condition).

### BR-024: KIOSK Course Schedule Upload (New Record Added Via KSC510)
If the class has no KIOSK course schedule record yet, the program chains the
KIOSK class list by class number + status 'A' and, when found, when the class
start date is on or before the system date, when the KIOSK remove date is after
the system date, and when the status is 'A', it calls program KSC510 with the
class number to add the class to the KIOSK course schedule. (The 02/07/2019
change introduced the add-new-class capability; the 09/09/2021 change added the
start-date-on-or-before-today skip.) The internal behaviour of KSC510 is not
staged for this module; see Appendix A of the functional specification.
Source: KSC504.RPG lines 923-936 (change markers 020719 and 090921).

### BR-025: After A Successful Update And Upload The List Is Re-Loaded
After Cmd 07 completes (update + upload), the re-search flag is set and control
returns to the list screen, where the subfile is cleared and re-loaded with the
current search criteria.
Source: KSC504.RPG lines 848-852 (EXSR UPDREC, EXSR UPLDG, SETON 02, GOTO
ENDMTD), lines 343-347 (RELOAD tag: NEWOPT then list).

### BR-026: Cmd 07 On The List Screen Has No Effect (Stale Screen Label)
The subfile command area of the list screen still shows the prompt "Cmd 07 =
Accept" (from the pre-19/06/2019 version), but the main loop handles only Cmd 01
(Return), Cmd 02 (School), Cmd 03 (Course) and the row selection codes. The
effective update path is Cmd 07 on the detail screen ("Update & Upload to KIOSK",
changed from F7 = Accept on 19/06/2019).
Source: KSC504.RPG lines 134-172 (main loop command handlers); KSC504FM.DSPF line
121 (stale "Cmd 07 = Accept" prompt), line 241 (detail screen Cmd 07 prompt);
modification header line 11.

### BR-027: System Date Is Fetched With Century And Converted For Comparison
The current date with century is obtained from program DAT508 and converted to
YYYYMMDD (via DAT507) into the system-date work field used for all date
comparisons; the screen header date is displayed in DDMMYYYY format. The current
time is used for the update audit time fields.
Source: KSC504.RPG lines 85-95 (DAT508, DAT507, TIME).

## 5. Process Flow

1. Start-up: load the screen header (menu control file), resolve the internal
   user number from the menu preference file, pick up the user's default school
   from the school authorisation list, fetch the system date (with century),
   initialise filters (status = 'A'), and load the first page of the list.
2. List screen loop: display the list; on Cmd 02 cycle the user's authorised
   schools; on Cmd 03 cycle course short names; validate the filter (school must
   exist and be authorised, course must exist, date pair and status rules per
   BR-009 to BR-011); re-load the subfile; then process any row selection codes
   ('M' to the detail screen, 'L' to the class info popup) and return to the
   list.
3. Detail screen: chain the KIOSK class list by class number + status 'A'; when
   found, fill the detail fields (school name, unit description, day text,
   creator/updater names, class size counts via SGM695) and make Remove Date and
   balance editable when the record is active with a future remove date
   (BR-015); loop on Cmd 01 (return), Cmd 03 (class info), and Cmd 07
   (Update and Upload).
4. Cmd 07: validate the remove date and balance (BR-016 to BR-018); block while a
   KIOSK registration is in process (BR-019); handle a locked class master with
   retry/unlock (BR-020); update the KIOSK class list and the class master
   (BR-021/BR-022); synchronise the KIOSK course schedule (update/delete existing
   record, or add via KSC510 -- BR-023/BR-024); re-search the list and return.
5. Cmd 01 on the list: end the program.

## 6. Validation Rules

| # | Where | Rule | Message (exact text from source) |
|---|---|---|---|
| 1 | List | School number must be entered, must exist in the school table, and the user must be authorised for it | "Please enter valid school number." / "You are not authorised to access this school." |
| 2 | List | Entered course short name must exist in the course control file | "Please enter valid course code." |
| 3 | List | At least one of publish-from / publish-to / status must be set | "Please enter publish date from & date to or status." |
| 4 | List | Publish-from required when publish-to is entered | "Please enter publish date from." |
| 5 | List | Publish-to required when publish-from is entered | "Please enter Publish date to" |
| 6 | List | Both publish dates must be valid DDMMYYYY dates in the allowed year range | "Date must be in DDMMYYYY format." / DAT506 year-range message |
| 7 | List | Publish-to must be on/after publish-from | "Publish date to must be >= Publish date from." |
| 8 | List | Status must be A, I, or blank | "Please enter 'A'-Active, 'I'-Inactive or blank for all." |
| 9 | Detail | Remove date must not be blank | "Kiosk remove date to must not be blank." |
| 10 | Detail | Remove date must be a valid DDMMYYYY date in the allowed year range | "Date must be in DDMMYYYY format." / DAT506 year-range message |
| 11 | Detail | Remove date must be on/after the class publish date | "Remove date must be >= Publish date." |
| 12 | Detail | Remove date must be on/after the system date | "Remove date must be >= System date." |
| 13 | Detail | Changed balance must not exceed available seats (max - active - reserved - waiting) | "New Kiosk balance > balance count in class master." |
| 14 | Detail | If remove date is today, balance must be zero | "Remove date is today, balance must be zero." |
| 15 | Detail | KIOSK reserve count > 0 blocks the update (registration in process) | "KIOSK reserve count >0. KIOSK reg is in process.Pls chk." |
| 16 | Detail | Class master locked: retry or unlock prompt (warning, not an error) | "Determine who is using class master before pressing Cmd 05." |

Messages 10 ("Kiosk remove date cannot be EARLIER than system date.") and 16
("Rec not exist in KIOSK schedule.Not allow to upload.") are defined in the
source message table but are not referenced by any active line of the current
program; message 16 was superseded by the 02/07/2019 add-new-class logic (BR-024).
Source: KSC504.RPG lines 939-961.

## 7. Data Entities

| Entity (business term) | Physical file | Used as |
|---|---|---|
| KIOSK class list | KSCKLD (logical: KSCKLDL1; update format: RKSCKLD) | Primary list source and update target |
| KIOSK course schedule | KSCKSD (logical: KSCKSDL1) | Upload target: update / delete / add-via-KSC510 |
| Class master | SGMCLS (update format: RSGMCLS) | Class size counts (via SGM695), reserved count update, lock handling |
| School (store) | TBLSTR | School validity and school name |
| Course control | SGMCCTL1 (logical on the course control file) | Course short-name validation and description |
| Course unit | SGMCCUL1 (logical on the course unit file) | Unit description on the detail screen |
| User master | SCHUSR | Creator/updater user names on the detail screen |
| User-to-school authorisation | SCHUALL1 (logical) | Default school at start-up |
| Menu user preference | MENUPRF | Internal user number |
| Screen control | MENUCTL | Screen header |
| Status value table / day value table | value tables SZSTSF, SZDAYC (resolved via TBLF04) | Status and day-of-week text echoes |

File key structures, field types and lengths are not provable from this module's
staged source (no DDS files staged); field names and usage above are as referenced
by the program. See the ERD document for the entity model.

## 8. External Interfaces

| Program | Purpose in this module |
|---|---|
| SGM526 | Authorised school number search (Cmd 02 cycle) |
| SWS561 | Course short-name search (Cmd 03 cycle) |
| SGM527 | Cross-school authority check (filter check + per-record when all schools) |
| SGM525 | DDMMYYYY date format validation |
| DAT506 | Date year-range validation (supplies its own message) |
| DAT507 | Date format conversion (DMY <-> YMD) throughout |
| DAT508 | Current date with century |
| TBLF04 | Value table lookup (status table SZSTSF, day table SZDAYC) |
| SGM601 | View Class Details popup (row code 'L' and detail Cmd 03) |
| SGM695 | Class master counts: max / active / reserved / waiting per class number |
| DEV500 | Shared lock message with retry/unlock choice (class master lock) |
| KSC510 | Add the class to the KIOSK course schedule (new-record upload path) |

## 9. Security and Authorization

- No CLP wrapper and no program-level authentication (BR-001): access is gated by
  the menu and IBM i object authority.
- The internal user number comes from the menu preference file; a user without a
  preference record effectively has no school access (BR-002).
- Cross-school authority (SGM527) is enforced twice: (a) for the school entered
  on the list screen -- failure shows "You are not authorised to access this
  school." and blocks the search (BR-007); (b) for every record when the School
  field is blank (all schools) -- unauthorised records are silently skipped
  (BR-012.3).
- All updates carry the internal user number, the system date and the current
  time as updated-by audit fields (BR-021/BR-022/BR-023).

## 10. Error Messages

See section 6 (Validation Rules) for the messages used by active code, and the
full table at KSC504.RPG lines 939-961 for all 18 defined messages (including the
two unused: 10 and 16).

## 11. Change Markers And Modification History

Program header modification list (KSC504.RPG lines 9-20):

| Date | Author | Description |
|---|---|---|
| 15/01/2019 | Janice Tay | Original program |
| 18/06/2019 | TAYLH | Amend program loading bugs |
| 19/06/2019 | TAYLH | Chg to F7 = Accept to F7 = Update & Upload |
| 02/07/2019 | TAYLH | Allow add new class to KIOSK course schedule; only remove date or bal = 0 then update |
| 12/08/2021 | TAYLH | Remove Waiting list count, skip upd Res cnt; show Act/Reserve/Allocate/Register/Balance in clearer display screen |
| 09/09/2021 | TAYLH | Skip upd KIOSK course schedule class if start date > Sys date |
| 18/09/2021 | TAYLH | Allow zero balance to mtd schedule & update |
| 11/09/2025 | TAYLH | Amend program logic (chains now keyed class number + status 'A') |

Active code carries 5-character change markers in columns 1-5 (180619, 190619,
020719, 120821, 090921, 180921, 110925); these mark active (not commented-out)
lines. The only commented-out (col-7 '*') code blocks are: a superseded SETLL key
list KLD1 (lines 399-407), the superseded remove-date upper-bound filter (line
422), the superseded min/max tracking variants (lines 488-505), the superseded
chain-by-XSCCLS/JSCCLS forms (lines 578, 865, 927), the removed waiting-list
reserved-count add (line 890), and the removed "record not exist in KIOSK
schedule" block (lines 805-809). No col-7 '-' commented lines exist in this
source.

## 12. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (KSC504.RPG 961 lines, KSC504FM.DSPF 249 lines) |
