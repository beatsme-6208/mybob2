# KIOSK Course Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S643 -- KIOSK Course Enquiry
> **Primary Program:** KSC520 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S643 "KIOSK Course Enquiry". The module is a read-only enquiry screen: the user sees
the list of courses that are maintained on the KIOSK course schedule header file,
starting from an optional "start from course code", optionally filtered by course
status. For each listed KIOSK course the screen shows the course code, the course
description (looked up in the course master), and the KIOSK status.

Every rule carries a one-line source evidence reference. Where the staged source
cannot prove a behaviour, the text says "Unable to determine from source code."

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

The KIOSK course schedule is the set of classes and courses exposed to the KIOSK
booking front end. The courses that may appear on it are controlled by a KIOSK
course header file (physical file KSCCSH): each record carries a course short
name, a course number, and a status. This module (S643 / KSC520) is a simple
read-only browser over that file.

On start-up the program:

- opens the screen control file and chains the key record for the screen header,
- calls the date utility (DAT508) to obtain the system date with century,
- sets the status filter to "A" (Active) by default,
- performs the initial search automatically: it positions the KIOSK course header
  file at the beginning (or at the entered start course code) and reads forward to
  the end of the file, displaying every record whose status matches the filter,
  together with the course description resolved from the course master.

The user can then:

- enter a "start from course code" (a valid course short name from the course
  master) and a status value,
- press Enter: if a field was changed, a new search runs; otherwise the existing
  list is redisplayed,
- press Cmd 01 (Return) to leave the module.

The program is enquiry only. It opens every database file read-only and performs
no create, update, or delete operation anywhere in the staged source.

## 2. How to Access This Module

- Menu S643 "KIOSK Course Enquiry" calls program KSC520 directly.
- There is no CLP wrapper and no program-level authority gate (no SGM580, no
  GETUSR, no SGM527 cross-school check in the staged source). Access is enforced
  by the calling menu and IBM i object authority.

## 3. User Stories

Full user stories are in `KSC520-User-Stories.md`. Summary:

| Story | One-line summary |
|---|---|
| US-001 | Open the module from the menu with menu/object authority only |
| US-002 | See the KIOSK course list for active courses on start-up |
| US-003 | Search from a start course code and view the course description |
| US-004 | Rerun the search when a search field is changed |
| US-005 | Leave the module with Cmd 01 (Return) |

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only

The staged source contains no CLP wrapper, no SGM580/GETUSR call, and no SGM527
cross-school check. Access control is by the calling menu and IBM i object
authority on KSC520 and the files it opens.

*Evidence: KSC520.RPG has no CALL to any authority program; only DAT508 is
called (line 28).*

### BR-002: Screen Header Comes From The Screen Control File

On start-up the program opens the screen control file (MENUCTL) and chains the
key record; the control text is shown in the screen header. If the chain fails
(indicator 99) the program simply closes the file and continues -- the header
area is then blank, but the module remains usable.

*Evidence: OPEN/CHAIN MENUCTL 99 / CLOSE MENUCTL, lines 22-24; no exit path on
99.*

### BR-003: The Screen Shows The System Date And Time With Century

The screen header line shows the current date and time. The date is obtained by
calling the date utility DAT508, which reads the system date file (INVDAT) and
converts it to an 8-digit date with century.

*Evidence: CALL 'DAT508' PARM SCDATE, lines 28-29; DSPF SCRN1 displays SCDATE
and TIME at row 1.*

### BR-004: Initial List Is Loaded Automatically And Shows Active Courses Only

Before the first screen display, the status filter is initialised to "A" and the
initial search runs. The user therefore first sees the KIOSK course header
records whose status is "A" (Active), without entering anything.

*Evidence: MOVEL 'A' WSTS (line 31); EXSR NEWOPT (line 35) precedes the first
EXFMT (line 40); NEWOPT/LDSFLE skip records where the status field is not blank
and differs from the record status (lines 119-122).*

### BR-005: Search Is A Forward Read From The Start Course Code To End Of File

The "start from course code" positions the KIOSK course header file at the first
record whose course short name is greater than or equal to the entered code
(SETLL), and the program then reads forward to end of file, displaying each
record that passes the status filter. There is no end code and no range search:
the search always runs to the end of the file. A blank start code searches from
the first record in the file.

*Evidence: SETLL CCODE KSCCSH (line 101); READ KSCCSH 55 loop to end of file,
lines 115-135.*

### BR-006: Status Filter Matches Exactly, Blank Means All

The one-character status filter on the screen is compared exactly against each
KIOSK course header record status. When the filter is blank, every record is
displayed regardless of status.

*Evidence: WSTS IFNE *BLANK AND WSTS ANDNE KSSSTS -- GOTO READER (skip record),
lines 119-122.*

### BR-007: After The Initial Load, Any Non-Blank Status Is Rejected

