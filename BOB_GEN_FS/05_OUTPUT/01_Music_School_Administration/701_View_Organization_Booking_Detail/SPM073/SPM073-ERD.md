# View Organization Booking Detail

## Entity Relationship Diagram (Business View)

> **Module:** View Organization Booking Detail (SPM073CL / SPM073)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMPAX, MENUCTL, INVDAT (all read); SPMIVHL1 (view on
> SPMIVH) referenced only by commented-out code; SPM073FM (display file, not
> an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| ORG_PAYER | SPMPAX | Payer number (8 0; the key field name is Unable to determine from source code -- definition not staged) | Organization payer master: existence check and display refresh; supplies the payer name (SPXNAM) and the linked customer number (SPXAR#) |
| LINKED_CUSTOMER | (no file access in this module) | n/a | The customer number stored on the payer record; displayed on screen and carried through the session, never validated against a customer file here |
| STUDENT_INVOICE_VIEW | SPMIVHL1 (view on SPMIVH) | Disabled code keys it by payer number plus student type; the staged LF key parts are STNUMB/STTYPE/SCLNUM/SIHCSD with select/omit SIHSTS = 'A' | Open-booking check; fully disabled in the staged source -- the file declaration and both check blocks are column-7 comments |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator never tested (not a gate); same-named fields fill the screen control lines |
| SYSTEM_DATE_RECORD | INVDAT | Chain key 1 | System date record opened/chain-referenced/closed at start; not a gate; no field consumed by the program |
| VIEW_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection handed to SPM076: internal user number, payer number |
| USER | (no file access in this program) | n/a | The signed-in user's internal number (INNBR, 5 0) returned by the access check SGM580; entry parameter, forwarded unchanged |

Note: this module writes no master data file: the staged screen program only
chains and reads. The studio booking detail itself is shown by SPM076, which
is not staged: Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| VIEW_REQUEST : "one view request per accepted payer selection"
    ORG_PAYER ||--o| VIEW_REQUEST : "the selected payer identifies the detail view"
    ORG_PAYER ||--o| LINKED_CUSTOMER : "the payer record carries the linked customer number"
    ORG_PAYER ||--o| STUDENT_INVOICE_VIEW : "the disabled open-booking check keyed the view by payer"
    MENU_CONTROL ||--o| VIEW_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| VIEW_REQUEST : "date record read once at start, not a gate"

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, chained by the payer number; definition not staged"
        string PAYER_NAME "SPXNAM, shown beside the payer number"
        numeric LINKED_CUSTOMER_NO "SPXAR# 9 0, shown as the linked customer number"
    }

    LINKED_CUSTOMER {
        numeric CUSTOMER_NO_REF "the SPXAR# value displayed on screen; no customer file access in this module"
    }

    STUDENT_INVOICE_VIEW {
        numeric PAYER_NO "keyed by the payer number in the disabled check; key field name Unable to determine from source code"
        char STUDENT_TYPE "keyed by the student-type constant in the disabled check"
        char INVOICE_STATUS "select/omit: active invoices only, SIHSTS must equal A"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR 40A, fills the screen control line"
        string SCREEN_NAME "CTLSCR 78A, fills the screen legend line"
    }

    SYSTEM_DATE_RECORD {
        string CONTENT "single-record date control file; no field consumed by this module"
    }

    VIEW_REQUEST {
        numeric INTERNAL_USER_NO "5 0, from the controller's access check"
        numeric PAYER_NO "8 0, the selected payer"
    }

    USER {
        numeric INTERNAL_USER_NO "INNBR 5 0, entry parameter from the controller"
    }
```

## 3. Entity Definitions

### 3.1 ORG_PAYER (SPMPAX)

Physical file SPMPAX, input, externally described, keyed (chained by the
payer number, 8 0). Chained by the payer number after the payer search
returns and again on every screen pass (existence check and display
refresh). On a hit the payer name (SPXNAM) fills the screen's payer name
field and the linked customer number (SPXAR#, 9 0) fills the screen's linked
customer number field; on a miss the payer name is cleared and the payer is
rejected ("Payer Number not exist, please check !"). The displayed values
are never trusted from the screen: they are always re-derived from this
file. Definition Not found (file definition not staged); only the two
referenced fields (SPXNAM, SPXAR#) are documented.

### 3.2 LINKED_CUSTOMER (reference only -- no file access)

The customer number stored on the payer record (SPXAR#). This module
displays it and carries the session forward, but it never opens the customer
master itself: the common customer file is not declared in this program.
The customer record's existence, type or contents are therefore not checked
here, and the business meaning of the link beyond "the organization's
customer number" is Unable to determine from source code.

### 3.3 STUDENT_INVOICE_VIEW (SPMIVHL1, view on SPMIVH)

Logical file SPMIVHL1, input, externally described, keyed. A keyed view on
the student invoice header file (SPMIVH), restricted to active invoice
records: the staged LF definition (SPMIVHL1.lf in _SUBPROGRAMS, "Invoice
View By Student/Class/StartDate -- Active invoices only") keys the view on
STNUMB/STTYPE/SCLNUM/SIHCSD with a select/omit condition requiring the
invoice status field (SIHSTS) to equal 'A'. In this module the view is fully
dead: the file declaration (RPG line 11) is a column-7 comment, and both
"Check any O/S" blocks (lines 72-83 and 116-123) that would chain it by the
payer number plus the student-type constant '0' are column-7 comments. The
module does not check whether the payer has anything to view before opening
the detail screen. How the payer number maps onto the LF key parts is
Unable to determine from source code.

### 3.4 MENU_CONTROL (MENUCTL)

Control file CHAINed once at start on the literal key 1 (miss indicator 99
never tested; the F-spec declares the file without a key specification and
the staged definition has no key field). Same-named fields merge into the
display file: CTLCTR (40A) fills the row-1 control line and CTLSCR (78A)
fills the row-21 line. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.5 SYSTEM_DATE_RECORD (INVDAT)

Physical file INVDAT, input, externally described (UC), opened, CHAINed on
the literal key 1 (miss indicator 99 never tested) and closed at start. No
field of the record is consumed by the staged program (a dead read). Not a
gate. Definition staged (INVDAT.pf, staged with the SST930 print module): a
single-record date control file (DATCUR, DATCEN, DATPER, DATWKP, DATWKY,
DATCYR, DATCDY, DATLIT, DATDAY, DATNAM, DATN01-10).

### 3.6 VIEW_REQUEST (no physical file -- logical parameter set)

The accepted selection handed to the booking detail screen program SPM076,
in call order: the user's internal number (5 0) and the payer number (8 0).
Nothing else is passed. The module also tests a shared two-character exit
key code field (KEY3) after the detail screen returns -- 'KA' ends the
module, any other value clears the payer fields and re-displays the
selection screen -- but that field is not among the two handoff parameters;
how the detail screen signals exit is Unable to determine from source code
(SPM076 not staged). SPM076 is not staged: what it shows and writes is
Unable to determine from source code.

### 3.7 USER (no file access in this program)

The signed-in user is resolved by the controller's access check (SGM580),
which returns the internal user number (&INNBR, 5 0) passed as the screen
program's entry parameter INNUMB. The screen program forwards that number
unchanged to the detail screen and performs no user-file lookup and no
further authorization. SGM580 is staged in _SUBPROGRAMS (SGM580.rpg,
SGM580FM.dspf); its own file accesses are outside this module's scope.

## 4. Relationship Descriptions

- USER to VIEW_REQUEST (one-to-zero-or-one): one view request per accepted
  payer selection by the signed-in user; the internal user number is passed
  unchanged from the controller to the detail screen.
- ORG_PAYER to VIEW_REQUEST (one-to-zero-or-one): the selected payer
  identifies the detail view; the payer must exist in the payer master
  before the handoff.
- ORG_PAYER to LINKED_CUSTOMER (one-to-zero-or-one): the payer record
  carries the linked customer number (SPXAR#); it is displayed and carried
  through the session, but no customer file is opened here.
- ORG_PAYER to STUDENT_INVOICE_VIEW (one-to-zero-or-one, disabled): the
  open-booking check would have chained the active-invoice view by the
  payer number plus student type; as staged this relationship is dead code.
- MENU_CONTROL to VIEW_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run; the result is never acted on.
- SYSTEM_DATE_RECORD to VIEW_REQUEST (one-to-zero-or-one): the date record
  is read once at start of every run (not a gate, no field consumed).

## 5. Key Design Notes

- Read-only with respect to all files: the staged screen program only
  CHAINs and reads; no UPDATE, INSERT or DELETE appears anywhere in the
  staged source. The module can never damage master data.
- Single identity path: unlike the sibling entry module (S700), this module
  has only one way in -- the payer number (keyed or via the payer search).
  It is a validation gateway, not a data-entry screen.
- The displayed payer details (payer name, linked customer number) are
  always re-derived from the payer master; screen values are never trusted.
- The open-booking check is dead: the student invoice view is referenced
  only by commented-out code, so the module opens the detail screen for any
  valid payer, including payers with nothing to view.
- The start-up reads (menu control, current date record) are family
  boilerplate: their not-found indicators are never tested.
- Twin-family residue: the same commented-out blocks, dead messages (03/04/05)
  and dead 'TA' key branch appear in the sibling studio booking programs
  (S702 print twin); they are inherited, not module-specific.

## 6. Known Gaps and Migration Notes

- File definition SPMPAX is not staged: the key field name, the full layout
  and any other fields are Unable to determine from source code; only
  SPXNAM (payer name) and SPXAR# (linked customer number, 9 0) are referenced
  by this program.
- SPM076 (the booking detail screen) and SPM064 (the payer search) are not
  staged: the handoff target and the payer search cannot be documented; the
  exit-signal mechanism (the shared key code field KEY3, which is not among
  the two handoff parameters) cannot be proven either.
- SPMIVHL1: the staged LF confirms the active-invoices-only view; the full
  key structure, the field meanings beyond the select/omit condition, and
  the mapping of the disabled code's payer-number key onto the LF key parts
  (STNUMB/STTYPE/SCLNUM/SIHCSD) are Unable to determine from source code.
- INVDAT: definition staged (INVDAT.pf with the SST930 print module) but no
  field is consumed by this module.
- Migration to a relational schema would model ORG_PAYER as a payer table
  linked to the customer table by the linked customer number, VIEW_REQUEST
  as a two-value query parameter (user, payer), and the disabled
  open-booking check as an existence query for active studio bookings of the
  selected payer.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail); Business View v2 standard |
