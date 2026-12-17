# FOC/Discount Student Registration
## Entity Relationship Diagram

**Module:** FOC/Discount Student Registration
**Primary Program:** SST617CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal SSTSNO PK "Student Number (8,0)"
        char SSTNAM "Student Name (40A)"
    }
    REGISTRATION_WORK_FILE {
        char WMBR PK "Member Name (8A) - unique per session"
        decimal WSTUDN "Student Number (8,0)"
        char WCRS "Course Details"
    }
    SYSTEM_OPTIONS {
        decimal OPTNUM PK "Option Code (4,0)"
        char OPTVAL "Option Value (10A)"
    }
    SCREEN_HEADER_CONTROL {
        decimal CTLREC PK "Record 1"
        char CTLCTR "School Name (40A)"
    }
    STUDENT_MASTER ||--o{ REGISTRATION_WORK_FILE : "registered for"
    SYSTEM_OPTIONS ||--o{ REGISTRATION_WORK_FILE : "job queue config"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Registration Work File | WRKSST | Member name (multi-member) | Isolated per session; cleared on completion or cancel |
| Student Master | SSTMST | Student Number | Read during validation |
| System Options | OPTIONS | Option Code 9325 | Provides job queue name for batch submission |
| Screen Header Control | MENUCTL | Record 1 | School name for screen header |

---

## AS/400 Files Downloaded This Session
**None.**
