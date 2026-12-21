# Licensee/Satellite Royalty Report

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Royalty Report (SFC713CL / SFC713)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC713CL_LicenseeSatellite_Royalty_Report)
> **Physical Files:** SFCMST, SFRUAL, MENUCTL (read); INVDAT (read inside DAT508); MENUPRF/SCHUSR/SCHUAL/SCHPAL (read inside SGM580); SFC713FM is a display file (not an entity). No file is written.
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
| SCHOOL_USER | MENUPRF + SCHUSR + SCHUAL + SCHPAL (all inside SGM580) | AS/400 profile -> internal user number | Entry authorisation; the internal user number keys every franchise check |
| FRANCHISE | SFCMST (layout **not staged**) | Franchise id (3 digits, field FID) | Licensee/Satellite master: existence test + description shown on screen (SFFRDS) |
| FRANCHISE_ROYALTY_RECORD | SFRUAL (layout **not staged**) | Keyed as coded: (internal user number, franchise id) | Entitlement gate: the user may only use franchises that have a royalty record under their user number |
| SATELLITE_COURSE_ENTITLEMENT | Same file SFRUAL -- the record with franchise id 100 | (internal user number, 100) | Presence unlocks report types 5 and 6 on screen; absence hides the two legend lines |
| MENU_CONTROL | MENUCTL (record 1, layout staged in _SUBPROGRAMS) | Control record 1 | Screen header caption (CTLCTR) and footer legend (CTLSCR) |
| SYSTEM_DATE | INVDAT (record 1, read by utility DAT508) | Record 1 | Display date with century on the screen |
| REPORT_REQUEST | (no physical file -- parameter set handed to SFC714CL) | n/a | Franchise id (char 3) + year/month (char 6) + report type, in-job call |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image not produced in this markdown-only pass.

```mermaid
erDiagram
    SCHOOL_USER ||--o{ FRANCHISE_ROYALTY_RECORD : "royalty records allocated to the user number"
    FRANCHISE ||--o{ FRANCHISE_ROYALTY_RECORD : "franchise id referenced by royalty records"
    SCHOOL_USER ||--o| SATELLITE_COURSE_ENTITLEMENT : "record with id 100 unlocks options 5 and 6"
    SCHOOL_USER ||--o{ REPORT_REQUEST : "one accepted request per screen run"
    FRANCHISE ||--o{ REPORT_REQUEST : "one franchise per request"
    MENU_CONTROL ||--o| REPORT_REQUEST : "caption lines shown on the selection screen"
    SYSTEM_DATE ||--o| REPORT_REQUEST : "display date with century"

    SCHOOL_USER {
        string PROFILE "signed-on AS/400 user id"
        numeric USRSCH "internal user number from MENUPRF"
        numeric USRLVL "school access level from SCHUAL"
        numeric PRGLVL "program access level from SCHPAL"
    }

    FRANCHISE_ROYALTY_RECORD {
        numeric USER_KEY "internal user number, key part"
        numeric FR_KEY "franchise id, key part"
        string REST "remainder of layout not staged"
    }

    SATELLITE_COURSE_ENTITLEMENT {
        numeric USER_KEY "internal user number"
        numeric FR_KEY "constant 100 in the program klist"
    }

    FRANCHISE {
        numeric FID "franchise id 3 digits"
        string SFFRDS "40-char description shown on screen"
    }

    REPORT_REQUEST {
        string FIDC "franchise id as 3 characters"
        string RYYMMC "royalty year-month as 6 characters"
        string RTYPE "report type 1 to 6"
    }

    MENU_CONTROL {
        string CTLCTR "header caption 40 chars"
        string CTLSCR "footer legend 78 chars"
    }

    SYSTEM_DATE {
        string D8DATE "system date ddmm-yyyy with century"
    }
```

## 3. Entity Definitions

### 3.1 SCHOOL_USER (MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580)

The signed-on profile is resolved by the shared gate SGM580: it must exist in
the user master (MENUPRF -> internal number), be a school user (SCHUSR), carry
a school access level (SCHUAL), and meet the program level for 'SFC713'
(SCHPAL). The internal user number is the only identity value SFC713 ever
sees (single *ENTRY parameter INNUMB). The module itself never reads these
files; SGM580 does.

