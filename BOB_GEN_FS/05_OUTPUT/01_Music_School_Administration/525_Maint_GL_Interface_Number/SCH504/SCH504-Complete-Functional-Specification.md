# SCH504 -- Maint G/L Interface Number
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S525.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12.6 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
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

Maint G/L Interface Number (module S525, program SCH504 / SCH504FM) maintains the G/L
interface numbers used when school transactions are posted to the general ledger. Each
record links a 6-digit interface number to a G/L batch wave number (which must exist as a
school transaction wave), a description, a G/L debit account and a G/L credit account.
The program has two screens: interface number selection (SCRN1) and record detail
(SCRN2) with save (Cmd 07) and two-press delete (Cmd 24). No CLP wrapper is staged; the
program is the entry point.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\SCH504.RPG | 562 | Main program: two-screen maintenance of SCHGLR |
| 01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\SCH504FM.DSPF | 160 | Screen SCH504FM (records SCRN1, SCRN2) |

### 1.2 Scope

In scope: start-up lookups (MENUCTL, DATE10, GLCNTL, MENUPRF), interface number
selection/validation (entry, Cmd 03 interface search, Cmd 04 wave search, roll keys, wave
existence check), screen 2 validation (description, both account trees), Cmd 07 save
(update/create with audit), Cmd 24 two-press delete, Cmd 05 batch listing submission. Out
of scope: SCH503 / SCH501 / SCH505 / GL0087 internals (not staged), SBMPGM / DATE10 /
DAT507 internals (available utilities).

## 2. Program Overview

### 2.1 SCH504.RPG (main program, OPM -- no CLP staged)

- F-spec: SCH504FM (workstation); GLCNTL, GLMSTR (+ KRENAME GLMSTRL3, GLMSTRL5), MENUCTL
  (UC), MENUPRF, SCHGLI (K, read), SCHGLIL1 (K, read; KRENAME record RSCHGLI), all keyed/
  read; SCHGLR updatable keyed with *A auto-lock. ERR message subfile (10 x 60 chars).
- I-spec: SDS for the signed-on user ID (columns 254-263).
- Start-up: CHAIN/CLOSE MENUCTL; CALL DATE10 (system date); READ GLCNTL for the company
  number; OPEN/CHAIN/CLOSE MENUPRF by user ID for the registered user number; build key
  lists KEYAC1 (company+major+minor+store), KEYAC2 (company+major+minor), KEYAC3
  (company+store+minor), KEYAC4 (company+minor), KEYGLR (interface number + wave).
- Main loop: tag SCR1 (EXFMT SCRN1) -> tag SCR2 (EXFMT SCRN2); no subroutines.

### 2.2 SCH504FM.DSPF (screen)

- SCRN1 (24x80): title "SCH504-1 / G/L Interface Number Maintenance"; input: G/L
  Interface No (GLINT#, 6 digits, zero-suppressed) row 9; G/L Batch Wave No (WAVE#, 2
  digits, zero-suppressed) row 11; display: interface description (INTDSC, 30A) row 9,
  wave description (SCHDSC, 30A, REFFLD into *LIBL/SCHGLI) row 11; error line (60A red,
  row 21); system date/time; keys CF01, CF03, CF04, CF05, ROLLUP(88), ROLLDOWN(89); help:
  Cmd 01 Return, Cmd 03 Interface Search, Cmd 04 Wave Search, Cmd 05 Print File, Roll
  Keys Active.
- SCRN2: title "SCH504-2 / G/L Interface Number Detail Maintenance"; display: G/L
  Interface No (GLINT#, pink) row 7, G/L Batch Wave No (WAVE#, pink) row 8, wave
  description (SCHDSC reference) row 8; input: Description (INTDSC, 30A) row 10, G/L
  Debit Account DRMAJ#-DRMIN#-DRSTR# (4-3-3, zero-suppressed) row 12, G/L Credit Account
  CRMAJ#-CRMIN#-CRSTR# row 14; error line row 21; keys CF01, CF05, CF07, CF24 (delete,
  enabled only for existing records, N91); help: Cmd 01 Return, Cmd 05 G/L Account
  Search, Cmd 07 Accept, Cmd 24 Delete.

## 3. Functional Specification

### 3.1 Start-up

Menu control record chained for screen headers; system date retrieved (DATE10); company
number read from GLCNTL (used in every G/L account key); signed-on user ID (SDS) chained
to MENUPRF to obtain the registered user number stored in audit fields on save.

### 3.2 Screen 1 -- interface number selection

- Cmd 01 (Return): end the program.
- Cmd 03 (Interface Search): CALL SCH503 returning interface number and wave number; both
  non-zero -> fill screen 1; otherwise redisply.
