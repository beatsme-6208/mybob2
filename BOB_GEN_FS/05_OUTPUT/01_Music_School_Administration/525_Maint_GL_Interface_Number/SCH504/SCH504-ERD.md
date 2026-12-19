# Maint G/L Interface Number
## Entity Relationship Diagram (Business View)
> **Module:** Maint G/L Interface Number (SCH504) -- S525
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHGLR, SCHGLI (incl. alias key SCHGLIL1), GLMSTR (incl. alias keys GLMSTRL3 / GLMSTRL5), GLCNTL, MENUPRF, MENUCTL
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
| G/L Interface Number | SCHGLR | Interface number + wave number | Central -- created, read, updated, deleted on SCRN2 |
| School Transaction Wave Definition | SCHGLI (alias key SCHGLIL1) | Transaction type (SCHGLIL1 keyed by wave) | Read-only: wave existence check and wave description display |
| G/L Account Master | GLMSTR | Company + major + minor + store (and alias keys) | Read-only validation of debit/credit accounts |
| G/L Company Control | GLCNTL | single control record | Read: company number for account lookups |
| Menu Preference | MENUPRF | User ID | Read: signed-on user's registered number (audit trail) |
| Menu Control | MENUCTL | -- | Read: screen header text |

Note: SCHGLIL1 and GLMSTRL3 / GLMSTRL5 are not separate files -- they are alias keyed
views (KRENAME in the F-spec) of SCHGLI and GLMSTR used for the wave-by-number lookup and
for validating accounts that carry no major number.

## 2. ERD Diagrams

### Figure 4 -- Maint G/L Interface Number entity relationships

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

## 3. Entity Definitions

### 3.1 G/L Interface Number (SCHGLR)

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

### 3.2 School Transaction Wave Definition (SCHGLI / SCHGLIL1)

| Field | Type | Business meaning |
|---|---|---|
| SCHTYP | char(2) | Transaction type (primary key of SCHGLI) |
| SCHBCH | numeric(2,0) | G/L batch wave number (SCHGLIL1 keys on this, plus type) |
| SCHDSC | char(30) | Wave description, displayed next to the wave number |

Read-only here; maintained by the companion module S521 (SCH500).

### 3.3 G/L Account Master (GLMSTR)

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

### 3.4 G/L Company Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | numeric | The company number used in every G/L account lookup |

Read once at start-up (sequential READ).

### 3.5 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID (key) | char | Signed-on IBM i user profile (SDS) |
| MENUSR | numeric(5,0) | Registered user number stored on created/updated audit fields |

### 3.6 Menu Control (MENUCTL)

Standard menu-control record (chained once at start-up, then closed); provides the centred
system name and screen title displayed on SCRN1 and SCRN2.

## 4. Relationship Descriptions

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

## 5. Key Design Notes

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

## 6. Known Gaps and Migration Notes

- SCHGLR and SCHGLI physical definitions are not staged; field types are inferred from
  program usage.
- GLMSTR may hold additional account-level fields (name, balance type, etc.) that this
  module does not use: "Unable to determine from source code."
- The G/L journal entry side of the relationship (where interface numbers are consumed
  by the posting program SCH507, not staged) is outside this module's staged source.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S525) -- copied+adapted from S522 set (same program SCH504 under two S Nos; see S501_S600_DOC_BUILD_INSTRUCTIONS.md section 10.1) |

---
*End of SCH504 ERD -- Business View v2.0*
