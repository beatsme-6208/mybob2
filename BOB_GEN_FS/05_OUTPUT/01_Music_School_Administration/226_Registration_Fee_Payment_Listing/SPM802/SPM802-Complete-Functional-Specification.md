# Complete Functional Specification -- Registration Fee Payment Listing

**Program:** SPM802 (Controller: SPM802CL)
**Menu Entry:** S No 226, Menu 12 -- Registration Fee Payment Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM802 generates a listing of registration fee payments for a school and year-month. Standard SGM580-auth-then-batch pattern.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM802CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM802 -- enter YYMM and schedule]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H[SBMJOB SPM803JQ with INNBRC YYMMC]
    H --> I[MSGJOBQ]
    I --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | YYMM = year-month for registration fee period |
| BR-003 | SPM803JQ is the batch program |
| BR-004 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM802CL | CLP | BIBASSRC/SCSRC |
| SPM802 | RPG OPM | BIBASSRC/SCSRC |
| SPM803JQ | Batch | BIBASSRC/SCSRC |
