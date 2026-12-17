# Business Rules Wiki -- Debit Note Enquiry By Customer

**Program:** SPM881 (no CLP -- called directly)
**Menu Entry:** S No 213, Menu 29 -- Debit Note Enquiry By Customer
**Type:** Interactive Enquiry (no CLP, no auth)

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | No CLP controller and no SGM580 authentication. Called directly as RPG program. |
| BR-002 | Access controlled by IBM i menu/job security only. |

---

## 2. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-003 | Allows user to look up debit notes raised against a specific customer/member. |
| BR-004 | Input: customer number or search criteria to find debit notes. |
| BR-005 | Display is read-only -- no modifications permitted. |

---

## 3. External Dependencies

None confirmed (no CLP to trace calls from).

---

## 4. Notes

- SPM881 is a standalone RPG program with no CLP wrapper.
- Related to SPM868CL (School Debit Note Enquiry -- S214) which searches by school.
