# Teacher No Pay Leave Application
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes the business behaviour of the **Teacher No
Pay Leave Application** module (entry program **STC746**, controller
**STC746CL**) in the Yamaha Music (Asia) Music School Administration System on
the AS/400 (IBM i).

The no-pay leave flow is a chain of five programs driven by the controller
STC746CL: STC746 (teacher selection) -> STC747 -> STC748 -> STC749 -> STC750.
Only STC746 and its controller are available in the staged source; the four
downstream stages are documented only through their call signatures in
STC746CL, and their internal behaviour is stated as "Unable to determine from
source code."

This document is written in business language. Command-key references (Cmd 01,
Cmd 02, ...) refer to the function-key labels shown on the screen. Where a
behaviour cannot be proven from the staged source code, it is stated as
"Unable to determine from source code."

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

Teacher leave in the Music School Administration System is managed by a family
of modules:

- **Teacher Leave Application (Hourly)** (STC705) -- leave measured in hours.
- **Teacher Leave Application By Day** (STC772) -- leave measured in days.
- **Teacher No Pay Leave Application** (STC746) -- unpaid leave. This is the
  module documented here.
- **Add Exceptional Class To Leave Batch** (STC743).
- **Void Teacher Leave Application** (STC741).

The no-pay leave flow is a five-stage chain. The staged entry stage (STC746)
does four things only:

