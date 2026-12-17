# SPM196 User Stories
## Select GIRO Refund Request For Processing

**Program:** SPM196  
**Module S No:** S167  

---

## Epic: GIRO Refund Batch Preparation

### US-001: Select GIRO Refund Records by Bank Code and Branch
**As a** finance administrator,  
**I want to** select GIRO refund records for a specific bank code and branch,  
**So that** those records are grouped for the next GIRO refund batch run.

**Acceptance Criteria:**
- User enters bank code and branch; BNKCOD and BNKBRN validated
- Matching SPMRFH records displayed via SPMRFHL5 (keyed by bank/branch)
- User marks records for selection; selection flag updated

---

### US-002: Cross-Reference Payment Header
**As a** finance administrator,  
**I want to** see payment header information alongside the GIRO refund record,  
**So that** I can confirm the original payment context before selecting for refund.

**Acceptance Criteria:**
- SPMPYH data displayed alongside SPMRFH for cross-reference
- Payment details visible but not editable

---

### US-003: Exit Without Selecting
**As a** finance administrator, **I want to** exit without selecting any records.

**Acceptance Criteria:** F3 or F12 exits without updating selection flags.

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Bank code/branch as key | US-001 |
| BR-002: BNKCOD/BNKBRN validation | US-001 |
| BR-003: SPMPYH cross-reference | US-002 |
| BR-004: User selection for batch | US-001 |
| BR-005: No authentication | US-001 |
| BR-007: Integration with SPM188/SPM190 | US-001 |

---

## Source Download Status

None. All source files already staged locally.
