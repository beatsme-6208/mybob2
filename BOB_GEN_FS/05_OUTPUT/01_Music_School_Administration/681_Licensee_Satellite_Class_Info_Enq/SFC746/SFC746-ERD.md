# Licensee/Satellite Class Info Enq

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Class Info Enq (SFC746CL / SFC746)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC746CL_LicenseeSatellite_Class_Info_Enq)
> **Physical Files:** SFCMST, SFRCLS, STCMST, ECMMBR, MENUCTL (all read-only); SGM580 reads MENUPRF/SCHUSR/SCHUAL/SCHPAL on the controller's behalf; SFC746FM is a display file (not an entity)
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
| FRANCHISE_OUTLET | SFCMST (PF; DDS not staged) | 3-digit franchise id (CHAIN factor FID 3S0) | Existence check + franchise name SFFRDS shown on the panel |
| FRANCHISE_CLASS | SFRCLS (PF; DDS not staged) | SETLL key starts at class number (CLS# 8S0) | The listed rows: sequential read from the Class# start, filtered, paged to the subfile |
| TEACHER | STCMST (PF; DDS not staged) | Teacher number (CHAIN factor SFCTCH 5S0) | Name for rows with teacher type '1' (STFNAM/STLNAM/STONAM) |
| COMMON_MEMBER | ECMMBR (PF; DDS not staged) | Member id (CHAIN factor SFCGME 9S0) | Name for rows with teacher type other than '1' (EMBNAM) |
| CLASS_STATUS_TABLE | SZSTSF (value table via TBLF03/TBLF04) | Status code 1A | Domain check of the Class Sts option; question mark and blank mean all |
| MENU_CONTROL | MENUCTL (PF) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| USER_AUTHORIZATION | MENUPRF + SCHUSR + SCHUAL + SCHPAL (read inside SGM580) | User profile / user no / program name | Entry gate: SCH user, min level 1, program SFC746 |
| CLASS_DETAIL_VIEW | (no physical file -- SFC747 called with INNUMB + SFCCL#) | n/a | The `I` selection target; SFC747 not staged |
| CLASS_SELECTION | (no physical file -- return parameters FID + SCHSTR + CLASS#) | n/a | The `X` selection returned to the caller |

Note: this module is completely read-only -- it writes no database records.
The class detail view is produced by SFC747, whose data access is not
staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE_OUTLET ||--o{ FRANCHISE_CLASS : "outlet owns class rows by franchise id SFCLID"
    FRANCHISE_CLASS }o--o| TEACHER : "teacher number SFCTCH when teacher type is 1"
    FRANCHISE_CLASS }o--o| COMMON_MEMBER : "group member id SFCGME when teacher type is not 1"
    FRANCHISE_CLASS }o--o| CLASS_STATUS_TABLE : "status code SFCSTS; option validated in SZSTSF"
    CLASS_DETAIL_VIEW }o--|| FRANCHISE_CLASS : "I selection passes class number SFCCL#"
    CLASS_SELECTION }o--|| FRANCHISE_CLASS : "X selection returns id location class number"
    USER_AUTHORIZATION ||--o| CLASS_DETAIL_VIEW : "SGM580 gate must return OK"
    MENU_CONTROL ||--o| CLASS_DETAIL_VIEW : "caption lines shown on the panel"

    FRANCHISE_OUTLET {
        numeric FRANCHISE_ID "3-digit franchise id, SFCLID"
        string FRANCHISE_NAME "35-char name SFFRDS echoed on panel"
    }

    FRANCHISE_CLASS {
        numeric CLASS_NUMBER "8-digit class number SFCCL#, SETLL key"
        numeric FRANCHISE_ID "3-digit SFCLID, filter F1"
        numeric LOCATION "3-digit SFCLOC shown in red"
        string COURSE_CODE "8-char SFCRSE, filter F5"
        numeric TEACHER_NUMBER "5-digit SFCTCH, filter F3"
        string TEACHER_TYPE "1A SFCTTY, 1 means individual teacher"
        numeric GROUP_MEMBER_ID "9-digit SFCGME hidden"
        string CLASS_STATUS "1A SFCSTS, filter F4"
        numeric START_DATE "8-digit YMD SFCCSD, shown as DMY"
        numeric END_DATE "8-digit YMD SFCCED, shown as DMY"
        numeric START_TIME "4-digit SFCSTI"
        string DAY "1A SFCDAY"
    }

    TEACHER {
        numeric TEACHER_NUMBER "key, SFCTCH"
        string NAME_FIRST "STFNAM"
        string NAME_LAST "STLNAM"
        string NAME_OTHER "STONAM"
    }

    COMMON_MEMBER {
        numeric MEMBER_ID "key, SFCGME"
        string MEMBER_NAME "EMBNAM"
    }

    CLASS_STATUS_TABLE {
        string CODE "1A status code"
        string VALID_YN "TBLF04 answer, must be Y"
        string DESCRIPTION "TBLDSC 35, fetched but unused"
    }

    USER_AUTHORIZATION {
        string USER_PROFILE "signed-on profile from RTVUSRPRF"
        numeric USRSCH "internal JDA user number"
        numeric USRLVL "access level from SCHUAL and SCHPAL"
        string CANCOD "OK or other"
    }

    CLASS_DETAIL_VIEW {
        numeric INNUMB "panel parameter, 999 from the staged menu path"
        numeric CLASS_NUMBER "selected SFCCL#"
    }

    CLASS_SELECTION {
        numeric FID "returned, from SFCLID"
        numeric SCHSTR "returned, from SFCLOC"
        numeric CLASS_NO "returned, from SFCCL#"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption CTLCTR"
        string CONTROL_LINE_2 "footer caption CTLSCR"
    }
