# Complete Functional Specification -- GIRO eDDA Confirmed A/C Enquiry

**Program:** SPM227 (Controller: SPM227CL)  
**Menu Entry:** S No 205, Menu 19 -- GIRO eDDA Confirmed A/C Enquiry  
**System:** Music School Administration -- GIRO / eDDA Management  
**Type:** Interactive Enquiry (no SGM580 auth)  
**Source Library:** BIBASSRC/SCSRC  
**Created:** 24/02/22 by Janice Tay

---

## 1. Overview

SPM227 displays GIRO/eDDA accounts confirmed by the bank (DBS IDEAL). It uses the same no-auth CLP pattern as SPM758, with identical default parameter structure. Created in 2022 as part of the eDDA integration.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM227CL] --> B[Initialise YTNUMB=99999999 YTTYPE=1 YWBNUM=0]
    B --> C[Call SPM227 with 3 parameters]
    C --> D[Display eDDA confirmed accounts screen]
    D --> E{User action}
    E -->|Roll Up/Down| D
    E -->|F3 Exit| F[Return to menu]
```

---

## 3. Authentication

No SGM580 authentication. CLP initialises default parameters and calls SPM227 directly.

---

## 4. CLP Parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| &YTNUMB | DEC(8) | 99999999 | Transaction number sentinel |
| &YTTYPE | CHAR(1) | '1' | Account type filter |
| &YWBNUM | DEC(8,0) | 0 | Bank account number |

---

## 5. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No program-level authentication -- security via IBM i menu only |
| BR-002 | eDDA = electronic Direct Debit Authorisation accounts confirmed through DBS IDEAL |
| BR-003 | YTNUMB=99999999 is a sentinel meaning start from the beginning of file |
| BR-004 | Display is read-only -- no updates permitted |
| BR-005 | Created February 2022 -- newest program in this GIRO enquiry family |

---

## 6. Data Model

| Entity | Business Name | Access |
|---|---|---|
| eDDA Confirmed Account file | Bank-confirmed GIRO/eDDA accounts | Read-only |

---

## 7. External Dependencies

| Dependency | Description | Status |
|---|---|---|
| None | No external program calls | N/A |

---

## Appendix A -- Source Files

| Member | Type | Library/File | Notes |
|---|---|---|---|
| SPM227CL | CLP | BIBASSRC/SCSRC | Controller -- initialise params and CALL |
| SPM227 | RPG OPM | BIBASSRC/SCSRC | Main enquiry program |
