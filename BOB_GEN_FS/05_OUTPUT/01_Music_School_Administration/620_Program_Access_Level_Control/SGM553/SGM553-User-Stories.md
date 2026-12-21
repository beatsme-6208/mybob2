# Program Access Level Control
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Program Access Level Control**
module (menu S620, program SGM553 / controller SGM553CL). Every story is traceable
to the staged source (`SGM553CL.CLP`, `SGM553.RPG`, `SGM553FM.DSPF`, plus the staged
authority-check source `SGM580.rpg` / `SGM580FM.dspf` used for the entry check).
Acceptance criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S620 -- Program Access Level Control |
| Primary Program | SGM553 |
| Controller | SGM553CL |
| Menu | S620 Program Access Level Control |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH'), plus the program access level recorded for 'SGM553' if any |
| Source Files | SGM553CL.CLP (31L), SGM553.RPG (120L), SGM553FM.DSPF (62L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security And Session Setup | US-001, US-002, US-003 |
| Epic 2: Finding The Program To Maintain | US-004, US-005 |
| Epic 3: Maintaining Access Levels | US-006, US-007, US-008 |
| Epic 4: Reporting And Exit | US-009, US-010 |

## How to Access This Module

Menu S620 "Program Access Level Control" runs controller SGM553CL. After the school
user authorisation check (SGM580, group 'SCH', minimum level 1, program 'SGM553')
succeeds, the user sees the maintenance screen: the system date and time, the menu
system name and screen name in the header, a single program name field, and the
command-key hints (Cmd 01 Return, Cmd 02 Program Name Srch, Cmd 05 Print, Cmd 07
Accept, Cmd 09 Add Record, Roll keys To Page).

## Epic 1: Entry, Security And Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify that I am a
registered school user with a set access level before anything runs, so that only
genuine school users can approach the access level table.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program 'SGM553').
- If the signed-in user does not map to a registered school user, I see "School
  User not exist !" and the module does not run.
- If I have no default access level set, I see "User Access Level not being set !"
  and the module does not run.
- On success, my internal user number is passed to the module.

### US-002 | Have the program access level for this module enforced
As a **school administration user**, I want this control screen itself to be
protected by the same access level table it administers, so that only users at the
required level can change access levels.
Acceptance criteria:
- The authority check looks up 'SGM553' in the program access level table.
- If a row exists and my access level is lower than the program access level, I see
  "Program Access Level is needed !" and the module does not run.
- If no row exists for 'SGM553', my access level only needs to meet the minimum
  level 1.
- On any refusal a framed "You are not Authorized to access / Press ENTER to
  Continue" screen with the reason is shown before the program ends.

### US-003 | See the system date, time and menu header on screen
As a **school administration user**, I want the screen to show the current date,
time, the system name and the screen name, so that I always know where I am and
what the current date is when I record changes.
Acceptance criteria:
- The header shows the system (centered) name and the screen name from the menu
  control record.
- The current system date is shown in DD/MM/YYYY form (with century) and the current
  system time is shown.
- If the menu control record is missing, the screen still works; the header values
  are simply blank.

## Epic 2: Finding The Program To Maintain

### US-004 | Find a program by searching its name
As a **school administration user**, I want to search for a program by name, so that
I can quickly locate the row I need to change.
Acceptance criteria:
- Cmd 02 opens the program name search (SGM555).
- If the search returns a name, it fills the program name field and the add/change
  step opens immediately for that program.
- If the search returns nothing, I am returned to the screen with the name field
  blank and nothing is opened.

### US-005 | Page through the access level table with the roll keys
As a **school administration user**, I want to page through every maintained
program in sequence, so that I can review the whole table without knowing the names
in advance.
Acceptance criteria:
- The Roll Down key loads the next program name into the field.
- At the end of the table the Roll Down key wraps around to the first record.
- The Roll Up key loads the first record.
- The loaded name can then be opened with Cmd 07 (Accept).

## Epic 3: Maintaining Access Levels

### US-006 | Open an existing program for access level change
As a **school administration user**, I want to open a program's access level row for
change, so that I can raise or lower who may run that program.
Acceptance criteria:
- I enter or find a program name and press Cmd 07 (Accept).
- If the name is blank, I get "Program Name cannot be blank !" and nothing opens.
- If the name is not in the table, I get "Program Name not exist, please check !"
  and nothing opens.
- If the name is in the table, the add/change sub-screen (SGM554) opens for that
  program, receiving my user number so the change is auditable.

### US-007 | Start a new program access level record
As a **school administration user**, I want to add a brand-new program to the access
level table, so that I can bring a program under access level control.
Acceptance criteria:
- Cmd 09 (Add Record) blanks the program name field, sets the add mode, and opens
  the add/change sub-screen (SGM554) in add mode.
- The sub-screen receives my user number as the creating identity.

### US-008 | Be told when the program name is missing or unknown
As a **school administration user**, I want clear, in-line errors for a missing or
unknown program name, so that I can correct my entry without guessing.
Acceptance criteria:
- The error line shows the message in red at the top of the screen.
- The program name field is highlighted while the error is displayed.
- The message clears on the next screen pass once I act.

## Epic 4: Reporting And Exit

### US-009 | Print the program access level listing
As a **school administration user**, I want to print the access level table, so that
I can keep an off-line record of which programs are controlled and at what level.
Acceptance criteria:
- Cmd 05 (Print) submits the listing (print program SGM556) as a batch print job
  through the batch print utility.
- If a program name is in the field it is passed to the listing as the selection;
  if the field is blank, the whole table is the selection.
- The screen returns immediately while the print runs in the background.

### US-010 | Return to the menu without changing anything
As a **school administration user**, I want to leave the module at any point without
changing anything, so that a mistaken session cannot alter the table.
Acceptance criteria:
- Cmd 01 (Return) ends the program and returns control to the menu.
- The main screen performs no writes to the table itself; all changes happen only in
  the add/change sub-screen opened by an explicit action.

## Known Gaps and Business Risks

- The add/change sub-screen (SGM554), the search program (SGM555) and the print
  program (SGM556) are not staged; their screens, validations and report layout are
  "Unable to determine from source code."
- Because SGM554 is not staged, the exact validation and audit behaviour of the
  actual level change (including how the special access level is handled) cannot be
  verified from the staged source.
- The table is defined as unique on program name, which prevents duplicate rows at
  the file level; no explicit duplicate check is visible in the staged entry program.
- The table guards its own maintenance screen (a row for 'SGM553' can lock it); a
  locked-out administrator needs a higher-level user to recover.

## Considerations for Modernisation

- Move to a role/permission model with named roles instead of one-digit levels, and
  show the effective role of the signed-in user on the maintenance screen.
- Add a browsable list of all controlled programs (the current screen pages one row
  at a time) with search and filter.
- Add a change history for access level changes (previous value, new value, user,
  timestamp) to support audit and recovery.
- Document and test the break-glass path for an administrator locked out by a too
  high level set on 'SGM553'.
