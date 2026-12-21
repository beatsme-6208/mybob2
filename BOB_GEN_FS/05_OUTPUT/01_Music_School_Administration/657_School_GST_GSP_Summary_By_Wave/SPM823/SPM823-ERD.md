# School GST/GSP Summary By Wave
## Entity Relationship Diagram (Business View)
> **Module:** School GST/GSP Summary By Wave (SPM823CL / SPM823)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPM823FM, MENUCTL, MENUPRF, GSTGLI, OPTIONS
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
| GST Transaction | GSTGLI | GSTTCD (GST transaction code) | Read to validate that an entered code exists and is a school code (60 and above); carries the GST transaction wave used by the downstream summary |
| System Option | OPTIONS | Option number (CTLQS#) | Read by MENU16 (option 8228 = job queue name) and by DAT506 (options 9911/9912 = valid from/to year) |
| User Preference | MENUPRF | User ID (MENPRF) | Chained by user ID at start; the user number is read into a working variable (informational) |
| System Control | MENUCTL | Not determinable from the staged definition (file is chained with key value 1) | Supplies the centered system name and the screen name for the screen header |

Note: SPM823FM is a display file (not a database entity) and is documented in the Functional Specification section 14.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GST_TRANSACTION {
        string GSTTransactionCode PK
        string JournalDescription
        string GSTTransactionWave
        string GSTTypeInputOutput
        string DebitMajorAccount
        string DebitMinorAccount
        string DebitStore
        string CreditMajorAccount
        string CreditMinorAccount
        string CreditStore
        string AdjustmentDebitMajor
        string AdjustmentDebitMinor
        string AdjustmentDebitStore
        string AdjustmentCreditMajor
        string AdjustmentCreditMinor
        string AdjustmentCreditStore
        string PrintGSTReportFlag
    }
    SYSTEM_OPTION {
        string OptionNumber PK
        string Description
        string OptionStatus
        string NumericValue
        string EditCode
        string AlphaValue
        string DateAdded
        string DateChanged
    }
    USER_PREFERENCE {
        string UserId PK
        string DefaultMenu
        string DefaultJobDescription
        string OverrideOutputQueue
        string OverrideJobQueue
        string DefaultGLCompany
        string UserNumber
    }
    SYSTEM_CONTROL {
        string SystemName PK
        string CenteredSystemName
        string ShortName
        string ScreenName
        string FastpathUser01
        string FastpathUser02
    }
```

The four entities are independent lookup tables; see section 4 for the logical (non-keyed) associations.

## 3. Entity Definitions

### 3.1 GST Transaction (GSTGLI)

Key: GST transaction code. Staged definition header: "GST TRANSACTION FILE FOR G/L INTERFACE" (created 22 February 1994).

| Field | Type | Business meaning |
|---|---|---|
| GSTTCD | Numeric 2 0 | GST transaction code (key) |
| GSTTDS | Char 30 | Journal description of the transaction |
| GSTBCH | Numeric 2 0 | GST transaction wave |
| GSTTIO | Char 1 | GST type: I = input, O = output |
| GSTDMJ | Numeric 4 0 | GST debit major account |
| GSTDMI | Numeric 3 0 | GST debit minor account |
| GSTDSR | Numeric 3 0 | GST debit store number |
| GSTCMJ | Numeric 4 0 | GST credit major account |
| GSTCMI | Numeric 3 0 | GST credit minor account |
| GSTCSR | Numeric 3 0 | GST credit store number |
| GSTADM | Numeric 4 0 | GST adjustment debit major account |
| GSTADN | Numeric 3 0 | GST adjustment debit minor account |
| GSTADS | Numeric 3 0 | GST adjustment debit store |
| GSTACM | Numeric 4 0 | GST adjustment credit major account |
| GSTACN | Numeric 3 0 | GST adjustment credit minor account |
| GSTACS | Numeric 3 0 | GST adjustment credit store |
| GSTPRN | Char 1 | Print GST report Y/N |

### 3.2 System Option (OPTIONS)

Key: option number.

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | Numeric 4 0 | Option number (key) |
| CTLQDS | Char 60 | Option description |
| CTLQST | Char 1 | Option status |
| CTLQNV | Numeric 10 3 | Option numeric value |
| CTLQED | Char 1 | Option edit code |
| CTLQAL | Char 10 | Option alpha value (e.g. the job queue name for option 8228) |
| ADDCEN / CTLADD | Char 1 / Numeric 6 0 | Date added (century code plus DDMMYY) |
| CHGCEN / CTLCHG | Char 1 / Numeric 6 0 | Date changed (century code plus DDMMYY) |

Option numbers used by this module: 8228 (job queue for the GST/GSP summary job), 9911 (valid year from), 9912 (valid year to).

### 3.3 User Preference (MENUPRF)

Key: user ID (10 characters).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User ID (key) |
| MENDEF | Char 6 | Default menu |
| MENJBD | Char 10 | Default job description |
| MENPRQ | Char 10 | Override output queue |
| MENUJQ | Char 10 | User's override job queue |
| MENCMP | Numeric 3 0 | Default G/L company |
| MENUSR | Numeric 5 0 | User number |

### 3.4 System Control (MENUCTL)

Key: not determinable from the staged definition (the staged file definition shows no key line); the selection program chains the file with the key value 1.

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | Char 40 | System name |
| CTLCTR | Char 40 | System name, centered (shown at the top of the screen) |
| CTLSHT | Char 10 | Short name |
| CTLSCR | Char 78 | Screen name (shown on the screen) |
| CTLUS1 - CTLUS5 | Char 10 each | Fast-path user 01 to 05 |

## 4. Relationship Descriptions

- There are no foreign-key relationships between the four entities; each is an independent lookup table keyed on its own identifier.
- GST Transaction: chained by the entered transaction code (SPM823.RPG lines 62-63). The wave field is the grouping key of the downstream summary report; the report program itself (SPM824JQ) is not staged, so its use of the wave is: Unable to determine from source code.
- System Option: chained by option number -- 8228 by MENU16 (from the controller), 9911 and 9912 by DAT506 (from the selection program's date validation).
- User Preference: chained by the current user ID (SPM823.RPG line 35); at most one record per user.
- System Control: chained with the key value 1 (SPM823.RPG line 32); one record is expected for the running system.

## 5. Key Design Notes

- GSTGLI is the GST transaction file for the G/L interface: each transaction code carries the debit, credit and adjustment G/L accounts and a two-digit transaction wave. The "By Wave" aspect of the report title comes from this wave field; the module's screen selects one code (or all), and the downstream job performs the wave-based summary.
- The selection program never writes to any file: all file access is read-only.
- OPTIONS is the single configuration source for both the report job queue (8228) and the valid year range (9911/9912).
- MENUPRF and MENUCTL are shared header/user files used by many menu-driven programs in the system.

## 6. Known Gaps and Migration Notes

- The staged MENUCTL definition appears partial (no key line visible); the key field used by the chain is: Unable to determine from source code.
- SPM824JQ and GST508 are not staged; no entity for the produced summary can be defined.
- For a modernisation: the four lookup tables map directly to reference tables; the option-driven job queue becomes an application setting; the wave grouping becomes a report parameter.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Generated from staged source (Business View v2) |
