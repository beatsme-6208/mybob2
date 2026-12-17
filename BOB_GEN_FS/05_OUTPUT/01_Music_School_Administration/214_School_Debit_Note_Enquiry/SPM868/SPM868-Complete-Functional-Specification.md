# Complete Functional Specification -- School Debit Note Enquiry

**Program:** SPM868 (Controller: SPM868CL)
**Menu Entry:** S No 214, Menu 30 -- School Debit Note Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)
**Created:** 07 Jun 2005 by Janice Tay

---

## 1. Overview

SPM868 displays debit notes at the school level. The CLP sets FLAG='I' (Inquiry mode) so SPM868 opens in read-only display mode.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM868CL] --> B[Initialise DN#=0 FLAG=I]
    B --> C[Call SPM868 with DN# and FLAG]
    C --> D[Display school debit notes in inquiry mode]
    D --> E{User action}
    E -->|F3| F[Return to menu]
    E -->|Roll| D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth -- open to all users with menu access |
| BR-002 | FLAG='I' puts SPM868 in Inquiry (read-only) mode |
| BR-003 | DN#=0 means start from first debit note in file |
| BR-004 | Read-only enquiry -- same program used for maintenance with different FLAG |
| BR-005 | Related: SPM881 (Debit Note Enquiry By Customer -- S213) |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM868CL | CLP | BIBASSRC/SCSRC |
| SPM868 | RPG OPM | BIBASSRC/SCSRC |
