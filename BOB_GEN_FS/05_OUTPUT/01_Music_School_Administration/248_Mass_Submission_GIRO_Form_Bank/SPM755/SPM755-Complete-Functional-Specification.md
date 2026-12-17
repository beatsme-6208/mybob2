# Complete Functional Specification -- Mass Submission of GIRO Forms to Bank

**Program:** SPM755 / SPM755CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Mass Submission of GIRO Forms to Bank function allows authorised school payment staff to submit all pending GIRO applications for a school to the bank in one operation. The function requires authorisation and is fully interactive.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM755CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Launch interactive mass submission via SPM755 with school number]
    D --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM755CL | CLP | Entry point; handles authorisation and launches submission |
| SGM580 | RPG | User authorisation validation |
| SPM755 | RPG | Interactive mass GIRO submission program |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5,0 | School number (from authorisation, passed to SPM755) |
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

- After successful authorisation, control passes entirely to SPM755 with the school number.
- SPM755 provides interactive review and confirmation of the mass GIRO submission.
- Only GIRO applications in the waiting account for the user's school are included.
- No batch job is submitted from the CLP.
