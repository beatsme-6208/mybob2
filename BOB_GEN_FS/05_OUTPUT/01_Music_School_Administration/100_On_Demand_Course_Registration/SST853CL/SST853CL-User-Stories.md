# On Demand Course Registration
## User Stories

**Module:** On Demand Course Registration
**Primary Program:** SST853CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Authenticated staff member who registers students for On Demand courses |
| Student | The person being registered for the course |

---

## User Stories

### US-001: Register a Student for an On Demand Course

**As a** School User,
**I want to** register a student for an On Demand (private) course,
**So that** the student has a confirmed class booking and invoice.

**Acceptance Criteria:**
- AC-001-1: System authenticates user via SGM580 (SCH, min level 1).
- AC-001-2: User enters school number, course unit short name, student number, validity date, and card print flag.
- AC-001-3: System validates all fields (school authority, course type 'D', fee exists, student active, not locked).
- AC-001-4: On confirmation, system creates a class master record (SGMCLM status 'W'), writes work file (WRKSST), creates student lock, creates invoice via SPM037CL, and updates SGMCLM status to 'A'.
- AC-001-5: Background job SEN501JQ is submitted to process the enrolment.

---

### US-002: Search and Select School, Course Unit, and Student

**As a** School User,
**I want to** use search functions to find the correct school, course unit, and student,
**So that** I do not have to remember all codes.

**Acceptance Criteria:**
- AC-002-1: Cmd02 opens school search (SGM526).
- AC-002-2: Cmd03 opens course unit search (SGM662).
- AC-002-3: Cmd04 opens member/student search (ECM611); if new student, calls SST500 to create.
- AC-002-4: Student name and course description are populated after selection.

---

### US-003: Print Registration Card and Confirmation Slip

**As a** School User,
**I want to** print a registration card and confirmation slip after each registration,
**So that** the student has proof of registration.

**Acceptance Criteria:**
- AC-003-1: If card flag = 'Y', system calls SST739CL to print the registration card.
- AC-003-2: System always calls SPM050CL to print the registration confirmation slip.
- AC-003-3: After printing, the system loops back for the next registration.

---

### US-004: Handle Multiple Registrations in One Session

**As a** School User,
**I want to** register multiple students in a single session,
**So that** I do not need to restart the program for each registration.

**Acceptance Criteria:**
- AC-004-1: After completing one registration (and printing slip), the system returns to the registration screen automatically.
- AC-004-2: Pressing KA (Cmd01/F3) exits the session; the work file is cleaned up (ZAPMBR).

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
