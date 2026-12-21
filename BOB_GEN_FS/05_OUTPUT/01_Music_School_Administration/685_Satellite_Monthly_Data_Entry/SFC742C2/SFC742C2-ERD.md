# Satellite Monthly Data Entry

## Entity Relationship Diagram (Business View)

> **Module:** Satellite Monthly Data Entry (SFC742C2 / SFC742)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC742C2_Satellite_Monthly_Data_Entry)
> **Physical Files:** SFRCLS, SFRDTL (via SFRDTLL1), SFRUAL, SFCMST, SFCSTR, SGMCCU (via SGMCCUL1), STCMST, ECMMBR, MENUCTL; SFC742FM is a display file (not an entity)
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
| USER | MENUPRF (read by SGM580, not by SFC742) | AS/400 profile | Supplies the internal user number passed in as INNUMB |
| USER_FRANCHISE_AUTHORITY | SFRUAL | Internal user no + franchise id | Row gate: a class row is listed only when its franchise is authorised for this user |
| FRANCHISE | SFCMST | Franchise id | Validates the Franchise ID field; supplies its description |
| FRANCHISE_SCHOOL | SFCSTR | Franchise id + store no | Validates the (franchise, store) pair; description read into an unused field |
| FRANCHISE_CLASS | SFRCLS | Class number | The list itself -- franchise, store, course unit, day, schedule dates, start time, teacher reference, status; this module only ever sees rows with store 1 (Satellite) |
| MONTHLY_CLASS_COUNT | SFRDTLL1 (logical; physical presumed SFRDTL by the family naming convention -- neither DDS is staged) | Class no + month YYYYMM | Counted per row to fill the ClsCurr column; the record this module asks SFC741 to create |
| COURSE_UNIT | SGMCCU (logical SGMCCUL1) | 8-character short name | Validates the CrseUnitCode search field |
| TEACHER | STCMST | Teacher no | Teacher name when the class teacher type is '1' |
| WEB_MEMBER | ECMMBR | Membership no | Name shown as teacher for every other class teacher type |
| MENU_CONTROL | MENUCTL (record 1) | Control record no | Screen header/footer caption text |
| CLASS_COUNT_ADD_REQUEST | (no physical file -- parameter pair handed to SFC741) | n/a | One request per X-marked row: internal user no + class no |
| NEW_CLASS_ADD_REQUEST | (no physical file -- parameter pair handed to SFC738) | n/a | One request per F9 press: internal user no + class no from the screen |

Note: this module **writes no business file at all**. Every file it opens is
input-only. The two write paths are the calls to SFC741 and SFC738, whose
sources are not staged.

