# Waiting List Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S644 -- Waiting List Enquiry
> **Primary Program:** SST988 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of
module S644 "Waiting List Enquiry". The module is an enquiry screen over the
student waiting list file: the user can specify a school, a course code, a
remove date, a preferred class time (intake month, day, start time, AM/PM), a
preferred class number, and a contact number; the program lists matching
waiting list entries (school, course, date of birth, and the entry's first
three preferred class slots), and the user can mark a row with 'I' to open
the full detail record for that entry.

Every rule carries a one-line source evidence reference. Where the staged
source cannot prove a behaviour, the text says "Unable to determine from
source code."

**Reading the main-loop structure.** The command blocks in the main screen
loop (school picker, course picker, course found, course not found, next
page, re-search) are written as counted loop statements whose start and limit
factors are blank, each gated by a conditioning indicator. Per the IBM DO(Do)
reference, blank start/limit factors default to one iteration (start 1, limit
1), and the conditioning indicator is evaluated once at the beginning of the
loop. A block whose indicator is off at entry is skipped entirely; a block
whose indicator is on runs exactly once and exits at its own end marker. No
block can hang the program (BR-015). The one genuine counted loop in the
program is the row scan over the loaded subfile rows for 'I' selections
(BR-016).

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

The student waiting list (physical file SSTWLS, "Student Waiting List File")
holds one record per waiting student per school: student names, date of
birth, student number, contact name and contact number, e-mail, course code,
trial-lesson flag, preferred class number, remark, remove date, up to five
preferred class slots (intake month, day, start time, AM/PM), and
creation/update audit fields. Records are keyed by school number, then by
creation date and creation time.

This module (S644 / SST988) is an enquiry screen over that file, accessed
through the logical file SSTWLSL3 (school number ascending, creation date and
creation time both descending).

On start-up the program:

- opens the screen control file and chains its key record for the screen
  header (BR-002),
- resolves the user's system user number from the user profile file (keyed by
  user ID); a user with no profile record gets user number 0 (BR-003),
- resolves the default school from the user's access record (the record with
  default flag 'Y'); if no such record exists the school field is left blank,
  which means "all authorised schools" (BR-004),
- obtains the system date with century (DAT508, DDMMYYYY) and pre-fills the
  "Remove Date >= " screen field with today's date (BR-005),
- runs the initial search automatically: it positions the waiting list at the
  school number, reads forward to end of file, applies the filters
  (BR-007 to BR-012), and loads the first page of results (BR-006, BR-013).

After the initial display the program waits for user responses and, on each
response, handles the command key and any field changes: Cmd 02 opens the
school picker, Cmd 03 (or the page-down key, as staged) opens the course
picker, a search field changed plus Enter re-searches from the first page
(BR-006, BR-021), and rows marked 'I' open the detail screen (BR-016,
BR-019). Validation of the entered school, course, and remove date runs on
Cmd 02 responses and on every Enter (with or without a field change); it is
skipped on the Cmd 03 / page-down path (Section 6).

The program is enquiry-only by construction: every database file is declared
read-only, and the only write anywhere in the source is a display-file
subfile write-back in the selection path (BR-018).

## 2. How to Access This Module

- Menu S644 "Waiting List Enquiry" calls program SST988 directly.
- There is no CLP wrapper and no SGM580/GETUSR authority gate. Access is
  enforced by the calling menu and IBM i object authority.
- In addition, the program performs in-program school-level data
  authorization via the school authority check (SGM527): a specific entered
  school must be authorised for the user (BR-007), and in "all schools" mode
  each candidate record's school is checked individually during the list
  load (BR-007). Denial raises error 03 "You are not authorised to access
  this school." (as an explicit check) or silently skips the record (during
  the list load).

## 3. User Stories

Full user stories are in `SST988-User-Stories.md`. Summary:

