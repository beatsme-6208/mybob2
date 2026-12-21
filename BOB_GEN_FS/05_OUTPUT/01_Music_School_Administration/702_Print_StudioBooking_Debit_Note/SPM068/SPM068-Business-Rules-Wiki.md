# Print StudioBooking Debit Note
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This Business Rules Wiki (Business View) documents the module **Print StudioBooking Debit Note**
(module S702, called program SPM068CL / main program SPM068) of the Yamaha Music (Asia)
Music School Administration System running on the AS/400 (IBM i). It is written in plain
business language for business owners and functional analysts.

The module is the entry screen of a two-screen procedure that produces a debit note for an
organization studio booking. The user enters (or searches for) a payer, the program validates
the payer against the payer master and an active-invoice check, and then hands control to a
second screen (program SPM069) which performs the actual studio-booking debit note
processing. The staged source for the second screen is not available, so that part of the
behaviour is documented as "Unable to determine from source code." where applicable.

Document standard: Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md).
Source of truth: staged source folder 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note
(SPM068.RPG 160 lines, SPM068CL.CLP 31 lines, SPM068FM.DSPF 57 lines).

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

Purpose: allow an authorized school user to select a payer (an organization customer) and
proceed to the studio-booking debit note screen, so that a debit note can be produced for
that payer's organization studio booking. The module is interactive (no batch job is
submitted by the staged entry point).

| Program | Type | Purpose |
|---|---|---|
| SPM068CL | CLP (controller) | Derives the invoking user, runs the school-user authority check (SGM580), and starts the main program only if authorised |
| SPM068 | RPG (main program) | Screen 1: payer entry, payer validation, active-invoice gate; then calls screen 2 (SPM069) |
| SPM068FM | Display file (DDS) | Single record format (SCRN1), 24 x 80, payer entry screen (green-screen title: 'Print OrganizationStudioBookingDebitNote') |
| SPM064 | RPG (called) | Payer search sub-screen, invoked by Cmd 02. NOT STAGED -- behaviour: Unable to determine from source code. |
| SPM069 | RPG (called) | Screen 2: studio-booking debit note processing/print. NOT STAGED -- behaviour: Unable to determine from source code. |
| SGM580 | RPG (utility) | School user authority level check (available, staged in _SUBPROGRAMS) |
| DAT508 | RPG (utility) | Returns the current system date with century (shared utility, CTLSRC/MMSRC) |
| DAT507 | RPG (utility) | Date format conversion (shared utility, CTLSRC) |

## 2. How to Access This Module

The user selects the menu option "Print StudioBooking Debit Note" from the calling menu.
The menu number is not recoverable from the staged sources (the local CSV mirror for this
batch carries no menu-number column); the module identity used throughout these documents
is the menu name "Print StudioBooking Debit Note" (module S702).

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Print StudioBooking Debit Note | SPM068CL |

Access requires a school user profile that passes the SGM580 authority check at minimum
level 1 for program name 'SPM068' (see section 9).

## 3. User Stories

See the companion document SPM068-User-Stories.md.

| Story | Title |
|---|---|
| US-001 | Be authorised as a school user before the module runs |
| US-002 | See the payer entry screen with my screen name, date and clock |
| US-003 | Enter a payer number and have it validated |
| US-004 | Search for a payer via the payer search screen |
| US-005 | Be blocked when the payer already has an active invoice |
| US-006 | Proceed to the studio-booking debit note screen for the payer |
| US-007 | Process the next payer in the same session |
| US-008 | Leave the module without producing anything |

## 4. Business Rules

### BR-001: School user authorisation is required before the module runs
The controller derives the invoking user profile, calls the school-user authority program
(SGM580) with the school environment, a minimum level of 1, and the program name 'SPM068'.
If the authority check does not return a cancel code of 'OK', the controller ends and the
main program is never started.
Source: SPM068CL.CLP lines 13, 20-23.

### BR-002: The menu item number is passed from the controller to the main program
The authority call returns a menu item number to the controller; the controller passes that
number as the single parameter to the main program, which receives it and uses it to load
the menu control record.
Source: SPM068CL.CLP line 29; SPM068.RPG lines 22, 24.

### BR-003: The menu control record for the menu item must exist
The first lookup after start is the menu control master, keyed on the menu item number.
When the record is found, its screen name is shown on the payer entry screen. The staged
program defines no error handling for a missing menu control record (the failure indicator
is raised but no handling routine exists in the staged source), so the runtime behaviour in
that case is: Unable to determine from source code.
Source: SPM068.RPG line 24; SPM068FM.DSPF line 40.