```

## 3. Entity Definitions

### 3.1 FRANCHISE_OUTLET (SFCMST)

The franchise master: one row per licensee or satellite outlet, keyed by the
3-digit id the user types. This module chains it read-only on every panel
pass when FID is not zero (SFC746.RPG line 102); a hit fills the name field
SFFRDS (35A) echoed as FNAME on the panel. The full record layout and file
key/DDS are "Unable to determine from source code." (file not staged; the
same file is used across the SFC franchise family, e.g. SFC742/SFC753).

### 3.2 FRANCHISE_CLASS (SFRCLS)

The franchise class file: one row per licensee/satellite class. This module
is its main consumer here: SETLL at the Class# start (line 236), then
sequential READ until end-of-file (line 252), keeping rows that pass the
FID / WTCH# / WCLSTS / CRSCDE filters (lines 255-278; the former SFCLOC
school filter is commented out). The fields referenced by the code are:
SFCCL#, SFCLID, SFCLOC, SFCRSE, SFCTCH, SFCTTY, SFCGME, SFCSTS, SFCCSD,
SFCCED, SFCSTI, SFCDAY plus the hidden subfile fields SFCCS#, SFCCDT,
SFCETI. The program header notes SFRCLS gained new fields on 04/02/2015
("Recompile due to SFRCLS") and 19/05/2016 ("Add fields in SFRCLS"). The
physical file key beyond the class-number start and the remaining layout:
"Unable to determine from source code." (DDS not staged).

### 3.3 TEACHER (STCMST)

The teacher master. Rows with teacher type SFCTTY = '1' name an individual
teacher: SFCTCH (5-digit teacher number) is chained as the key (line 299).
The name fields referenced are STFNAM, STLNAM and STONAM; on a miss the
program builds a fallback name from these fields of an unloaded record
(quirk, SFC746.RPG lines 300-303). Full layout: "Unable to determine from
source code."

### 3.4 COMMON_MEMBER (ECMMBR)

The common membership master. Rows with teacher type other than '1' name a
group: SFCGME (9-digit) is chained as the key (line 305) and the member name
EMBNAM is displayed (line 306). Full layout: "Unable to determine from
source code."

### 3.5 CLASS_STATUS_TABLE (SZSTSF)

A value table accessed through the family table utilities: TBLF03 (line 128)
converts the `?` marker to blank, and TBLF04 (line 137) validates a typed
code, answering in TBLYN (must be 'Y', else ERR,7) with a 35-character
description TBLDSC that the program fetches but never uses. The table's own
storage: "Unable to determine from source code." (utility internals).

### 3.6 MENU_CONTROL (MENUCTL)

Record 1 supplies the CTLCTR/CTLSCR caption lines for the panel (SFC746.RPG
lines 60-62; DSPF REFFLD references at lines 57 and 132). The file is opened
with the UC constrained keyword and closed right after the chain. Layout
maintenance happens outside this module.

### 3.7 USER_AUTHORIZATION (MENUPRF/SCHUSR/SCHUAL/SCHPAL via SGM580)

The controller's gate: SGM580 resolves the signed-on profile in MENUPRF to
the internal JDA user number, reads SCHUSR/SCHUAL for the user's access
level and SCHPAL for the program access level of 'SFC746', and answers with
cancel code 'OK'/other. The four files are read inside SGM580 (staged),
never by this module directly.

### 3.8 CLASS_DETAIL_VIEW (logical)

The `I` selection: on Enter, each row marked I triggers CALL SFC747 with
the panel's INNUMB parameter and the row's class number SFCCL# (lines
201-203). There is no persistent request record -- the call is synchronous
in the user's job. SFC747 is not staged: its entities and behaviour are
"Unable to determine from source code."

### 3.9 CLASS_SELECTION (logical)

The `X` selection (select mode only): the selected row's SFCLID, SFCLOC and
SFCCL# are moved into the entry parameters FID, SCHSTR and CLASS# (lines
210-212) and the program returns immediately, handing the three values to
the caller. Nothing is stored.

## 4. Relationship Descriptions

- FRANCHISE_OUTLET to FRANCHISE_CLASS is 1-to-many: each class row carries
  the franchise id SFCLID, and the Franchise ID filter compares SFCLID to
  the option (SFC746.RPG lines 255-256). Provable from code, not from
  staged DDS.
- FRANCHISE_CLASS to TEACHER and to COMMON_MEMBER is a conditional 1-to-at-
  most-1 per row, switched by teacher type SFCTTY: '1' chains STCMST by
  SFCTCH, otherwise ECMMBR by SFCGME (lines 297-307). Both are optional
  lookups: a chain miss degrades the name, not the row.
- CLASS_STATUS_TABLE constrains the Class Sts OPTION (validated before
  listing, lines 125-147); the row's own status SFCSTS is only filtered
  (line 271) -- rows with a status absent from the table would still be
  listed (the table is not re-checked per row).
- CLASS_DETAIL_VIEW references exactly one FRANCHISE_CLASS (the class number
  of the marked row); CLASS_SELECTION likewise references one FRANCHISE_
  CLASS and returns it.
- USER_AUTHORIZATION precedes anything: without cancel code 'OK' from
  SGM580 the panel is never shown. MENU_CONTROL only decorates the panel.

## 5. Key Design Notes

1. The module is a pure reader: 5 input files, zero writes; the subfile is
   the only durable-looking artifact and it dies with the session.
2. The two name lookups (teacher vs group) are a discriminated-union
   pattern on SFCTTY with no integrity guarantee -- both chain misses are
   silently degraded.
3. The status domain is enforced on the OPTION only, not on the data: SZSTSF
   validates what the user may request, not what SFRCLS actually contains.
4. The `X` return path reuses the entry parameters as outputs (classic OPM
   pick-list pattern); it only exists in select mode, which as staged is
   never reached correctly from the menu (BR-12 of the wiki).

## 6. Known Gaps and Migration Notes

- SFCMST, SFRCLS, STCMST, ECMMBR, MENUCTL DDS and SFC747 are not staged:
  entity attributes beyond the referenced fields, full keys and the detail
  view are "Unable to determine from source code." Rebuild requirements must
  recover these from the live system.
- The parameter mismatch between the staged CLP (3 params) and RPG (5
  params) means the menu path currently runs in select mode with an
  unmatchable franchise filter -- the FRANCHISE_CLASS listing is effectively
  empty from the menu until reconciled.
- The loader has no page-cap row counter (SCRNSZ = 14 vs 13-row subfile;
  GOTO bypasses the DO counter): FRANCHISE_CLASS loads are bounded only by
  end-of-file (latent subfile-full condition, see BR-14 of the wiki).

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC746CL.CLP 33 lines, SFC746.RPG 342 lines, SFC746FM.DSPF 140 lines). |
