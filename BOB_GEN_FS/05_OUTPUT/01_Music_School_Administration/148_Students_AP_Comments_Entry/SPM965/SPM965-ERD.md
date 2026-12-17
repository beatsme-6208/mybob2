# SPM965 — Students AP Comments Entry
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    SCHOOL-AP-RECORD {
        string APRecordID PK
        string StudentNumber FK
        decimal APAmount
        string Status
    }
    AP-COMMENT {
        string CommentID PK
        string StudentNumber FK
        string CommentText
        date CommentDate
        string EnteredBy
    }

    STUDENT-MASTER ||--o{ SCHOOL-AP-RECORD : "has"
    STUDENT-MASTER ||--o{ AP-COMMENT : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student with AP record |
| School AP Record | AP obligation associated with the student |
| AP Comment | Comments entered against the AP record |

---

### Relationships

- A Student has AP Records and AP Comments.
- Comments are linked to the student's AP obligations.

---

### Critical Findings

- STUDN parameter identifies the student.
- Created by TeeCH; companion to SPM671 (AP Enquiry).
