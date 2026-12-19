# SCH500 -- Maint School Transaction Code
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S521.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12.7 |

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

Maint School Transaction Code (module S521, program SCH500 / SCH500FM) maintains the
school-to-general-ledger interface transaction wave definitions. Each definition links a
transaction type (STXTYP table value) to a G/L batch wave number, a debit or credit
orientation, a G/L debit account, a G/L credit account, a wave description, and a report
flag. The program has two screens: type selection (SCRN1) and definition detail (SCRN2)
with save (Cmd 07) and two-press delete (Cmd 24). No CLP wrapper is staged; the program is
the entry point.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\SCH500.RPG | 585 | Main program: two-screen maintenance of SCHGLI |
| 01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\SCH500FM.DSPF | 166 | Screen SCH500FM (records SCRN1, SCRN2) |

### 1.2 Scope

In scope: start-up lookups (MENUCTL, DATE10, GLCNTL, MENUPRF), transaction type
selection/validation (entry, '?' prompt, Cmd 03 search, roll keys), screen 2 validation
(wave, D/C, both account trees, description, report flag), Cmd 07 save (update/create with
audit), Cmd 24 two-press delete, Cmd 05 batch listing submission. Out of scope: SCH501 /
SCH502 / GL0087 internals (not staged), TBLF03 / TBLF04 / SBMPGM / DATE10 / DAT507
internals (available utilities).

## 2. Program Overview

### 2.1 SCH500.RPG (main program, OPM -- no CLP staged)

- F-spec: SCH500FM (workstation); GLCNTL, GLMSTR (+ KRENAME GLMSTRL3, GLMSTRL5), MENUCTL
  (UC), MENUPRF, all keyed/read; SCHGLI updatable keyed with *A auto-lock. ERR message
  subfile (11 x 60 chars).
- I-spec: SDS for the signed-on user ID (columns 254-263).
- Start-up: CHAIN/CLOSE MENUCTL; CALL DATE10 (system date); READ GLCNTL for the company
  number; OPEN/CHAIN/CLOSE MENUPRF by user ID for the registered user number; build key
  lists KEYAC1 (company+major+minor+store), KEYAC2 (company+major+minor), KEYAC3
  (company+store+minor), KEYAC4 (company+minor).
- Main loop: tag SCR1 (EXFMT SCRN1) -> tag SCR2 (EXFMT SCRN2); subroutines TYPDSC
  (STXTYP description lookup via TBLF04).

### 2.2 SCH500FM.DSPF (screen)

- SCRN1 (24x80): title "SCH500-1 / School to G/L Interface Maintenance"; input:
  Transaction Type (XTYPE, 2A, alphanumeric CHECK(ER), '?' hint) at row 9; display: type
  description (XBLDSC, 35A), error line (60A red, row 20), system date; keys CF01, CF03,
  CF05, ROLLUP(88), ROLLDOWN(89); help: Cmd 01 Return, Cmd 03 Txn Type Search, Cmd 05
  Print File, Roll Keys Active.
- SCRN2: title "SCH500-2"; display: type (XCHTYP, numeric, pink) + description; input:
  Transaction Wave (XWAVE, 2Y 0, zero-suppressed) row 7, Debit/Credit (XDRCR, 1A, "(D-Debit,
  C-Credit)" hint) row 9, G/L Debit Account XDRMAJ-XDRMIN-XDRSTR (4-3-3, zero-suppressed)
  row 11, G/L Credit Account XCRMAJ-XCRMIN-XCRSTR row 12, Description (XDESC, 30A) row 14,
  Report Y/N (XRPTYN, 1A) row 16; error line row 20; keys CF01, CF03, CF07, CF24 (delete,
  enabled only for existing records, N91); help: Cmd 01 Return, Cmd 07 Accept, Cmd 03
  G/L Account Search, Cmd 24 Delete.

## 3. Functional Specification

### 3.1 Start-up

Menu control record chained for screen headers; system date retrieved (DATE10); company
number read from GLCNTL (used in every G/L account key); signed-on user ID (SDS) chained
to MENUPRF to obtain the registered user number stored in audit fields on save.

### 3.2 Screen 1 -- transaction type selection

- Cmd 01 (Return): end the program.
- Cmd 03 (Txn Type Search): CALL SCH501; a non-zero return loads the type and its
  description; a zero return redisplays.
- Cmd 05 (Print File): CALL SBMPGM PARM 'SCH502' (batch listing of the file); redisplays.
- Roll-Up (88): next SCHGLI record sequentially (SETLL to file start on first use); its
  transaction type and description are displayed (description via TBLF04).
