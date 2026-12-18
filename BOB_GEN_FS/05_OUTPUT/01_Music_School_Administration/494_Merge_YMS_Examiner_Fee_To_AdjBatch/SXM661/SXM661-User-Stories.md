# Merge YMS Examiner Fee To AdjBatch
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Merge YMS Examiner Fee To AdjBatch** module (S494), written in plain business language for school administration, education department, and finance/payroll stakeholders. Each story's acceptance criteria are traceable to the staged source of SXM661 / SXM661CL.

---

## Metadata

| Item | Value |
|---|---|
| Module | S494 -- Merge YMS Examiner Fee To AdjBatch |
| Primary Program | SXM661 |
| Controller | SXM661CL (CLP) |
| Menu | YMS Examination menu -- "Merge YMS Examiner Fee Pay To Adjustment" |
| Access Level | School user authority check (SGM580) + per-school authority (SGM527) |
| Source Files | SXM661.RPG, SXM661CL.CLP, SXM661FM.DSPF (staged folder SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Prepare the merge | US-001, US-002 |
| Epic 2: Control and validation | US-003, US-004 |

---

## How to Access This Module

Through the YMS examination menu. The controller CLP verifies the signed-on user's school authority, then the merge screen appears with the target teacher payroll period (read-only), an input for the payroll batch number, and an input for the exam period (YYYYMM).

---

## Epic 1: Prepare the merge

### US-001 | Merge examiner fees into a new adjustment batch

**As a** finance/payroll user,
**I want to** create a new teacher payroll adjustment batch of type Examiner Fee and merge the YMS examiner fees for a chosen exam period into it,
**So that** examiner fees are paid together with the regular teacher payroll run.

**Acceptance Criteria:**
- Pressing Cmd09 creates a new adjustment batch through the standard batch-creation routine, forced to adjustment type '3' (Examiner Fee) and the current target payroll period.
- A confirmation window shows the newly created batch number; Cmd07 closes it.
- The target payroll period shown on the screen is computed from the school's payroll processing dates: when today's day has reached/passed the processing day, the period rolls to the next month (December rolls to January of the next year).
- After entering the batch number and the exam period (YYYYMM) and pressing Enter, all validation rules run; on success the merge is delegated to the companion processor SXM662 (school number, target period, exam period, batch number).
- The merge algorithm inside SXM662 is not in the staged source: Unable to determine from source code.

### US-002 | Search for an existing adjustment batch to merge into

**As a** finance/payroll user,
**I want to** search for an existing payroll batch number instead of typing it,
**So that** I can merge examiner fees into the right batch without transcription errors.

**Acceptance Criteria:**
- Pressing Cmd03 opens the standard payroll batch search for the user's school and current period (STC544).
- When a batch is returned, it is validated immediately (existence, status, period, school authority, type) and any failure is shown as a message.
- Cmd01 exits the module at any time.

---

## Epic 2: Control and validation

### US-003 | Control which batch periods and batch types may receive examiner fees

**As a** payroll administrator,
**I want** the system to refuse merges into batches that are not new, not for the current payroll period, or not of Examiner Fee type,
**So that** examiner fee amounts are never mixed into the wrong payroll batch.

**Acceptance Criteria:**
- A batch whose status is not 'N' (new) is refused with "Batch# is not 'NEW Adjustment Batch', access not allowed!".
- A batch whose payroll month does not equal the computed target period is refused with "Payroll Batch selected is not for current Payroll Period."
- A batch whose transaction type is not '3' (Examiner Fee) is refused with "Payroll Batch is NOT for Examiner Fee, Merge not allowed."
- A batch number that does not exist on the payroll transaction header is refused with "Payroll Batch does not exist."
- The signed-on user's authority for the batch's school is re-checked; failure shows "You have no authority to access the Payroll Batch !".

### US-004 | See clear messages when a merge cannot proceed

**As a** school administration user,
**I want** every refusal to show a plain-language message on the screen,
**So that** I can correct the input immediately.

**Acceptance Criteria:**
- Eight distinct messages cover all refusal reasons (blank batch number; not-new batch; no authority; wrong period; wrong type; blank exam period; invalid exam period; batch does not exist).
- Messages appear in red on the screen and the module stays open for correction.
- The exam period must not be blank and must be a valid first-of-month date within the allowed year range (checked via SGM525 and DAT506).

---

## Known Gaps and Business Risks

- SXM662 (the merge processor) is not staged; the merge content cannot be documented. Behaviour of the merge step: Unable to determine from source code.
- The SGMTRD processing-date lookup shows an apparent inverted found/not-found branch in source; documented verbatim, see Functional Specification Technical Observations.

## Considerations for Modernisation

- Expose the validation rules as shared services so the merge screen and any API enforce identical checks.
- Replace the single red message line with field-level validation.
- Centralise the "next payroll period" computation (processing-day rollover) in one utility.