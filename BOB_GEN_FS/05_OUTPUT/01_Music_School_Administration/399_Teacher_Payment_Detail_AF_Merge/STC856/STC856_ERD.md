# ERD — STC856 Teacher Payment Detail AF Merge

**Module:** STC856  
**Menu Title:** Teacher Payment Detail A/F Merge  
**Menu Number:** S399  
**Last Updated:** 2026-12-17  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PrintPrompt_STC856 {
        string PAYROLL_YM
    }

    PrintJob_STC562JQ {
        string JOB_NAME
        string PAYROLL_YM
    }

    PrintPrompt_STC856 ||--o| PrintJob_STC562JQ : "submits on valid input"
```

---

## Entity Descriptions

### PrintPrompt_STC856
Captures the user's input parameter on the SCRN1 prompt screen. Only the Payroll Year/Month is entered; it is passed to the batch print job upon submission.

| Attribute | Description |
|-----------|-------------|
| PAYROLL_YM | Six-digit payroll period (YYYYMM) entered by the user |

---

### PrintJob_STC562JQ
Represents the submitted background print job. Created when the user presses F7 and the future-month check passes.

| Attribute | Description |
|-----------|-------------|
| JOB_NAME | Submitted job name (STC562JQ) |
| PAYROLL_YM | Target payroll period (character form PYYMMC) |

---

## Process Flow Diagram

```mermaid
flowchart TD
    A([Start: User Opens STC856]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Display SCRN1\nPrint Teacher Payment Details]
    C --> D{User Action}
    D -->|F1 Return| Z2([Exit to Menu])
    D -->|F7 Accept| E[Validate PYYMM — not future month]
    E -->|Future| F[Error 01 — Return to SCRN1]
    F --> C
    E -->|Not Future| G[Submit STC562JQ]
    G --> H[MSGJOBQ Notify User]
    H --> Z3([Return to Menu])
```

---

## Call Hierarchy Diagram

```mermaid
flowchart LR
    STC856CL --> SGM580
    STC856CL --> STC856
    STC856CL --> MENU16
    STC856CL --> SBMJOB_STC562JQ[SBMJOB → STC562JQ]
    STC856CL --> MSGJOBQ
```

---

## Component Graph

```mermaid
graph TD
    UI[SCRN1 Print Prompt\nSTC856FM]
    CL[CL Controller\nSTC856CL]
    RPG[RPG Interactive\nSTC856]
    AUTH[Authority Check\nSGM580]
    MENUV[Menu Validation\nMENU16]
    BATCH[Print Job\nSTC562JQ]
    NOTIFY[Job Notification\nMSGJOBQ]

    CL --> AUTH
    CL --> RPG
    CL --> MENUV
    RPG --> UI
    CL --> BATCH
    CL --> NOTIFY
```
