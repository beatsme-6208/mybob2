# ARR093 - Cashier Drawers Currently Open
## Entity Relationship Diagram

**System:** Finance Application Systems
**Module:** Cashier Drawers Currently Open
**Program:** ARR093
**Document Version:** 1.0
**Generated:** December 2026

---

## Entities and Relationships

```mermaid
erDiagram
    CASHIER_MASTER {
        number CashierNumber PK "Unique cashier identifier"
        string CashierName "Cashier full name"
        string SupervisorLevel "S-Supervisor, M-Manager, blank-Cashier"
    }

    CASHIER_DETAIL {
        number CashierNumber FK "Links to Cashier Master"
        string DrawerStatus "O-Open, C-Closed"
        number DrawerNumber "Physical drawer number"
        string TransactionType "Type of drawer transaction"
        number StoreNumber "Store where drawer is located"
        date OpenDate "Date the drawer was opened"
        string OpenTime "Time the drawer was opened"
        number CashAmount "Current cash amount in drawer"
    }

    MENU_CONTROL {
        number MenuKey PK "Menu record key"
        string CompanyCode "Default company code"
        string ControlCentre "Display title for screen header"
    }

    CASHIER_MASTER ||--o{ CASHIER_DETAIL : "has open drawers"
    MENU_CONTROL ||--o{ CASHIER_DETAIL : "provides display header"
```

---

## Entity Descriptions

| Entity (Business Name) | File Name | Description |
|---|---|---|
| Cashier Master | ARCSHR | Master record of all registered cashiers |
| Cashier Detail | ARDETL | Individual drawer transaction and status records |
| Menu Control | MENUCTL | Session and display control information |

---

## Key Relationships

- One **Cashier Master** may have zero or more **Cashier Detail** records (one per open drawer session).
- Only **Cashier Detail** records with Drawer Status = O (Open) are shown in this module.
- **Menu Control** provides the company header displayed at the top of the screen.

---

*Note: This module is read-only. No records are written or updated by ARR093 itself.*
