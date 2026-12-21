# Licensee/Satellite Mthly Chk List

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Mthly Chk List (SFC712CL / SFC712)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC712CL_LicenseeSatellite_Mthly_Chk_List); shared utilities in BIBASSRC/CTLSRC
> **Physical Files:** SFCMST, SFRUAL, MENUCTL read directly; MENUPRF, SCHUSR, SCHUAL, SCHPAL read by SGM580; INVDAT read by DAT508; GLCNTL, MENUPRF, SYSEMP read by SGM670; OPTIONS (via MENU16) and OPTIONX (via DAT506) read by services; SFC712FM is a display file (not an entity)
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
| SCHOOL_USER | MENUPRF / SCHUSR / SCHUAL / SCHPAL (all accessed inside SGM580) | user profile; internal user number | decides whether the person may run the module and supplies the internal user number that anchors every other lookup |
| LICENSEE_SATELLITE | SFCMST | franchise identity (3-digit numeric, the value held in WFIDFR / WFIDTO) | proves an entered identity exists; supplies the description shown next to Id From and Id To (field SFFRDS) |
| USER_LICENSEE_AUTHORITY | SFRUAL | internal user number + Licensee/Satellite identity (SFULID) | one row per identity a user may act on; source of the default range and of every authority test |
| MENU_CONTROL | MENUCTL (record 1) | control record number (chained on key value 1) | row 1 and row 21 caption text on the panel |
| SYSTEM_DATE | INVDAT (read inside DAT508) | single control record | the date displayed on the panel; basis of the computed-but-unused system month |
| EMPLOYEE_CONTACT | SYSEMP, with GLCNTL (company) and MENUPRF (staff number), all read inside SGM670 | company number + staff number | a non-blank e-mail address decides whether the PDF-by-e-mail option is offered |
| SYSTEM_OPTION | OPTIONS (option 8228, via MENU16) | option number | names the job queue the listing job is submitted to |
| YEAR_RANGE_OPTION | OPTIONX (options 9911 and 9912, via DAT506) | option number | lowest and highest year the reporting month may use |
| REPORT_JOB_REQUEST | no physical file -- parameter set handed to SFC711JQ | n/a | internal user number, Id From, Id To, YYYYMM, additional-feature flag |

