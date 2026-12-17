# Business Rules Wiki -- Manual Update eDDA GIRO Account

**Program:** SPM890 / SPM890CL
**Module:** School Payment Management
**Menu Title:** Manual Update eDDA GIRO Account

---

## Overview

This function allows authorised school payment staff to manually update eDDA (electronic Direct Debit Authorisation) GIRO account records for a school. This is used when the automatic eDDA upload cannot be used and corrections must be made manually.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users.
- The system validates the user against the School Payment Management (SPM) security table using program SGM580 with a minimum access level of 1.
- If the user is not authorised, the function terminates immediately.

### BR-02: School-Scoped Manual Update
- The school number (INNBR) returned by the authorisation check is passed directly to the update program SPM890.
- The manual update operates within the scope of the user's authorised school only.

### BR-03: Interactive Maintenance
- The update program SPM890 provides an interactive screen for manually updating eDDA GIRO account records.
- No batch job is submitted; all processing is interactive.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM890 | Interactive eDDA GIRO account manual update program |
