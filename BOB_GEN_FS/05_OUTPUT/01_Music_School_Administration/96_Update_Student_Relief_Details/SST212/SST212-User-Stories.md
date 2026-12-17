# Update Student Relief Details
## User Stories

**Module:** Update Student Relief Details
**Primary Program:** SST212
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Authorised staff member who enters relief teacher and payment details |

---

## User Stories

### US-001: Update Relief Details on Approved Leave Applications

**As a** School User,
**I want to** update relief teacher and payment details on approved leave records,
**So that** the leave record contains complete information for payroll processing.

**Acceptance Criteria:**
- AC-001-1: System displays leave records with status 'A' or 'U' for the selected school and date range.
- AC-001-2: User can enter 'U' to update relief details on a record (calls SST213).
- AC-001-3: After update, the subfile refreshes.

---

### US-002: Review Leave Record Before Updating

**As a** School User,
**I want to** view the full detail of a leave record before updating it,
**So that** I can confirm the approval details before entering relief information.

**Acceptance Criteria:**
- AC-002-1: User can enter 'I' to view full leave detail (calls SST207).
- AC-002-2: Enquiry view does not modify any data.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
