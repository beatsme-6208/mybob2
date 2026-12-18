# ERD — STC583 Teacher Adjustment Confirm/Unconfirm Listing

**Module:** STC583  
**Menu Title:** Teacher Adj Conf/Unconf Listing  
**Menu Number:** S398  
**Last Updated:** 2026-12-17  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PrintPrompt_STC583 {
        string PAYROLL_YM
        string STATUS
    }

    PrintJob_STC540 {
        string JOB_NAME
        string PAYROLL_YM
        string STATUS
    }

    PrintPrompt_STC583 ||--o| PrintJob_STC540 : "submits on valid input"
```

---

## Entity Descriptions

### PrintPrompt_STC583
Captures the user's input parameters on the SCRN1 prompt screen. These are passed to the batch print job upon submission.

| Attribute | Description |
|-----------|-------------|
| PAYROLL_YM | Six-digit payroll period (YYYYMM) entered by the user |
| STATUS | Adjustment listing type: `C` = Confirm, `U` = Unconfirm |

---

### PrintJob_STC540
Represents the submitted background print job. Created when the user presses F7 and all validations pass. STC584 is submitted as job STC540.

| Attribute | Description |
|-----------|-------------|
| JOB_NAME | Submitted job name (STC540) |
| PAYROLL_YM | Target payroll period (character form PYYMMC) |
| STATUS | Adjustment status filter (C or U) |

---

## Process Flow Diagram

```mermaid
flowchart TD
    A([Start: User Opens STC583]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Display SCRN1]
    C --> D{User Action}
    D -->|F1 Return| Z2([Exit to Menu])
    D -->|F7 Accept| E[Validate PYYMM — not future]
    E -->|Future| F[Error 01 — Return to SCRN1]
    F --> C
    E -->|Valid| G[Validate PYYMM — not blank]
    G -->|Blank| H[Error 03 — Return to SCRN1]
    H --> C
    G -->|Not Blank| I[Validate PYYMM format]
    I -->|Invalid| J[Error 02 — Return to SCRN1]
    J --> C
    I -->|Valid| K[Validate STS not blank]
    K -->|Blank| L[Error 04 — Return to SCRN1]
    L --> C
    K -->|Not Blank| M[Validate STS is C or U]
    M -->|Invalid| N[Error 05 — Return to SCRN1]
    N --> C
    M -->|Valid| O[Submit STC584 as STC540]
    O --> P[MSGJOBQ Notify User]
    P --> Z3([Return to Menu])
```

---

## Call Hierarchy Diagram

```mermaid
flowchart LR
    STC583CL --> SGM580
    STC583CL --> STC583
    STC583CL --> MENU16
    STC583CL --> DAT507
    STC583CL --> DAT508
    STC583CL --> SGM525
    STC583CL --> DAT506
    STC583CL --> SBMJOB_STC540[SBMJOB STC584 as STC540]
    STC583CL --> MSGJOBQ
```

---

## Component Graph

```mermaid
graph TD
    UI[SCRN1 Print Prompt\nSTC583FM]
    CL[CL Controller\nSTC583CL]
    RPG[RPG Interactive\nSTC583]
    AUTH[Authority Check\nSGM580]
    MENUV[Menu Validation\nMENU16]
    DATEUTIL[Date Utilities\nDAT507 / DAT508 / DAT506]
    SESSION[Session Params\nSGM525]
    BATCH[Print Job STC584\nas Job STC540]
    NOTIFY[Job Notification\nMSGJOBQ]

    CL --> AUTH
    CL --> RPG
    CL --> MENUV
    CL --> DATEUTIL
    CL --> SESSION
    RPG --> UI
    CL --> BATCH
    CL --> NOTIFY
```
