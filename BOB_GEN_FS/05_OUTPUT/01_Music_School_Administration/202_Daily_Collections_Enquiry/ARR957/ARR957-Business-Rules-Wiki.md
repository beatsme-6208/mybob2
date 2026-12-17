# Business Rules Wiki -- Daily Collections Enquiry

**Program:** ARR957  
**Menu Entry:** S No 202, Menu 16 -- Daily Collections Enquiry  
**System:** Music School Administration -- Accounts Receivable  
**Type:** Interactive Enquiry (no CLP wrapper -- called directly as RPG program)  
**Source:** BIBASSRC/SCSRC (staged locally: `01_SOURCE_FILE\ARR957_Daily_Collections_Enquiry\`)

---

## 1. Purpose

ARR957 provides an interactive screen allowing school staff to query daily payment collections by date and school. The program is invoked directly with no CLP controller and no SGM580 authentication call -- access is controlled by IBM i menu security only.

---

## 2. Authentication and Access Control

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. Access is controlled by IBM i job/menu security only. |
| BR-002 | The program is called directly (no CLP wrapper). Parameters are passed by the calling menu system. |

---

## 3. Enquiry Parameters

| Rule | Description |
|---|---|
| BR-003 | The user enters a collection date to view transactions for that day. |
| BR-004 | School number may be used as a filter parameter depending on user access level. |

---

## 4. Display Behaviour

| Rule | Description |
|---|---|
| BR-005 | The program displays payment collection records in read-only mode. No updates are permitted. |
| BR-006 | Navigation keys (Roll Up/Roll Down) allow paging through collection records. |
| BR-007 | F3 or equivalent exits the enquiry without changes. |

---

## 5. Data Sources

| Entity | Business Name | Access |
|---|---|---|
| ARR payment files | Accounts Receivable daily collection records | Read-only |
| School Master | School number and name | Chain (validation) |

---

## 6. External Dependencies

| Program | Description | Availability |
|---|---|---|
| None confirmed | No external program calls traced from CLP (no CLP exists) | N/A |

---

## 7. Modification History

No CLP source is available to review modification dates. Source file is ARR957 in BIBASSRC/SCSRC.

---

## 8. Known Limitations

- No CLP controller means no job-level OVRDBF or work file setup.
- Authentication relies entirely on menu/job-level security -- no program-level user validation.