Note: this module **writes nothing**. Every entity above is read-only for
SFC712/SFC712CL; the listing job SFC711JQ (not staged) is the entity that
consumes the request and any monthly data it needs.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER ||--o{ USER_LICENSEE_AUTHORITY : "identities this user may act on"
    LICENSEE_SATELLITE ||--o{ USER_LICENSEE_AUTHORITY : "identity granted to one or more users"
    SCHOOL_USER ||--o| EMPLOYEE_CONTACT : "staff record holding the e-mail address"
    SCHOOL_USER ||--o{ REPORT_JOB_REQUEST : "raises the request"
    REPORT_JOB_REQUEST }o--|| LICENSEE_SATELLITE : "requests the range from identity to identity"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    YEAR_RANGE_OPTION ||--o| REPORT_JOB_REQUEST : "allowed year window for the month"
    SYSTEM_DATE ||--o| REPORT_JOB_REQUEST : "month and date shown on the panel"
    MENU_CONTROL ||--o| REPORT_JOB_REQUEST : "caption lines shown on the panel"

    SCHOOL_USER {
        string USER_PROFILE "signed-on profile, via RTVUSRPRF and the job data structure"
        numeric INTERNAL_USER_NO "internal school user number from SGM580"
        numeric USER_ACCESS_LEVEL "compared with the program access level"
        numeric PROGRAM_ACCESS_LEVEL "for program SFC712"
    }

    LICENSEE_SATELLITE {
        numeric FRANCHISE_ID "3-digit Licensee or Satellite identity"
        string FRANCHISE_DESCRIPTION "SFFRDS, 40 characters, shown on the panel"
    }

    USER_LICENSEE_AUTHORITY {
        numeric INTERNAL_USER_NO "user the row belongs to"
        numeric LICENSEE_ID "SFULID, one authorised identity"
    }

    EMPLOYEE_CONTACT {
        numeric COMPANY_NO "from GLCNTL"
        numeric STAFF_NO "from MENUPRF"
        string EMAIL_ADDRESS "EMPMAL -- presence switches the PDF option on"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "CTLCTR, centred header caption"
        string CONTROL_LINE_2 "CTLSCR, footer caption"
    }

    SYSTEM_DATE {
        numeric SYSTEM_DATE_DMY "8-digit date with century, via DAT508"
        numeric SYSTEM_MONTH "YYYYMM derived but never used"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "CTLQAL -- where SFC711JQ is submitted"
    }

    YEAR_RANGE_OPTION {
        numeric FROM_YEAR "option 9911"
        numeric TO_YEAR "option 9912"
    }

    REPORT_JOB_REQUEST {
        string USER_NO_CHAR "user number as 6 characters"
        string ID_FROM_CHAR "Id From as 3 characters"
        string ID_TO_CHAR "Id To as 3 characters"
        string REPORT_MONTH "YYYYMM as 6 characters"
        string ADDITIONAL_FEATURE_FLAG "blank or X -- PDF by e-mail"
    }
```

## 3. Entity Definitions

### 3.1 SCHOOL_USER (MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580)

The person who signs on. The controller takes the job's profile with
`RTVUSRPRF` and hands it to `SGM580` with group 'SCH', minimum access level
1 and program name 'SFC712'. SGM580 resolves the profile to an internal
school user number, reads that user's access level and the program access
level configured for 'SFC712', and answers with the cancel code 'OK' or
'NO'. SFC712 never reads these four files itself -- it receives only the
internal user number as its first parameter (SFC712CL.CLP lines 37-39;
SGM580.rpg lines 21-26, 62-130).

### 3.2 LICENSEE_SATELLITE (SFCMST)

The franchise master: one row per Licensee or Satellite identity. This
module reads it purely to (a) confirm that Id From and Id To are real
identities and (b) display the franchise description (SFFRDS, 40 characters)
next to each number, both at start-up for the defaulted range and again on
each validation pass (SFC712.RPG lines 92-95, 129-136, 152-159). The file is
a shared master -- the same file appears in the file specifications of at
least fourteen other staged SFC/SWS programs -- and its complete record
layout is "Unable to determine from source code." (no DDS staged).

### 3.3 USER_LICENSEE_AUTHORITY (SFRUAL)

The franchise-authority list: one row per (internal user number, authorised
identity SFULID). It is the reason a user sees only their own franchise
book. The panel (a) walks all of the user's rows at start-up to build the
default Id From / Id To, and (b) chains it with the two prepared key lists
KUAL1 and KUAL2 to authorise each entered identity (SFC712.RPG lines 50-56,
81-90, 123, 145). Complete record layout: "Unable to determine from source
code." (no DDS staged); the same file appears in the file specifications of
several other staged SFC programs.

### 3.4 MENU_CONTROL (MENUCTL)

A single shared control record (chained with key value 1) whose CTLCTR
(40 characters, "SYSTEM NAME CENTERED") and CTLSCR (78 characters, "SCREEN
NAME") fields fill the panel's header and footer lines. The file is declared
update-capable in this program but is only opened, chained and closed
(SFC712.RPG lines 17, 58-60; MENUCTL.pf record RMENUCTL).

### 3.5 SYSTEM_DATE (INVDAT, via DAT508)

The system's current control date, converted by DAT508 into an 8-digit date
that includes the century and is displayed on the panel with a
DD/MM/YYYY-style edit word. The panel then converts it to YYYYMMDD and
derives the current YYYYMM, which is used by nothing because the
future-month rule is commented out (SFC712.RPG lines 64-75, 210-214;
DAT508.rpg lines 9-34).

### 3.6 EMPLOYEE_CONTACT (SYSEMP, with GLCNTL and MENUPRF, via SGM670)

The employee record that carries the e-mail address (EMPMAL). SGM670 reads
the company number from GLCNTL, maps the signed-on profile to a staff number
through MENUPRF and chains SYSEMP by (company, staff); a non-blank e-mail
address makes it answer 'Y', which is what makes the "Additional Feature --
Receive Report In PDF Format Through E-mail Attachment" area appear
(SGM670.rpg lines 7-39; SFC712.RPG lines 98-104). SYSEMP's layout is
"Unable to determine from source code." (no DDS staged).

### 3.7 SYSTEM_OPTION (OPTIONS via MENU16)

Option **8228** holds the job-queue name used for the submission; MENU16
chains OPTIONS by option number and returns the option's description,
status, numeric value, edit flag and alphanumeric value -- the controller
uses only the alphanumeric value. When the option row is absent MENU16
leaves the fields untouched and the controller would submit with a blank
job queue (SFC712CL.CLP lines 53-58; MENU16.rpg lines 1-10).

### 3.8 YEAR_RANGE_OPTION (OPTIONX via DAT506)

Options 9911 and 9912 hold the lowest and highest year a date may use.
DAT506 compares the requested month's year with them and, on failure,
returns 'Y' plus a 34-character message ("Year MUST be within <from> and
<to>.") that this module lets it write directly into the screen's error line
(DAT506.rpg lines 20-64, 71; SFC712.RPG lines 199-207).

### 3.9 REPORT_JOB_REQUEST (logical)

The request the controller submits: internal user number converted to 6
characters, Id From and Id To converted to 3 characters each, the month as
6 characters and the 1-character additional-feature flag. There is no
staged work file and no persistent request record -- the parameter list is
the whole contract with SFC711JQ, whose consumption of it is "Unable to
determine from source code." (SFC712CL.CLP lines 60-67).

## 4. Relationship Descriptions

- SCHOOL_USER owns USER_LICENSEE_AUTHORITY rows; the panel derives the
  default identity range from them and refuses any entered identity that is
  not one of them (BR-05, BR-06, BR-07).
- LICENSEE_SATELLITE is referenced by USER_LICENSEE_AUTHORITY (an authority
  row is only meaningful for a real franchise identity) and is independently
  validated for both range endpoints; the panel's error "Licensee/Satellite
  Id not valid Id." is exactly the absence of this link.
- A REPORT_JOB_REQUEST is raised by exactly one SCHOOL_USER and spans one
  contiguous identity range within LICENSEE_SATELLITE; the range is validated
  only at its two endpoints, so identities between them are not individually
  related to the user by this module.
- EMPLOYEE_CONTACT gates an optional attribute of the request: without an
  e-mail address the PDF-by-e-mail flag can never be set from this screen.
- SYSTEM_OPTION supplies the destination queue and YEAR_RANGE_OPTION the
  legal month window for every request; MENU_CONTROL and SYSTEM_DATE supply
  presentation values only.

## 5. Key Design Notes

1. **The internal user number is the only identity that crosses the
   program boundary.** It is produced by the authority gate and then reused
   as the authority-table key twice (validating From and To) and as a
   parameter to the batch job -- nothing else about the person is passed on.
2. **Authority is modelled as a range of contiguous ids, not as a list.**
   The authority table is row-per-identity, but the panel collapses it into
   a first/last pair; that collapse is what makes the endpoint-only check
   possible (and is why mid-range entitlements are not verified here).
3. **No persistence at all.** Unlike the WRKDLC-based report controllers in
   this system, this module has no work file, no member allocation and no
   cleanup step; the request exists only as parameters (SFC712CL.CLP has no
   MBRGET/ADDMBR/OVRDBF/ZAPMBR call).
4. **Configuration is data, not code:** OPTIONS 8228 (job queue) and OPTIONX
   9911/9912 (year window) decide where the job goes and which months are
   legal, and both are read through service programs rather than directly.
5. **SFCMST and SFRUAL are shared franchise masters**, read by a large part
   of the SFC/Licensee-Satellite family; changes to their layouts ripple far
   beyond this module.

## 6. Known Gaps and Migration Notes

- **SFC711JQ is not staged**: the entities the listing itself reads (the
  monthly detail data of each Licensee/Satellite) cannot be named, and the
  way REPORT_JOB_REQUEST is consumed -- including what the
  additional-feature flag does -- is "Unable to determine from source code."
- **No DDS for SFCMST, SFRUAL or SYSEMP**: only the fields this program
  touches (SFFRDS, SFULID, EMPMAL) are provable. A rebuild needs the real
  record descriptions.
- **Authority granularity**: if a rebuild keeps the range form, an explicit
  "all identities in the range must be authorised" rule should be added; the
  AS/400 version checks only the two endpoints.
- **SYSTEM_DATE's derived month is dead weight** in this module and should
  either be used again (to restore the future-month rule) or dropped
  together with message ERR,01.
- **Menu-control and option masters are single-record/shared resources**;
  the modern equivalent is application settings with validation and a
  documented fallback when an option is missing.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD generated from the staged sources of S675 (SFC712CL.CLP, SFC712.RPG, SFC712FM.DSPF) plus the staged sources of the called services (SGM580, SGM670, DAT508, SGM525, DAT506, MENU16). No images rendered. |
