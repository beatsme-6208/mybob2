# Licensee/Satellite Royalty % Enq

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Royalty % Enq (SFC659CL / SFC659)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC659CL_LicenseeSatellite_Royalty_Enq)
> **Physical Files:** SFCMST, SFCCSU, SGMCCUL1, MENUCTL (read); SFC659FM is a display file (not an entity); SGM551 is a program (not an entity)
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
| LICENSEE_SATELLITE | SFCMST (PF; DDS not staged) | 3-digit franchise id (CHAIN factor FID 3S0) | Existence check + 40-char name SFFRDS echoed on the panel |
| ROYALTY_COURSE_UNIT | SFCCSU (PF; DDS not staged) | External key (franchise id, course unit) set by RTRCDE KLIST | The listed rows: unit, royalty receive %, period, audit fields |
| COURSE_UNIT_MASTER | SGMCCUL1 (PF; DDS not staged) | Course unit code (CHAIN factor CUNIT 8A) | Existence check of a typed unit; echoed number SGUNUM and description SGUDSC |
| MENU_CONTROL | MENUCTL (PF; staged in _SUBPROGRAMS) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| ENQUIRY_SESSION | (no physical file -- screen fields FID + CUNIT + CMDKEY, SFC659FM subfile) | n/a | In-job enquiry state; CMDKEY is the exit code (KA/KG) |