### BR-004: A start-up validation lookup is performed against an unstaged table
At start the program opens, chains, and closes a keyed table file (INVDAT) before any
screen is displayed. The table definition is not staged and the business purpose of this
lookup is: Unable to determine from source code.
Source: SPM068.RPG lines 26-28.

### BR-005: The current system date with century is displayed, and the screen clock refreshes every 60 seconds
The system date with century is obtained from the date utility (DAT508), re-formatted
through the date conversion utility (DAT507; the staged call passes DMY as the input format
and YMD as the output format), and displayed on the screen in a DD/MM/YYYY-style date field.
The on-screen time is refreshed by a 60-second timer.
Source: SPM068.RPG lines 31-40 and 33; SPM068FM.DSPF lines 45-47 and 35.

### BR-006: The payer number must not be blank (zero)
On a normal accept of the entry screen, if the payer number is zero (blank), the message
"Payer Number cannot be blank !" is shown and the user is returned to the entry screen.
Source: SPM068.RPG lines 87-92; message 01 (SPM068.RPG line 156).

### BR-007: The payer is checked against the payer master (SPMPAX) -- branch handling as found is inverted relative to the message text
Both after a Cmd 02 payer search and on a normal accept, the payer number is looked up in
the payer file, keyed on payer number and a record type of '0'. As the staged source
stands: when the payer record is NOT found, the payer name and customer number fields are
(re)populated from the file record area (blank after a failed lookup) and processing
continues; when the payer record IS found, the payer name is cleared and the message "Payer
Number not exist, please check !" is shown, even though the message text says the payer
does not exist. The found/not-found handling appears to be swapped relative to the message
text; this module is a copy/paste twin of SPM073 (same byte size, 93 differing bytes) and
this pattern is consistent with a copy defect from the sibling. The intended rule is:
Unable to determine from source code.
Source: SPM068.RPG lines 65-70 and 96-114; message 02 (SPM068.RPG line 157).

### BR-008: A payer with an active invoice record cannot proceed (the "O/S" gate)
Both paths check the active invoice-header logical view (SPMIVHL1 over physical file
SPMIVH, selection: invoice status 'A' = active, i.e. active/outstanding invoices only),
keyed on payer number and record type '0'. If a record IS found, the message "Payer has no
Debit Note to print, please check !" is shown and the user is returned to the entry screen;
only a payer with no active record in this view can advance. Business reading: a payer who
already has an active (outstanding) invoice is not permitted to have a new studio-booking
debit note produced; the exact business semantics of the gate are: Unable to determine
from source code.
Source: SPM068.RPG lines 74-83 and 118-123; SPMIVHL1.lf lines 1-7; message 03 (SPM068.RPG line 158).

### BR-009: The record type used in lookups is fixed to '0'
The record-type component of the lookup key is initialised once, to '0', at program start
and is not changeable by the user. It applies to both the payer master lookup and the
active-invoice lookup.
Source: SPM068.RPG lines 42 and 44-46.

### BR-010: Cmd 02 opens the payer search sub-screen
Cmd 02 (Payer Search) calls the payer search program (SPM064), passing the payer number
field to and from it. After the search returns, the payer is checked against the payer
master and then through the active-invoice gate; if it passes, the program advances
directly to the studio-booking debit note screen (SPM069). SPM064 is not staged: its
behaviour is: Unable to determine from source code.
Source: SPM068.RPG lines 62-85.

### BR-011: Accept advances to the studio-booking debit note screen (SPM069)
When validation passes, the program calls SPM069, passing the menu item number and the
payer number. SPM069 (screen 2) is not staged, so the actual debit note production,
printing and confirmation behaviour are: Unable to determine from source code. The green
screen of this module is titled 'Print OrganizationStudioBookingDebitNote'.
Source: SPM068.RPG lines 129-132; SPM068FM.DSPF lines 29-30.

### BR-012: After screen 2 returns, the user can process the next payer or end
If the user presses the return key (Cmd 01) after screen 2 has returned, the program ends.
Any other key resets the payer number, payer name and customer number fields and re-displays
the entry screen so the next payer can be processed.
Source: SPM068.RPG lines 134-146.

### BR-013: Cmd 01 returns and ends the session
Cmd 01 (Return) on the entry screen ends the program without producing any debit note.
Source: SPM068.RPG lines 55-58 and 148-150.

