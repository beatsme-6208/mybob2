# Waiting List Maintenance
## Entity Relationship Diagram

**Module:** Waiting List Maintenance
**Primary Program:** SST989
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    WAITING_LIST {
        decimal SWTRNM PK "School Number (3,0)"
        decimal SWMSCD PK "Created Date YYYYMMDD (8,0)"
        decimal SWMSCH PK "Created Time HHMMSS (6,0)"
        decimal SWMSCM "Created By User Number (5,0)"
        char SWFNAM "First Name (20A)"
        char SWLNAM "Last Name (20A)"
        char SWONAM "Other Name (20A)"
        decimal SWBDAT "Date of Birth YYYYMMDD (8,0)"
        decimal SWNUMB "Student Number (8,0)"
        char SWCNAM "Contact Name (30A)"
        char SWSHPN "Contact Handphone (15A)"
        char SWEMIL "Email Address (60A)"
        char SWGCNM "Course Code Short Name (8A)"
        char SWTRIL "Trial Lesson Flag Y/N (1A)"
        decimal SWCLSN "Class Number (8,0)"
        char SWSRMK "Remarks (40A)"
        decimal SWRMVD "Remove Date YYYYMMDD (8,0)"
        decimal SWMTH1 "Preferred Month 1 YYYYMM (6,0)"
        char SWDAY1 "Preferred Day 1 (1A)"
        decimal SWTIM1 "Preferred Time 1 HHMM (4,0)"
        char SWDAP1 "Preferred AM/PM 1 (2A)"
        decimal SWMSUD "Updated Date YYYYMMDD (8,0)"
        decimal SWMSUH "Updated Time HHMMSS (6,0)"
        decimal SWMSUM "Updated By User Number (5,0)"
    }
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
        char SSLNAM "Last Name (20A)"
        decimal SSBDAT "Date of Birth YYYYMMDD (8,0)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        char SCLSTS "Class Status (1A) - A=Active"
        decimal STRNUM "School Number (3,0)"
        decimal SGUNUM "Course Unit Number (6,0)"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        decimal SGCNUM "Course Code Number (6,0)"
    }
    COURSE_CODE_CONTROL {
        char SGCSNM PK "Course Short Name (8A)"
        char SGCDSC "Course Description (40A)"
        decimal SGCNUM "Course Code Number (6,0)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }
    SCHOOL_USER_ACCESS {
        decimal INNUMB PK "User Number (5,0)"
        char DFSCH PK "Default School Flag (1A)"
        decimal STRNUM "Default Store Number (3,0)"
    }
    MENU_USER_PROFILE {
        char USERID PK "User ID (10A)"
        decimal MENUSR "Internal User Number (5,0)"
    }

    WAITING_LIST }o--o| STUDENT_MASTER : "optionally linked by student number"
    WAITING_LIST }o--|| STORE_REFERENCE : "school"
    WAITING_LIST }o--o| CLASS_MASTER : "optionally linked by preferred class"
    WAITING_LIST }o--o| COURSE_CODE_CONTROL : "optionally linked by course"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "course unit"
    SCHOOL_USER_ACCESS ||--|| STORE_REFERENCE : "default school"
    MENU_USER_PROFILE ||--o{ WAITING_LIST : "created by / updated by"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Waiting List | SSTWLS | School + Created date + Created time | Physical file; written on add |
| Waiting List (logical) | SSTWLSL3 | School number | Logical view used for subfile load and update |
| Student Master | SSTMST | Student Number | Read to validate student number and retrieve DOB |
| Class Master | SGMCLS | Class Number | Validated when class number entered; must be Active |
| Course Unit Master | SGMCCU | Course Unit Number | Linked from class; course code cross-checked |
| Course Code Control | SGMCCTL1 | Course Short Name | Validates course code entered or selected |
| Store Reference | TBLSTR | Store Number | Gets store name for display |
| School User Access | SCHUALL1 | User Number + Default flag | Gets user's default school at startup |
| Menu User Profile | MENUPRF | User ID | Resolves terminal user to internal user number |
| Screen Header Control | MENUCTL | Record 1 | School name for screen header |

---

## Critical Findings

| Finding | Impact |
|---|---|
| No authentication on program entry | Any terminal user can access waiting list data |
| Up to 5 preferred schedule slots per entry | CHKCON subroutine must match any of 5 slots across 14 combination types |
| Remove date filter hides expired entries | Staff must remove filter to see entries removed before the filter date |
| Audit trail (created/updated date+time+user) stored directly in SSTWLS | No separate audit log file |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