### 3.2 FRANCHISE (SFCMST)

The Licensee/Satellite master, chained by the 3-digit franchise id (FID). A
hit supplies the 40-character description (SFFRDS) displayed in pink beside
the id -- the display field shares the name of the file field, so a successful
read makes the description appear without an explicit move. The DDS of SFCMST
is not staged: attribute list "Unable to determine from source code." A second
startup chain with FID=0 exists in the source; its result is never inspected.

### 3.3 FRANCHISE_ROYALTY_RECORD (SFRUAL)

The royalty file is the module's entitlement table: keyed CHAIN with the
2-field key list (internal user number, franchise id). No record for the
entered franchise = "not authorised" (ERR,9). The name suggests franchise
royalty data; whether the record also carries royalty amounts or settings is
"Unable to determine from source code." (layout not staged, CHAIN may be a
partial key).

### 3.4 SATELLITE_COURSE_ENTITLEMENT (SFRUAL record for franchise id 100)

At program start the same file is chained with the constant franchise id 100
under the current user number. Found: internal flag 17 on -> the legend lines
for report types 5 and 6 are shown. Not found: they stay hidden. Business
meaning of id 100 (a pseudo-franchise for satellite courses) is suggested by
the source comment "Allow to print Royalty By Satellite Course Listing"; full
semantics "Unable to determine from source code."

### 3.5 MENU_CONTROL (MENUCTL)

Record 1 is chained once at start; CTLCTR/CTLSCR captions appear at the top
and bottom of the screen. Managed outside this module.

### 3.6 SYSTEM_DATE (INVDAT via DAT508)

Utility DAT508 chains INVDAT record 1 and returns the current system date as
ddmm-yyyy (with century) via DAT505/DATCHG; the screen displays it with the
edit word '  /  /    '.

### 3.7 REPORT_REQUEST (logical)

On F7 the program converts the numeric franchise id to 3 characters and the
year/month to 6 characters and CALLs SFC714CL (franchise id, year/month,
report type) in the same job. No spool file, work file or parameter file is
written by this module -- the hand-off is the call itself. SFC714CL is not
staged.

## 4. Relationship Descriptions

- SCHOOL_USER owns FRANCHISE_ROYALTY_RECORD rows; an entered franchise is
  accepted only when one of the user's rows carries that franchise id.
- SATELLITE_COURSE_ENTITLEMENT is a special FRANCHISE_ROYALTY_RECORD (id 100);
  its presence toggles the visibility of report types 5 and 6 (not their
  validation -- see Key Design Note 2).
- FRANCHISE must contain the entered id for the request to be accepted, and
  supplies the on-screen name.
- Exactly one REPORT_REQUEST is produced per accepted screen run; it carries
  one franchise, one month and one report type to SFC714CL.

## 5. Key Design Notes

1. The module is a pure reader: no INSERT/UPDATE/DELETE anywhere; the only
   external effect is the in-job CALL of SFC714CL.
2. Entitlement (SFRUAL) and existence (SFCMST) are enforced for the franchise,
   but the satellite-course entitlement gates only the screen legends --
   report-type validation accepts 5/6 for every user.
3. The "user number + franchise id" CHAIN doubles as both data check and
   authorisation check; the error text (ERR,9) frames it as authorisation.
4. MENUPRF/SCHUSR/SCHUAL/SCHPAL/INVDAT are accessed only inside shared
   utilities (SGM580, DAT508) -- they are listed for completeness of the data
   picture this module depends on.

## 6. Known Gaps and Migration Notes

- SFCMST and SFRUAL DDS not staged: field lists, additional keys and record
  semantics are "Unable to determine from source code." A rebuild must
  confirm the real SFRUAL key before assuming (user, franchise) is complete.
- SFC714CL not staged: whether the report producer re-validates the
  satellite-course entitlement (types 5/6) or the royalty data for the month
  cannot be proven here.
- In a rebuild, model the entitlement explicitly (user <-> franchise grants)
  instead of piggy-backing on royalty-record existence, and enforce report
  type 5/6 server-side.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this markdown-only pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC713CL.CLP, SFC713.RPG, SFC713FM.DSPF); column-7 comment rule applied; no images rendered in this pass. |
