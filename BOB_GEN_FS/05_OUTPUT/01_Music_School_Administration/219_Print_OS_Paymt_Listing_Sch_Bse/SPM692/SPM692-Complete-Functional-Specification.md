# Complete Functional Specification -- Print O/S Payment Listing by School/Base

**Program:** SPM692 (Controller: SPM692CL)
**Menu Entry:** S No 219, Menu 5 -- Print O/S Payment Listing by Sch/Bse
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM692 generates an outstanding payment listing grouped by school and course base. Standard SGM580-auth-then-batch pattern with MENU16 job queue lookup.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM692CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM692 -- enter YYMM and schedule]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H[SBMJOB SPM693JQ with INNBRC YYMMC]
    H --> I[MSGJOBQ]
    I --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | YYMM = year-month for outstanding payment period |
| BR-003 | SPM693JQ is the batch print program |
| BR-004 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM692CL | CLP | BIBASSRC/SCSRC |
| SPM692 | RPG OPM | BIBASSRC/SCSRC |
| SPM693JQ | Batch | BIBASSRC/SCSRC |
