# Organization Studio Booking Entry

## Entity Relationship Diagram (Business View)

> **Module:** Organization Studio Booking Entry (SPM990CL / SPM990)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** TBLSTR, SCHUAL, SPMPAX, SPMPAXL1 (keyed view PAXL1),
> CUSINF, SPMPAY (declared as '*PMPAY'), MENUCTL, INVDAT (all read);
> SPM990FM (display file, not an entity)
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
| STORE | TBLSTR | STRNUM (3 0) | School/store master: existence check and name fill (short name, description) |
| USER_SCHOOL | SCHUAL | SCHNUM (5 0) + STRNUM (3 0) | One row per user-school pair: access level and default flag; source of the default school and of the per-school authorization |
| ORG_PAYER | SPMPAX | Payer number (8 0; the key field name is Unable to determine from source code -- definition not staged) | Organization payer master: payer name (SPXNAM) and the linked organization customer number (SPXAR#) |
| CUSTOMER | CUSINF | CUCUSN (customer number) | Customer master: customer name (CUNAME) and the type field (CUTOUR, must hold '5' for an organization customer) |
| STUDIO_BOOKING_CUSTOMER | SPMPAXL1 (keyed view PAXL1) | Customer number (chained by the 9-digit customer field) | Customer numbers that already have a studio booking record; the first-time-booking check of the customer path |
| PAYER_MASTER_LEGACY | SPMPAY (declared as '*PMPAY') | SPPNUM (8 0) | Non-YAMAHA payer master; declared in the file specs but referenced only by commented-out code |
| BOOKING_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted entry handed to SPM999: customer number, internal user number, customer name, school short name, school/store number, payer number, payer name, return key |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| SYSTEM_DATE_RECORD | INVDAT | Chain key 1 | System date record OPENed/CHAINed/CLOSEd at start; not a gate; no field consumed by the program |
| USER | (no file access in this program) | n/a | The signed-in user's internal number (INNBR, 5 0) returned by the access check SGM580; entry parameter of the screen program |

Note: this module writes no master data file: the staged screen program only
chains and reads. The studio booking records themselves are created by SPM999,
which is not staged: Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_SCHOOL : "one user has one access row per school"
    USER_SCHOOL }o--|| STORE : "each access row points at a school"
    USER_SCHOOL ||--o| BOOKING_REQUEST : "the default flagged row pre-loads the school"
    STORE ||--o| BOOKING_REQUEST : "the selected school must exist in the store table"
    ORG_PAYER ||--o| BOOKING_REQUEST : "the payer path supplies the payer and the linked customer"
    CUSTOMER ||--o| BOOKING_REQUEST : "the customer path supplies the first-time organization"
    ORG_PAYER ||--|| CUSTOMER : "the payer record carries the linked organization customer number"
    CUSTOMER |o--o| STUDIO_BOOKING_CUSTOMER : "a customer with a studio booking record is rejected on the customer path"
    USER ||--o| BOOKING_REQUEST : "one request per accepted entry"
    MENU_CONTROL ||--o| BOOKING_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| BOOKING_REQUEST : "date record read once at start, not a gate"

    STORE {
        numeric STORE_NO_PK "STRNUM 3 0, chained as the school / store number"
        string SHORT_NAME "STSHRT 8A, shown beside the school field"
        string STORE_NAME "STRNAM, shown as the school description"
    }

    USER_SCHOOL {
        numeric USER_NO_PK "SCHNUM 5 0, first key part, matches the internal user number"
        numeric STORE_NO_PK "STRNUM 3 0, second key part, matches the school field"
        char ACCESS_LEVEL "SCHALN 1 0"
        char DEFAULT_FLAG "SCHDFS, the Y row pre-loads the school at open"
    }

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, chained by the payer number; definition not staged"
        string PAYER_NAME "SPXNAM, shown beside the payer field"
        numeric LINKED_CUSTOMER_NO "SPXAR# 9 0, the organization customer number, shown in the CustomerNumber field"
    }

    CUSTOMER {
        numeric CUSTOMER_NO_PK "CUCUSN, chained by the customer number"
        string CUSTOMER_NAME "CUNAME 44A, shown beside the customer field"
        char CUSTOMER_TYPE "CUTOUR 1A, must hold 5 for an organization customer"
    }

    STUDIO_BOOKING_CUSTOMER {
        numeric CUSTOMER_NO_PK "chained by the customer number; a hit rejects the customer path"
    }

    PAYER_MASTER_LEGACY {
        numeric PAYER_NO_PK "SPPNUM 8 0"
        string PAYER_NAMES "first, middle and last name fields; referenced only by commented-out code"
    }

    BOOKING_REQUEST {
        numeric CUSTOMER_NO "9 0, from the payer link or the customer entry"
        numeric INTERNAL_USER_NO "5 0, from the access check"
        string CUSTOMER_NAME "44A, shown on the detail screen"
        string SCHOOL_SHORT_NAME "8A, from the store table"
        numeric SCHOOL_NO "3 0, the selected school / store"
        numeric PAYER_NO "8 0, zero on the customer path"
        string PAYER_NAME "40A, the customer name on the customer path"
        char RETURN_KEY "2A, KA ends the module, other values re-display"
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

### 3.1 STORE (TBLSTR)

Physical file TBLSTR, input, externally described, keyed by STRNUM (3 0).
Chained by the school/store number at open (after the default-school
resolution, and again inside the DEFSCH subroutine with the result untested)
and on every screen pass. On a hit the short name (STSHRT, 8A) fills the
school name beside the field and the store name (STRNAM) fills the school
description line; on a miss the names are blanked and the school is rejected
("School not valid, please check !"). Definition staged (TBLSTR.pf in
_SUBPROGRAMS, "MMS Store Table").

### 3.2 USER_SCHOOL (SCHUAL)

Physical file SCHUAL, input, externally described, keyed by SCHNUM (5 0) +
STRNUM (3 0) ("User Access Level Control"). Used two ways: at open the file
is SETLL/READEd by the internal user number and the first row flagged as
default (SCHDFS = 'Y') supplies the store number; on every screen pass the
file is CHAINed on the key list (internal user number, store number) and a
miss rejects the school ("You're not authorised for transactions for SCHOOL
specify!"). Fields: SCHNUM (user number, 5 0), STRNUM (store number, 3 0),
SCHALN (access level, 1 0), SCHDFS (default flag, 1A). Definition staged
(SCHUAL.pf in _SUBPROGRAMS).

### 3.3 ORG_PAYER (SPMPAX)

Physical file SPMPAX, input, externally described, keyed (chained by the
payer number, 8 0). On the payer path the file is chained twice with the same
key: the first chain rejects a missing payer ("Payer Number not exist, please
check !") and fills the payer name (SPXNAM); the second chain's miss branch
(the "not Organization Customer" message) is unreachable as staged, because
the first chain already proved the payer exists. On a hit the linked
organization customer number (SPXAR#, 9 0) is copied into the screen's
CustomerNumber field and, on accept, becomes the customer number of the
handoff. The file is also chained after the Cmd 02 payer search to fill the
payer name. Definition Not found (file definition not staged).

### 3.4 CUSTOMER (CUSINF)

Physical file CUSINF, input, externally described, keyed by the customer
number (CUCUSN; "Common Customer Info File"). Chained on the customer path:
a miss rejects the customer (" Customer is not VALID, please check !"); a hit
fills the customer name (CUNAME, 44A) and requires the type field (CUTOUR,
1A) to hold '5', otherwise "This is not Organization Customer, please check
!". Note: the staged definition documents CUTOUR as "Tourist (Y/N)"; the
business meaning of '5' is Unable to determine from source code (the staged
definition may not match the live file). Definition staged (CUSINF.pf in
_SUBPROGRAMS).

### 3.5 STUDIO_BOOKING_CUSTOMER (SPMPAXL1, keyed view PAXL1)

Physical file SPMPAXL1, input, externally described, keyed; a KRENAME F-spec
(RPG line 14) provides the keyed view PAXL1. Chained by the customer number
on the customer path: a hit rejects the customer with " This customer has
record in StudioBooking, key in by Payer!" (the user must key in the payer
number instead); a miss passes. The file holds the customer numbers that
already have a studio booking record; its full layout and key are Unable to
determine from source code (definition not staged).

### 3.6 PAYER_MASTER_LEGACY (SPMPAY, declared as '*PMPAY')

Physical file SPMPAY, input, externally described, keyed by SPPNUM (8 0)
("Non-YAMAHA Payer Master"). Declared in the staged file specs with the
leading character of the file name replaced by '*' (staging artifact:
'*PMPAY'); the only references to it are commented-out lines (the former
payer chain, RPG lines 167-168, and its end marker at line 181) plus one
orphaned factor line (line 182) driven by the display file's roll-up
indicator (never set, no subfile exists). The file is effectively dead in
the staged program. Definition staged (SPMPAY.pf in _SUBPROGRAMS).

### 3.7 BOOKING_REQUEST (no physical file -- logical parameter set)

The accepted entry handed to the studio booking detail program SPM999, in
call order: the customer number (9 0; on the payer path from the payer
record's linked customer number, on the customer path as keyed), the user's
internal number (5 0), the customer name (44A), the school short name (8A),
the school/store number (3 0), the payer number (8 0; zero on the customer
path), the payer name (40A; on the customer path the customer name copied
over), and the return key (2A; 'KA' ends the module, any other value
re-displays the first screen with the fields cleared). SPM999 is not staged:
what it shows and writes is Unable to determine from source code.

### 3.8 MENU_CONTROL (MENUCTL)

Control file CHAINed once at start on the literal key 1 (miss indicator 99
never tested; the F-spec declares the file without a key specification and
the staged definition has no key field). Same-named fields merge into the
display file: CTLCTR (40A) fills the row-1 control line and CTLSCR (78A)
fills the row-21 line. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.9 SYSTEM_DATE_RECORD (INVDAT)

Physical file INVDAT, input, externally described (UC), opened, CHAINed on
the literal key 1 (miss indicator 99 never tested) and closed at start. No
field of the record is consumed by the staged program (a dead read). Not a
gate. Definition Not found.

### 3.10 USER (no file access in this program)

The signed-in user is resolved by the controller's access check (SGM580),
which returns the internal user number (&INNBR, 5 0) passed as the screen
program's entry parameter INNUMB. The screen program uses INNUMB for the
default-school resolution and the per-school authorization (USER_SCHOOL);
the screen program itself performs no user-file lookup. SGM580 is staged in
_SUBPROGRAMS; its own file accesses are outside this module's scope.

## 4. Relationship Descriptions

- USER to USER_SCHOOL (one-to-many): one user has one access row per school;
  the rows carry the access level and the default flag.
- USER_SCHOOL to STORE (many-to-one): each access row's store number points
  at a school in the store table.
- USER_SCHOOL to BOOKING_REQUEST (one-to-zero-or-one): the user's
  default-flagged row pre-loads the school at open; every accepted entry uses
  a school that must be one of the user's rows.
- STORE to BOOKING_REQUEST (one-to-zero-or-one): the selected school must
  exist in the store table; the short name and description are taken from it.
- ORG_PAYER to BOOKING_REQUEST (one-to-zero-or-one): on the payer path the
  accepted entry carries the payer number and name; the payer is the identity
  of a repeat-booking organization.
- CUSTOMER to BOOKING_REQUEST (one-to-zero-or-one): on the customer path the
  accepted entry carries the first-time-booking organization's customer number
  and name.
- ORG_PAYER to CUSTOMER (one-to-one): the payer record's linked customer
  number (SPXAR#) points at the organization's customer record; it becomes the
  handoff customer number on the payer path.
- CUSTOMER to STUDIO_BOOKING_CUSTOMER (one-to-zero-or-one): a customer that
  already has a studio booking record appears in this file and is rejected on
  the customer path (key in by payer instead).
- USER to BOOKING_REQUEST (one-to-zero-or-many): one request per accepted
  entry by the signed-in user.
- MENU_CONTROL to BOOKING_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.
- SYSTEM_DATE_RECORD to BOOKING_REQUEST (one-to-zero-or-one): the date record
  is read once at start of every run (not a gate, no field consumed).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs, SETLLs and READs; no UPDATE, INSERT or DELETE appears anywhere in
  the staged source. The studio booking records are created by SPM999 (not
  staged).
- The two entry paths are mutually exclusive (exactly one of payer number or
  customer number) and are resolved into one parameter set (BOOKING_REQUEST)
  before the handoff: the payer path derives the customer number from the
  payer record, the customer path derives the payer name from the customer
  name.
- The per-school authorization is enforced in the screen program on every
  pass by the USER_SCHOOL key (internal user number, store number); it is a
  second, data-level gate on top of the controller's SGM580 entry check.
- The default school is a derived value: the first default-flagged
  USER_SCHOOL row; there is no stored "current school" per user.
- The legacy payer master (SPMPAY) is declared but only referenced by
  commented-out code: the module's payer data lives in the organization payer
  master (SPMPAX).

## 6. Known Gaps and Migration Notes

- File definitions SPMPAX, SPMPAXL1/PAXL1 and INVDAT are not staged: field
  lists beyond the names referenced by this program (SPXNAM, SPXAR#, the
  SPMPAX payer key field, the PAXL1 key) and the full key structures are
  Unable to determine from source code.
- The staged CUSINF definition documents the type field CUTOUR (1A) as
  "Tourist (Y/N)", while the program requires the value '5' for an
  organization customer; the staged definition may not match the live file.
- The F-spec for SPMPAY is staged as '*PMPAY' (the leading character of the
  file name replaced by '*' in the sequence area); the exact live file name
  declared: Unable to determine from source code.
- SPM999 (the studio booking detail screen) and SPM064 (the payer search) are
  not staged: the booking creation and the payer search cannot be documented.
- The payer path's second organization chain (the ERR,04 branch) is
  unreachable as staged; the original two-file logic is partly preserved in
  the commented-out lines (RPG 167-168, 181) and the orphaned factor line
  (RPG 182).
- Migration to a relational schema would model USER_SCHOOL as a join entity
  between users and schools, ORG_PAYER as a payer table linked to CUSTOMER by
  the SPXAR# customer number, and STUDIO_BOOKING_CUSTOMER as an index of
  customers that already have studio bookings.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry); Business View v2 standard |
