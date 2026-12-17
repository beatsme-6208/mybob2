# Complete Functional Specification -- Administration Fee Payment Listing

**Program:** SPM804 (Controller: SPM804CL)
**Menu Entry:** S No 227, Menu 13 -- Administration Fee Payment Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM804 generates a listing of administration fee payments for a school and year-month. Structurally identical to SPM802CL (Registration Fee -- S226), differing only in program and batch job names.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM804CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM804 -- enter YYMM and schedule]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H[SBMJOB SPM805JQ with INNBRC YYMMC]
    H --> I[MSGJOBQ]
    I --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | YYMM = year-month for administration fee period |
| BR-003 | SPM805JQ is the batch program |
| BR-004 | Scheduled run supported |
| BR-005 | CLP structure identical to SPM802CL |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM804CL | CLP | BIBASSRC/SCSRC |
| SPM804 | RPG OPM | BIBASSRC/SCSRC |
| SPM805JQ | Batch | BIBASSRC/SCSRC |
