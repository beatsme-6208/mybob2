# Approve Student Leave Application
## Entity Relationship Diagram

**Module:** Approve Student Leave Application
**Primary Program:** SST208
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
        number ApprovedBy
        date ApprovedDate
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
    USER_PROFILE ||--o{ STUDENT_LEAVE_DETAIL : "approved by (via SST209)"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Waiting records displayed for approval |
| Student Master Index | SSTMSX | Read | Student name lookup |
| Store Reference | TBLSTR | Read | School name |
| User Profile | MENUPRF | Read | User ID |
| School-User Allocation | SCHUALL1 | Read | User school |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Only status 'W' records shown | Status filter 'W' applied to SSTLVDL2 |
| Approval action via SST209 | SST208 itself does not update SSTLVD; delegates to SST209 |
| Date From auto-populated | If Date From is zero, earliest 'W' record date used |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
