# Credit Note Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** Credit Note Enquiry (SPM872CL / SPM872)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMCNH, SPMCNHL1, ARCUST, MENUPRF, MENUCTL (display: SPM872FM)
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
| Credit Note Header | SPMCNH (and SPMCNHL1, keyed by customer number) | Credit Note Number | The data being enquired: search source and list rows |
| Customer Master | ARCUST | Customer Number | Name lookup for list rows (business name or compressed personal name) |
| User Menu Preference | MENUPRF | User Profile | Session setup: internal user number for the signed-in user |
| Menu Control | MENUCTL | (single system record) | Session setup: system name for the screen banner |

A keyed file RSPMCNH (opened in the program as WPMDNHL1) is also declared but is
never referenced by any logic; it is treated as vestigial and is not modelled.

## 2. ERD Diagrams

### Figure 1 -- Credit Note Enquiry entity relationships

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CREDIT_NOTE_HEADER {
        numeric credit_note_number PK
        numeric school_code
        numeric customer_number FK
        character status
        decimal total_amount
        decimal gst_amount
    }
    CUSTOMER_MASTER {
        numeric customer_number PK
        string business_name
        string first_name
        string middle_last_name
        string maiden_name
    }
    USER_MENU_PREFERENCE {
        string user_profile PK
        string job_queue_override
        numeric user_number
    }
    MENU_CONTROL {
        string system_name
        string system_name_centered
        string short_name
        string screen_name
    }
    CREDIT_NOTE_HEADER }o--|| CUSTOMER_MASTER : "billed to"
```

## 3. Entity Definitions

### 3.1 Credit Note Header (SPMCNH / SPMCNHL1)

Credit notes issued by a school, keyed by credit note number; SPMCNHL1 provides
the same records keyed by customer number (the customer-search key). The physical
file definitions are not staged; the fields below are those actually used by the
staged program.

| Field | Type | Business meaning |
|---|---|---|
| Credit Note Number | numeric (8) | Credit note key; search key and row value |
| School Code | numeric (3) | School that issued the credit note; used by the per-row school access check |
| Customer Number | numeric (9) | Customer the credit note is issued to; second search key |
| Credit Note Status | character (1) | Status shown on each list row |
| Total Amount | numeric (money) | Credit note amount before tax |
| GST Amount | numeric (money) | Tax on the credit note; row amount = Total Amount + GST Amount |

Complete field list: "Unable to determine from source code" (file definition not staged).

### 3.2 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer Number | numeric (9) | Customer key |
| Business Name | string (30) | Preferred display name for business customers |
| First Name | string (12) | Personal name part 1 |
| Middle or Last Name | string (16) | Personal name part 2 |
| Last or Maiden Name | string (16) | Personal name part 3 |

The staged definition contains many further fields (addresses, contact, flags);
only the fields used by this module are listed.

### 3.3 User Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User Profile | string (10) | Signed-in IBM i user profile (key) |
| User Number | numeric (5) | Internal user number used by authority checks |
| Users Override JobQ | string (10) | Per-user job queue override (not used by this module) |

### 3.4 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| System Name | string (40) | System name for the banner |
| System Name Centered | string (40) | Centre-aligned system name (display file field) |
| Short Name | string (10) | Short system name |
| Screen Name | string (78) | Menu screen name |
| Fastpath User 01-05 | string (10) each | Fastpath user entries (not used by this module) |

## 4. Relationship Descriptions

- CREDIT_NOTE_HEADER "billed to" CUSTOMER_MASTER: every credit note carries a
  customer number that references the customer master. The staged lookup is a
  chain on the customer number; when no customer record is found, the row name
  is displayed blank (the credit note row is still shown).
- USER_MENU_PREFERENCE and MENU_CONTROL are standalone session-lookup records
  with no foreign-key relationship to the credit note entities. The user
  preference record is keyed by the signed-in user profile; the menu control
  record is a single system-wide record.
- The school code on the credit note header is the anchor for the cross-school
  access check (SGM527, called per candidate row); the school and school-
  authority files themselves are used inside SGM527 and are not opened directly
  by this module.

## 5. Key Design Notes

1. Two access paths to the same data: SPMCNH (by credit note number) and
   SPMCNHL1 (by customer number) -- the logical file lets the customer search
   start from the first credit note of a customer and read sequentially.
2. The amount shown on a row is computed in the program (total + GST); the files
   store the two components separately.
3. The display file (SPM872FM) holds the 12-row / 11-page subfile that presents
   the credit note header rows; it is not modelled as an entity.
4. The declared-but-never-used file RSPMCNH (opened as WPMDNHL1) suggests an
   earlier or alternate keyed access to the credit note data that was removed
   from the logic.

## 6. Known Gaps and Migration Notes

- Physical file definitions for SPMCNH, SPMCNHL1 and RSPMCNH / WPMDNHL1 are not
  staged; field types above are derived from program usage. Full definitions:
  "Unable to determine from source code."
- The row-loading, name-lookup and school-filter logic that exercises the
  CREDIT_NOTE_HEADER to CUSTOMER_MASTER relationship is active in the staged
  source (see the Business Rules Wiki, section 11, for the residual gaps such as
  the not-staged SPM873 program and file definitions).
- Migration: the two-key design (by note number / by customer) maps directly to
  two indexed queries on a single credit note table; the customer name join is
  left-outer (blank name when the customer is missing).

## Diagram File Index

| Figure | File | Status | Mermaid source |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 2 (this document) and FS section 9A |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, built from staged source SPM872CL/SPM872/SPM872FM |