1. shows the entry screen "Teacher No Pay Leave Entry" with a standing note
   explaining the payment model (deduction from the form teacher, payment to
   the relief teacher, rates computed from each teacher's commission rate),
2. lets the user select/validate the teacher (Cmd 02 opens the common teacher
   search; the teacher's name is fetched from the teacher master),
3. fixes the leave type to 'LV' (an output-only field whose description is
   taken from the leave type master), and
4. checks that the teacher has a leave entitlement record; on Cmd 07 it
   releases control to the next stage of the chain.

The per-session working files (WRKTML / WRKREG and their logical views) are
created by the controller after the entry stage succeeds and are removed when
the chain ends. What the downstream stages (STC747, STC748, STC749, STC750)
compute, display and write is **Unable to determine from source code** --
their sources are not staged.

## 2. How to Access This Module

- The module is launched from the school menu under the module control record
  (MENUCTL). The controller STC746CL is invoked for the signed-on user's
  school.
- Access is restricted to users authorised for the "SCH" (school) user group
  at minimum level 1 via the shared authority program SGM580, passing program
  name "STC746". If the user is not authorised, the program ends without
  displaying any screen.
- The entry screen title is "Teacher No Pay Leave Entry".

## 3. User Stories

Full stories with acceptance criteria are in `STC746-User-Stories.md`.

| ID | Title |
|---|---|
| US-001 | Access the module as an authorised school user |
| US-002 | Select the teacher on the no-pay leave entry screen |
| US-003 | See the payment rule for no-pay leave before entering |
| US-004 | Move through the no-pay leave workflow step by step |
| US-005 | Go back to a previous step to correct an entry |
| US-006 | Exit the module cleanly after accepting or cancelling |

## 4. Business Rules

### BR-001: Access is restricted to authorised school users
The controller checks the signed-on user against the school user authority
table (group "SCH", minimum level 1) via SGM580, passing the program name
"STC746". If the returned cancellation code is not "OK", the program ends
immediately.
Source: STC746CL.CLP lines 35-38.

### BR-002: The leave type is fixed to 'LV' at the entry stage
The entry program hard-codes leave type 'LV' as the default and the screen
shows the Leave Type field as output-only (not editable). The description
shown beside it comes from the leave type master.
Source: STC746.RPG lines 62-66; STC746FM.DSPF lines 55-61 (ETYPE record
attribute "O" = output only).

### BR-003: The teacher must be entered and must exist
A blank teacher number is rejected ("Teacher# cannot be BLANK."); a teacher
number not found in the teacher master is rejected ("Teacher Record not
exist, please check.").
Source: STC746.RPG lines 112-122.

### BR-004: The teacher's name is displayed from the teacher master
After a successful search or entry the teacher name is fetched from the
teacher master file (field STASNM); when that record is absent the name is
left blank (the entry is still accepted as long as the other checks pass).
Source: STC746.RPG lines 84-86 (Cmd 02 path) and 129-131 (validation path).

### BR-005: The quit-date check no longer happens at this stage
The check that rejected a teacher whose quit date was on or before the current
date was commented out in July 2016 (code tag 16074) with the note "Remove
check on quit date, move to next prog". The message "Teacher is no longer
ACTIVE." is still defined but is never raised by this stage. Whether the check
is re-applied downstream is Unable to determine from source code.
Source: STC746.RPG lines 124-128; header lines 8.

### BR-006: The teacher must have a leave entitlement record
The teacher number is chained against the teacher entitlement file; if no
record exists the entry is rejected with "Teacher Leave Entitlement Record
not SETUP, please check!" and both the teacher and leave-type fields are
highlighted.
Source: STC746.RPG lines 146-151.

### BR-007: The leave description comes from the leave type master
Since the September 2018 amendment (code tag 11098), the description beside
the leave type is read from the leave type master (field SLVDSC). The older
hard-coded word "Leave" is commented out.
Source: STC746.RPG lines 63-66, 140-143; header lines 9.

### BR-008: Fixed-pay teachers may not apply for no-pay leave
The program header (amendment 110918, September 2018 family) states: "Not
allow fixed pay teacher to apply no pay leave - no commission pay to be
deducted". This rule is NOT implemented anywhere in the staged STC746 source;
where it is enforced is Unable to determine from source code (presumably a
downstream stage of the chain).
Source: STC746.RPG header lines 9-11.

### BR-009: The screen states the no-pay leave payment model
The entry screen carries a standing green note: "This program Deduct Payment
from Form Teacher and Payment will be made to Relief Teacher whereby the
deduction/payment rate is computed based on the respective teacher commission
rate." This is the business contract of the module: the absent (form) teacher
has payment deducted and a relief teacher is paid, both at rates derived from
the two teachers' commission rates.
Source: STC746FM.DSPF lines 62-77.

### BR-010: Cmd 07 hands the entry to the next stage of the chain
When every check passes and Cmd 07 (Accept) is pressed, the entry program
returns the key value 'KG' to the controller, which then creates the session
working files and calls STC747 with the user number, teacher number, leave
type and the (still empty) unit/dates/time/remark buffers. What the remaining
stages do with them is Unable to determine from source code.
Source: STC746.RPG lines 153-158; STC746CL.CLP lines 43-67.

### BR-011: 'KA' (Return) semantics differ per stage
Cmd 01 at the entry stage ends the whole module. Within the chain, 'KA' from
STC747 removes the working-file members and restarts at member creation
(START1); 'KA' from STC748 returns to STC747 without cleanup; 'KA' from STC749
returns to STC748 without cleanup. (The asymmetry between the STC747 and
STC748/STC749 return paths is as written in the controller.)
Source: STC746CL.CLP lines 45, 69-78, 83-85, 90-92.

### BR-012: Session working files are created after entry and removed at the end
The controller creates one unique member each for WRKTML (+ logical WRKTMLL1)
and WRKREG (+ logicals WRKREGL1, WRKREGL5), overrides all five files, and
removes the members (ZAPMBR) and overrides (DLTOVR) when the chain finishes.
Note: the controller issues the WRKREG override twice (lines 58 and 62) --
harmless but redundant.
Source: STC746CL.CLP lines 47-64, 97-103.

### BR-013: Errors are shown in red with the offending field highlighted
The error line (screen row 20, red) carries the first failing message; the
teacher-number field is highlighted when *IN21 is on, the leave-type field
when *IN22 is on. After every display the indicators from 21 upward are
cleared and the error line is blanked, so only the current failure is shown.
Source: STC746.RPG lines 70-71; STC746FM.DSPF lines 45, 51-52, 58-59.

### BR-014: The legacy leave-type table search was removed from this stage
The old Cmd 03 "Search Teacher Leave Type" block (table programs TBLF03 /
TBLF04, table 'TCLEVE') is fully commented out (code tag 11098), and the
display file no longer defines a Cmd 03 key. The screen offers only Cmd 01,
Cmd 02 (search teacher), Cmd 07 (accept) and Cmd 09 (declared in the display
file but not handled -- it simply re-displays the screen).
Source: STC746.RPG lines 91-109; STC746FM.DSPF lines 15-18, 32-47.

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu: Teacher No Pay Leave Application] --> B[STC746CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC746 entry screen]
    D -->|Cmd01| Z
    D -->|Cmd02 search teacher| D1[STC501 teacher search] --> D
    D -->|Enter, checks fail| D
    D -->|Enter, checks pass| E{Cmd07 Accept}
    E -->|not pressed| D
    E -->|pressed| F[Controller creates WRKTML and WRKREG session members]
    F --> G[STC747 stage 2]
    G --> H[STC748 stage 3]
    H --> I[STC749 stage 4]
    I --> J[STC750 stage 5 final]
    J --> K[Controller removes members and overrides] --> Z
```

Narrative: the controller authenticates the user; the entry stage validates
the teacher against the teacher master and the entitlement file and fixes the
leave type to 'LV'; Cmd 07 releases the chain to the downstream stages (whose
internal behaviour is not staged); the controller cleans up the session files
when the chain ends.

## 6. Validation Rules

| ID | Field or Condition | What is Checked | If it Fails |
|---|---|---|---|
| V-001 | Teacher # | Not blank (zero) | ERR,03 "Teacher# cannot be BLANK." highlight *IN21 |
| V-002 | Teacher # | Exists in teacher master (STCMST) | ERR,01 "Teacher Record not exist, please check." highlight *IN21 |
| V-003 | Leave Type | Not blank | ERR,04 "Entitlement Type must not be BLANK." highlight *IN22 (practically unreachable: the field is output-only and defaults to 'LV') |
| V-004 | Teacher # | Entitlement record exists (STCEMT) | ERR,06 "Teacher Leave Entitlement Record not SETUP, please check!" highlight *IN21 and *IN22 |

Checks run in this order on every refresh. The quit-date check (message 02) is
defined but disabled at this stage (BR-005). Message 05 ("Invalid Entitlement
Type entered!") is defined but never raised by the staged code.

## 7. Data Entities

| Entity | Physical File | Access | Purpose at this stage |
|---|---|---|---|
| Teacher master | STCMST | Read (chain) | Teacher existence check |
| Teacher master (alt) | STCMSX | Read (chain) | Teacher name for display (STASNM) |
| Teacher leave entitlement | STCEMT | Read (chain) | Entitlement existence check per teacher |
| Leave type | STCLVT | Read (chain) | Leave description for type 'LV' (SLVDSC) |
| System control | MENUCTL | Read (chain) | Screen header text |
| Session leave calendar | WRKTML (+ WRKTMLL1) | Created/removed by controller | Working file for downstream stages (usage not staged) |
| Session class-day register | WRKREG (+ WRKREGL1, WRKREGL5) | Created/removed by controller | Working file for downstream stages (usage not staged) |

Definitions for STCEMT, STCMSX, WRKTML and WRKREG (and their logicals) are not
staged; field usage above is from program code only.

## 8. External Interfaces

| Program / File | Direction | Purpose | Availability |
|---|---|---|---|
| SGM580 | Called by controller | School User authentication | Available |
| STC501 | Called by STC746 (Cmd 02) | Common teacher search | Available |
| DAT507 / DAT508 | Called by STC746 | Date conversion / century-inclusive system date | Available (CTLSRC) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Called by controller | Session working-file management | Available (CTLSRC) |
| STC747 | Called by controller (stage 2) | Receives user#, teacher#, unit, type, dates, time, remark; returns key | Not found |
| STC748 | Called by controller (stage 3) | Same parameter shape as STC747 | Not found |
| STC749 | Called by controller (stage 4) | Same parameter shape as STC747 | Not found |
| STC750 | Called by controller (stage 5) | Same parameters, no return key (final stage) | Not found |
| TBLF03 / TBLF04 | Commented out | Legacy 'TCLEVE' table lookup (removed 11098) | Not used |

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC746CL, MINLVL=1, PRGNM='STC746' | Silent failure |
| Acting user | &INNBR returned by SGM580 is passed to every chain stage as the first parameter | Downstream stamping is Unable to determine from source code |
| Screen data | Leave type not editable at entry; teacher number editable with edit-code Z (zero suppress) | Cmd 09 declared but unhandled |

## 10. Error Messages

The error table defines six messages (array ERR, 15 slots declared, 6 filled):

| ID | Message | Raised by staged code? |
|---|---|---|
| 01 | Teacher Record not exist, please check! | Yes (teacher not in STCMST) |
| 02 | Teacher is no longer ACTIVE! | No -- quit-date check commented out (16074) |
| 03 | Teacher# cannot be BLANK! | Yes (teacher number zero) |
| 04 | Entitlement Type must not be BLANK! | Yes (guarded; practically unreachable) |
| 05 | Invalid Entitlement Type entered! | No -- defined only |
| 06 | Teacher Leave Entitlement Record not SETUP, please check! | Yes (no STCEMT record) |

All messages display on screen row 20 in red (field ERROR).

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Downstream chain not staged | STC747, STC748, STC749 and STC750 are not in the staged source. All behaviour after teacher selection (date entry, validation, class impact, record writes) is Unable to determine from source code. Only their call signatures are documented. |
| Fixed-pay rule invisible | The header amendment says fixed-pay teachers may not apply for no-pay leave, but no such check exists in the staged entry program. Enforcement point unknown. |
| Quit-date check moved | The "Teacher is no longer ACTIVE." check was removed from this stage in 2016 ("move to next prog"). Whether it re-appears downstream is unknown. |
| File definitions not staged | STCEMT, STCMSX, WRKTML, WRKREG (+ logicals) definitions are absent; layouts inferred from usage only. |
| Controller quirks | The WRKREG override is issued twice; 'KA' returns from STC748/STC749 skip the working-file cleanup that the STC747 return performs. Both are as-written observations, flagged for review. |
| MBRGET/ADDMBR/ZAPMBR discrepancy | Batch instructions section 6 lists these as "Not found"; their sources are staged under `01_SOURCE_FILE\_SUBPROGRAMS\` (inventory README marks them CTLSRC). The staged evidence is used here; the discrepancy is flagged for review. |
| Cmd 09 unhandled | The display file defines CF09 but the program has no handler; pressing it silently re-displays the screen. |

## 12. Considerations for Modernisation

1. **Source the chain stages** (STC747-STC750) before any re-implementation;
   the entry stage alone documents only a fraction of the module.
2. **Make the leave type data-driven**: 'LV' is hard-coded; a parameterised
   entry would let the same screen serve several no-pay leave variants.
3. **Reinstate the quit-date check** at a well-defined point (it was removed
   without a replacement visible in this stage).
4. **Locate the fixed-pay rule** referenced by the 2018 header amendment and
   document its enforcement point.
5. **Replace member-based working files** (MBRGET/ADDMBR/OVRDBF/ZAPMBR) with
   temporary tables.
6. **Normalise the chain control flow**: the five-stage GOTO chain with
   per-stage 'KA' semantics is a candidate for a single modern workflow with
   explicit back/forward navigation.

---

*End of STC746 Business Rules Wiki -- Business View v2.0*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC746_Teacher_No_Pay_Leave_Application\ (STC746CL.CLP, STC746.RPG, STC746FM.DSPF)*
