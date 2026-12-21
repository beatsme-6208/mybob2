# AdHoc Organization Booking Billing
## Entity Relationship Diagram (Business View)

> **Module:** AdHoc Organization Booking Billing (SPM077CL / SPM077)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMPAX, MENUCTL, INVDAT, SPMIVH (via SPMIVHL1, defined but not accessed)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

This module is read-only. It does not create, update, or delete any business record. The
entities below show what the module reads and how the screen relates to them.

| Business Entity | Physical File | Key (known parts) | Role in this module |
|---|---|---|---|
| Payer Account | SPMPAX | Payer number + type code (file definition not staged; key used by lookup = payer number plus fixed type code '0') | Central lookup -- payer validated, payer name and account reference displayed |
| AdHoc Billing Entry Screen | SPM077FM (display record SCRN1) | -- | The screen record of this module: payer number entry, payer name and account reference display |
| School User | (via SGM580; register file not staged) | Internal user number | Authentication gate before the screen opens; internal number passed to SPM078 |
| System Control | MENUCTL | single control record (chained on key 1) | Screen header (centred system name) and footer text |
| Current Date | INVDAT | single current-date record | Read at startup; displayed date is derived via the shared date utility |
| Invoice View (student/class/start date, active invoices) | SPMIVH via logical file SPMIVHL1 | STNUMB + STTYPE + SCLNUM + SIHCSD (per staged SPMIVHL1.lf) | Defined in the program's file section but NEVER accessed by SPM077 -- stale template definition |

---

## 2. ERD Diagrams

> **Figure 1 -- AdHoc Organization Booking Billing: Entity Structure and Usage**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Description: The AdHoc Billing Entry screen (SCRN1) at the centre, looked-up Payer
> Account records, the School User authentication source, and the System Control and
> Current Date records that decorate the screen.

```mermaid
erDiagram
    ADHOC_BILLING_ENTRY_SCREEN {
        num PayerNumber "entered, up to 8 digits"
        char PayerName "display only"
        num AccountReference "display only, from payer account"
        num InternalUserNumber "passed from auth, forwarded to next screen"
    }
    PAYER_ACCOUNT {
        num PayerNumber PK "lookup key part 1"
        char TypeCode PK "lookup key part 2, fixed 0 in this module"
        num AccountReference "internal customer account number"
        char PayerName "name of the payer"
    }
    SCHOOL_USER {
        num InternalNumber PK "school user internal number"
        char UserName "display name"
        num AccessLevel "minimum 1 required for this module"
    }
    SYSTEM_CONTROL {
        char SystemNameCentred "screen header row 1"
        char ScreenTitle "screen footer row 21"
    }
    SYSTEM_DATE {
        date CurrentDate "system current date record"
    }
    ADHOC_BILLING_ENTRY_SCREEN }o--o| PAYER_ACCOUNT : "looked up by payer number and type code"
    SCHOOL_USER ||--o{ ADHOC_BILLING_ENTRY_SCREEN : "authorised user operates"
    ADHOC_BILLING_ENTRY_SCREEN }o--|| SYSTEM_CONTROL : "screen header and footer"
    ADHOC_BILLING_ENTRY_SCREEN }o--|| SYSTEM_DATE : "current date and time display"
```

> **Rendering note:** Entity names are business terms (UPPER_SNAKE); the physical file
> name appears in the Entity Overview table and the Entity Definitions headings only.
> The Invoice View (SPMIVH/SPMIVHL1) is deliberately omitted from the diagram because
> SPM077 never accesses it -- it is documented in Key Design Notes as a stale definition.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, the data
shape, and a note. Physical field names are those referenced by the staged SPM077 source.
Where a file definition is not staged, unknown fields are not listed.

---

### 3.1 Payer Account (SPMPAX)

