# Organization Studio Booking Entry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Organization Studio Booking Entry
module (menu S700: controller program SPM990CL, interactive program SPM990,
display file SPM990FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the entry screen for booking a studio for an organization
(customer) booking. An authorized school user opens the screen with their
default school pre-loaded, then keys in the booking either by payer number
(for an organization that has booked a studio before) or by customer number
(for a first-time booking organization). Both values can be looked up with
search commands. After the entry is validated, Accept hands the resolved
organization to the studio booking detail screen (program SPM999), which is
where the booking itself is created. SPM999 and the two search programs are
not staged, so their screens and checks are documented only as far as the
call wiring in the staged source proves.

Source basis: staged members SPM990CL.CLP (31 lines), SPM990.RPG (281 lines),
SPM990FM.DSPF (103 lines) in
01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers that are stored as invalid high bytes in the
staged copy (column 2 on 19 lines, column 5 on 11 lines; each renders as a
replacement character). Those markers are not comment
markers; a line is a comment only when column 7 is '*'. Ground truth
verified for SPM990.RPG: 281 lines, 66 comment lines (column 7 = '*'), 0
commented-out code lines (column 7 = '-'); two lines of the former payer
master lookup are marked '*' (see Known Gaps and BR-007).

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The Organization Studio Booking Entry menu option is the front door of the
organization studio booking process. Organizations (corporate customers)
that book a studio are billed monthly; the screen carries on-screen notes
explaining that the debit note must be printed and sent to the organization
from the first day of the following month, and that payment is made at the
cashier against the debit note number (payment modes: cash, NETS, cheque).

The user is presented with a single entry screen. The current date and time
are shown. The school/store is defaulted to the user's default school (from
the user's school access records) and can be changed. The booking is then
keyed in exactly one of two ways:

- Payer Number (optionally found via the Cmd 02 payer search) -- used when
  the organization has booked a studio before; the payer record carries the
  organization's customer number; or
- Customer Number (optionally found via the Cmd 03 customer search) -- used
  for a first-time booking organization; the customer must be an
  organization customer and must not already have a studio booking record.

| Program | Type | Purpose |
|---|---|---|
| SPM990CL | CL controller | access check (SGM580); pass the user's internal number to the screen program and run it; end on access failure |
| SPM990 | Interactive RPG | one entry screen: default and validate school/store, payer and customer; on accept call the studio booking detail screen SPM999 and handle its return (repeat or end) |
| SPM990FM | Display file | the entry screen (title "Organization Studio Booking Entry"); legends Cmd 01 = Return, Cmd 02 = Payer Search, Cmd 03 = Customer Srch, Cmd 07 = Accept; the on-screen booking notes |
| SPM999 | Studio booking detail screen (called by SPM990) | the next screen where the studio booking itself is entered. Source not staged: behaviour is Unable to determine from source code |
| SPM064 | Payer search (called on Cmd 02) | returns a payer number into the screen. Source not staged: the search screen is Unable to determine from source code |
| ARR830 | Customer alpha index search (called on Cmd 03) | returns a customer number into the screen. Source staged in _SUBPROGRAMS; the search screen itself is not this module's screen |

The module performs no update to any master file: it is a select-and-hand
off module. The staged screen program is read-only with respect to all
master files; the booking records themselves are created by SPM999 (not
staged).

## 2. How to Access This Module

This module is offered as menu option "Organization Studio Booking Entry"
(S No 700) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SPM990'); a user who fails the check never sees the
screen. All subsequent work -- the entry screen and the studio booking
detail screen -- runs in the same interactive job: no batch job is
submitted and no job-queue announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 700) | (option number not confirmed from source) | SPM990CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM990-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Organization Studio Booking Entry Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Choose the School or Store | P0 | BR-004 |
| US-003 | Key In the Booking by Payer Number | P0 | BR-005, BR-006, BR-007 |
| US-004 | Key In the Booking by Customer Number (First-Time Organization) | P0 | BR-005, BR-008, BR-009 |
| US-005 | See Clear Validation Feedback | P0 | BR-004 to BR-008 |
| US-006 | Accept and Proceed to the Studio Booking Detail Screen | P0 | BR-010 |
| US-007 | Enter Another Booking or Return | P0 | BR-011, BR-012 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SPM990'. If the check does not return OK, the controller ends
immediately: no screen, no booking, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name --
no cross-naming quirk. The access check's internal user number is then
passed to the screen program, where it is used for the default-school and
per-school authorization checks (BR-003, BR-004).

