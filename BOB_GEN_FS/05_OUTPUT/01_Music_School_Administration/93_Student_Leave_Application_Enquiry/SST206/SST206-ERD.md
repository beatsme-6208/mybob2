# Student Leave Application Enquiry
## Entity Relationship Diagram

**Module:** Student Leave Application Enquiry
**Primary Program:** SST206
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
    SCHOOL_USER_ALLOCATION {
        string UserNumber PK
        string SchoolNumber FK
    }
    USER_PROFILE {
        string UserID PK
        string UserNumber
    }
    SCREEN_CONTROL {
        string RecordKey PK
        string SystemName
    }

    STUDENT_LEAVE_DETAIL }o--|| STUDENT_MASTER : "applies to"
    STUDENT_LEAVE_DETAIL }o--|| STORE_REFERENCE : "for school"
    SCHOOL_USER_ALLOCATION }o--|| STORE_REFERENCE : "school access"
    USER_PROFILE ||--o| SCHOOL_USER_ALLOCATION : "determines school"
    SCREEN_CONTROL ||--o{ STUDENT_LEAVE_DETAIL : "header context"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail | SSTLVDL1 | Read | Leave records keyed by school and leave date |
| Student Master Index | SSTMSX | Read | Student name resolution |
| Store Reference | TBLSTR | Read | School name resolution |
| School-User Allocation | SCHUALL1 | Read | Maps user to their default school |
| User Profile | MENUPRF | Read | Provides user ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Read-only enquiry | No create, update, or delete |
| School 150 all-schools view | DSC,1 description used as school name for EDU head office user |
| SSTLVDL1 keyed by school + date | Enables efficient date range filtering |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
