# Waiting List Maintenance
## User Stories

**Module:** Waiting List Maintenance
**Primary Program:** SST989
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views, adds, and modifies waiting list entries for students |

---

## User Stories

### US-001: View Waiting List Entries for a School and Course
**As a** School Administrator, **I want to** view all waiting list entries for a selected school and course, **so that** I can see who is waiting for enrolment.
- AC: On program start, the user's default school is loaded from the user profile.
- AC: The subfile displays waiting list entries sorted by school number.
- AC: Each row shows school, course code, applicant name, date of birth (formatted DDMMYYYY), student number, contact name, handphone, email, trial lesson flag, class number, remarks, and remove date.
- AC: Entries where remove date is before the specified filter date are excluded.

### US-002: Add a New Waiting List Entry
**As a** School Administrator, **I want to** add a new waiting list entry for a prospective student, **so that** the student is recorded as waiting for enrolment in a specific course.
- AC: Cmd 09 opens the add/modify screen (SCRN5) with the current school pre-filled.
- AC: At least one name field (first, last, or other) must be provided.
- AC: Contact name and handphone are mandatory.
- AC: Student number, DOB, email, trial lesson flag, class number, preferred schedule (up to 5 slots), remarks, and remove date are optional but validated when entered.
- AC: On successful save, a new record is written to SSTWLS with created-by audit fields (date, time, user) set to the current system values.
- AC: The subfile reloads after adding.

### US-003: Modify an Existing Waiting List Entry
**As a** School Administrator, **I want to** modify an existing waiting list entry, **so that** I can update contact details, schedule preferences, or remove date.
- AC: Entering 'X' beside a subfile row opens SCRN5 with the existing entry's data pre-filled.
- AC: All validation rules apply as for adding.
- AC: On save, the updated-by audit fields (date, time, user) are refreshed; the created-by fields are unchanged.
- AC: The subfile reloads after modifying.

### US-004: View Detail of a Waiting List Entry
**As a** School Administrator, **I want to** view the full detail of a waiting list entry, **so that** I can review all stored information without editing.
- AC: When a row is selected in modify mode and not flagged for add or modify, SCRN4 (detail view) is displayed.
- AC: Cmd 01 returns to the main subfile screen.

### US-005: Search for a School (Cmd 02)
**As a** School Administrator, **I want to** search for and select a school, **so that** I can view waiting list entries for a school other than my default.
- AC: Cmd 02 calls SGM526 school search popup.
- AC: The selected school number is validated against TBLSTR.
- AC: User authority for the selected school is checked via SGM527.
- AC: The subfile reloads filtered to the selected school.

### US-006: Search for a Course Code (Cmd 03)
**As a** School Administrator, **I want to** search for and select a course code, **so that** I can filter the waiting list to a specific course.
- AC: Cmd 03 calls SGM507 course code search popup.
- AC: The selected course short name is validated against SGMCCTL1.
- AC: The subfile reloads filtered to the selected course.

### US-007: Filter by Preferred Schedule
**As a** School Administrator, **I want to** filter waiting list entries by preferred schedule (month, day, time, AM/PM), **so that** I can find applicants who prefer a specific schedule slot.
- AC: Schedule filter fields on the main screen accept combinations of month (YYYYMM), day (1-7), time (HHMM), and AM/PM.
- AC: The CHKCON subroutine matches entries where any of their 5 schedule preference slots satisfies the entered filter.
- AC: Entries not matching the filter are skipped when loading the subfile.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
