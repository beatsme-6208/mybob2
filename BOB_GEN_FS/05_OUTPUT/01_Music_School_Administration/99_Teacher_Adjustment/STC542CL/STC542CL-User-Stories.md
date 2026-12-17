# Teacher Adjustment
## User Stories

**Module:** Teacher Adjustment
**Primary Program:** STC542CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Staff member who creates and manages adjustment batches |
| Supervisor | Approves adjustment batches (SCHPAL supervisor level) |

---

## User Stories

### US-001: Search for an Existing Adjustment Batch

**As a** School User,
**I want to** search for an existing teacher adjustment batch,
**So that** I can review or continue working on a batch.

**Acceptance Criteria:**
- AC-001-1: Cmd03 calls STC544 to search for existing batches by school and month.
- AC-001-2: If a batch is returned, it is loaded and displayed on screen 2.
- AC-001-3: Batch header details (type, status, month, amounts) are displayed.

---

### US-002: Create a New Adjustment Batch

**As a** School User,
**I want to** create a new teacher adjustment batch,
**So that** I can record pay adjustments for the current payroll period.

**Acceptance Criteria:**
- AC-002-1: Cmd09 calls STC543 with ADJUST='2' (Adjustment type).
- AC-002-2: If STC543 completes (CMDKEY='KG'), the new batch number is captured and displayed.
- AC-002-3: If cancelled, return to screen 1.

---

### US-003: Amend an Existing Adjustment Batch

**As a** School User,
**I want to** amend the details of an adjustment batch,
**So that** I can add or modify pay adjustment entries before approval.

**Acceptance Criteria:**
- AC-003-1: Cmd02 calls STC545 (or STC861 for EDU school 150) in amend mode.
- AC-003-2: Amendment is only permitted for type '2' (Adjustment) batches in the current payroll month.
- AC-003-3: Types 1, 3, 4, 5, 6, 7 are read-only (error 13 if amendment attempted).

---

### US-004: Approve an Adjustment Batch

**As a** Supervisor,
**I want to** approve a teacher adjustment batch,
**So that** the batch proceeds to payroll processing.

**Acceptance Criteria:**
- AC-004-1: Approval is only available if the user's access level meets the supervisor level in SCHPAL.
- AC-004-2: Batch must be in current payroll month (error 12 for past months; error 15 for past approval period).
- AC-004-3: Batch status changes from 'N' (New) to approved status after approval.

---

### US-005: Print Adjustment Batch Listing

**As a** School User,
**I want to** print the adjustment batch listing,
**So that** I have a paper record of the adjustment entries.

**Acceptance Criteria:**
- AC-005-1: Cmd05 (Ke) calls STC546CL to print the batch listing.
- AC-005-2: Cmd04 (Kd) calls STC739 to view/print batch detail.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
