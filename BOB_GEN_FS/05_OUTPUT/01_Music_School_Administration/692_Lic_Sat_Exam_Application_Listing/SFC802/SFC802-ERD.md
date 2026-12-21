# Lic/Sat Exam Application Listing
## Entity Relationship Diagram (Business View)
> **Module:** Lic/Sat Exam Application Listing (SFC802CL / SFC802)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SFC802FM, MENUCTL, MENUPRF, SXMEAPL2, SGMEXML1, SFCMST, SFRUAL, OPTIONS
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
| Exam Centre Master | SFCMST | Centre number | Validates the chosen exam centre; supplies the franchisee description |
| Exam Code Master | SGMEXML1 | Examination code | Validates the examination code; supplies exam number and description |
| Exam Application Register | SXMEAPL2 | Centre number + examination period | Source of the listing; existence check before submission |
| Licensee User Access List | SFRUAL | Internal user number + centre number | School authorisation gate for the signed-in user |
| Menu Profile | MENUPRF | User profile name | Resolves the signed-in user to the internal user number |
| System Control | MENUCTL | Control key (1) | Screen header (system name centred, screen name) |
| System Options | OPTIONS | Option number | Option 8228 holds the report job queue name (via MENU16) |

The selection screen display file (SFC802FM) is a user interface object, not
a data entity; it is covered in the Functional Specification.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CENTRE_MASTER ||--o{ EXAM_APPLICATION : "hosts applications per period"
    EXAM_CODE_MASTER ||--o{ EXAM_APPLICATION : "grouped by in report"
    MENU_PROFILE ||--o{ LICENSEE_USER_ACCESS : "internal user number"
    EXAM_CENTRE_MASTER ||--o{ LICENSEE_USER_ACCESS : "centre entitlement"

    EXAM_CENTRE_MASTER {
        numeric CentreNumber PK
        string FranchiseeDescription
    }
    EXAM_CODE_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExaminationName
    }
    EXAM_APPLICATION {
        numeric CentreNumber FK
        numeric ExamPeriod FK
    }
    LICENSEE_USER_ACCESS {
        numeric InternalUserNumber FK
        numeric CentreNumber FK
    }
    MENU_PROFILE {
        string UserProfile PK
        numeric InternalUserNumber
        string DefaultMenu
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenName
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        string JobQueueName
    }
```

## 3. Entity Definitions

### 3.1 Exam Centre Master (SFCMST)

The licensee/satellite centre master. The DDS is not staged; only the fields
referenced by this module are known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Centre number | 3-digit numeric (key, as used by the screen) | Identifies a licensee/satellite exam centre |
| SFFRDS | Character text | Franchisee description shown next to the centre field |
| other fields | Unable to determine from source code. | DDS not staged |

### 3.2 Exam Code Master (SGMEXML1)

The examination code master. The DDS is not staged; only the fields
referenced by this module are known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Examination code | 8-character (key, as used by the screen) | Identifies an examination |
| SXMNUM | 6-digit numeric (as passed to the report job) | Internal examination number |
| SXMNAM | Character text (40-character display) | Examination name/description shown on the screen |
| other fields | Unable to determine from source code. | DDS not staged |

### 3.3 Exam Application Register (SXMEAPL2)

The candidate exam applications for licensee/satellite centres. The DDS is
not staged; only the key structure referenced by this module is known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Centre number | numeric (key part 1) | The exam centre the application belongs to |
| Examination period | 6-digit year/month (key part 2) | The exam cycle the application belongs to |
| other fields | Unable to determine from source code. | DDS not staged; contents are consumed by the report program SFC803 (not staged) |

### 3.4 Licensee User Access List (SFRUAL)

Rows pairing an internal user number with a centre number. The DDS is not
staged; only the key structure referenced by this module is known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Internal user number | numeric (key part 1) | The user the entitlement belongs to |
| Centre number | numeric (key part 2) | The centre the user is entitled to work with |
| other fields | Unable to determine from source code. | DDS not staged |

### 3.5 Menu Profile (MENUPRF)

One row per user profile; maps the signed-in user to the internal user
number. File definition staged (MENUPRF.pf).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10A, key, UNIQUE | User profile name |
| MENDEF | 6A | Default menu |
| MENJBD | 10A | Default job description |
| MENPRQ | 10A | Override output queue |
| MENUJQ | 10A | User override job queue |
| MENCMP | 3S 0 | Default G/L company |
| MENUSR | 5 0 | Internal user number (used by this module) |

### 3.6 System Control (MENUCTL)

Screen header control record. File definition staged (MENUCTL.pf).

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40A | System name |
| CTLCTR | 40A | System name centred (shown on the screen) |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name (shown on the screen) |
| CTLUS1 - CTLUS5 | 10A each | Fastpath users 01-05 (not used by this module) |

### 3.7 System Options (OPTIONS)

System configuration rows. The DDS is not staged; the structure below is as
seen through the shared options utility MENU16, which chains the file by
option number.

| Field | Type (as used by MENU16) | Business meaning |
|---|---|---|
| Option number | 4-digit numeric (key, as used) | Identifies the system option (8228 for this module) |
| Description | 60A | Option description |
| Type | 1A | Option type flag |
| Value | 10 3 numeric | Option value |
| Edited flag | 1A | Whether the value is edit-processed |
| Job queue name | 10A | The job queue name returned to the caller (used for the report job) |

## 4. Relationship Descriptions

- Exam Centre Master to Exam Application Register: applications are held per
  centre and per examination period; the module positions to the register at
  the centre/period key to check that at least one application exists before
  submitting the report. (SFC802.RPG key list on centre number + period.)
- Exam Code Master to Exam Application Register: the module selects an
  examination code and passes it to the report job, which lists applications
  for that examination. The register's own examination-code field is not
  provable from staged source (DDS not staged); the relationship is shown
  from the module's selection logic.
- Menu Profile to Licensee User Access List: the user's internal user number
  (from the menu profile row) is the first key part of the access list row,
  linking the signed-in user to the centres they may work with.
- Exam Centre Master to Licensee User Access List: the centre number in an
  access row must be a real centre; the access row grants the user the right
  to report on that centre.

## 5. Key Design Notes

- The selection screen only reads these files; no entity is written by this
  module. The batch report (SFC803) reads the application register on the
  job queue resolved from system option 8228.
- The authorisation chain is two steps: user profile to internal user number
  (Menu Profile), then user number + centre to entitlement (Licensee User
  Access List). A user with no menu profile row gets user number 0, which
  normally has no entitlement rows.
- The existence check on the application register is a scoping guard, not a
  data-quality check: it stops the user submitting a report that would have
  no rows.

## 6. Known Gaps and Migration Notes

- SFCMST, SGMEXML1, SXMEAPL2, SFRUAL and OPTIONS have no staged DDS; field
  lists above are limited to what the staged programs reference.
- The report program SFC803 is not staged; how it consumes the application
  register and the exam code is Unable to determine from source code.
- The staged SFC802.RPG has found/not-found handlers swapped in its master
  checks (see the Business Rules Wiki, Known Gaps); the ERD reflects the
  intended design, not the literal staged control flow.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in this document, section 2) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 documentation for module S692 |
