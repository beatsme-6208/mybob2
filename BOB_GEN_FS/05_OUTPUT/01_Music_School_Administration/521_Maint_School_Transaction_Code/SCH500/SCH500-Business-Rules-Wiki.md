# Maint School Transaction Code
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Maint School Transaction Code** module
(SCH500 / SCH500FM), module S521. It is written for business users, auditors and analysts.
All statements are traceable to the staged source files listed in section 8. No CLP wrapper
is staged for this module; the RPG program is the staged entry point (see section 9).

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

Maint School Transaction Code lets an authorised school administration user maintain the
"school to G/L interface" transaction wave definitions. Each definition links a transaction
type (a 2-character code drawn from the shared STXTYP reference table) to a G/L batch wave
number, a debit or credit orientation, a G/L debit account, a G/L credit account, a wave
description, and a report flag (Y/N). These definitions are the mapping used when school
transactions are later posted to the general ledger (see the companion module Post SCH
Transactions to G/L, S523, which can open this module via Cmd 03).

The screen has two parts: screen 1 (SCRN1) selects the transaction type (direct entry,
Cmd 03 search, '?' prompt, or roll keys), and screen 2 (SCRN2) shows and maintains the
wave/account detail for the selected type, with Cmd 07 to save and Cmd 24 to delete an
existing definition.

Source: SCH500.RPG header (school to g/l interface file maintenance, 17 Oct 2001,
Chua Ee Shan); SCH500FM.DSPF record formats SCRN1/SCRN2.

## 2. How to Access This Module

- The module has no CLP wrapper in the staged sources; it is called directly from the
  calling menu (or from Post SCH Transactions to G/L, S523, via Cmd 03 "Maintain Txn
  Waves"). Access is enforced by the calling menu and IBM i object authority (see
  section 9).
- On start-up the program reads the menu control record (MENUCTL) for the screen header,
  retrieves the system date (DATE10), the company number (from GLCNTL), and the signed-on
  user's registered user number (MENUPRF) for the audit trail.
- Screen 1 (SCH500FM SCRN1) title "SCH500-1 / School to G/L Interface Maintenance" offers:
  Transaction Type input (2 characters, '?' hint), "Cmd 01 = Return", "Cmd 03 = Txn Type
  Search", "Cmd 05 = Print File", and active Roll Keys.

Source: SCH500.RPG lines 25-46; SCH500FM.DSPF SCRN1 lines 8-58.

## 3. User Stories

- US-001: Be limited by menu and object authority (no in-program auth gate)
- US-002: Find the right transaction type
- US-003: Create or update a school transaction code definition
- US-004: Delete a school transaction code definition
- US-005: Use the G/L account search to fill in account numbers
- US-006: Print the transaction code file

