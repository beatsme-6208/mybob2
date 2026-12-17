# Student Movement Adjustment
## Entity Relationship Diagram

**Module:** Student Movement Adjustment
**Primary Program:** SST638CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STRNUM "School Number (3,0)"
    }
    MOVEMENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        decimal CLSNUM PK "Class Number (8,0)"
        decimal WMMCSD PK "Created Date (8,0)"
        char MVTYPE "Movement Type (2A)"
    }
    PAYMENT_HEADER {
        decimal INVNUM PK "Invoice Number (8,0)"
        char PYMODE "Payment Mode (2A)"
    }
    ATTENDANCE_RECORD {
        decimal STUDN PK "Student Number (8,0)"
        decimal CLSNUM PK "Class Number (8,0)"
        decimal ATTDAT PK "Attendance Date (8,0)"
    }
    INVOICE_HEADER {
        decimal INVNUM PK "Invoice Number (8,0)"
        decimal STUDN "Student Number (8,0)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }
    SESSION_WORK {
        char MBRNM PK "Session Member Name (8A)"
    }

    STUDENT_MASTER ||--o{ MOVEMENT_MASTER : "has movements"
    STUDENT_MASTER ||--o{ ATTENDANCE_RECORD : "has attendance"
    CLASS_MASTER ||--o{ MOVEMENT_MASTER : "class movements"
    CLASS_MASTER ||--|| STORE_REFERENCE : "belongs to school"
    MOVEMENT_MASTER }o--|| INVOICE_HEADER : "linked invoice"
    INVOICE_HEADER }o--|| PAYMENT_HEADER : "payment"
    MOVEMENT_MASTER ||--o{ SESSION_WORK : "staged in work file"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Master | SSTMST | Student Number | Read to validate student |
| Movement Master | SSTMTM | Student + Class + Date | Student movement records |
| Class Master | SGMCLS | Class Number | Validates class; school association |
| Payment Header | SPMPYH | Invoice Number | Checked for credit card payment mode |
| Attendance Record | ARTENDL6 | Student + Class + Date | Lesson attendance for adjustment calculation |
| Invoice Header | SPMIVHL2 / SPMIVD | Invoice Number | Invoice linked to movement |
| Store Reference | TBLSTR | Store Number | School name for display |
| Session Work | WRKSST / WRKMPY / WRKPAY / WRKSCH / WRKDBT | Session member | Temporary per-transaction work data |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Backend changed from *ST608 to SST995 on 19/06/2021 | Any documentation referencing *ST608 is obsolete |
| MBRGET / ADDMBR / ZAPMBR not confirmed in BIBASSRC | Session work file management may fail if utilities absent |
| Credit card payment block added 28/05/2020 | Pre-2020 credit card adjustments may exist in historical data |
| Lesson computation rules revised 10+ times | Current logic may not match older documented rules |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
