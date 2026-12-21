# SPM068 -- Print StudioBooking Debit Note
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency Diagram | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Program Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.2 |

## Table of Contents
1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full Business Rules Wiki embedded)
9. User Stories (full User Stories document embedded)
9A. Embedded ERD (Business View) (full ERD document embedded)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

The module "Print StudioBooking Debit Note" (S702) lets an authorised school user select a
payer (organization customer) and, after two integrity gates, hand over to a second screen
(program SPM069, not staged) where the studio-booking debit note processing happens.

The staged entry point (SPM068CL) performs a school-user authority check via SGM580
(environment 'SCH', minimum level 1, program name 'SPM068') and starts the main program
SPM068 with the menu item number returned by the check. The main program is an
interactive two-stage loop:

- Stage 1 (staged): the payer entry screen (SCRN1). The user enters or searches a payer
  number (Cmd 02 calls the payer search program SPM064, not staged). The payer is checked
  against the payer master (SPMPAX) and against an active-invoice logical view
  (SPMIVHL1 over SPMIVH, status 'A' only). A payer with an active invoice record is
  blocked with the message "Payer has no Debit Note to print, please check !".
- Stage 2 (not staged): SPM069 is called with the menu item number and the accepted payer
  number. Its behaviour (debit note production/print) is: Unable to determine from
  source code.

After stage 2 returns, the user either ends the session (return key) or is returned to a
cleared entry screen to process the next payer.

No batch job is submitted by the staged entry point; the module is fully interactive.