Source: SPM990CL.CLP -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SPM990'; IF &CANCOD *NE 'OK' THEN GOTO END; CALL
PGM(SPM990) PARM(&INNBR).

### BR-002: All work runs in the user's interactive job (no batch job)

This controller never submits a job: the entry screen and the studio
booking detail screen all run in the user's own job. There is no SBMJOB and
no MSGJOBQ call anywhere in the staged controller.

Source: SPM990CL.CLP -- no SBMJOB/MSGJOBQ statements; RTVUSRPRF, CALL
PGM(SGM580), then CALL PGM(SPM990) PARM(&INNBR), then ENDPGM.

### BR-003: The current date, time and the user's default school are pre-loaded at open

At start the screen program reads the menu control record (a miss does not
stop the run -- the result indicator is never tested), reads the system date
record (same: not a gate), takes the current date with century for the
screen header, fills the screen time area, and converts the date to
year-month-day into an internal system date (which is then never used
again -- see Known Gaps). The user's default school is resolved from the
user access control file: the user's school access rows are read and the
first row flagged as default ('Y') supplies the school/store number; the
store table then provides the school short name and full description shown
on the screen. If no default flag is found, the school field stays blank
and the school validation (BR-004) forces a manual entry.

Source: SPM990.RPG -- CHAIN MENUCTL key 1 (indicator 99 never tested);
OPEN/CHAIN/CLOSE INVDAT key 1 (indicator 99 never tested); CALL 'DAT508'
(screens date with century); TIME statement for the time area; CALL 'DAT507'
(DMY to YMD) into the system date; EXSR DEFSCH: SETLL/READE the user access
control file by the internal user number, first row with default flag 'Y'
sets the store number, then CHAIN the store table.

### BR-004: The school/store must exist and the user must be authorized for it

