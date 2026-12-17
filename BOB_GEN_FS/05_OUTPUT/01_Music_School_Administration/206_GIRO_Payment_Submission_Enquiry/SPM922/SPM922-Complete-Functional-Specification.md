# Complete Functional Specification -- GIRO Payment Submission Enquiry

**Program:** SPM922 (Controller: SPM922CL)
**Menu Entry:** S No 206, Menu 20 -- GIRO Payment Submission Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)
**Created:** 23/03/2006 by TEECH

---

## 1. Overview

SPM922 allows school finance staff to enquire on GIRO payment submission batches. The CLP passes a transaction number sentinel to SPM922 to display all submissions from the top of file.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM922CL] --> B[Initialise YTNUMB=99999999]
    B --> C[Call SPM922 with YTNUMB]
    C --> D[Display GIRO submission records]
    D --> E{User action}
    E -->|Roll Up/Down| D
    E -->|F3 Exit| F[Return to menu]
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 auth -- open to all users with menu access |
| BR-002 | YTNUMB=99999999 is sentinel to start from beginning of file |
| BR-003 | SPM922 receives only 1 parameter (YTNUMB), unlike SPM758/227 which receive 3 |
| BR-004 | Read-only display -- no updates permitted |

---

## 4. Data Model

| Entity | Business Name | Access |
|---|---|---|
| GIRO Submission file | GIRO payment submission batches | Read-only |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM922CL | CLP | BIBASSRC/SCSRC |
| SPM922 | RPG OPM | BIBASSRC/SCSRC |
