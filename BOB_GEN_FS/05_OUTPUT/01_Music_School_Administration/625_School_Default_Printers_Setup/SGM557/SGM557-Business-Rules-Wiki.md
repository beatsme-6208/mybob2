# School Default Printers Setup
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S625 | Primary Program: SGM557 | Controller: SGM557CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **School Default
Printers Setup** module (menu S625). The module lets an authorised school user
maintain the records that associate a terminal (default printer) identifier with a
program name. The user can search a terminal identifier, add a new terminal/program
record, page to the first or last record in the master, and submit the setup listing
for printing.

The content is derived strictly from the staged source:

- `SGM557CL.CLP` (controller, 31 lines)
- `SGM557.RPG` (main program, 138 lines)
- `SGM557FM.DSPF` (display file, 1 record format: SCRN1)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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

**School Default Printers Setup** is a single-screen maintenance module of the Music
School Administration System. It maintains the terminal-to-program association
records (physical file SCHTEM). Each record holds:

- a **Terminal ID** (10 characters) -- the terminal / default printer identifier, and
- a **Program Name** (8 characters) -- the program associated with that terminal.

The record key is the combination of Terminal ID and Program Name.

The user works on one record at a time:

1. The screen shows the menu control values, the system date and time, and two
   input fields (Terminal ID, Program Name).
2. Cmd 02 opens the terminal ID search (program SGM559) and returns a Terminal ID
   and Program Name pair.
3. Cmd 09 starts a new (add) record with both fields cleared.
4. The roll keys (Cmd 88 / Cmd 89) load the first or the last record of the master.
5. Cmd 05 submits the setup listing (program SGM563) for batch printing.
6. Entering the screen without a command key validates the entered pair and requires
   that the record already exist in the master.

Record saving is always delegated to the companion entry program SGM558 (not staged;
its internal behaviour is "Unable to determine from source code."). The module is
read-only against the menu control file and writes to SCHTEM only through SGM558.

## 2. How to Access This Module

- Menu S625 "School Default Printers Setup" calls controller program **SGM557CL**.
- The controller retrieves the signed-in user profile and runs the standard school
  user authorisation check (program SGM580, group 'SCH', minimum access level 1,
  program name 'SGM557'). If the returned cancel code is not 'OK', the controller
  ends immediately and the module never runs.
- On success the controller calls program **SGM557**, passing the internal user
  number returned by the authorisation check as its only parameter.
- SGM557 loads the menu control values (MENUCTL), obtains the system date and time
  (DATE10), and runs the single record screen (SCRN1) loop described above.

## 3. User Stories

Full stories with acceptance criteria are in `SGM557-User-Stories.md`.

| Story | Title |
|---|---|
| US-001 | Be authorised as a school user before the module runs |
| US-002 | See the screen control values and the current date and time |
| US-003 | Find a record by searching the Terminal ID |
| US-004 | Add a new terminal/program record |
| US-005 | Be told immediately when my entry is incomplete or unknown |
| US-006 | Jump to the first or the last record of the master |
| US-007 | Print the setup listing |
| US-008 | Leave the module without changing anything |

## 4. Business Rules

### BR-001: School User Authentication Is Required Before Anything Runs
The controller retrieves the signed-in user profile (RTVUSRPRF) and calls SGM580
with the user group 'SCH', the user profile, the minimum access level 1, and the
program name 'SGM557'. SGM580 returns the internal user number, the user level, a
cancel code, the school (string) number and a special level. If the cancel code is
not 'OK', the controller jumps to its end label and terminates; no screen is ever
shown.
Source: SGM557CL.CLP lines 20-23.

### BR-002: Only The Internal User Number Is Passed To The Main Program
The controller passes exactly one parameter to SGM557: the internal user number
returned by SGM580. The other values returned by SGM580 (user level, school number,
special level) are held by the controller but are not passed on. The internal user
number is forwarded to the record entry program SGM558 on every save call, so the
record entry is attributable to the signed-in user.
Source: SGM557CL.CLP line 29; SGM557.RPG lines 20-21 and 120-123.

### BR-003: The Record Key Is Terminal ID Plus Program Name
Every operation on the master (existence check, first/last paging) uses the
combined key of Terminal ID and Program Name. Both parts are mandatory: a blank
Terminal ID raises error 01 and a blank Program Name raises error 03.
Source: SGM557.RPG lines 25-27, 99-109; SGM557FM.DSPF (field lengths 10 and 8).

### BR-004: A Plain Screen Entry Requires The Record To Already Exist
When the user enters the screen without a command key (Enter / Cmd 07) with both
fields filled, the program checks the master for the entered key. If the record is
not found, error 02 "Record not exist, please check !" is shown and the screen is
re-displayed. A plain entry never saves anything; it only validates and re-displays.
Source: SGM557.RPG lines 111-116 and 118.

### BR-005: Terminal ID Search Delegates To The Search Program And Then Checks Existence
Cmd 02 (Terminal ID search) calls program SGM559, passing both the Terminal ID and
the Program Name; SGM559 fills them. If SGM559 returns no Terminal ID, the screen
simply re-displays. If a Terminal ID is returned, the program checks the master:
- record found: the screen re-displays with the found values for review;
- record not found: the program goes directly to the record entry program SGM558
  (create path) with the found values and the add flag left blank.
