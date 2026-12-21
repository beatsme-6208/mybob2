# Waiting List Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S644 "Waiting List Enquiry" (program SST988, no CLP
wrapper). Every story and acceptance criterion is traceable to the staged
source (SST988.RPG, 861 lines; SST988FM.DSPF, 239 lines). Where behaviour is
not provable from the staged source, the text says "Unable to determine from
source code."

The module is functional from the initial display: the command blocks in the
main loop are one-shot conditioned loops (BR-015), so every user response
terminates normally. Where the staged wiring deviates from the obvious
intended behaviour (page-down routed through the course picker, BR-014;
field change + Enter routed through the school picker, BR-021), the story
states the behaviour exactly as staged.

## Metadata

| Item | Value |
|---|---|
| Module | S644 -- Waiting List Enquiry |
| Primary Program | SST988 (RPG OPM) |
| Controller | None (no CLP; menu calls SST988 directly) |
| Menu | S644 "Waiting List Enquiry" |
| Access Level | Menu and IBM i object authority, plus in-program school-level authorization (SGM527) |
| Source Files | SST988.RPG (861 lines), SST988FM.DSPF (239 lines) |
| Source Folder | 01_SOURCE_FILE\SST988_Waiting_List_Enquiry\ |
| Written (source) | 25/01/2019, Janice Tay; amended 26/07/2019 (detail screen title) and 09/10/2019 (logic, design, file fields) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: Initial Waiting List Page | US-002 |
| Epic 3: Refine The Search | US-003, US-004, US-005 |
| Epic 4: Page Through The Results | US-006 |
| Epic 5: View Entry Details | US-007 |
| Epic 6: Leave The Module | US-008 |

## How to Access This Module