- Cmd 04 (Wave Search): CALL SCH501 returning a wave number; a non-zero return is chained
  against SCHGLI (on type) and, when found, fills the wave field.
- Cmd 05 (Print File): CALL SBMPGM PARM 'SCH505' (batch listing of the file); redisplays.
- Roll-Up (88): next SCHGLR record sequentially (SETLL to file start on first use); loads
  number, description, wave, and the wave description (SCHGLIL1 chain on the wave).
- Roll-Down (89): previous SCHGLR record (SETGT to file end on first use); same loads.
- Validation (every Enter):
  - interface number zero -> error 01, description cleared;
  - wave zero -> error 02, wave description cleared;
  - wave non-zero but not found on the SCHGLIL1 chain -> error 02.
- On valid fields, SCHGLR is chained on interface number + wave: found -> screen 2
  loaded with description and both account sets, delete key enabled; not found -> screen
  2 blank (new) with delete key disabled.

### 3.3 Screen 2 -- record detail

- Cmd 01 (Return): clear screen 1 fields; back to screen 1 (no write).
- Cmd 05 (G/L Account Search): CALL GL0087 with the company number; a returned account
  fills the debit fields if they are all zero, otherwise the credit fields if they are
  all zero; a zero return leaves the fields unchanged. (Key moved from Cmd 03 by the
  16 Nov 2015 amendment.)
- Cmd 24 (Delete, existing records only): first press -> "delete armed" flag + error 10;
  second press -> DELETE the SCHGLR record and back to screen 1.
- Validation (every Enter, before accept):
  - description blank -> error 09;
  - debit account tree (see 6.2) -> errors 03-08;
  - credit account tree (same shape) -> errors 03-08.
- Cmd 07 (Accept): existing record -> UPDATE SCHGLR (description, debit account parts,
  credit account parts; updated date via DAT507, time, user number); new record -> WRITE
  SCHGLR (key = interface number + wave, description, accounts, created date/time/user;
  updated fields zero). Returns to screen 1 with the fields cleared.

## 4. Logical Application Structure

```
SCH504 (entry point, no CLP staged)
|-- start-up: MENUCTL (chain), DATE10, GLCNTL (read), MENUPRF (chain)
|-- SCR1 loop
|   |-- SCH503        (Cmd 03 interface search)     [not staged]
|   |-- SCH501        (Cmd 04 wave search)          [not staged]
|   |-- SBMPGM/SCH505 (Cmd 05 batch listing)        [SCH505 not staged]
|   +-- SCHGLR (chain by number+wave; read on roll keys)
|   +-- SCHGLI / SCHGLIL1 (wave existence + description)
|-- SCR2 loop
|   |-- GL0087        (Cmd 05 account search)       [not staged]
|   |-- GLMSTR / GLMSTRL3 / GLMSTRL5 (account validation)
|   +-- SCHGLR (update / write / delete)
+-- (no subroutines)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the module from the calling menu. Start-up fetches the screen header, the
system date, the company number and the signed-on user's registered number. Screen 1 asks
for the G/L interface number and the G/L batch wave number, entered directly, via Cmd 03
interface search, via Cmd 04 wave search, or via the roll keys. The number must be
non-zero and the wave must exist in the wave file. A valid pair chains SCHGLR: an
existing record loads screen 2 with its description and accounts (delete enabled);
otherwise screen 2 opens blank for a new record (delete disabled). On screen 2 the user
completes the description and the two G/L accounts. Every Enter runs the validation
cascade; Cmd 07 then updates or creates the record with the audit trail and returns to
screen 1. Cmd 24 deletes an existing record after a confirming second press. Cmd 05
(screen 1) submits the file listing to run in batch.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SCH504 from menu] --> B[Load menu header, system date, company no, user no]
    B --> C[Screen 1: interface number and wave]
    C --> D{Command key}
    D -- Cmd01 --> Z[End]
    D -- Cmd03 --> E[Interface search SCH503]
    E --> F{Number and wave returned}
    F -- no --> C
    F -- yes --> G[Validate number and wave]
    D -- Cmd04 --> H[Wave search SCH501]
    H --> I{Wave returned and found}
    I -- no --> C
    I -- yes --> G
    D -- Cmd05 --> J[Submit SCH505 listing via SBMPGM]
    J --> C
    D -- Roll keys --> K[Read next/prev SCHGLR record]
    K --> G
    G -- zero number --> L[Error 01]
    G -- bad wave --> M[Error 02]
    L --> C
    M --> C
    G -- valid --> N[Chain SCHGLR on number plus wave]
    N --> O[Screen 2: description and accounts]
    O --> P{Command key}
    P -- Cmd01 --> C
    P -- Cmd05 --> Q[G/L account search GL0087 fills blank side]
    Q --> O
    P -- Cmd24 first press --> R[Error 10: press Cmd 24 again]
    R -- Cmd24 again --> S[Delete record, back to screen 1]
    S --> C
    P -- Enter or Cmd07 --> T[Validate description and both accounts]
    T -- fail --> U[Error 03, 04, 05, 06, 07, 08 or 09]
    U --> O
    T -- ok existing --> V[Update record + update audit]
    T -- ok new --> W[Create record + created and update audit]
    V --> C
    W --> C
```

