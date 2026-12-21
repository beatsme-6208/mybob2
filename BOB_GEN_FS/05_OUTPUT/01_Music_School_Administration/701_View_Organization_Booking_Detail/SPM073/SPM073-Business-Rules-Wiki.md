# View Organization Booking Detail

## Business Rules Wiki (Business View)

> **Module:** View Organization Booking Detail (SPM073CL / SPM073)
> **Module (S No):** S701
> **System:** Yamaha Music (Asia) AS/400 -- Music School Administration
> **Source staged folder:** 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail
> **Staged source files:** SPM073CL (CL, 31 lines), SPM073 (RPG, 160 lines), SPM073FM (DSPF, 57 lines)
> **Document Standard:** Business View v2 -- business terms only; no program field names or indicator numbers in prose
> **Version:** 2.0 | December 2026 | Document date: 2026-12-21

## About This Document

This wiki describes, in business terms, how the **View Organization Booking Detail**
module works: who may use it, what it does on each screen pass, what it checks,
which files it reads, which programs it calls, and where the staged source shows
gaps, dead code, or anomalies.

The description is written **exactly as found** in the staged source. Where the
source is inconsistent (for example, the staged display file does not define the
same command keys the staged program tests), the document records both facts and
flags the mismatch instead of silently choosing one over the other. Where a
behaviour cannot be proven from the staged source, it is written as:
"Unable to determine from source code."

The module is a **single-screen gateway**. It does not itself show the studio
booking detail. It validates the payer the operator selects, displays the
payer's name and linked customer number, and then hands the operator over to the
booking detail screen (a separate program) for the actual viewing.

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

The module belongs to the **Music School Administration** system of Yamaha Music
(Asia) on the AS/400 (IBM i). It is part of the **organization studio booking
family**:

| S No | Menu name | Role in the family |
|---|---|---|
| S700 | Organization Studio Booking Entry (SPM990) | Key new organization studio bookings |
| S701 | View Organization Booking Detail (SPM073) -- this module | Select a payer, then view the studio booking detail |
| S702 | Print StudioBooking Debit Note (SPM068 family) | Print the debit note (twin family; see section 11) |

Business purpose: an authorized clerk selects an organization payer (by number,
or via the payer search) and confirms the selection. The module then opens the
studio booking detail screen for that payer, where the operator reads the
booking information.

Operating characteristics, as found in the staged source:

- One screen only. Three commands: **Cmd 01 = Return**, **Cmd 02 = Payer Search**, **Cmd 07 = Accept**.
- The screen shows the current date (word-form date with century) and the current time.
- The screen shows the payer number, the payer name, and the linked customer number once a valid payer is selected.
- The module is **read-only** against every file it opens: it never creates, changes, or deletes a record.
- No batch jobs are submitted. No reports are printed. Everything runs inside the operator's interactive job.
- A disabled (commented-out) part of the source originally checked whether the
  payer had any open bookings before allowing the detail view. As staged, this
  check is not active (see rule BR-11 and section 11).

## 2. How to Access This Module

1. The operator chooses the **View Organization Booking Detail** menu option.
   The menu system starts the entry program (SPM073CL) and passes the
   operator's internal user number to it.
