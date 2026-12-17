# Update Student Relief Details
## Entity Relationship Diagram

**Module:** Update Student Relief Details
**Primary Program:** SST212
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    STUDENT_LEAVE_DETAIL {
        string ApplicationNumber PK
        string LeaveType
        string StudentNumber FK
        string SchoolNumber FK
        string ClassNumber
        string LessonDay
        date LeaveDate
        string Status
        number ReliefTeacherNumber
        number ReliefPayAmount
        date ReliefDate
        number UpdatedBy
        date UpdatedDate
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string StudentName
    }
    STORE_REFERENCE {
        string StoreNumber PK
        string StoreName
    }
    USER_PROFILE {
        string UserID PK
        string UserNumber
    }

    STUDENT_LEAVE_DETAIL }o--|| STUDENT_MASTER : "applies to"
    STUDENT_LEAVE_DETAIL }o--|| STORE_REFERENCE : "for school"
    USER_PROFILE ||--o{ STUDENT_LEAVE_DETAIL : "updated by (via SST213)"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail L1 | SSTLVDL1 | Read | Approved/Updated records for relief entry |
| Student Master Index | SSTMSX | Read | Student name lookup |
| Store Reference | TBLSTR | Read | School name |
| User Profile | MENUPRF | Read | User ID |
| School-User Allocation | SCHUALL1 | Read | User school |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Status 'A' and 'U' records shown | SSTLVDL1 filtered for Approved and Updated statuses |
| Relief update via SST213 | SST212 itself does not write to SSTLVD; delegates to SST213 |
| Date From auto-populated | From first 'A' or 'U' record for the school if Date From is zero |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