## 6. Decision Logic

### 6.1 Screen 1 validation

Interface number zero -> error 01. Wave zero -> error 02. Wave non-zero -> chain
SCHGLIL1 on the wave; miss -> error 02. On success SCHGLR is chained on number + wave to
set the found/not-found state for screen 2.

### 6.2 Account validation tree (applied to debit side, then credit side)

- All three parts zero: side accepted, no check.
- Major, minor and store all non-zero: chain GLMSTR (company+major+minor+store); miss ->
  error 05.
- Major and minor non-zero, store zero: chain GLMSTR (company+major+minor); miss -> error
  06.
- Major only (minor zero): error 03 (minor mandatory).
- No major, minor and store non-zero: chain GLMSTRL3 (company+store+minor); miss -> error
  07.
- No major, minor non-zero, store zero: chain GLMSTRL5 (company+minor); miss -> error 04.
- No major, no minor, store only: error 08.

### 6.3 Save vs create

SCHGLR chain at screen 1 load sets the found/not-found state. Cmd 07 with the record
found -> UPDATE (description, accounts, updated audit); not found -> WRITE (key,
description, accounts, created audit, updated fields zero).

### 6.4 Delete

Cmd 24 is compiled only into the existing-record path (DSPF N91 CF24). First press sets
the armed flag (error 10); second press deletes.

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Screen 1 (no selection) | valid number + existing wave entered | Screen 2 (record found: loaded, delete enabled) |
| Screen 1 (no selection) | valid number + existing wave, no SCHGLR record | Screen 2 (blank, delete disabled) |
| Screen 2 (new) | Cmd 07 valid | Screen 1 (record created) |
| Screen 2 (existing) | Cmd 07 valid | Screen 1 (record updated) |
| Screen 2 (existing) | Cmd 24 first press | Screen 2 (delete armed, error 10) |
| Screen 2 (delete armed) | Cmd 24 second press | Screen 1 (record deleted) |
| Screen 2 | Cmd 01 | Screen 1 (no write) |
| Any screen | Cmd 01 on screen 1 | program end |

## 8. Business Rules

### BR-001: No auth program call exists in the staged entry point
No CLP is staged for SCH504 and the RPG calls no authority program. Access is enforced by
the calling menu and IBM i object authority; the MENUPRF read feeds only the audit trail.
Source: SCH504.RPG (no auth CALL; MENUPRF chain lines 49-52, user number used at lines
520-535).

### BR-002: The interface number is mandatory
A zero interface number on screen 1 raises error 01 "Please enter Interface no." and the
description is cleared.
Source: SCH504.RPG lines 182-187; ERR line 553.

### BR-003: The G/L batch wave number is mandatory and must exist
A zero wave raises error 02 "Invalid Wave no. entered."; a non-zero wave must be found on
the SCHGLIL1 chain (school transaction wave file) or error 02 is raised. The wave
description is displayed when the wave is found.
Source: SCH504.RPG lines 189-205; ERR line 554.

### BR-004: Cmd 03 (screen 1) opens the interface number search
SCH503 is called returning the interface number and wave number; both non-zero -> fill
screen 1, otherwise redisply.
Source: SCH504.RPG lines 100-112.

### BR-005: Cmd 04 (screen 1) opens the wave search
SCH501 is called returning a wave number; a non-zero return is chained against SCHGLI
and, when found, fills the wave field.
Source: SCH504.RPG lines 116-126.

### BR-006: Cmd 05 (screen 1) submits the file listing for batch print
SBMPGM is called with program name 'SCH505'; the user returns to screen 1 immediately.
Source: SCH504.RPG lines 130-134.

### BR-007: Roll keys browse interface numbers in file order
Roll-up reads the next SCHGLR record (positioned at file start on first use); roll-down
reads the previous record (positioned at file end on first use); each loads number,
description, wave and wave description.
Source: SCH504.RPG lines 138-178.

### BR-008: Screen 2 loads the existing record, or blanks for a new one
Chain SCHGLR on interface number + wave: found -> description and accounts loaded,
delete enabled; not found -> blanks, delete disabled.
Source: SCH504.RPG lines 207-231.

### BR-009: The description is mandatory
Blank description on screen 2 -> error 09.
Source: SCH504.RPG lines 309-315.

