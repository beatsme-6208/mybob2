# School Deposit Listing
## Entity Relationship Diagram (Business View)
> **Module:** School Deposit Listing (SPM012CL / SPM012)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, MENUPRF, MENUCTL, WRKDLC, SCHUAL (MKTSLP, TBLSTX referenced by called programs -- definitions not staged)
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
| School Master | TBLSTR | School Number | Existence check and name lookup for an entered school number |
| User Menu Profile | MENUPRF | Profile ID (user ID) | Resolves the signed-in user's profile key for the authority check |
| System Control | MENUCTL | (single record, fixed key) | Supplies screen system name and control text |
| User-School Access | SCHUAL | User key + School Number pair | Authority pairs consumed by SGM527 (SPM012's direct reference is commented out) |
| Work Selection (temporary) | WRKDLC | Store/School Number | Temporary list of schools passed to the batch job |
| Sales Team/Staff Access | MKTSLP | User key | "Chain" access consumed by SGM527 -- definition not staged |
| School Activity | TBLSTX | School Number | Active-school flag consumed by SGM527 and SST632 -- definition not staged |

## 2. ERD Diagrams

### Figure 4 -- School Deposit Listing ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ USER_SCHOOL_ACCESS : "authorised for"
    USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS : "supplies user key"
    SCHOOL_MASTER ||--o{ WORK_SELECTION : "picked for this run"
    SCHOOL_MASTER ||--o{ SCHOOL_ACTIVITY : "activity status"
    SALES_TEAM_ACCESS ||--o{ SCHOOL_ACTIVITY : "chain access scoped to"

    SCHOOL_MASTER {
        string SchoolNumber PK
        string SchoolName
        number RegionNumber
        string ShortName
        string AddressLine1
        string PhoneNumber
    }
    USER_MENU_PROFILE {
        string ProfileID PK
        string DefaultMenu
        string DefaultJobDescription
        number UserNumber
    }
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentered
        string ScreenName
    }
    USER_SCHOOL_ACCESS {
        string UserKey
        string SchoolNumber
    }
    WORK_SELECTION {
        number StoreSchoolNumber PK
    }
    SALES_TEAM_ACCESS {
        string UserKey PK
        string AccessType
    }
    SCHOOL_ACTIVITY {
        string SchoolNumber PK
        string ActiveFlag
    }
```

Note: SYSTEM_CONTROL is a single-record control entity shown for context; it has
no key relationship to the other entities in this module.

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

The school (store) master -- one record per school. The module uses it to verify
that an entered school number exists and to display the school name. The
staged definition is the "MMS Store Table" with many fields; only the fields
relevant to this module are listed.

| Field | Type | Business meaning |
|---|---|---|
| School Number (STRNUM) | 3S 0 | Unique school/store number (key) |
| School Name (STRNAM) | 30A | School name, shown next to the school field on screen |
| Short Name (STSHRT) | 8A | Short name of the school |
| Region Number (REGNUM) | 3 0 | Region the school belongs to |
| Address Line 1 (STADD1) | 30A | Postal address line 1 |
| Store Phone No (STPHON) | 20A | School phone number |

### 3.2 User Menu Profile (MENUPRF)

One record per menu user, keyed on the profile ID (the signed-in user ID). The
module chains this file at start-up to resolve the user's profile key value, which
is then used in the school authority check.

| Field | Type | Business meaning |
|---|---|---|
| Profile ID (MENPRF) | 10A | User profile identifier (key) -- the signed-in user ID is chained against it |
| Default Menu (MENDEF) | 6A | User's default menu |
| Default Job Description (MENJBD) | 10A | Default job description |
| Override Output Queue (MENPRQ) | 10A | User's output-queue override |
| User Override Job Queue (MENUJQ) | 10A | User's job-queue override |
| Default G/L Company (MENCMP) | 3S 0 | Default general-ledger company |
| User Number (MENUSR) | 5 0 | Numeric user number |

Note: the 50-character profile key fields used by the program (INUSR# / ADDMENUSR)
have no staged definition; the staged MENUCTL definition appears truncated (no key
section). See Known Gaps.

### 3.3 System Control (MENUCTL)

Single-record system control file. The program opens it, reads the one record
(fixed key) and closes it; it supplies the screen system name text and the screen
control line.

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | 40A | System name |
| System Name Centered (CTLCTR) | 40A | System name for centered screen display (shown at top of the screen) |
| Short Name (CTLSHT) | 10A | System short name |
| Screen Name (CTLSCR) | 78A | Screen control text (shown at the bottom of the screen) |

### 3.4 User-School Access (SCHUAL)

Pairs of user and school that grant access. Consumed by the authority-check
program SGM527 (a user-school pair found here grants access directly). SPM012's
own direct reference to this file is commented out in the staged source (change
12012); the check now happens inside SGM527.

| Field | Type | Business meaning |
|---|---|---|
| User Key | (not staged) | User identifier part of the pair |
| School Number | (not staged) | School the user may access |

Field-level definition: Unable to determine from source code (file definition not
staged with field list for this module's context).

### 3.5 Work Selection -- temporary (WRKDLC)

Temporary multi-member work file used to hand the selected schools from the
interactive session to the batch job. The controller creates a private member per
run; the main program (single-school mode) or the multi-select subfile (multi mode)
writes one record per selected school, keyed by store/school number. The staged
definition ("Delivery Charge Work File") shows the structure:

| Field | Type | Business meaning |
|---|---|---|
| Billing Store (WSTORE) | 3 0 | Selected school/store number (key) -- the only field this module populates |
| Billing Dept (WDEPT) | 3 0 | Department -- not used by this module |
| Total Charges (WCHARG) | 9 2 | Charge amount -- not used by this module |
| Type D/T/O Charges (WCAMTD, WCAMTT, WCAMTO) | 9 2 each | Charge breakdown -- not used by this module |

### 3.6 Sales Team/Staff Access (MKTSLP) -- referenced via SGM527

Holds sales-team/staff access records. SGM527 walks the user's records and grants
access when the record type is "chain" (C) and the school is active in TBLSTX.
Definition not staged: field-level detail Unable to determine from source code.
Access types seen in the staged SGM527 source: C (chain); R (region) and D
(district) and S (store) branches are present but commented out in the current
version.

### 3.7 School Activity (TBLSTX) -- referenced via SGM527 / SST632

Holds the active flag per school (STBSCI, "Y" = active). Used by SGM527 to gate
chain access and by the multi-select subfile SST632 to offer only active schools.
Definition not staged: field-level detail Unable to determine from source code.

## 4. Relationship Descriptions

- SCHOOL_MASTER ||--o{ USER_SCHOOL_ACCESS ("authorised for"): each school can be
  authorised to many users; each user-school pair references one school. Consumed
  by SGM527 when a specific school number is entered.
- USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS ("supplies user key"): the
  signed-in user's profile record (chained by user ID at start-up) supplies the
  profile key that participates in the authority lookup. Users without a profile
  record get a zero key and therefore fail any specific-school authority check.
- SCHOOL_MASTER ||--o{ WORK_SELECTION ("picked for this run"): each selected
  school written to the temporary work file exists in the school master; a run can
  pick many schools (or none, for an all-schools run).
- SCHOOL_MASTER ||--o{ SCHOOL_ACTIVITY ("activity status"): each school has an
  activity record; chain access and the multi-select list depend on the active
  flag.
- SALES_TEAM_ACCESS ||--o{ SCHOOL_ACTIVITY ("chain access scoped to"): a
  chain-type sales-team/staff record authorises every school that is active.

## 5. Key Design Notes

1. The authority model is two-level: (a) a direct user-school pair in SCHUAL, or
   (b) a chain-type sales-team/staff record in MKTSLP combined with the school's
   active flag in TBLSTX. Both checks live in the shared program SGM527; SPM012
   only calls it and reacts to the Y/other result.
2. The hand-off to the batch job is deliberately side-channel: a per-run member of
   a temporary work file (WRKDLC) plus a one-character flag ("specific/multi"
   versus "all schools"). The member name itself travels as a job parameter.
3. The school-master reference in SPM012 uses a two-field key (profile key +
   school number) against a staged school-master definition keyed on school number
   alone; the effective keying in production is Unable to determine from source
   code.
4. MENUCTL and MENUPRF are read-only lookups for the screen and the user; WRKDLC
   is the only file the module writes to.
5. SCHUAL is intentionally NOT opened by the current SPM012 (file reference
   commented out, change 12012) -- access checking was consolidated into SGM527 in
   2012 (change 110112).

## 6. Known Gaps and Migration Notes

- MKTSLP and TBLSTX definitions are not staged; their field lists are: Unable to
  determine from source code.
- The SCHUAL definition staged in the subprogram set is used by SGM527, not by
  SPM012; field-level detail for this module's context is: Unable to determine
  from source code.
- INUSR# / ADDMENUSR (50-character profile key fields) have no staged definition;
  the staged MENUCTL definition appears truncated (no key section).
- On migration: replace the WRKDLC member hand-off with an explicit selection
  parameter or table; keep SCHUAL/MKTSLP/TBLSTX checks inside a single shared
  authority service (as SGM527 already is); carry the "all schools" semantics as an
  explicit scope parameter with a defined restriction rule.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S653 School Deposit Listing, from staged source SPM012CL_School_Deposit_Listing |
