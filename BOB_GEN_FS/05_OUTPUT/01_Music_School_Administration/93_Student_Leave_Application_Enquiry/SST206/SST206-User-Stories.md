# Student Leave Application Enquiry
## User Stories

**Module:** Student Leave Application Enquiry
**Primary Program:** SST206
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Staff member who needs to view student leave applications |
| School Head | May use this to review leave history before approving |

---

## User Stories

### US-001: View Student Leave Applications by Date Range

**As a** School User,
**I want to** view student leave applications for my school within a date range,
**So that** I can see all leave records submitted for the period.

**Acceptance Criteria:**
- AC-001-1: System resolves user school from MENUPRF and SCHUALL1.
- AC-001-2: Default date range is current month start to today.
- AC-001-3: Leave records from SSTLVDL1 are displayed in a subfile filtered by school and date range.
- AC-001-4: No data modifications are permitted.

---

### US-002: Filter by Leave Type and Day Code

**As a** School User,
**I want to** filter the leave list by leave type and day of the week,
**So that** I can narrow down to specific types of leave or lesson days.

**Acceptance Criteria:**
- AC-002-1: Leave type filter defaults to 'MC' and can be changed.
- AC-002-2: Day code filter is optional; if entered, validated against SZDAYC table.
- AC-002-3: Results update when filter criteria change.

---

### US-003: Change School Selection

**As a** School User,
**I want to** select a different school to view its leave records,
**So that** I can review leave applications across schools (if authorised).

**Acceptance Criteria:**
- AC-003-1: Cmd02 opens school search (SGM526).
- AC-003-2: SGM527 verifies the user has authority for the selected school.
- AC-003-3: School 150 (EDU head office) shows an all-schools label.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