### BR-014: Validation errors are displayed on screen and highlight the entry row
Error messages are placed in a 60-character red screen field at line 20. The error
highlight state is cleared at the start of every screen display; when a validation fails,
the payer entry row is displayed with a highlight attribute on the next screen so the user
sees where to correct.
Source: SPM068.RPG lines 52-53 and 76-78 (error-setting points); SPM068FM.DSPF lines 38-39 and 54-55.

### BR-015: Two defined messages are not used by this program
Messages 04 ("This is not Organization Customer, please check !") and 05 ("This customer has
record in StudioBooking, key in by Payer!") are defined in the program's message table but
are not referenced anywhere in the staged logic. They presumably belong to the screen-2
program (SPM069, not staged).
Source: SPM068.RPG lines 159-160.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Print StudioBooking Debit Note selected] --> B[Controller derives invoking user profile]
    B --> C{SGM580 school user check returns OK}
    C -- no --> X1[Controller ends, module does not start]
    C -- yes --> D[Main program starts with the menu item number]
    D --> E[Load menu control record for the menu item]
    E --> F[Open and chain validation table INVDAT then close it]
    F --> G[Get system date with century, reformat it, start 60 second clock timer]
    G --> H[Screen 1: payer entry loop]
    H --> I{Command key pressed}
    I -- Cmd 01 Return --> Z[End program]
    I -- Cmd 02 Payer Search --> J[Payer search screen SPM064 returns payer number]
    J --> K{Payer found in payer master SPMPAX}
    K -- no --> M[Payer name and customer number fields repopulated from record area]
    K -- yes --> N{Payer has an active invoice in SPMIVHL1}
    M --> N
    N -- yes --> O[Error 03: no Debit Note to print, highlight, back to entry]
    O --> H
    N -- no --> P[Screen 2 via SPM069: studio booking debit note processing]
    I -- Enter or Accept --> Q{Payer number entered}
    Q -- no --> R[Error 01: Payer Number cannot be blank]
    R --> H
    Q -- yes --> S{Payer found in payer master SPMPAX}
    S -- yes --> U[Error 02: Payer Number not exist, back to entry]
    U --> H
    S -- no --> V[Payer name and customer number fields repopulated from record area]
    V --> W{Payer has an active invoice in SPMIVHL1}
    W -- yes --> O
    W -- no --> P
    P --> Y{Key pressed after screen 2 returns}
    Y -- Return key --> Z
    Y -- any other key --> V2[Reset payer number, payer name, customer number]
    V2 --> H
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School user authority | SGM580 cancel code must be 'OK' (minimum level 1, program name 'SPM068') | Controller ends; main program never starts |
| Menu control record exists | Menu item number found in menu control master | Failure indicator raised; no handling routine in staged source -- Unable to determine from source code. |
| Payer number not blank | Payer number is not zero on normal accept | Message "Payer Number cannot be blank !" shown; back to entry screen |
| Payer master lookup (as staged) | Payer number and record type '0' in payer master | As found: payer FOUND in master raises "Payer Number not exist, please check !" and returns to entry; payer NOT found continues (apparent copy defect, see BR-007) |
| Active invoice gate | No active (status 'A') invoice-header record for payer number and record type '0' | Message "Payer has no Debit Note to print, please check !" shown; back to entry screen |
| Record type | Fixed to '0', not user-changeable | n/a |

## 7. Data Entities

Business names are used; the physical file name is shown in parentheses.

