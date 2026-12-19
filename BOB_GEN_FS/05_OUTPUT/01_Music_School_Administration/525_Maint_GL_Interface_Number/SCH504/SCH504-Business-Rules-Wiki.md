# Maint G/L Interface Number
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Maint G/L Interface Number** module
(SCH504 / SCH504FM), module S525. It is written for business users, auditors and
analysts. All statements are traceable to the staged source files listed in section 8. No
CLP wrapper is staged for this module; the RPG program is the staged entry point (see
section 9).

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

Maint G/L Interface Number lets an authorised school administration user maintain the
G/L interface numbers. Each interface number is the number assigned to a batch posting
of school transactions to the general ledger. A record links an interface number
(6-digit) to a G/L batch wave number (2-digit, which must already exist as a school
transaction wave), a description, a G/L debit account and a G/L credit account. The
interface numbers are the numbers that appear on the G/L journal entries created when
school transactions are posted (companion module Post SCH Transactions to G/L, S523).

The screen has two parts: screen 1 (SCRN1) selects the interface number (direct entry,
Cmd 03 interface search, Cmd 04 wave search, or roll keys) and screen 2 (SCRN2) shows
and maintains the detail for the selected number, with Cmd 07 to save and Cmd 24 to
delete an existing number.

Source: SCH504.RPG header (g/l interface number maintenance, 22 Oct 2001, Chua Ee Shan;
amendment 16 Nov 2015 by TAYLH); SCH504FM.DSPF record formats SCRN1/SCRN2.

## 2. How to Access This Module

- The module has no CLP wrapper in the staged sources; it is called directly from the
  calling menu. Access is enforced by the calling menu and IBM i object authority (see
  section 9).
- On start-up the program reads the menu control record (MENUCTL) for the screen header,
  retrieves the system date (DATE10), the company number (from GLCNTL), and the signed-on
  user's registered user number (MENUPRF) for the audit trail.
- Screen 1 (SCH504FM SCRN1) title "SCH504-1 / G/L Interface Number Maintenance" offers:
  G/L Interface No (6 digits) with description, G/L Batch Wave No (2 digits) with wave
  description, "Cmd 01 = Return", "Cmd 03 = Interface Search", "Cmd 04 = Wave Search",
  "Cmd 05 = Print File", and active Roll Keys.

Source: SCH504.RPG lines 31-52; SCH504FM.DSPF SCRN1 lines 9-64.

## 3. User Stories

- US-001: Be limited by menu and object authority (no in-program auth gate)
- US-002: Find the right interface number
- US-003: Create or update a G/L interface number
- US-004: Delete a G/L interface number
- US-005: Use the G/L account search to fill in account numbers
- US-006: Print the interface number file