The school administration user opens menu S644 "Waiting List Enquiry". The
program runs directly (no CLP, no program-level authority gate); access is
controlled by the menu and by IBM i object authority, and school-level data
authorization is enforced in-program. The first screen shows the system date
and time, a school field (pre-filled with the user's default school), a
course code field, a remove date field (pre-filled with today), preferred
class time fields (month/day/time/AM-PM), a preferred class number, a contact
number, and a subfile of waiting list entries.

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "Waiting List Enquiry" from
the menu, so that I can check the waiting list.

Acceptance criteria:
- The menu option S644 starts program SST988 directly; there is no CLP
  wrapper and no program-level authentication step in the staged source.
- The screen header is loaded from the screen control file; if that lookup
  fails the screen still opens (header blank) and the module remains usable
  (BR-002).
- My user number is taken from my user profile record; if I have no profile
  record, user number 0 is used and I get no default school and no authorised
  records (BR-003).
- The school field is pre-filled with my default school (the store number
  from my access record with default flag 'Y') and the store name is shown
  beside it; if I have no default record the school field is blank, meaning
  "all authorised schools" (BR-004).
- The screen shows the system date (with century, from the DAT508 utility)
  and time at the top, the "Waiting List Enquiry" title, the filter fields,
  the subfile, and the help lines "Cmd 01 = Return", "Cmd 02 = School",
  "Cmd 03 = Course".

Related rules: BR-001, BR-002, BR-003, BR-004

## Epic 2: Initial Waiting List Page

### US-002 | See the initial waiting list page
As a school administration user, I want the screen to show waiting list
entries immediately, so that I can check the current waiting list without
entering anything.

Acceptance criteria:
- The remove date field is pre-filled with today's date (not blank); the
  initial list therefore shows entries not yet removed -- entries whose
  remove date is on or after today, or whose remove date is blank -- for the
  default school (BR-005, BR-009).
- With my default school pre-filled, the list shows entries for that school;
  with a blank school it shows entries for every school I am authorised for
  (per-record authorization, unauthorized schools silently excluded)
  (BR-004, BR-007).
- Each row shows: the selection column (for 'I'), the school number (red),
  the course code (yellow), the date of birth (DD MM YYYY), and the entry's
  first three preferred class slots (intake month, day, start time, AM/PM)
  under the column heading "1st Choice / 2nd Choice / 3rd Choice".
- The subfile displays at most 10 rows per page (subfile size 11, page 10);
  the program loads up to 20 rows, and rows beyond the subfile capacity are
  not visible (BR-013).
- If there are no matching entries, the screen displays an empty subfile
  area.
- The remove date filter is active for the initial load in its default
  (today) form (BR-005).

Related rules: BR-005, BR-006, BR-007, BR-009, BR-013

## Epic 3: Refine The Search

### US-003 | Restrict the list to a specific school
As a school administration user, I want to enter a school number (or use
Cmd 02 to look my school up) and get the waiting list for that school, so
that I can work on one school at a time.

Acceptance criteria:
- Cmd 02 (School) opens the school search utility; a confirmed selection
  loads the returned school number into the school field, a cancel leaves
  the field unchanged (BR-006). The utility's own screen and behaviour are
  Unable to determine from source code (its staged source is a placeholder
  stub).
- A blank school is accepted and the school name shows "Blank for all
  authorised schools"; an entered school must exist in the store table
  (error "Please enter valid school number.") and must be authorised for me
  (error "You are not authorised to access this school.") (BR-007).
- After the picker closes -- whether I select a school or cancel -- the
  search re-runs from the first page: the subfile is cleared, the waiting
  list is repositioned at the school number, and the first page is reloaded
  (BR-006).
- The store name is displayed beside the school field when valid.

Related rules: BR-006, BR-007, BR-021

### US-004 | Restrict the list by course code
As a school administration user, I want to enter a course code (or use
Cmd 03 to pick a course) and get the waiting list for that course, so that I
can see who is waiting for a specific course.

Acceptance criteria:
- Cmd 03 (Course) opens the course picker; a blank result (cancel) returns
  to the screen with no change (BR-014).
- A picked course is looked up in the course master: when found, the course
  code and its description are shown on the screen; when not found, the
  course fields are silently cleared (no error message) (BR-008).
- A blank course is accepted in the explicit validation (which runs on Cmd 02
  responses and every Enter, not on the Cmd 03 / page-down path) and the
  description shows "Blank for all courses"; an entered course must resolve
  in the course master by short name (error "Please enter valid course
  code."), and its description is echoed beside the code (BR-008).
- Behaviour as staged: a confirmed course selection does not re-run the
  search. It appends one further page of rows to the subfile (read forward
  from where the previous page stopped) without clearing the subfile or
  repositioning the file, so the first page stays as originally loaded and
  is not refiltered by the newly selected course (BR-014, BR-020). The
  course filter takes effect for the user when the course code field is then
  part of a re-search (for example a subsequent Cmd 02 or field change +
  Enter, BR-006).

Related rules: BR-006, BR-008, BR-014, BR-020

### US-005 | Filter by remove date, preferred class time, class number, and contact number
As a school administration user, I want to combine the remove date,
preferred class time (month/day/time/AM-PM), preferred class number, and
contact number filters, so that I can find entries matching specific
criteria.

Acceptance criteria:
- Remove date: must be a valid date in DDMMYYYY format (on failure an error
  line is shown from a message slot whose text is not defined in the staged
  source) and within the accepted year range (utility-supplied message)
  (BR-010). Entries shown are those not removed before the entered date:
  records whose remove date is on or after the entered date, plus records
  with a blank remove date; records removed strictly before the entered date
  are excluded; a blank field shows every entry (BR-009).
- Preferred class time: an entry matches when any of its up to five
  preferred slots matches every preference element I entered; all-blank
  preferences apply no preference filter (BR-011).
- Preferred class number (zero = all) and contact number (blank = all) are
  exact-match filters (BR-012).
- Changing any of the nine search fields and pressing Enter (without a
  command key) re-runs the search from the first page -- but as staged it
  first opens the school picker (the field change sets the same response
  indicator as Cmd 02), and the re-search runs after the picker closes,
  whether I select a school or cancel (BR-021, BR-006).
- Validation of the entered school, course, and remove date runs on Cmd 02
  responses and on every Enter (with or without a field change); a failed
  validation shows the error and does not re-search, so I must correct the
  field before the new filter can take effect (Section 6 of the Business
  Rules Wiki).

Related rules: BR-006, BR-009, BR-010, BR-011, BR-012, BR-021

## Epic 4: Page Through The Results

### US-006 | Page down through the results
As a school administration user, I want to press the page-down (rollup) key
to see the next page of waiting list entries, so that I can view all
matching entries.

Acceptance criteria as staged:
- Page-down is shown on the subfile when it is not empty.
- Behaviour as staged: the page-down key and Cmd 03 (Course) share the same
  response indicator, so pressing page-down opens the course picker (BR-014).
  If I cancel the picker (blank result), I return to the screen with no
  change. If I confirm a course, one further page of rows is appended to
  the subfile (forward read from where the previous page stopped) -- but the
  subfile is not cleared and the file is not repositioned, so the first page
  stays as originally loaded (BR-014, BR-020).
- There is no pure page-down behaviour as staged; this is a confirmed
  defect (Known Gap 1).
- Each page holds at most 10 visible rows (subfile size 11, page 10), even
  though the program loads up to 20 rows (BR-013).

Related rules: BR-013, BR-014, BR-020

## Epic 5: View Entry Details

### US-007 | View the full detail of a waiting list entry
As a school administration user, I want to mark a row with 'I' and press
Enter to see the full detail of that waiting list entry, so that I can check
the student's complete profile and all five preferred class slots.

Acceptance criteria:
- The help line "'I' = View Details" is shown when the subfile has rows.
- Marking 'I' on a row and pressing Enter (a plain Enter with no command key
  and no field changed) goes directly to the selection scan: marking 'I'
  does not open the school picker (subfile row fields are not part of the
  control record's change detection, BR-021).
- For each 'I' marked row, in row order: the mark is cleared, the row is
  written back, and the detail screen is displayed for that entry; multiple
  marked rows are shown in sequence, one detail screen per marked row
  (BR-016).
- Before the scan, validation of the entered school, course, and remove date
  runs (as on every Enter): if any entered field is invalid, the error is
  shown and the detail view is not opened until the field is corrected
  (Section 6 of the Business Rules Wiki).
- The detail screen shows: school number and store name, course code and
  description, the student's names (first/surname, middle/last, other),
  student number, date of birth, contact name, contact number, e-mail,
  trial-lesson flag, preferred class number, remark, remove date, and all
  five preferred class slots (intake month, day, start time, AM/PM) (BR-019).
- The detail record is re-read by school number plus creation date and
  creation time; if that re-read fails the program returns to the list
  (BR-019).
- Any key on the detail screen returns to the list.

Related rules: BR-016, BR-019, BR-021

## Epic 6: Leave The Module

### US-008 | Leave the module with Cmd 01
As a school administration user, I want to press Cmd 01 (Return) to leave,
so that I can get back to the menu quickly.

Acceptance criteria:
- Cmd 01 on the main screen ends the program and returns to the calling
  menu (BR-017).
- No data is created, updated, or deleted by this module in any scenario
  (the module is enquiry-only; the only write in the source is a
  display-file subfile write-back in the selection path) (BR-018).
- No confirmation is required to leave.

Related rules: BR-017, BR-018

## Known Gaps and Business Risks (from the User Stories)

1. **Page-down (ROLLUP) is hijacked by the course picker (US-006).** The
   page-down key and Cmd 03 share the same response indicator; pressing
   page-down opens the course picker, and the next page is only appended as
   a side effect of a confirmed course selection (subfile not cleared, file
   not repositioned). There is no pure page-down behaviour as staged
   (BR-014).
2. **A course selection never re-searches (US-004).** The course-found
   branch sets the re-search flag, but the flow returns to the screen before
   it can be read; the first page remains unfiltered by the new course
   (BR-020).
3. **Field change + Enter opens the school picker (US-005).** Typing into
   any of the nine search fields and pressing Enter behaves like Cmd 02: the
   school picker opens first, then a full re-search from page 1 always runs,
   even if the picker is cancelled (BR-021).
4. **Page-size mismatch (US-002, US-006).** The program loads up to 20 rows
   per page but the subfile holds 11 (displays 10); rows 11-20 are loaded
   but cannot be viewed (BR-013).
5. **The initial list is the current waiting list, not the history (US-002).**
   The remove date field is pre-filled with today, so the initial page shows
   entries not yet removed; the "Blank For All" option (clear the field) is
   the way to see already-removed entries (BR-005). The screen label "Remove
   Date >= :" matches the coded comparison (BR-009).
6. **Message 13 (invalid remove date format) has no defined text in the
   staged source (US-005)** (BR-010).
7. **The school search utility (SGM526) content is not staged (US-003).**
   Only a placeholder stub is staged; its screen and behaviour are Unable to
   determine from source code.
