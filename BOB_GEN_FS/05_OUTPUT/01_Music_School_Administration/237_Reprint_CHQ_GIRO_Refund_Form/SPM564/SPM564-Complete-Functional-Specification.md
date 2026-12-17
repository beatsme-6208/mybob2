# Complete Functional Specification -- Re-Print CHQ/GIRO Refund Form

**Program:** SPM564 / SPM564CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Re-Print CHQ/GIRO Refund Form function enables authorised school payment staff to re-print a previously issued cheque or GIRO refund form. The user searches for the refund transaction, reviews the details, selects a printer, and the form is printed. The function loops continuously for multiple re-prints in one session.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM564CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Display refund search screen via SPM201]
    D --> E{Search result}
    E -->|Cancelled| Z2[End]
    E -->|Found| F[Display refund details via SPM564]
    F --> G{User action}
    G -->|KA Exit| Z3[End]
    G -->|Confirm| H[Select printer via SPM739]
    H --> I{Secondary printer selected}
    I -->|Yes| J[Override SPM589IP to secondary printer AFPDS 2 copies]
    I -->|No| K[Override SPM589IP to default AFPDS 2 copies]
    J --> L[Print refund form via SPM589]
    K --> L
    L --> D
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM564CL | CLP | Entry point; handles authorisation, loop, printer override, and program calls |
| SGM580 | RPG | User authorisation validation |
| SPM201 | RPG | Refund transaction search screen |
| SPM564 | RPG | Refund detail display screen |
| SPM739 | RPG | Printer selection dialog |
| SPM589 | RPG | Refund form print program |
| SPM589IP | Print file | Print file overridden for each print run |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| REFTXN | Character | 1 | Transaction type passed to SPM201 (value 'Q') |
| RSTS | Character | 1 | Record status passed to SPM201 (value 'R') |
| REF# | Decimal | 8,0 | Refund reference number returned by SPM201 |
| REFSTR | Decimal | 3,0 | Reference strand (sub-reference) |
| CANCO2 | Character | 2 | Search cancel code (OK = selected, other = cancelled) |
| KEY | Character | 2 | Detail screen exit code (KA = cancel) |
| PRT01 | Character | 10 | Primary printer name |
| PRT02 | Character | 10 | Secondary printer name (blank = use default) |
| PRGNAM | Character | 8 | Print program name passed to SPM739 (value 'SPM589') |
| INNBR | Decimal | 5,0 | School number (from authorisation) |
| INNUMB | Decimal | 5,0 | School number passed to SPM589 |
| MINLVL | Decimal | 1,0 | Minimum access level (value 1) |
| CANCOD | Character | 2 | Authorisation result code (OK = authorised) |

---

## 5. Authorisation

- Entry program: SGM580
- Module type: SCH (School)
- Minimum access level: 1
- If CANCOD returns other than 'OK', the program ends immediately.

---

## 6. Print Override Logic

| Condition | Print Override |
|---|---|
| Secondary printer selected (PRT02 not blank) | OVRPRTF FILE(SPM589IP) DEV(PRT02) DEVTYPE(*AFPDS) UOM(*INCH) OUTQ(PRT02) COPIES(2) |
| No secondary printer (PRT02 blank) | OVRPRTF FILE(SPM589IP) DEVTYPE(*AFPDS) UOM(*INCH) COPIES(2) |

Two copies of the refund form are always printed.

---

## 7. Loop Behaviour

- After each successful print, the program returns to the refund search screen (SCREEN1 label).
- The loop continues indefinitely until the user cancels at the search screen or exits at the detail screen.
- This allows multiple refund forms to be re-printed in a single session without re-entering the function.

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| User not authorised (CANCOD not OK) | Program ends immediately |
| Search cancelled (CANCO2 not OK) | Program ends |
| User exits detail screen (KEY = KA) | Program ends |