Source: SGM557.RPG lines 51-65; SGM557FM.DSPF line 33 ("Cmd 02 = Terminal ID Srch").

### BR-006: Add (Cmd 09) Clears The Fields And Marks The Record As An Add
Cmd 09 (Add Record) sets the add flag to 'A', blanks both the Terminal ID and the
Program Name, and goes directly to the record entry program SGM558 (bypassing the
existence check). The user then completes the new record inside SGM558.
Source: SGM557.RPG lines 67-73; SGM557FM.DSPF line 55 ("Cmd 09 = Add Record").

### BR-007: All Record Saving Is Delegated To SGM558
Every persistence path ends in a call to SGM558 with four parameters: Terminal ID,
Program Name, the internal user number, and the add flag ('A' on the explicit add
path, blank on the search-not-found path). The internal behaviour of SGM558, and how
it interprets the add flag, is "Unable to determine from source code." (SGM558 is not
staged). Within SGM557 there is no path that updates an existing record: after a
successful existence check the program only re-displays the screen.
Source: SGM557.RPG lines 119-125.

### BR-008: The Listing Report Is A Fixed Program Submitted Through The Batch Print Driver
Cmd 05 (Print Rpt) calls the shared batch print driver SBMPGM with the fixed
listing program name 'SGM563' and returns to the screen. The listing program is
hardcoded; it does not depend on the Program Name entered on screen. The report
layout itself is "Unable to determine from source code." (SGM563 is not staged).
Source: SGM557.RPG lines 44-49; SGM557FM.DSPF line 66 ("Cmd 05 = Print Rpt").

### BR-009: The Roll Keys Load The First Or The Last Record
Cmd 88 (roll up key) positions the master at its start and reads the first record
(lowest Terminal ID / Program Name combination), copying it to the screen. Cmd 89
(roll down key) positions the master at its end and reads backwards, loading the
last record (highest combination). The display file labels the pair "Roll keys To
Page". The code branches that handle an empty master do not clear the display
fields after a failed read, so on an empty master the previous values may remain on
screen.
Source: SGM557.RPG lines 75-97; SGM557FM.DSPF line 9-10 (ROLLUP(88) ROLLDOWN(89)),
line 35 ("Roll keys To Page").

### BR-010: Menu Control Values Are Loaded At Start-Up
The program chains the menu control file MENUCTL on record key 1 and displays the
control ID (screen line 1) and the control screen text (screen line 21). If the
control record is absent, an indicator is set but never checked; the program
continues normally.
Source: SGM557.RPG line 29; SGM557FM.DSPF lines 23-30.

### BR-011: The System Date And Time Are Shown On Every Screen
At start-up the program calls DATE10 to obtain the system date (with century) for
display, using a 60-second call timeout. The current time is shown beside it.
Source: SGM557.RPG lines 31-34; SGM557FM.DSPF lines 37-44.

### BR-012: Returning Ends The Run Without Any Change
Cmd 01 (Return) exits the program immediately. No record is written and no report is
submitted.
Source: SGM557.RPG lines 42, 131-132.

### BR-013: No Cross-School Authorisation Check Is Performed
The staged source contains no cross-school authority check (no call to SGM527) and
no use of the school number returned by SGM580. Record scope is controlled purely by
what is entered or searched.
Source: SGM557CL.CLP and SGM557.RPG (absence of any SGM527 call).

### BR-014: The Screen Keeps Its Contents On Re-display And Highlights The Failing Field
The display file uses the KEEP attribute, so entered data is not lost when the
screen is re-displayed after an error. When an error is raised, the display
attributes of the offending field are changed (highlighted); the highlight is reset
before every new screen display.
Source: SGM557FM.DSPF lines 5, 57-59, 62-65; SGM557.RPG lines 37-40, 99-109,
111-116.

## 5. Process Flow

1. The controller runs the school user authorisation gate (SGM580, group 'SCH',
   minimum level 1, program name 'SGM557'). A non-'OK' result ends the run.
2. SGM557 loads the menu control values and the system date/time, then displays the
   record screen.
3. On each screen display the add flag is reset to blank.
4. Cmd 01 ends the run. Cmd 05 submits the listing (SGM563) via SBMPGM and
   re-displays.
5. Cmd 02 searches the Terminal ID (SGM559); a returned pair is then either
   displayed (record exists) or handed to SGM558 for creation (record missing).
6. Cmd 09 clears the fields, marks the record as an add, and goes to SGM558.
7. Cmd 88 / Cmd 89 load the first / last record and re-display.
8. Entering the screen (Enter / Cmd 07) validates: blank Terminal ID gives error 01,
   blank Program Name gives error 03, and an existing non-blank pair must be found in
   the master or error 02 is raised. A found pair simply re-displays (no save).

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Terminal ID must not be blank on screen entry | 01 |
| V02 | Program Name must not be blank on screen entry | 03 |
| V03 | The entered Terminal ID / Program Name pair must exist in the master | 02 |
| -- | Menu control record present (indicator set on miss, not checked) | none |
| -- | Terminal ID search returned a value (on miss, screen re-displays, no error) | none |

