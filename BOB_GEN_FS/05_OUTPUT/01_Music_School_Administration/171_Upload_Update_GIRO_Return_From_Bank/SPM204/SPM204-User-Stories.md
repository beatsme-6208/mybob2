# SPM204 User Stories
## Upload/Update GIRO Return From Bank

**Program:** SPM204  
**Module S No:** S171  

---

## Epic: GIRO Bank Return Processing

### US-001: Upload Bank GIRO Return File
**As a** finance administrator,  
**I want to** upload the GIRO return file received from the bank,  
**So that** the system can update refund record statuses based on the bank's response.

**Acceptance Criteria:**
- Bank return file located via APBANK configuration (batch# in filename since 09/06/2021)
- Return records loaded into subfile for user review
- User confirms processing
- Accepted records updated; rejected records flagged with reason

---

### US-002: Review Return Records Before Processing
**As a** finance administrator,  
**I want to** review the bank return records in the subfile before confirming processing,  
**So that** I can spot any unexpected rejections before the system updates records.

**Acceptance Criteria:**
- Subfile shows all return records with status (accepted/rejected)
- User can scroll the subfile
- Confirmation required before updates are applied

---

### US-003: Exit Without Processing
**As a** finance administrator, **I want to** exit without processing the return file.

**Acceptance Criteria:** F3 or F12 exits without updating any records.

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Bank return file upload | US-001 |
| BR-002: Batch# in filename | US-001 |
| BR-003: APBANK config | US-001 |
| BR-004: Status updates | US-001 |
| BR-005: Subfile display | US-002 |
| BR-006: User review step | US-002 |

---

## Source Download Status

None. All source files already staged locally.