### BR-010: The G/L debit account is optional but, if entered, must exist
All-zero accepted; otherwise the entered combination is chained against GLMSTR
(major+minor+store -> error 05; major+minor -> error 06), GLMSTRL3 (minor+store -> error
07) or GLMSTRL5 (minor -> error 04); a bare major -> error 03; store only -> error 08.
Source: SCH504.RPG lines 317-404; ERR lines 555-560.

### BR-011: The G/L credit account follows the same existence rules
Identical decision tree on the credit side (same master files and error texts).
Source: SCH504.RPG lines 408-495.

### BR-012: Cmd 05 (screen 2) opens the G/L account search
GL0087 is called with the company number; a returned account fills the debit side when
the debit fields are all zero, otherwise the credit side when the credit fields are all
zero. The key was moved from Cmd 03 to Cmd 05 by the 16 Nov 2015 amendment (TAYLH).
Source: SCH504.RPG lines 251-285; header lines 7-8.

### BR-013: Delete requires two presses of Cmd 24 and only applies to existing records
First press arms the delete (error 10); second press deletes the SCHGLR record.
Source: SCH504.RPG lines 287-307; ERR line 562.

### BR-014: Save (Cmd 07) updates or creates with a full audit trail
Update: description, accounts + updated date (DAT507 DMY to YMD) / time / user. Create:
key (interface number + wave), description, accounts + created date / time / user,
updated fields zero.
Source: SCH504.RPG lines 501-546.

### BR-015: The interface file is opened auto-lock updatable
SCHGLR is an updatable file with automatic record locking; the selected record is locked
while screen 2 is displayed.
Source: SCH504.RPG line 22; CHAIN line 219.

## 9. User Stories

### US-001 | Be limited by menu and object authority

**As a** system security officer
**I want** this maintenance function to be reachable only through authorised menu paths
**So that** the G/L interface number register cannot be changed by unauthorised users

Acceptance Criteria:
- No CLP wrapper is staged for SCH504 and the program makes no auth program call; the
  staged entry point relies on the calling menu and IBM i object authority.
- The program resolves the signed-on user ID to a registered user number (MENUPRF) and
  records it in the created/updated audit fields of every save.
- If the user has no registered number, the audit fields are written as zero (the module
  does not refuse entry on that basis).

Source: SCH504.RPG lines 27-28, 49-52, 520-535; no CALL of an auth program in the source.

### US-002 | Find the right interface number

**As a** school administration user
**I want to** locate an interface number by typing it, searching by number, searching by
wave, or rolling
**So that** I can reach the record I need to maintain

Acceptance Criteria:
- I can type a 6-digit G/L Interface No directly on screen 1 and press Enter.
- Pressing Cmd 03 opens the interface number search (SCH503); a returned number and wave
  fill the screen; backing out (zero return) simply redisplays.
- Pressing Cmd 04 opens the wave search (SCH501); a found wave fills the wave field.
- The Roll-Up / Roll-Down keys step through existing SCHGLR records in file order,
  displaying each record's number, description, wave and wave description.
- A zero interface number shows error 01 "Please enter Interface no."; a wave that does
  not exist in the wave file shows error 02 "Invalid Wave no. entered."

Source: SCH504.RPG lines 100-205; SCH504FM.DSPF SCRN1 lines 37-64.

### US-003 | Create or update a G/L interface number

**As a** school administration user
**I want to** set the description and the G/L debit and credit accounts for an interface
number
**So that** the posting run numbers carry the correct accounts and description

Acceptance Criteria:
- Entering a number/wave combination that has no existing record opens screen 2 with
  blank detail fields (description, debit account, credit account) and the Delete key
  inactive.
- Entering an existing combination opens screen 2 with the current values and the Delete
  key active.
- On Cmd 07 the system validates: description not blank (error 09); each non-zero account
  exists in the G/L account master for the entered combination (errors 03-08).
- A passing Cmd 07 updates an existing record or creates a new one keyed by interface
  number + wave, records the saving user, date and time in the audit fields, and returns
  to screen 1.

Source: SCH504.RPG lines 207-231, 309-546.

### US-004 | Delete a G/L interface number

**As a** school administration user
**I want to** remove an interface number that is no longer needed
**So that** the register stays clean

Acceptance Criteria:
- The Delete key (Cmd 24) is available only when an existing record is loaded on screen 2.
- The first Cmd 24 press shows error 10 "Enter Cmd 24 again to accept deletion of this
  Interface no." and nothing is deleted.
- A second Cmd 24 press deletes the record and returns to screen 1.
- No check is made whether the number was already used on a posted G/L journal entry (see
  Known Gaps).

Source: SCH504.RPG lines 287-307; ERR line 562.

### US-005 | Use the G/L account search to fill in account numbers

