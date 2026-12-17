# Business Rules Wiki -- GIRO Waiting Account Enquiry

**Program:** SPM758 (Controller: SPM758CL)  
**Menu Entry:** S No 204, Menu 18 -- GIRO Waiting Account Enquiry  
**System:** Music School Administration -- GIRO Management  
**Type:** Interactive Enquiry  
**Source:** BIBASSRC/SCSRC (staged locally: `01_SOURCE_FILE\SPM758_GIRO_Waiting_Account_Enquiry\`)  
**Created:** 30/04/04 by Janice Tay

---

## 1. Purpose

SPM758 provides an interactive screen to enquire on GIRO accounts that are in waiting status (pending bank confirmation). Unlike many SPM enquiries, this program does NOT use SGM580 authentication -- it is called directly with hard-coded default parameters.

---

## 2. Authentication and Access Control

| Rule | Description |
|---|---|
| BR-001 | NO SGM580 authentication. Access is controlled by IBM i job/menu security only. |
| BR-002 | The CLP initialises YTNUMB=99999999 (transaction number sentinel), YTTYPE='1' (type filter), and YWBNUM=0 (waiting bank number) before calling SPM758. |

---

## 3. CLP Parameter Flow

| Variable | Type | Default | Description |
|---|---|---|---|
| &YTNUMB | DEC(8) | 99999999 | Transaction number (sentinel -- means start from top) |
| &YTTYPE | CHAR(1) | '1' | Account type filter |
| &YWBNUM | DEC(8) | 0 | Waiting bank account number |

---

## 4. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-003 | Displays GIRO accounts currently in waiting status. |
| BR-004 | YTTYPE='1' restricts results to a specific account type at startup. |
| BR-005 | Display is read-only -- no modifications are permitted. |
| BR-006 | Navigation keys allow scrolling through results. |

---

## 5. Data Sources

| Entity | Business Name | Access |
|---|---|---|
| GIRO Waiting Account file | Accounts awaiting bank confirmation | Read-only |

---

## 6. External Dependencies

| Program | Description | Availability |
|---|---|---|
| None | No external calls from CLP | N/A |

---

## 7. Notes

- Unusual pattern: no SGM580 auth despite being an SPM (school payment management) program.
- Hard-coded defaults in CLP suggest it was designed as a view-only utility accessible to all users with menu access.
