# Licensee/Satellite Class Count Details

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Class Count Details (SFC753CL / SFC753)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC753CL_LicenseeSatellite_Cls_Cnt_Details)
> **Physical Files:** SFCMST, SFRDTL, MENUCTL (read); SFC754RP (print override); SGM580 reads MENUPRF/SCHUSR/SCHUAL/SCHPAL on the controller's behalf; SFC753FM is a display file (not an entity)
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
| LICENSEE_SATELLITE | SFCMST (PF; DDS not staged) | 3-digit outlet id (CHAIN factor FID 3S0) | Existence check + outlet name SFFRDS shown on the panel |
| MONTHLY_CLASS_DATA | SFRDTL (PF; DDS not staged) | Key begins with year-month YYYYMM (CHAIN factor RYYMM 6S0) | Data-existence guard for the requested month |
| MENU_CONTROL | MENUCTL (PF) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| USER_AUTHORIZATION | MENUPRF + SCHUSR + SCHUAL + SCHPAL (read inside SGM580) | User profile / user no / program name | Entry gate: SCH user, min level 1, program SFC753 |
| REPORT_REQUEST | (no physical file -- parameters FID + RYYMM + RTYPE handed to SFC754) | n/a | The one accepted run |
| REPORT_PRINT_OUTPUT | SFC754RP (PRTF; DDS not staged) | n/a | 180-column, 12-CPI, unbounded-page print stream (OVRPRTF) |

Note: this module is completely read-only -- it writes no database records. The
class-count listing itself is produced by SFC754, whose data access is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_SATELLITE ||--o{ MONTHLY_CLASS_DATA : "monthly rows per outlet -- inferred, unprovable from staged DDS"
    REPORT_REQUEST }o--|| LICENSEE_SATELLITE : "id chained in SFCMST before accept"
    REPORT_REQUEST }o--|| MONTHLY_CLASS_DATA : "year-month existence CHAIN in SFRDTL"
    USER_AUTHORIZATION ||--o| REPORT_REQUEST : "SGM580 gate must return OK"
    MENU_CONTROL ||--o| REPORT_REQUEST : "caption lines shown on the panel"
    REPORT_REQUEST ||--o| REPORT_PRINT_OUTPUT : "SFC754 prints via SFC754RP"

    LICENSEE_SATELLITE {
        numeric FID "3-digit licensee or satellite id"
        string SFFRDS "40-char outlet name shown on panel"
    }

    MONTHLY_CLASS_DATA {
        numeric YYMM "year-month, leading key part"
        string UNKNOWN "remaining fields -- DDS not staged"
    }

    USER_AUTHORIZATION {
        string USER_PROFILE "signed-on profile from RTVUSRPRF"
        numeric USRSCH "internal JDA user number"
        numeric USRLVL "access level from SCHUAL and SCHPAL"
        string CANCOD "OK or NO"
    }

    REPORT_REQUEST {
        numeric FID "outlet id"
        numeric RYYMM "processing year-month YYYYMM"
        string RTYPE "A P V or blank meaning all"
    }

    REPORT_PRINT_OUTPUT {
        numeric WIDTH "180 columns"
        numeric CPI "12"
        string PAGESIZE "no fixed page length"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption"
        string CONTROL_LINE_2 "footer caption"
    }
```

## 3. Entity Definitions

### 3.1 LICENSEE_SATELLITE (SFCMST)

The franchise master: one row per licensee or satellite outlet, keyed by the
3-digit id the user types. This module chains it read-only (SFC753.RPG lines 32
and 84); a hit fills the name field SFFRDS (40A) shown in pink on the panel. The
full record layout and file key/DDS are "Unable to determine from source code."
(file not staged; the same file is used by sibling modules SFC703/SFC712/SFC752/
SFC809).

### 3.2 MONTHLY_CLASS_DATA (SFRDTL)

Monthly licensee/satellite data: rows are generated for a processing month by
the sibling module S672/SFC752 (which SETLL/READEs this file by YYMM) and
processed by S674/SFC707 (via logical SFRDTLL2). This module CHAINs it with the
6-digit year/month as the whole CHAIN key (line 102), proving the physical/
logical key begins with YYYYMM. Record layout and remaining key parts:
"Unable to determine from source code."

### 3.3 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the panel (SFC753.RPG line 34;
DSPF REFFLD references). Layout maintenance happens outside this module.

### 3.4 USER_AUTHORIZATION (MENUPRF/SCHUSR/SCHUAL/SCHPAL via SGM580)

The controller's gate: SGM580 resolves the signed-on profile in MENUPRF to the
internal JDA user number, reads SCHUSR/SCHUAL for the user's access level and
SCHPAL for the program access level of 'SFC753', and answers with cancel code
'OK'/no. The four files are read inside SGM580 (staged), never by this module
directly.

### 3.5 REPORT_REQUEST (logical)

The parameter set handed to SFC754 on F7: outlet id (FID), processing year/month
(RYYMM) and report type (RTYPE: A/P/V/blank). There is no persistent request
record -- nothing survives the program.

### 3.6 REPORT_PRINT_OUTPUT (SFC754RP)

The print file used by SFC754; this module only overrides its attributes before
the call: PAGESIZE(*N 180) CPI(12) -- continuous 180-column lines at 12
characters-per-inch with no fixed page length (SFC753CL.CLP line 29). The DDS:
"Unable to determine from source code."

## 4. Relationship Descriptions

- LICENSEE_SATELLITE to MONTHLY_CLASS_DATA is an INFERRED 1-to-many (monthly
  data rows belong to an outlet). It cannot be proven from staged DDS because
  neither file's layout is staged; the panel validates the two independently
  (id in SFCMST, month in SFRDTL).
- A REPORT_REQUEST references exactly one LICENSEE_SATELLITE (validated id) and
  exactly one MONTHLY_CLASS_DATA month key (validated existence), and on accept
  produces one REPORT_PRINT_OUTPUT stream through SFC754.
- USER_AUTHORIZATION precedes any REPORT_REQUEST: without cancel code 'OK' from
  SGM580 the panel is never shown.
- MENU_CONTROL only decorates the panel.

## 5. Key Design Notes

1. The module is a pure reader: 3 input files, zero writes; all durability lives
   in the printed spool.
2. Existence checks are decoupled: outlet-exists and month-has-data are separate
   probes; the combination "this outlet has rows in this month" is only tested
   (if at all) inside SFC754 -- "Unable to determine from source code."
3. The print contract is attribute-level only (180 columns / 12 CPI override);
   the record layout of the listing belongs to the unstaged SFC754RP.

## 6. Known Gaps and Migration Notes

- SFC754, SFC754RP, SFCMST, SFRDTL are not staged: entity attributes, full keys
  and the class-count semantics of A/P/V are "Unable to determine from source
  code." Rebuild requirements must recover these from the live system.
- The two independent existence checks leave a small false-confidence window:
  a valid outlet + a month with data for OTHER outlets still dispatches the
  print (per-outlet emptiness is decided downstream).
- The dead user-number hand-off (SGM580 -> &INNBR -> INNUMB) hints at an early
  design that filtered per user; no such filter exists in the staged code.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC753CL.CLP 32 lines, SFC753.RPG 128 lines, SFC753FM.DSPF 71 lines). |
