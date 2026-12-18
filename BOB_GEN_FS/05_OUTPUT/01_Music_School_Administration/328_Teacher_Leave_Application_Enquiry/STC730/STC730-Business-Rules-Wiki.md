# Teacher Leave Application Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Teacher Leave Application Enquiry module (STC730) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence.
This module is a read-only enquiry: it never creates, changes, or deletes any record.

Note: the RPG header comment describes the program as "Display Teacher Medical Leave
Records Detail for enquiry purpose" (25/03/2013, Tee Chong Hong); the screen title
('Teacher Leave Application Enquiry') and the instruction set menu text are treated as
authoritative.

**DDS screen references:** SCRN1 (search + application list subfile, with SCRN3
footer), SCRN2 (subfile rows) -- confirmed from local read of STC730FM.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Teacher Leave Application Enquiry module lets authorised staff list the leave
applications of one teacher, optionally restricted by application status, by an
application start date (StartDate From), and by leave type. For the selected teacher
the screen also shows the teacher's name, the teacher's quit date, and the current
leave balance in hours for the two balance types (HL and MC) summed across all
entitlement records valid at the current year-month. Each list row shows the
application number, leave type, start and end dates, start time, hours, a day/hour
label ('Hour', 'Day ', or blank), the reason, and the application status. Marking a
row with I opens the leave application detail screen (a separate program, STC731).

The list is driven by the leave application file (STCAPLL2), positioned on the teacher
number; the status filter, the start-date filter, and the leave-type filter are all
applied while reading; the leave type field also shows its description and a
'(Blank for all)' caption when blank.

| Property | Value |
|---|---|
| Module Name | Teacher Leave Application Enquiry |
| Primary Program | STC730 |
| Controller | STC730CL (staged) |
| Screen File | STC730FM |
| DDS Record Formats | SCRN1 (search + list), SCRN2 (subfile rows), SCRN3 (footer) |
| Primary Database File | STCAPLL2 -- Leave Application (keyed view 2) |
| Related Files | STCMST (teacher master), STCETLL2 (leave entitlement, keyed view 2), STCLVT (leave type), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher Leave Administration |

---

## 2. How to Access This Module

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Select the Teacher Leave Application Enquiry option from the Music School Administration menu |
| 3 | The controller performs the standard system authentication (SGM580) for the School area at minimum level 1; the authentication also resolves the school user number, which is passed to the module; if access is denied the program ends before any screen is shown |
| 4 | The enquiry screen (SCRN1) opens with a blank teacher number (editable), blank status with the caption "(Blank for all)", blank start date, and blank leave type with a '?' prompt (its "(Blank for all)" caption appears after the first search) |

The RPG program can also be called directly by another program passing a teacher
number and a school user number; in that mode the module opens pre-scoped to that
teacher with the name, quit date, and the first list page already loaded, and the
teacher number field is displayed locked (the field is changeable only in menu mode).

---

## 3. User Stories

### US-001: Access the Teacher Leave Application Enquiry

**As a** Music School Administration staff user,
**I want to** open the Teacher Leave Application Enquiry module,
**so that** I can look up leave applications raised by teachers.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

The enquiry screen opens (green-screen title: 'Teacher Leave Application Enqui-ry',
DDS record format: SCRN1). Header shows the system name, date and time.

---

### US-002: Select the Teacher

**As a** Music School Administration staff user,
**I want to** enter (or have pre-filled) a teacher number and see the teacher's
name, quit date, and current leave balances,
**so that** I know which teacher I am looking at and what entitlement they hold.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

#### Acceptance Criteria

- An empty teacher number is rejected with the message "Teacher# must not be BLANK."
- A teacher number that does not exist is rejected with "Teacher# does not exist,
  please check."
- When a valid teacher is entered, the full name is shown next to the field, the
  quit date is shown (or blank if the teacher has no quit date), and the HL and MC
  balance hours are shown.
- In delegated mode (teacher passed in) the teacher field is locked and the module
  is pre-scoped and pre-loaded.

