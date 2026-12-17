# SPM949 — Student Outstanding Comments Entry
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    STUDENT-OUTSTANDING-BALANCE {
        string BalanceID PK
        string StudentNumber FK
        decimal OutstandingAmount
    }
    OUTSTANDING-COMMENT {
        string CommentID PK
        string StudentNumber FK
        string CommentText
        date CommentDate
        string EnteredBy
    }

    STUDENT-MASTER ||--o| STUDENT-OUTSTANDING-BALANCE : "carries"
    STUDENT-MASTER ||--o{ OUTSTANDING-COMMENT : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student with outstanding balance |
| Student Outstanding Balance | The outstanding financial obligation |
| Outstanding Comment | Comments entered against the outstanding record |

---

### Relationships

- A Student with an outstanding balance has associated Comments.
- Multiple comments can exist per student.

---

### Critical Findings

- STUDN parameter identifies the student; direct maintenance of comments.
- Created by TeeCH; no explicit authority check confirmed.
