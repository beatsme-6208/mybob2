# ERD — STC800 Teacher ML/PL/SP Leave Class Pay Listing

**Program:** STC800  
**Menu S No:** 388  
**Module Title:** Teacher ML/PL/SP Leave Class Pay Listing  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name/Centre"
    }

    MenuControl_MENUCTL ||--o{ STC799JQ_BatchJob : "screen header source"

    STC799JQ_BatchJob {
        char PYYMMC PK "Payroll Yr/Mth (char)"
        string SCDDATE "Scheduled Date (optional)"
        string SCDTIME "Scheduled Time (optional)"
    }
```

> **Note:** STC800 is a print-prompt module with no direct database reads beyond MENUCTL. All payroll data is processed by the batch program STC799JQ. MENUCTL is opened to retrieve the school name for the screen header.

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| MenuControl_MENUCTL | MENUCTL | Provides school centre name for screen header |
| STC799JQ_BatchJob | (batch job) | The actual ML/PL/SP leave class pay report; receives PYYMM as parameter |

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    SCRN1 -->|PYYMM| CL_Controller
    SCRN1 -->|Run at Date/Time| CL_Controller
    CL_Controller -->|MENU16 key 8228| JobQueue
    CL_Controller -->|PYYMMC + schedule| STC799JQ
    STC799JQ -->|Report output| PrintQueue
```
