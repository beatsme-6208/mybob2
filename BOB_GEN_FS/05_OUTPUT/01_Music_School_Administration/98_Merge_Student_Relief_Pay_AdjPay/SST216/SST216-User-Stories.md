# Merge Student Relief Pay To AdjPay
## User Stories

**Module:** Merge Student Relief Pay To AdjPay
**Primary Program:** SST216
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School User | Initiates the merge of authorised leave relief records into payroll adjustment |
| Payroll Administrator | Receives the populated adjustment batch for further processing |

---

## User Stories

### US-001: Merge Authorised Relief Records into Payroll Batch

**As a** School User,
**I want to** merge school-head-authorised leave relief records into an adjustment payroll batch,
**So that** teachers who provided relief can be paid through the payroll system.

**Acceptance Criteria:**
- AC-001-1: System identifies the current payroll processing month from SGMTRD.
- AC-001-2: User selects or creates an adjustment payroll batch of type '6' (Student Leave Relief).
- AC-001-3: Batch is validated (must exist, status 'N', correct month, type '6').
- AC-001-4: SST217 is called to merge all 'S' (SH Authorised) leave records for the school into the batch.

---

### US-002: Create a New Adjustment Payroll Batch

**As a** School User,
**I want to** create a new adjustment payroll batch if none exists,
**So that** I have a batch to merge the relief records into.

**Acceptance Criteria:**
- AC-002-1: Cmd09 calls STC543 to create a new type '6' adjustment batch.
- AC-002-2: If STC543 completes successfully (CMDKEY='KG'), the new batch number is captured.
- AC-002-3: If STC543 is cancelled, error 13 is shown.

---

### US-003: Search for an Existing Payroll Batch

**As a** School User,
**I want to** search for an existing eligible payroll batch,
**So that** I can merge leave records into a previously created batch.

**Acceptance Criteria:**
- AC-003-1: Cmd03 calls STC544 to search for existing batches.
- AC-003-2: If a batch is returned, it is set as the target batch.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
