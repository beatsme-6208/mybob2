# Complete Functional Specification -- Student O/S Listing (Comments)

**Program:** SPM738 (Controller: SPM738CL)
**Menu Entry:** S No 217, Menu 3 -- Student O/S Listing (Comments)
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM738 generates a student outstanding payment listing with comments. After authentication, the user enters date, month, and school filter. The report is submitted to SPM747JQ (or SPM747CL) in the job queue.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM738CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM738 -- enter PDMY PMTH STR# and schedule]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H[SBMJOB SPM747JQ or SPM747CL with schedule]
    H --> I[MSGJOBQ]
    I --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | PDMY = period date DDMMYYYY |
| BR-003 | PMTH = period month 2-digit |
| BR-004 | STR# = school number filter |
| BR-005 | SPM747JQ submitted with 4 params: INNBRC, PDMYC, PMTHC, STR#C |
| BR-006 | Scheduled via SCDDATE/SCDTIME if XRUNDT/XRUNTM provided |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM738CL | CLP | BIBASSRC/SCSRC |
| SPM738 | RPG OPM | BIBASSRC/SCSRC |
| SPM747JQ | Batch | BIBASSRC/SCSRC |
