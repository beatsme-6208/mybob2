# SPM188 User Stories
## Trial Run GIRO Refund and Listing

**Program:** SPM188CL / SPM188  
**Module S No:** S169  

---

## Epic: GIRO Refund Batch Trial

### US-001: Run a Trial GIRO Refund Batch
**As a** finance administrator,  
**I want to** run a trial GIRO refund batch before the actual run,  
**So that** I can verify the batch output (amounts, record count, totals) without committing changes.

**Acceptance Criteria:**
- Trial run reads selected GIRO refund records (from SPM196)
- Report produced showing which records would be processed
- No file updates occur during the trial run
- Processing date shown on report

---

### US-002: Review Trial Listing Report
**As a** finance administrator,  
**I want to** receive a trial listing report,  
**So that** I can review it before proceeding to the actual run.

**Acceptance Criteria:**
- Report includes: bank code, branch, refund reference, amount, student number
- Totals by bank/branch and overall total shown
- Printed or spooled output available

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Trial run - no updates | US-001 |
| BR-002: Work file isolation | US-001 |
| BR-003: Processing date shown | US-001, US-002 |
| BR-004: Batch job submitted | US-001 |
| BR-005: Report output | US-002 |

---

## Source Download Status

None. All source files already staged locally.