**As a** school administration user
**I want to** pick a G/L account from a search instead of typing the major/minor/store
numbers
**So that** I do not mistype an account

Acceptance Criteria:
- On screen 2, Cmd 05 opens the G/L account search (GL0087) with the company number
  pre-set (this key was moved from Cmd 03 by the 16 Nov 2015 amendment).
- A returned account fills the debit side when the debit fields are all zero; otherwise
  it fills the credit side when the credit fields are all zero.
- Backing out of the search (zero return) leaves the fields unchanged.
- Filled values still pass the normal account existence validation on save.

Source: SCH504.RPG lines 251-285; SCH504.RPG header lines 7-8.

### US-006 | Print the interface number file

**As a** school administration user
**I want** a printed listing of the interface numbers
**So that** the register can be reviewed on paper

Acceptance Criteria:
- Cmd 05 on screen 1 submits the listing (report program SCH505) through the shared batch
  driver SBMPGM and immediately redisplays screen 1.
- The listing content and layout are produced by SCH505, which is not staged: "Unable to
  determine from source code."

Source: SCH504.RPG lines 128-134.

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| G/L Interface Number | SCHGLR | Interface number + wave number | Central -- created, read, updated, deleted on SCRN2 |
| School Transaction Wave Definition | SCHGLI (alias key SCHGLIL1) | Transaction type (SCHGLIL1 keyed by wave) | Read-only: wave existence check and wave description display |
| G/L Account Master | GLMSTR | Company + major + minor + store (and alias keys) | Read-only validation of debit/credit accounts |
| G/L Company Control | GLCNTL | single control record | Read: company number for account lookups |
| Menu Preference | MENUPRF | User ID | Read: signed-on user's registered number (audit trail) |
| Menu Control | MENUCTL | -- | Read: screen header text |

Note: SCHGLIL1 and GLMSTRL3 / GLMSTRL5 are not separate files -- they are alias keyed
views (KRENAME in the F-spec) of SCHGLI and GLMSTR used for the wave-by-number lookup and
for validating accounts that carry no major number.

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GL_INTERFACE_NUMBER {
        string InterfaceNumber PK
        string BatchWaveNo PK
        string Description
        string DebitAccountMajor
        string DebitAccountMinor
        string DebitAccountStore
        string CreditAccountMajor
        string CreditAccountMinor
        string CreditAccountStore
    }
    SCHOOL_GL_TXN_WAVE {
        string TransactionType PK
        string TransactionWaveNo
        string WaveDescription
    }
    GL_ACCOUNT_MASTER {
        string CompanyNo
        string AccountMajor
        string AccountMinor
        string AccountStore
    }
    MENU_PREFERENCE {
        string UserID PK
        string RegisteredUserNo
    }
    GL_INTERFACE_NUMBER }o--|| SCHOOL_GL_TXN_WAVE : "posts in wave"
    GL_INTERFACE_NUMBER }o--o| GL_ACCOUNT_MASTER : "debit posts to"
    GL_INTERFACE_NUMBER }o--o| GL_ACCOUNT_MASTER : "credit posts to"
    GL_INTERFACE_NUMBER }o--o| MENU_PREFERENCE : "created and updated by"