See `SCH504-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: No auth program call exists in the staged entry point
No CLP is staged for SCH504 and the RPG itself calls no authority program (no SGM580 or
GETUSR call appears in the source). Access to this module is enforced by the calling menu
and IBM i object authority; the program's MENUPRF read is used only to obtain the
signed-on user's registered number for the audit trail, not as a gate.
Source: SCH504.RPG (no auth CALL anywhere; MENUPRF chain at lines 49-52 feeds XUSER# used
only in audit fields at lines 520-535).

### BR-002: The interface number is mandatory
A zero G/L interface number on screen 1 raises error 01 "Please enter Interface no." and
the description is cleared.
Source: SCH504.RPG lines 182-187; ERR line 553.

### BR-003: The G/L batch wave number is mandatory and must exist
A zero wave number raises error 02 "Invalid Wave no. entered."; a non-zero wave must be
found when the wave file (SCHGLIL1 view of the school transaction wave definitions) is
chained on it, otherwise the same error 02 is raised. The wave description is displayed
when the wave is found.
Source: SCH504.RPG lines 189-205; ERR line 554.

### BR-004: Cmd 03 (screen 1) opens the interface number search
Cmd 03 calls SCH503 (interface number search) returning the interface number and the wave
number; when both are returned non-zero they fill screen 1, otherwise the screen simply
redisplays. SCH503 is not staged.
Source: SCH504.RPG lines 100-112.

### BR-005: Cmd 04 (screen 1) opens the wave search
Cmd 04 calls SCH501 (transaction wave search) returning a wave number; a non-zero return
is chained against the school transaction wave file (SCHGLI) and, when found, fills the
wave field on screen 1. SCH501 is not staged.
Source: SCH504.RPG lines 116-126.

### BR-006: Cmd 05 (screen 1) submits the file listing for batch print
Cmd 05 calls the shared batch driver SBMPGM with program name 'SCH505'; the user returns
to screen 1 immediately and the listing runs as a batch job. The SCH505 report program is
not staged.
Source: SCH504.RPG lines 130-134.

### BR-007: Roll keys browse interface numbers in file order
Roll-up (indicator 88) reads the next SCHGLR record sequentially (positioned at the start
of file on the first use); roll-down (indicator 89) reads the previous record (positioned
at the end of file on the first use). Each browse loads the interface number, its
description, the wave number, and the wave description (via the wave file chain).
Source: SCH504.RPG lines 138-178.

### BR-008: Screen 2 loads the existing record, or blanks for a new one
After screen 1 validation the program chains SCHGLR on interface number + wave. If
found, the description and the debit/credit account parts are loaded onto screen 2 and
the delete key becomes active; if not found the fields are blank (new number) and the
delete key is inactive.
Source: SCH504.RPG lines 207-231.

### BR-009: The description is mandatory
A blank description on screen 2 raises error 09 "Description must be entered."
Source: SCH504.RPG lines 309-315; ERR line 561.

### BR-010: The G/L debit account is optional but, if entered, must exist
An all-zero debit account is accepted. Otherwise the combination entered is checked
against the G/L account master files:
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

Source: SCH504.RPG lines 317-404; ERR lines 555-560.

### BR-011: The G/L credit account follows the same existence rules
The credit account is validated with the identical decision tree and master files; a miss
raises the same error texts with credit-side field highlights. An all-zero credit account
is also accepted.
Source: SCH504.RPG lines 408-495.

### BR-012: Cmd 05 (screen 2) opens the G/L account search
Cmd 05 on screen 2 calls GL0087 (G/L account search) passing the company number; a
returned account fills the debit side when the debit fields are all zero, otherwise the
credit side when the credit fields are all zero. A zero return leaves the fields as they
were. GL0087 is not staged. (Note: this key was moved from Cmd 03 to Cmd 05 by the
16 Nov 2015 amendment -- see section 11.)
Source: SCH504.RPG lines 251-285; SCH504.RPG header lines 7-8.

### BR-013: Delete requires two presses of Cmd 24 and only applies to existing records
Cmd 24 is offered only when an existing record is loaded (screen 2, not-found flag
clear). The first press sets a "delete armed" flag and shows error 10 "Enter Cmd 24
again to accept deletion of this Interface no."; the second press deletes the SCHGLR
record and returns to screen 1.
Source: SCH504.RPG lines 287-307; SCH504FM.DSPF lines 71, 107 (N91 CF24); ERR line 562.

### BR-014: Save (Cmd 07) updates or creates with a full audit trail
On Cmd 07, an existing record is updated (description, debit account parts, credit
account parts plus updated date/time/user); a new record is written with the interface
number and wave as its key, created date/time/user set, and the update fields zeroed.
Dates are converted from display (day-month-year) to storage (year-month-day) via DAT507.
Source: SCH504.RPG lines 501-546.

### BR-015: The interface file is opened auto-lock updatable
SCHGLR is opened as an updatable file with automatic record locking (F-spec update + *A).
The chained record is locked while screen 2 is displayed and released when the user
saves, deletes or cancels.
Source: SCH504.RPG line 22 (FSCHGLR UF E K DISK A); CHAIN at line 219.

## 5. Process Flow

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

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| G/L Interface No (screen 1) | Mandatory, non-zero | 01 |
| G/L Batch Wave No (screen 1) | Mandatory, non-zero; must exist in the school transaction wave file | 02 |
| Description (screen 2) | Mandatory, not blank | 09 |
| G/L Debit Account (screen 2) | Optional (all zero); otherwise must exist in GLMSTR / GLMSTRL3 / GLMSTRL5 per the combination entered | 03 / 04 / 05 / 06 / 07 / 08 |
| G/L Credit Account (screen 2) | Same rules as the debit account | 03 / 04 / 05 / 06 / 07 / 08 |
| Cmd 24 delete (screen 2) | Existing record only; requires a second Cmd 24 press | 10 |

## 7. Data Entities

- **G/L Interface Number** (SCHGLR) -- one record per interface number + wave:
  description, G/L debit account (major/minor/store), G/L credit account
  (major/minor/store), audit fields. Written by this module.
- **School Transaction Wave definition** (SCHGLI, viewed as SCHGLIL1) -- the wave
  definitions maintained by the companion module S521; read here to validate the wave
  number and display the wave description.
- **G/L Account Master** (GLMSTR) -- G/L accounts keyed by company + major + minor +
  store (and the shorter key combinations used for validation). Read-only here.
- **G/L Account Master, no-major level** (GLMSTRL3 / GLMSTRL5) -- alias views of GLMSTR
  keyed by company + store + minor and by company + minor, used to validate accounts that
  carry no major number. Read-only here.
- **G/L Company Control** (GLCNTL) -- supplies the company number for all account lookups.
  Read-only here.
- **Menu Preference** (MENUPRF) -- signed-on user's registered user number (audit trail).
  Read-only here.
- **Menu Control** (MENUCTL) -- screen header text. Read-only here.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SCH503 | Interface number search (Cmd 03, screen 1) | Not found |
| SCH501 | Wave search (Cmd 04, screen 1) | Not found |
| SBMPGM | Batch job submission driver (Cmd 05, prints via SCH505) | Available (CTLSRC) |
| SCH505 | Interface number listing report (submitted by SBMPGM) | Not found |
| GL0087 | G/L account search (Cmd 05, screen 2) | Not found |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (display to storage) | Available (CTLSRC) |

### Database Files Used

| File | Access |
|---|---|
| SCHGLR | Read / Update / Write / Delete (auto-lock) -- the maintained entity |
| SCHGLI | Read (wave existence check, Cmd 04) |
| SCHGLIL1 | Read (wave chain for description on browse and validation) |
| GLMSTR, GLMSTRL3, GLMSTRL5 | Read (keyed validation) |
| GLCNTL | Read (company number) |
| MENUPRF | Read (user number for audit) |
| MENUCTL | Read (screen header) |

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | No CLP wrapper staged and no auth program call in SCH504; access is enforced by the calling menu and IBM i object authority |
| User identification | Signed-on user ID (SDS) is resolved to the registered user number via MENUPRF solely for the audit trail fields |
| Record locking | SCHGLR is auto-lock updatable; the selected record is locked while screen 2 is displayed |
| Delete protection | Two-press Cmd 24 confirmation; no in-use check (e.g. against posted G/L journal entries) is performed |
| No confirmation text on save | Cmd 07 saves immediately once validation passes |

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 60 characters each).

| No. | Message (verbatim) |
|---|---|
| 01 | Please enter Interface no. |
| 02 | Invalid Wave no. entered. |
| 03 | G/L Account Minor must be entered. |
| 04 | Invalid G/L Account Minor entered. |
| 05 | Invalid G/L Account entered. |
| 06 | Invalid Major or Minor entered. |
| 07 | Invalid Minor or Store entered. |
| 08 | Both Major & Minor, or Minor must be entered. |
| 09 | Description must be entered. |
| 10 | Enter Cmd 24 again to accept deletion of this Interface no. |

## 11. Known Gaps and Business Risks

- **SCH503, SCH501, SCH505, GL0087 are not staged** -- the interface search popup, the
  wave search popup, the Cmd 05 listing report, and the G/L account search popup are
  undocumented beyond their call parameters: "Unable to determine from source code."
- **SCHGLR, SCHGLI and GLMSTR physical definitions are not staged** -- field types in the
  ERD are inferred from program variable sizes and usage.
- **Delete has no in-use guard** -- an interface number that has already been used on a
  posted G/L journal entry can still be deleted; nothing in the staged source prevents
  it.
- **No auth gate in the staged entry point** -- only the calling menu and object
  authority protect this module.
- **16 Nov 2015 amendment moved the account search key**: the G/L account search on
  screen 2 was Cmd 03 and is now Cmd 05 (program header note, TAYLH; DSPF timestamp
  20151116). Older help or procedure documents that say "Cmd 03 = G/L Account Search" on
  screen 2 are outdated for the current build.

## 12. Considerations for Modernisation

- Add an in-use guard (posted G/L journal entries) before allowing delete.
- Add a delete confirmation dialog instead of the two-keypress convention.
- Standardise the G/L account existence check (currently six near-identical chain
  branches per side) into a single lookup service.
- Replace the shared date utilities (DATE10 / DAT507) with native date handling.
- Document SCH501 / SCH503 / SCH505 / GL0087 before migrating, since the search and
  print paths depend on them.

---
*End of SCH504 Business Rules Wiki (Business View v2.0)*
*Version history: 2.0 (December 2026) -- copied+adapted from S522 set (SCH504 is the same program under two S Nos; see S501_S600_DOC_BUILD_INSTRUCTIONS.md section 10.1)*
*Document generated from staged sources: 01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\ (SCH504.RPG, SCH504FM.DSPF)*
*Document standard: Business View v2 | December 2026*