Note on entity naming: the class entity is named FRANCHISE_CLASS (business
term) because the physical file SFRCLS holds classes of both stores -- the
licensee menu S673 (store 100) and this satellite menu S685 (store 1) filter
the same file by the store constant their controller passes. The twin
document (S673) names its scoped view LICENSEE_CLASS.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_FRANCHISE_AUTHORITY : "authorised franchise rows"
    FRANCHISE ||--o{ USER_FRANCHISE_AUTHORITY : "franchises a user may work with"
    USER ||--o{ CLASS_COUNT_ADD_REQUEST : "records counts for classes"
    USER ||--o{ NEW_CLASS_ADD_REQUEST : "adds a class by number on F9"
    FRANCHISE ||--o{ FRANCHISE_CLASS : "classes belong to a franchise"
    FRANCHISE_SCHOOL ||--o{ FRANCHISE_CLASS : "class runs at a franchise school"
    COURSE_UNIT ||--o{ FRANCHISE_CLASS : "class teaches one course unit"
    TEACHER ||--o{ FRANCHISE_CLASS : "teacher when class teacher type is 1"
    WEB_MEMBER ||--o{ FRANCHISE_CLASS : "name when class teacher type is other"
    FRANCHISE_CLASS ||--o{ MONTHLY_CLASS_COUNT : "one count record per class and month"
    FRANCHISE_CLASS ||--o| CLASS_COUNT_ADD_REQUEST : "class marked X is handed to SFC741"
    FRANCHISE_CLASS ||--o| NEW_CLASS_ADD_REQUEST : "typed class number handed to SFC738"
    MENU_CONTROL ||--o| CLASS_COUNT_ADD_REQUEST : "caption lines shown on the list panel"

    USER {
        string PROFILE "signed-on user profile"
        numeric INNUMB "internal user number passed to SFC742"
    }

    USER_FRANCHISE_AUTHORITY {
        numeric INNUMB "internal user number"
        numeric SFCLID "franchise id"
    }

    FRANCHISE {
        numeric FID "franchise id"
        string SFFRDS "franchise description"
    }

    FRANCHISE_SCHOOL {
        numeric FID "franchise id"
        numeric STRNUM "store or school number"
        string SFLOCD "school description"
    }

    FRANCHISE_CLASS {
        numeric CLASSNO "class number"
        numeric SFCLID "franchise id"
        numeric SFCLOC "store or school number, 1 is Satellite here"
        string SFCRSE "course unit short name"
        string SFCDAY "day code"
        numeric SFCCSD "class start date"
        numeric SFCCED "class end date"
        numeric SFCSTI "class start time"
        string SFCSTS "class status"
        string SFCTTY "class teacher type"
        numeric SFCTCH "teacher number"
        numeric SFCGME "member number for non-teacher type"
    }

    MONTHLY_CLASS_COUNT {
        numeric CLASSNO "class number"
        numeric CURYM "month YYYYMM"
    }

    COURSE_UNIT {
        string SGUSNM "course unit short name, 8 characters"
        numeric SGUNUM "course unit number"
    }

    TEACHER {
        numeric TCHNO "teacher number"
        string STFNAM "first name"
        string STLNAM "second name part"
        string STONAM "third name part"
    }

    WEB_MEMBER {
        numeric EMBNUM "membership number"
        string EMBNAM "name"
    }

    MENU_CONTROL {
        string CTLCTR "header caption"
        string CTLSCR "footer caption"
    }

    CLASS_COUNT_ADD_REQUEST {
        numeric INNUMB "internal user number"
        numeric CLASSNO "class number of the marked row"
    }

    NEW_CLASS_ADD_REQUEST {
        numeric INNUMB "internal user number"
        numeric CLSNO "class number typed on the screen"
    }
```

## 3. Entity Definitions

### 3.1 USER (MENUPRF, via SGM580)

The signed-on profile is resolved by the authorization program SGM580 before
this panel is called; the internal user number it returns becomes the first
parameter of SFC742 (INNUMB, 5 digits). SFC742 never reads MENUPRF itself.

### 3.2 USER_FRANCHISE_AUTHORITY (SFRUAL)

Read with the key list KUAL1 = (INNUMB, class's franchise id SFCLID) for
every candidate class row (SFC742.RPG lines 226-228, 245-248). A miss is not
an error: the row is skipped silently, so a user cannot discover franchises
they are not registered for. The (user, franchise) key shape is corroborated
by the staged sibling programs SFC781 (KUAL1 = INNUMB + franchise id) and
SFC712, which use the same key lists against SFRUAL.

### 3.3 FRANCHISE (SFCMST)

Chained on the Franchise ID screen field when it is not zero (lines 111-121);
miss gives "Franchise ID not exits, please check !". On a hit SFFRDS is
displayed beside the field. Rows are later filtered by the same value (lines
258-261).

### 3.4 FRANCHISE_SCHOOL (SFCSTR)

Chained with KEYS1 = (franchise id, store) **only when both are non-zero**
(lines 126-133). For menu S685 the store is the constant **1 (Satellite)**
passed by the controller SFC742C2; the twin licensee menu S673 passes 100.
The retrieved description SFLOCD is moved into SCHNAM, which no screen field
displays (dead computation), and the same lookup is repeated in a
never-called subroutine GETFRC.

### 3.5 FRANCHISE_CLASS (SFRCLS)

The core entity and the source of the list. The program reads it
sequentially from a SETLL position (class number entered -> SETLL at that
number; otherwise *LOVAL) and applies six row filters: user authority,
status 'A', franchise, store (1 = Satellite for this module), course unit
code, and "class number not below the entered number". Its fields are
transmitted to the subfile through display-file fields that reuse the
identical names (see section 5, note 2).

### 3.6 MONTHLY_CLASS_COUNT (SFRDTLL1; presumed physical SFRDTL)

The record this module exists to have created. Its DDS is not staged: the
file this program opens is the logical `SFRDTLL1` (F-spec line 30), and the
physical behind it is assumed to be `SFRDTL` only because that is the naming
convention used by the family (compare SGMCCUL1 over SGMCCU, and SFC781
which opens SFRDTL directly). "Unable to determine from source code." for
the real record layout. It is **read, never written, here**: a
SETLL/READE loop over the logical SFRDTLL1 keyed (class number, YYYYMM of
the current system month) counts how many records the class already has this
month and the count is displayed as ClsCurr (lines 314-321). The create path
is SFC741 ("AddMonthlyClassCount" per the screen legend), not staged.

### 3.7 COURSE_UNIT (SGMCCU via SGMCCUL1)

SGMCCUL1 is the logical over the Course Unit Master keyed on **SGUSNM, the
8-character short name** (staged SGMCCUL1.LF: `K SGUSNM`). The CrseUnitCode
search field is chained there, so the operator enters a short name rather
than the 6-digit course unit number; class rows are then matched on their
SFCRSE value.

### 3.8 TEACHER (STCMST) and WEB_MEMBER (ECMMBR)

Class teacher type SFCTTY selects which entity supplies the displayed name.
Type '1' chains STCMST on SFCTCH and builds "first name + initial + initial"
(lines 300-306). Any other type chains ECMMBR on SFCGME and takes EMBNAM
(lines 307-310). Meaning of type values other than '1': "Unable to determine
from source code."

### 3.9 MENU_CONTROL (MENUCTL)

Opened, chained at record 1 and closed once at start-up; CTLCTR (header,
DSPF line 66) and CTLSCR (footer, line 122) are *referenced* fields, so the
display file itself points at the MENUCTL record layout.

### 3.10 CLASS_COUNT_ADD_REQUEST and NEW_CLASS_ADD_REQUEST (logical)

Not stored anywhere. Each is a two-parameter call: (INNUMB, class number) to
SFC741 for every X-marked row, in display order, and (INNUMB, ClassNumber
field) to SFC738 on F9. Both targets' file effects cannot be established
from the staged sources.

## 4. Relationship Descriptions

- USER and FRANCHISE are related many-to-many through
  USER_FRANCHISE_AUTHORITY; that relationship is the row-level security of
  this screen.
- FRANCHISE owns FRANCHISE_CLASS rows -- each class carries its franchise id
  in SFCLID -- and, together with the store number, must exist as a
  FRANCHISE_SCHOOL row.
- FRANCHISE_CLASS owns 0..n MONTHLY_CLASS_COUNT rows -- one per month in
  which classes were recorded. This screen shows that count; SFC741 creates
  the rows.
- COURSE_UNIT, TEACHER and WEB_MEMBER are lookups from a class row; a
  missing teacher or member row leaves the name blank (indicator 91/97 not
  checked on the member path, so a miss simply leaves the previous name in
  the buffer).
- CLASS_COUNT_ADD_REQUEST binds USER to the FRANCHISE_CLASS rows selected in
  one Enter pass; NEW_CLASS_ADD_REQUEST binds USER to a single typed class
  number.
- MENU_CONTROL supplies caption text only; it has no data relationship.

## 5. Key Design Notes

1. **Read-only by construction.** Every F-spec of a business file is `IF ...
   DISK` (input, full, program-described access). There is no output file,
   no print file and no work file in this program.
2. **Implicit subfile load.** The subfile fields SFCCL#, SFCLID, SFCLOC,
   SFCRSE, SFCDAY, SFCSTI, SFCSTS and the hidden SFCTTY, SFCTCH, SFCGME,
   SFCCSD, SFCCED, SFCCDT, SFCETI, SFCCS# carry exactly the names used in
   SFRCLS and no MOVE statement sets them; the READ of SFRCLS and the WRITE
   of SCRN2 share one storage area per field (the RPG shared-external-field-
   name mechanism). Only the screen-only fields are moved explicitly: SEL,
   SDATE, ENDDTE, TNAME, CURCNT. Corroboration: change note 190516 "TAYLH
   Add fields in SFRCLS" and the fact that the Day and Start Time columns are
   never moved.
3. **The month is not an entity attribute the user controls.** CURYM
   (YYYYMM) is derived from the system date once, at start-up, and is fixed
   for the life of the job.
4. **Store number is a constant of the caller, not of the data.** 1 =
   Satellite (this menu, controller SFC742C2), 100 = Licensee (S673,
   controller SFC742CL); the same program object and the same display file
   serve both. The store constant also drives the FRANCHISE_SCHOOL
   validation key (KEYS1 = franchise + store).
5. **Screen paging state (RRN, SAVRRN, SFSTRT, SCRCTR, indicator 55) is
   display state, not data**; it is deliberately excluded from the ERD.
6. **Shared display file, shared program.** The ERD is identical in content
   to the twin S673 document apart from the store constant noted in 5.4;
   there is no satellite-specific table or view anywhere in this module.

## 6. Known Gaps and Migration Notes

- **SFRCLS, SFRDTL, SFRUAL, SFCMST and SFCSTR DDS is not staged.** The key
  and field lists above are reconstructed from the field names this program
  (and its siblings) use; exact attributes and any additional columns are
  "Unable to determine from source code."
- SFRDTLL1's key order is inferred from the key list used against it
  (class number, month). If the real logical is keyed differently the count
  in BR-16 would behave differently -- "Unable to determine from source
  code."
- SFC741 and SFC738 own the create paths for MONTHLY_CLASS_COUNT and for the
  new class; a rebuild must recover their rules from the live system before
  this entity model can be treated as complete.
- There is no month dimension, no audit stamp and no "who recorded it"
  attribute visible from this module -- only the internal user number handed
  to SFC741. Whether SFC741 stores it is unknown.
- TEACHER versus WEB_MEMBER is a polymorphic reference encoded in SFCTTY
  with only one value ('1') documented in this program. A rebuild needs the
  real domain of SFCTTY before this can be modelled as two distinct
  relationships.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD for S685 generated from the staged sources (SFC742C2.CLP 33 lines, SFC742.RPG 361 lines, SFC742FM.DSPF 130 lines); ASCII only, no rendered images. Entity FRANCHISE_CLASS names the shared class master; this module's scope is the store-1 (Satellite) rows. |