| Business Entity | Physical File | Role in This Module |
|---|---|---|
| Payer Master (payer number, record type, customer number, payer name) | SPMPAX | Payer validation; customer number and payer name displayed on screen. Not staged -- field list inferred from usage only |
| Invoice Header -- active view (payer number, record type, school number, invoice start date, invoice status 'A' active) | SPMIVH via logical view SPMIVHL1 | Active-invoice gate: blocks the payer when an active invoice exists. Logical view staged; physical file not staged |
| Menu Control (system name, centered name, short name, screen name, fast-path users) | MENUCTL | Supplies the screen name displayed on the entry screen; chained on the menu item number |
| Validation table (purpose unknown) | INVDAT | Opened, chained and closed at start. Not staged -- purpose: Unable to determine from source code. |
| Invoice Master (layout reference only) | INVMST | Referenced by the display file layout (REF(*LIBL/INVMST)); not staged; not directly read by the staged RPG |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority level check (called by the controller) | Available (staged in _SUBPROGRAMS; SCSRC) |
| SPM064 | Payer search sub-screen (Cmd 02) | Not found |
| SPM069 | Screen 2 -- studio-booking debit note processing | Not found |
| DAT508 | System date with century | Available (CTLSRC/MMSRC shared utility) |
| DAT507 | Date format conversion | Available (CTLSRC) |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| SPM068FMC (display file) | Payer entry screen; staged DDS source member is SPM068FM (name mismatch flagged in section 11) | Available (staged SPM068FM.DSPF) |
| MENUCTL | Menu control master (screen name) | Available (staged in _SUBPROGRAMS; CTLSRC) |
| INVDAT | Start-up validation table | Not found |
| SPMPAX | Payer master | Not found |
| SPMIVHL1 / SPMIVH | Active invoice-header logical view | Available (SPMIVHL1.lf staged in _SUBPROGRAMS; physical SPMIVH not staged) |
| INVMST | Display-file layout reference only | Not found |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Start the module | SGM580 school-user check: environment 'SCH', minimum level 1, program name 'SPM068', invoking user from RTVUSRPRF | Cancel code must be 'OK'; otherwise the controller ends before the main program starts |
| Use the module | Menu option must be available to the user (calling menu authority) | No further authorization is performed inside the staged RPG |
| Payer processing | None beyond the above | The program validates payer data integrity but performs no user-to-payer authorization in the staged source |

Risk note: the main program performs no re-check of user authority after the controller
gate; if the RPG were called directly (bypassing the controller), no SGM580 check would
apply. Access in that case would rely on the calling menu and IBM i object authority.

## 10. Error Messages

Messages are quoted verbatim from the program's message table (E-spec, ERR 1 15 60, message
field 60 characters at screen line 20).

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Payer Number cannot be blank ! | Normal accept with a blank (zero) payer number |
| 02 | Payer Number not exist, please check ! | As staged: shown when the payer IS found in the payer master (SPMPAX) -- apparent copy defect, see BR-007 |
| 03 | Payer has no Debit Note to print, please check ! | As staged: shown when an active invoice-header record (SPMIVHL1, status 'A') IS found for the payer -- the active-invoice gate, see BR-008 |
| 04 | This is not Organization Customer, please check ! | Defined but not referenced by the staged program (presumably used by SPM069, not staged) |
| 05 | This customer has record in StudioBooking, key in by Payer! | Defined but not referenced by the staged program (presumably used by SPM069, not staged) |

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Stories |
|---|---|---|
| Payer master branch inversion (BR-007) | As the source stands, a payer that EXISTS in the payer master triggers the "not exist" error, while a payer that does NOT exist passes through. This looks like a copy/paste defect inherited from the sibling program SPM073 (identical file size, 93 differing bytes). Until confirmed against the live system, the real-world behaviour of this gate is uncertain. | US-003 |
| Screen 2 not staged | The actual debit note production and printing happens in SPM069, which is not staged. The core business outcome of this module is therefore not fully documented. | US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; search behaviour is undocumented. | US-004 |
| INVDAT start-up lookup | A table (INVDAT) is opened, chained and closed at start with no visible use of the result in the staged logic; its purpose is unknown. | US-002 |
| Display file name mismatch | The RPG references display file SPM068FMC while the staged DDS source member is SPM068FM. The "C"-suffixed variant is not staged; behaviour is presumed identical. | US-002 |
| Staged file encoding artifacts | The staged RPG listing shows column-shifted spec types (spec character in column 6 instead of 7) and stray '?' characters in the change-mark area; these are staging/encoding artifacts and were interpreted accordingly. No col-7 '-' commented-out code exists in the 160-line listing (50 col-7 '*' comment lines). | All |
| Menu number not recoverable | The local CSV mirror for this batch carries no menu-number column, so the exact menu/option cannot be quoted. | US-001 |

## 12. Considerations for Modernisation

1. Reconcile the payer-master found/not-found handling (BR-007) against the live program
   and the sibling SPM073 before any re-implementation; the staged logic contradicts its own
   error message.
2. Stage SPM064 and SPM069 (and the SPMPAX, SPMIVH, INVDAT file definitions) to complete
   the functional picture of the debit note production flow.
3. Replace the two fixed error messages that contradict their triggers with messages that
   describe the actual condition (payer exists / active invoice outstanding).
4. Move the authority check and the payer/invoice gates into a single service layer instead
   of an interactive RPG loop, so the rules can be reused and unit-tested.
5. Remove unused message definitions (04, 05) from this program or document which screen
   they belong to.
6. Replace the GOTO-based screen loop (START/NXTSCR/END tags) with a screen flow that maps
   cleanly to a modern UI navigation model.
