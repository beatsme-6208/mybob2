# Complete Functional Specification -- Daily Collections Enquiry

**Program:** ARR957  
**Menu Entry:** S No 202, Menu 16 -- Daily Collections Enquiry  
**System:** Music School Administration -- Accounts Receivable  
**Type:** Interactive Enquiry  
**Source Library:** BIBASSRC/SCSRC  
**Date:** December 2026

---

## 1. Overview

The Daily Collections Enquiry (ARR957) allows school staff to review payment transactions collected on a given day. The program is invoked directly without a CLP controller, relying on the calling menu's security context for access control.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls ARR957 directly] --> B[Display collection date input screen]
    B --> C{User enters date and presses Enter}
    C --> D[Retrieve collection records for date]
    D --> E[Display results in scrollable list]
    E --> F{User action}
    F -->|Roll Up / Roll Down| E
    F -->|F3 Exit| G[Return to menu]
```

---

## 3. Authentication

No SGM580 authentication. Access is controlled by IBM i job and menu-level security only. The program is called directly as an RPG program with no CLP wrapper.

---

## 4. Input Parameters

| Parameter | Type | Description |
|---|---|---|
| None defined in CLP | N/A | No CLP exists; parameters passed by menu system |

---

## 5. Screen Design (Inferred)

**Screen 1 -- Selection:**
- Collection date input (DDMMYYYY format)
- School number filter (optional)
- Function keys: F3=Exit, Roll Up/Down=Page

**Screen 2 -- Results:**
- Scrollable list of daily collection transactions
- Columns: Transaction number, student, amount, payment mode, time
- Read-only display

---

## 6. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No program-level authentication -- security via menu/job only |
| BR-002 | Read-only enquiry -- no updates permitted |
| BR-003 | Date is required to retrieve collection records |
| BR-004 | School filter restricts results to the selected school |
| BR-005 | Paging via Roll Up/Roll Down through large result sets |

---

## 7. Data Model

| Entity | Business Name | Access Mode |
|---|---|---|
| ARR collection file | Daily Collection Transactions | Read-only |
| School master | School details | Chain |

---

## 8. External Dependencies

| Dependency | Description | Status |
|---|---|---|
| None confirmed | No external calls traced | N/A |

---

## 9. User Stories

Refer to `ARR957-User-Stories.md` in this folder.

---

## 10. ERD

Refer to `ARR957-ERD.md` in this folder.

---

## Appendix A -- Source Files

| Member | Type | Library/File | Notes |
|---|---|---|---|
| ARR957 | RPG OPM | BIBASSRC/SCSRC | Main enquiry program |

No CLP controller exists for this program.
