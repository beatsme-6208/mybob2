# Cancel Organization Studio Booking

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Cancel Organization Studio Booking
module (menu S704: controller program SPM083CL, interactive program SPM083,
display file SPM083FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the first screen of the organization studio booking
cancellation process. An authorized school user keys in (or searches) the
payer number of the organization whose studio booking is to be cancelled.
The program validates that the payer exists, that the payer holds at least
one studio booking in the pre-billing status, and then -- on Cmd 07 Accept --
hands the payer to the cancellation detail screen (program SPM084), where the
cancellation itself is performed. SPM084 and the payer search program SPM064
are not staged, so their screens and checks are documented only as far as the
call wiring in the staged source proves.

A change of 23 September 2013 moved the "already billed" rejection out of
this screen: booking details that already carry an invoice number no longer
block the handoff at this screen (the rejection code is commented out in the
staged source); the program's header note states that this validation will be
added in SPM084, the next screen.

Source basis: staged members SPM083CL.CLP (31 lines), SPM083.RPG (188 lines),
SPM083FM.DSPF (57 lines) in
01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers that are stored as invalid high bytes in the
staged copy (column 2 on 13 lines, column 5 on 16 lines). Those markers are
not comment markers; a line is a comment only when column 7 is '*'. Ground
truth verified for SPM083.RPG: 188 lines, 61 comment lines (column 7 =
'*'), 0 commented-out code lines (column 7 = '-'); three of the '*' lines
are the commented-out "already billed" rejection (see BR-008).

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

The Cancel Organization Studio Booking menu option is the front door of the
organization studio booking cancellation process. Organizations (corporate
customers) that book a studio are billed monthly; the program's header
comment states that a booking can be cancelled only before it has been
billed. This screen identifies the payer (the organization), confirms that
the payer holds a booking in the cancellable state, and hands the payer to
the cancellation detail screen (SPM084), where the booking is actually
cancelled.

The user is presented with a single entry screen. The current date and time
are shown. The user keys in the payer number of the organization (optionally
found via the Cmd 02 payer search); when the payer is found, the payer name
and the organization's customer number are displayed beside the field. On
Cmd 07 (Accept) the program calls the cancellation detail screen.

| Program | Type | Purpose |
|---|---|---|
| SPM083CL | CL controller | access check (SGM580); pass the user's internal number to the screen program and run it; end on access failure |
| SPM083 | Interactive RPG | one entry screen: validate the payer and its pre-billing bookings; on accept call the cancellation detail screen SPM084 and handle its return (repeat or end) |
| SPM083FM | Display file | the entry screen (green-screen title "Cancel Organization StudioBooking"); legends Cmd 01 = Return, Cmd 02 = Payer Search, Cmd 07 = Accept |
| SPM084 | Cancellation detail screen (called by SPM083) | the next screen where the studio booking cancellation itself is performed. Source not staged: behaviour is Unable to determine from source code |
| SPM064 | Payer search (called on Cmd 02) | returns a payer number into the screen. Source not staged: the search screen is Unable to determine from source code |

The module performs no update to any master file: the staged screen program
is read-only with respect to all master files; whatever the cancellation
itself changes is done by SPM084 (not staged).

## 2. How to Access This Module

This module is offered as menu option "Cancel Organization Studio Booking"
(S No 704) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SPM083'); a user who fails the check never sees the
screen. All subsequent work -- the entry screen and the cancellation detail
screen -- runs in the same interactive job: no batch job is submitted and no
job-queue announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 704) | (option number not confirmed from source) | SPM083CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM083-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Cancel Organization Studio Booking Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Key In the Payer Number | P0 | BR-004, BR-005 |
| US-003 | Find the Payer with Cmd 02 Payer Search | P1 | BR-006 |
| US-004 | Verify the Payer Has a Cancellable Booking | P0 | BR-007, BR-008 |
| US-005 | See Clear Validation Feedback | P0 | BR-004 to BR-007 |
| US-006 | Accept and Proceed to the Cancellation Detail Screen | P0 | BR-009 |
| US-007 | Cancel Another Booking or Return | P0 | BR-010, BR-011 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SPM083'. If the check does not return OK, the controller ends
immediately: no screen, no cancellation, and no message raised by the
controller itself (the failure presentation is the shared check program's
own). The program name passed to the check matches this module's own program
name -- no cross-naming quirk. The access check's internal user number is
then passed to the screen program and, on accept, is handed to the
cancellation detail screen (BR-009).