**Purpose:** Register of payers (paying customers) for the school. SPM077 reads it to
validate the entered payer number and to display the payer name and account reference.
File definition not staged -- only the fields used by SPM077 are documented.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Payer Number | PAYNUM (as used in the lookup key) | Numeric, up to 8 digits | Identifier of the payer; entered on the screen; key part 1 |
| Type Code | STYPE | Character 1 | Key part 2; SPM077 always supplies the fixed value '0'. Business meaning of the code values: Unable to determine from source code |
| Account Reference | SPXAR# | Numeric 9,0 | Internal customer account number of the payer; displayed on screen row 9 |
| Payer Name | SPXNAM | Character 40 | Name of the payer; displayed on screen row 8 |

**Key design facts:**
- SPM077 builds its lookup key from Payer Number plus Type Code and always uses type
  code '0'; the full key structure of SPMPAX: Unable to determine from source code
  (file definition not staged).
- Read-only access in this module.

---

### 3.2 AdHoc Billing Entry Screen (SPM077FM, record SCRN1)

**Purpose:** The display record of this module. Not a database file -- it is the 24x80
green-screen form. Shown as an entity here because it is the hub of the module's data
flow.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Payer Number | PAYNUM | Numeric 8,0 (input) | User entry field, row 8; marked (highlighted + cursor) when an error occurs |
| Payer Name | PAYNAM | Character 40 (output) | Display only, row 8, pink |
| Account Reference | ECUS# | Numeric 9,0 (output) | Display only, row 9; value copied from the Payer Account record |
| Screen Date | SCDATE | Date 8,0 (output) | Current date with century, row 1, day-month-year display |
| Screen Time | TIME | Time (output) | Current time, row 2 |
| Error Message | ERROR | Character 60 (output) | Error text, row 20, red highlight |
| System Name (centred) | CTLCTR | Character 40 (output) | Header row 1, from System Control |
| Screen Title (footer) | CTLSCR | Character 78 (output) | Footer row 21, from System Control |

---

### 3.3 School User (via SGM580)

**Purpose:** Register of authorised school staff, used by the SGM580 authority check
before the screen opens. The register file definition is not staged; the interface is
known from the controller call (user profile, school user type, minimum level, internal
number out).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Internal User Number | (returned by SGM580 as &INNBR) | Numeric 5,0 | Passed into SPM077 and forwarded to SPM078 |
| Access Level | (checked by SGM580) | Numeric 1,0 | Minimum 1 for this module (hardcoded in SPM077CL) |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Single shared control record providing screen header and footer text.
Read-only. Source library: BIBASSRC/CTLSRC (staged in 01_SOURCE_FILE\_SUBPROGRAMS).
Accessed by chaining on key 1.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name (centred) | CTLCTR | Character 40 | Centred system name in header row 1 |
| Screen Title (footer) | CTLSCR | Character 78 | Footer line on row 21 |

---

### 3.5 Current Date (INVDAT)