---

### US-003: Filter by Application Status, Start Date, and Leave Type

**As a** Music School Administration staff user,
**I want to** restrict the list to an application status, an application start date,
and a leave type,
**so that** I only see the applications I need.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-010

#### Acceptance Criteria

- The Leave Status field is optional; when left blank the list shows all statuses
  (caption "(Blank for all)").
- An optional '?' prompt on the status field fills a value from the 'SAPSTS'
  reference table.
- The StartDate From field is optional; when blank (zero) no date filtering is done.
- When entered, the start date must be a valid DD/MM/YYYY date, otherwise "Invalid
  date input, try again !" is shown.
- Applications started before the From date are not shown; there is no "To" date
  boundary in the list.
- The Leave Type field is optional; when set, records with a different leave type
  are skipped (blank = all).

---

### US-004: Show the Leave Type Description

**As a** Music School Administration staff user,
**I want to** enter a leave type (or use the '?' prompt) and see its description,
**so that** I can confirm the leave type I am interested in.

**Business Rules Covered:** BR-009

#### Acceptance Criteria

- When a leave type is entered that exists in the leave type register, its
  description is shown in pink next to the field.
- When the leave type is left blank, the description area shows the caption
  '(Blank for all)'.
- When '?' is entered in the leave type field, a value is retrieved from the leave
  type reference table ('SAPLVT') and filled in; a blank result leaves the field
  blank.
- When a leave type is entered, the list is filtered to that type only (records with
  a different leave type are skipped).

---

### US-005: Review the Application List

**As a** Music School Administration staff user,
**I want to** see the teacher's leave application records listed,
**so that** I can review their leave history.

**Business Rules Covered:** BR-008, BR-009, BR-011

#### Acceptance Criteria

- Each list row shows the application number, leave type, start date, end date, start
  time, hours (2 decimal places), a day/hour label ('Hour', 'Day ', or blank), the
  reason, and the application status.
- Dates are displayed in DD/MM/YYYY format (stored as numeric YYYYMMDD).
- When a status filter is set, records with a different status are skipped.
- When a leave type is set, records with a different leave type are skipped (blank =
  all).

---

### US-006: Page Through the Application List

**As a** Music School Administration staff user,
**I want to** page forward through the application list,
**so that** I can review all of a teacher's applications even when there are more
than 13.

**Business Rules Covered:** BR-012

#### Acceptance Criteria

- The list shows 13 rows at a time.
- When the matching records run past one page the roll key becomes available and the
  next page loads.
- When no records match, no list rows are shown and no row can be selected.

---

### US-007: View Application Detail

**As a** Music School Administration staff user,
**I want to** mark an application row with I and have the full application detail
opened,
**so that** I can inspect the complete application.

**Business Rules Covered:** BR-013

#### Acceptance Criteria

- I mark a list row with I and press Enter; the application detail program (STC731)
  opens for that application, receiving the school user number (resolved by the
  authentication in the controller) and the application number.
- After returning from the detail, the row's I mark is cleared.
- Any other character entered in the selection column is rejected with the message
  "Please select by 'I' the record !" (the invalid mark is not auto-cleared).

---
---

## 4. Business Rules

### BR-001: Authentication Required Before Entry

**Rule:** Only authenticated School users may open this module.

**Detail:** The controller (STC730CL) calls the standard system authentication program
(SGM580) for the School area at minimum level 1 before the module is started. SGM580 also
resolves the caller's school user number, which is passed into the module and later
forwarded to the detail program.

**Business Impact:**
- Pass: the enquiry screen opens.
- Fail: the program ends before any screen is shown; the user returns to the menu.

---

### BR-002: Two Entry Modes (Menu and Delegated)

**Rule:** The module can be opened from the menu with a blank, editable teacher field, or
directly by another program that passes a teacher number.

