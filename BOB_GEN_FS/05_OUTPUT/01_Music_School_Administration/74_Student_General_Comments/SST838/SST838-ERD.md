# Student General Comments Entry
## Entity Relationship Diagram

**Module:** Student General Comments Entry
**Primary Program:** SST838CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSNAME "Student Name (40A)"
    }
    GENERAL_COMMENTS {
        char CTYPE PK "File Type (6A) = SSTMST"
        decimal STUDN PK "Student Number (8,0)"
        char STYPE PK "Record Type (1A) = 1"
        decimal SGMCDT "Creation Date YYYYMMDD (8,0)"
        decimal SGMCID "Created By User ID (5,0)"
        decimal SGMSTR "Store/School Number (3,0)"
        char SGMCMT "Comment Text (45A)"
    }
    GLOBAL_MEMBERSHIP {
        decimal CIDNUM PK "Member Number (9,0)"
        char EMBSTS "Membership Status (1A)"
    }
    MENU_USER_PROFILE {
        decimal SGMCID PK "User ID (5,0)"
        char MENPRF "User Name (10A)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
        char STSHRT "Store Short Name (8A)"
    }
    SCHOOL_USER_ACCESS {
        decimal INNUMB PK "User Number (5,0)"
        char DFSCH PK "Default School Flag (1A)"
        decimal STRNUM "Default Store Number (3,0)"
    }
    STUDENT_MASTER ||--o{ GENERAL_COMMENTS : "has comments"
    STUDENT_MASTER ||--|| GLOBAL_MEMBERSHIP : "linked by member number"
    GENERAL_COMMENTS }o--|| MENU_USER_PROFILE : "created by"
    GENERAL_COMMENTS }o--|| STORE_REFERENCE : "associated with store"
    SCHOOL_USER_ACCESS ||--|| STORE_REFERENCE : "default school"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| General Comments | SGMCOM | CTYPE + STUDN + STYPE | Partitioned by CTYPE='SSTMST'; STYPE='1' |
| Student Name Cross-Reference | SSTMSX | Student Number | Used to get student name and validate existence |
| Global Membership | ECMMBR | Member Number | Checked for inactive status (EMBSTS='I') |
| Menu User Profile | MENUPRL2 | User ID | Resolves SGMCID to display name (MENPRF) |
| Store Reference | TBLSTR | Store Number | Gets STSHRT for subfile display |
| School User Access | SCHUALL1 | User Number + Default flag | Gets user's default school number |
| Screen Header Control | MENUCTL | Record 1 | School name for screen header |

---

## Critical Findings

| Finding | Impact |
|---|---|
| SGMCOM is a shared file partitioned by CTYPE | Comments for different record types share this file; always filter by CTYPE='SSTMST' |
| Inactive membership check added Dec 2022 | Pre-2022 inactive student records may already have comments |
| Cmd 02 label misleadingly says "VIEW INVOICE DETAIL" | Functionality is subfile reload; label is a copy error |

---

## AS/400 Files Downloaded This Session
**None.**
