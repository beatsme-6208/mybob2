# New Student Referral Enquiry
## User Stories

**Module:** New Student Referral Enquiry
**Primary Program:** SST516CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Authenticated staff member with minimum level 1 access |
| Calling Program | Any program that invokes SST516CL to look up a referral |

---

## User Stories

### US-001: Authenticate and Search Referral Records

**As a** School User,
**I want to** log in and search for new student referral records,
**So that** I can locate the referral associated with a student.

**Acceptance Criteria:**
- AC-001-1: System authenticates via SGM580 with group SCH and minimum level 1.
- AC-001-2: If authentication fails, the session terminates.
- AC-001-3: The referral enquiry screen is displayed with a search field.
- AC-001-4: Matching referrals are loaded from SSTRFR and displayed in a subfile of 14 rows.

---

### US-002: Select Referral Record and Return Key Values

**As a** School User,
**I want to** select a referral record from the list,
**So that** the student number, class number, and start date are returned to the calling process.

**Acceptance Criteria:**
- AC-002-1: User enters X next to a subfile row to select.
- AC-002-2: System moves the referral number into the output parameter and sets command key KG.
- AC-002-3: Student number, class number, and start date (STD#, CLS#, SDATE) are returned to the caller.
- AC-002-4: Pressing KA (Cmd01/F3) exits without returning any value.

---

### US-003: Navigate Results

**As a** School User,
**I want to** page through referral results,
**So that** I can find the correct referral across multiple pages.

**Acceptance Criteria:**
- AC-003-1: User can roll forward and backward through the subfile.
- AC-003-2: No data modifications are permitted at any point (read-only enquiry).

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
