# Void Student Leave Application
## User Stories

**Module:** Void Student Leave Application
**Primary Program:** SST210
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Authorised staff member who can void waiting leave applications |

---

## User Stories

### US-001: View and Void Waiting Leave Applications

**As a** School User,
**I want to** view leave applications with status 'Waiting' and void incorrect ones,
**So that** erroneous leave applications are removed from the approval queue.

**Acceptance Criteria:**
- AC-001-1: System shows leave applications with status 'W' (Waiting) for the selected school and date range.
- AC-001-2: User can enter 'I' to view the full detail of a leave record (SST207).
- AC-001-3: User can enter 'V' to void a selected leave record (SST211).
- AC-001-4: After voiding, the subfile refreshes to reflect the updated status.

---

### US-002: Filter Leave Applications

**As a** School User,
**I want to** filter leave applications by date range, leave type, and day,
**So that** I can quickly locate the specific record to void.

**Acceptance Criteria:**
- AC-002-1: Filter accepts school number, date range, leave type (default MC), and optional day code.
- AC-002-2: Dates must be in DDMMYYYY format; Date To must be >= Date From.
- AC-002-3: Day code validated against SZDAYC table if entered.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
