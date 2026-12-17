# Student Leave Application Entry
## User Stories

**Module:** Student Leave Application Entry
**Primary Program:** SST205
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Staff member who submits medical leave applications on behalf of students |
| System | Validates dates, enrollment, and duplicate applications |

---

## User Stories

### US-001: Enter a Student Medical Leave Application

**As a** School User,
**I want to** enter a student medical leave application for a specific class,
**So that** the student's leave is officially recorded for relief payment processing.

**Acceptance Criteria:**
- AC-001-1: User enters a valid student number and leave date.
- AC-001-2: System validates the leave date is in DDMMYYYY format, within valid year range, and not greater than system date.
- AC-001-3: System confirms the student is enrolled in an active class on the leave date.
- AC-001-4: System checks that the leave date matches a lesson day for the class.
- AC-001-5: System creates a new leave application record with status 'W' (Waiting).

---

### US-002: Search for a Student

**As a** School User,
**I want to** search for a student by name or number,
**So that** I can correctly identify the student before entering a leave application.

**Acceptance Criteria:**
- AC-002-1: Pressing Cmd02 (F4) calls the student search popup (SST501).
- AC-002-2: If a student is found and selected, the student number and name are populated on screen.

---

### US-003: Select the Class for the Leave Application

**As a** School User,
**I want to** see the student's active classes in a subfile and select the relevant class,
**So that** the leave application is linked to the correct class and teacher.

**Acceptance Criteria:**
- AC-003-1: After valid student number and leave date, system displays active class enrollments in a subfile.
- AC-003-2: User can enter 'L' to view class details (calls SGM601) or 'X' to select a class.
- AC-003-3: System checks that no existing non-voided leave record already exists for the same student, class, and date.
- AC-003-4: On confirmation, leave application is written with status 'W'.

---

### US-004: Back-Date Limit Enforcement

**As a** School User,
**I want to** be prevented from entering leave applications that are too far in the past,
**So that** only recent and valid leave applications are accepted.

**Acceptance Criteria:**
- AC-004-1: System reads the back-date limit (number of days) from OPTIONS (key 8318).
- AC-004-2: If the leave date falls outside the allowable back-date window and a duplicate exists, error is raised.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