**Detail:** Confirmed from source code: in menu mode the teacher number field is
underlined (changeable). When a teacher number is passed in (delegated mode), the field is
locked (protected, shown in red) and the module is pre-scoped to that teacher: the name,
quit date, first page of the list, and the HL/MC balances are loaded before the first
display.

**Business Impact:**
- Menu mode: the user chooses the teacher.
- Delegated mode: the calling program has already chosen the teacher; the user can still
  filter and page, but the teacher is fixed.

---

### BR-003: Current Leave Balance Shown for HL and MC

**Rule:** The screen shows the teacher's current leave balance in hours for the two balance
types (HL and MC).

**Detail:** For each type, the entitlement records are summed, but only records whose
validity window (from year-month to to year-month) includes the current year-month are
included. The balances are recomputed on every new-search command and on delegated entry.

**Business Impact:**
- The "Bal HL/MC AsAtNow" values reflect entitlement valid at the current month, not a
  lifetime total.

---

### BR-004: Teacher Number Is Mandatory and Must Exist

**Rule:** A teacher number must be entered, and it must exist in the teacher master.

**Business Impact:**
- Blank: error "Teacher# must not be BLANK." is shown and no list is displayed.
- Non-existent: error "Teacher# does not exist, please check." is shown.

---

### BR-005: Teacher Name and Quit Date Displayed

**Rule:** When a valid teacher is selected, the teacher's full name and quit date are
displayed.

**Detail:** The full name is assembled by the shared name-assembly utility (SST508) from the
three name parts on the teacher master. The quit date is converted from storage format to
DD/MM/YYYY for display; it is blank when the teacher has no quit date.

**Business Impact:**
- The user can confirm the correct teacher and see whether the teacher has left.

---

### BR-006: Module Is Strictly Read-Only

**Rule:** The module never creates, changes, or deletes any business record.

**Business Impact:**
- No save, accept, or delete commands exist; the only user write is the local selection
  mark on list rows.

---

### BR-007: Status Filter -- Blank Means All, Value Not Validated

**Rule:** The Leave Status filter is optional; a blank value includes all statuses.

**Detail:** The caption "(Blank for all)" is shown next to the field when it is blank. A
value entered is used as-is to filter the list (records with a different status are
skipped). Validation of the status character against a fixed list is disabled in the
current source; an unknown status is accepted and simply produces an empty list.

**Business Impact:**
- No error is shown for a bad status character; the user sees an empty list.

---

### BR-008: Start Date From Is Optional and One-Sided

**Rule:** The StartDate From filter is optional; when blank (zero), no date filtering is
applied.

**Detail:** When entered, the value must be a valid DD/MM/YYYY date, checked by the shared
date-validation utility (SGM525). The filter is one-sided: only applications whose start
date is on or after the From date are shown; there is no To-date boundary.

**Business Impact:**
- Fail: error "Invalid date input, try again !" is shown and no list is displayed.

---

### BR-009: Leave Type Filters the List and Shows Its Description

**Rule:** The Leave Type filter is optional; blank includes all types. When set, only
applications of that type are shown.

**Detail:** When a leave type exists in the leave type register, its description is shown
in pink next to the field; an unknown type shows no description and no error, and the list
will be empty. The caption "(Blank for all)" is shown when the field is blank. A '?'
entry retrieves a value from the leave type reference table ('SAPLVT') and fills the
field; a blank result clears the field.

**Business Impact:**
- The field both labels the type and restricts the list to it.

---

### BR-010: Status '?' Fill and Status Description

**Rule:** The Leave Status field supports a '?' entry that fills a status value from the
status reference table ('SAPSTS').

**Detail:** After the fill (or direct entry), the status description is looked up from the
same reference table set and shown next to the field. When the field is blank the caption
"(Blank for all)" is shown instead. A '?' that returns no value clears the field, which
then behaves as blank (all).

**Business Impact:**
- The user sees the meaning of the status character without memorising codes.

---

### BR-011: List Is Scoped to the Selected Teacher

**Rule:** Only the selected teacher's applications are listed.

