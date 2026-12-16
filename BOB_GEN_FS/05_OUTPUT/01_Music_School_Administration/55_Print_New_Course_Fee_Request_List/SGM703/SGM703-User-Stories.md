# User Stories: Print New Course Fee Request List

**Module:** Print New Course Fee Request List
**Primary Program:** SGM703 (no CL — direct call)
**Menu Option S No:** 55

---

## US-SGM703-001: Print Fee Request List for a Specific Store

**As a** user,
**I want to** enter a school store number and submit a print job for the New Course Fee Request listing,
**So that** I have a printed record of the fee structures for that store.

**Acceptance Criteria:**
- Entering a valid store number shows the store name for verification.
- Pressing Cmd 07 submits the print job for that store.

---

## US-SGM703-002: Print Fee Request List for All Stores

**As a** user,
**I want to** enter 999 as the store number to include all stores in the report,
**So that** I can produce a comprehensive listing across the entire school network.

**Acceptance Criteria:**
- Entering 999 includes records for all stores in the report.
- The print job is submitted on Cmd 07 for all stores.

---

## US-SGM703-003: Filter by Fee Start Date

**As a** user,
**I want to** optionally enter a fee start date to restrict the listing,
**So that** I can focus the report on a specific effective date.

**Acceptance Criteria:**
- Entering a fee start date restricts the report to records with that effective date.
- Leaving the field blank includes all fee requests regardless of start date.

---

## US-SGM703-004: Exit Without Printing

**As a** user,
**I want to** press Cmd 01 to exit the print parameter screen without submitting a job,
**So that** I can cancel if I change my mind.

**Acceptance Criteria:**
- Pressing Cmd 01 exits without submitting a print job.