On every screen pass the selected school/store number is checked twice:
first it must exist in the store table (a miss is rejected with "School not
valid, please check !" and the school field is locked); second, the
combination of the user's internal number and the school/store number must
have a row in the user access control file (a miss is rejected with "You're
not authorised for transactions for SCHOOL specify!" and the school field
is locked). A school that exists but is not in the user's access list
therefore cannot be used for an organization studio booking by that user.

Source: SPM990.RPG -- on every pass: CHAIN store table by store number
(miss: message 7, lock indicator 21); CHAIN user access control by the key
list (internal user number, store number) (miss: message 8, lock indicator
21).

### BR-005: Exactly one of Payer Number or Customer Number must be entered

The booking can be keyed in by payer number (organization that has booked a
studio before) or by customer number (first-time booking organization) --
but not both and not neither. If both are blank, "Please input either by
Payer Number or Customer Number only!" is shown and both number fields are
locked. If both are filled, "Input only allowed either by Payer or Customer
Number only !" is shown and both number fields are locked.

Source: SPM990.RPG -- payer zero AND customer zero: message 1 + lock
indicators 22 and 23; payer non-zero AND customer non-zero: message 6 +
lock indicators 22 and 23.

### BR-006: Cmd 02 searches the payer through the payer selection program

Cmd 02 (Payer Search, F2) calls the payer selection program SPM064, which
returns the payer number into the screen field; the payer name displayed
beside the field is then filled from the organization payer master when the
number is found there. SPM064 is not staged: the search screen it presents
is Unable to determine from source code.

Source: SPM990.RPG -- key KB block: CALL 'SPM064' PARM PAYNUM; CHAIN
organization payer master by the returned number; on a hit the payer name
field is filled from the master's payer name.

### BR-007: The payer number must exist in the organization payer master, which supplies the linked organization customer number

When a payer number is present, it is chained to the organization payer
master on every screen pass. A miss is rejected with "Payer Number not
exist, please check !" and the payer field is locked. A hit fills the payer
name shown on the screen and -- for the accept handoff -- the payer
record's linked organization customer number is taken into a screen field
displayed as the customer number of the organization. As staged, a second
"organization customer" chain runs on the same file with the same key; that
branch (which would show "This is not Organization Customer, please check !")
can only be reached via the customer-number path (BR-008), because the
payer path has already proved the payer exists in the same file. The
former payer master lookup (a different file, "Non-YAMAHA Payer Master") is
present in the staged source as '*' commented-out lines and one orphaned
factor line (see Known Gaps).

Source: SPM990.RPG -- payer non-zero: CHAIN organization payer master
(miss: message 2, lock indicator 22; hit: payer name filled, linked
customer number copied to the screen); second CHAIN of the same file by the
same key (miss branch message 4 unreachable as staged; the commented-out
former lookup is lines 167-168 and 181, the orphan factor line is 182).

### BR-008: The customer-number path is for first-time booking organizations only

When a customer number is present: the customer must exist in the common
customer file (a miss is rejected with " Customer is not VALID, please
check !" and the customer field is locked); the customer's type field must
hold the organization code '5' (otherwise "This is not Organization
Customer, please check !" is shown and the customer field is locked); and
the customer must not already have a studio booking record (the existing
studio booking customer table is chained by the customer number; a hit is
rejected with " This customer has record in StudioBooking, key in by
Payer!" and the customer field is locked -- the user must key in the
payer number instead). A customer that is valid, of organization type, and
not yet in the studio booking tables is accepted for the handoff. Note: the
staged definition of the customer file documents the type field as "Tourist
(Y/N)"; the business meaning of the value '5' is Unable to determine from
source code (the staged definition may not match the live file).

Source: SPM990.RPG -- customer non-zero: CHAIN common customer file (miss:
message 3, lock indicator 23; hit: customer name filled); customer type
not '5': message 4, lock indicator 23; CHAIN existing studio booking
customer table by customer number (hit: message 5, lock indicator 23).

### BR-009: Cmd 03 searches the customer through the customer alpha index search

Cmd 03 (Customer Srch, F3) first blanks the customer number, then calls the
customer alpha index search program ARR830 with the allow-not-found option
('N') and a zero "output invoice" parameter. If the search returns a blank
customer number (no selection or cancelled), the screen field simply stays
blank and the screen re-displays; otherwise the returned customer number
fills the screen field and is validated on the next pass (BR-008).

Source: SPM990.RPG -- key KC block: zero the customer number; CALL 'ARR830'
PARM (customer number 90, 'N' allow 1, 0 output 80); on a blank return
GOTO start; otherwise store the returned number into the customer field.

### BR-010: Accept (Cmd 07) hands the resolved organization to the studio booking detail screen

When every validation on the pass succeeds and Cmd 07 (Accept, F7) is
pressed, the program resolves the handoff parameters: on the payer path the
customer number field is set from the payer record's linked organization
customer number; on the customer path the customer name is copied into the
payer name field (so the detail screen shows a payer name). The studio
booking detail program SPM999 is then called with, in order: the customer
number, the user's internal number, the customer name, the school short
name, the school/store number, the payer number, the payer name, and a
two-character return key. SPM999 is not staged: what the detail screen
shows and what it writes is Unable to determine from source code.

Source: SPM990.RPG -- after the NKG (Cmd 07 not pressed) re-display test:
customer zero: take the linked customer number into the customer field,
else copy the customer name into the payer name; CALL 'SPM999' with the
eight parameters.

### BR-011: The detail screen's return key decides between repeat and end

When SPM999 returns: if the return key is 'KA', the module ends (the user
cancels out of the whole module). For any other return value, the payer
number, payer name, customer number, customer name and the linked customer
number are all cleared and the first screen re-displays so that the next
organization booking can be entered with the same school. A further return
key value ('TA', return to the first screen) is checked in the staged
source, but that branch is unreachable dead code because both outcomes of
the preceding check already leave the block (see Known Gaps).

Source: SPM990.RPG -- after CALL 'SPM999': return key 'KA': GOTO end (LR
set, return); else: zero payer number, blank payer name, zero customer
number, blank customer name, zero linked customer number, GOTO start; the
'TA' test (lines 240-243) follows two unconditional GOTOs and is never
reached.

### BR-012: Cmd 01 (Return) cancels the module at any time

Cmd 01 (Return, F1) at any time sets the return key to 'KA' and ends the
module: the studio booking detail screen is never called and nothing is
written.

Source: SPM990.RPG -- key KA block: set return key to 'KA', GOTO end;
end: SETON LR, RETRN.

### BR-013: The module is read-only with respect to all master files

The staged source contains no UPDATE, INSERT or DELETE: the screen program
only chains and reads (store table, user access control, organization
payer master, existing studio booking customer table, common customer
file, menu control, system date record). The studio booking records
themselves are created by the unstaged detail program SPM999.

Source: SPM990.RPG -- file references are all input (F-spec usage I);
operations are CHAIN/SETLL/READE only.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Organization Studio Booking Entry" from the menu; the
   controller SPM990CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SPM990'). If the check does not return OK, the run ends
   silently.
3. The screen program reads the control and system date records (neither is
   a gate), takes the current date and time, resolves the user's default
   school from the user access control file, and looks up the school name
   in the store table.
4. The entry screen is displayed: date, time, school/store (defaulted,
   editable), payer number, customer number, and the booking notes.
5. The user optionally presses Cmd 02 (payer search, via SPM064) or Cmd 03
   (customer search, via ARR830) to fill a number, and/or edits the
   school/store.
6. Every keypress runs the validation set in source order: school exists
   and is authorized for the user, exactly one of payer/customer is
   present, the payer exists in the organization payer master (payer
   path), the customer exists, is of organization type and has no existing
   studio booking record (customer path). On any failure the message shows,
   the affected field(s) lock, and the screen re-displays.
7. Cmd 07 (Accept) after a clean pass calls the studio booking detail
   program SPM999 with the resolved customer, user, school/store and payer
   values.
8. When SPM999 returns: a 'KA' return key ends the module; any other return
   clears the payer and customer fields and re-displays the first screen
   for the next booking. Cmd 01 (Return) at any point ends the module
   without calling SPM999.

```mermaid
flowchart TD
    A["Menu S700: Organization Studio Booking Entry"] --> B["Controller SPM990CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM990"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no booking"]
    D -- "yes" --> F["Screen SPM990: date and time shown, default school pre-loaded"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search or Cmd 03 Customer Search"]
    I --> J["Validate school, payer, customer on every pass"]
    J -- "validation fails" --> K["Error message shown, affected field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM999 detail screen with resolved parameters"]
    L --> M{"SPM999 return key"}
    M -- "KA" --> H
    M -- "other" --> N["Clear payer and customer fields, re-display first screen"]
    N --> F
```

## 6. Validation Rules

All validations run in the screen program on every screen pass; a failure
loads the message onto the screen error line, locks the affected field(s),
and re-displays the screen. Accept (Cmd 07) takes effect only after a pass
in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | School/store exists | Store table chain miss | "School not valid, please check !"; school field locked |
| V2 | User authorized for the school | User access control chain miss (internal user number + school key) | "You're not authorised for transactions for SCHOOL specify!"; school field locked |
| V3 | Exactly one of payer/customer | Both blank | "Please input either by Payer Number or Customer Number only!"; both number fields locked |
| V4 | Exactly one of payer/customer | Both filled | "Input only allowed either by Payer or Customer Number only !"; both number fields locked |
| V5 | Payer exists (payer path) | Payer not in organization payer master | "Payer Number not exist, please check !"; payer field locked |
| V6 | Customer exists (customer path) | Customer not in common customer file | " Customer is not VALID, please check !"; customer field locked |
| V7 | Customer is organization type (customer path) | Customer type not '5' | "This is not Organization Customer, please check !"; customer field locked |
| V8 | No existing studio booking (customer path) | Customer present in existing studio booking customer table | " This customer has record in StudioBooking, key in by Payer!"; customer field locked |

The checks run in source order (V1/V2 on the school, then V3/V4, then V5 on
the payer path, then V6-V8 on the customer path) on every keypress after
the screen display -- not only for Cmd 07 -- and only then is the accept
key tested.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Store table (TBLSTR) | School/store master: store number, store name, short name, and many other store attributes | school existence check and name fill (BR-003, BR-004); definition staged in _SUBPROGRAMS |
| User access level control (SCHUAL) | One row per user-school pair: user number, store number, access level, default flag | default school resolution (BR-003); per-school authorization on every pass (BR-004); definition staged in _SUBPROGRAMS |
| Organization payer master (SPMPAX) | Payer records for organizations that have booked a studio: payer number, payer name, linked customer number | payer validation (BR-006, BR-007); file definition not staged |
| Existing studio booking customer (SPMPAXL1, keyed view PAXL1) | Customer numbers that already have a studio booking record | first-time-booking check on the customer path (BR-008); file definition not staged |
| Common customer info (CUSINF) | Customer master: customer number, customer name, type field | customer validation (BR-008); definition staged in _SUBPROGRAMS (type field documented as "Tourist (Y/N)" -- see BR-008 note) |
| Non-YAMAHA payer master (SPMPAY) | Payer master (payer number, first/middle/last name, contacts) | declared in the file specs (as staged: '*PMPAY') but referenced only by commented-out code (BR-007); definition staged in _SUBPROGRAMS |
| Menu control (MENUCTL) | Control record read once at start | screen control line; not a gate (BR-003); definition staged in _SUBPROGRAMS |
| System date record (INVDAT) | Date table record read once at start (key 1) | date lookup support; not a gate (BR-003); definition not staged |

## 8. External Interfaces

### Programs Called by This Module

Controller (SPM990CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SPM990') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM990 | The entry program (this module) | Available (SCSRC) -- staged with this module |

Screen program (SPM990):

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current system date with century for the screen header | Available (staged with real content in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD at start) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM064 | Payer selection (Cmd 02) | Not found |
| ARR830 | Customer alpha index search (Cmd 03) | Available (staged with real content in _SUBPROGRAMS) |
| SPM999 | Studio booking detail screen (accept handoff and repeat/end handling) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM990FM | SPM990 | The entry screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| TBLSTR | SPM990 | Store table: school existence and name fill | Available; file definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| SCHUAL | SPM990 | User access level control: default school and per-school authorization | Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| SPMPAX | SPM990 | Organization payer master (payer validation, payer name, linked customer number) | Not found (file definition not staged) |
| SPMPAXL1 / PAXL1 | SPM990 | Existing studio booking customer table (keyed view PAXL1 chained by customer number) | Not found (file definition not staged) |
| CUSINF | SPM990 | Common customer info (customer existence, name, type) | Available; file definition staged (CUSINF.pf in _SUBPROGRAMS) |
| SPMPAY (declared as '*PMPAY') | SPM990 | Non-YAMAHA payer master: declared in the file specs, referenced only by commented-out code | Available; file definition staged (SPMPAY.pf in _SUBPROGRAMS) |
| MENUCTL | SPM990 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM990 | System date record: OPEN/CHAIN(key 1)/CLOSE at start | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SPM990' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Use a school/store | The user-school combination must have a row in the user access control file (SCHUAL) | The school field is locked on failure; any school without an access row for the user cannot be booked |
| The booking itself | No password, ticket, or re-check in the staged source | The detail program SPM999 is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SPM990' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs
  in the user's interactive job.
- The per-school authorization is enforced inside the screen program on
  every pass by chaining the user access control file on the key (internal
  user number, school/store number); the access check's internal user
  number is the value the controller passes in.
- The menu control chain and the system date record read on the screen are
  not gates (their miss indicators are never tested).
- Access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source,
including original spacing.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Please input either by Payer Number or Customer Number only! | Both payer and customer are blank |
| 2 | Payer Number not exist, please check ! | Payer not in the organization payer master |
| 3 |  Customer is not VALID, please check ! | Customer not in the common customer file (leading space as in source) |
| 4 |  This is not Organization Customer, please check ! | Customer type not '5' on the customer path (reachable); the payer-path branch for this message is unreachable as staged (leading space as in source) |
| 5 |  This customer has record in StudioBooking, key in by Payer! | Customer already present in the existing studio booking customer table (leading space as in source) |
| 6 | Input only allowed either by Payer or Customer Number only ! | Both payer and customer are filled |
| 7 | School not valid, please check ! | School/store not in the store table |
| 8 | You're not authorised for transactions for SCHOOL specify!  | User has no access row for the selected school (trailing spaces as in source) |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Detail screen not staged | SPM999 (the studio booking detail screen) is not staged; everything that actually creates the booking -- screens, fields, validations, files written -- is Unable to determine from source code | BR-010, BR-011; US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | BR-006; US-003 |
| Payer and booking-customer file definitions not staged | SPMPAX (organization payer master) and SPMPAXL1/PAXL1 (existing studio booking customer table) layouts and full keys are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-007, BR-008; US-003, US-004 |
| Staged customer type field mismatch | The staged CUSINF definition documents the type field (1 char) as "Tourist (Y/N)", but the program requires it to equal '5' for an organization customer; the staged definition may not match the live file, and the business meaning of '5' is Unable to determine from source code | BR-008; US-004 |
| Staged file name artifact | The F-spec for the Non-YAMAHA payer master is staged with the leading character of the file name replaced by '*' ('*PMPAY'); SPMPAY.pf is staged and the commented-out code references the payer master chain, indicating the file is SPMPAY. The exact live file name declared: Unable to determine from source code | BR-007 |
| Payer-path "not Organization Customer" branch unreachable | As staged, the payer path chains the organization payer master twice with the same key; the payer-existence check (message 2) runs first, so the "not Organization Customer" message on the payer path (message 4) can never fire; the message is reachable only via the customer path. The original logic (payer master check first, organization check second) is partly preserved as commented-out lines and one orphaned factor line driven by the display file's roll-up indicator (never cleared) | BR-007; US-003 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return from the detail screen clears the fields and re-displays the first screen | BR-011; US-007 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | BR-004 to BR-008; US-005 |
| No default school means a forced manual entry | A user with no 'Y'-flagged row in the user access control file opens the screen with a blank school; the school validation then locks the field until a valid, authorized school is keyed | BR-003, BR-004; US-001, US-002 |
| CLP has no error handling | No MONMSG and no result check around the access call beyond the cancel code; the controller ends silently on a failed check | BR-001; US-001 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the indicator clear (indicators 10-19) that follows serves no later logic | BR-003; US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 19 lines, column 5 on 11 lines) are invalid bytes in the staged copy (each renders as a replacement character); the logic was verified from column 7 onward (281 lines, 66 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SPM999 and SPM064** so the booking detail screen
   and the payer search can be documented and tested before any
   replacement is scoped.
2. **Resolve the customer type field**: align the customer file
   definition, the '5' organization code and the documentation; replace the
   undocumented code with a named organization-customer type.
3. **Remove the dead payer-path organization check** (or restore the
   intended two-file logic from the commented-out lines) and delete the
   orphaned roll-up factor line and the dead 'TA' branch.
4. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
5. **Add a message for the no-default-school case** at open (instead of
   relying on the school validation lock on the first pass).
6. **Replace the shared date utilities** (DAT508, DAT507) and the manual
   OPEN/CHAIN/CLOSE of the date table with native IBM i date handling.
7. **Add controller error handling** (MONMSG) so a failed access check or
   an abnormal end of the screen program is visible to the user.
