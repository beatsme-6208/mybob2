# Licensee Class Maintenance

## Entity Relationship Diagram (Business View)

> **Module:** Licensee Class Maintenance (SFC739CL / SFC739)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SFRCLS (Licensee Class Master), SFRUAL (Licensee User Access List), MENUCTL (Menu Control) -- SFC739FM is the display file, not an entity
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
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number drives every licensee-access check |
| LICENSEE_CLASS | SFRCLS | Class number (8-digit numeric; see section 6) | The licensee/satellite class being found, verified and opened; read-only in this program |
| LICENSEE_USER_ACCESS | SFRUAL | Internal user number + licensee ID (composite key used for lookup) | The licensee-scoping entitlement list: which user may access which licensee's classes |
| MENU_CONTROL | MENUCTL | Record key 1 (chain in this program) | Shared control record read once at start; its two control lines fill the screen header and description lines |
| CLASS_DETAIL | Unable to determine from source code (referenced only through a commented-out logical file) | Unable to determine from source code | Per-date class detail records; the retired void check scanned them for processed entries; no active code here reads them |

Note: this module writes no data file. Both update routes (add, change) are
delegated to helper programs whose sources are not staged, so the write side
of LICENSEE_CLASS is not observable from this module.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ LICENSEE_USER_ACCESS : "entitled per licensee"
    LICENSEE_USER_ACCESS }o--o{ LICENSEE_CLASS : "same licensee id links user to class"
    LICENSEE_CLASS ||--o{ CLASS_DETAIL : "class has detail records -- detail read only by retired void check"
    USER ||--o| MENU_CONTROL : "control record read once at entry"

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
        numeric USER_LEVEL
        numeric SCHOOL_NO
    }

    LICENSEE_CLASS {
        numeric CLASS_NUMBER PK
        numeric LICENSEE_ID
        string STATUS
    }

    LICENSEE_USER_ACCESS {
        numeric INTERNAL_USER_NO
        numeric LICENSEE_ID
    }

    MENU_CONTROL {
        numeric RECORD_KEY PK
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    CLASS_DETAIL {
        string RECORD_LAYOUT
    }
```

Notes on the attributes shown: LICENSEE_CLASS and LICENSEE_USER_ACCESS
layouts are not staged; the attributes listed are exactly the elements this
module and its staged search helper demonstrably use (class number, owning
licensee, status; internal number and licensee). CLASS_DETAIL carries a
single placeholder attribute because neither its file nor its layout is
staged -- no field names are claimed (see section 6).

## 3. Entity Definitions

### 3.1 USER (resolved by SGM580; no physical file in this module)

The signed-in AS/400 user. Resolved at entry by the access check SGM580
(user group 'SCH', minimum access level 1, program name 'SFC739'), which
returns the internal user number that every licensee-access lookup in this
module is keyed on.

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (read by the controller) |
| INTERNAL_USER_NO | numeric 5 0 | Internal user number returned by the access check; passed into the entry program and used as the first key half of every licensee-access lookup |
| USER_LEVEL | numeric 1 0 | User access level returned by the access check (not used further by this module) |
| SCHOOL_NO | numeric 3 0 | School number returned by the access check (not used further by this module) |

### 3.2 LICENSEE_CLASS (SFRCLS)

The Licensee Class Master: one record per licensee/satellite class. Read by
this program (chain by class number) and by the staged search helper
(SFC746), which lists and selects from it. Its file definition is not
staged; the fields below are those demonstrably used by the staged programs
(SFC739 and SFC746).

| Field | Type | Business meaning |
|---|---|---|
| CLASS_NUMBER (SFCCL#) | numeric 8 0 | Class number -- the key this module chains on and the helper returns from a selection |
| LICENSEE_ID (SFCLID) | numeric | Owning licensee identifier -- second key half of the licensee-access lookup |
| STATUS (SFCSTS) | char 1 | Class status; 'A' = active (only active classes may be opened), 'V' = being voided (locked out); other statuses exist -- full set Unable to determine from source code |
| (class detail fields, e.g. course code, location, start/end dates, teacher) | as used by SFC746 | Present on the record (the search helper displays and filters on them) but not defined in staged DDS; this program does not reference them |

### 3.3 LICENSEE_USER_ACCESS (SFRUAL)

The Licensee User Access List: which internal user numbers are entitled to
which licensee's data. Used across the whole SFC (licensee/satellite)
program family -- this module reads it as the per-class licensee gate
(chained with internal user number + owning licensee of the just-read
class). Its file definition is not staged.

| Field | Type | Business meaning |
|---|---|---|
| INTERNAL_USER_NO | numeric 5 0 | Internal user number (from the entry access check) -- first key half |
| LICENSEE_ID (SFCLID) | numeric | Licensee the entitlement belongs to -- second key half; matched against the class's owning licensee |
| (other fields) | Unable to determine from source code | Sibling programs read further keys against this file (e.g. a second key list); not visible from this module |

### 3.4 MENU_CONTROL (MENUCTL)

Shared menu control file, chained at program start under key 1; the two
same-named control fields (CTLCTR, CTLSCR) merge with the display file and
fill the screen's module line (row 1) and screen description line (row 21).
Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| RECORD_KEY | numeric | Chain key used by this program (1) |
| CONTROL_LINE_1 (CTLCTR) | char 40 | Module/control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Screen description line (row 21, underlined) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.5 CLASS_DETAIL (physical file Unable to determine from source code)

Per-date class detail records. The only trace in this module is the
commented-out void block, which scanned detail records for this class
through a logical file (shown in the commented file specification as
"*FRDTLL1"; the leading character of the original name was replaced by the
comment marker) looking for detail status 'P' (processed). No active code
reads or writes this entity. Its name and layout are Unable to determine
from source code; the single diagram attribute RECORD_LAYOUT is a
placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- LICENSEE_USER_ACCESS | One-to-many | Each user (by internal number) has zero, one or many entitlement rows, one per authorised licensee |
| LICENSEE_USER_ACCESS -- LICENSEE_CLASS | Many-to-many (via licensee ID) | A class is reachable by exactly those users holding an entitlement row for the class's owning licensee; enforced by a chained lookup of internal number + licensee of the just-read class |
| LICENSEE_CLASS -- CLASS_DETAIL | One-to-many (retired) | Detail records exist per class (keyed by class number and date in the retired check); only the commented-out void block consulted them |
| USER -- MENU_CONTROL | One-to-one (at entry) | The shared control record is read once when the program starts and populates the two screen control lines |

## 5. Key Design Notes

1. **Read-only dispatcher.** This module performs no WRITE, UPDATE or
   DELETE on any file. It chains LICENSEE_CLASS twice (search path, typed
   path) and LICENSEE_USER_ACCESS once per class read, and delegates every
   update to the unstaged add/change helpers.
2. **The licensee gate is a two-key existence check.** Access is decided by
   a successful chain of (internal user number, class licensee ID) into
   LICENSEE_USER_ACCESS immediately after the class record is read -- so
   the check always uses the licensee of the actual class record, not a
   user-entered value.
3. **Status is the second gate.** After entitlement, status 'V' is refused
   with a dedicated message and any non-'A' status is refused separately
   (29/12/2016 split of an earlier single check, whose older form is still
   visible commented out).
4. **No licence/school filtering via the school number.** The school number
   returned by the entry access check is not used; scoping is done purely
   through the licensee user access list (unlike some sibling modules that
   filter by authorised schools).
5. **No referential integrity anywhere.** All links are application-level
   chained lookups; nothing on the database enforces the user-licensee or
   class-licensee links.

## 6. Known Gaps and Migration Notes

- **SFRCLS definition not staged.** The Licensee Class Master layout comes
  from usage evidence only (this module plus the staged search helper
  SFC746); full field list, key build and any logical files are Unable to
  determine from source code.
- **SFRUAL definition not staged.** Same situation: composite key
  membership demonstrated, layout unknown; who maintains this list is
  outside this module.
- **Write side invisible.** Which files the add helper (SFC738) and the
  change helper (SFC748) write -- presumably at least SFRCLS -- is Unable
  to determine from source code (neither is staged).
- **CLASS_DETAIL placeholder.** The commented-out void block shows that a
  detail file and a date-keyed logical over it exist (and that detail rows
  carry a status with 'P' = processed), but their names are only partially
  recoverable (the comment marker replaced the leading character: the
  staged text reads "*FRDTLL1").
- **Staged file definitions:** MENUCTL.pf is staged in _SUBPROGRAMS;
  SFC739FM.DSPF is staged with this module. No other file definitions are
  involved in the staged source.
- **Migration notes:** on a modern platform the licensee gate becomes a
  scope/role membership check against the entitlement table (SFRUAL), the
  status checks become a documented class lifecycle (active, voiding,
  other), and the read-only dispatcher collapses into a class-detail page
  whose edit/add actions call the (to be recovered) update services.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance); Business View v2 standard |
