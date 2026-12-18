# ERD — STC736 Teacher Commission Payout Printing

**Module:** STC736  
**Menu Title:** Teacher Commission Payout Printing  
**Menu Number:** S397  
**Last Updated:** 2026-12-17  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    UserProfile_SCHUALL1 {
        string USER_ID PK
        string DEFAULT_SCHOOL
    }

    SchoolStore_TBLSTR {
        string SCHOOL_CODE PK
        string SCHOOL_NAME
        string SCHOOL_TYPE
    }

    TeacherPayroll_STCLPRL1 {
        string SCHOOL_CODE PK
        string PAYROLL_YM PK
        string STATUS
        decimal TOTAL_AMOUNT
    }

    PrintJob_STC737JQ {
        string JOB_NAME
        string PAYROLL_YM
        string SCHOOL_CODE
        string INSTALL_NBR
    }

    UserProfile_SCHUALL1 ||--o{ SchoolStore_TBLSTR : "default school"
    SchoolStore_TBLSTR ||--o{ TeacherPayroll_STCLPRL1 : "has payroll records"
    TeacherPayroll_STCLPRL1 ||--o| PrintJob_STC737JQ : "triggers print on status C"
```

---

## Entity Descriptions

### UserProfile_SCHUALL1
Stores the user's default school assignment. Used on screen entry to pre-populate the School/Store field.

| Attribute | Description |
|-----------|-------------|
| USER_ID | Logged-in user identifier (PK) |
| DEFAULT_SCHOOL | Default school code for this user |

---

### SchoolStore_TBLSTR
School and store master table. Used to validate that the entered school code exists in the system.

| Attribute | Description |
|-----------|-------------|
| SCHOOL_CODE | Unique school or store code (PK) |
| SCHOOL_NAME | Display name of the school |
| SCHOOL_TYPE | Type classification (school / store) |

---

### TeacherPayroll_STCLPRL1
Teacher payroll file. The system scans this file to confirm that HR has completed payroll processing (status = `C`) for the selected school and payroll period before allowing the print job to be submitted.

| Attribute | Description |
|-----------|-------------|
| SCHOOL_CODE | School code (PK, composite) |
| PAYROLL_YM | Payroll Year/Month in YYYYMM format (PK, composite) |
| STATUS | Payroll status — `C` = Confirmed/Completed |
| TOTAL_AMOUNT | Total payroll amount for the period |

---

### PrintJob_STC737JQ
Represents the submitted background print job. Created when the user presses F7 and all validations pass. STC737 is submitted as job STC737JQ.

| Attribute | Description |
|-----------|-------------|
| JOB_NAME | Submitted job name (STC737JQ) |
| PAYROLL_YM | Target payroll period |
| SCHOOL_CODE | Target school or store code |
| INSTALL_NBR | Installation number parameter |

---

## Process Flow Diagram

```mermaid
flowchart TD
    A([Start: User Opens STC736]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Display SCRN1\nPre-fill school from SCHUALL1]
    C --> D{User Action}
    D -->|F1 Return| Z2([Exit to Menu])
    D -->|F2 Search| E[SGM526 School Lookup]
    E --> C
    D -->|F7 Accept| F[Validate PYYMM]
    F -->|Blank/Future/Invalid| G[Show Error — Return to SCRN1]
    G --> C
    F -->|Valid| H[Validate School Not Blank]
    H -->|Blank| G
    H -->|Not Blank| I[Validate School in TBLSTR]
    I -->|Not Found| G
    I -->|Found| J[SGM527 School Authority Check]
    J -->|Not Authorised| G
    J -->|Authorised| K[Scan STCLPRL1 for Status C]
    K -->|Not Found| G2[Error 08: HR not processed]
    G2 --> C
    K -->|Found| L[Submit STC737JQ]
    L --> M[MSGJOBQ Notify User]
    M --> Z3([Return to Menu])
```

---

## Call Hierarchy Diagram

```mermaid
flowchart LR
    STC736CL --> SGM580
    STC736CL --> STC736
    STC736CL --> MENU16
    STC736 --> SCHUALL1[(SCHUALL1)]
    STC736 --> SGM526
    STC736 --> SGM527
    STC736 --> TBLSTR[(TBLSTR)]
    STC736 --> STCLPRL1[(STCLPRL1)]
    STC736CL --> SBMJOB_STC737JQ[SBMJOB → STC737JQ]
    STC736CL --> MSGJOBQ
```

---

## Component Graph

```mermaid
graph TD
    UI[SCRN1 Print Prompt\nSTC736FM]
    CL[CL Controller\nSTC736CL]
    RPG[RPG Interactive\nSTC736]
    AUTH[Authority Check\nSGM580]
    MENUV[Menu Validation\nMENU16]
    SCHOOL[School Lookup\nSGM526]
    SCHOOLAUTH[School Authority\nSGM527]
    SCHOOLMAST[(School Master\nTBLSTR)]
    USRDEF[(User Default School\nSCHUALL1)]
    PAYROLL[(Teacher Payroll\nSTCLPRL1)]
    BATCH[Print Job\nSTC737JQ]
    NOTIFY[Job Notification\nMSGJOBQ]

    CL --> AUTH
    CL --> RPG
    CL --> MENUV
    RPG --> UI
    RPG --> USRDEF
    RPG --> SCHOOL
    RPG --> SCHOOLAUTH
    RPG --> SCHOOLMAST
    RPG --> PAYROLL
    CL --> BATCH
    CL --> NOTIFY
```
