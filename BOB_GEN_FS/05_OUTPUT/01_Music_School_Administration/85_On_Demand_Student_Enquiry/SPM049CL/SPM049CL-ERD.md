# On Demand Student Enquiry
## Entity Relationship Diagram

**Module:** On Demand Student Enquiry
**Primary Program:** SPM049CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    ON_DEMAND_MOVEMENT {
        decimal STUDN PK "Student Number (8,0)"
        decimal CLSNUM PK "Class Number (8,0)"
        decimal SSMCSD PK "Start Date (8,0)"
        char STATUS "Movement Status (1A)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STRNUM "School Number (3,0)"
    }
    STUDENT_NAME_XREF {
        decimal STUDN PK "Student Number (8,0)"
        char SSNAME "Full Name (40A)"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        char SGUSNM "Course Short Name (8A)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }

    ON_DEMAND_MOVEMENT }o--|| CLASS_MASTER : "in class"
    ON_DEMAND_MOVEMENT }o--|| STUDENT_NAME_XREF : "student"
    CLASS_MASTER }o--|| STORE_REFERENCE : "school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "course unit"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| On Demand Movement | SSTMTF | - | Void/Cancel excluded |
| Class Master (logical) | SGMCLM | Class Number | Class info, school |
| Student Name Xref | SSTMSX | Student Number | Student name |
| Course Unit Master | SGMCCU | Course Unit | Course code |
| Store Reference | TBLSTR | Store Number | School name |
| Screen Header | MENUCTL | Record 1 | School name for header |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| Void/Cancel records excluded (added 29/07/2010) | Pre-2010 data may show those records |
| Called by other programs with pre-populated params | CALFLG controls behaviour |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