Source: SPM083CL.CLP -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SPM083'; IF &CANCOD *NE 'OK' THEN GOTO END; CALL
PGM(SPM083) PARM(&INNBR).

### BR-002: All work runs in the user's interactive job (no batch job)

This controller never submits a job: the entry screen and the cancellation
detail screen all run in the user's own job. There is no SBMJOB and no
MSGJOBQ call anywhere in the staged controller.

Source: SPM083CL.CLP -- no SBMJOB/MSGJOBQ statements; RTVUSRPRF, CALL
PGM(SGM580), then CALL PGM(SPM083) PARM(&INNBR), then ENDPGM.

### BR-003: The screen control lines and the date header are pre-loaded at open

At start the screen program chains the menu control record on the literal
key 1 (a miss does not stop the run -- the result indicator is never tested;
the same-named control fields fill the screen's two control lines), opens
the system date record file, chains it on the literal key 1 (same: not a
gate) and closes it again (no field of the record is consumed -- a dead
read), takes the current date with century for the screen header, computes
the screen time (which goes to a program field that no screen field shows --
see Known Gaps), and converts the date from day-month-year to year-month-day
into an internal system date that is never used again (dead computation).
The payer search key is initialized with the payer number and a fixed payer
type of zero.

Source: SPM083.RPG -- CHAIN MENUCTL on the literal key 1 (indicator 99 never
tested); OPEN/CHAIN(literal key 1, indicator 99 never tested)/CLOSE INVDAT;
CALL 'DAT508' (screen date with century); TIME statement into a program time
field; CALL 'DAT507' (DMY to YMD) into a program date field, copied to a
system date field that is never referenced again; MOVEL '0' to the payer
type field; RTRKEY key list (payer number, payer type).

### BR-004: A payer number must be entered

The booking can only be cancelled for a named payer. If the payer number
field is zero (blank) when the user presses any key, "Payer Number cannot be
blank !" is shown on the red error line, the payer field is locked (reverse
video with the cursor), and the screen re-displays.

Source: SPM083.RPG -- payer number equal to zero: message ERR,1 loaded onto
the error line, lock indicator 21 set, GOTO START.

### BR-005: The payer number must exist in the organization payer master, which supplies the payer name and the organization customer number

When a payer number is present, it is chained (on the key of payer number
and the payer type zero) to the organization payer master on every screen
pass. A miss is rejected with "Payer Number not exist, please check !" and
the payer field is locked. A hit fills the payer name shown beside the field
and the payer record's organization customer number, displayed on the line
under the payer number.

