# Class Master Maintenance
## Entity Relationship Diagram

**Module:** Class Master Maintenance
**Primary Program:** SGM600CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    CLASS_MASTER {
        decimal SCLNUM PK "Class Number (8,0)"
        char SCLSTS "Class Status (1A) - A=Active"
        decimal SCLCRU "Course Unit Number (8,0)"
        decimal SCLTNO "Teacher Number (8,0)"
        decimal SCLSTR "Store/School Number (3,0)"
        decimal SCLSDT "Schedule Start Date (8,0)"
        decimal SCLMAX "Maximum Class Size (3,0)"
        decimal SCLCNT "Current Student Count (3,0)"
    }
    COURSE_UNIT {
        decimal SCUNUM PK "Course Unit Number (8,0)"
        char SCUCDE "Course Unit Code (8A)"
        decimal SCUMAX "Course Unit Max Size (3,0)"
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        decimal SGANUM PK "Course Unit Number (8,0)"
        decimal SGAMIN "Minimum Age (5,2)"
        decimal SGAMAX "Maximum Age (5,2)"
    }
    COURSE_UNIT_FEE {
        decimal SCFCRU PK "Course Unit Number (8,0)"
        decimal SCFSTR PK "Store Number (3,0)"
        decimal SCFSDT PK "Start Date (8,0)"
        decimal SCFFEE "Course Fee (11,2)"
    }
    CLASS_SCHEDULE_WORK_FILE {
        char WMBR PK "Member Name (8A)"
        decimal WCLNUM "Class Number (8,0)"
        decimal WSCHED "Schedule Details"
    }
    TEACHER_MASTER {
        decimal STCTNO PK "Teacher Number (8,0)"
        char STCNAM "Teacher Name (40A)"
    }
    CLASS_MASTER ||--|| COURSE_UNIT : "is an instance of"
    CLASS_MASTER ||--|| TEACHER_MASTER : "taught by"
    COURSE_UNIT ||--o| COURSE_UNIT_ADDITIONAL_INFO : "has age limits"
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fees"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE_WORK_FILE : "schedule via work file"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Class Master | SGMCLS (or SGMCCT variant) | Class Number | Central entity; status 'A' = active |
| Course Unit | SGMCCT | Course Unit Number | Defines the course this class teaches |
| Course Unit Additional Info | SGMCCA | Course Unit Number | Age range for eligibility |
| Course Unit Fee | SGMCUF | Course Unit + Store + Date | Fee structure |
| Teacher Master | STCMST | Teacher Number | Teaching resource assignment |
| Student Work File | WRKSST | Multi-member | Passes student data to batch |
| Schedule Work File | WRKSCH | Multi-member | Passes schedule data to batch |
| Screen Header Control | MENUCTL | Record 1 | School name |

---

## AS/400 Files Downloaded This Session
**None.**
