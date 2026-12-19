# Music School Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Music School Enquiry (SGM685; no controller or batch chain staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** TBLSTR, TBLSTX, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

| Business entity | Physical file | Role in module |
|---|---|---|
| Store Master | TBLSTR | List source and detail source (keyed by store number) |
| Store Extension | TBLSTX | Keyed by store number; STBSCI flag determines whether the store appears in the music school list |
| Menu Control | MENUCTL | Screen header/footer (chain key 1) |

## 2. ERD Diagrams

> **Figure -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o| STORE_EXTENSION : "one extension row per store"
    STORE_EXTENSION }o--|| STORE_MASTER : "STBSCI music-school flag"
    MENU_CONTROL ||--|| SCREEN_HEADER : "chain key 1"
```

Reading the diagram: each store (STORE_MASTER) may have one store extension row
(STORE_EXTENSION); only stores whose extension row exists and whose STBSCI flag is
'Y' are listed by this module. MENU_CONTROL supplies the screen header/footer.

## 3. Entity Definitions

### STORE_MASTER (TBLSTR)
Fields evidenced by usage: STRNUM (store number, key), STRNAM (store name), STSHRT
(short name), STRDST (district), REGNUM (region number), STPHON (contact phone),
STADD1/STADD2/STADD3 (address lines), STZIP (postal code), STCNTR (country code),
STMNGR (manager name), STRWHS (warehouse), STBACT (store bank account), STSCEN and
STSDAT (scene fields passed to the date utility DAT512 for the opening date). Layout
staged in 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf; fields not referenced by this
module are not listed.

### STORE_EXTENSION (TBLSTX)
Fields evidenced by usage: STRNUM (store number, key), STBSCI (music-school flag;
row listed only when 'Y'). DDS is Not found in staging; other fields: Unable to
determine from source code.

### MENU_CONTROL (MENUCTL)
Chained by key 1 for the screen header (CTLCTR) and footer (CTLSCR). Layout staged
with other modules (MENUCTL.pf); only the control fields are used here.

## 4. Relationship Descriptions

| From | To | Relationship | Basis |
|---|---|---|---|
| Store Master | Store Extension | 1..1 (0 or 1 extension row) | CHAIN TBLSTX by STRNUM; a missing extension row excludes the store from the list |
| Store Extension | Store Master | flag filter | STBSCI = 'Y' is the list-include condition |
| Menu Control | Screen | 1..1 per panel | CHAIN MENUCTL key 1 at initialisation |

## 5. Key Design Notes

- Read-only module: the panel performs CHAIN/SETLL/READ on TBLSTR and CHAIN on
  TBLSTX; no work files, no updates, no printer files.
- The subfile is filled by a forward read of TBLSTR with the STBSCI filter applied
  row by row (13 visible rows of a 14-row subfile area).
- The opening date on the detail screen is not a direct field display: it is
  computed by DAT512 from the store's scene fields (STSCEN/STSDAT) and formatted by
  DAT507 (YYYYMMDD to DD/MM/YYYY).

## 6. Known Gaps and Migration Notes

- TBLSTX DDS is Not found in staging; the full extension layout and the formal
  meaning of STBSCI: Unable to determine from source code.
- No controller (CLP) is staged; the invocation path from the menu: Unable to
  determine from source code.
- On migration, replace the forward-read-with-row-filter with a single indexed
  query (store master joined to store extension, STBSCI = 'Y', ordered by store
  number from the start value).

---

*End of SGM685 ERD -- Business View v2.0, module S554.*
