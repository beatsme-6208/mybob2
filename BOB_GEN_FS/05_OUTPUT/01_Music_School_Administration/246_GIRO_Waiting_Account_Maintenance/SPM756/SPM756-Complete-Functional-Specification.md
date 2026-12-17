# Complete Functional Specification -- GIRO Waiting Account Maintenance

**Program:** SPM756 / SPM756CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The GIRO Waiting Account Maintenance function provides interactive access to GIRO waiting account records — student GIRO applications that are pending bank submission. No authorisation check is performed.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM756CL] --> B[Launch interactive maintenance via SPM756]
    B --> Z[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM756CL | CLP | Entry point; initialises parameters and launches maintenance |
| SPM756 | RPG | Interactive GIRO waiting account maintenance |

---

## 4. Parameters and Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| YTNUMB | Decimal 8,0 | 0 | Student transaction number |
| YWBNUM | Decimal 8,0 | 0 | Waiting bank number |
| YSRC | Decimal 2,0 | 0 | Source code |
| YFLG | Character 1 | blank | Flag |
| YSTS | Character 1 | blank | Status |

All parameters are initialised to default values by the CLP, allowing SPM756 to open in a general browse mode.

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Processing

- Control passes entirely to SPM756 with default parameter values.
- SPM756 provides interactive maintenance of GIRO waiting account records.
- No batch job is submitted; all operations are synchronous and interactive.