- Roll-Down (89): previous SCHGLI record (SETGT to file end on first use); same display.
- '?' in the type field: TBLF03 prompts from the STXTYP table; the chosen value is adopted.
- Validation (every Enter): blank type -> error 01; type not available in STXTYP (TBLF04
  flag not 'Y') -> error 01 and description cleared.
- On a valid type, SCHGLI is chained on the type: found -> screen 2 loaded with current
  values and delete key enabled; not found -> screen 2 blank (new) with delete key
  disabled.

### 3.3 Screen 2 -- definition detail

- Cmd 01 (Return): clear the type and description; back to screen 1.
- Cmd 03 (G/L Account Search): CALL GL0087 with the company number; a returned account
  fills the debit fields if they are all zero, otherwise the credit fields if they are all
  zero; a zero return leaves the fields unchanged.
- Cmd 24 (Delete, existing records only): first press -> "delete armed" flag + error 11;
  second press -> DELETE the SCHGLI record and back to screen 1.
- Validation (every Enter, before accept):
  - wave zero -> error 02;
  - D/C not 'D'/'C' -> error 10;
  - debit account tree (see 6.2) -> errors 03-08;
  - credit account tree (same shape) -> errors 03-08;
  - description blank -> error 09;
  - report flag not 'Y'/'N' -> error 10.
- Cmd 07 (Accept): existing record -> UPDATE SCHGLI (wave, D/C, both accounts,
  description, report flag; updated date via DAT507, time, user number); new record ->
  WRITE SCHGLI (type, wave=0 defaults replaced by entered values, summary group 0, VAT
  flag blank, retail-only blank, retail-to-cost blank, created date/time/user; updated
  fields zero). Returns to screen 1 with the type cleared.

## 4. Logical Application Structure

```
SCH500 (entry point, no CLP staged)
|-- start-up: MENUCTL (chain), DATE10, GLCNTL (read), MENUPRF (chain)
|-- SCR1 loop
|   |-- SCH501        (Cmd 03 type search)        [not staged]
|   |-- SBMPGM/SCH502 (Cmd 05 batch listing)      [SCH502 not staged]
|   |-- TBLF03        ('?' type prompt)
|   |-- TBLF04        (type description)
|   +-- SCHGLI (chain by type; read on roll keys)
|-- SCR2 loop
|   |-- GL0087        (Cmd 03 account search)     [not staged]
|   |-- GLMSTR / GLMSTRL3 / GLMSTRL5 (account validation)
|   +-- SCHGLI (update / write / delete)
+-- TYPDSC subroutine (TBLF04 description)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the module from the calling menu (or from S523 Cmd 03). Start-up fetches
the screen header, the system date, the company number and the signed-on user's
registered number. Screen 1 asks for a transaction type, entered directly, via Cmd 03
search, via the '?' STXTYP prompt, or via the roll keys. The type is validated against
the STXTYP table (blank or unknown -> error 01). A valid type chains SCHGLI: an existing
definition loads screen 2 with its values (delete enabled); otherwise screen 2 opens
blank for a new definition (delete disabled). On screen 2 the user completes the wave,
D/C flag, both G/L accounts, description and report flag. Every Enter runs the full
validation cascade; Cmd 07 then updates or creates the record with the audit trail and
returns to screen 1. Cmd 24 deletes an existing record after a confirming second press.
Cmd 05 (screen 1) submits the file listing to run in batch.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SCH500 from menu or from S523 Cmd03] --> B[Load menu header, system date, company no, user no]
    B --> C[Screen 1: Transaction Type]
    C --> D{Command key}
    D -- Cmd01 --> Z[End]
    D -- Cmd03 --> E[Txn type search SCH501]
    E --> F{Type returned}
    F -- zero --> C
    F -- ok --> G[Validate type against STXTYP]
    D -- Cmd05 --> H[Submit SCH502 listing via SBMPGM]
    H --> C
    D -- Roll keys --> I[Read next/prev SCHGLI record]
    I --> G
    G -- invalid or blank --> J[Error 01]
    J --> C
    G -- valid --> K[Chain SCHGLI on type]
    K --> L[Screen 2: wave, D/C, accounts, description, report flag]
    L --> M{Command key}
    M -- Cmd01 --> C
    M -- Cmd03 --> N[G/L account search GL0087 fills blank side]
    N --> L
    M -- Cmd24 first press --> O[Error 11: press Cmd 24 again]
    O -- Cmd24 again --> P[Delete record, back to screen 1]
    P --> C
    M -- Enter or Cmd07 --> Q[Validate wave, D/C, accounts, description, report flag]
    Q -- fail --> R[Error 02, 03, 04, 05, 06, 07, 08, 09 or 10]
    R --> L
    Q -- ok existing --> S[Update record + update audit]
    Q -- ok new --> T[Create record + created and update audit]
    S --> C
    T --> C
```

