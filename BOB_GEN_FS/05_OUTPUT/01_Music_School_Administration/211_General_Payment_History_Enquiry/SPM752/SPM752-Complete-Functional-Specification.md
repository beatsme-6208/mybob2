# Complete Functional Specification -- General Payment History Enquiry

**Program:** SPM752 (Controller: SPM752CL)
**Menu Entry:** S No 211, Menu 27 -- General Payment History Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)

---

## 1. Overview

SPM752 displays general payment history records. The CLP passes six parameters including transaction number, payment type, group type, year-month, creation date and time, allowing flexible filtering.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM752CL] --> B[Initialise 6 parameters]
    B --> C[Call SPM752 with all 6 params]
    C --> D[Display payment history records]
    D --> E{User action}
    E -->|F3| F[Return to menu]
    E -->|Roll| D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth -- access via menu security |
| BR-002 | 6 parameters allow filtering by type, group, year-month, date and time |
| BR-003 | YTNUMB=99999999 start-from-top sentinel |
| BR-004 | Read-only display |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM752CL | CLP | BIBASSRC/SCSRC |
| SPM752 | RPG OPM | BIBASSRC/SCSRC |
