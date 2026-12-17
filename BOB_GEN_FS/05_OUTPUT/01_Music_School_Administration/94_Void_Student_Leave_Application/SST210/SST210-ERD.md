# Void Student Leave Application
## Entity Relationship Diagram

**Module:** Void Student Leave Application
**Primary Program:** SST210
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
    USER_PROFILE ||--o{ STUDENT_LEAVE_DETAIL : "voided by (via SST211)"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail | SSTLVDL2 | Read | Records with status 'W' (Waiting) eligible for void |
| Student Master Index | SSTMSX | Read | Student name lookup for display |
| Store Reference | TBLSTR | Read | School name resolution |
| User Profile | MENUPRF | Read | User ID resolution |
| School-User Allocation | SCHUALL1 | Read | User school assignment |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Only status 'W' records shown | SSTLVDL2 keyed by status + school + date; filter set to 'W' |
| Void action via SST211 | SST210 itself does not write to SSTLVD; delegates to SST211 |
| Enquiry via SST207 | Option 'I' calls SST207 to view leave detail without modifying |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