Note: this module is completely read-only -- it writes no database records
and produces no print output. It is a screen-only enquiry.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_SATELLITE ||--o{ ROYALTY_COURSE_UNIT : "royalty rows per franchise -- key inferred from RTRCDE KLIST, DDS not staged"
    COURSE_UNIT_MASTER ||--o{ ROYALTY_COURSE_UNIT : "unit code carried per row -- inferred, unprovable from staged DDS"
    ENQUIRY_SESSION }o--|| LICENSEE_SATELLITE : "franchise id chained in SFCMST on every pass"
    ENQUIRY_SESSION }o--o| COURSE_UNIT_MASTER : "start-at course unit chained in SGMCCUL1"
    ENQUIRY_SESSION ||--o{ ROYALTY_COURSE_UNIT : "13-row subfile window loaded by SETLL and READE"
    MENU_CONTROL ||--o| ENQUIRY_SESSION : "caption lines shown on the panel"

    LICENSEE_SATELLITE {
        numeric FID "3-digit franchise id"
        string SFFRDS "40-char outlet name shown on panel"
    }

    ROYALTY_COURSE_UNIT {
        numeric FID "franchise id, first key part"
        string SFCCUN "8-char course unit code, second key part"
        numeric SFRYRP "royalty receive percentage 5Y2"
        numeric SFCUSD "period start date, stored YMD 8S0"
        numeric SFCUED "period end date, stored YMD 8S0"
        numeric SFCCID "creating user number 5Y0"
        numeric SFCCDT "creation date, stored YMD 8S0"
        numeric SFCUID "updating user number 5Y0"
        numeric SFCUDT "update date, stored YMD 8S0"
    }

    COURSE_UNIT_MASTER {
        string CUNIT "8-char course unit code, chain key"
        numeric SGUNUM "6-digit course unit number echoed on panel"
        string SGUDSC "40-char course unit description echoed on panel"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption, field CTLCTR"
        string CONTROL_LINE_2 "footer caption, field CTLSCR"
    }

    ENQUIRY_SESSION {
        numeric FID "franchise id input field"
        string CUNIT "start-at course unit input field"
        string CMDKEY "exit code, KA cancel or KG selected"
    }
```

## 3. Entity Definitions

### 3.1 LICENSEE_SATELLITE (SFCMST)

The franchise master: one row per licensee or satellite outlet, keyed by the
3-digit franchise id the user types. This module chains it read-only on
every panel pass (SFC659.RPG lines 46 and 85); a hit fills the name field
SFFRDS (40A) shown next to the ID. Full record layout and file key:
"Unable to determine from source code." (file not staged; the same file is
used by the sibling module SFC753).

### 3.2 ROYALTY_COURSE_UNIT (SFCCSU)

The royalty data: one row per franchise course unit carrying the royalty
receive percentage, the royalty period start/end dates and the row's
audit fields. This module proves its key only through the external key set
with `RTRCDE KLIST KFLD FID KFLD CUNIT` (SFC659.RPG lines 50-52), which
drives the SETLL (line 191) and the READEs (lines 211, 248) -- so the file
is positioned and extended on (franchise id, course unit). Field usage is
provable from the subfile load (lines 213-246): SFCCUN 8A, SFRYRP 5Y2,
SFCUSD/SFCUED/SFCCDT/SFCUDT 8S0 (YMD), SFCCID/SFCUID 5Y0. The rest of the
record layout: "Unable to determine from source code."

### 3.3 COURSE_UNIT_MASTER (SGMCCUL1)

The course unit master. Chained read-only on the 8-character unit code
(SFC659.RPG lines 97 and 185); a hit provides the 6-digit number SGUNUM
(echoed in the subfile header) and the 40-character description SGUDSC
(echoed under the header in pink). Record layout and key: "Unable to
determine from source code." (file not staged).

### 3.4 MENU_CONTROL (MENUCTL)

Record 1 supplies the header caption (CTLCTR, reverse image, row 1) and the
footer caption (CTLSCR, row 22) of the panel (SFC659.RPG lines 54-56; DSPF
REFFLD references). The chain result indicator (99) is never tested. Layout
maintenance happens outside this module.

### 3.5 ENQUIRY_SESSION (logical)

The in-job state of one run: the franchise id and start-at-course-unit
input fields, the 13-row subfile window, the exit command key (CMDKEY:
'KA' = cancelled, 'KG' = a row was selected) and the session indicators
(21/22 field errors, 50/51/55 subfile mechanics, 12 selection-permission
flag). Nothing is persisted: the session dies with the program, and the
controller discards its outcome (SFC659CL.CLP line 16).

## 4. Relationship Descriptions

- ENQUIRY_SESSION references exactly one LICENSEE_SATELLITE: the franchise
  id is chained in SFCMST on every panel pass until it exists.
- ENQUIRY_SESSION optionally references one COURSE_UNIT_MASTER: a non-blank
  start-at-course-unit is chained in SGMCCUL1 on every pass and again at
  each search re-run (NEWOPT).
- The subfile window is a bounded view over ROYALTY_COURSE_UNIT: SETLL
  positions at the (franchise, unit) key and READE extends in file-key
  order until 13 rows are loaded or the file is exhausted. The window is
  not franchise-bounded in the code: no row is re-tested against the
  franchise id (BR wiki, Known Gaps 9).
- LICENSEE_SATELLITE to ROYALTY_COURSE_UNIT (one outlet has many royalty
  rows) is inferred from the key structure; it cannot be proven from staged
  DDS because neither file's layout is staged.
- MENU_CONTROL only decorates the panel.

## 5. Key Design Notes

1. The module is a pure reader: 4 input files, zero writes, no print output;
   the only "artifact" of a run is the exit command key, which the
   controller discards.
2. The (franchise, unit) external key is the module's data contract with
   SFCCSU: it is what makes the Start-at-Course-Unit field a start position
   for the 13-row window.
3. Dates cross a format boundary: SFCCSU stores 8-digit YMD values; the
   panel shows day/month/year via four per-row calls to DAT507 (YMD to DMY).
4. The selection path (X column, 'KG' exit code) is built into the model but
   dormant on the menu path: the selection-permission flag (indicator 12) is
   forced ON at start-up when the controller's default franchise 999 is
   received, hiding the hint and gating the selection test (BR wiki BR-09/
   BR-14).

## 6. Known Gaps and Migration Notes

- SFCCSU, SFCMST and SGMCCUL1 are not staged: full record layouts, physical
  keys and any fields beyond those this program proves are "Unable to
  determine from source code." Rebuild requirements must recover these from
  the live system.
- SGM551 (the F3 course unit search) is not staged: its screen and
  selection behaviour are "Unable to determine from source code."; only the
  call convention (number in, code in/out, blank = cancel) is documented,
  from 20+ sibling programs.
- The 13-row window is not franchise-bounded in the code, and the first
  screen is pre-loaded from the top of SFCCSU (BR wiki BR-16, Known Gaps
  9); a migration should make the window explicitly franchise-scoped.
- The dormant selection path ('KG' exit, X column) either needs to be wired
  to a caller that uses it or removed, so the model matches observable
  behaviour.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-21 | Initial Business View ERD from staged sources (SFC659CL.CLP 16 lines, SFC659.RPG 264 lines, SFC659FM.DSPF 110 lines). |
