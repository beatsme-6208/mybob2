# Teacher Leave Application By Day
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher
Leave Application By Day module (STC772CL / STC772) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story to be considered complete.

Scope note: the module is a single self-contained RPG program (STC772) behind a
thin CL controller (STC772CL). Unlike the hourly leave flow (a five-program
chain), the day-based flow does everything in one program: entry, validation,
affected-class calculation, application write, detail write, and entitlement
update.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Leave Application By Day |
| Primary Program | STC772 |
| Controller | STC772CL |
| Menu | Music School Administration -- Teacher Leave |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='STC772') |
| Source Files | STC772CL.CLP (51 lines), STC772.RPG (1487 lines), STC772FM.DSPF (196 lines) |
| Business Area | Music School Administration |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 8 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Entry and Validation | US-002, US-003, US-004 | Choosing teacher/type/period and enforcing the leave rules |
| Epic 3: Impact Review and Acceptance | US-005, US-006, US-007, US-008 | Reviewing affected class days, accepting, and continuing |

---

## How to Access This Module

This module is accessed from the Teacher Leave area of the Music School
Administration menu. The screen title is "Teacher Leave Application By Day".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave | Teacher Leave Application By Day | STC772CL |

---

## Epic 1: Access and Security

---

### US-001 | Access the Module as an Authorised School User

**As a** school administrator,
**I want to** be sure that only authorised school staff can open the Teacher
Leave Application By Day module,
**so that** teacher leave records are protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's
  identity against the registered School Users, then only users with a School
  User account and the required access level (minimum 1) for program 'STC772'
  are allowed in.
- Given an authorised user passes the check, the controller creates the
  per-session working files and the entry screen opens.
- Given an unauthorised user attempts to open the module, the screen never
  appears and the user is returned to the previous menu without an error
  message.

**Business Rules Covered:** BR-001 (access check required), BR-020 (session
working files)

#### User Interface

No screen is presented during the access check. The entry screen title is
'Teacher Leave Application By Day' (DDS record format: SCRN0).

---

## Epic 2: Entry and Validation

---

### US-002 | Enter the Teacher, Leave Type and Leave Period

**As a** school administrator,
**I want to** enter (or search) the teacher, the day-based leave type and the
leave start/until dates on one screen,
**so that** I can request day-based leave for a teacher in a single step.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a teacher number that exists, the screen shows the teacher's
  name (assembled from the teacher master).
- Given I choose a leave type that exists, is active, and is measured in days,
  the screen shows the leave description beside the type.
- Given I enter a leave start date and an until date, the screen calculates and
  shows the total number of calendar days applied.
- Given I press Enter, the system runs the full validation chain on every
  refresh and shows the first failing rule in red.

**Business Rules Covered:** BR-002 (day-based types only), BR-003 (type must be
entered/exist/active), BR-004 (teacher must exist and be active), BR-005
(dates complete and valid)

#### User Interface

**Screen:** Teacher Leave Application By Day (SCRN0). Teacher# entry field
(turquoise, editable); Leave Type entry field; Leave Start From and Until date
fields; "No. Days Applied:" shown as calculated output.

---

### US-003 | Use the Search Aids for Teacher, Leave Type, Entitlement and Leave History

**As a** school administrator,
**I want** search shortcuts for the leave type, the teacher, the teacher's
leave entitlement, and the teacher's leave history,
**so that** I can fill the screen accurately without typing codes from memory.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02, the common leave type search opens (option '88');
  selecting a type fills the Leave Type and its description.
- Given I press Cmd03, the common teacher search opens; selecting a teacher
  fills the Teacher Number and shows the name.
- Given I press Cmd04, the teacher entitlement search (STC770) opens; when a
  record is found it pre-fills BOTH the teacher number and the leave type.
- Given I press Cmd05, the teacher leave enquiry (STC730) opens for the current
  user and teacher so I can review leave history before applying.
- Given I cancel any search, the screen re-displays unchanged.

**Business Rules Covered:** BR-018 (search aids pre-fill the entry)

#### User Interface

Cmd 01=Return, Cmd 02=Srch Leave Type, Cmd 03=Srch Teacher#, Cmd 04=Srch
Teacher Entitlement, Cmd 05=Srch Teacher Leave Enquiry, Cmd 07=Accept
(footer lines of SCRN0).

---

### US-004 | Be Told Immediately When the Entry Breaks a Leave Rule

