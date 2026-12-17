# Complete Functional Specification -- Manual Update eDDA GIRO Account

**Program:** SPM890 / SPM890CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Manual Update eDDA GIRO Account function allows authorised school payment staff to manually correct or update eDDA GIRO account records for their school when the automatic upload process cannot be used.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM890CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Launch interactive update via SPM890 with school number]
    D --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM890CL | CLP | Entry point; handles authorisation and launches update |
| SGM580 | RPG | User authorisation validation |
| SPM890 | RPG | Interactive eDDA GIRO account manual update program |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5,0 | School number (from authorisation, passed to SPM890) |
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

- After successful authorisation, control passes entirely to SPM890 with the school number.
- SPM890 provides interactive manual update of eDDA GIRO account records.
- Only records belonging to the user's school are accessible.
- No batch job is submitted; all operations are synchronous and interactive.
