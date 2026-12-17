# Business Rules Wiki -- Bank Address Detail Maintenance

**Program:** BNK528 / BNK528CL
**Module:** Finance / Banking
**Menu Title:** Bank Address Detail Maintenance
**Written:** 04 Jun 2004
**Source:** BIBASSRC/FASRC

---

## Overview

This function allows authorised bank users to maintain bank address details. Access uses a custom banking authorisation check (BNK500) rather than the standard SGM580 school check. The CLP accepts a FLAG parameter indicating the caller context (AFD or Education).

---

## Business Rules

### BR-01: Custom Banking Authorisation
- Access is controlled by BNK500, not SGM580.
- BNK500 retrieves the user profile and job name, then validates the user as a registered bank user.
- The CMD variable is set by BNK500; only CMD = '7' allows access to the maintenance screen.
- If CMD is not '7', the function exits without displaying the maintenance screen.

### BR-02: FLAG Parameter
- BNK528CL accepts a FLAG parameter (1 character): 'A' = AFD context, 'E' = Education context.
- FLAG is passed through to BNK528 to control display/behaviour context.

### BR-03: Interactive Maintenance
- BNK528 provides an interactive maintenance screen for bank address details.
- No batch job is submitted.

### BR-04: Source Library
- This program is stored in BIBASSRC/FASRC (Finance source file), not SCSRC.

---

## Dependencies

| Component | Role |
|---|---|
| BNK500 | Custom bank user authorisation (CMD='7' required) |
| BNK528 | Interactive bank address detail maintenance screen |