**Detail:** Confirmed from source code: the application file is positioned (SETLL) on the
teacher number and read sequentially until the teacher's records end; the read never
leaves the teacher's record group.

**Business Impact:**
- No cross-teacher data is visible in a single search.

---

### BR-012: List Pages 13 Rows at a Time (Forward Only)

**Rule:** The list displays up to 13 rows per page.

**Detail:** When matching records exceed one page, the roll-up key becomes available and
loads the next page. Paging is forward only; to return to an earlier page the user must
re-run the search. When no records match, no rows are shown.

**Business Impact:**
- Long histories require repeated roll-ups.

---

### BR-013: 'I' Selection Opens the Application Detail

**Rule:** Marking a row with I and pressing Enter opens the leave application detail
program (STC731) for that application.

**Detail:** The detail program receives the school user number (resolved by the
authentication in the controller) and the application number. On return, the I mark is
cleared. Any other character in the selection column is rejected with the message
"Please select by 'I' the record !"; the invalid mark is not auto-cleared and must be
corrected by the user.

**Business Impact:**
- STC731 is a separate program; its screens and rules are Not found (source not staged).

---
---

## 5. Process Flow

1. **Access.** The user selects the module from the menu. The controller authenticates via
   SGM580 (School area, minimum level 1) and resolves the school user number; on failure
   the program ends before any screen is shown.
2. **Screen open.** The enquiry screen (SCRN1 with the SCRN3 footer) is displayed. Menu
   mode: teacher field blank and changeable; status blank with the caption "(Blank for
   all)"; start date blank; leave type blank with a '?' prompt. Delegated mode: the passed
   teacher is pre-loaded (name, quit date, first page of the list, balances) and the
   teacher field is locked.
3. **Enter search.** The user enters a teacher number (menu mode) and optionally a status
   ('?' allowed), a StartDate From, and a leave type ('?' allowed), and presses Enter. Cmd
   02 restarts the search from a fresh position and clears the list first.
4. **Validate.** Teacher# must not be blank and must exist; StartDate From must be a valid
   DD/MM/YYYY date when entered. Failures show the relevant error and redisplay the
   screen.
5. **Resolve filters.** '?' values are filled from the reference tables; the status
   description or leave type description (or the "(Blank for all)" caption) is shown.
6. **Build the list.** Up to 13 rows are read from the teacher's application records with
   the status, start-date, and leave-type filters applied during the read; dates are
   converted to DD/MM/YYYY; each row shows the hours and a day/hour label ('Hour' for
   hour-based records, 'Day ' for day-based, blank otherwise); the HL/MC balances are
   recomputed.
7. **Review and act.** The user can page forward (roll-up), mark a row with I to open the
   application detail (STC731), or press Cmd 01 to return to the menu. Invalid selection
   marks show the selection error and remain on the row until corrected.

---

## 6. Validation Rules

| Field | Rule | Message on Failure |
|---|---|---|
| Teacher# | Must not be blank | "        Teacher# must not be BLANK." |
| Teacher# | Must exist in the teacher master | " Teacher# does not exist, please check." |
| StartDate From | Optional; when entered must be a valid DD/MM/YYYY date | "Invalid date input, try again !" |
| Leave Status | Optional; value not validated (validation disabled in source) | (none -- an unknown value gives an empty list) |
| Leave Type | Optional; an unknown type shows no description and an empty list | (none) |
| Selection column | Blank or I only | "Please select by 'I' the record !" |

Note: the message "Status input is not VALID, try again !" exists in the source but is
unreachable in the current code because the validation that raises it is disabled.

---

## 7. Data Entities

| Business Entity | Physical Name | Role in This Module |
|---|---|---|
| Leave Application | STCAPLL2 | Listed (read-only), positioned by teacher number |
| Teacher Master | STCMST | Name parts + quit date for the selected teacher |
| Leave Entitlement | STCETLL2 | HL/MC balance hours (validity-window sum at current year-month) |
| Leave Type | STCLVT | Leave type description |
| System Control (screen header) | MENUCTL | Header/footer text |
| Status reference table | 'SAPSTS' (via TBLF03/TBLF04) | '?' fill + status description |
| Leave type reference table | 'SAPLVT' (via TBLF03) | '?' fill for leave type |

