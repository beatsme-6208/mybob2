# Complete Functional Specification -- Confirm Student GIRO Class Payment

**Program:** SPM536 / SPM536CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Confirm Student GIRO Class Payment function enables authorised school payment staff to confirm that a student's GIRO account is linked to and active for class fee deductions.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM536CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Launch interactive confirmation via SPM536 with school number]
    D --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM536CL | CLP | Entry point; handles authorisation and launches confirmation |
| SGM580 | RPG | User authorisation validation |
| SPM536 | RPG | Interactive GIRO class payment confirmation |

---

## 4. Authorisation

- Entry program: SGM580 | Module: SCH | Minimum access level: 1
