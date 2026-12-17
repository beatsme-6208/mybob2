# SPM957C2 User Stories
## Refund Request Enquiry (All Types)

**Program:** SPM957C2  
**Module S No:** S163  

---

## Epic: Comprehensive Refund Visibility

### US-001: View All Refund Requests for a Student
**As a** school administrator,  
**I want to** see all types of refund requests (GIRO, cheque, cash) for a student in one screen,  
**So that** I have a complete picture of the student's refund history without navigating separate enquiry programs.

**Acceptance Criteria:**
- All refund types displayed: GIRO, cheque, cash
- Student number filter applies
- Key fields: refund type, amount, date, status
- Read-only view

---

### US-002: Distinguish Refund Types
**As a** school administrator,  
**I want to** see which type each refund record is,  
**So that** I can quickly identify GIRO vs cheque vs cash refunds in the list.

**Acceptance Criteria:**
- Refund type code or label visible per row
- Results are not filtered to one type only

---

### US-003: Exit
**As a** school administrator, **I want to** exit at any time.

**Acceptance Criteria:** F3 or F12 exits without changes.

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: All types shown | US-001, US-002 |
| BR-002: Broader visibility | US-001 |
| BR-003: Same source as SPM957 | US-001 |
| BR-005: Read-only | US-001 |

---

## Source Download Status

None. All source files already staged locally.
