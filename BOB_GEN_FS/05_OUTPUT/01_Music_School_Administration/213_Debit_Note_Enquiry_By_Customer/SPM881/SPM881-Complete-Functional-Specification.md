# Complete Functional Specification -- Debit Note Enquiry By Customer

**Program:** SPM881 (no CLP -- called directly)
**Menu Entry:** S No 213, Menu 29 -- Debit Note Enquiry By Customer
**Type:** Interactive Enquiry (no CLP, no auth)

---

## 1. Overview

SPM881 is a standalone RPG program called directly from the menu with no CLP wrapper. It allows staff to look up debit notes raised against a specific customer or member number.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM881 directly] --> B[Display customer debit note search screen]
    B --> C{User enters customer number}
    C --> D[Retrieve debit notes for customer]
    D --> E[Display debit note list]
    E --> F{User action}
    F -->|F3| G[Return to menu]
    F -->|Roll| E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No CLP controller and no authentication -- called directly by menu |
| BR-002 | Search is by customer/member number |
| BR-003 | Read-only display |
| BR-004 | Related: SPM868CL (School Debit Note Enquiry -- S214) searches by school |

---

## Appendix A -- Source Files

| Member | Type | Library/File | Notes |
|---|---|---|---|
| SPM881 | RPG OPM | BIBASSRC/SCSRC | No CLP controller |