On every user response (other than Cmd 01), if the status field is not blank the
program displays the error "Status must be A, I or Blank." and redisplay the
screen without rerunning the search. The screen prompt text advertises
"A-Active, I-Inactive, Blank for all", but the staged code rejects every
non-blank value -- including "A" and "I". The practical effect is:

- the initial automatic load (BR-004) is the only search that ever runs with a
  non-blank status, and
- to rerun a search the user must clear the status field to blank; the search
  then displays all statuses.

*Evidence: WSTS IFNE *BLANKS -- MOVEL ERR,01 ERROR, SETON 22, GOTO START
(lines 65-69); error text line 142; screen prompt text DSPF lines 74-75.*

### BR-008: The Start Course Code Must Be A Valid Course (Or Blank)

If a start course code is entered, it must exist in the course master (looked up
by course short name). If it does not exist, the error "Course Code is not
exists." is displayed, the course description is cleared, and the screen is
redisplayed without a new search. A blank start course code is valid and starts
the search at the first KIOSK course header record.

*Evidence: CCODE IFNE *BLANKS / CHAIN SGMCCTL1 99 / MOVEL ERR,03 ERROR,
SETON 21, GOTO START (lines 52-62).*

### BR-009: The Entered Course Code Shows Its Description When Valid

When the entered start course code resolves in the course master, its course
description (40 characters) is displayed next to the code on the screen.

*Evidence: CHAIN success -- MOVEL SGCDSC CRSDSC (line 54); CRSDSC displayed on
SCRN1 (DSPF line 65).*

### BR-010: A New Search Runs Only When A Search Field Has Been Changed

After validation passes, a new search (repositioning the file and reloading the
subfile) is executed only when the change-on-screen indicator is set -- that is,
only when the user has changed a field on the screen since the last display.
Otherwise the existing list is redisplayed as it was.

*Evidence: indicator 02 = CHANGE(02) in DSPF; 02 DO -- EXSR NEWOPT, GOTO START
(lines 75-78).*

### BR-011: Each Displayed Row Resolves Its Course Description From The Course Master

For every KIOSK course header record displayed, the program looks up the course
description in the course master by the KIOSK course short name. If the lookup
fails, the row is still displayed, with a blank description.

*Evidence: CHAIN KSSCSE SGMCCTL1 91 / N91 MOVEL SGCDSC YGCDSC (lines 125-126);
row is written regardless of 91 (lines 127-133).*

### BR-012: Cmd 01 (Return) Ends The Program

Cmd 01 blanks the course code and exits to the calling menu. No confirmation is
required and nothing is written.

*Evidence: KA DO -- MOVEL *BLANKS CCODE, GOTO END -- SETON LR, RETRN (lines
45-48, 86-88).*

### BR-013: The Module Is Read-Only

Every database file used by the program is declared read-only (IF E DISK) and
the only workstation file is a display file. No create, update, delete, or print
write occurs anywhere in the staged source.

*Evidence: F specs lines 12-14 (IF E); no UPDATE/DELETE/CREATE/REPLACE ops.*

### BR-014: The Subfile Holds 13 Lines, Displays 12, And No Page-Down Is Handled

The result subfile is defined with size 13 and page 12. The program has no
command that pages forward through more than one page of results: the only
commands processed are Cmd 01 (Return) and the change-on-screen indicator.
Consequently the user effectively sees at most the first 12 rows of a search;
rows loaded beyond the 13-line subfile capacity are not retained, and there is
no way in the staged program to bring them on screen. To view later parts of
the file the user must start a new search from a later start course code.

*Evidence: SFLSIZ(0013) SFLPAG(0012) (DSPF lines 25-26); only KA and 02 are
handled (lines 45, 75); ROLLUP(03) exists but no Cmd 03 logic is in the RPG.*

### BR-015: A "Course Code must not be blank" Message Is Defined But Never Triggered

The ERR file defines message 02 "Course Code must not be blank.", but no
statement in the staged source references it; a blank course code is accepted
(BR-008). The message is effectively dead text.

*Evidence: message text line 143; MOVEL ERR,xx references are 01 (line 66) and
03 (line 58) only.*

### BR-016: An Empty Result Shows An Empty Subfile

If the search produces no rows, the subfile location indicator (0) is used as
the first subfile record number, and the screen displays the (empty) subfile
area with no rows.

*Evidence: INFDS subfile-location indicator (line 19); Z-ADD SFLLOC SFSTRT
(line 71); N51 SFLDSP (DSPF line 34).*

## 5. Process Flow

1. Open and chain the screen control file for the header (BR-002).
2. Get the system date with century (DAT508) (BR-003).
3. Default the status filter to "A" (BR-004).
4. Run the initial search: position the KIOSK course header file at the start
   course code (beginning of file if blank), read forward to end of file, keep
   rows whose status matches the filter (blank = all), resolve each row's course
   description from the course master, load up to the subfile capacity (BR-005,
   BR-006, BR-011, BR-014).