## 6. Decision Logic

### 6.1 Type validation (screen 1)

Blank type -> error 01. Non-blank type -> TBLF04 ('STXTYP'); availability flag not 'Y' ->
error 01, description cleared. Otherwise description shown and SCHGLI chained.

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

SCHGLI chain at screen 1 load sets the found/not-found state. Cmd 07 with the record
found -> UPDATE (values + updated audit); not found -> WRITE (values + created audit,
summary group 0, VAT/retail flags blank, updated fields zero).

### 6.4 Delete

Cmd 24 is compiled only into the existing-record path (DSPF N91 CF24). First press sets
the armed flag (error 11); second press deletes.

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Screen 1 (no type) | valid type entered | Screen 2 (new, delete disabled) |
| Screen 1 (no type) | existing type entered | Screen 2 (loaded, delete enabled) |
| Screen 2 (new) | Cmd 07 valid | Screen 1 (record created) |
| Screen 2 (existing) | Cmd 07 valid | Screen 1 (record updated) |
| Screen 2 (existing) | Cmd 24 first press | Screen 2 (delete armed, error 11) |
| Screen 2 (delete armed) | Cmd 24 second press | Screen 1 (record deleted) |
| Screen 2 | Cmd 01 | Screen 1 (no write) |
| Any screen | Cmd 01 on screen 1 | program end |

## 8. Business Rules

### BR-001: No auth program call exists in the staged entry point
No CLP is staged for SCH500 and the RPG calls no authority program. Access is enforced by
the calling menu and IBM i object authority; the MENUPRF read feeds only the audit trail.
Source: SCH500.RPG (no auth CALL; MENUPRF chain lines 43-46, user number used at lines
526-541).

### BR-002: Transaction type is mandatory and must be a valid STXTYP table value
Blank type -> error 01; a type TBLF04 does not report available -> error 01 with the
description cleared.
Source: SCH500.RPG lines 155-169, 557-572; ERR line 575.

### BR-003: Transaction type '?' opens the STXTYP table prompt
'?' in either position of the type invokes TBLF03 on table STXTYP; the chosen value is
adopted and its description refreshed.
Source: SCH500.RPG lines 143-151.

### BR-004: Cmd 03 (screen 1) opens the transaction type search
SCH501 is called; a zero return simply redisplays screen 1.
Source: SCH500.RPG lines 88-97.

### BR-005: Cmd 05 submits the file listing for batch print
SBMPGM is called with program name 'SCH502'; the user returns to screen 1 immediately.
Source: SCH500.RPG lines 101-105.

### BR-006: Roll keys browse transaction definitions in file order
Roll-up reads the next record (positioned at file start on first use); roll-down reads
the previous record (positioned at file end on first use); the record's type and
description are displayed.
Source: SCH500.RPG lines 109-139.

### BR-007: Screen 2 loads the existing definition, or blanks for a new one
Chain SCHGLI on the type: found -> values loaded and delete enabled; not found -> blanks
and delete disabled.
Source: SCH500.RPG lines 173-207.

### BR-008: Transaction wave number is mandatory
Zero wave -> error 02.
Source: SCH500.RPG lines 283-287.

### BR-009: Debit/Credit flag must be D or C
Any other value -> error 10.
Source: SCH500.RPG lines 291-296.

### BR-010: The G/L debit account is optional but, if entered, must exist
All-zero accepted; otherwise the entered combination is chained against GLMSTR
(major+minor+store -> error 05; major+minor -> error 06), GLMSTRL3 (minor+store -> error
07) or GLMSTRL5 (minor -> error 04); a bare major -> error 03; store only -> error 08.
Source: SCH500.RPG lines 300-385; ERR lines 577-582.

### BR-011: The G/L credit account follows the same existence rules
Identical decision tree on the credit side (same master files and error texts).
Source: SCH500.RPG lines 391-476.

### BR-012: Wave description is mandatory
Blank description -> error 09.
Source: SCH500.RPG lines 482-486.

### BR-013: Report flag must be Y or N
Any other value -> error 10.
Source: SCH500.RPG lines 490-495.

### BR-014: Cmd 03 (screen 2) opens the G/L account search
GL0087 is called with the company number; a returned account fills the debit side when
the debit fields are all zero, otherwise the credit side when the credit fields are all
zero.
Source: SCH500.RPG lines 229-261.

