# Cancel Organization Studio Booking

## Entity Relationship Diagram (Business View)

> **Module:** Cancel Organization Studio Booking (SPM083CL / SPM083)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMPAX, SROHDRL1, SRODTL, MENUCTL, INVDAT (all read);
> SPM083FM (display file, not an entity)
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
| ORG_PAYER | SPMPAX | Payer number (8 0) + payer type (1 0, fixed '0' for organization payers) | Organization payer master: existence check; supplies the payer name (SPXNAM) and the organization customer number (SPXAR#) |
| STUDIO_BOOKING_HEADER | SROHDRL1 | Payer number (SETLL/READE key) | One record per organization studio booking: booking number and booking status ('W' = cancellable at this screen) |
| STUDIO_BOOKING_DETAIL | SRODTL | Booking number (SETLL/READE key) | Detail lines of a booking; carries the invoice number that marks a billed booking |
| CANCEL_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted entry handed to SPM084: the internal user number (5 0) and the payer number (8 0) |
| MENU_CONTROL | MENUCTL | Chain key 1 (the staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| SYSTEM_DATE_RECORD | INVDAT | Chain key 1 | System date record OPENed/CHAINed/CLOSEd at start; not a gate; no field consumed by the program |
| USER | (no file access in this program) | n/a | The signed-in user's internal number (INNBR, 5 0) returned by the access check SGM580; entry parameter of the screen program and part of the handoff to SPM084 |

Note: this module writes no master data file: the staged screen program only
chains, sets and reads. The cancellation itself -- whatever it changes -- is
performed by SPM084, which is not staged: Unable to determine from source
code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| CANCEL_REQUEST : "one request per accepted entry"
    USER ||--o{ ORG_PAYER : "the user may cancel bookings for any organization payer"
    ORG_PAYER ||--o{ STUDIO_BOOKING_HEADER : "a payer holds the studio booking headers"
    STUDIO_BOOKING_HEADER ||--o{ STUDIO_BOOKING_DETAIL : "a booking header has its detail lines"
    ORG_PAYER ||--o| CANCEL_REQUEST : "the payer number and name resolve the request"
    MENU_CONTROL ||--o| CANCEL_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| CANCEL_REQUEST : "date record read once at start, not a gate"

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, first key part, chained as the payer number"
        char PAYER_TYPE_PK "1 0, second key part, fixed 0 for organization payers"
        string PAYER_NAME "SPXNAM, shown beside the payer field"
        numeric ORG_CUSTOMER_NO "SPXAR# 9 0, the organization customer number, shown under the payer field"
    }

    STUDIO_BOOKING_HEADER {
        numeric PAYER_NO_PK "chained as the scan key (SETLL / READE by payer number)"
        numeric BOOKING_NO "SRHNU#, the booking number; key of the detail scan"
        char BOOKING_STATUS "SRHSTS 1A, only the W status is cancellable at this screen"
    }

    STUDIO_BOOKING_DETAIL {
        numeric BOOKING_NO_PK "SETLL / READE by the booking number of the header"
        numeric INVOICE_NO "SRDINV, non-zero marks a billed booking (detection only as staged)"
    }

    CANCEL_REQUEST {
        numeric INTERNAL_USER_NO "5 0, from the access check SGM580"
        numeric PAYER_NO "8 0, the payer being cancelled"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR 40A, fills the screen control line"
        string SCREEN_NAME "CTLSCR 78A, fills the screen legend line"
    }

    SYSTEM_DATE_RECORD {
        string CONTENT "definition not staged, no field consumed"
    }

    USER {
        numeric INTERNAL_USER_NO "INNBR 5 0, entry parameter from the controller"
    }
```

## 3. Entity Definitions

### 3.1 ORG_PAYER (SPMPAX)

Physical file SPMPAX, input, externally described, keyed. Chained by the key
list of the payer number (8 0) and the payer type, which is set to the
literal '0' (organization payers). Used in two places: the Cmd 02 payer
search pass (fill the payer name and customer number after the search
program returns) and the validation pass on every keypress -- a miss rejects
the payer ("Payer Number not exist, please check !") and a hit fills the
payer name (SPXNAM) and the payer record's organization customer number
(SPXAR#), displayed under the payer field. Definition Not found (file
definition not staged).

### 3.2 STUDIO_BOOKING_HEADER (SROHDRL1)

Physical file SROHDRL1, input, externally described, keyed. Scanned on every
validation pass: SETLL/READE by the payer number. One record per organization
studio booking. Only headers whose booking status field (SRHSTS) holds 'W'
are considered cancellable at this screen; other statuses are skipped. The
business meaning of the status code 'W' is Unable to determine from source
code (the file definition is not staged). The booking number (SRHNU#) of a
'W' header is the key of the detail scan. Definition Not found.

### 3.3 STUDIO_BOOKING_DETAIL (SRODTL)

Physical file SRODTL, input, externally described, keyed. For each 'W' header
the file is SETLL/READEd by the header's booking number (SRHNU#); detail lines
are read in sequence. Any detail line whose invoice number (SRDINV) is
non-zero marks the booking as already billed. As staged, that detection sets
a flag whose only effect was the now-commented-out rejection (the 23
September 2013 change): the flag has no visible effect as coded. Definition
Not found.

### 3.4 CANCEL_REQUEST (no physical file -- logical parameter set)

The accepted entry handed to the cancellation detail program SPM084, in call
order: the user's internal number (5 0, from the access check) and the payer
number (8 0). The detail program may return a value the screen program tests
('KA' ends the module; any other value clears the payer fields and
re-displays). SPM084 is not staged: what it shows and writes -- including
where the retired billed-booking check now lives -- is Unable to determine
from source code.

### 3.5 MENU_CONTROL (MENUCTL)

Control file CHAINed once at start on the literal key 1 (miss indicator 99
never tested; the F-spec declares the file without a key specification and
the staged definition has no key field). Same-named fields merge into the
display file: CTLCTR (40A) fills the row-1 control line and CTLSCR (78A)
fills the row-21 line. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.6 SYSTEM_DATE_RECORD (INVDAT)

Physical file INVDAT, input, externally described (UC), opened, CHAINed on
the literal key 1 (miss indicator 99 never tested) and closed at start. No
field of the record is consumed by the staged program (a dead read). Not a
gate. Definition Not found.

### 3.7 USER (no file access in this program)

The signed-in user is resolved by the controller's access check (SGM580),
which returns the internal user number (&INNBR, 5 0) passed as the screen
program's entry parameter. The screen program itself performs no user-file
lookup; the internal number is handed to the detail program on accept as the
first parameter of CANCEL_REQUEST. SGM580 is staged in _SUBPROGRAMS; its own
file accesses are outside this module's scope.

## 4. Relationship Descriptions

- USER to CANCEL_REQUEST (one-to-zero-or-one): one request per accepted
  entry by the signed-in user; the request carries the user's internal number
  and the payer number.
- USER to ORG_PAYER (one-to-zero-or-many): the user may cancel bookings for
  any organization payer; the staged screen source performs no per-user
  restriction on the payer (see the Business Rules Wiki, Security section).
- ORG_PAYER to STUDIO_BOOKING_HEADER (one-to-zero-or-many): a payer holds the
  studio booking headers; the eligibility scan walks them by the payer number.
- STUDIO_BOOKING_HEADER to STUDIO_BOOKING_DETAIL (one-to-zero-or-many): a
  booking header has its detail lines, walked by the booking number; a detail
  line's invoice number marks the booking as billed (detection only as
  staged).
- ORG_PAYER to CANCEL_REQUEST (one-to-zero-or-one): the accepted entry
  resolves the payer (existence check) and carries its number to the detail
  program.
- MENU_CONTROL to CANCEL_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.
- SYSTEM_DATE_RECORD to CANCEL_REQUEST (one-to-zero-or-one): the date record
  is read once at start of every run (not a gate, no field consumed).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs, SETLLs and READs; no UPDATE, INSERT or DELETE appears anywhere in
  the staged source. The cancellation itself is performed by SPM084 (not
  staged).
- The eligibility decision is derived, not stored: on every keypress the
  program re-walks the payer's booking headers (status 'W') and their detail
  lines (invoice number), so the screen always reflects the current file
  state at the moment of accept.
- The handoff is deliberately thin: only the internal user number and the
  payer number cross the program boundary; the detail program re-reads
  everything else (Unable to determine from source code -- SPM084 not staged).
- The retired billed-booking rejection (23 September 2013) left the
  invoice-number detection in place at this screen but removed its effect;
  the check is expected to live in SPM084.
- The menu control and system date record reads are not gates: both miss
  indicators are never tested, so a miss in either file does not stop the
  run.

## 6. Known Gaps and Migration Notes

- File definitions SPMPAX, SROHDRL1 and SRODTL are not staged: field lists
  beyond the names referenced by this program (SPXNAM, SPXAR#, SRHSTS,
  SRHNU#, SRDINV) and the full key structures are Unable to determine from
  source code; the business meaning of the booking status code 'W' is Unable
  to determine from source code.
- SPM084 (the cancellation detail screen) and SPM064 (the payer search) are
  not staged: the cancellation itself and the payer search cannot be
  documented; in particular, where the billed-booking check now lives after
  the 23 September 2013 change is Unable to determine from source code.
- The INVDAT definition is not staged; its record content is unknown and no
  field is consumed by this program.
- Migration to a relational schema would model ORG_PAYER as a payer table
  (payer number, payer type, name, linked customer number),
  STUDIO_BOOKING_HEADER as a booking table keyed by payer, and
  STUDIO_BOOKING_DETAIL as a line table keyed by the booking number; the
  eligibility scan becomes a join on payer number and status.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking); Business View v2 standard |
