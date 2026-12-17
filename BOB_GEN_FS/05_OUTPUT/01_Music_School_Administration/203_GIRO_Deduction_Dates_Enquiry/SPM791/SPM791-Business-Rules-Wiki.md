# Business Rules Wiki -- GIRO Deduction Dates Enquiry

**Program:** SPM791 (Controller: SPM791CL)  
**Menu Entry:** S No 203, Menu 17 -- GIRO Deduction Dates Enquiry  
**System:** Music School Administration -- GIRO Management  
**Type:** Interactive Enquiry  
**Source:** BIBASSRC/SCSRC (staged locally: `01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\`)

---

## 1. Purpose

SPM791 provides an interactive screen allowing authorised school staff to view the scheduled GIRO deduction dates for a school. Access requires SGM580 authentication at minimum level 1 for the SCH user group.

---

## 2. Authentication and Access Control

| Rule | Description |
|---|---|
| BR-001 | SGM580 authentication required: group='SCH', min level=1, program='SPM791'. |
| BR-002 | If CANCOD returned is not 'OK', program exits immediately without calling SPM791. |
| BR-003 | STRNUM (school number) and SPELVL (special level) are returned by SGM580 and passed to SPM791. |
| BR-004 | INNBR (school internal number) is retrieved from SGM580 and passed to SPM791. |

---

## 3. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-005 | The program displays GIRO deduction dates applicable to the authenticated user's school. |
| BR-006 | Display is read-only -- no modifications are permitted. |
| BR-007 | F3 or equivalent key returns to the menu. |

---

## 4. Data Sources

| Entity | Business Name | Access |
|---|---|---|
| GIRO Schedule Date Table | GIRO deduction schedule | Read-only |
| School User Master (SCHUSR) | Resolved via SGM580 | Chain |

---

## 5. CLP Parameter Flow

| Variable | Type | Description |
|---|---|---|
| &INNBR | DEC(5) | School internal number from SGM580 |
| &STRNUM | DEC(3) | School number from SGM580 |
| &SPELVL | DEC(1) | Special privilege level |
| &USRLVL | DEC(1) | User level |
| &CANCOD | CHAR(2) | Cancel code -- must be 'OK' to proceed |

---

## 6. External Dependencies

| Program | Description | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (BIBASSRC/SCSRC) |

---

## 7. Notes

- SPM791CL was created by Janice Tay. Modification history not visible from CLP alone.
- Simple SGM580-auth-then-call pattern with single RPG call.