### BR-015: Delete requires two presses of Cmd 24 and only applies to existing records
First press arms the delete (error 11); second press deletes the SCHGLI record.
Source: SCH500.RPG lines 265-277; ERR line 585.

### BR-016: Save (Cmd 07) updates or creates with a full audit trail
Update: values + updated date (DAT507 DMY to YMD) / time / user. Create: values + created
date / time / user, summary group 0, VAT flag blank, retail-only blank, retail-to-cost
blank, updated fields zero.
Source: SCH500.RPG lines 501-549.

### BR-017: The transaction file is opened auto-lock updatable
SCHGLI is an updatable file with automatic record locking; the selected record is locked
while screen 2 is displayed.
Source: SCH500.RPG line 16; CHAIN line 188.

## 9. User Stories

### US-001 | Be limited by menu and object authority

**As a** system security officer
**I want** this maintenance function to be reachable only through authorised menu paths
**So that** the school-to-G/L transaction mapping cannot be changed by unauthorised users

Acceptance Criteria:
- No CLP wrapper is staged for SCH500 and the program makes no auth program call; the
  staged entry point relies on the calling menu and IBM i object authority.
- The program resolves the signed-on user ID to a registered user number (MENUPRF) and
  records it in the created/updated audit fields of every save.
- If the user has no registered number, the audit fields are written as zero (the module
  does not refuse entry on that basis).

Source: SCH500.RPG lines 21-22, 43-46, 526-541; no CALL of an auth program in the source.

### US-002 | Find the right transaction type

**As a** school administration user
**I want to** locate a transaction type by typing it, searching, prompting, or rolling
**So that** I can reach the definition I need to maintain

Acceptance Criteria:
- I can type a 2-character transaction type directly on screen 1 and press Enter.
- Pressing Cmd 03 opens the transaction type search (SCH501); if I back out (zero return),
  screen 1 simply redisplays.
- Typing '?' opens the STXTYP table prompt; the chosen value and its description fill the
  field.
- A blank or unrecognised type shows error 01 "Invalid Transaction Type entered." and the
  description is cleared.
- The Roll-Up / Roll-Down keys step through existing SCHGLI records in file order,
  displaying each record's transaction type and description.

Source: SCH500.RPG lines 77-151, 155-169; SCH500FM.DSPF SCRN1 lines 10-11, 40-54.

### US-003 | Create or update a school transaction code definition

**As a** school administration user
**I want to** set the G/L batch wave, debit/credit orientation, both G/L accounts, the
wave description and the report flag for a transaction type
**So that** school transactions of that type post to the correct G/L accounts

Acceptance Criteria:
- Entering a type that has no existing definition opens screen 2 with blank detail fields
  (wave, D/C, debit account, credit account, description, report flag) and the Delete key
  inactive.
- Entering an existing type opens screen 2 with the current values and the Delete key
  active.
- On Cmd 07 the system validates: wave non-zero (error 02); D/C is D or C (error 10);
  each non-zero account exists in the G/L account master for the entered combination
  (errors 03-08); description not blank (error 09); report flag Y or N (error 10).
- A passing Cmd 07 updates an existing record or creates a new one (new records default
  summary group to 0 and VAT/retail flags to blank) and records the saving user, date and
  time in the audit fields; the screen returns to screen 1.

Source: SCH500.RPG lines 171-207, 281-549.

### US-004 | Delete a school transaction code definition

**As a** school administration user
**I want to** remove a transaction code definition that is no longer used
**So that** the mapping library stays clean

Acceptance Criteria:
- The Delete key (Cmd 24) is available only when an existing definition is loaded on
  screen 2.
- The first Cmd 24 press shows error 11 "Enter Cmd 24 again to accept deletion of SCH to
  G/L details." and nothing is deleted.
- A second Cmd 24 press deletes the record and returns to screen 1.
- No check is made whether the type is referenced by G/L interface numbers or posted
  transactions (see Known Gaps).

Source: SCH500.RPG lines 263-279; ERR line 585.

### US-005 | Use the G/L account search to fill in account numbers

**As a** school administration user
**I want to** pick a G/L account from a search instead of typing the major/minor/store
numbers
**So that** I do not mistype an account

Acceptance Criteria:
- On screen 2, Cmd 03 opens the G/L account search (GL0087) with the company number
  pre-set.
- A returned account fills the debit side when the debit fields are all zero; otherwise it
  fills the credit side when the credit fields are all zero.
- Backing out of the search (zero return) leaves the fields unchanged.
- Filled values still pass the normal account existence validation on save.