Source: SPM083.RPG -- payer non-zero: CHAIN organization payer master by
the key list (miss: blank the payer name, message ERR,2, lock indicator 21;
hit: copy the payer's customer number to the screen and fill the payer name
from the master's payer name field).

### BR-006: Cmd 02 searches the payer through the payer selection program

Cmd 02 (Payer Search) calls the payer selection program SPM064, which
returns the payer number into the screen field; the payer name and the
organization customer number displayed beside the field are then filled from
the organization payer master when the number is found there. SPM064 is not
staged: the search screen it presents is Unable to determine from source
code.

Source: SPM083.RPG -- key KB block: CALL 'SPM064' PARM PAYNUM; CHAIN
organization payer master by the key list; on a hit the payer name and the
customer number fields are filled.

### BR-007: Only bookings in the pre-billing status can be cancelled at this screen

On every pass in which the payer exists, the program scans the payer's
studio booking headers in sequence. Only headers whose booking status is 'W'
are considered cancellable; other statuses are skipped. If the payer has no
booking header with status 'W', "Payer has no BOOKING to cancel, please
check !" is shown, the payer field is locked, and the screen re-displays.
The program's header comment states that cancellation is only allowed for
bookings before billing; the business meaning of the status code 'W' itself
is Unable to determine from source code (the booking file definition is not
staged).

Source: SPM083.RPG -- SETLL/READE the studio booking header file by the
payer number; per header: if the status field equals 'W' the header's
detail lines are scanned; if no 'W' header is found the "no BOOKING to
cancel" message (ERR,3) is shown with the payer lock.

### BR-008: Billed bookings are no longer blocked at this screen (change of 23 September 2013)

For a booking in status 'W', the program checks the booking's detail lines
for an invoice number (the marker that the booking has already been billed).
As staged, if a billed detail is found the program no longer rejects the
cancellation: the rejection code (the message "Studio Booking Batch already
process, CANCEL not allow !", the payer lock, and the re-display) is
commented out, and the program simply proceeds. The program's modification
note (23 September 2013) states that this validation was taken away from
this screen and will be added in SPM084, the next screen. The message text
remains defined in the message table but is not displayed by any active
code.

Source: SPM083.RPG -- detail scan: if any detail's invoice number is
non-zero the "billed" flag is set; at the point where the billed flag would
raise message ERR,4, the three rejection statements are column-7 '*'
commented out (lines 149-151); RPG header note: "Take away validation on
records in SRODTL where records with INVOICE# exist. Validation will be
added in SPM084, the next screen."

### BR-009: Accept (Cmd 07) hands the payer to the cancellation detail screen

When every validation on the pass succeeds and Cmd 07 (Accept) is pressed,
the program calls the cancellation detail program SPM084 with, in order: the
user's internal number (from the access check) and the payer number. SPM084
is not staged: what the detail screen shows and what it changes is Unable to
determine from source code.

Source: SPM083.RPG -- after the NKG (Cmd 07 not pressed) re-display test:
CALL 'SPM084' with the internal user number and the payer number.

### BR-010: The detail screen's return key decides between repeat and end

When SPM084 returns: if the return key is 'KA', the module ends (the user
cancels out of the whole module). For any other return value, the payer
number, the payer name and the displayed organization customer number are
all cleared and the first screen re-displays so that the next organization
can be cancelled. A further return key value ('TA', return to the first
screen) is checked in the staged source, but that branch is unreachable dead
code because both outcomes of the preceding check already leave the block
(see Known Gaps).

Source: SPM083.RPG -- after CALL 'SPM084': return key 'KA': GOTO end (LR
set, return); else: zero the payer number, blank the payer name, zero the
customer number, GOTO start; the 'TA' test (lines 172-175) follows two
unconditional GOTOs and is never reached.

### BR-011: Cmd 01 (Return) cancels the module at any time

Cmd 01 (Return) at any time sets the return key to 'KA' and ends the module:
the cancellation detail screen is never called and nothing is written.

Source: SPM083.RPG -- key KA block: set the return key to 'KA', GOTO end;
end: SETON LR, RETRN.

### BR-012: The module is read-only with respect to all master files

The staged source contains no UPDATE, INSERT or DELETE: the screen program
only chains and reads (organization payer master, studio booking headers,
studio booking details, menu control, system date record). Whatever the
cancellation itself changes is done by the unstaged detail program SPM084.

Source: SPM083.RPG -- file references are all input (F-spec usage I);
operations are CHAIN/SETLL/READE only.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Cancel Organization Studio Booking" from the menu; the
   controller SPM083CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SPM083'). If the check does not return OK, the run ends
   silently.
3. The screen program reads the control record and the system date record
   (neither is a gate), takes the current date and time, and initializes the
   payer key.
4. The entry screen is displayed: date, time, the payer number field, and
   the legends.
5. The user optionally presses Cmd 02 (payer search, via SPM064) to fill
   the payer number, and/or keys it in directly.
6. Every keypress runs the validation set in source order: the payer number
   is present, the payer exists in the organization payer master (name and
   customer number filled on a hit), and the payer holds at least one
   booking in status 'W' (billed details are detected but no longer
   rejected -- BR-008). On any failure the message shows, the payer field
   locks, and the screen re-displays.
7. Cmd 07 (Accept) after a clean pass calls the cancellation detail program
   SPM084 with the user's internal number and the payer number.
8. When SPM084 returns: a 'KA' return key ends the module; any other return
   clears the payer fields and re-displays the first screen for the next
   organization. Cmd 01 (Return) at any point ends the module without
   calling SPM084.

```mermaid
flowchart TD
    A["Menu S704: Cancel Organization Studio Booking"] --> B["Controller SPM083CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM083"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no cancellation"]
    D -- "yes" --> F["Screen SPM083: date shown, payer field blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search via SPM064"]
    I --> J["Validate on every pass: payer present, payer exists, booking in status W"]
    J -- "validation fails" --> K["Error message shown, payer field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM084 cancellation detail screen with user number and payer number"]
    L --> M{"SPM084 return key"}
    M -- "KA" --> H
    M -- "other" --> N["Clear payer fields, re-display first screen"]
    N --> F
```

## 6. Validation Rules

All validations run in the screen program on every screen pass after the
screen display (they are not gated on the accept key); a failure loads the
message onto the red error line (row 20), locks the payer field (reverse
video with the cursor), and re-displays the screen. Accept (Cmd 07) takes
effect only after a pass in which every check succeeds. Cmd 01 (Return) is
handled before the validations.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Payer number present | Payer number is zero (blank) | "Payer Number cannot be blank !"; payer field locked |
| V2 | Payer exists | Payer not in the organization payer master | "Payer Number not exist, please check !"; payer field locked |
| V3 | Cancellable booking exists | No booking header with status 'W' for the payer | "Payer has no BOOKING to cancel, please check !"; payer field locked |
| V4 | Booking not yet billed (retired) | A detail line of the status 'W' booking carries an invoice number | As staged: nothing -- the rejection is commented out and the handoff proceeds (the check is meant to live in SPM084, which is not staged) |

The checks run in source order (V1, then V2, then V3/V4) on every keypress
after the screen display -- not only for Cmd 07 -- and only then is the
accept key tested.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Organization payer master (SPMPAX) | Payer records for organizations that book a studio: payer number, payer name, organization customer number | payer validation (BR-005, BR-006); file definition not staged |
| Studio booking header (SROHDRL1) | One record per organization studio booking: payer number (key), booking number, booking status ('W' = cancellable at this screen) | cancellable-booking scan (BR-007); file definition not staged |
| Studio booking detail (SRODTL) | Detail lines of a booking, keyed by the booking number: carries the invoice number that marks a billed booking | billed-booking detection (BR-008); file definition not staged |
| Menu control (MENUCTL) | Control record read once at start | screen control lines; not a gate (BR-003); definition staged in _SUBPROGRAMS |
| System date record (INVDAT) | Date table record read once at start (key 1) | read and closed; no field consumed (BR-003); definition not staged |

## 8. External Interfaces

### Programs Called by This Module

Controller (SPM083CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SPM083') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM083 | The entry program (this module) | Available (SCSRC) -- staged with this module |

Screen program (SPM083):

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current system date with century for the screen header | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD at start; result unused) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM064 | Payer selection (Cmd 02) | Not found |
| SPM084 | Cancellation detail screen (accept handoff and repeat/end handling) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM083FM | SPM083 | The entry screen (display file; also declares a PRINT attribute that no staged output specification references and a REF to the customer master file INVMST) | Available (SCSRC) -- staged with this module |
| SPMPAX | SPM083 | Organization payer master (payer validation, payer name, organization customer number) | Not found (file definition not staged) |
| SROHDRL1 | SPM083 | Studio booking header (cancellable-booking scan by payer, status 'W' check) | Not found (file definition not staged) |
| SRODTL | SPM083 | Studio booking detail (invoice number check by booking number) | Not found (file definition not staged) |
| MENUCTL | SPM083 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM083 | System date record: OPEN/CHAIN(key 1)/CLOSE at start | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SPM083' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Cancel a booking | No per-school, per-payer or per-booking re-check in the staged screen source | Access is otherwise enforced by the calling menu and IBM i object authority |
| The cancellation itself | No password, ticket, or re-check in the staged source | The detail program SPM084 is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SPM083' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs
  in the user's interactive job.
- Unlike the sibling entry module S700 (SPM990), this screen has no
  school/store field and no per-school authorization check inside the screen
  program; the only authorization visible in the staged source is the SGM580
  entry check.
- The menu control chain and the system date record read on the screen are
  not gates (their miss indicators are never tested).
- The user's internal number (from the access check) is passed to the detail
  screen on accept, so SPM084 can perform its own per-user checks (Unable to
  determine from source code -- not staged).

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source,
including original spacing.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Payer Number cannot be blank ! | Payer number is zero (blank) on a screen pass |
| 2 | Payer Number not exist, please check ! | Payer not in the organization payer master |
| 3 | Payer has no BOOKING to cancel, please check ! | Payer has no booking header in status 'W' |
| 4 | Studio Booking Batch already process, CANCEL not allow ! | Defined in the message table, but not shown by any active code: the code that used to show it (the billed-booking rejection) is commented out as of the 23 September 2013 change (BR-008) |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Detail screen not staged | SPM084 (the cancellation detail screen) is not staged; everything that actually performs the cancellation -- screens, fields, validations, files written -- is Unable to determine from source code | BR-009, BR-010; US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | BR-006; US-003 |
| Booking file definitions not staged | SPMPAX, SROHDRL1 and SRODTL layouts and full keys are not in staging; field lists beyond the names referenced by this program (payer name, customer number, booking status, booking number, invoice number) cannot be documented, and the business meaning of the booking status code 'W' is Unable to determine from source code | BR-005 to BR-008; US-002, US-004 |
| Billed-booking rejection retired at this screen | As staged, a booking that already carries an invoice number is no longer rejected here (the rejection code is commented out); the program note says the check will be added in SPM084, which is not staged: whether billed bookings are in fact blocked anywhere before the cancellation is performed is Unable to determine from source code | BR-008; US-004 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return from the detail screen clears the fields and re-displays the first screen | BR-010; US-007 |
| Defensive dead branch | The ELSE arm of the payer existence check (payer zero leading to the "cannot be blank" message) can never be reached because the earlier payer-zero check already leaves the pass; harmless but dead | BR-004, BR-005; US-002 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set, including the booking scan, before re-display; errors can appear without an accept attempt | BR-004 to BR-007; US-005 |
| Command key wiring not visible | The staged display file definition does not carry the option that ties the CF01/CF02/CF07 command fields to the program's return-key indicators (the sibling S700 screen definition does); how Cmd 01/02/07 set those indicators is Unable to determine from source code | BR-006, BR-009, BR-011; US-003, US-006, US-007 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank (the computed time goes to a program field that no screen field shows) | BR-003; US-001 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the system date record read (open/chain/close) consumes no field | BR-003; US-001 |
| CLP has no error handling | No MONMSG and no result check around the access call beyond the cancel code; the controller ends silently on a failed check | BR-001; US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 13 lines, column 5 on 16 lines) are invalid bytes in the staged copy; the logic was verified from column 7 onward (188 lines, 61 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SPM084 and SPM064** so the cancellation detail
   screen and the payer search can be documented and tested before any
   replacement is scoped.
2. **Re-establish the billed-booking check deliberately**: the "already
   process" rejection was commented out and pushed to the next screen;
   document (or re-implement) where a billed booking is actually blocked, so
   a cancel-after-billing cannot slip through.
3. **Document the booking status codes**: replace the undocumented 'W'
   status test with named booking states (for example Waiting / Billed /
   Cancelled).
4. **Remove the dead code**: the unreachable 'TA' branch, the unreachable
   payer-zero ELSE arm, the dead date computation, and the unused system
   date record read.
5. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
6. **Replace the shared date utilities** (DAT508, DAT507) with native IBM i
   date handling.
7. **Fill the time area** (or remove it) so the screen's "Time:" label is
   not misleading, and add a label for the customer number displayed under
   the payer line.
8. **Add controller error handling** (MONMSG) so a failed access check or an
   abnormal end of the screen program is visible to the user.