Important anomaly: this module is a copy/paste twin of S701 (SPM073 "View Organization
Booking Detail") -- identical byte size (6481 bytes), 93 differing bytes. In the staged
SPM068 the payer-master found/not-found handling is inverted relative to the error message
text (a payer that IS found raises "Payer Number not exist, please check !"). This is
documented exactly as found in the source and flagged throughout; it is not "corrected".

### 1.1 Source Files Analyzed

| File | Lines | Staged Path | Role |
|---|---|---|---|
| SPM068CL.CLP | 31 | 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note/ | Controller: authority check, then starts main program |
| SPM068.RPG | 160 | 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note/ | Main program: payer entry screen, validation, screen-2 call |
| SPM068FM.DSPF | 57 | 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note/ | Display file source: record SCRN1 (24 x 80) |

Supporting staged definitions consulted (other module staging): MENUCTL.pf and
SPMIVHL1.lf in 01_SOURCE_FILE/_SUBPROGRAMS; SGM580 staged in 01_SOURCE_FILE/_SUBPROGRAMS.

### 1.2 Scope

In scope: everything provable from the three staged files of this module plus the staged
definitions above. Out of scope / not staged: SPM064 (payer search), SPM069 (screen 2),
SPMPAX, SPMIVH, INVDAT, INVMST, the SPM068FMC display file variant -- all marked "Not
found" in Appendix A and treated as "Unable to determine from source code." where their
behaviour would otherwise be required.

## 2. Program Overview

### 2.1 SPM068CL (CLP, controller, 31 lines)

Declares working variables, then:

1. Derives the invoking user profile (RTVUSRPRF of the returning user profile).
2. Calls SGM580 with parameters: 'SCH' (environment), the invoking user, minimum level 1
   (numeric 1 0), the menu item number (initialized 0, returned by the call), the user
   level (returned), the program name 'SPM068', the cancel code (returned), the string
   number (returned) and the special level (returned).
3. If the returned cancel code is not 'OK', jumps to the END label and the program ends
   without starting the main program.
4. Otherwise calls SPM068 with the menu item number as its single parameter, then ends.

No batch submission (no SBMJOB/SBMPGM), no date overrides, no message handling.

### 2.2 SPM068 (RPG, main program, 160-line staged listing)

Fixed-format OPM RPG. Control specs:

- H-spec: program header comments (Program Name SPM068, written 20 May 2011, description
  "Print Studio Booking Debit Note") and an error-message spec (ERR, message field 60
  characters, message text at offset 15) with five defined messages (01-05).
- F-specs (five): SPM068FMC (external display file, WORKSTN), MENUCTL (disk), INVDAT
  (disk, keyed), SPMPAX (disk, keyed), SPMIVHL1 (disk, keyed).
- I-spec: one data structure, the system data structure (program number, number of
  parameters, user profile at relative position 254-263).

Calculation spec sequence (as staged):

1. Entry point with one numeric parameter of 50 characters (the menu item number).
2. Chain MENUCTL on the menu item number; failure raises the 99 failure indicator
   (no handling routine exists in the staged source).
3. Open INVDAT, chain it, close it (purpose: Unable to determine from source code.).
4. Call DAT508 to obtain the system date with century into the screen date field.
5. Time the screen clock field at a 60-second interval.
6. Call DAT507 to reformat the date (input format parameter 'DMY', output format parameter
   'YMD', 80-character fields); move the result into the system-date working field.
7. Initialise the record-type field to '0'.
8. Set the chained-file key to (payer number, record type).
9. TAG START: display SCRN1; clear the field-change display condition and the error field.
10. If Cmd 01 (return) is pressed: mark the key as KA and go to TAG END.
11. If Cmd 02 (payer search) is pressed: call SPM064 passing the payer number; look the
    payer up in SPMPAX -- if not found, repopulate the customer number and payer name
    fields from the file record area (blank after a failed lookup); then look the payer up
    in SPMIVHL1 -- if an active record is found, set error 03, set the error-highlight
    state and return to START; otherwise go to TAG NXTSCR.
12. (Normal accept path) If the payer number is zero: set error 01, highlight, return to
    START.
13. If the payer number is not zero: look it up in SPMPAX -- if not found, repopulate the
    customer number and payer name fields from the record area; if found, blank the payer
    name, set error 02 ("Payer Number not exist, please check !"), highlight and return to
    START. (An ELSE branch for the zero case sets error 01; it is unreachable because step
    12 already returns on zero.)
14. Look the payer up in SPMIVHL1 -- if an active record is found: error 03, highlight,
    return to START.
15. If the KG key is pressed, return to START; otherwise fall through to TAG NXTSCR.
16. TAG NXTSCR: call SPM069 with the menu item number and the payer number.
17. After SPM069 returns: if the return key (KA) was pressed, go to TAG END; otherwise
    reset the payer number to zero, blank the payer name, reset the customer number and
    return to START.
18. If the TA key is pressed, return to START.
19. TAG END: set the termination indicator and return.

Message table (H-spec, verbatim): 01 "Payer Number cannot be blank !", 02 "Payer Number
not exist, please check !", 03 "Payer has no Debit Note to print, please check !", 04
"This is not Organization Customer, please check !", 05 "This customer has record in
StudioBooking, key in by Payer!" (04 and 05 are not referenced in the staged logic).

### 2.3 SPM068FM (DSPF, display file, 57 lines)

Single record format SCRN1: 24 lines x 80 columns (DSPSIZ(24 80 *DS3)), layout references
INVMST (REF(*LIBL/INVMST)), change-in-position default CS, message position line 24 in
the display spec (the RPG message field sits at line 20 column 9), PRINT and HELP
options. The display source also contains a comment mentioning a second record format
(SCRN2) that is not present in the staged extract.

Screen content: literal 'SPM068' at line 1; centered screen name field (78 characters)
from the menu control record at line 21; 'Date:' label and the system date field
(DD/MM/YYYY edit word) at line 1 right; 'Time:' label and the screen clock field at line
2 right; a red 60-character error message field at line 20; command-key help text at line
22 ("Cmd 01 = Return", "Cmd 02 = Payer Search", "Cmd 07 = Accept"); the 'Payer Number.:'
label; the payer number input field (8-digit numeric, yellow, line 8); the payer name
output field (40 characters, pink, line 8); and the customer number output field (9-digit
numeric, line 9). Command keys CF01, CF02, CF07 plus roll-up (88), roll-down (89), KEEP
and BLINK. Two display-attribute lines (right-intense / protect) are conditional on the
error-highlight display state (set on validation failure, cleared at each new display).

## 3. Functional Specification

### 3.1 Controller (SPM068CL)

The controller exists solely to gate the main program on school-user authority. It never
prompts and never transforms user data. On a failed authority check the session simply
ends; no message is issued by the staged controller (any user-facing message would come
from SGM580 itself, whose full source is staged separately).

### 3.2 Initialization (SPM068)

Before any screen is displayed the program: loads the menu control record for the menu
item number (supplies the screen name); performs the INVDAT open-chain-close (purpose
unknown); loads the current date with century and its reformatted copy; starts the 60-
second clock timer; fixes the record type to '0'; and sets the chained-file key to
(payer number, record type).

### 3.3 Payer Entry Screen Loop (SCRN1)

The main loop displays SCRN1, clears the previous error and highlight, and branches on
the command key pressed. Cmd 01 ends the program. Cmd 02 opens the payer search. A normal
accept validates and advances. The KG key re-displays the entry screen without advancing.

### 3.4 Payer Search Path (Cmd 02)

Cmd 02 calls SPM064 (not staged) with the payer number field, so the user can find and
pick a payer. On return, the payer is looked up in the payer master (as staged: the not-
found branch repopulates the customer number and payer name display fields from the
record area; the found branch performs no field updates), then the active-invoice gate
runs; passing it advances directly to stage 2 (SPM069).

### 3.5 Accept Path and Active-Invoice Gate

Normal accept: blank (zero) payer number raises error 01. A non-zero payer is looked up in
the payer master: as staged, a FOUND payer raises error 02 ("Payer Number not exist,
please check !") and blanks the payer name, while a NOT-FOUND payer repopulates the
customer number and payer name fields and continues. This is the twin-family anomaly
(flagged in section 23). Then the active-invoice gate: if SPMIVHL1 (active invoices only)
contains a record for the payer with record type '0', error 03 is shown; otherwise the
program advances to stage 2.

### 3.6 Screen 2 Hand-off (SPM069) and Next-Payer Loop

At TAG NXTSCR the program calls SPM069 with the menu item number and the payer number.
SPM069 is not staged: stage-2 behaviour is Unable to determine from source code. On
return, the return key (KA) ends the program; any other key resets payer number, payer
name and customer number and re-displays SCRN1 for the next payer. A final TA-key test
also loops back to SCRN1.

## 4. Logical Application Structure

| Layer | Component | Responsibility |
|---|---|---|
| Entry | SPM068CL | Authority gate (SGM580), parameter hand-off |
| Presentation | SPM068FMC / SCRN1 | Payer entry, validation messages, date/time display |
| Presentation | SPM064 (not staged) | Payer search sub-screen |
| Presentation | SPM069 (not staged) | Studio-booking debit note screen (stage 2) |
| Control | SPM068 main loop | Loop control, command-key routing, next-payer reset |
| Validation | SPM068 | Payer-master lookup, active-invoice gate |
| Utilities | SGM580, DAT508, DAT507 | Authority check, date retrieval, date conversion |
| Data | SPMPAX, SPMIVHL1/SPMIVH, MENUCTL, INVDAT | Payer master, active invoices, menu control, start-up table |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the menu option; the controller derives the user profile and calls
   SGM580 ('SCH', minimum level 1, program 'SPM068'). On a cancel code other than 'OK' the
   session ends.
2. The controller starts SPM068 with the menu item number.
3. SPM068 loads the menu control record (screen name), runs the INVDAT open-chain-close,
   loads the system date with century, reformats it, and starts the 60-second clock timer.
4. The payer entry screen displays. Cmd 01 ends the session.
5. Cmd 02 opens the payer search (SPM064, not staged); on return the payer is checked
   against the payer master and the active-invoice view; on success the program goes
   straight to stage 2.
6. On a normal accept, a blank payer number raises "Payer Number cannot be blank !". A
   non-zero payer is checked against the payer master (as staged: found raises "Payer
   Number not exist, please check !"; not found continues with the display fields
   repopulated from the record area).
7. The active-invoice gate then runs: an active (status 'A') invoice-header record for
   the payer with record type '0' raises "Payer has no Debit Note to print, please check
   !". No active record means the program advances.
8. Stage 2 (SPM069, not staged) runs with the menu item number and payer number.
9. After stage 2: the return key ends the program; any other key resets the payer fields
   and the entry screen re-displays for the next payer.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Decision (business terms) | Condition | True Outcome | False Outcome |
|---|---|---|---|---|
| D1 | Authority check passed | SGM580 cancel code = 'OK' | Start main program | Controller ends |
| D2 | Menu control record found | Menu item number exists in menu control master | Screen name loaded for display | Failure indicator raised; no handling routine in staged source |
| D3 | Return key pressed (Cmd 01) | Cmd 01 on entry screen | End program | Continue |
| D4 | Payer search pressed (Cmd 02) | Cmd 02 on entry screen | Payer search path, then stage 2 if gates pass | Normal accept path |
| D5 | Payer number blank | Payer number = 0 on normal accept | Error 01, back to entry | Continue to payer-master lookup |
| D6 | Payer found in payer master (as staged) | SPMPAX lookup by payer number and type '0' succeeds | Error 02 "not exist" message, back to entry (apparent copy defect) | Display fields repopulated from record area, continue |
| D7 | Active invoice exists | SPMIVHL1 (status 'A') lookup by payer number and type '0' succeeds | Error 03, back to entry | Advance to stage 2 |
| D8 | KG key pressed | KG command key after gates | Back to entry screen | Fall through to stage 2 |
| D9 | Return key after stage 2 | KA key after SPM069 returns | End program | Reset payer fields, back to entry |
| D10 | TA key after stage 2 | TA key after SPM069 returns | Back to entry screen | (no further action) |

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Not started | Menu option selected, authority OK | Entry screen |
| Entry screen | Cmd 01 | Ended |
| Entry screen | Cmd 02, gates pass | Stage 2 (SPM069) |
| Entry screen | Cmd 02, gate fails (error 03) | Entry screen (highlighted) |
| Entry screen | Accept, blank payer (error 01) | Entry screen (highlighted) |
| Entry screen | Accept, payer master gate fails (error 02, as staged) | Entry screen (highlighted) |
| Entry screen | Accept, all gates pass | Stage 2 (SPM069) |
| Entry screen | KG key | Entry screen |
| Stage 2 | Return key (KA) | Ended |
| Stage 2 | Any other key | Entry screen (payer fields reset) |

No persistent state is written by the staged module: SPMPAX, SPMIVHL1, MENUCTL and INVDAT
are all read (chained) only; the display file is the only update-capable file in the
module. Stage-2 behaviour (SPM069) may write data: Unable to determine from source code.

## 8. Business Rules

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

## 9. User Stories

# Print StudioBooking Debit Note
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This document captures the user stories for the module **Print StudioBooking Debit Note**
(module S702, called program SPM068CL / main program SPM068) in plain business language.
Each story is traceable to the staged source (SPM068CL.CLP, SPM068.RPG, SPM068FM.DSPF).
Where the staged source does not prove a behaviour (notably the screen-2 program SPM069 and
the payer search program SPM064, both not staged), the story says so explicitly instead of
guessing.

## Metadata

| Item | Value |
|---|---|
| Module | S702 -- Print StudioBooking Debit Note |
| Primary Program | SPM068 (RPG) |
| Controller | SPM068CL (CLP) |
| Menu | Print StudioBooking Debit Note (menu number: Unable to determine from source code.) |
| Access Level | School user, SGM580 minimum level 1, program name 'SPM068' |
| Source Files | SPM068CL.CLP (31 lines), SPM068.RPG (160 lines), SPM068FM.DSPF (57 lines) |
| Display File | SPM068FMC (staged DDS source: SPM068FM.DSPF), record SCRN1, 24 x 80 |
| Called Programs | SGM580 (staged), DAT508, DAT507 (shared utilities), SPM064 (Not found), SPM069 (Not found) |
| Batch Jobs | None -- the staged entry point runs interactively, no batch submission |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry to the module |
| Epic 2: The Payer Entry Screen | US-002, US-003, US-004 | Seeing, entering and finding a payer |
| Epic 3: Payer Validation | US-005 | Being blocked when the payer has an active invoice |
| Epic 4: Studio Booking Debit Note | US-006, US-007 | Proceeding to screen 2 and processing the next payer |
| Epic 5: Leaving the Module | US-008 | Ending the session cleanly |

## How to Access This Module

The user selects the menu option "Print StudioBooking Debit Note" from the calling menu.
The menu number is not recoverable from the staged sources (the local CSV mirror for this
batch carries no menu-number column). The module then runs the school-user authority check
and displays the payer entry screen.

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Print StudioBooking Debit Note | SPM068CL |

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a school administration user, I want the system to verify my authority before the
module starts, so that only authorised users can produce studio-booking debit notes.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am logged on, when I select the menu option, the controller derives my user
  profile and calls the school-user authority check with environment 'SCH', minimum level
  1 and program name 'SPM068'.
- Given the authority check returns anything other than 'OK', when the controller
  continues, then the main program is never started and the session ends.
- Given the authority check returns 'OK', when the controller continues, then the main
  program starts with the menu item number returned by the check.

Business Rules Covered: BR-001, BR-002.

## Epic 2: The Payer Entry Screen

### US-002 | See the payer entry screen with my screen name, date and clock
As a school administration user, I want the entry screen to show the module's screen name,
the current system date and a live clock, so that I know which function I am in and what
date the work applies to.

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the menu control record for my menu item exists, when the screen displays, then the
  screen name from the menu control master is shown on the screen.
- When the screen displays, the current system date with century (obtained via the date
  utilities and re-formatted) is shown in a DD/MM/YYYY-style date field.
- While the screen is displayed, the on-screen time refreshes every 60 seconds.
- Note: the staged display file also references the invoice master layout
  (REF(*LIBL/INVMST)); the green-screen title area shows the program code 'SPM068' at line
  1, while the business title 'Print OrganizationStudioBookingDebitNote' appears at line 2.
  (green-screen title: 'Print OrganizationStudioBookingDebitNote')

Business Rules Covered: BR-003, BR-005.

Notes for Business Owners: at start the program also opens, chains and closes a table
called INVDAT without any visible use of the result in the staged logic; its purpose is:
Unable to determine from source code.

### US-003 | Enter a payer number and have it validated
As a school administration user, I want to type a payer number and have it validated
immediately, so that I can only proceed with a payer the system accepts.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given I leave the payer number blank (zero) and press accept, when the program validates,
  then the message "Payer Number cannot be blank !" is shown in red at line 20, the payer
  entry row is highlighted, and I stay on the entry screen.
- Given I enter a payer number and press accept, when the program looks the payer up in the
  payer master (keyed on payer number and record type '0'), then: as the staged source
  stands, a payer that IS found in the payer master raises "Payer Number not exist, please
  check !" and returns me to the entry screen, while a payer that is NOT found passes
  through with the payer name and customer number fields repopulated from the (blank)
  record area. This found/not-found handling appears to be a copy/paste defect from the
  sibling program SPM073; the intended rule is: Unable to determine from source code.
- Given any validation fails, when the entry screen re-displays, then the previous error
  highlight is cleared first and the new error (if any) is highlighted.

Business Rules Covered: BR-006, BR-007, BR-009, BR-014.

### US-004 | Search for a payer via the payer search screen
As a school administration user, I want to open a payer search screen (Cmd 02) when I do
not know the payer number, so that I can pick the correct payer.

Priority: P1 | Confidence: Low

Acceptance Criteria:
- Given I press Cmd 02 (Payer Search), when the program continues, then the payer search
  program (SPM064) is opened with my current payer number field passed to it, and the payer
  number it returns is used going forward.
- Given the search returns a payer, when the program validates, then the same payer-master
  and active-invoice checks apply, and on success the program advances directly to the
  studio-booking debit note screen.
- The payer search program itself is not staged; its search fields, list and selection
  behaviour are: Unable to determine from source code.

Business Rules Covered: BR-010, BR-007, BR-008.

## Epic 3: Payer Validation

### US-005 | Be blocked when the payer already has an active invoice
As a school administration user, I want the system to stop me when the payer already has
an active (outstanding) invoice, so that a new studio-booking debit note is not produced
on top of an existing one.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given a payer number passes the payer-master check, when the program looks for an active
  invoice-header record for that payer (record type '0', invoice status 'A' = active only),
  then if such a record exists the message "Payer has no Debit Note to print, please check
  !" is shown in red at line 20, the entry row is highlighted, and I stay on the entry
  screen.
- Given no active invoice record exists for the payer, when the check completes, then the
  program advances to the studio-booking debit note screen.
- The check runs on both paths: after a Cmd 02 payer search and on a normal accept.
- The precise business meaning of the gate (for example, which statuses count as
  outstanding) depends on the invoice-header file definitions, which are not fully staged:
  Unable to determine from source code.

Business Rules Covered: BR-008.

## Epic 4: Studio Booking Debit Note

### US-006 | Proceed to the studio-booking debit note screen for the payer
As a school administration user, I want to move from the payer entry screen to the
studio-booking debit note screen once my payer is accepted, so that I can produce the
debit note for that payer's organization studio booking.

Priority: P0 | Confidence: Low

Acceptance Criteria:
- Given all entry-screen validations pass, when the program advances, then it calls the
  screen-2 program (SPM069), passing the menu item number and the accepted payer number.
- The screen-2 program is not staged: what is displayed, what the user confirms, and how
  the debit note is produced or printed are: Unable to determine from source code.
- Note: two messages defined by this program ("This is not Organization Customer, please
  check !" and "This customer has record in StudioBooking, key in by Payer!") are not used
  by the staged entry-screen logic and presumably belong to the screen-2 program.

Business Rules Covered: BR-011, BR-015.

### US-007 | Process the next payer in the same session
As a school administration user, I want to be returned to a cleared entry screen after I
finish with one payer, so that I can process several payers in a single session.

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the screen-2 program has returned and I press any key other than the return key
  (Cmd 01), when the program re-displays the entry screen, then the payer number, payer
  name and customer number fields are all reset (blank/zero) and no previous payer remains.
- Given the entry screen re-displays, when I enter another payer number, then the full
  validation sequence applies again from the start.

Business Rules Covered: BR-012.

## Epic 5: Leaving the Module

### US-008 | Leave the module without producing anything
As a school administration user, I want to leave the module at any time by pressing Cmd 01,
so that I can stop the session without producing any debit note.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am on the entry screen and press Cmd 01 (Return), when the program continues,
  then it ends the session without calling the screen-2 program.
- Given the screen-2 program has returned and I press the return key (Cmd 01), when the
  program continues, then it ends the session.

Business Rules Covered: BR-013, BR-012.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Payer master branch inversion | As the staged source stands, a payer that EXISTS in the payer master triggers the "not exist" error while a payer that does not exist passes through. This appears to be a copy/paste defect inherited from the sibling program SPM073 (identical file size, 93 differing bytes). Real-world behaviour must be confirmed on the live system. | US-003 |
| Screen 2 not staged | The actual debit note production/printing happens in SPM069, which is not staged; the module's core business outcome is not documented here. | US-006 |
| Payer search not staged | SPM064 (Cmd 02) is not staged; search behaviour is undocumented. | US-004 |
| INVDAT start-up lookup | A table (INVDAT) is opened, chained and closed at start with no visible use of the result; purpose unknown. | US-002 |
| Display file name mismatch | The program references display file SPM068FMC while the staged DDS source member is SPM068FM; the "C"-suffixed variant is not staged. | US-002 |
| Menu number not recoverable | The local CSV mirror for this batch carries no menu-number column, so the exact menu/option cannot be quoted. | US-001 |

## Considerations for Modernisation

1. Re-verify the payer-master validation against the live program and the sibling SPM073
   before re-implementation; the staged found/not-found handling contradicts the error
   message text.
2. Stage SPM064, SPM069 and the SPMPAX/SPMIVH/INVDAT file definitions to complete the
   debit note flow documentation.
3. Align error messages with their actual trigger conditions (payer exists vs payer not
   found vs active invoice outstanding).
4. Move validation rules (blank payer, payer-master check, active-invoice gate) into a
   testable service layer shared by all studio-booking modules in this family.
5. Replace the GOTO-based two-screen loop with explicit navigation states that map cleanly
   to a modern UI.
6. Remove or reassign the unused message definitions (04, 05) to the program that actually
   uses them.

## 9A. Embedded ERD (Business View)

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

## 10. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School user authority | SGM580 cancel code must be 'OK' (environment 'SCH', minimum level 1, program name 'SPM068') | Controller ends; main program never starts |
| Menu control record | Menu item number found in menu control master | Failure indicator raised; no handling routine in staged source -- Unable to determine from source code. |
| Payer number not blank | Payer number not zero on normal accept | "Payer Number cannot be blank !" shown at line 20; entry row highlighted; back to entry screen |
| Payer master lookup (as staged) | Payer number and record type '0' in SPMPAX | As found: payer FOUND raises "Payer Number not exist, please check !" and returns to entry; payer NOT found continues with display fields repopulated from the record area (apparent copy defect, see BR-007 / 23.2) |
| Active invoice gate | No active (status 'A') SPMIVHL1 record for payer number and record type '0' | "Payer has no Debit Note to print, please check !" shown at line 20; entry row highlighted; back to entry screen |
| Record type | Fixed to '0' at start, not user-changeable | n/a |

All validation failures return to the entry screen without ending the program; the error
highlight is cleared at the start of each new display.

## 11. Business Objects

| Business Object | Where Held | Notes |
|---|---|---|
| Payer (number, name, customer number) | SPMPAX (not staged); displayed on SCRN1 | The subject of the entry screen; record type '0' |
| Active invoice | SPMIVH via SPMIVHL1 (status 'A' only) | Existence of an active invoice for the payer blocks stage 2 |
| Menu control record | MENUCTL | Supplies the screen name; keyed on the menu item number |
| Validation table record | INVDAT (not staged) | Chained at start; use: Unable to determine from source code. |
| System date (with century) | Screen date field | From DAT508, reformatted via DAT507 |
| Screen clock | Screen time field | 60-second refresh |
| Error message | 60-character screen field, line 20 | Five defined messages (01-05); 01-03 used, 04-05 unused in staged logic |
| Debit note (studio booking) | Stage 2 (SPM069, not staged) | Production/print: Unable to determine from source code. |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open Mode (as staged) | Role |
|---|---|---|
| SPM068FMC | WORKSTN, external | The only presentation file of the module (SCRN1). Staged DDS source: SPM068FM.DSPF |
| MENUCTL | DISK, external, keyed | Read (chained) once at start: screen name for the display |
| INVDAT | DISK, external, keyed, UC | Opened, chained, closed at start; purpose: Unable to determine from source code. |
| SPMPAX | DISK, external, keyed | Read (chained) on both validation paths: payer master check and display-field population |
| SPMIVHL1 | DISK, external, keyed | Read (chained) on both validation paths: active-invoice gate; logical view over SPMIVH, selection status 'A' |

No staged file in this module is updated by the staged code; all file usage is chain (read).

### 12.2 ERD Diagram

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

## 13. Data Flow

1. Controller: returning user profile --(RTVUSRPRF)--> user variable --(parameter)-->
   SGM580; SGM580 returns menu item number, user level, cancel code, string number,
   special level; menu item number --(parameter)--> SPM068.
2. SPM068 initialization: menu item number --(key)--> MENUCTL chain --> screen name to the
   display; INVDAT chain (result not visibly used); DAT508 --> system date with century;
   DAT507 --> reformatted date to the system-date working field; 60-second timer -->
   screen clock field.
3. Entry screen: user --> payer number; payer number + type '0' --> SPMPAX chain -->
   customer number and payer name to the display (as staged: on the not-found branch);
   payer number + type '0' --> SPMIVHL1 chain --> gate decision; error text (messages
   01-03) --> red message field; highlight state --> conditional display attributes.
4. Stage 2 hand-off: menu item number and payer number --> SPM069 (not staged; return
   data: Unable to determine from source code.); on return, payer fields are reset for
   the next cycle.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Payer entry screen (green-screen title: 'Print OrganizationStudioBookingDebitNote')

24 lines x 80 columns. Single staged record format. The business title
"Print OrganizationStudioBookingDebitNote" is printed at line 2 (wrapped across two
physical source lines); the literal program code 'SPM068' is printed at line 1.

| Business Field | Source Name | Type / Format | I/O | Position / Notes |
|---|---|---|---|---|
| Module code (literal) | -- | 'SPM068' | O | Line 1, right-intense |
| Screen name | CTLSCR | Char 78 | O | Line 21; from the menu control record |
| Date label + system date | SCDATE | Numeric 8, DD/MM/YYYY edit word | O | Line 1 right; with century |
| Time label + screen clock | TIME | Char 6 | O | Line 2 right; 60-second refresh |
| Error message | ERROR | Char 60 | O | Line 20, red, high intensity |
| Payer number label | -- | 'Payer Number.:' | O | Line 8 |
| Payer number | PAYNUM | Numeric 8 | B (input) | Line 8; yellow; entry field for the gates |
| Payer name | PAYNAM | Char 40 | O | Line 8; pink; from the payer master |
| Customer number | ECUS# | Numeric 9 | O | Line 9; from the payer master |
| Command key help | -- | literals | O | Line 22: Cmd 01 Return / Cmd 02 Payer Search / Cmd 07 Accept |

Command keys: Cmd 01 (Return) ends the session; Cmd 02 (Payer Search) opens SPM064; Cmd 07
(Accept) is the labeled accept; plus roll-up (88), roll-down (89), keep and blink. The
payer entry row carries two display-attribute lines (right-intense / protect) that are
active only while the error-highlight state is set.

Stage-2 screen (SPM069): not staged -- Unable to determine from source code.
Payer search screen (SPM064): not staged -- Unable to determine from source code.

## 15. Reports

No printer file is staged for this module and the staged entry point submits no batch
job. Any debit note printing would be performed by the stage-2 program (SPM069), which is
not staged: Unable to determine from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters (as staged) | Purpose | Availability |
|---|---|---|---|---|
| SPM068CL | SGM580 | 'SCH', user, min level 1, menu item number, user level, 'SPM068', cancel code, string number, special level | School user authority check | Available (staged in _SUBPROGRAMS; SCSRC) |
| SPM068CL | SPM068 | menu item number | Start main program | Available (staged) |
| SPM068 | DAT508 | screen date field (with century) | System date with century | Available (CTLSRC/MMSRC shared utility) |
| SPM068 | DAT507 | date in, input format 'DMY', output format 'YMD', date out | Date reformat | Available (CTLSRC) |
| SPM068 | SPM064 | payer number | Payer search sub-screen (Cmd 02) | Not found |
| SPM068 | SPM069 | menu item number, payer number | Stage 2: studio-booking debit note | Not found |

### 16.2 Display Files

| Display File | Record Formats Staged | Notes |
|---|---|---|
| SPM068FMC (staged source SPM068FM.DSPF) | SCRN1 only | DSPSIZ declares three display data structures (*DS3); a comment mentions SCRN2 which is not in the staged extract. Layout references INVMST (REF(*LIBL/INVMST)) |

## 17. Error Handling

- User-facing validation errors use the program's error-message spec (message field 60
  characters, text at offset 15, displayed in the red field at screen line 20). Three of
  the five defined messages are used by the staged logic (01, 02, 03); messages 04 and 05
  are defined but never referenced (presumably used by SPM069, not staged).
- Every validation failure also sets the error-highlight state so the payer entry row is
  highlighted on the next display; the state is cleared at the start of each loop
  iteration.
- The menu control chain failure raises the 99 failure indicator, but the staged source
  defines no 99 handling routine; the runtime outcome in that case is: Unable to determine
  from source code.
- The chained files are opened with external disk definitions; no explicit error
  routines exist for the payer master or invoice view chains (both are tested
  conditionally, not via error indicators).
- No message-sending or logging is performed by the staged module.

## 18. Security

- The only authorization is the SGM580 school-user check in the controller: environment
  'SCH', invoking user from the returning user profile, minimum level 1, program name
  'SPM068' (the controller's own program name -- no PRGNM mismatch in this module).
  Cancel code must be 'OK' or the session ends.
- The main program performs no re-authorization, no school-level scoping of the payer,
  and no user-to-data check in the staged source.
- If the main program were invoked without the controller, no SGM580 check would apply;
  access would then rely on the calling menu and IBM i object authority.
- No passwords, no hard-coded credentials, no sensitive data storage in the staged source.

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu option] --> SPM068CL[SPM068CL controller]
    SPM068CL --> SGM580[SGM580 school user check]
    SPM068CL --> SPM068[SPM068 main program]
    SPM068 --> SPM064[SPM064 payer search - not staged]
    SPM068 --> SPM069[SPM069 stage 2 - not staged]
    SPM068 --> DAT508[DAT508 date with century]
    SPM068 --> DAT507[DAT507 date conversion]
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | -- | SPM068CL |
| 1 | SPM068CL | menu | SGM580, SPM068 |
| 2 | SGM580 | SPM068CL | (utility; own source staged separately) |
| 2 | SPM068 | SPM068CL | SPM064, SPM069, DAT508, DAT507 |
| 3 | SPM064 | SPM068 | Not found |
| 3 | SPM069 | SPM068 | Not found |
| 3 | DAT508 / DAT507 | SPM068 | Shared utilities (CTLSRC/MMSRC) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SPM068CL[SPM068CL controller] --> SGM580[SGM580 school user check]
    SPM068CL --> SPM068[SPM068 main program]
    SPM068 --> SPM064[SPM064 payer search - not staged]
    SPM068 --> SPM069[SPM069 stage 2 - not staged]
    SPM068 --> DAT508[DAT508 date with century]
    SPM068 --> DAT507[DAT507 date conversion]
    SPM068 --> SPM068FM[SPM068FMC display file - staged as SPM068FM]
    SPM068 --> MENUCTL[MENUCTL menu control]
    SPM068 --> INVDAT[INVDAT validation table - not staged]
    SPM068 --> SPMPAX[SPMPAX payer master - not staged]
    SPM068 --> SPMIVHL1[SPMIVHL1 active invoice view over SPMIVH]
```

## 21. Logical Architecture

- Presentation: SCRN1 (payer entry) plus two unstaged screens (SPM064 search, SPM069
  stage 2). The module is a two-stage interactive flow with a reset-and-repeat loop
  between cycles.
- Control: a single GOTO-driven main loop (START / NXTSCR / END tags) in SPM068;
  command-key routing decides exit, search, accept or re-display.
- Domain rules: payer-master integrity check (with the flagged branch inversion) and the
  active-invoice gate, both keyed on payer number and record type '0'.
- Data: read-only chaining against four files; no writes in the staged code.
- Cross-cutting: SGM580 authority gate at the controller level only.

## 22. Diagram Index

| Figure | Title | Mermaid Source | Rendered File |
|---|---|---|---|
| Figure 1 | Process Flow | Section 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency Diagram | Section 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Program Call Hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | Entity Relationship Diagram | Section 12.2 (also embedded section 9A) | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

Low for the staged portion: a 160-line fixed-format listing with one main loop, ten
decisions (section 6) and five program calls. Complexity is dominated by the loop-back
GOTO structure and the duplicated validation sequences on the search and accept paths.

### 23.2 Notable Patterns

- Twin-family copy/paste: SPM068.RPG is the same byte size (6481) as the S701 sibling
  SPM073.RPG with 93 differing bytes; this module's header block (program name SPM068,
  description "Print Studio Booking Debit Note") matches its own menu, but internal
  patterns show sibling inheritance (see next item).
- Payer-master branch inversion: on both lookup paths the NOT-found branch performs the
  field population (customer number, payer name) while the FOUND branch either does
  nothing (search path) or raises the "Payer Number not exist, please check !" message
  (accept path). The handling is inverted relative to the message text; documented as
  found, intent: Unable to determine from source code.
- Duplicated gate: the active-invoice (SPMIVHL1) check runs twice -- once on the search
  path and once on the accept path -- with identical message handling.
- Unreachable ELSE branch: the accept-path payer-number test (IFEQ 0 / ELSE / ENDIF)
  makes the ELSE arm (error 01) unreachable because the zero case already returned.
- Duplicated field-copy blocks (search path and accept path) are byte-identical
  sequences.
- Display file derives its layout from another file (REF(*LIBL/INVMST)) -- a family
  pattern for reusing field positions.
- Unused message definitions 04 and 05 (organization-customer and studio-booking
  checks) are consistent with stage 2 (SPM069) doing further validation.

### 23.3 Missing Documentation

- SPM064 (payer search) and SPM069 (stage 2) are not staged; stage-2 behaviour and the
  search screen are undocumented (Unable to determine from source code.).
- SPMPAX, SPMIVH, INVDAT, INVMST and the SPM068FMC display variant are not staged;
  structures are inferred from usage or from the staged logical view (SPMIVHL1) only.
- The local CSV mirror for this batch carries no menu-number column, so the exact
  calling menu/option cannot be quoted.
- The purpose of the INVDAT start-up chain is not provable from the staged source.

### 23.4 Commented-out / removed code

- Column-7 ground truth for the staged SPM068.RPG: 160 lines, 50 lines with column 7 '*'
  (comments), 0 lines with column 7 '-' (no hard-commented-out code).
- Within the column-7 '*' comments, one line is the remnant of removed code: a commented
  condition "SURNAM ANDEQ*BLANK" next to the payer-number blank test (the accept-path
  blank check appears to have once included a surname-blank test that was commented out).
- A commented-out second record format (SCRN2) appears only as a DDS comment in the
  display source; the *DS3 declaration suggests the original display file held more than
  one format.
- Staging/encoding artifacts in the staged listing: spec-type characters appear in
  column 6 instead of column 7, stray '?' characters appear in the change-mark area, and
  the H-spec message lines (01-05) sit at the end of the listing without a visible
  leading spec letter. These are artifacts of the staging conversion; the logical content
  was interpreted as a standard fixed-format listing. No behaviour was inferred from any
  artifact.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| SPM068FMC (staged source SPM068FM) | Display file | Available (staged as SPM068FM.DSPF in this module folder) |
| MENUCTL | Physical file (menu control master) | Available (staged in _SUBPROGRAMS; CTLSRC) |
| INVDAT | Keyed file (purpose unknown) | Not found |
| SPMPAX | Keyed file (payer master) | Not found |
| SPMIVHL1 | Logical view over SPMIVH (active invoices only) | Available (SPMIVHL1.lf staged in _SUBPROGRAMS) |
| SPMIVH | Physical file (invoice header) | Not found |
| INVMST | Physical file (display layout reference only) | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SPM068CL | Available (staged in this module folder) |
| SPM068 | Available (staged in this module folder) |
| SGM580 | Available (staged in _SUBPROGRAMS; SCSRC) |
| DAT508 | Available (CTLSRC/MMSRC shared utility) |
| DAT507 | Available (CTLSRC) |
| SPM064 | Not found |
| SPM069 | Not found |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SPM068FM (as referenced SPM068FMC) | Available (staged in this module folder; the "C"-suffixed variant name is not staged) |

### A.4 Printer Files

None staged for this module. Stage-2 printing (if any): Unable to determine from source
code.

### A.5 Summary

Staged and confirmed: SPM068CL, SPM068, SPM068FM(DSPF), SGM580, DAT508, DAT507, MENUCTL,
SPMIVHL1. Not found: SPM064, SPM069, INVDAT, SPMPAX, SPMIVH, INVMST, SPM068FMC variant.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SPM068CL.CLP | 31 | 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note/SPM068CL.CLP |
| SPM068.RPG | 160 | 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note/SPM068.RPG |
| SPM068FM.DSPF | 57 | 01_SOURCE_FILE/SPM068CL_Print_StudioBooking_Debit_Note/SPM068FM.DSPF |

Full text is in the staged source folder; no source text is reproduced in this document.

## Appendix C: Prompt Version History

| Version | Standard | Note |
|---|---|---|
| 2.0 | Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md) | Generated under S601_S765_DOC_BUILD_INSTRUCTIONS.md (batch 11) and the shared S401_S450 standard, sections 1-8 |

## Appendix D: Program Call Matrix

### D.1 SPM068CL (controller)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School user authority check (environment 'SCH', minimum level 1, program name 'SPM068') | _SUBPROGRAMS (SCSRC) |
| SPM068 | Start the main program with the menu item number | This module folder |

### D.2 SPM068 (main program)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | System date with century | Shared utility (CTLSRC/MMSRC) |
| DAT507 | Date reformat (staged call: input format 'DMY', output format 'YMD') | Shared utility (CTLSRC) |
| SPM064 | Payer search sub-screen (Cmd 02) | Not found |
| SPM069 | Stage 2: studio-booking debit note | Not found |

Files chained (read-only): MENUCTL (menu control), INVDAT (start-up), SPMPAX (payer
master), SPMIVHL1 (active invoice view).