**As a** school administrator,
**I want** every entry rule to be checked on each screen refresh with a clear
message,
**so that** I know exactly what to fix before accepting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria (the full validation chain, in order)

- Leave type blank -> "Leave type must be entered."
- Leave type not in the leave type master, or not active -> "Leave type is not
  valid."
- Leave type not measured in days -> "Leave type must be by DAY."
- Teacher number blank -> "Teacher# cannot be BLANK."
- Teacher not in the teacher master -> "Teacher Record not exist, please
  check."
- Teacher quit date on or before today (and non-zero) -> "Teacher is no longer
  ACTIVE."
- Start date blank -> "Start date must not be BLANK."
- Start/end date not a valid calendar date -> the date validity utility's own
  message.
- End date blank -> "End date must not be BLANK."
- Start date after end date -> "Leave Start Date must be <= End Date."
- End date later than the latest allowed date (today + the system option
  "DayForward") -> "Latest until date must be <= dd/mm/yy." with the computed
  latest date shown.
- No HR-approved monthly leave record for teacher + type (STCMLH) -> "Leave
  type for this teacher does not exist."
- No active approved monthly period covering the leave -> "Start/End Date not
  in leave Entitlement valid period."
- No entitlement record (STCETL) whose period covers the leave -> "Start/End
  Date not in leave Entitlement valid period."
- Available balance (balance + adjustment - pending) is zero or less ->
  "Teacher has no more BALANCE leave to apply."
- An existing non-voided application overlaps the requested period -> "Leave
  Application record EXISTS, please check."
- Number of days applied exceeds the available balance -> "Total no. of days
  apply > leave balance."

**Business Rules Covered:** BR-002 to BR-010

#### User Interface

Error line on SCRN0 row 20 (red). The highlighted field points at the offending
input (teacher number, leave type, start date, or end date).

---

## Epic 3: Impact Review and Acceptance

---

### US-005 | See the Class Days Affected Before Accepting

**As a** school administrator,
**I want** the system to show me exactly which class days the leave will
release,
**so that** I can verify the leave period is right and that no class day is
wrongly included or excluded.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given my entry passes all validations and I press Cmd07, the system builds a
  calendar of the leave period (from the school calendar) and lists every day
  that falls on one of the teacher's scheduled teaching days for that day of
  the week.
- Classes whose end date is before the leave starts, or whose start date is
  after the leave ends, are not listed.
- Days with no enrolled students in the class are excluded from the list.
- Public/school holiday days are included only when both pay flags are 'Y', or
  when the leave type is 'LA' (LOA/Annual leave); otherwise they are excluded.
- Each listed row shows: school, class number, course, class start/end dates,
  weekday, class start/end time, student count, leave (affected) date, and the
  teacher-deduct / reliever-pay flags.
- The header repeats the teacher, leave type, leave period and number of days
  applied.

**Business Rules Covered:** BR-012 (class schedule drives the list), BR-013
(holiday rules), BR-014 (pay flags), BR-015 (no students = exclude)

#### User Interface

**Screen:** "List Of Classes for Teacher On Leave" (SCRN1 control + SCRN2
subfile, 12 rows per page, scrollable). Footer hints: 'L' - Class Detail,
'S' - Class Students, Cmd 07 = Accept All Records.

---

### US-006 | Inspect a Selected Class Before Deciding

**As a** school administrator,
**I want** to mark a listed class row and open the class detail or the class
student list,
**so that** I can check what the leave releases before I accept.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row 'L', the class detail program (SGM601) opens for that
  class; when it closes, the mark is cleared and the list is re-displayed.
- Given I mark a row 'S', the class student listing (SST605) opens for that
  class; when it closes, the mark is cleared.
- Given I mark a row with any other character, the mark is simply cleared (an
  older behaviour that rejected the mark with an error was removed in the
  07098 amendment).
- Given no rows are listed (subfile empty), Cmd07 does not accept; the screen
  re-displays.

**Business Rules Covered:** BR-019 (row inspection)

#### User Interface

Selection column on the subfile (check box, SCRN2 row field SEL).

---

### US-007 | Accept the Application and Have the Records Written

**As a** school administrator,
**I want** to accept the listed application in one command and have the
application, the class-day detail records and the entitlement update written,
**so that** the leave takes effect immediately without a second approval
screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 on the class listing, the system allocates the next
  application number (last number + 1; on a write conflict it retries), and
  writes the leave application header with: teacher, leave type, unit of
  measure from the entitlement record, start/end dates, days applied, status
  'A' (approved), and the creation date/time/user stamps. The approval and
  cancellation stamp fields are zero-filled for the later approval/cancellation
  process.