## 7. Data Entities

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Terminal Program Setup | SCHTEM | Terminal ID + Program Name | The records maintained by this module |
| Menu Control | MENUCTL | Control key 1 | Screen control ID and control text (read-only) |

The full entity definitions and the ERD are in `SGM557-ERD.md`.

## 8. External Interfaces

### 8.1 Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SGM557CL | School user authority gate ('SCH', level 1, 'SGM557') | Available (CTLSRC) |
| SGM557 | SGM557CL | Main program (internal user number) | Available (staged) |
| SBMPGM | SGM557 | Batch print driver for the listing (program 'SGM563') | Available (CTLSRC) |
| DATE10 | SGM557 | System date with century (60-second call timeout) | Available (CTLSRC) |
| SGM559 | SGM557 | Terminal ID search (Cmd 02) | Not found |
| SGM558 | SGM557 | Record entry/save (add flag, Terminal ID, Program Name, internal user number) | Not found |
| SGM563 | (via SBMPGM) | Setup listing report program | Not found |

### 8.2 Files

| File | Type | Access |
|---|---|---|
| SGM557FM | Display file | read/write (SCRN1) |
| MENUCTL | Disk file | read (chain) |
| SCHTEM | Disk file (keyed) | read (chain / setll / setgt / read / readp); writes via SGM558 only |

### 8.3 Downstream Usage Observed In Other Staged Modules (out of scope, informational)

Other staged modules consume SCHTEM, which indicates the business effect of the
records maintained here: SOE520 enables a pre-order option only when a SCHTEM record
exists for the current job terminal and program 'SOE520'; SGM710 lists the terminal
IDs whose program is 'SPM885' (eDDA NETs terminal enquiry); SST734/SST934/SST742
also chain SCHTEM. These behaviours come from the other modules' source and are not
part of this module's specification.

## 9. Security and Authorization

- Entry gate: SGM580 called by the controller with the exact parameter list
  ('SCH' group, signed-in user profile, minimum level 1, internal user number
  [returned], user level [returned], program name 'SGM557', cancel code [returned],
  school number [returned], special level [returned]).
- Failure behaviour: any cancel code other than 'OK' ends the controller at its end
  label; SGM557 is never called.
- The signed-in user's internal number is threaded through SGM557 into SGM558 on
  every save call, so record entries are attributable to the user.
- No cross-school (SGM527) check exists in this module (BR-013).
- Access is otherwise enforced by the calling menu (S625) and IBM i object authority.

## 10. Error Messages

| # | Message (as in source) | Raised when |
|---|---|---|
| 01 | "Terminal ID must not bt blanks !" (typo "bt" as in source) | Terminal ID blank on screen entry |
| 02 | "Record not exist, please check !" | Entered pair not found in the master on screen entry |
| 03 | "Program Name must not be blank !" | Program Name blank on screen entry |

Message display: the error text is copied to the on-screen error field (line 19)
and the message level-1 output position is line 15, column 60 (ERR specification).
The field that failed is highlighted; the screen is re-displayed with its previous
contents kept.

## 11. Known Gaps and Business Risks

1. **SGM558, SGM559 and SGM563 are not staged.** The add/update save logic, the
   search behaviour, and the report layout are "Unable to determine from source
   code."
2. **No in-program update path.** SGM557 only saves through the add path (Cmd 09)
   and the search-not-found path. A plain entry never writes. If record updates are
   expected from this menu, they are either performed inside SGM558 (unknown) or not
   supported at all.
3. **Ambiguous add flag on the search path.** The search-not-found path calls SGM558
   with the add flag blank (not 'A'), while the explicit add path uses 'A'. Whether
   blank means "update" or "add or update" is "Unable to determine from source
   code."
4. **SCHTEM file layout not staged.** Only the Terminal ID and Program Name fields
   are referenced by this module; other fields used by other modules are not
   documented here.
5. **Unchecked menu control miss.** A missing MENUCTL record is indicated but not
   handled.
6. **Roll keys on an empty master.** If SCHTEM holds no records, the roll-key
   branches do not clear the display fields after a failed read; previous values may
   remain on screen.
7. **Hardcoded listing program.** The print command always submits SGM563; there is
   no user selection of what to print.

## 12. Considerations for Modernisation

- Provide a single, explicit save path (add and update) with a confirmation, instead
  of saving only on the add/search-miss paths.
- Make the roll keys genuinely page (previous/next) and handle an empty master
  explicitly.
- Validate the presence of the menu control record at start-up.
- Centralise and document the SCHTEM business semantics; at least five other staged
  modules depend on it, and its DDS is not part of this module's staging.
- Replace the GOTO/TAG control flow (single 100+ line main loop) with structured
  per-command subroutines; remove the dead empty-file branches.
- Consider scoping the listing to the school or terminal in use rather than a fixed
  program-wide report.
