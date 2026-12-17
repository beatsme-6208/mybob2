# Complete Functional Specification -- GIRO Schedule Date Table

**Program:** SPM500 / SPM500CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The GIRO Schedule Date Table function provides interactive maintenance of the GIRO deduction schedule dates for a school. Authorised staff can manage the dates on which GIRO submissions are sent to the bank.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM500CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Launch interactive maintenance via SPM500 with school number]
    D --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM500CL | CLP | Entry point; handles authorisation and launches maintenance |
| SGM580 | RPG | User authorisation validation |
| SPM500 | RPG | Interactive GIRO schedule date maintenance |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5,0 | School number (from authorisation, passed to SPM500) |
| MINLVL | Decimal | 1,0 | Minimum access level (value 1) |
| CANCOD | Character | 2 | Authorisation result code (OK = authorised) |

---

## 5. Authorisation

- Entry program: SGM580
- Module type: SCH (School)
- Minimum access level: 1
- If CANCOD returns other than 'OK', the program ends immediately.

---

## 6. Processing

- After successful authorisation, control passes entirely to SPM500 with the school number.
- SPM500 provides interactive CRUD operations on the GIRO schedule date table.
- No batch job is submitted; all operations are synchronous and interactive.