5. Display the screen (date/time header, status field, start course code and its
   description, the subfile of KIOSK courses, and any error text) (BR-003).
6. Wait for the user:
   - Cmd 01 (Return) -> end (BR-012).
   - Validate the start course code: if entered and not a valid course, show
     error 03 and redisplay (BR-008).
   - Validate the status: if not blank, show error 01 and redisplay (BR-007).
   - If a field changed since the last display, rerun the search (BR-010) and
     redisplay; otherwise redisplay the existing list.
   - Loop to step 6.

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Start From Course Code | Blank is accepted; if entered it must exist in the course master by short name | "Course Code is not exists." (03) |
| V2 | Status | Must be blank (any non-blank value is rejected, despite the "A / I / Blank" prompt) | "Status must be A, I or Blank." (01) |

Both validations run on every user response except Cmd 01. A failed validation
redisplay the screen with the error line set; no search runs in that round.

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| KIOSK Course Header | KSCCSH | Read: source of the displayed list (SETLL on course short name, forward read to end of file) |
| Course Master | SGMCCT | Read: course description for the entered code and for each listed row (via logical SGMCCTL1) |
| Course Master by Short Name | SGMCCTL1 (logical on SGMCCT) | Read: unique key on course short name used for both lookups |
| Screen Control | MENUCTL | Read: chain key record for the screen header |
| Current Date | INVDAT | Read (indirect, via DAT508): system date with century |

Detailed field-level definitions are in `KSC520-ERD.md`.

## 8. External Interfaces

| Interface | Type | Direction | Purpose |
|---|---|---|---|
| DAT508 | CALLED program | Out | Returns the 8-digit system date with century for screen display |
| KIOSK booking front end | Data consumer | Out (indirect) | Consumes the KIOSK course schedule data that this module displays; KSC520 itself only reads it |

No other external systems, interfaces, or output media are used by the staged
source. The display file is defined with the PRINT keyword, but the program
performs no printer writes.

## 9. Security and Authorization

- There is no program-level authentication: no CLP, no SGM580, no GETUSR, no
  SGM527 cross-school check (BR-001).
- Access is controlled by menu authority (who may open menu S643) and IBM i
  object authority on program KSC520 and files KSC520FM, KSCCSH, SGMCCTL1,
  MENUCTL.
- There is no user-specific filtering of the data shown: every authorised user
  sees the same KIOSK course header records.

## 10. Error Messages

Messages are defined in the program's ERR message file:

| ID | Text | Raised when |
|---|---|---|
| 01 | Status must be A, I or Blank. | Status field is not blank on a user response (any value, including A and I) |
| 02 | Course Code must not be blank. | Defined but never raised by the staged source |
| 03 | Course Code is not exists. | Entered start course code does not exist in the course master |

Errors are displayed in the red error line (row 21) of the screen; the screen
is redisplayed without rerunning the search.

## 11. Known Gaps and Business Risks

1. **Status filter is unusable after start-up (BR-007).** The screen prompts
   "A-Active, I-Inactive, Blank for all" and defaults the field to "A", but any
   non-blank value is rejected on user response. A user who simply presses
   Enter is told "Status must be A, I or Blank." even though "A" was the
   default. Only a blank status is ever accepted, so the "all" behaviour is the
   only user-selectable one. The screen text and the code are out of sync.
2. **No paging of results (BR-014).** Searches run to end of file but the
   subfile holds 13 lines with 12 displayed, and no page-down command is
   handled. For a KIOSK course header file with more than 12 matching rows the
   user cannot see the rest unless they re-search from a later course code.
3. **No end code for the search (BR-005).** The enquiry is always
   "start from code to end of file"; a bounded range cannot be requested.
4. **Untranslated messages.** The staged message texts contain English
   translation gaps (e.g. "Course Code is not exists.") as written in source.
5. **Screen control chain failure is silent (BR-002).** If MENUCTL cannot be
   chained, the program continues with a blank header instead of reporting it.

## 12. Considerations for Modernisation

- Reconcile the status validation with the screen prompt: either accept A and I
  (the skip logic in the search is already written for it) or change the prompt
  to "Blank only".
- Add a proper list/paging mechanism (or server-driven pagination) so the whole
  result set is reachable, and consider an end course code to bound the search.
- Replace the ERR message file with a message file (QCPFMRG) with message IDs
  for maintainability; remove or implement the dead message 02.
- Move the screen header into a proper screen-title mechanism; handle a failed
  screen-control chain explicitly.
- In a modern stack this module is a thin read-only list page over one table
  with a foreign-key description lookup -- a straightforward table-driven query
  with status filtering and paging.
