# SPM957 User Stories
## GIRO Refund Enquiry By Student

**Program:** SPM957CL / SPM957  
**Module S No:** S155  

---

## Epic: GIRO Refund Visibility

### US-001: Enquire on GIRO Refunds for a Student
**As a** school administrator,  
**I want to** search for all GIRO refund records associated with a specific student,  
**So that** I can review the refund history for that student.

**Acceptance Criteria:**
- User enters student number; matching GIRO refund records are displayed
- Results are filtered to GIRO type (REFTXN='G')
- Status filter (RSTS) further narrows results when specified
- Key fields displayed: refund amount, submission date, batch#, status

---

### US-002: Filter by Status
**As a** school administrator,  
**I want to** see only GIRO refund records in a specific status for a student,  
**So that** I can focus on pending or cancelled refunds.

**Acceptance Criteria:**
- RSTS parameter filters the display to records in a specific status
- When RSTS is blank, all statuses are shown
- Status labels are human-readable

---

### US-003: Exit the Enquiry
**As a** school administrator,  
**I want to** exit the enquiry at any time,  
**So that** I can return to the menu.

**Acceptance Criteria:**
- F3 or F12 exits without any changes
- No data is modified by this function

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Student-based filtering | US-001 |
| BR-002: GIRO type only | US-001 |
| BR-003: Status filter | US-002 |
| BR-005: Read-only | US-001, US-002, US-003 |
| BR-006: SGM580 required | US-001 |

---

## Source Download Status

None. All source files already staged locally.
