# SPM049 — On Demand Student Enquiry (Duplicate Menu Reference)
## Entity Relationship Diagram

---

### Note

This module (S108) is a duplicate menu reference to S85 SPM049CL. The entity relationships are identical. Refer to S85 SPM049CL ERD documentation for the complete diagram and entity descriptions.

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    ON-DEMAND-REGISTRATION {
        string RegistrationID PK
        string StudentNumber FK
    }

    STUDENT-MASTER ||--o{ ON-DEMAND-REGISTRATION : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

Refer to S85 SPM049CL ERD documentation for full entity descriptions.

---

### Critical Findings

- S108 is a duplicate menu reference; no functional or structural difference from S85.
