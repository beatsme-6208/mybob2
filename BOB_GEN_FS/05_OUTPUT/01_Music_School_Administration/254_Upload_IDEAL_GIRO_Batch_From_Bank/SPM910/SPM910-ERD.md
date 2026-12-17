# Entity Relationship Diagram -- Upload IDEAL GIRO Batch From Bank

**Program:** SPM910 / SPM910CL
**Module:** School Payment Management

---

## Overview

The Upload IDEAL GIRO Batch From Bank function transfers the bank's GIRO return file from the IFS into the SIBGRT staging table, then processes the results against GIRO payment records.

---

## ERD

```mermaid
erDiagram
    GIRO_RETURN_FILE {
        string file_path PK
        date submission_date
        decimal batch_number
        string file_status
    }
    SIBGRT_STAGING {
        string record_ref PK
        decimal batch_number FK
        string student_number FK
        string return_code
        date value_date
    }
    GIRO_PAYMENT {
        string payment_ref PK
        string student_number FK
        decimal batch_number FK
        string processing_status
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
    }

    GIRO_RETURN_FILE ||--o{ SIBGRT_STAGING : "loaded into"
    SIBGRT_STAGING ||--o{ GIRO_PAYMENT : "updates"
    SYSTEM_OPTION ||--|| GIRO_RETURN_FILE : "provides IFS path"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| GIRO_RETURN_FILE | The bank return file in the IFS, identified by submission date |
| SIBGRT_STAGING | IBM i database table receiving the uploaded return file data |
| GIRO_PAYMENT | GIRO payment records updated after processing the return data |
| SYSTEM_OPTION | MENU16; option 8277 = source path, option 8275 = backup path |