```

### 9A.3 Entity Definitions

#### 9A.3.1 G/L Interface Number (SCHGLR)

| Field | Type | Business meaning |
|---|---|---|
| SGLNUM | numeric(6,0) | G/L interface number (key part 1) |
| SGLBCH | numeric(2,0) | G/L batch wave number (key part 2; must exist in the wave file) |
| SGLDSC | char(30) | Interface description (mandatory) |
| SGLDM1 / SGLDM2 / SGLDM3 | numeric(4,0) / numeric(3,0) / numeric(3,0) | G/L debit account: major / minor / store |
| SGLCM1 / SGLCM2 / SGLCM3 | numeric(4,0) / numeric(3,0) / numeric(3,0) | G/L credit account: major / minor / store |
| SGLCDT / SGLCTI / SGLCID | numeric | Created date (YYYYMMDD) / time (HHMMSS) / user number -- set on first save only |
| SGLUDT / SGLUTI / SGLUID | numeric | Updated date / time / user number -- refreshed on every save |

Note: types inferred from program variable sizes and usage in SCH504.RPG; the physical
file definition is not staged.

#### 9A.3.2 School Transaction Wave Definition (SCHGLI / SCHGLIL1)

| Field | Type | Business meaning |
|---|---|---|
| SCHTYP | char(2) | Transaction type (primary key of SCHGLI) |
| SCHBCH | numeric(2,0) | G/L batch wave number (SCHGLIL1 keys on this, plus type) |
| SCHDSC | char(30) | Wave description, displayed next to the wave number |

Read-only here; maintained by the companion module S521 (SCH500).

#### 9A.3.3 G/L Account Master (GLMSTR)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | numeric | Company number (key part 1) |
| major | numeric(4,0) | Account major number (key part 2 on GLMSTR) |
| minor | numeric(3,0) | Account minor number (key part 3 on GLMSTR) |
| store | numeric(3,0) | Account store number (key part 4 on GLMSTR) |

Alias keys used for validation (KRENAME in SCH504.F-spec):
- GLMSTRL3: company + store + minor (accounts with no major, store present)
- GLMSTRL5: company + minor (accounts with no major, no store)

Field types inferred from the key-list construction in SCH504.RPG; the physical file
definition is not staged.

#### 9A.3.4 G/L Company Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | numeric | The company number used in every G/L account lookup |

Read once at start-up (sequential READ).

#### 9A.3.5 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID (key) | char | Signed-on IBM i user profile (SDS) |
| MENUSR | numeric(5,0) | Registered user number stored on created/updated audit fields |

#### 9A.3.6 Menu Control (MENUCTL)

Standard menu-control record (chained once at start-up, then closed); provides the centred
system name and screen title displayed on SCRN1 and SCRN2.

### 9A.4 Relationship Descriptions

- One **G/L Interface Number** record is keyed by interface number + batch wave number;
  the wave number must reference a **School Transaction Wave Definition** (existence
  checked via the SCHGLIL1 alias key; the wave description is displayed from it).
- The debit account (SGLDM1-3) and the credit account (SGLCM1-3) each reference, when
  non-zero, an account in the **G/L Account Master**; which key (major+minor+store,
  major+minor, store+minor, or minor) is used depends on which parts were entered.
- The record's created-by and updated-by fields store **Menu Preference** registered user
  numbers (name resolution is not done in this module).
- All relationships are application-enforced only; no database-level constraints exist in
  the staged source.

### 9A.5 Key Design Notes

- SCHGLR is opened updatable with automatic record locking; the chained record is locked
  while SCRN2 is displayed.
- The composite key (interface number + wave) allows the same interface number to appear
  for different waves; screen 1 therefore always carries both fields.
- The wave description on screen 1 is resolved by chaining SCHGLIL1 on the wave number;
  if the chain misses during browse the description simply stays blank (the hard wave
  validation happens on Enter).
- The debit and credit account validation trees are separate but identical in shape
  (six branches each); a bare major number is always rejected (error 03).
- The 16 Nov 2015 amendment moved the screen 2 G/L account search from Cmd 03 to Cmd 05
  (header note, TAYLH).

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Error |
|---|---|---|---|---|
| V-001 | SCRN1 | G/L Interface No | Non-zero | 01 |
| V-002 | SCRN1 | G/L Batch Wave No | Non-zero; must exist in the wave file (SCHGLIL1 chain) | 02 |
| V-003 | SCRN2 | Description | Not blank | 09 |
| V-004 | SCRN2 | G/L Debit Account | All zero, or exists per combination (section 6.2) | 03-08 |
| V-005 | SCRN2 | G/L Credit Account | Same as V-004 | 03-08 |
| V-006 | SCRN2 | Cmd 24 delete | Existing record only; second press required | 10 |

## 11. Business Objects

- **G/L Interface Number** -- the maintained object (SCHGLR): one record per interface
  number + wave with description and two G/L accounts.
- **School Transaction Wave** -- validated reference object (SCHGLI / SCHGLIL1): the
  batch wave the interface number posts in.
- **G/L Account** -- validated reference object (GLMSTR family): major/minor/store
  combinations within the company.

## 12. Database Analysis

### 12.1 SCHGLR -- G/L Interface Number (updatable, *A auto-lock)

Central entity. Key: interface number (SGLNUM) + wave (SGLBCH) via key list KEYGLR.
Created, updated, deleted on Cmd 07 / Cmd 24. Fields per section 9A.3.1. Physical
definition not staged.

### 12.2 SCHGLI / SCHGLIL1 -- School Transaction Wave Definition (keyed read)

SCHGLI keyed by transaction type (Cmd 04 wave fill); SCHGLIL1 alias keyed by wave
(existence check on Enter and description display on browse). Maintained by S521
(SCH500). Physical definitions not staged.

### 12.3 GLMSTR -- G/L Account Master (keyed read)

Keyed four ways via key lists: company+major+minor+store (KEYAC1), company+major+minor
(KEYAC2), company+store+minor (KEYAC3, alias GLMSTRL3), company+minor (KEYAC4, alias
GLMSTRL5). Physical definition not staged.

### 12.4 GLCNTL -- G/L Company Control (read)

Single control record read sequentially at start-up for the company number (GLCNTL.pf
staged in _SUBPROGRAMS).

### 12.5 MENUPRF / MENUCTL -- Menu Preference / Menu Control (read)

MENUPRF chained on the signed-on user ID for the audit user number; MENUCTL chained for
the screen header. Physical definitions not staged.

### 12.6 ERD Diagram

See section 9A.2 (Figure 4, `diagrams/fig4_erd.jpg`, mermaid source there).

## 13. Data Flow

1. User ID (SDS) -> MENUPRF -> registered user number (audit on save).
2. GLCNTL -> company number (all account keys).
3. Screen 1: number + wave (typed / SCH503 / SCH501 / roll keys) -> number non-zero +
   wave exists (SCHGLIL1) -> SCHGLR chain (number + wave).
4. Screen 2: entered description + accounts -> validation (GLMSTR family) -> UPDATE /
   WRITE SCHGLR with audit values (DATE10 date converted by DAT507, TIME, user number).
5. Cmd 24 -> DELETE SCHGLR (after second press).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Interface Number Selection (SCH504FM, record format: SCRN1)

- Title block: "SCH504-1" / "G/L Interface Number Maintenance"; centred system name
  (MENUCTL); date and time in the header.
- G/L Interface No (row 9): 6-digit zero-suppressed entry; red highlight when rejected
  (indicator 20); blue 30-char description (INTDSC) to the right.
- G/L Batch Wave No (row 11): 2-digit zero-suppressed entry; red highlight when rejected
  (indicator 21); blue 30-char wave description (SCHDSC, referenced from *LIBL/SCHGLI) to
  the right.
- Error line (row 21): 60-character red message.
- Keys: Cmd 01 Return; Cmd 03 Interface Search; Cmd 04 Wave Search; Cmd 05 Print File;
  Roll Keys active (Roll Up / Roll Down).

### 14.2 SCRN2 -- Record Detail (SCH504FM, record format: SCRN2)

- G/L Interface No (row 7) and G/L Batch Wave No (row 8): display only, pink, with the
  wave description referenced at row 8 column 43.
- Description (row 10): 30 characters; highlighted when blank (indicator 28).
- G/L Debit Account (row 12): major (4) - minor (3) - store (3), zero-suppressed,
  individual highlights (indicators 22/23/24).
- G/L Credit Account (row 14): same shape (indicators 25/26/27).
- Error line (row 21).
- Keys: Cmd 01 Return; Cmd 05 G/L Account Search; Cmd 07 Accept; Cmd 24 Delete (shown
  only for existing records).

## 15. Reports

- Cmd 05 (screen 1) submits report program SCH505 through SBMPGM (batch). SCH505 is not
  staged; the listing content and layout are "Unable to determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SCH503 | SCH504 (SCRN1 Cmd 03) | Interface number search | Not found |
| SCH501 | SCH504 (SCRN1 Cmd 04) | Wave search | Not found |
| SBMPGM | SCH504 (SCRN1 Cmd 05) | Batch submission of SCH505 listing | Available (CTLSRC) |
| GL0087 | SCH504 (SCRN2 Cmd 05) | G/L account search | Not found |
| DATE10 | SCH504 (start-up) | System date with century | Available (CTLSRC) |
| DAT507 | SCH504 (save) | Display date to storage date (DMY to YMD) | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SCH504FM | SCRN1, SCRN2 | Workstation; staged |

## 17. Error Handling

Ten compile-time error messages (ERR array, 60 chars each), displayed on the 60-char red
error line (row 21) of the active screen together with field-level red highlights
(indicators 20, 21, 22-28). See section 10 for the trigger mapping; full texts in the
wiki section 10. Error 10 is the two-press delete confirmation.

## 18. Security

- No CLP staged and no auth program call in SCH504; access is enforced by the calling
  menu and IBM i object authority.
- MENUPRF resolves the signed-on user for audit only (no gate).
- SCHGLR auto-lock: the record under edit is locked to other updaters while SCRN2 is
  displayed.
- Two-press delete; no in-use guard against posted G/L journal entries.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu] --> S[SCH504]
    S --> A[SCH503 interface search - not staged]
    S --> B[SCH501 wave search - not staged]
    S --> C[SBMPGM batch driver]
    C --> D[SCH505 listing - not staged]
    S --> E[GL0087 account search - not staged]
    S --> F[DATE10 date]
    S --> G[DAT507 date convert]
```

