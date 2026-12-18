# ERD — STC622 Teacher Payroll Report By All Courses

**Program:** STC622  
**Menu S No:** 390  
**Module Title:** Teacher Payroll by All Courses Report  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name/Centre"
    }
    STC622JQ_BatchJob {
        char PYYMMC PK "Payroll Yr/Mth (char)"
    }
    MenuControl_MENUCTL ||--o{ STC622JQ_BatchJob : "screen header source"
```

> **Note:** STC622 is a minimal print-prompt. Only MENUCTL is opened for the screen header. All payroll course data is processed by the batch program STC622JQ.

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    SCRN1 -->|PYYMM| CL_Controller
    CL_Controller -->|MENU16 key 8228| JobQueue
    CL_Controller -->|PYYMMC| STC622JQ_Batch
    STC622JQ_Batch -->|Report output| PrintQueue
```
