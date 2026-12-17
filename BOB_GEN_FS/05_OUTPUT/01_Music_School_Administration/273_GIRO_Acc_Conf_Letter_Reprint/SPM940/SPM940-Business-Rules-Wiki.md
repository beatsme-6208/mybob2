# Business Rules Wiki -- GIRO Account Confirmation Letter Re-Print

**Program:** SPM940 / SPM940CL
**Module:** School Payment Management
**Menu Title:** GIRO Account Confirmation Letter Re-Print

---

## Overview

This function allows authorised school payment staff to re-print GIRO account confirmation letters for students. The user selects students from a subfile and confirmation letters are printed per selection via SPM941CL. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.
### BR-02: School-Scoped Printing -- INNBR from auth passed to SPM940. Only records for the user's school shown.
### BR-03: Interactive Subfile -- SPM940 displays GIRO confirmation records. Each selection calls SPM941CL to re-print the letter. No batch job submitted from CLP.

---

## Dependencies

SGM580 (auth), SPM940 (subfile selection), SPM941CL (re-prints individual confirmation letter).
