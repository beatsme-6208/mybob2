# Business Rules Wiki -- GIRO eDDA Confirmed A/C Enquiry

**Program:** SPM227 (Controller: SPM227CL)  
**Menu Entry:** S No 205, Menu 19 -- GIRO eDDA Confirmed A/C Enquiry  
**System:** Music School Administration -- GIRO / eDDA Management  
**Type:** Interactive Enquiry  
**Source:** BIBASSRC/SCSRC (staged locally: `01_SOURCE_FILE\SPM227_GIRO_eDDA_Confirmed_AC_Enquiry\`)  
**Created:** 24/02/22 by Janice Tay

---

## 1. Purpose

SPM227 provides an interactive screen to enquire on GIRO/eDDA accounts that have been confirmed by the bank. It follows the same no-auth pattern as SPM758, using hard-coded default parameters with no SGM580 call.

---

## 2. Authentication and Access Control

| Rule | Description |
|---|---|
| BR-001 | NO SGM580 authentication. Access is controlled by IBM i job/menu security only. |
| BR-002 | CLP initialises YTNUMB=99999999, YTTYPE='1', YWBNUM=0 as default filter parameters. |

---

## 3. CLP Parameter Flow

| Variable | Type | Default | Description |
|---|---|---|---|
| &YTNUMB | DEC(8) | 99999999 | Transaction number sentinel |
| &YTTYPE | CHAR(1) | '1' | Account type filter |
| &YWBNUM | DEC(8) | 0 | Bank account number |

---

## 4. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-003 | Displays GIRO/eDDA accounts confirmed by the bank. |
| BR-004 | 'eDDA' refers to electronic Direct Debit Authorisation accounts confirmed through IDEAL. |
| BR-005 | Display is read-only. No modifications permitted. |
| BR-006 | Created in February 2022 -- one of the more recent programs in this family. |

---

## 5. Data Sources

| Entity | Business Name | Access |
|---|---|---|
| eDDA Confirmed Account file | Bank-confirmed GIRO/eDDA accounts | Read-only |

---

## 6. External Dependencies

| Program | Description | Availability |
|---|---|---|
| None | No external calls from CLP | N/A |

---

## 7. Notes

- Created 2022 -- newest in the GIRO enquiry family shown here.
- Pattern identical to SPM758CL (same CLP structure, same parameter defaults).
- eDDA = electronic Direct Debit Authorisation (DBS IDEAL bank integration).
