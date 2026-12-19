# Maint School Transaction Code
## Entity Relationship Diagram (Business View)
> **Module:** Maint School Transaction Code (SCH500) -- S521
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHGLI, GLMSTR (incl. alias keys GLMSTRL3 / GLMSTRL5), GLCNTL, TBLFLD, MENUPRF, MENUCTL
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
| School Transaction Wave Definition | SCHGLI | Transaction type | Central -- created, read, updated, deleted on SCRN2 |
| G/L Account Master | GLMSTR | Company + major + minor + store (and alias keys) | Read-only validation of debit/credit accounts |
| G/L Company Control | GLCNTL | single control record | Read: company number for account lookups |
| Field Table | TBLFLD | Table + value | Read: STXTYP transaction type codes and descriptions |
| Menu Preference | MENUPRF | User ID | Read: signed-on user's registered number (audit trail) |
| Menu Control | MENUCTL | -- | Read: screen header text |

Note: GLMSTRL3 and GLMSTRL5 are not separate files -- they are alias keyed views of
GLMSTR (KRENAME in the F-spec) used to validate accounts that carry no major number.

## 2. ERD Diagrams

### Figure 4 -- Maint School Transaction Code entity relationships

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

## 3. Entity Definitions

### 3.1 School Transaction Wave Definition (SCHGLI)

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

### 3.2 G/L Account Master (GLMSTR)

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

### 3.3 G/L Company Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | numeric | The company number used in every G/L account lookup |

Read once at start-up (sequential READ).

### 3.4 Field Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| Table code / value | char(6) + char(6) | 'STXTYP' + transaction type |
| TBLDSC | char(35) | Transaction type description shown on the screens |
| TBLVAL availability flag | char(1) | 'Y' when the value is a valid table entry (gates error 01) |

Accessed only through the TBLF03 (prompt) and TBLF04 (description) utilities.

### 3.5 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID (key) | char | Signed-on IBM i user profile (SDS) |
| MENUSR | numeric(5,0) | Registered user number stored on created/updated audit fields |

### 3.6 Menu Control (MENUCTL)

Standard menu-control record (chained once at start-up, then closed); provides the centred
system name and screen title displayed on SCRN1 and SCRN2.

## 4. Relationship Descriptions

- One **School Transaction Wave Definition** is keyed by exactly one transaction type; the
  type must be a value of the STXTYP **Field Table** partition (validated via TBLF04).
- The debit account (SCIAC1-3) and the credit account (SCOAC1-3) each reference, when
  non-zero, an account in the **G/L Account Master**; which key (major+minor+store,
  major+minor, store+minor, or minor) is used depends on which parts were entered.
- The definition's created-by and updated-by fields store **Menu Preference** registered
  user numbers (name resolution is not done in this module).
- All relationships are application-enforced only; no database-level constraints exist in
  the staged source.

## 5. Key Design Notes

- SCHGLI is opened updatable with automatic record locking; the chained type record is
  locked while SCRN2 is displayed.
- The debit and credit account validation trees are separate but identical in shape
  (six branches each); a bare major number is always rejected (error 03).
- GLMSTR is opened once and re-aliased under two different key lists (GLMSTRL3, GLMSTRL5)
  rather than maintaining separate physical files for the no-major account levels.
- Roll-key browsing is unvalidated: it shows whatever types exist in SCHGLI, even types
  that would fail STXTYP validation on direct entry.

## 6. Known Gaps and Migration Notes

- SCHGLI and GLMSTR physical definitions are not staged; field types are inferred from
  program usage.
- TBLFLD layout is not staged; the STXTYP partition's key/description/availability fields
  are known only through the TBLF03 / TBLF04 interface.
- The G/L account master may hold additional account-level fields (name, balance type,
  etc.) that this module does not use: "Unable to determine from source code."

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S521) |

---
*End of SCH500 ERD -- Business View v2.0*
