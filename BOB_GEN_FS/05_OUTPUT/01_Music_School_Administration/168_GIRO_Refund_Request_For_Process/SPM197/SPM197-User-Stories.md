# SPM197 User Stories
## GIRO Refund Request For Process (Batch Selection List)

**Program:** SPM197  
**Module S No:** S168  

---

## Epic: GIRO Refund Batch Confirmation

### US-001: Review Selected GIRO Refund Records Before Batch
**As a** finance administrator,  
**I want to** review the GIRO refund records selected for processing,  
**So that** I can confirm the batch composition before submitting the trial or actual run.

**Acceptance Criteria:**
- Only records flagged for processing (via SPM196) are displayed
- Records grouped by bank code/branch
- Read-only confirmation view; no changes possible here

---

### US-002: Proceed to Batch Processing
**As a** finance administrator,  
**I want to** proceed to the trial or actual batch run after confirming the selection,  
**So that** the GIRO refund processing can be executed.

**Acceptance Criteria:**
- After review, user navigates to SPM188 (trial) or SPM190 (actual) from the menu

---

## Source Download Status

None. All source files already staged locally.
