# User Stories: Print New Fee Request Payment/OS List

**Module:** Print New Fee Request Payment/OS List
**Primary Program:** SGM700JQ (invoked via SBMPGM)
**Menu Option S No:** 56

---

## US-SGM700JQ-001: Generate Payment and Outstanding Balance Listing

**As a** user with access to the batch report menu option,
**I want to** trigger the Print New Fee Request Payment/OS List batch job,
**So that** I receive a printed report showing which course fee requests have been paid and which have outstanding balances.

**Acceptance Criteria:**
- The batch job SGM700JQ is submitted via SBMPGM.
- The report is produced in three sequential stages (SGM700, SGM702, SGM701).
- The completed report is available in the user's print queue.

---

## US-SGM700JQ-002: Work File Isolation Per Session

**As a** system administrator,
**I want to** ensure each user's batch print job uses an isolated work file member,
**So that** concurrent batch jobs do not interfere with each other's data.

**Acceptance Criteria:**
- MBRGET generates a unique member name for each job invocation.
- WRKDBT, WRKDBTL5, and WRKDBTL7 are overridden to use the unique member.
- After the job completes, all work members are removed by ZAPMBR.

---

## US-SGM700JQ-003: Automatic Cleanup After Print

**As a** system administrator,
**I want to** ensure the temporary work file members are always cleaned up after the job runs,
**So that** the system does not accumulate orphaned work members over time.

**Acceptance Criteria:**
- ZAPMBR is called for WRKDBTL5, WRKDBTL7, and WRKDBT regardless of whether the print succeeded.
- All file overrides are deleted at the end of the job.
