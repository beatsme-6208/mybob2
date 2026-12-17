# SST521 — Student Attendance Register
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S113 |
| Program | SST521CL |
| Menu Title | Student Attendance Register |
| Type | Batch report (batch reporting program - no interactive screen) |
| Auth Program | SGM580 (SCH, min level 1) |
| Parameters | INNBRC (5A char version of INNBR) |

---

### How to Access

Submitted via job queue. SGM580 validates authority before the batch report runs. INNBRC (5-character string version of the instrument/class number) filters the report.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Generate student attendance register for a specific class or instrument |
| US-002 | Teacher | Review printed attendance records |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates school-level authority (SCH, min level 1) before processing |
| BR-002 | INNBRC (5A) is the character version of the instrument/class number (INNBR) used as a filter |
| BR-003 | The report lists students and their attendance status for the specified class |
| BR-004 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Student Attendance Records filtered by INNBRC]
    E --> F[Generate Attendance Register Report]
    F --> G[Spool to Printer]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| INNBRC | 5-character class/instrument number filter |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Students listed on the attendance register |
| Attendance Record | Attendance status for each student |
| Class/Instrument Record | Class filtered by INNBRC |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST521 | Batch attendance register report (RPG) | Available (SCSRC) |

---

### Known Gaps

- Exact report layout and attendance data source files not confirmed from staged source.
