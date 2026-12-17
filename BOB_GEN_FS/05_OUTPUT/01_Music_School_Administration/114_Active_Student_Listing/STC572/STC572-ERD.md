# STC572 — Active Student Listing
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
        string Status
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    SCHOOL-MASTER ||--o{ STUDENT-MASTER : "has active"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Active students listed in the report |
| School Master | School owning the student records |

---

### Relationships

- A School has multiple active Students.
- The report lists only students with active status.

---

### Critical Findings

- Batch-only program; no interactive screen.
- Active status definition (field/value) not confirmed from staged source.