- One detail record is written per affected class day (application number +
  sequence, teacher, class, course, branch, lesson date, weekday, class
  start/end times, computed class hours (end minus start in decimal hours),
  student count, the deduct and relief-pay flags, and the lesson count for the
  course -- default 4 or the course attribute record's count).
- A detail day whose flags are both "no deduction and no relief pay" is
  written with status 'P' (no update required); all others are written with
  status 'A'.
- The entitlement record used for the check is updated: used-up increases by
  the days applied, balance decreases by the same amount, and the
  last-updated date/time/user stamps are set.
- The deduction-transaction creation that used to run here is commented out;
  deduction handling now happens elsewhere (Unable to determine from source
  code).

**Business Rules Covered:** BR-011 (application written as approved), BR-016
(detail per class day), BR-017 (entitlement update)

#### User Interface

Cmd 07 = Accept All Records (green, highlighted) on the class listing footer.

---

### US-008 | Apply Another Leave Immediately After Acceptance

**As a** school administrator,
**I want** the program to reset for a fresh application after a successful
accept,
**so that** I can enter the next teacher's leave without leaving the module.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given the acceptance completes (application, details, entitlement update),
  all working fields are reset (teacher, type, dates, day count, application
  record buffer) and the entry screen is re-displayed.
- Given I press Cmd01 (Return) on the entry screen, the controller removes the
  session working-file members, releases the file overrides, and ends the
  module.

**Business Rules Covered:** BR-021 (re-initialise after acceptance), BR-020
(session files cleaned on return)

#### User Interface

Cmd 01=Return ends the module; the working files are cleaned up at that point
(and on any exit from the RPG program back to the controller).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Application is written already "approved" | STC772 writes the application with status 'A' directly; there is no in-module approval step. Any downstream approval/cancellation workflow lives in modules whose source is not staged (Unable to determine from source code). | US-007 |
| Deduction transaction creation removed | The subroutine that created deduction transactions (STCREX) and looked up tuition fees (GETFEE) is fully commented out (code tags 04107 / 23104). Whether deduction is now performed by another module is Unable to determine from source code. | US-007 |
| STC841 and SST605 not staged | The leave type search and the class student listing are external programs whose internal behaviour cannot be documented from source; only their call interfaces are known. | US-003, US-006 |
| STC770 / STC730 treated as interfaces | The entitlement search and leave enquiry were staged in sibling module folders and are documented here only as call interfaces. | US-003 |
| Leave type pay flags no longer used | Since the 02120 amendment, when no per-day override exists BOTH pay flags default to 'Y' regardless of the leave type master's own flags. The 'LA' type is the documented holiday-inclusive exception. | US-005 |
| Entitlement pending interplay | Acceptance updates used-up/balance directly; the pending (STEPST) field is only read. Its maintenance by the hourly/no-pay flows is not visible from this module's source. | US-007 |
| ERR message 14 text quirk | The "Latest until date" message's fixed text is no longer copied into the message buffer after the 04086 amendment; only the date slots are filled. The displayed message may therefore lack its fixed prefix. | US-004 |
| Working file definitions not staged | WRKTML/WRKREG (and logicals WRKTMLL1/WRKREGL1/WRKREGL5) have no staged definitions; field usage above is from program code only. | US-001 |

---

## Considerations for Modernisation

1. **Source the missing stage programs** (STC841, SST605, and the
   approval/cancellation modules) before any re-implementation.
2. **Split the 1,487-line program** into validation, impact-calculation, and
   persistence services (or a modern ILE program with no GOTO dispatch).
3. **Set-based impact calculation:** the day-by-day holiday/flag/enrolment
   loop (calendar x schedule x holiday x enrolment) would translate to a set-
   based SQL query.
4. **Replace member-based working files** (MBRGET/ADDMBR/OVRDBF/ZAPMBR) with
   temporary tables.
5. **Use a database sequence** for application-number allocation instead of
   SETGT *HIVAL + READP + RETRY.
6. **Restore explicit pay-flag semantics:** the default-'Y' behaviour hides the
   leave type master's flags; a data-driven approach would make the holiday and
   pay rules visible per type.
7. **Fix the ERR,14 message buffer quirk** noted above.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC772_Teacher_Leave_Application_Day\ (STC772CL.CLP, STC772.RPG, STC772FM.DSPF)*
