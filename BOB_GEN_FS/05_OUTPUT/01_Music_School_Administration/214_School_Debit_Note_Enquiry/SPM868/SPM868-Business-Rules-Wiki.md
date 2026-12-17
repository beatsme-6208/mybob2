# Business Rules Wiki -- School Debit Note Enquiry

**Program:** SPM868 (Controller: SPM868CL)
**Menu Entry:** S No 214, Menu 30 -- School Debit Note Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)
**Created:** 07 Jun 2005 by Janice Tay

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. CLP initialises &DN#=0 and &FLAG='I' before calling SPM868. |

---

## 2. CLP Parameters

| Variable | Type | Default | Description |
|---|---|---|---|
| &DN# | DEC(8,0) | 0 | Debit note number (0 = start from top) |
| &FLAG | CHAR(1) | 'I' | Mode flag: 'I' = Inquiry mode |

---

## 3. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-002 | FLAG='I' puts SPM868 into Inquiry (read-only) mode. |
| BR-003 | DN#=0 means start from the first debit note in the file. |
| BR-004 | Displays debit notes raised by or for a school. |
| BR-005 | Read-only display -- no modifications permitted. |
| BR-006 | Related to SPM881 (Debit Note Enquiry By Customer -- S213). |

---

## 4. External Dependencies

None. Single direct CALL.