| Story | One-line summary |
|---|---|
| US-001 | Open the module from the menu with menu/object authority plus in-program school authorization |
| US-002 | See the initial waiting list page (entries not yet removed -- remove date on/after today or blank -- for the default school or all authorised schools) |
| US-003 | Restrict the list to a specific school (Cmd 02 school picker) |
| US-004 | Restrict the list by course code (Cmd 03 course picker) |
| US-005 | Filter by remove date, preferred class time, class number, contact number |
| US-006 | Page down through the results (as staged, the page-down key opens the course picker instead -- BR-014) |
| US-007 | View the full detail of a waiting list entry (mark a row 'I' and press Enter) |
| US-008 | Leave the module with Cmd 01 (Return) |

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Plus In-Program School Authorization

The staged source contains no CLP wrapper, no SGM580/GETUSR call. Access
control is by the calling menu and IBM i object authority, plus an in-program
school-level data check: the school authority check (SGM527) is called for a
specific entered school (error 03 on denial) and per candidate record when
the school field is blank.

*Evidence: no CLP; F specs lines 13-20; CALL 'SGM527' lines 149-156 (entered
school) and lines 302-311 (per record in list load).*

### BR-002: Screen Header Comes From The Screen Control File

On start-up the program opens the screen control file (MENUCTL) and chains
the key record; the control text is shown in the screen header. If the chain
fails the program simply closes the file and continues -- the header area is
blank, but the module remains usable.

*Evidence: OPEN/CHAIN 1 MENUCTL 99 / CLOSE MENUCTL, lines 44-46; no exit
path on 99.*

### BR-003: The User Number Is Resolved From The User Profile; An Unknown User Gets User Number 0

The program chains the user profile file (MENUPRF) by the sign-on user ID.
When a profile record exists, the user number stored in it is used for all
subsequent lookups and authorization checks. When no profile record exists,
the user number is zeroed -- a user without a profile therefore has no
default school (BR-004) and will not be authorised for any school by the
school authority check (BR-007).

*Evidence: CHAIN MENUPRF (user ID) 97; found branch copies profile user
number, not-found branch zeroes the user number, lines 48-50.*

### BR-004: The School Field Is Pre-filled With The User's Default School

The program chains the user access level control file (SCHUALL1) on user
number plus default flag 'Y'. When the user's default access record is found,
its store number is loaded into the school field and the store name is
resolved from the store table for display. When no default record is found,
the school field is left blank, which the search interprets as "all
authorised schools" (per-record authorization, BR-007).

*Evidence: key list user number + 'Y'; CHAIN SCHUALL1 96; found branch copies
store number to school field (line 53); CHAIN TBLSTR for store name, lines
55-56.*

### BR-005: The Remove Date Field Defaults To Today, So The Initial List Shows Entries Not Yet Removed

The remove date screen field is pre-filled with the current system date
(DDMMYYYY) before the first display, and the work copy used by the search is
the same date in YYYYMMDD form. Because the field is not blank, the remove
date filter is active for the initial load; it keeps records whose remove
date is on or after the entered date, or whose remove date is zero (not yet
scheduled for removal) (BR-009). The initial page therefore shows the
current waiting list -- entries for the default school (or all authorised
schools) that have not yet been removed. The screen prompt "Remove Date >= :
(Blank For All)" matches the coded comparison; clearing the field (blank = no
remove-date filter) additionally reveals entries that have already been
removed.

*Evidence: CALL 'DAT508' lines 59-60; date conversion lines 64-68; screen
field and work copy defaulted to today, lines 69-70; filter in list load
lines 290-294; screen label DSPF lines 87-94.*

### BR-006: When The Search Runs -- Initial Load Plus Explicit Re-Search Triggers

The search (clear the subfile, position the waiting list at the school
number, load the first page) runs automatically during start-up, before the
first screen display. After that it re-runs only when the re-search flag is
set at the end-of-response point, which happens exactly in these cases:

- Cmd 02 (School) is pressed -- whether the school picker confirms a
  selection or the user cancels it;
