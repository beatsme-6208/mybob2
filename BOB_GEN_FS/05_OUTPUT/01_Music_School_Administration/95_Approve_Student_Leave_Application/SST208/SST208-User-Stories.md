# Approve Student Leave Application
## User Stories

**Module:** Approve Student Leave Application
**Primary Program:** SST208
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Authorised staff member who approves student medical leave applications |

---

## User Stories

### US-001: Approve Waiting Leave Applications

**As a** School User,
**I want to** view leave applications with status 'Waiting' and approve valid ones,
**So that** approved leave records proceed to the relief update stage.

**Acceptance Criteria:**
- AC-001-1: System displays leave records with status 'W' for the selected school and date range.
- AC-001-2: User can enter 'A' to approve a record (calls SST209).
- AC-001-3: After approval, the subfile refreshes; approved records no longer appear.

---

### US-002: Review Leave Detail Before Approving

**As a** School User,
**I want to** view the full detail of a leave record before approving it,
**So that** I can confirm the information is correct.

**Acceptance Criteria:**
- AC-002-1: User can enter 'I' to view full leave detail (calls SST207).
- AC-002-2: Enquiry view does not modify any data.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
