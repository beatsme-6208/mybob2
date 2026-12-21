# Corporate Sponsor Student Mtd
## Entity Relationship Diagram (Business View)
> **Module:** Corporate Sponsor Student Mtd (SPM879CL / SPM879)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** ARCUST, MENUPRF, MENUCTL, SPM879FM (display); the student files managed by SST511/SST500 are not staged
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
| Customer Master | ARCUST | Customer number | The corporate sponsor; validity check and name display source |
| Menu User Profile | MENUPRF | User profile (signed-in user) | Source of the acting user number passed to the student add program |
| Menu Control | MENUCTL | Control key '1' | Header control text and command help line for the entry screen |
| Student Master | Managed by SST511 / SST500 (file not staged) | Student number | The record created (Cmd 07) or maintained (Cmd 08) for the sponsor customer |
| Student Household | Managed via SST500 (file not staged) | Unable to determine from source code | Maintained through the Cmd 08 maintenance program per its module title |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER_MASTER ||--o{ STUDENT_MASTER : "sponsors via customer number"
    MENU_USER_PROFILE ||--o{ STUDENT_MASTER : "user number recorded on creation"
    STUDENT_MASTER ||--o{ STUDENT_HOUSEHOLD : "household maintained via SST500"

    CUSTOMER_MASTER {
        numeric CustomerNumber
        string FirstName
        string MiddleLastName
        string LastMaidenName
        string BusinessName
    }
    MENU_USER_PROFILE {
        string UserProfile
        numeric UserNumber
        string DefaultMenu
    }
    MENU_CONTROL {
        char ControlKey
        string HeaderControlText
        string CommandHelpText
    }
    STUDENT_MASTER {
        numeric StudentNumber
        numeric SponsorCustomerNumber
        numeric Membership
        numeric ActingUserNumber
    }
    STUDENT_HOUSEHOLD {
        string Details
    }
```

## 3. Entity Definitions

### 3.1 Customer Master (ARCUST)

Staged file definition (`_SUBPROGRAMS/ARCUST.pf`); fields as referenced by this module:

| Field | Type | Business meaning |
|---|---|---|
| CSNUMB | Numeric 9 0 | Customer number (unique key; the corporate sponsor number) |
| CSFRST | Char 12 | First name (personal customer) |
| CSLAST | Char 16 | Middle or last name |
| CSMAID | Char 16 | Last or maiden name |
| CSBUSN | Char 30 | Business name -- present when the customer is a business (the typical corporate sponsor); shown in the name display when not blank |

### 3.2 Menu User Profile (MENUPRF)

Staged file definition (`_SUBPROGRAMS/MENUPRF.pf`); fields as referenced by this module:

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User profile, unique key (chained with the signed-in user ID) |
| MENUSR | Numeric 5 0 | User number -- source of the acting user number passed to the student add program (see BR-003 in the wiki for the as-written indicator behaviour) |
| MENDEF | Char 6 | Default menu (not used by this module) |

### 3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char 1 | Control record (key '1' chained at start-up) |
| Header control text | Char 40 | Displayed at the top of the entry screen (CTLCTR) |
| Command help text | Char 78 | Command help line at the bottom of the entry screen (CTLSCR) |

(Exact control-record field mapping beyond the display-file field sizes is "Unable to
determine from source code." for the parts of MENUCTL not referenced by the staged
RPG.)

### 3.4 Student Master (managed by SST511 / SST500)

The physical file is not staged. Attributes listed are those passed across the program
boundary by this module:

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric 8 0 | Assigned/returned by the add session (SST511 OUTNM3 parameter; shown in the success message) |
| Sponsor customer number | Numeric 9 0 | The corporate sponsor customer number (SST511 OUTNM9 parameter) |
| Membership | Numeric 9 0 | Passed as 0 in this module (SST511 MBRSHP parameter) |
| Acting user number | Char 50 | The user number from the menu user profile (SST511 OUTNM1 parameter; see BR-003) |
| Add / change flag | Char 1 | 'A' (add) from this module via SST511; blank (change) via SST500CL to SST500 |

### 3.5 Student Household (managed via SST500)

Not staged. The Cmd 08 path runs SST500CL, whose staged module title is "Student
Household Maintenance"; the household entity's layout is "Unable to determine from
source code."

## 4. Relationship Descriptions

- **CUSTOMER_MASTER -- STUDENT_MASTER:** a customer (corporate sponsor) can have many
  student master records; this module creates and maintains those student records
  against the sponsor's customer number (Cmd 07 add via SST511, Cmd 08 maintain via
  SST500). As written, the entry screen only offers the commands for customer numbers
  NOT found in the customer master (BR-007) -- verify in production.
- **MENU_USER_PROFILE -- STUDENT_MASTER:** the acting user number recorded on student
  creation comes from the signed-in user's menu user profile record (as written, see
  BR-003 for the indicator behaviour).
- **STUDENT_MASTER -- STUDENT_HOUSEHOLD:** student household records are maintained
  through the Cmd 08 maintenance program (SST500); the relationship detail is "Unable
  to determine from source code." (file not staged).
- **MENU_CONTROL:** standalone control data; it supplies screen text only and has no
  data relationship to the other entities.

## 5. Key Design Notes

- This module is a hub, not a data writer: it performs no direct writes. All student
  record creation and maintenance happens inside the called programs (SST511, SST500),
  so the module's own file access is strictly read (MENUPRF, MENUCTL, ARCUST) plus the
  display file.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The student-side entities (student master, student household) are deliberately kept
  at the attributes this module can prove; their full layouts live with the SST500/
  SST511 modules, which are not staged for this batch.
- The second display screen (SCRN2) in SPM879FM is a student detail layout (names,
  addresses, phone numbers, birth date, gender, marital status, race, nationality,
  citizenship, NRIC/BC/PP, mail status) that is not referenced by the staged program;
  it is therefore not modelled as a data entity.

## 6. Known Gaps And Migration Notes

- SST511 and SST500 (and the files they write) are not staged; the student-side of the
  ERD is limited to the attributes visible at the call boundary.
- The staged SPM879.RPG member has no D-specification section; field types shown for
  the student-side attributes come from the parameter list usage, not declarations.
- MENUPRF/ARCUST/MENUCTL availability: staged definitions exist in
  `_SUBPROGRAMS\` (ARCUST.pf, MENUPRF.pf); MENUCTL is a confirmed CTLSRC utility file.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM879CL.CLP, SPM879.RPG, SPM879FM.DSPF |