2. The entry program first establishes the operating user ID, then calls the
   central authorization program (SGM580) with:
   - user group **SCH**
   - the operating user ID
   - minimum authorization level **1**
   - the program name **'SPM073'** (the module's own name -- no name substitution)
3. If the authorization result is not **OK**, the entry program stops silently.
   No message is displayed and the screen never appears.
4. If authorized, the entry program starts the screen program (SPM073) and
   passes the internal user number. The selection screen is displayed.

There is no other entry path in the staged source. The module is not called by
any other staged program (the detail screen program SPM076 is not staged, so
what calls it cannot be proven -- see section 11).

## 3. User Stories

A complete user-story set (with acceptance criteria) is maintained in
**SPM073-User-Stories.md** (embedded in section 9 of the functional
specification). The principal stories in one line each:

- As an authorized clerk I choose the module from the menu so that I can look at an organization's studio bookings.
- As an authorized clerk I am stopped (silently) if I am not authorized for this program, so that only trained users reach the screen.
- As a clerk I key a payer number so that I can identify the organization whose bookings I want to see.
- As a clerk I use the payer search (Cmd 02) so that I can find a payer number I do not have memorized.
- As a clerk I see the payer name and linked customer number next to the payer number so that I can confirm I have the right organization.
- As a clerk I press Accept (Cmd 07) so that the booking detail screen opens for that payer.
- As a clerk I am returned to the payer selection screen with the fields cleared after I finish viewing a payer, so that I can check the next payer.
- As a clerk I press Return (Cmd 01) so that I can leave the module.
- As a clerk I see a red error line telling me exactly what is wrong (blank payer, unknown payer) so that I can correct my entry.

## 4. Business Rules

Rules are numbered BR-xx. Each rule states the behaviour as found in the staged
source. "Indicator" and field-level detail is deliberately excluded from the
prose per the Business View standard; the mapping to code is kept in the
functional specification (section 23, Technical Observations).

### BR-01 Authorization is checked once, at entry

The entry program calls SGM580 once with user group **SCH**, minimum level
**1**, and program name **'SPM073'**. Any result other than OK ends the module
before the screen is shown. No re-check happens on later screen passes.

### BR-02 The internal user number is carried through the whole session

The internal user number received from the menu is stored in the screen program
and is later passed unchanged to the booking detail screen. The module never
re-reads or re-validates it after entry.

### BR-03 The screen date and time are set once, at start

At program start the current date is formatted into a word-form date including
the century (via the date utility DAT508) and the current time is taken. A
second date conversion (DAT507, day-month-year to year-month-day) is performed
into a working field that is never used anywhere later in the program -- it is
a dead computation left in the source.

### BR-04 The screen is a fixed three-command screen

Cmd 01 = Return, Cmd 02 = Payer Search, Cmd 07 = Accept (as printed on the
screen legend). The screen also carries the program ID in the top-left corner,
a control centre reference, the date, the time, a red error line (row 20), and
a control-script field.

### BR-05 A payer number is mandatory before the detail screen can open

If the payer number is zero (blank) when the operator tries to proceed, the
module shows **"Payer Number cannot be blank !"**, locks the payer field for
editing (the lock is released on the next screen pass), and redisplays the
screen. The detail screen is not opened.

### BR-06 The payer must exist in the organization payer master

If the payer number entered (or returned by the payer search) is not found in
the payer master (SPMPAX), the module shows **"Payer Number not exist, please
check !"**, clears the displayed payer name, locks the payer field, and
redisplays the screen. The detail screen is not opened.

### BR-07 Payer details are always re-derived from the payer master

Whenever a payer number is accepted as non-zero, the module chains the payer
master and refreshes both displayed values from it: the payer name and the
linked customer number (the customer number stored on the payer record). The
displayed values are never trusted from the screen. A second, defensive check
for the blank-payer case exists in the code but is unreachable because rule
BR-05 already redirects the program; it is documented here as found, not as
behaviour.

### BR-08 Cmd 02 opens the payer search and re-validates the result

On Cmd 02 the module calls the payer search program (SPM064), passing the payer
number field. When the search returns, the module chains the payer master with
the returned number; if found, the payer name and linked customer number are
refreshed on the screen. If the returned number is not found in the payer
master, the search block takes no corrective action of its own; control falls
through to the mandatory-payer check (BR-05) and, if the number is non-zero and
unknown, to the existence check (BR-06). The search program itself is not in
the staged source; its exact interaction is "Unable to determine from source
code."

### BR-09 Cmd 07 (Accept) hands over to the booking detail screen

Only when the Accept command is given does control leave the validation block.
The module then calls the booking detail screen program (SPM076), passing
exactly two values in this order: (1) the internal user number, (2) the payer
number. Nothing else is passed.

### BR-10 After the detail screen returns, the session either ends or restarts clean

When SPM076 returns control:

- If it signals exit (the program's exit key code), this module terminates immediately and returns to the menu.
- Otherwise the module clears the payer number, payer name, and linked customer number and redisplays the selection screen, ready for the next payer.

The exit signal is a two-character key code field shared with the detail
screen; the detail program is not staged, so which of its keys produce the exit
signal is "Unable to determine from source code."

### BR-11 The open-booking (O/S) check is disabled in the staged source

In two places (after the payer search result, and after the direct
validation) the source contains a fully commented-out block that would chain
the student invoice view (SPMIVHL1) keyed by payer number and student type and,
if a record is found, reject the operator with **"Payer has no Booking to View,
please check !"** and relock the payer field. A further commented-out factor
would have combined the payer name with a blank test. Because all of these
lines are column-7 commented out, **message 03 can never fire**, and the
module does not check whether the payer actually has anything to view before
opening the detail screen. This is twin-family residue: the same commented-out
block appears in the sibling studio booking programs. The original business
intent (do not open the detail screen for a payer with no open booking) is
preserved here for the record.

### BR-12 The organization-customer checks are dead code

Two more error messages exist in the message table --
**"This is not Organization Customer, please check !"** (04) and
**"This customer has record in StudioBooking, key in by Payer!"** (05) -- but
no active line of code references them. They have no trigger as staged. They
belong to the same commented-out/removed organization-customer verification
logic and are documented as dead (twin-family residue).

### BR-13 The module is strictly read-only

The screen program opens the payer master, the student invoice view, the menu
control file, and the current date file in input-only mode. No update, insert,
or delete operation exists anywhere in the staged source. The module can never
damage master data.

### BR-14 Menu control and current date files are read at start, and their results are not acted on

At start the program chains the menu control file and then opens, chains, and
closes the current date file. Both chains use a not-found indicator, and that
indicator is **never tested anywhere** in the program. If either file is
missing its record, the program simply continues; no message is shown. The
purpose of these two reads cannot be proven from the staged source (Unable to
determine from source code) -- they appear to be family boilerplate.

### BR-15 As staged, the display file and the program disagree on the command keys

The staged display file (SPM073FM) defines screen keys Cmd 01, Cmd 02 and
Cmd 07 that set indicators 1, 2 and 7. The staged program tests key indicators
11, 12 and 17 (the KA/KB/KG family) for Return, Payer Search and Accept
respectively. **As the two staged files stand, none of the three commands can
ever be recognised by the program**, and the program's "not-Accept" guard would
redisplay the screen on every pass. This document records the intended
behaviour from the program logic (the three commands above) and flags the
staged-file mismatch as the module's principal anomaly. The live display file
in the production library may differ from the staged copy; this cannot be
verified from the staged source (Unable to determine from source code).

### BR-16 There is no batch, print, or report activity

The entry program contains no job submission (no SBMJOB, no SBMPGM), no message
queue signalling (no MSGJOBQ), and no call to the shared job-submit utility.
The display file carries a print keyword, but no output procedure exists in
the staged display file, so nothing can be printed from this module.

## 5. Process Flow

Narrative: the entry program authenticates the user and starts the screen
program with the internal user number. The screen program performs its start-up
reads (menu control, current date file, date/time formatting), then enters its
main loop. Each loop pass displays the selection screen, clears the previous
field lock and error message, and waits for a command.

- **Cmd 01 (Return):** the program records the exit code and ends.
- **Cmd 02 (Payer Search):** the payer search program is called; the returned
  number is re-validated against the payer master and the name and linked
  customer number are refreshed when found.
- **No command / other:** the blank-payer check and the payer-existence check
  run in order; on failure an error message is shown, the payer field is
  locked, and the screen is redisplayed.
- **Cmd 07 (Accept), with a valid payer:** the detail screen program is called
  with the internal user number and the payer number. On return, an exit
  signal from the detail screen ends the module; any other return clears the
  payer fields and restarts the selection loop.

```mermaid
flowchart TD
    A[Menu option selected] --> B[Entry program starts]
    B --> C[Authorization check via SGM580]
    C --> D{Authorized}
    D -- not OK --> Z1[Module ends silently]
    D -- OK --> E[Screen program starts with internal user number]
    E --> F[Start-up reads: menu control, current date file, date and time]
    F --> G[Display selection screen, clear lock and error line]
    G --> H{Command}
    H -- Cmd 01 Return --> Z2[Record exit code and end module]
    H -- Cmd 02 Payer Search --> I[Call payer search program]
    I --> J{Returned payer found in payer master}
    J -- found --> K[Refresh payer name and linked customer number]
    J -- not found --> L[Fall through to payer checks]
    K --> L
    L --> M{Payer number non-zero}
    M -- zero --> E1[Error: Payer Number cannot be blank, lock field, redisplay]
    M -- non-zero --> N{Payer exists in payer master}
    N -- not exist --> E2[Error: Payer Number not exist, clear name, lock field, redisplay]
    N -- exist --> O[Refresh payer name and linked customer number]
    E1 --> G
    E2 --> G
    O --> P{Accept command given}
    P -- no --> G
    P -- yes --> Q[Call booking detail screen with user number and payer number]
    Q --> R{Detail screen returned exit signal}
    R -- yes --> Z3[End module, return to menu]
    R -- no --> S[Clear payer number, name, customer number]
    S --> G
```

Note on the diagram: it represents the behaviour defined by the staged program
logic. The staged display file mismatch (BR-15) means the command branches are
not reachable with the two staged files exactly as they stand.

## 6. Validation Rules

All checks run in the screen program on every screen pass, after the screen is
displayed. The field lock (payer field) is cleared before each display pass and
the error line is blanked at the same point; a failed check locks the payer
field for the next pass and redisplays the screen.

| # | Condition checked | Result when it fails | Screen message (verbatim) |
|---|---|---|---|
| V1 | Payer number is not zero | Lock payer field, redisplay | "Payer Number cannot be blank !" |
| V2 | Payer number exists in the payer master | Clear payer name, lock payer field, redisplay | "Payer Number not exist, please check !" |
| V3 (disabled) | Payer has an open booking record in the invoice view | Would lock payer field and redisplay | "Payer has no Booking to View, please check !" -- **unreachable, block is commented out (BR-11)** |

Messages 04 and 05 have no check attached to them at all (BR-12).

## 7. Data Entities

Business terms only. The full physical layout is in the ERD document
(SPM073-ERD.md).

| Business entity | Physical file | How this module uses it |
|---|---|---|
| Organization Payer | SPMPAX | Chained (read) by payer number, after payer search and before accept. Supplies the payer name and the linked customer number displayed on screen. File definition is not staged; layout is known only from the fields the program references. |
| Student Invoice View | SPMIVHL1 (view on SPMIVH) | Declared, keyed by payer number plus a student-type constant. Used only in commented-out code (BR-11); the staged layout confirms it is a view of active invoices only. |
| Menu Control | MENUCTL | Chained once at start. The not-found result is never acted on (BR-14). Definition not staged. |
| Current Date | INVDAT | Opened, chained, and closed at start. The not-found result is never acted on (BR-14). Definition is staged (single-record date control file). |
| Studio Booking Detail screen | (program SPM076, not a file) | Called on accept with the user number and payer number. Not staged. |
| Payer Search | (program SPM064, not a file) | Called on Cmd 02 with the payer number. Not staged. |

The display file SPM073FM is a screen definition, not a data entity. It
references the INVMST file by name only (screen reference clause); no program
opens INVMST.

## 8. External Interfaces

| Interface | Type | Direction | Details as found |
|---|---|---|---|
| Menu system | Caller | In | Passes the internal user number to the entry program. |
| SGM580 | Program call | In/Out | Authorization: group SCH, user ID, minimum level 1, program 'SPM073'; returns a cancel code (OK or not), user level, school number, special level. |
| SPM064 | Program call | In/Out | Payer search (Cmd 02); the payer number field is passed. Program not staged. |
| SPM076 | Program call | Out | Booking detail screen (Accept); receives the internal user number, then the payer number. Program not staged. |
| DAT508 | Subprogram call | In/Out | Formats the current date into the screen date with century. Available (CTLSRC/_SUBPROGRAMS). |
| DAT507 | Subprogram call | In/Out | Converts a date day-month-year to year-month-day into a working field that is never used (BR-03). Available (CTLSRC/_SUBPROGRAMS). |
| MENUCTL file | File read | In | One chain at start, result untested (BR-14). |
| INVDAT file | File read | In | Open, chain, close at start, result untested (BR-14). |
| SPMPAX file | File read | In | Chained by payer number for existence and display refresh. |
| SPMIVHL1 view | File read | In | Declared; referenced only by commented-out code (BR-11). |

No outbound messages, no batch jobs, no spooled files.

## 9. Security and Authorization

- **Single authorization point:** SGM580 in the entry program, group **SCH**, minimum level **1**, program name **'SPM073'** (its own name; the module has no name-substitution quirk).
- **Silent denial:** a non-OK cancel code ends the module with no message. The operator simply does not get a screen.
- **User identification:** the operating user ID is retrieved from the system profile (RTVUSRPRF) and passed to SGM580; the internal user number from the menu is what the screen program carries and forwards.
- **No secondary checks:** the screen program performs no further authorization, no school-level validation of the operator (the school number returned by SGM580 is not used by this module), and no record-level security.
- **Data exposure:** the screen displays payer name, payer number and linked customer number. The detail screen (not staged) controls what else is seen.
- **Read-only guarantee:** the module cannot alter any record (BR-13), so the blast radius of a mis-authorized user is limited to viewing.

## 10. Error Messages

All messages are displayed on the red error line (row 20, column 9, up to 60
characters) at position 15 from the left.

| No | Message (verbatim) | Trigger as staged |
|---|---|---|
| 01 | Payer Number cannot be blank ! | Payer number is zero when the operator proceeds (V1); also defined as the fallback of a second, unreachable blank-payer guard. |
| 02 | Payer Number not exist, please check ! | Payer number not found in the payer master (V2). |
| 03 | Payer has no Booking to View, please check ! | **No trigger -- the only code that raises it is commented out (BR-11).** |
| 04 | This is not Organization Customer, please check ! | **No trigger -- dead message (BR-12).** |
| 05 | This customer has record in StudioBooking, key in by Payer! | **No trigger -- dead message (BR-12).** |

No messages are written to any message queue. There are no informational or
success messages; a successful accept simply moves to the detail screen.

## 11. Known Gaps and Business Risks

1. **Staged display file / program key mismatch (principal anomaly).** SPM073FM
   defines keys that set indicators 1/2/7; the program tests 11/12/17 (BR-15).
   With the staged files exactly as they stand, no command works. The live
   display file may differ; it cannot be verified from the staged source.
   Business risk: any recompile or rebuild from the staged sources only would
   produce a screen with dead keys.
2. **Payer search program (SPM064) not staged.** The exact behaviour of Cmd 02
   beyond the call and the re-validation is unprovable.
3. **Booking detail program (SPM076) not staged.** What the operator actually
   sees after Accept, and which of its keys signal exit back here (BR-10), is
   unprovable.
4. **Payer master definition (SPMPAX) not staged.** The key definition and full
   layout are unprovable; only the fields the program references (payer name,
   linked customer number) are documented.
5. **Open-booking check disabled (BR-11).** The business rule "do not open the
   detail screen for a payer with no open booking" is not enforced as staged.
   Operators can open the detail screen for any valid payer, including payers
   with nothing to view.
6. **Organization-customer verification removed (BR-12).** Whether the payer is
   an organization customer is not verified; the two messages that used to
   guard this are dead.
7. **Untested chain results (BR-14).** Missing menu-control or current-date
   records fail silently; there is no audit trail of the failure.
8. **Twin-family residue.** This module belongs to the same source family as
   the S702 print module (the staged sibling SPM068.RPG is the same size with a
   small number of differing bytes). Commented-out blocks, dead messages, and
   the dead 'TA' key branch (a fourth, unused key code) are inherited residue
   and are candidates for cleanup on any modernisation.
9. **Dead 'TA' branch.** After the detail screen returns, the code contains a
   final branch on a key code 'TA' that can never execute because the preceding
   if/else already redirects on every path. Documented as found; no behaviour
   depends on it.
10. **Corrupted change-marker bytes.** The staged RPG contains 22 high bytes
    (rendered as replacement characters) in the sequence-number columns of
    otherwise active lines. They are change markers from the source maintenance
    system, not comments; none of the affected lines is inactive.

## 12. Considerations for Modernisation

- **Rebuild the key contract in one place.** A modern UI would define the
  commands (Return / Search / Accept) once, bound to both the screen and the
  handler, eliminating the whole class of BR-15 mismatch.
- **Payer pick-list.** Replace free entry plus a separate search program with
  an autocomplete picker against the payer master, which makes BR-05/BR-06
  failures essentially impossible and removes the need for the field lock.
- **Decide the business position on BR-11/BR-12.** Either restore the
  open-booking and organization-customer checks (if the business still wants
  them) or formally delete the dead messages and commented blocks. The current
  state -- messages present, logic absent -- is the worst of both.
- **Drop the untested start-up chains (BR-14)** or give them a defined failure
  message; silent tolerance of missing control records hides environment
  problems.
- **Remove dead code paths** (the unreachable blank-payer fallback, the dead
  'TA' branch, the unused date conversion) during any rewrite so that the
  business rule set in this wiki matches the code one-to-one.
- **Carry the handoff contract explicitly.** The two-value handoff to the
  detail screen (user number, payer number) should become a documented, typed
  interface so that the detail screen can be modernised independently.
