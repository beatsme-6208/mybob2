# Enrolment By Course Unit Book
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document lists the user stories for the **Enrolment By Course Unit Book**
module (S540). The module is a multi-select selection screen (SST720) that fills
per-run work files and submits a batch job (SST721JQ) which builds a
per-book-month enrolment detail (SST721) and prints the reports (SST722,
SFC767). The full business rules are in `SST720-Business-Rules-Wiki.md`; the
complete functional design is in `SST720-Complete-Functional-Specification.md`.

## Metadata

| Item | Value |
|---|---|
| Module | S540 -- Enrolment By Course Unit Book |
| Primary Program | SST720 (selection screen RPG) |
| Controller | SST720CL (menu entry CLP) |
| Batch Job | SST721JQ (CL) calling SST721 (RPG), SFC767 (not staged), SST722 (not staged) |
| Menu | Enrolment By Course Unit Book (S540) |
| Access Level | None in source -- no SGM580/GETUSR call in the staged entry path; access enforced by the calling menu and IBM i object authority; school-level data restriction by the running user's SGM527 school authorisation |
| Source Files | SST720CL.CLP, SST720.RPG, SST720FM.DSPF, SST721JQ.CLP, SST721.RPG (staged folder 01_SOURCE_FILE\SST720_Enrolment_By_Course_Unit_Book) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Run the Report | US-001, US-002, US-003 |
| Epic 2: Select the Scope | US-004, US-005 |
| Epic 3: Read the Report | US-006 |

## How to Access This Module

From the menu: select **Enrolment By Course Unit Book** (S540). The menu runs
SST720CL, which creates the per-run work files and displays the selection screen
"Enrolment By Course Unit Books". Enter the report month and (optionally) a
school, a course and a run date/time, or use Cmd 02 / Cmd 04 to multi-select
schools and courses, then press Cmd 07 (Accept Selections). The report runs as a
batch job; a job-status message is shown. No program-level user authority check
exists in the staged entry path; an entered school must pass the user's
school-authority check.

## Epic 1: Run the Report

### US-001 | Run the enrolment by course unit book report for the current month

As a **school administration user**, I want to **accept the defaulted selection
screen (current month, all schools, all courses, immediate run)** so that **I
can get this month's per-book-month enrolment detail for my authorised schools
printed without entering anything**.

Acceptance Criteria:
- The screen shows the title "Enrolment By Course Unit Books" with the system
  name and date in the header.
- The Report Month field defaults to the current system month; School and
  Course Code default to blank (labelled "(Blank = all)" / "(Blank = all
  authorised schools)"); Run at Date and Run at Time default to blank.
- Pressing Cmd 07 with the defaults fills the work files (all authorised
  schools plus licensee stores; all courses) and submits the batch job
  immediately (no schedule) to the job queue assigned to the menu option, and
  a job-status message is displayed.
- On Cmd 01 (Return) nothing is submitted and the per-run work file members
  are removed.

### US-002 | Choose a specific report month

As a **school administration user**, I want to **enter a different report month
(YYYYMM)** so that **I can report on a specific month**.

Acceptance Criteria:
- A blank month is rejected with "Report month must not be blank !".
- An impossible month (e.g. month 13) is rejected with "Report month must be in
  YYYYMM format." or the year-range message.
- Unlike the S538/S539 screens, a month after the current month is NOT
  rejected by this screen.
- A valid month is accepted and the detail is built for that month's window.

### US-003 | Schedule the report for a later date and time

As a **school administration user**, I want to **enter a Run at Date and Run at
Time** so that **the report prints at a planned time instead of immediately**.

Acceptance Criteria:
- With both fields blank the job runs immediately.
- A date without a time is rejected with "Run at Time can only be 0 if the Run
  at Date is blank." (and a time without a date with "Invalid Run at Date
  entered.").
- An invalid calendar date, a date before today, a time outside 00:00:00-
  23:59:59, or a past time on today's date is rejected with the corresponding
  message (03/04/06).
- A valid future date/time submits the job to the job queue with the schedule
  date/time attached.

## Epic 2: Select the Scope

### US-004 | Select one school and one course

As a **school administration user**, I want to **enter a single school number
and a single course code** so that **the report covers only that school and
course**.

Acceptance Criteria:
- A school number not in the school table is rejected with "School selected
  does not exist.".
- A school the user is not authorised for is rejected with "You are not
  authorised to access this school." and must be re-entered.
- A course code not in the course control table is rejected with "Course code
  selected does not exist.".
- A valid school shows its name on the screen; a valid course shows its
  description.
- The detail covers only the entered school (plus the licensee stores, which
  are always appended in single-entry mode) and the entered course.

### US-005 | Multi-select schools and courses

As a **school administration user**, I want to **use Cmd 02 (Multi School) and
Cmd 04 (Multi Course Code) to select several schools and courses from sub-
screens** so that **the report covers exactly the stores and courses I choose**.

Acceptance Criteria:
- Cmd 02 opens the store multi-select sub-screen (SFC766; the earlier sub-
  screen SST632 is retired); when stores are selected the school field is
  blanked, write-protected and labelled "Multi-selected", and the selected
  stores are written to the store work file by the sub-screen.
- Cmd 04 opens the course multi-select sub-screen (SST640) the same way for the
  course field.
- While write-protected, the entered-school/entered-course validation and the
  single-entry work file fill are skipped for that field.
- Selecting nothing in a sub-screen reverts the field to the blank/all labels.

## Epic 3: Read the Report

### US-006 | Receive the per-book-month enrolment detail for the selection

As a **course planner or sales/admin manager**, I want the **batch job to
produce, for every selected store and course, one detail row per book month
that covers the report month (with book code, student, class, unit, base and
teacher count), and to print the 180-column reports** so that **I can see which
students are in which book period of which course unit in the month**.

Acceptance Criteria:
- Only classes with at least one student active in the report window (start on
  or before the window end, and end after day 15 of the month or no end date)
  produce rows.
- Course units whose course base is missing, whose unit record is missing, or
  whose unit print flag is not 'Y' produce no rows.
- Each row carries the book code of the covering book period, the student start
  and end dates, the class teacher count (assignments overlapping the window),
  and the store/base/unit/class identification.
- The two reports are 180 columns wide with unlimited pages; the per-run work
  file members are removed when the job finishes.
- Note: the report programs and PRTF definitions (SST722, SFC767, SST722RP/R2)
  are not staged, so the printed layouts are "Unable to determine from source
  code."

## Known Gaps and Business Risks

- No program-level authority check exists in the staged entry path; menu and
  object authority gate the entry, while the SGM527 school check gates the
  entered school and the all-schools work file walk.
- The report programs (SST722, SFC767) and PRTF definitions (SST722RP/R2) are
  not staged; only the detail work file layout (WRKDBT) is provable.
- The licensee store file (SFCSTR) and the multi-school sub-screen (SFC766)
  are not staged; their behaviour is known from the call sites only.
- The report window uses fixed numeric day offsets (+0/+14/+27/+30 from day 01)
  rather than calendar month ends.
- The detail work file (WRKDBT) is shared with the debtor module and some of
  its fields are repurposed (e.g. class number in the item amount field).

## Considerations for Modernisation

- A parameterised report request (month + store list + course list + user) sent
  to one batch service would replace the screen/controller/work-member
  ceremony (MBRGET/ADDMBR/OVRDBF/ZAPMBR).
- The multi-select sub-screens would become multi-select fields on one form.
- School authorisation could be pre-fetched per user per run instead of
  per-school utility calls.
- The detail build (store x course x unit x class x student x book month) is a
  natural candidate for a single SQL query against properly named tables.