See `SCH500-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: No auth program call exists in the staged entry point
No CLP is staged for SCH500 and the RPG itself calls no authority program (no SGM580 or
GETUSR call appears in the source). Access to this module is enforced by the calling menu
and IBM i object authority; the program's own MENUPRF read is used only to obtain the
signed-on user's registered number for the audit trail, not as a gate.
Source: SCH500.RPG (no auth CALL anywhere; MENUPRF chain at lines 43-46 feeds XUSER# used
only in audit fields at lines 526-541).

### BR-002: Transaction type is mandatory and must be a valid STXTYP table value
A blank transaction type on screen 1 raises error 01 "Invalid Transaction Type entered."
Any non-blank type is validated against the shared STXTYP field table (via TBLF04): a type
the table does not recognise (availability flag not 'Y') also raises error 01 and the type
description is cleared.
Source: SCH500.RPG lines 155-169; subroutine TYPDSC lines 557-572; ERR line 575.

### BR-003: Transaction type '?' opens the STXTYP table prompt
When the transaction type is set to '?' (in either position), the program calls TBLF03 to
prompt for a value from the STXTYP table, adopts the chosen value, and refreshes its
description via the TYPDSC lookup.
Source: SCH500.RPG lines 143-151; SCH500FM.DSPF line 54 (hint '?' at row 9 col 40).

### BR-004: Cmd 03 (screen 1) opens the transaction type search
Cmd 03 calls SCH501 (transaction type search) and returns the chosen type; a zero return
simply redisplays screen 1. The SCH501 search program is not staged.
Source: SCH500.RPG lines 88-97.

### BR-005: Cmd 05 submits the file listing for batch print
Cmd 05 calls the shared batch driver SBMPGM with program name 'SCH502'; the user returns to
screen 1 immediately and the listing runs as a batch job. The SCH502 report program is not
staged.
Source: SCH500.RPG lines 101-105.

### BR-006: Roll keys browse transaction definitions in file order
Roll-up (indicator 88) reads the next school transaction record sequentially (positioned at
the start of file on the first use) and displays its transaction type and description;
roll-down (indicator 89) reads the previous record (positioned at the end of file on the
first use). Browsing does not validate the type against the STXTYP table.
Source: SCH500.RPG lines 109-139.

### BR-007: Screen 2 loads the existing definition, or blanks for a new one
After the screen 1 selection the program chains SCHGLI on the transaction type. If found,
the wave number, debit/credit flag, debit account, credit account, wave description and
report flag are loaded onto screen 2 and the delete key becomes active; if not found the
detail fields are blank (new definition) and the delete key is inactive.
Source: SCH500.RPG lines 173-207.

### BR-008: Transaction wave number is mandatory
A zero wave number on screen 2 raises error 02 "Transaction Wave must be entered."
Source: SCH500.RPG lines 283-287; ERR line 576.

### BR-009: Debit/Credit flag must be D or C
The debit/credit orientation must be exactly 'D' or 'C'; any other entry raises error 10
"Invalid entry."
Source: SCH500.RPG lines 291-296; ERR line 584.

### BR-010: The G/L debit account is optional but, if entered, must exist
An all-zero debit account is accepted (no debit side). Otherwise the combination entered
is checked against the G/L account master files:
- major + minor + store all present: chain GLMSTR (company + major + minor + store);
  miss raises error 05 "Invalid G/L Account entered."
- major + minor present, store zero: chain GLMSTR (company + major + minor); miss raises
  error 06 "Invalid Major or Minor entered."
- major only (minor zero): error 03 "G/L Account Minor must be entered." -- a bare major
  number is never valid.
- no major, minor + store present: chain GLMSTRL3 (company + store + minor); miss raises
  error 07 "Invalid Minor or Store entered."
- no major, minor only: chain GLMSTRL5 (company + minor); miss raises error 04
  "Invalid G/L Account Minor entered."
- no major, no minor, store only: error 08 "Both Major & Minor, or Minor must be entered."

Source: SCH500.RPG lines 300-385; ERR lines 577-582.

### BR-011: The G/L credit account follows the same existence rules
The credit account is validated with the identical decision tree and master files; a miss
raises the same error texts with credit-side field highlights. An all-zero credit account
is also accepted.
Source: SCH500.RPG lines 391-476.

### BR-012: Wave description is mandatory
A blank description on screen 2 raises error 09 "Description must be entered."
Source: SCH500.RPG lines 482-486; ERR line 583.

### BR-013: Report flag must be Y or N
The "Report (Y/N)" field must be exactly 'Y' or 'N'; any other entry raises error 10
"Invalid entry."
Source: SCH500.RPG lines 490-495; ERR line 584.

### BR-014: Cmd 03 (screen 2) opens the G/L account search
Cmd 03 on screen 2 calls GL0087 (G/L account search) passing the company number; a
returned account fills the debit side when the debit fields are all zero, otherwise the
credit side when the credit fields are all zero. A zero return leaves the fields as they
were. GL0087 is not staged.
Source: SCH500.RPG lines 229-261.

### BR-015: Delete requires two presses of Cmd 24 and only applies to existing records
Cmd 24 is offered only when an existing definition is loaded (screen 2, not-found flag
clear). The first press sets a "delete armed" flag and shows error 11 "Enter Cmd 24 again
to accept deletion of SCH to G/L details."; the second press deletes the SCHGLI record and
returns to screen 1.
Source: SCH500.RPG lines 265-277; SCH500FM.DSPF lines 65, 103 (N91 CF24); ERR line 585.

### BR-016: Save (Cmd 07) updates or creates with a full audit trail
On Cmd 07, an existing definition is updated (wave, debit/credit, debit account, credit
account, description, report flag plus updated date/time/user); a new definition is written
with created date/time/user set and the update fields zeroed. Additional fields on a new
record are defaulted: summary group 0, VAT in/out/neutral blank, retail-only flag blank,
retail-to-cost flag blank. Dates are converted from display (day-month-year) to storage
(year-month-day) via DAT507.
Source: SCH500.RPG lines 501-549.

### BR-017: The transaction file is opened auto-lock updatable
SCHGLI is opened as an updatable file with automatic record locking (F-spec update + *A).
The chained record is locked while screen 2 is displayed and released when the user saves,
deletes or cancels.
Source: SCH500.RPG line 16 (FSCHGLI UF E K DISK A); CHAIN at line 188.

## 5. Process Flow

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

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Transaction Type (screen 1) | Mandatory; must be recognised by the STXTYP table ('?' opens the table prompt) | 01 |
| Transaction Wave (screen 2) | Mandatory, non-zero | 02 |
| Debit/Credit flag (screen 2) | Must be 'D' or 'C' | 10 |
| G/L Debit Account (screen 2) | Optional (all zero); otherwise must exist in GLMSTR / GLMSTRL3 / GLMSTRL5 per the combination entered | 03 / 04 / 05 / 06 / 07 / 08 |
| G/L Credit Account (screen 2) | Same rules as the debit account | 03 / 04 / 05 / 06 / 07 / 08 |
| Description (screen 2) | Mandatory, not blank | 09 |
| Report (Y/N) (screen 2) | Must be 'Y' or 'N' | 10 |
| Cmd 24 delete (screen 2) | Existing record only; requires a second Cmd 24 press | 11 |

## 7. Data Entities

- **School Transaction Wave definition** (SCHGLI) -- one record per transaction type: wave
  number, debit/credit flag, debit and credit G/L accounts, wave description, report flag,
  plus summary group, VAT flag, retail flags and audit fields. Written by this module.
- **G/L Account Master** (GLMSTR) -- G/L accounts keyed by company + major + minor + store
  (and the shorter key combinations used for validation). Read-only here.
- **G/L Account Master, no-major level** (GLMSTRL3 / GLMSTRL5) -- alias views of GLMSTR
  keyed by company + store + minor and by company + minor, used to validate accounts that
  carry no major number. Read-only here.
- **G/L Company Control** (GLCNTL) -- supplies the company number for all account lookups.
  Read-only here.
- **Field Table** (TBLFLD, via TBLF03 / TBLF04) -- STXTYP table: transaction type codes
  and descriptions. Read-only here.
- **Menu Preference** (MENUPRF) -- signed-on user's registered user number (audit trail).
  Read-only here.
- **Menu Control** (MENUCTL) -- screen header text. Read-only here.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SCH501 | Transaction type search (Cmd 03, screen 1) | Not found |
| SBMPGM | Batch job submission driver (Cmd 05, prints via SCH502) | Available (CTLSRC) |
| SCH502 | Transaction code listing report (submitted by SBMPGM) | Not found |
| GL0087 | G/L account search (Cmd 03, screen 2) | Not found |
| TBLF03 / TBLF04 | STXTYP table prompt / description lookup | Available (MMSRC) |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (display to storage) | Available (CTLSRC) |

### Database Files Used

| File | Access |
|---|---|
| SCHGLI | Read / Update / Write / Delete (auto-lock) -- the maintained entity |
| GLMSTR, GLMSTRL3, GLMSTRL5 | Read (keyed validation) |
| GLCNTL | Read (company number) |
| TBLFLD | Read (via TBLF03 / TBLF04) |
| MENUPRF | Read (user number for audit) |
| MENUCTL | Read (screen header) |

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | No CLP wrapper staged and no auth program call in SCH500; access is enforced by the calling menu and IBM i object authority |
| User identification | Signed-on user ID (SDS) is resolved to the registered user number via MENUPRF solely for the audit trail fields |
| Record locking | SCHGLI is auto-lock updatable; the selected record is locked while screen 2 is displayed |
| Delete protection | Two-press Cmd 24 confirmation; no in-use check against other files (e.g. posted interface numbers) is performed |
| No confirmation text on save | Cmd 07 saves immediately once validation passes |

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 11 elements, 60 characters each).

| No. | Message (verbatim) |
|---|---|
| 01 | Invalid Transaction Type entered. |
| 02 | Transaction Wave must be entered. |
| 03 | G/L Account Minor must be entered. |
| 04 | Invalid G/L Account Minor entered. |
| 05 | Invalid G/L Account entered. |
| 06 | Invalid Major or Minor entered. |
| 07 | Invalid Minor or Store entered. |
| 08 | Both Major & Minor, or Minor must be entered. |
| 09 | Description must be entered. |
| 10 | Invalid entry. |
| 11 | Enter Cmd 24 again to accept deletion of SCH to G/L details. |

## 11. Known Gaps and Business Risks

- **SCH501, SCH502, GL0087 are not staged** -- the transaction type search popup, the
  Cmd 05 listing report, and the G/L account search popup are undocumented beyond their
  call parameters: "Unable to determine from source code."
- **SCHGLI and GLMSTR physical definitions are not staged** -- field types in the ERD are
  inferred from program variable sizes and usage.
- **Delete has no in-use guard** -- a transaction type that is already referenced by G/L
  interface numbers (SCH504, S522) or used by posted transactions (S523) can still be
  deleted; nothing in the staged source prevents it.
- **No auth gate in the staged entry point** -- only the calling menu and object authority
  protect this module.
- **Bare major account numbers are rejected** (error 03); business users must always enter
  at least a minor number.

## 12. Considerations for Modernisation

- Add an in-use guard (interface numbers, posted transactions) before allowing delete.
- Add a delete confirmation dialog instead of the two-keypress convention.
- Standardise the G/L account existence check (currently six near-identical chain
  branches per side) into a single lookup service.
- Consolidate the STXTYP prompt ('?') and description lookup (TBLF04) into one table
  utility call.
- Replace the shared date utilities (DATE10 / DAT507) with native date handling.
- Document SCH501 / SCH502 / GL0087 before migrating, since the search and print paths
  depend on them.

---
*End of SCH500 Business Rules Wiki (Business View v2.0)*
*Document generated from staged sources: 01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\ (SCH500.RPG, SCH500FM.DSPF)*
*Document standard: Business View v2 | December 2026*
