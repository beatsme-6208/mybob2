# SST521 — Student Attendance Register
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
    }
    CLASS-INSTRUMENT-RECORD {
        string InstrumentNumber PK
        string InstrumentCode
        string ClassName
        string SchoolCode
    }
    ATTENDANCE-RECORD {
        string AttendanceID PK
        string StudentNumber FK
        string InstrumentNumber FK
        date AttendanceDate
        string AttendanceStatus
    }

    STUDENT-MASTER ||--o{ ATTENDANCE-RECORD : "has"
    CLASS-INSTRUMENT-RECORD ||--o{ ATTENDANCE-RECORD : "records"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Students listed on the attendance register |
| Class Instrument Record | Class filtered by INNBRC parameter |
| Attendance Record | Individual student attendance entry |

---

### Relationships

- Each Student has Attendance Records for each class attended.
- Attendance Records are grouped by Class/Instrument (INNBRC).

---

### Critical Findings

- Batch-only program; no interactive screen.
- INNBRC is a 5-character string version of the instrument/class number.
