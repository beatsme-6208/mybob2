# Business Rules Wiki -- Print GIRO Application Forms

**Program:** SPM750 / SPM750CL
**Module:** School Payment Management
**Menu Title:** Print GIRO Application Forms

---

## Overview

This function allows authorised school payment staff to print GIRO application forms for students. The user selects students from a subfile and the forms are printed per selection via SPM746CL. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- Unauthorised users are denied access immediately.

### BR-02: School-Scoped Printing
- The school number (INNBR) from authorisation is passed to SPM750.
- Only GIRO applications belonging to the user's authorised school are displayed and printable.

### BR-03: Interactive Subfile Selection
- SPM750 displays GIRO application records in a subfile format.
- For each selected record, SPM746CL is called to print the GIRO application form.
- No batch job is submitted from the CLP.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM750 | Interactive GIRO application form selection subfile |
| SPM746CL | Prints individual GIRO application form per selection |