| Level | Program | Caller |
|---|---|---|
| 0 | Calling menu | -- |
| 1 | SCH504 | menu |
| 2 | SCH503, SCH501, SBMPGM, GL0087, DATE10, DAT507 | SCH504 |
| 3 | SCH505 | SBMPGM |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    S[SCH504 program] --> D[SCH504FM display file]
    S --> F1[SCHGLR - maintained]
    S --> F2[SCHGLI plus SCHGLIL1 - wave check]
    S --> F3[GLMSTR plus alias keys - validate]
    S --> F4[GLCNTL - company no]
    S --> F5[MENUPRF - user no]
    S --> F6[MENUCTL - header]
    S --> U1[DATE10 / DAT507 - dates]
    S --> U2[SBMPGM - batch]
    S --> U3[SCH503 - interface search]
    S --> U4[SCH501 - wave search]
    S --> U5[GL0087 - account search]
```

## 21. Logical Architecture

Two-screen OPM RPG maintenance program over one updatable keyed file (SCHGLR) with
reference reads (SCHGLI / SCHGLIL1, GLMSTR family, GLCNTL, MENUPRF, MENUCTL). Screen 1 is
the selector (number + wave, both validated); screen 2 is the validated editor with
update/create/delete. Shared utilities provide dates, account search and batch
submission. No database constraints -- all integrity is application-level (wave
existence check, account existence check, two-press delete).

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.6 |

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: two screens, a 15-rule business surface, and the two six-branch account
validation trees (debit lines 317-404, credit lines 408-495), which are near-duplicates
of the same trees in SCH500.

### 23.2 Notable Patterns

- SCH family two-screen maintenance pattern shared with SCH500 (SCRN506 uses a single
  screen instead).
- Composite-key chain via KLIST (KEYGLR = interface number + wave) rather than relying on
  the file's declared key.
- Two-press Cmd 24 delete confirmation via an "armed" flag and error 10 (same pattern as
  SCH500).
- GLMSTR opened once and re-aliased (KRENAME) under alternate keys for the no-major
  account levels.
- Named KG = Cmd 07 accept; KA = Cmd 01; KC = Cmd 03; KD = Cmd 04; KE = Cmd 05; KY =
  Cmd 24.

### 23.3 Missing Documentation

- SCH503 (interface search), SCH501 (wave search), SCH505 (listing), GL0087 (account
  search): not staged -- behaviours beyond call parameters are "Unable to determine from
  source code."
- SCHGLR / SCHGLI / GLMSTR / MENUPRF physical definitions not staged; layouts inferred
  from usage.

### 23.4 Commented-out / removed code

- None found in the staged SCH504.RPG (no column-7 '-' lines; the only '*' lines are the
  standard comment banners).
- 16 Nov 2015 amendment (TAYLH) moved the screen 2 G/L account search from Cmd 03 to
  Cmd 05; DSPF SCRN2 timestamp 20151116 confirms the DDS side of the change.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHGLR | Update target; physical definition Not found |
| SCHGLI / SCHGLIL1 | Read; physical definition Not found |
| GLMSTR (incl. aliases GLMSTRL3 / GLMSTRL5) | Read; physical definition Not found |
| GLCNTL | Available (staged GLCNTL.pf in _SUBPROGRAMS) |
| MENUPRF, MENUCTL | Available (CTLSRC) -- read |

### A.2 Programs

| Program | Availability |
|---|---|
| SCH503 | Not found |
| SCH501 | Not found |
| SCH505 | Not found |
| GL0087 | Not found |
| SBMPGM | Available (CTLSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SCH504FM | Available (staged) |

### A.4 Printer Files

None staged (SCH505's printer file, if any, is not staged).

### A.5 Summary

6 callee programs, 6 database files (1 updatable), 1 display file. Four programs
(SCH503, SCH501, SCH505, GL0087) are Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SCH504.RPG | 562 | 01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\SCH504.RPG |
| SCH504FM.DSPF | 160 | 01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\SCH504FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S525, batch S521-S525) -- copied+adapted from S522 set (same program SCH504 under two S Nos; see S501_S600_DOC_BUILD_INSTRUCTIONS.md section 10.1) |

## Appendix D: Program Call Matrix

### SCH504.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (start-up) | CTLSRC (available) |
| SCH503 | Cmd 03 interface search (SCRN1) | Not found |
| SCH501 | Cmd 04 wave search (SCRN1) | Not found |
| SBMPGM | Cmd 05 batch listing of SCH505 | CTLSRC (available) |
| GL0087 | Cmd 05 account search (SCRN2) | Not found |
| DAT507 | Date conversion on save | CTLSRC (available) |

---
## Provenance

Module S525 documentation copied+adapted from the S522 set: SCH504 is the same program
under two S Nos in this batch (S522 written fresh, S525 copied+adapted per
S501_S600_DOC_BUILD_INSTRUCTIONS.md section 10.1), from the staged sources in
01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\ (batch S521-S525, agent log
05_OUTPUT\_BUILDLOG_S521_S525.md). No CLP staged for this module -- the no-CLP-wrapper
rule applies (see BR-001 / section 18).
