# SPM190 User Stories
## Actual Run For GIRO Refund Process

**Program:** SPM190CL / SPM190  
**Module S No:** S170  

---

## Epic: GIRO Refund Batch Execution

### US-001: Execute the Actual GIRO Refund Batch
**As a** finance administrator,  
**I want to** run the actual GIRO refund batch after confirming the trial run results,  
**So that** selected GIRO refund records are processed and the bank transaction file is generated.

**Acceptance Criteria:**
- KEY1='KG' gate prevents accidental execution
- Selected SPMRFH records updated to 'P' (Processed) with assigned batch number
- SPMGRH batch header record written
- GIRO transaction file generated for bank submission
- Batch register report produced

---

### US-002: Assign a Batch Number
**As a** finance administrator,  
**I want to** have a batch number assigned to this processing run,  
**So that** I can trace all refund records processed in this run.

**Acceptance Criteria:**
- BCH parameter assigns batch number to all processed records
- Batch number appears in report header and on each processed record

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: KEY1='KG' gate | US-001 |
| BR-002: Batch number assigned | US-002 |
| BR-003: Work file isolation | US-001 |
| BR-004: Processing date | US-001 |
| BR-005: Actual file updates | US-001 |
| BR-006: GIRO file generation | US-001 |
| BR-007: Status to 'P' | US-001 |

---

## Source Download Status

None. All source files already staged locally.