**Purpose:** System current-date record. SPM077 opens it, chains it, and closes it at
startup; the displayed date is actually derived through the shared date utility (DAT508
reads the same record internally). A staged copy of the file definition is available
(01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Current Date | DATCUR | Numeric 6,0 | System date in day-month-year |
| Current Century | DATCEN | Numeric 1,0 | Century indicator used to build the full date |

---

## 4. Relationship Descriptions

All relationships in this module are **application-level usage relationships**. There
are no database-level foreign key constraints involved, and SPM077 writes nothing.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | AdHoc Billing Entry Screen (SCRN1) | Payer Account (SPMPAX) | Many-to-one lookup | Confirmed | The entered payer number plus the fixed type code '0' is used to look up the payer record. On a hit, the account reference (SPXAR#) and payer name (SPXNAM) are copied to the screen. On a miss, error 02 is raised. |
| R-002 | School User | AdHoc Billing Entry Screen (SCRN1) | One-to-many usage | Confirmed | The SGM580 check in SPM077CL gates access; the user's internal number is passed to SPM077 and forwarded to SPM078 on acceptance. |
| R-003 | AdHoc Billing Entry Screen (SCRN1) | System Control (MENUCTL) | Many-to-one read | Confirmed | The centred system name (row 1) and footer title (row 21) are read from MENUCTL at program start. No writes. |
| R-004 | AdHoc Billing Entry Screen (SCRN1) | Current Date (INVDAT) | Many-to-one read | Confirmed | The current-date record is read at startup; the header date is displayed via the shared date utility (DAT508, which also reads INVDAT). |
| R-005 | AdHoc Billing Entry Screen (SCRN1) | Invoice View (SPMIVH via SPMIVHL1) | None (defined, unused) | Confirmed | The program's file section defines the SPMIVHL1 logical file (invoice view by student/class/start date, active invoices only), but no statement in SPM077 ever opens, chains, or reads it. Stale template definition. |
| R-006 | Payer Account (SPMPAX) | Booking/Billing data (SPM078) | Not assessable | Not found | SPM078 receives the payer number and internal number; what it reads or writes (booking records, billing records): Unable to determine from source code (SPM078 not staged). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | SPM077 contains no write, update, or delete operations. It is a pure entry/validation screen. |
| Fixed type code in the payer lookup | The program always sets the type code to '0' before building the lookup key. The business meaning of the type code values cannot be determined from staged source; the sibling modules in the SPM0xx family use the same pattern. |
| Payer Account key partially unknown | SPMPAX's file definition is not staged; the key parts used by SPM077 (payer number plus type code) are confirmed from the program, the full key structure is not. |
| Stale invoice-view file definition | The F-spec defines *PMIVHL1 (logical file SPMIVHL1 on SPMIVH). The staged SPMIVHL1.lf confirms it is an invoice view (active invoices only, keyed by store number, store type, class number, invoice start date). SPM077 never accesses it. The twin program SPM073 defines the same file and contains a commented-out block that would use it for an outstanding-invoice check -- evidence this definition is template residue. |
| Unused date conversion | The program converts the screen date from day-month-year to year-month-day (DAT507) and stores the result in a field that is never used afterwards. Template residue. |
| Unused system-date read | The INVDAT open/chain/close at startup retrieves the current date record, but no visible screen logic uses it; the displayed date comes from the DAT508 utility. |
| Display file references INVMST | The DSPF has a file-level reference to the INVMST file, but no field uses REF-qualified inheritance from it, so it has no runtime effect. Template residue. |
| No database-level integrity | All lookups and validations are application-enforced; there are no foreign keys or constraints involved in this module. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Payer Account definition not staged | SPMPAX full field list, key structure, and library are unknown. | Migration and integration risk |
| Downstream entities unknown | SPM078 (booking/billing screen) is not staged; the booking and billing entities it maintains cannot be modelled. | Incomplete end-to-end ERD for the transaction |
| Payer search screen unknown | SPM064 (Cmd02) is not staged; the search screen and any files it uses are unmodelled. | Incomplete navigation model |
| Type code semantics unknown | The fixed type code '0' in the payer lookup has no documented meaning in staged source. | Business rule risk on migration |
| Stale definitions must be cleaned up | SPMIVHL1 file definition, INVMST display-file reference, unused date conversion, unused INVDAT read, and unused error messages 03-05 all carry over from the family template. | Maintenance and migration clutter |
| No constraints by design | The module relies entirely on application checks; direct database access bypasses everything. | Data integrity risk in full system context |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 (Section 2) | AdHoc Organization Booking Billing entity structure and usage relationships (business-term entity names) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder.
> **To view inline:** Open this `.md` file in VS Code, GitHub, or any Markdown renderer.
> The mermaid source in Section 2 renders the diagram directly.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for S703 / SPM077 (Business View v2, business-term UPPER_SNAKE entity names, mermaid source embedded) |

---

*End of SPM077 ERD (Business View v2.0)*
*Physical field names confirmed from local staged source: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\ (SPM077.RPG, SPM077FM.DSPF), 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf, 01_SOURCE_FILE\_SUBPROGRAMS\SPMIVHL1.lf, 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf*
