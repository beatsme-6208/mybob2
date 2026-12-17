# Class Enquiry By End Month
## User Stories

**Module:** Class Enquiry By End Month
**Primary Program:** SGM688CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Authenticated staff member with minimum level 1 access |
| System Administrator | Configures school codes and class data |

---

## User Stories

### US-001: Access Class Enquiry By End Month

**As a** School User,
**I want to** access the Class Enquiry By End Month screen,
**So that** I can review which classes are ending within a selected month range.

**Acceptance Criteria:**
- AC-001-1: System authenticates user via SGM580 with group SCH and minimum level 1.
- AC-001-2: If authentication fails, system terminates the session and returns to menu.
- AC-001-3: If authentication succeeds, the class end month enquiry screen is displayed.
- AC-001-4: User's school number (INNBR) and store number (STRNUM) are passed into the enquiry screen.

---

### US-002: Filter Classes by School and End Month Range

**As a** School User,
**I want to** filter the class list by school and end month range,
**So that** I can see all active classes ending in a specific period.

**Acceptance Criteria:**
- AC-002-1: System loads class records from the class master index keyed by end month (SGMCLSL3).
- AC-002-2: User can specify school and end month criteria to narrow results.
- AC-002-3: Matching class records are displayed in a subfile with class number, teacher, course, and end date details.
- AC-002-4: Store name is resolved from the Store Reference table for display.

---

### US-003: Navigate and Exit Enquiry

**As a** School User,
**I want to** page through the class list and exit when done,
**So that** I can review multiple records without losing my place.

**Acceptance Criteria:**
- AC-003-1: User can page forward and backward through the subfile.
- AC-003-2: Pressing Cmd01 (Exit / F3) returns the user to the calling menu.
- AC-003-3: No data modifications are permitted at any point (read-only enquiry).

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