Source: SCH500.RPG lines 227-261.

### US-006 | Print the transaction code file

**As a** school administration user
**I want** a printed listing of the transaction code definitions
**So that** the mapping can be reviewed on paper

Acceptance Criteria:
- Cmd 05 on screen 1 submits the listing (report program SCH502) through the shared batch
  driver SBMPGM and immediately redisplays screen 1.
- The listing content and layout are produced by SCH502, which is not staged: "Unable to
  determine from source code."

Source: SCH500.RPG lines 99-105.

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Transaction Wave Definition | SCHGLI | Transaction type | Central -- created, read, updated, deleted on SCRN2 |
| G/L Account Master | GLMSTR | Company + major + minor + store (and alias keys) | Read-only validation of debit/credit accounts |
| G/L Company Control | GLCNTL | single control record | Read: company number for account lookups |
| Field Table | TBLFLD | Table + value | Read: STXTYP transaction type codes and descriptions |
| Menu Preference | MENUPRF | User ID | Read: signed-on user's registered number (audit trail) |
| Menu Control | MENUCTL | -- | Read: screen header text |

Note: GLMSTRL3 and GLMSTRL5 are not separate files -- they are alias keyed views of
GLMSTR (KRENAME in the F-spec) used to validate accounts that carry no major number.

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_GL_TXN_WAVE {
        string TransactionType PK
        string TransactionWaveNo
        string DebitCreditFlag
        string DebitAccountMajor
        string DebitAccountMinor
        string DebitAccountStore
        string CreditAccountMajor
        string CreditAccountMinor
        string CreditAccountStore
        string WaveDescription
        string ReportFlag
    }
    GL_ACCOUNT_MASTER {
        string CompanyNo
        string AccountMajor
        string AccountMinor
        string AccountStore
    }
    FIELD_TABLE {
        string TableCode
        string TableValue
        string TableDescription
    }
    MENU_PREFERENCE {
        string UserID PK
        string RegisteredUserNo
    }
    SCHOOL_GL_TXN_WAVE }o--o| GL_ACCOUNT_MASTER : "debit posts to"
    SCHOOL_GL_TXN_WAVE }o--o| GL_ACCOUNT_MASTER : "credit posts to"
    SCHOOL_GL_TXN_WAVE }o--|| FIELD_TABLE : "type described by"
    SCHOOL_GL_TXN_WAVE }o--o| MENU_PREFERENCE : "created and updated by"
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Transaction Wave Definition (SCHGLI)

| Field | Type | Business meaning |
|---|---|---|
| SCHTYP | char(2) | Transaction type (key); validated against the STXTYP table |
| SCHBCH | numeric(2,0) | G/L batch wave number (mandatory) |
| SCHDC | char(1) | Debit/credit orientation: 'D' or 'C' |
| SCIAC1 / SCIAC2 / SCIAC3 | numeric(4,0) / numeric(3,0) / numeric(3,0) | G/L debit account: major / minor / store |
| SCOAC1 / SCOAC2 / SCOAC3 | numeric(4,0) / numeric(3,0) / numeric(3,0) | G/L credit account: major / minor / store |
| SCHDSC | char(30) | Wave description (mandatory) |
| SCHRPT | char(1) | Report flag: 'Y' or 'N' |
| SCHVSG | numeric | Summary group -- defaulted to 0 on create |
| SCHVIO | char | VAT in/out/neutral flag -- defaulted to blank on create |
| SCHRTL | char | Retail-only flag -- defaulted to blank on create |
| SCHRTC | char | Retail-to-cost flag -- defaulted to blank on create |
| SCHCDT / SCHCTI / SCHCID | numeric | Created date (YYYYMMDD) / time (HHMMSS) / user number -- set on first save only |
| SCHUDT / SCHUTI / SCHUID | numeric | Updated date / time / user number -- refreshed on every save |

Note: types inferred from program variable sizes and usage in SCH500.RPG; the physical
file definition is not staged.

#### 9A.3.2 G/L Account Master (GLMSTR)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | numeric | Company number (key part 1) |
| major | numeric(4,0) | Account major number (key part 2 on GLMSTR) |
| minor | numeric(3,0) | Account minor number (key part 3 on GLMSTR) |
| store | numeric(3,0) | Account store number (key part 4 on GLMSTR) |

Alias keys used for validation (KRENAME in SCH500.F-spec):
- GLMSTRL3: company + store + minor (accounts with no major, store present)
- GLMSTRL5: company + minor (accounts with no major, no store)

Field types inferred from the key-list construction in SCH500.RPG; the physical file
definition is not staged.

