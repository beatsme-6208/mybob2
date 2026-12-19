# Licenses/Satellite School Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Licenses/Satellite School Enquiry (SFC667; controller SFC667CL; no batch chain)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCSTR, SFCMST, SFRUAL, SCHUSR, MENUPRF, MENUCTL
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
| Franchise Store | SFCSTR | List source and detail source (keyed by franchise id + location) |
| Franchise Master | SFCMST | Franchise description (chained by franchise id on the detail screen) |
| User Franchise Authorization | SFRUAL | List filter: (user number, franchise id) inclusion records |
| School User | SCHUSR | Created-by / last-updated-by user names (chained by user number) |
| User Preference | MENUPRF | Resolving the user number from the user id |
| Menu Control | MENUCTL | Screen header/footer (chain key 1) |

## 2. ERD Diagrams

> **Figure -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE_MASTER ||--o{ FRANCHISE_STORE : "one master per franchise id"
    FRANCHISE_STORE ||--o{ USER_FRANCHISE_AUTHORIZATION : "authorisation rows per franchise"
    USER_PREFERENCE ||--o{ USER_FRANCHISE_AUTHORIZATION : "user number of authorisation rows"
    SCHOOL_USER ||--o{ FRANCHISE_STORE : "created by and updated by user"
    SCHOOL_USER ||--|| USER_PREFERENCE : "same user population"
    MENU_CONTROL ||--|| SCREEN_HEADER : "chain key 1"
```

Reading the diagram: a franchise (FRANCHISE_MASTER) has one or more franchise
store locations (FRANCHISE_STORE). Users (resolved through USER_PREFERENCE, named
in SCHOOL_USER) are linked to franchises through USER_FRANCHISE_AUTHORIZATION
(SFRUAL); the panel lists only franchise stores with a matching authorisation row.
The franchise store rows carry created-by and updated-by references to SCHOOL_USER.

## 3. Entity Definitions

### FRANCHISE_STORE (SFCSTR)
Fields evidenced by usage: SFLINO (franchise id, key), SFLOCN (location / school
number, key), SFLOSN (short name), SFLOCD (description / company name), SFMLOC
(master location), SFLCDT (create date, YYYYMMDD), SFLCTI (create time), SFLCID
(created-by user number), SFLUDT (last update date), SFLUTI (last update time),
SFLUID (last updated-by user number). DDS not staged; other fields: Unable to
determine from source code.

### FRANCHISE_MASTER (SFCMST)
Fields evidenced by usage: franchise id (key, chained with SFLINO), SFFRDS
(franchise description). DDS not staged; other fields: Unable to determine from
source code.

### USER_FRANCHISE_AUTHORIZATION (SFRUAL)
Fields evidenced by usage: user number (INUSR#) and franchise id (SFLINO) forming
the chain key. DDS not staged; other fields: Unable to determine from source code.
Business meaning per usage: inclusion filter -- a franchise store is listed only
when a (user, franchise id) row exists (010318 amendment).

### SCHOOL_USER (SCHUSR)
Fields evidenced by usage: user number (key, chained with SFLCID/SFLUID), SCHNAM
(user name). DDS not staged; other fields: Unable to determine from source code.

### USER_PREFERENCE (MENUPRF)
Fields evidenced by usage: user id (key, chained with the job's USERID), MENUSR
(user number). Layout staged with other modules (MENUPRF.pf).

### MENU_CONTROL (MENUCTL)
Chained by key 1 for the screen header (CTLCTR) and footer (CTLSCR). Layout staged
with other modules (MENUCTL.pf).

## 4. Relationship Descriptions

| From | To | Relationship | Basis |
|---|---|---|---|
| Franchise Master | Franchise Store | 1..* | CHAIN SFCMST by the store's franchise id |
| Franchise Store | User Franchise Authorization | 1..* | CHAIN SFRUAL by (user number, store franchise id) per list row |
| User Preference | User Franchise Authorization | 1..* | The user number (MENUSR) is one key of the authorisation chain |
| School User | Franchise Store | 1..* | Store rows reference created-by (SFLCID) and updated-by (SFLUID) user numbers |
| User Preference | School User | 1..1 (same user) | Both keyed by the user's identity; the preference record resolves the number used elsewhere |
| Menu Control | Screen | 1..1 per panel | CHAIN MENUCTL key 1 at initialisation |

## 5. Key Design Notes

- Read-only module: CHAIN/SETLL/READ on SFCSTR, CHAIN on SFCMST/SFRUAL/SCHUSR/
  MENUPRF/MENUCTL; no work files, no updates, no printer files.
- The per-row authorisation chain (SFRUAL) is the data-scoping mechanism; there is
  no authentication program call in the staged entry point.
- Two invocation modes (browse-all 999/999 vs select) are driven by the entry
  parameters, not by different screens; the "X-Select Code" legend is conditional on
  select mode (indicator 72).
- The 290115 licensee (id 1-99) vs community club/centre (id 100-199) range logic
  is fully commented out (01038C/29015C markers) and plays no part in the current
  data model behaviour.

## 6. Known Gaps and Migration Notes

- SFCSTR, SFCMST, SFRUAL and SCHUSR DDS are not staged; only fields referenced by
  the staged RPG are documented.
- The maintenance path for SFRUAL authorisation rows is not staged: Unable to
  determine from source code.
- On migration, replace the per-row CHAIN SFRUAL filter with a join (franchise store
  join authorisation on user + franchise id), and resolve the user number directly
  from the profile instead of MENUPRF.

---

*End of SFC667 ERD -- Business View v2.0, module S555.*
