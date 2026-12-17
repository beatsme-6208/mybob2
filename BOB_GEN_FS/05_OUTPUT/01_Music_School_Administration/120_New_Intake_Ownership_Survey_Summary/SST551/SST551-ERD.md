# SST551 — New Intake Ownership Survey Summary
## Entity Relationship Diagram

---

```mermaid
erDiagram
    NEW-INTAKE-STUDENT {
        string StudentNumber PK
        string StudentName
        string InstrumentClass FK
    }
    INSTRUMENT-CLASS {
        string InstrumentNumber PK
        string ClassName
    }
    SURVEY-RESPONSE {
        string ResponseID PK
        string StudentNumber FK
        string InstrumentOwned
        string OwnershipType
    }
    WORK-FILE {
        string MemberName PK
    }

    INSTRUMENT-CLASS ||--o{ NEW-INTAKE-STUDENT : "has"
    NEW-INTAKE-STUDENT ||--o{ SURVEY-RESPONSE : "provides"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| New Intake Student | Students who are part of the new intake cohort |
| Instrument Class | Class filtered by INNBRC parameter |
| Survey Response | Individual instrument ownership survey answer |
| Work File | MBR output work file member |

---

### Relationships

- Each New Intake Student belongs to an Instrument Class.
- Students provide Survey Responses indicating instrument ownership.
- Summary is filtered by INNBRC and option flags OPT1/OPT2.

---

### Critical Findings

- Batch-only program; no interactive screen.
- OPT1 and OPT2 flags control which ownership categories are included in the summary.
