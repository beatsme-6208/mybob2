# User Stories -- School Debit Note Enquiry

**Program:** SPM868 (Controller: SPM868CL)
**Menu Entry:** S No 214 -- School Debit Note Enquiry

---

## US-001 -- View School Debit Notes

**As a** school finance officer,
**I want to** view debit notes raised at school level,
**So that** I can review outstanding debit notes for financial reconciliation.

**Acceptance Criteria:**
- Accessible from menu without authentication prompt
- FLAG='I' ensures read-only inquiry mode
- DN#=0 starts from the first debit note
- Read-only; F3 to exit
- For customer-specific view use SPM881 (S213)