#### 9A.3.3 G/L Company Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | numeric | The company number used in every G/L account lookup |

Read once at start-up (sequential READ).

#### 9A.3.4 Field Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| Table code / value | char(6) + char(6) | 'STXTYP' + transaction type |
| TBLDSC | char(35) | Transaction type description shown on the screens |
| TBLVAL availability flag | char(1) | 'Y' when the value is a valid table entry (gates error 01) |

Accessed only through the TBLF03 (prompt) and TBLF04 (description) utilities.

#### 9A.3.5 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID (key) | char | Signed-on IBM i user profile (SDS) |
| MENUSR | numeric(5,0) | Registered user number stored on created/updated audit fields |

#### 9A.3.6 Menu Control (MENUCTL)

Standard menu-control record (chained once at start-up, then closed); provides the centred
system name and screen title displayed on SCRN1 and SCRN2.

### 9A.4 Relationship Descriptions

- One **School Transaction Wave Definition** is keyed by exactly one transaction type; the
  type must be a value of the STXTYP **Field Table** partition (validated via TBLF04).
- The debit account (SCIAC1-3) and the credit account (SCOAC1-3) each reference, when
  non-zero, an account in the **G/L Account Master**; which key (major+minor+store,
  major+minor, store+minor, or minor) is used depends on which parts were entered.
- The definition's created-by and updated-by fields store **Menu Preference** registered
  user numbers (name resolution is not done in this module).
- All relationships are application-enforced only; no database-level constraints exist in
  the staged source.

### 9A.5 Key Design Notes

- SCHGLI is opened updatable with automatic record locking; the chained type record is
  locked while SCRN2 is displayed.
- The debit and credit account validation trees are separate but identical in shape
  (six branches each); a bare major number is always rejected (error 03).
- GLMSTR is opened once and re-aliased under two different key lists (GLMSTRL3, GLMSTRL5)
  rather than maintaining separate physical files for the no-major account levels.
- Roll-key browsing is unvalidated: it shows whatever types exist in SCHGLI, even types
  that would fail STXTYP validation on direct entry.

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Error |
|---|---|---|---|---|
| V-001 | SCRN1 | Transaction Type | Not blank; available in STXTYP | 01 |
| V-002 | SCRN2 | Transaction Wave | Non-zero | 02 |
| V-003 | SCRN2 | Debit/Credit | 'D' or 'C' | 10 |
| V-004 | SCRN2 | G/L Debit Account | All zero, or exists per combination (section 6.2) | 03-08 |
| V-005 | SCRN2 | G/L Credit Account | Same as V-004 | 03-08 |
| V-006 | SCRN2 | Description | Not blank | 09 |
| V-007 | SCRN2 | Report (Y/N) | 'Y' or 'N' | 10 |
| V-008 | SCRN2 | Cmd 24 delete | Existing record only; second press required | 11 |

## 11. Business Objects

- **School Transaction Wave Definition** -- the maintained object (SCHGLI): one record per
  transaction type with wave, orientation, two G/L accounts, description and report flag.
- **G/L Account** -- validated reference object (GLMSTR family): major/minor/store
  combinations within the company.
- **Transaction Type** -- STXTYP table value (TBLFLD): 2-character code + description.

## 12. Database Analysis

### 12.1 SCHGLI -- School Transaction Wave Definition (updatable, *A auto-lock)

Central entity. Key: transaction type (SCHTYP). Created, updated, deleted on Cmd 07 /
Cmd 24. Fields per section 9A.3.1. Physical definition not staged.

### 12.2 GLMSTR -- G/L Account Master (keyed read)

Keyed four ways via key lists: company+major+minor+store (KEYAC1), company+major+minor
(KEYAC2), company+store+minor (KEYAC3, alias GLMSTRL3), company+minor (KEYAC4, alias
GLMSTRL5). Physical definition not staged.

### 12.3 GLCNTL -- G/L Company Control (read)

Single control record read sequentially at start-up for the company number (GLCNTL.pf
staged in _SUBPROGRAMS).

### 12.4 TBLFLD -- Field Table (read, via TBLF03 / TBLF04)

STXTYP partition: transaction type codes and descriptions. Physical definition not
staged.

### 12.5 MENUPRF -- Menu Preference (keyed read)

Chained on the signed-on user ID; the registered user number (MENUSR) is written to audit
fields. Physical definition not staged.

### 12.6 MENUCTL -- Menu Control (read)

Screen header text; chained at start-up, closed immediately.

### 12.7 ERD Diagram

