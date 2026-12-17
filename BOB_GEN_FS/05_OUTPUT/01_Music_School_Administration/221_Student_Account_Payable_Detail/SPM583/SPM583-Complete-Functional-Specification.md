# Complete Functional Specification -- Student Account Payable Detail

**Program:** SPM583 (Controller: SPM583CL)
**Menu Entry:** S No 221, Menu 7 -- Student Account Payable Detail
**Type:** Interactive + Batch Report (SGM580 authenticated)
**Created:** 23 Apr 2009 by TEECH

---

## 1. Overview

SPM583 generates a student accounts payable detail report, allowing filtering by school, record status, and AP date. The batch job is submitted as 'AP_RPT' using SPM584.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM583CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM583 -- enter WTRNUM RECSTS APDATE schedule]
    E --> F{CANCOD = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H{Schedule set}
    H -->|Yes| I[SBMJOB SPM584 as AP_RPT with schedule]
    H -->|No| J[SBMJOB SPM584 as AP_RPT immediate]
    I --> K[MSGJOBQ Student AP]
    J --> K
    K --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | WTRNUM = school number; RECSTS = status filter; APDATE = as-at AP date |
| BR-003 | Batch job name 'AP_RPT'; program SPM584 |
| BR-004 | Scheduled run via XRUNDT/XRUNTM |
| BR-005 | MSGJOBQ notified with 'Student AP' label |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM583CL | CLP | BIBASSRC/SCSRC |
| SPM583 | RPG OPM | BIBASSRC/SCSRC |
| SPM584 | RPG OPM | BIBASSRC/SCSRC |
