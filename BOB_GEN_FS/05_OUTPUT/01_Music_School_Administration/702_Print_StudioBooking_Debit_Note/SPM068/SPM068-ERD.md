# Print StudioBooking Debit Note
## Entity Relationship Diagram (Business View)
> **Module:** Print StudioBooking Debit Note (SPM068CL / SPM068)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMPAX, SPMIVH (via logical view SPMIVHL1), MENUCTL, INVDAT, SPM068FMC (display), INVMST (display layout reference only)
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
| Payer Master | SPMPAX | Payer Number, Record Type | Payer validation on both the search path and the accept path; source of the displayed payer name and customer number. Not staged -- fields inferred from usage |
| Invoice Header (active view) | SPMIVH, logical view SPMIVHL1 | Payer Number, Record Type, School Number, Invoice Start Date | Active-invoice gate: a payer with an active (status 'A') record cannot proceed. Logical view staged; physical file not staged |
| Menu Control | MENUCTL | Menu item number (key field not in staged extract) | Supplies the screen name shown on the entry screen; chained on the menu item number passed by the controller |
| Validation Table | INVDAT | Keyed (key fields not staged) | Opened, chained and closed at start; purpose: Unable to determine from source code. |
| Payer Entry Screen | SPM068FMC (display file; staged DDS source SPM068FM.DSPF) | Record SCRN1 | The single staged screen: payer number entry, payer name / customer number display, date, time, error message |
| Invoice Master (reference only) | INVMST | Not applicable here | Referenced by the display file layout (REF(*LIBL/INVMST)); not read by the staged RPG |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYER_MASTER {
        numeric PAYER_NUMBER "key part 1, 8 digits"
        char RECORD_TYPE "key part 2, fixed 0 in this module"
        numeric CUSTOMER_NUMBER "organization customer number"
        char PAYER_NAME "payer display name, up to 40 chars"
    }
    INVOICE_HEADER {
        numeric PAYER_NUMBER "key part 1"
        char RECORD_TYPE "key part 2"
        numeric SCHOOL_NUMBER "key part 3"
        date INVOICE_START_DATE "key part 4"
        char INVOICE_STATUS "A = active, only active records visible"
    }
    MENU_CONTROL {
        char SYSTEM_NAME "system name"
        char CENTERED_SYSTEM_NAME "screen heading"
        char SHORT_NAME "short name"
        char SCREEN_NAME "screen name shown on entry screen"
    }
    PAYER_ENTRY_SCREEN {
        numeric PAYER_NUMBER "input, 8 digits"
        char PAYER_NAME "displayed from payer master"
        numeric CUSTOMER_NUMBER "displayed, 9 digits"
        char ERROR_MESSAGE "60 chars, line 20"
        date SYSTEM_DATE "with century"
    }
    PAYER_ENTRY_SCREEN ||--|| PAYER_MASTER : "validates payer against"
    PAYER_MASTER ||--o{ INVOICE_HEADER : "may carry active invoices"
    MENU_CONTROL ||--|| PAYER_ENTRY_SCREEN : "supplies screen name to"
```

## 3. Entity Definitions

### 3.1 Payer Master (SPMPAX)

Not staged. Fields below are inferred from how the staged program uses the record
(customer number and payer name are copied to the screen fields after the lookup).

| Field | Type | Business meaning |
|---|---|---|
| Payer Number (key) | Numeric, 8 digits | Identifies the payer (organization customer) |
| Record Type (key) | Char, 1 | Distinguishes payer record kinds; fixed to '0' in this module |
| Customer Number (SPXAR#) | Numeric | Organization customer number; displayed on the entry screen (9-digit display field) |
| Payer Name (SPXNAM) | Char | Payer display name; shown on the entry screen (up to 40 characters) |

### 3.2 Invoice Header -- active view (SPMIVH via logical view SPMIVHL1)

Logical view staged (SPMIVHL1.lf): base file SPMIVH; keys Payer Number, Record Type,
School Number, Invoice Start Date; selection Invoice Status = 'A' (active invoices only).
Base file definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Payer Number (STNUMB) | Numeric, key part 1 | Payer the invoice belongs to |
| Record Type (STTYPE) | Char, key part 2 | Invoice record kind; '0' in this module |
| School Number (SCLNUM) | Numeric, key part 3 | School the invoice relates to |
| Invoice Start Date (SIHCSD) | Date, key part 4 | Start date of the invoice period |
| Invoice Status (SIHSTS) | Char | 'A' = active; the view exposes active invoices only |

### 3.3 Menu Control (MENUCTL)

Staged extract (MENUCTL.pf, 10 lines -- partial; key field not in the extract).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | Char 40 | System name |
| Centered System Name (CTLCTR) | Char 40 | System name centered |
| Short Name (CTLSHT) | Char 10 | Short name |
| Screen Name (CTLSCR) | Char 78 | Screen name; the entry screen displays this field |
| Fast-Path User 01..05 (CTLUS1..CTLUS5) | Char 10 each | Fast-path user slots (first five shown in staged extract) |

### 3.4 Validation Table (INVDAT)

Not staged. Opened, chained and closed at program start; no visible use of the result in
the staged logic. Fields and purpose: Unable to determine from source code.

### 3.5 Payer Entry Screen (SPM068FMC display file, staged source SPM068FM.DSPF)

Single record format SCRN1, 24 lines x 80 columns; layout references the invoice master
file (REF(*LIBL/INVMST)); message position line 20. The display source declares three
display data structures (DSPSIZ(24 80 *DS3)) but the staged extract contains only the
SCRN1 format.

| Field | Type | Business meaning |
|---|---|---|
| Payer Number (PAYNUM) | Numeric 8, input | Payer entered by the user (yellow, line 8) |
| Payer Name (PAYNAM) | Char 40, output | Payer name displayed from the payer master (line 8) |
| Customer Number (ECUS#) | Numeric 9, output | Organization customer number displayed (line 9) |
| Screen Name (CTLSCR) | Char 78, output | Screen name from the menu control record (line 21) |
| Error Message (ERROR) | Char 60, output | Validation messages in red at line 20 |
| System Date (SCDATE) | Numeric 8, output | Current system date with century, DD/MM/YYYY style (line 1) |
| Screen Time (TIME) | Char 6, output | On-screen clock, refreshed every 60 seconds (line 2) |

Command keys on the screen: Cmd 01 = Return (ends the session), Cmd 02 = Payer Search
(opens SPM064), Cmd 07 = Accept; plus roll-up/roll-down, keep and blink support.

### 3.6 Invoice Master (INVMST) -- reference only

Referenced by the display file layout (REF(*LIBL/INVMST)). Not staged; not read directly
by the staged RPG. Role in this module: layout reference only.

## 4. Relationship Descriptions

- Payer Entry Screen to Payer Master (1:1 lookup): the entered payer number with record
  type '0' is looked up in the payer master on both the search path and the accept path.
  As staged, the found/not-found handling is inverted relative to the error message text
  (see BR-007); document the relationship as a simple keyed lookup.
- Payer Master to Invoice Header (1:many): one payer can carry many invoice-header
  records; the active view (SPMIVHL1) exposes only records with status 'A'. The module
  uses the existence of any such record for the payer (type '0') as a blocking condition.
- Menu Control to Payer Entry Screen (1:1): the menu item number passed by the controller
  keys the menu control record; the screen displays its screen name.
- Validation Table (INVDAT): isolated in this module -- chained once at start with no
  visible result use; relationship to other entities: Unable to determine from source
  code.

## 5. Key Design Notes

1. The module is a two-stage interactive flow: a payer-gate screen (staged) followed by
   the actual debit note screen (SPM069, not staged). The data model of this document
   therefore covers only the gate screen.
2. The active-invoice gate relies on a logical view with a hard selection (status 'A'),
   so the module sees only active invoices; the physical invoice-header file may hold
   additional statuses.
3. Record type '0' is hard-coded at start and shared by both lookups; other record types
   are not handled by this module.
4. The display file layout is derived from the invoice master file (REF), which is a
   common pattern in this system family for reusing field positions.
5. The SPM068/SPM073 twin relationship (identical file size, 93 differing bytes) means
   the payer-gate logic in this module should be re-verified before any data-model or
   code migration is based on it.

## 6. Known Gaps and Migration Notes

| Gap | Detail |
|---|---|
| SPMPAX not staged | Payer master structure inferred from usage only (payer number, record type, customer number, payer name) |
| SPMIVH physical file not staged | Only the logical view SPMIVHL1 is staged; base-file field list beyond the four keys and status is unknown |
| INVDAT not staged | Start-up lookup purpose and structure: Unable to determine from source code. |
| MENUCTL staged extract is partial | 10 lines only; key field and remaining fields not visible |
| INVMST not staged | Referenced by the display layout only |
| SPM068FMC vs SPM068FM name mismatch | RPG references SPM068FMC; staged DDS source member is SPM068FM; the "C"-suffixed variant is not staged |
| DSPSIZ(24 80 *DS3) | Display source declares three display data structures; the staged extract contains only SCRN1 (SCRN2 appears only in a comment) |

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 11, module S702) |