See section 9A.2 (Figure 4, `diagrams/fig4_erd.jpg`, mermaid source there).

## 13. Data Flow

1. User ID (SDS) -> MENUPRF -> registered user number (audit on save).
2. GLCNTL -> company number (all account keys).
3. Screen 1: type (typed / SCH501 / TBLF03 / roll keys) -> STXTYP check (TBLF04) ->
   SCHGLI chain.
4. Screen 2: entered wave, D/C, accounts, description, report flag -> validation (SCHGLI
   not involved; GLMSTR family for accounts) -> UPDATE/WRITE SCHGLI with audit values
   (DATE10 date converted by DAT507, TIME, user number).
5. Cmd 24 -> DELETE SCHGLI (after second press).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Transaction Type Entry (SCH500FM, record format: SCRN1)

- Title block: "SCH500-1" / "School to G/L Interface Maintenance"; centred system name
  (MENUCTL); date and time in the header.
- Transaction Type. (row 9): 2-character alphanumeric entry, zero-tolerant display;
  '?' hint at column 40 opens the STXTYP prompt; red highlight when blank is rejected
  (indicator 20).
- Transaction Type description (row 9, column 43): blue display, 35 characters, from
  TBLF04.
- Error line (row 20): 60-character red message.
- Keys: Cmd 01 Return; Cmd 03 Txn Type Search; Cmd 05 Print File; Roll Keys active
  (Roll Up / Roll Down).

### 14.2 SCRN2 -- Definition Detail (SCH500FM, record format: SCRN2)

- Transaction Type (row 6): display only (numeric display of the type), pink, with blue
  description.
- G/L Batch Wave No. (row 7): 2-digit zero-suppressed entry; highlighted when rejected
  (indicator 21).
- Debit/Credit (row 9): 1 character, hint "(D-Debit, C-Credit)"; highlighted when invalid
  (indicator 30).
- G/L Debit Account (row 11): major (4 digits) - minor (3) - store (3), zero-suppressed,
  individual highlights (indicators 22/23/24).
- G/L Credit Account (row 12): same shape (indicators 25/26/27).
- Description (row 14): 30 characters; highlighted when blank (indicator 28).
- Report (Y/N) (row 16): 1 character; highlighted when invalid (indicator 29).
- Error line (row 20).
- Keys: Cmd 01 Return; Cmd 03 G/L Account Search; Cmd 07 Accept; Cmd 24 Delete (shown
  only for existing records).

## 15. Reports

- Cmd 05 (screen 1) submits report program SCH502 through SBMPGM (batch). SCH502 is not
  staged; the listing content and layout are "Unable to determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SCH501 | SCH500 (SCRN1 Cmd 03) | Transaction type search | Not found |
| SBMPGM | SCH500 (SCRN1 Cmd 05) | Batch submission of SCH502 listing | Available (CTLSRC) |
| GL0087 | SCH500 (SCRN2 Cmd 03) | G/L account search | Not found |
| TBLF03 | SCH500 ('?' prompt) | STXTYP table prompt | Available (MMSRC) |
| TBLF04 | SCH500 (TYPDSC) | STXTYP description / availability | Available (MMSRC) |
| DATE10 | SCH500 (start-up) | System date with century | Available (CTLSRC) |
| DAT507 | SCH500 (save) | Display date to storage date (DMY to YMD) | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SCH500FM | SCRN1, SCRN2 | Workstation; staged |

## 17. Error Handling

Eleven compile-time error messages (ERR array, 60 chars each), displayed on the 60-char
red error line (row 20) of the active screen together with field-level red highlights
(indicators 20-30, 85). See section 10 for the trigger mapping; full texts in the wiki
section 10. Error 11 is the two-press delete confirmation.

## 18. Security

- No CLP staged and no auth program call in SCH500; access is enforced by the calling
  menu and IBM i object authority.
- MENUPRF resolves the signed-on user for audit only (no gate).
- SCHGLI auto-lock: the record under edit is locked to other updaters while SCRN2 is
  displayed.
- Two-press delete; no in-use guard against other SCH family files.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu or S523 Cmd03] --> S[SCH500]
    S --> A[SCH501 type search - not staged]
    S --> B[SBMPGM batch driver]
    B --> C[SCH502 listing - not staged]
    S --> D[GL0087 account search - not staged]
    S --> E[TBLF03 prompt]
    S --> F[TBLF04 description]
    S --> G[DATE10 date]
    S --> H[DAT507 date convert]
