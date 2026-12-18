# ERD — STC578 Payroll Not Downloaded Listing

**Program:** STC578  
**Menu S No:** 389  
**Module Title:** Payroll Not Downloaded Listing  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name/Centre"
    }
    STC577_BatchJob {
        char PYYMMC PK "Payroll Yr/Mth (char)"
    }
    MenuControl_MENUCTL ||--o{ STC577_BatchJob : "screen header source"
```

> **Note:** STC578 is a minimal print-prompt. Only MENUCTL is opened for the screen header. All payroll data is processed by the batch program STC577.

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    SCRN1 -->|PYYMM| CL_Controller
    CL_Controller -->|MENU16 key 8228| JobQueue
    CL_Controller -->|PYYMMC| STC577_Batch
    STC577_Batch -->|Report output| PrintQueue
```
