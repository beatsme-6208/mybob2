# Course Income Analysis Inquiry
## Entity Relationship Diagram (Business View)
> **Module:** Course Income Analysis Inquiry (SCI500CL / SCI500) -- S524
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUPRF, SCICTL, SCIINQ (incl. alias members SCIINQL1 to SCIINQL7), SCHDET, MENUCTL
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
| Menu Preference | MENUPRF | User ID | Read: signed-on user ID -> registered school user number (MENUSR); a second record flags a multi-ID user |
| School Control | SCICTL | School user number | Read: the school user number must be registered/active |
| Course Income Inquiry Workfile | SCIINQ (members SCIA0001-SCIA0010 or a dynamic member) | -- (workfile) | Allocate/clear/zap in the CLP; overridden (with aliases SCIINQL1 to SCIINQL7) for the inquiry program |
| School Detail | SCHDET | -- | Override only, SHARE(*YES), for the inquiry program |
| Menu Control | MENUCTL | -- | Read: error screen header text |

Note: SCIINQL1 to SCIINQL7 are not separate physical files -- they are alias file
members added at run time (ADDLFMBR) that point at the session's chosen SCIINQ member.

The staged programs of this module write nothing to a persistent file: SCIINQ's members
are cleared or zapped on exit, and all inquiry data handling is done by the un-staged
SCI501 behind the overrides.

## 2. ERD Diagrams

### Figure 4 -- Course Income Analysis Inquiry entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MENU_PREFERENCE {
        string UserId PK
        string SchoolUserNo
    }
    SCHOOL_CONTROL {
        string SchoolUserNo PK
    }
    COURSE_INCOME_INQUIRY_WORKFILE {
        string MemberName
    }
    SCHOOL_DETAIL {
        string DetailRecord
    }
    SCHOOL_USER_SESSION {
        string UserId
        string SchoolUserNo
        string WorkfileMember
    }
    MENU_PREFERENCE }o--|| SCHOOL_CONTROL : "school user no must be registered"
    SCHOOL_USER_SESSION }o--|| COURSE_INCOME_INQUIRY_WORKFILE : "gets one private member"
    SCHOOL_USER_SESSION }o--o{ SCHOOL_DETAIL : "inquiry reads with share yes"
```

## 3. Entity Definitions

### 3.1 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID (key) | char | Signed-on IBM i user profile (passed from the CLP via RTVJOBA) |
| MENUSR | numeric(5,0) | Registered school user number; zero or missing means "not a registered school user" |

Chained on the user ID at start-up; one further next-read detects a second record for
the same user (multi sales person ID flag). Available in CTLSRC.

### 3.2 School Control (SCICTL)

| Field | Type | Business meaning |
|---|---|---|
| School user number (key) | numeric(5,0) | The registered/active school user numbers; a miss means "not a registered user" |

Read-only here (chain). Physical definition not staged.

### 3.3 Course Income Inquiry Workfile (SCIINQ + SCIINQL1 to SCIINQL7)

| Field | Type | Business meaning |
|---|---|---|
| (unresolved) | Unable to determine from source code. | The workfile layout is not staged; it is a per-user scratch file ("workfile to allow ranking" per CLP comment) populated and read by the un-staged SCI501 |

Members: a fixed pool SCIA0001 to SCIA0010 (allocated exclusive, cleared on exit) or a
dynamically named member (created via ALCMBR, zapped on exit). Seven alias file members
(SCIINQL1 to SCIINQL7) are added at run time for the same member and overridden
together with SCIINQ.

### 3.4 School Detail (SCHDET)

| Field | Type | Business meaning |
|---|---|---|
| (unresolved) | Unable to determine from source code. | Not staged; only overridden with SHARE(*YES) for the inquiry program. The 21 Mar 2014 amendment (TAYLH) recompiled the CLP "due to add field to SCHDET", confirming the file carries detail fields consumed downstream |

### 3.5 Menu Control (MENUCTL)

Standard menu-control record (chained once when the error screen is shown, then closed);
provides the screen header text (CTLSCR field).

## 4. Relationship Descriptions

- One **Menu Preference** record (per user ID, possibly two for multi-ID users) maps to
  exactly one **School Control** record; both must resolve for access to be granted.
- Each inquiry session ("school user session") is given exactly one
  **Course Income Inquiry Workfile** member, privately and exclusively.
- The inquiry session reads **School Detail** with sharing allowed (the 2014 amendment
  made this explicit with SHARE(*YES)).
- All relationships are application-enforced only; no database-level constraints exist
  in the staged source.

## 5. Key Design Notes

- The staged programs are a gate plus a session-private scratch space: no persistent
  data is maintained by them.
- The workfile pool design (ten exclusive members, then dynamic creation) predates the
  use of system temporary tables; it trades a small amount of run-time machinery for
  per-user isolation.
- MENUPRF is keyed by user ID and may hold more than one record per user (hence the
  next-read multi check); SCICTL is chained on the numeric school user number.
- The error screen is the only display in the staged programs; everything else is
  control flow.

## 6. Known Gaps and Migration Notes

- SCICTL, SCIINQ, SCIINQL1-L7 and SCHDET physical definitions are not staged; the
  workfile and detail layouts are "Unable to determine from source code."
- The actual course income inquiry screens (SCI501 and its callees) are not staged.
- ALCMBR (dynamic member creation) is not staged; MBRGET, ADDLFMBR and ZAPMBR are
  available in _SUBPROGRAMS.
- The SOE072 access-limit check mentioned in the CLP header is not present in the code.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S524) |

---
*End of SCI500 ERD -- Business View v2.0*
