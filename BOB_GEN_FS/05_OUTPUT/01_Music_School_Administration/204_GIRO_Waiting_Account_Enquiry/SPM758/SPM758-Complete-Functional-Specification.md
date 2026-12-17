# Complete Functional Specification -- GIRO Waiting Account Enquiry

**Program:** SPM758 (Controller: SPM758CL)  
**Menu Entry:** S No 204, Menu 18 -- GIRO Waiting Account Enquiry  
**System:** Music School Administration -- GIRO Management  
**Type:** Interactive Enquiry (no SGM580 auth)  
**Source Library:** BIBASSRC/SCSRC  
**Created:** 30/04/04 by Janice Tay

---

## 1. Overview

SPM758 displays GIRO accounts in waiting status -- those submitted to the bank but not yet confirmed. Access is open to any user with menu access; no program-level authentication is applied.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM758CL] --> B[Initialise YTNUMB=99999999 YTTYPE=1 YWBNUM=0]
    B --> C[Call SPM758 with 3 parameters]
    C --> D[Display GIRO waiting accounts screen]
    D --> E{User action}
    E -->|Roll Up/Down| D
    E -->|F3 Exit| F[Return to menu]
```

---

## 3. Authentication

No SGM580 authentication. CLP initialises default parameters and calls SPM758 directly. Access relies entirely on IBM i menu/job security.

---

## 4. CLP Parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| &YTNUMB | DEC(8) | 99999999 | Transaction number sentinel (start from top) |
| &YTTYPE | CHAR(1) | '1' | Account type filter |
| &YWBNUM | DEC(8,0) | 0 | Waiting bank account number |

---

## 5. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No program-level authentication -- security via IBM i menu only |
| BR-002 | YTTYPE='1' at startup restricts initial view to type-1 accounts |
| BR-003 | YTNUMB=99999999 is a sentinel meaning start from the beginning of file |
| BR-004 | Display is read-only -- no updates permitted |
| BR-005 | GIRO waiting accounts are those submitted to bank but not yet confirmed |

---

## 6. Data Model

| Entity | Business Name | Access |
|---|---|---|
| GIRO Waiting Account file | Accounts awaiting bank confirmation | Read-only |

---

## 7. External Dependencies

| Dependency | Description | Status |
|---|---|---|
| None | No external program calls | N/A |

---

## Appendix A -- Source Files

| Member | Type | Library/File | Notes |
|---|---|---|---|
| SPM758CL | CLP | BIBASSRC/SCSRC | Controller -- initialise params and CALL |
| SPM758 | RPG OPM | BIBASSRC/SCSRC | Main enquiry program |