```

| Level | Program | Caller |
|---|---|---|
| 0 | Calling menu (or SCH506/S523) | -- |
| 1 | SCH500 | menu |
| 2 | SCH501, SBMPGM, GL0087, TBLF03, TBLF04, DATE10, DAT507 | SCH500 |
| 3 | SCH502 | SBMPGM |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    S[SCH500 program] --> D[SCH500FM display file]
    S --> F1[SCHGLI - maintained]
    S --> F2[GLMSTR plus alias keys - validate]
    S --> F3[GLCNTL - company no]
    S --> F4[MENUPRF - user no]
    S --> F5[MENUCTL - header]
    S --> U1[TBLF03 / TBLF04 - STXTYP]
    S --> U2[DATE10 / DAT507 - dates]
    S --> U3[SBMPGM - batch]
    S --> U4[SCH501 - type search]
    S --> U5[GL0087 - account search]
```

## 21. Logical Architecture

Two-screen OPM RPG maintenance program over one updatable keyed file (SCHGLI) with
reference reads (GLMSTR family, GLCNTL, TBLFLD, MENUPRF, MENUCTL). Screen 1 is the
selector; screen 2 is the validated editor with update/create/delete. Shared utilities
provide dates, table prompts, account search and batch submission. No database
constraints -- all integrity is application-level (STXTYP check, account existence
check, two-press delete).

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.7 |

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: two screens, a 17-rule business surface, and the largest concentration of logic
in the two six-branch account validation trees (debit lines 300-385, credit lines
391-476), which are near-duplicates.

### 23.2 Notable Patterns

- SCH family two-screen maintenance pattern: type selector (SCRN1) then detail (SCRN2)
  with the same key-list/ERR array conventions as SCH504 / SCH506.
- '?' table-prompt convention (TBLF03) plus description lookup (TBLF04) for STXTYP.
- Two-press Cmd 24 delete confirmation via an "armed" flag and error 11 (same pattern as
  SCH504).
- GLMSTR opened once and re-aliased (KRENAME) under alternate keys for the no-major
  account levels.
- Named KG = Cmd 07 accept; KA = Cmd 01; KC = Cmd 03; KE = Cmd 05; KY = Cmd 24.

### 23.3 Missing Documentation

- SCH501 (type search), SCH502 (listing), GL0087 (account search): not staged --
  behaviours beyond call parameters are "Unable to determine from source code."
- SCHGLI / GLMSTR / TBLFLD / MENUPRF physical definitions not staged; layouts inferred
  from usage.

### 23.4 Commented-out / removed code

- None found in the staged SCH500.RPG (no column-7 '-' lines; the only '*' lines are the
  standard comment banners).
- Note: the screen title ("School to G/L Interface Maintenance") differs from the menu
  name ("Maint School Transaction Code"); both terms refer to the same SCHGLI records.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHGLI | Update target; physical definition Not found |
| GLMSTR (incl. aliases GLMSTRL3 / GLMSTRL5) | Read; physical definition Not found |
| GLCNTL | Available (staged GLCNTL.pf in _SUBPROGRAMS) |
| TBLFLD | Read via TBLF03 / TBLF04; physical definition Not found |
| MENUPRF, MENUCTL | Available (CTLSRC) -- read |

### A.2 Programs

| Program | Availability |
|---|---|
| SCH501 | Not found |
| SCH502 | Not found |
| GL0087 | Not found |
| SBMPGM | Available (CTLSRC) |
| TBLF03, TBLF04 | Available (MMSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SCH500FM | Available (staged) |

### A.4 Printer Files

None staged (SCH502's printer file, if any, is not staged).

### A.5 Summary

7 callee programs, 6 database files (1 updatable), 1 display file. Three programs
(SCH501, SCH502, GL0087) are Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SCH500.RPG | 585 | 01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\SCH500.RPG |
| SCH500FM.DSPF | 166 | 01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\SCH500FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S521, batch S521-S525) |

## Appendix D: Program Call Matrix

### SCH500.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (start-up) | CTLSRC (available) |
| SCH501 | Cmd 03 type search (SCRN1) | Not found |
| SBMPGM | Cmd 05 batch listing of SCH502 | CTLSRC (available) |
| TBLF03 | '?' STXTYP prompt | MMSRC (available) |
| GL0087 | Cmd 03 account search (SCRN2) | Not found |
| TBLF04 | STXTYP description (TYPDSC) | MMSRC (available) |
| DAT507 | Date conversion on save | CTLSRC (available) |

---
## Provenance

Module S521 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\ (batch S521-S525, agent log
05_OUTPUT\_BUILDLOG_S521_S525.md). No CLP staged for this module -- the no-CLP-wrapper
rule applies (see BR-001 / section 18).