- the school picker confirms a selection (the selection branch sets the flag
  again, redundantly);
- any of the nine input-capable search fields is changed and the user presses
  Enter without a command key (the screen's change-detection keyword maps a
  field change to the same flag as Cmd 02 -- BR-021).

A plain Enter with no field changed and no command key does not re-search. A
course selection does not re-search either: the course-found branch sets the
flag, but the flow returns to the screen before the re-search block can read
it (BR-020); a course selection only appends a page (BR-014).

*Evidence: EXSR NEWOPT at line 78 precedes the first EXFMT at line 82;
re-search flag set at lines 101, 119 (dead); re-search block lines 210-213
(reads the flag, then GOTOs back to the screen); screen change-detection
keyword on the control record, DSPF line 43; NEWOPT lines 247-260.*

### BR-007: School Filter -- Blank Means All Authorised Schools; A Specific School Must Exist And Be Authorised

Two-part behaviour:

- List load (runs on every search, including the initial load): when the
  school field is blank, every candidate record's school is individually
  checked against the school authority check (SGM527) and records for schools
  the user is not authorised for are silently skipped; when a specific school
  is entered, records of any other school are skipped (and the load stops at
  the first school beyond it, since the file is ordered by school).
- Explicit validation (runs on Cmd 02 responses and every Enter, with or
  without a field change; skipped on the Cmd 03 / page-down path -- Section
  6): a blank school is accepted and the school name shows the default text
  "Blank for all authorised schools"; an entered school must exist in the
  store table (error 01 "Please enter valid school number.") and must be
  authorised for the user (error 03 "You are not authorised to access this
  school."). A failed validation redisplay the screen with the error and no
  re-search, so the failing field blocks the selection path until corrected.

*Evidence: list-load school skip lines 296-299; per-record SGM527 lines
302-311; validation lines 135-157.*

### BR-008: Course Filter -- The Entered Course Must Exist In The Course Master (Or Be Blank)

- List load (runs on every search): when a course code is entered, waiting
  list records with a different course code are skipped.
- Explicit validation (runs as per BR-007; skipped on the Cmd 03 / page-down
  path): a blank course is accepted and the course description shows "Blank
  for all courses"; an entered course must resolve in the course master by
  short name (error 02 "Please enter valid course code." otherwise); on
  success the 40-character course description is echoed beside the code.
- Course picker result: when the course picker (Cmd 03 / page-down path)
  returns a course, it is looked up in the course master; on success the
  code and description are shown on the screen; on failure the course fields
  are silently cleared (no error message).

*Evidence: list-load course skip lines 313-316; validation lines 161-174;
picker result look-up lines 114-125; default texts DSC,1 / DSC,2, lines
855-857.*

### BR-009: The Remove Date Filter Keeps Entries Not Removed Before The Entered Date

When the remove date field is non-blank, a waiting list record is displayed
if its remove date is on or after the entered date, or if its remove date is
zero (blank, i.e. not yet removed); records removed strictly before the
entered date are skipped. The screen label "Remove Date >= :" matches the
coded comparison -- there is no label/code mismatch. With the default of
today (BR-005) the list is the current waiting list; entering an earlier
date still shows entries removed after that date plus all not-yet-removed
entries; a blank field shows every entry regardless of remove date.

*Evidence: list-load skip when the record remove date is non-zero and before
the entered date (which is non-zero), lines 290-294; screen label DSPF lines
87-94.*

### BR-010: Remove Date Validation (Format And Year Range)

When the remove date field is non-blank, on the responses that run
validation (Cmd 02 responses and every Enter, with or without a field
change; Cmd 03 / page-down responses skip validation -- Section 6): first a
date format validity check (SGM525) runs; on failure error slot 13 is
displayed -- message 13 is referenced but its text is not defined in the ERR
block (see Section 11), so a blank error line is shown. Then a year range
check (DAT506) runs; on failure the utility-supplied message is displayed. On
success the date is converted from screen form (DDMMYYYY) to YYYYMMDD for the
list filter (BR-009).

*Evidence: validation lines 177-208; CALL 'SGM525' lines 182-184, error slot
13 load line 186; CALL 'DAT506' lines 192-194; CALL 'DAT507' conversion lines
203-207.*

### BR-011: The Preferred Class Time Filter Matches Any Of The Entry's Up-To-Five Preferred Slots

Each waiting list entry carries up to five preferred class slots (intake
month, day, start time, AM/PM). When any of the four preference elements on
the screen is entered, a record passes the filter only if at least one of
its slots matches every entered element. When all four elements are blank,
the preference filter is off and every record passes. The check subroutine
(CHKCON, lines 460-853, entirely active code) implements all 15 non-blank
combinations of the four elements, including the single-element cases:
day-only, time-only, and AM/PM-only compare the entered element against the
corresponding values of all five slots.

*Evidence: filter gate lines 328-338 (all blank passes; otherwise EXSR
CHKCON; no-match skips the record); CHKCON blocks lines 463-852.*

### BR-012: Preferred Class Number And Contact Number Filters Are Exact-Match, Blank Means All

A preferred class number (numeric; zero = all) and a contact number (blank =
all) further restrict the list: when entered, waiting list records whose
class number or contact number differ are skipped. Both filters are applied
in the list load.

*Evidence: class number skip lines 318-321; contact number skip lines
323-326.*

### BR-013: Each Page Loads Up To 20 Rows, But The Display File Subfile Holds 11

The list load writes rows until a page counter reaches the page size, which
is initialised to 20. The display file, however, defines the result subfile
with size 11 and page 10. At most 10 rows are visible per page; the extra
rows loaded beyond the subfile's defined area cannot be viewed, and what
happens to those extra row writes is display-file runtime behaviour --
Unable to determine from source code. Because the page-down key is routed
through the course picker as staged (BR-014), the user cannot page forward
intentionally either.

*Evidence: page size line 62; load stop condition lines 371-372; subfile
SFLSIZ(0011) SFLPAG(0010), DSPF lines 38-39.*

### BR-014: The Page-Down Key Opens The Course Picker; The Next-Page Block Runs Only As A Side Effect

The subfile control displays ROLLUP (page-down) while the subfile is not
empty. As staged, the page-down key and the Cmd 03 (Course) key set the same
response indicator, so pressing page-down opens the course picker exactly
like Cmd 03. The next-page block (continue the forward read of the waiting
list from where the previous page stopped, and append the new rows to the
subfile) runs only when the course picker returns a non-blank result -- that
is, only as a side effect of a confirmed course selection -- and it appends
without clearing the subfile or repositioning the file, so the first page
stays as originally loaded and is not refiltered by the newly selected
course. If the user cancels the picker (blank result), the program returns
to the screen with no change. There is no pure page-down behaviour as
staged; this is a confirmed defect.

*Evidence: ROLLUP on the subfile control, DSPF line 42, and the course
command key, DSPF line 44, on the same indicator; course picker block lines
107-126; picker-cancel exit line 112; next-page block lines 129-132 (EXSR
LDSFLE, GOTO back to screen); LDSFLE continues the read from the saved
position, lines 265-379.*

### BR-015: The Command Blocks Are One-Shot Conditioned Loops (No Hang)

The command blocks in the main screen loop are written as counted loop
statements with blank start and limit factors, each gated by a conditioning
indicator:

| Lines | Block | Runs when | Exit |
|---|---|---|---|
| 94-103 | School picker (tag KB) | Cmd 02 pressed, or a search field changed + Enter (BR-021) | one iteration, exits at its end marker |
| 107-126 | Course picker (tag KC) | Cmd 03 pressed, or page-down (BR-014) | GOTO back to the screen when the picker returns blank; otherwise falls through |
| 115-120 | Course found (tag N96) | picker course found in the course master | one iteration |
| 121-125 | Course not found (tag 96) | picker course not found (silent clear) | one iteration |
| 129-132 | Next page (tag 03) | the course-pick indicator is still on after a non-cancelled picker result | GOTO back to the screen (one iteration) |
| 210-213 | Re-search (tag 02) | Cmd 02 responses and field change + Enter (BR-006) | GOTO back to the screen (one iteration) |
| 215-218 | Re-search duplicate (dead) | never -- BR-020 | -- |

Per the IBM DO(Do) reference, a counted loop with blank start/limit factors
defaults to one iteration (start 1, limit 1) and evaluates its conditioning
indicator once, at the beginning of the loop; a block whose indicator is off
at entry is skipped entirely. The called pickers (school search, course
picker) run their own display loops inside themselves and return control to
this program when the user finishes with them; the pickers' own screen
responses set the pickers' indicators, not this program's, so this program's
response indicators are preserved across the call. Every user response
therefore terminates normally; the module is fully operational from the
initial display. The only other loop in the program is the row scan over the
loaded rows (BR-016), a genuine counted loop bounded by the number of rows
loaded.

*Evidence: DO statements with conditioning indicators and blank start/limit
factors, lines 94, 107, 115, 121, 129, 210, 215; ENDDO lines 103, 120, 125,
126, 132, 213, 218; row-scan counted loop line 226 (start 1, limit = number
of loaded rows, index field); IBM DO(Do) reference, IBM i 7.5.*

### BR-016: The 'I' = View Details Selection Scan Works

The selection scan runs on a plain Enter (no command key, no field changed)
that passes validation: every Cmd 02 / field-change response returns to the
screen after the re-search, and every Cmd 03 / page-down response returns
after the picker, so a plain Enter is the only response that reaches the
scan. When the subfile is not empty, the program scans every loaded subfile
row in order, from row 1 to the number of rows loaded (a counted loop over
the loaded row count). For each row it re-reads
the row from the display file by its row number; when the user has marked
that row 'I' (screen prompt "'I' = View Details"), the mark is cleared, the
row is written back, and the detail screen is displayed for that entry
(BR-019). The scan continues over the remaining rows, so multiple 'I' rows
are shown in sequence, one detail screen per marked row; rows that no longer
exist in the subfile area simply fail the re-read and are skipped. After the
scan the program returns to the list screen. Marking 'I' in a subfile row
and pressing Enter does not open any picker (subfile row fields are not part
of the control record's change detection -- BR-021) and goes straight to
this scan.

*Evidence: subfile-not-empty guard line 221; row counter initialised line
225; counted DO loop line 226 (index field, limit = loaded row count); row
re-read by row number with failure indicator line 227; 'I' test lines
229-233; mark cleared and row written back line 231; EXSR detail lines
232-233; GOTO back to the screen line 237.*

### BR-017: Cmd 01 (Return) Ends The Program

Cmd 01 on the main screen ends the program and returns to the calling menu.
No confirmation is required and nothing is written.

*Evidence: main-screen Cmd 01 GOTO END line 89; END tag set-done / return
lines 239-241.*

### BR-018: The Module Is Enquiry-Only

Every database file is declared read-only, and the only UPDATE in the source
is against the display file's subfile in the working selection path (the
'I'-mark clear in BR-016). No create, update, delete, or replace of any
database file occurs.

*Evidence: F specs lines 14-20 all read-only; UPDATE of the subfile row
format line 231; no other update operations.*

### BR-019: The Detail Screen

The detail subroutine re-chains the waiting list record by school number
plus creation date and creation time (the file's full key); on failure it
returns to the list. On success it resolves the store name (blank on
failure) and the course description (blank on failure), copies the full
profile (names, student number, date of birth converted for display, contact
name and contact number, e-mail, trial-lesson flag, preferred class number,
remark, remove date converted for display) and all five preferred class
slots, and displays the detail screen. The detail screen carries a single
command (Cmd 01 Return) and all output fields; any key pressed on it
returns to the list.

*Evidence: detail subroutine lines 384-456: key list school + creation date
+ creation time, chain lines 391-392 with failure return; lookups lines
396-401; field copies lines 394-445; display line 449; return line 452;
detail screen DSPF lines 128-239 (single command, output-only).*

### BR-020: Latent And Redundant Code

- The re-search block is duplicated: lines 210-213 and lines 215-218 are
  identical; the first copy executes and the second can never be reached
  (control never returns to it).
- The course-found branch sets the re-search flag (line 119), but this is
  effectively dead: on a confirmed course selection the next-page block runs
  first and returns to the screen, so the flag is cleared by the next screen
  read before any re-search block can see it. A course selection therefore
  never triggers the clear-and-reload re-search; it only appends a page
  (BR-014).
- The subfile selection column is defined in the display file with a
  highlight tied to an indicator that the program never sets anywhere.
- The default description texts "Blank for all authorised schools" (school
  blank) and "Blank for all courses" (course blank) are message texts 01 and
  02 of the program's DSC text array, displayed in the name/description
  fields.

*Evidence: duplicated blocks lines 210-218; SETON line 119 vs GOTO line 131;
DSPF lines 13-15 (highlight indicator never set in the 861-line source);
DSC array line 22, texts lines 855-857, used at lines 77, 137, 164.*

### BR-021: Typing In A Search Field Then Pressing Enter Behaves Like Cmd 02

The screen's field-change detection is set up at the control-record level:
when any of the nine input-capable search fields on the control record (school
number, course code, remove date, preferred intake month, preferred day,
start time, AM/PM flag, class number, contact number) has been typed into,
pressing Enter -- without any command key -- sets the same response
indicator as the Cmd 02 key. Per the IBM CHANGE reference, a record-level
change-detection keyword sets its indicator when any input-capable field of
the record format carries a modified-data tag (set when the user types; not
set by command or other keys). Consequences:

- the school picker opens first (exactly as for Cmd 02);
- after the picker closes (selection or cancel) the program always re-searches
  from the first page (BR-006), even when the picker was cancelled and no
  school changed.

So there is no way to apply a changed filter without passing through the
school picker, and every field-change + Enter response restarts the list
from page 1. Fields in the subfile rows (the 'I' column) are not part of the
control record, so they do not trigger this detection (BR-016).

*Evidence: record-level change-detection keyword on the control record, DSPF
line 43; nine input-capable fields on the control record, DSPF lines 48-112;
school picker block gated on the same indicator, lines 94-103; re-search
block lines 210-213; IBM CHANGE keyword reference, IBM i 7.5.*

## 5. Process Flow

As written in the staged source:

1. Open and chain the screen control file for the header (BR-002).
2. Resolve the user number from the user profile; unknown user gets user
   number 0 (BR-003).
3. Resolve the default school from the user access record (default flag
   'Y'); no record means blank school (BR-004).
4. Get the system date with century; pre-fill the remove date field with
   today (BR-005).
5. Run the initial search (BR-006): clear the subfile, position the waiting
   list at the school number, read forward to end of file, keep records that
   pass the remove date (BR-009), school (BR-007), course (BR-008), class
   number and contact number (BR-012), and preferred class time (BR-011)
   filters, and load a page of up to 20 rows (BR-013).
6. Display the screen (date/time header, school + name, course code +
   description, remove date, preference fields, subfile, error line).
7. Wait for the user; on each response:
   - Cmd 01 (Return) -> end (BR-017).
   - Cmd 02 (School), or a search field changed + Enter (BR-021) -> school
     picker; a confirmed selection updates the school field, a cancel leaves
     it unchanged (BR-006).
   - Cmd 03 (Course) or page-down (BR-014) -> course picker; a blank result
     (cancel) returns to the screen with no change; a confirmed course is
     looked up in the course master -- found: code and description shown
     (plus the dead re-search flag, BR-020); not found: course fields
     silently cleared (BR-008); on a confirmed course the next page is
     appended as a side effect (BR-014).
   - Validate the entered school, course, and remove date (BR-007, BR-008,
     BR-010); a failed validation redisplays the screen with the error and
     no re-search, so the failing field blocks the selection path until
     corrected.
   - If the re-search flag is set (every Cmd 02 response, including cancel,
     and every field change + Enter) -> clear the subfile, reposition at the
     school, reload the first page (BR-006).
   - If the subfile is not empty -> scan the loaded rows for 'I' marks; for
     each marked row clear the mark, write the row back, and display the
     detail screen (BR-016, BR-019).
   - Return to the screen and wait again.

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School | Blank accepted ("all authorised schools"); if entered it must exist in the store table | "Please enter valid school number." (01) |
| V1a | School | Entered school must be authorised for the user (SGM527) | "You are not authorised to access this school." (03) |
| V2 | Course Code | Blank accepted ("all courses"); if entered it must resolve in the course master by short name | "Please enter valid course code." (02) |
| V3 | Remove Date | Must be a valid date in DDMMYYYY format (SGM525) | Message 13 -- referenced but not defined in the ERR block (blank error line) |
| V4 | Remove Date | Must be within the accepted year range (DAT506) | Message text supplied by DAT506 itself |

When validation runs: on Cmd 02 responses (selection or cancel) and on every
Enter (with or without a field change). It is skipped on the Cmd 03 /
page-down path (the program returns to the screen before the validation
section). A failed validation redisplays the screen with the error in the red
error line and does not re-run the search; because validation runs again on
the next qualifying response, a failing field blocks the re-search and the
selection scan until it is corrected.

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Student Waiting List | SSTWLS | Read (via logical SSTWLSL3): source of the displayed list (position at school number, forward read to end of file; detail re-chain on school + creation date/time) |
| Store Table | TBLSTR | Read: store name for the school field and for detail; existence check for an entered school |
| Course Master | SGMCCT | Read: course description for the entered code and for detail (via logical SGMCCTL1) |
| Course Master By Short Name | SGMCCTL1 (logical on SGMCCT, unique on short name) | Read: the lookup path used for course validation and for the picker result |
| User Profile | MENUPRF | Read: chain by user ID to obtain the user number |
| User Access Level Control | SCHUAL | Read (via logical SCHUALL1): user's default school (default flag 'Y') |
| Screen Control | MENUCTL | Read: chain key record for the screen header |
| Current Date | INVDAT | Read (indirect, via DAT508): system date with century |

Detailed field-level definitions are in `SST988-ERD.md`.

## 8. External Interfaces

| Interface | Type | Direction | Purpose |
|---|---|---|---|
| SGM526 | CALLED program | Out | School search utility (Cmd 02 block); returns the selected school or blank (cancel). Source staged as a placeholder only -- its screen and behaviour are Unable to determine from source code |
| SWS561 | CALLED program | Out | Course picker (Cmd 03 / page-down block); returns a course short name or blank (cancel). Source staged (module SWS561CL) |
| SGM527 | CALLED program | Out | School authority check (user number, school number -> Y/N) |
| SGM525 | CALLED program | Out | Date format validity check (DDMMYYYY -> Y/N) |
| DAT506 | CALLED program | Out | Year range validation (returns its own error text) |
| DAT507 | CALLED program | Out | Date format conversion (DDMMYYYY <-> YYYYMMDD) |
| DAT508 | CALLED program | Out | 8-digit system date with century (reads INVDAT) |

No other external systems, interfaces, or output media are used by the
staged source. The display file is defined with the PRINT keyword, but the
program performs no printer writes.

## 9. Security and Authorization

- No program-level authentication: no CLP, no SGM580, no GETUSR (BR-001).
- Access is controlled by menu authority (who may open menu S644) and IBM i
  object authority on program SST988 and the files it opens.
- School-level data authorization is enforced in-program via the school
  authority check (SGM527): in "all schools" mode the list is restricted to
  records for schools the user is authorised for (per-record, silent skip);
  a specific entered school must be authorised (error 03).
- A user without a profile record gets user number 0 (BR-003): no default
  school, and the school authority checks will not authorise them.

## 10. Error Messages

Messages are defined in the program's ERR message array (only three texts
are defined):

| ID | Text | Raised when |
|---|---|---|
| 01 | Please enter valid school number. | Entered school not in the store table |
| 02 | Please enter valid course code. | Entered course not in the course master |
| 03 | You are not authorised to access this school. | SGM527 denies the entered school (the per-record variant during the list load skips silently) |
| 13 | (not defined in the ERR block) | Invalid remove date format -- the undefined slot displays a blank error line (BR-010) |

Errors are displayed in the red error line (row 20) of the screen; the
screen is redisplayed without rerunning the search. In addition, DAT506
supplies its own year-range error text.

## 11. Known Gaps and Business Risks

1. **Page-down (ROLLUP) is hijacked by the course picker (BR-014).** The
   page-down key and Cmd 03 share the same response indicator; pressing
   page-down opens the course picker. The next-page block runs only as a
   side effect of a non-cancelled picker result, appending rows without
   clearing the subfile or repositioning the file -- the first page stays as
   originally loaded and is not refiltered by the newly selected course.
   There is no pure page-down behaviour as staged.
2. **Page-size mismatch (BR-013).** The program loads up to 20 rows per page
   but the subfile holds 11 (displays 10); rows 11-20 are loaded but cannot
   be viewed, and the overflow behaviour is undeterminable from source.
3. **Field change + Enter opens the school picker (BR-021).** Typing into
   any of the nine search fields and pressing Enter (without Cmd 02)
   behaves like Cmd 02: the school picker opens first, then a full re-search
   from page 1 always runs -- even when the picker is cancelled and no school
   changed. There is no way to apply a changed filter without passing through
   the picker.
4. **A course selection never re-searches (BR-020).** The course-found branch
   sets the re-search flag, but the flow returns to the screen before the
   re-search block can read it; selecting a course only appends one page, so
   the first page remains unfiltered by the new course.
5. **Message 13 is referenced but not defined (BR-010).** An invalid remove
   date format displays an undefined message slot (blank error line).
6. **Unknown users get user number 0 (BR-003).** Such users have no default
   school and no authorised records; the initial page would be empty.
7. **SGM526 (school search utility) content not staged.** Only a placeholder
   stub is staged; its screen and behaviour are Unable to determine from
   source code.
8. **Silent screen-control failure (BR-002).** If MENUCTL cannot be chained,
   the program continues with a blank header instead of reporting it.
9. **Transitive date utilities only partially staged (BR-010).** The
   date-check chain includes a date-change utility staged as a stub and the
   INVDAT file definition is not staged, so some failure-mode detail of the
   year-range check is Unable to determine from source code.

## 12. Considerations for Modernisation

- Restore paging: give the page-down key its own response path (separate
  from the course command) and implement a true next-page read, and align the
  in-program page size with the subfile size so every loaded row is
  viewable.
- Make a course selection trigger the clear-and-reload re-search (the dead
  flag in the course-found branch shows the intent) so all pages reflect the
  newly selected course.
- Decide the field-change + Enter behaviour: either keep it as a re-query
  shortcut (and make the school picker optional in that path) or restrict the
  change detection to the fields the user expects.
- Define the missing error text for an invalid remove date format, and
  replace the ERR message array with a message file (QCPFMRG).
- Remove the dead duplicated re-search block and the never-set highlight
  indicator on the selection column.
- In a modern stack this module is a parameterised read-only query over one
  table with school authorization applied in the data layer, server-side
  pagination, and a detail page -- the authorization and filter logic
  (BR-007 to BR-012) translates directly.
