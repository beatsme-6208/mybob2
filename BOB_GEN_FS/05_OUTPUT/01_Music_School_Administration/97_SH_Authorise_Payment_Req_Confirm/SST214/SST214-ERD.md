# SH Authorise Payment Req/Confirm
## Entity Relationship Diagram

**Module:** SH Authorise Payment Req/Confirm
**Primary Program:** SST214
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
        string ReliefPayFlag
        number AuthorisedBy
        date AuthorisedDate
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
    USER_PROFILE ||--o{ STUDENT_LEAVE_DETAIL : "authorised by (via SST215)"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Updated records awaiting SH authorisation |
| Student Master Index | SSTMSX | Read | Student name lookup |
| Store Reference | TBLSTR | Read | School name |
| User Profile | MENUPRF | Read | User ID |
| School-User Allocation | SCHUALL1 | Read | User school |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Amendment 15/09/2026 | Status label changed to 'SH Authorise For Payment Req/Confirm'; if relief pay='N', status set to 'P' instead of 'S' |
| Only status 'U' records shown | SSTLVDL2 status filter 'U' |
| Authorisation via SST215 | SST214 itself does not write to SSTLVD |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