See the STC730 ERD document for field-level detail.

---

## 8. External Interfaces

| Interface | Direction | Purpose | Source Status |
|---|---|---|---|
| SGM580 (authentication) | Called by the controller | Authentication + school user resolution | Available (staged) |
| STC731 (application detail) | Called by the module | Detail of an 'I'-marked application | Not found (source not staged) |
| DAT508 (system date) | Called by the module | System date | Available (staged) |
| DAT507 (date conversion) | Called by the module | YYYYMMDD and DD/MM/YYYY conversion | Available (staged) |
| SGM525 (date validation) | Called by the module | DDMMYYYY validity check | Available (staged) |
| SST508 (name assembly) | Called by the module | Full name from name parts | Available (staged) |
| TBLF03 / TBLF04 (reference lookup) | Called by the module | '?' value fill and description lookup | Available (staged) |

There is no print output in this module: the display file carries a residual PRINT
keyword, but the program never writes a print file (confirmed from source code).

---

## 9. Security and Authorization

- Entry is controlled by SGM580 (School area, minimum level 1) in the controller; there is
  no additional authorization inside the module itself.
- The school user number resolved by SGM580 is carried through to the detail program,
  keeping the enquiry within the user's school scope.
- All access to business data is read-only.
- Confirmed from source code: the controller performs no menu-level authorization of its
  own; the menu structure itself is not staged, so the exact menu path is Unable to
  determine from source code.

---

## 10. Error Messages

| Message | When Shown |
|---|---|
| "        Teacher# must not be BLANK." | Teacher# blank when a search is attempted |
| " Teacher# does not exist, please check." | Teacher# not found in the teacher master |
| "Invalid date input, try again !" | StartDate From is not a valid DD/MM/YYYY date |
| "Please select by 'I' the record !" | A selection character other than blank or I on a list row |
| "Status input is not VALID, try again !" | Residual -- the validation that raises it is disabled in the current source (unreachable) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Status value validation disabled | Any status character is accepted; a bad value simply returns an empty list. The intended check and its message remain in the source, disabled. |
| One-sided date filter | Only a From date exists; there is no To date to bound long histories. |
| Invalid selection marks persist | An invalid mark is not cleared automatically; the user must correct it before the selection is honoured. |
| Forward paging only | There is no backward paging; earlier pages require a re-search. |
| File definitions not staged | STCAPLL2, STCMST, STCETLL2 and STCLVT sources were not staged; key structures are inferred from usage. |
| Detail program not staged | STC731 was not staged; its screens and rules are undocumented in this set. |
| Header comment mismatch | The RPG header describes the program as "Display Teacher Medical Leave Records Detail for enquiry purpose"; the screen title and the menu text are treated as authoritative. |
| Shared utility dependencies | Date, validation, name, and reference lookups depend on shared utilities (DAT507, DAT508, SGM525, SST508, TBLF03, TBLF04). |

---

## 12. Considerations for Modernisation

1. **Re-enable status value validation** (or remove the residual message) so users get
   feedback on invalid status codes.
2. **Add a To-date bound** (or a month picker) to bound long application histories.
3. **Auto-clear invalid selection marks** (or reject entry with a field highlight).
4. **Add backward paging** to the list.
5. **Replace the '?' convention** with a pick list for status and leave type.
6. **Replace shared utilities** (DAT507, DAT508, SGM525, SST508, TBLF03/TBLF04) with
   built-in date and reference handling.
7. **Stage STCAPLL2, STCETLL2, and STC731** so the key structures and the detail screen
   can be fully specified.

---

*Document standard: Business View v2 | Source session: December 2026*
*All statements confirmed from staged source: 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ (STC730.RPG, STC730CL.CLP, STC730FM.DSPF)*
