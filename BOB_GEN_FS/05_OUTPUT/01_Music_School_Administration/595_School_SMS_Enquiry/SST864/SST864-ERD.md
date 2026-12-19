# School SMS Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** School SMS Enquiry (SST864)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MKTSMH (logical MKTSMHL2), MKTSMD, TBLSTR, SCHUALL1,
> MENUPRF, MENUCTL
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

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| SMS History Batch | MKTSMH (logical L2) | type + ... (batch number) | The listed SMS batches (type 'SCH') |
| SMS Message Detail | MKTSMD | batch, ref | Per-recipient messages within a batch |
| School | TBLSTR | store number | School validity and name |
| User Authorised School | SCHUALL1 | user, store | Default school + listing scope |
| User Profile Map | MENUPRF | user profile | Internal user number |
| Command Key Table | MENUCTL | 1 | Command key labels |

The module is read-only: no entity is written.

---

## 2. ERD Diagrams

```mermaid
erDiagram
    SCHOOL ||--o{ SMS_HISTORY_BATCH : "receives"
    SMS_HISTORY_BATCH ||--o{ SMS_MESSAGE_DETAIL : "contains"
    USER_PROFILE_MAP ||--o{ USER_AUTHORISED_SCHOOL : "authorised for"
    SCHOOL ||--o{ USER_AUTHORISED_SCHOOL : "granted to user"
    USER_AUTHORISED_SCHOOL }o--o{ SMS_HISTORY_BATCH : "scopes listing of"
```

---

## 3. Entity Definitions

### SMS History Batch (MKTSMH, logical L2)
| Field | Type | Description |
|---|---|---|
| Type | alpha(3) | 'SCH' = school SMS (filtered) |
| Batch number (SMHBCH) | numeric(8) | Batch key; passed to detail view |
| Store number (SMHSTR) | numeric(3) | School the batch belongs to |
| Message text (SMHTXT) | alpha(459) | Batch text (first 38 shown on list) |
| Scheduled send date (SMHSSD) | date(8) | Window filter (YMD internal) |
| Status (SMHSTS) | alpha(1) | Batch status (SMHSTS table) |

### SMS Message Detail (MKTSMD)
| Field | Type | Description |
|---|---|---|
| Batch number (SMHBCH) | numeric(8) | Key (first part) |
| Reference (SMDREF) | numeric(8) | Detail reference |
| Mobile (SMDTEL) | alpha(20) | Mobile the message went to |
| Source (SMDSRC) | alpha(1) | 'C' = student; student/payer type filter |

### School (TBLSTR)
| Field | Type | Description |
|---|---|---|
| Store number | numeric(3) | Enquiry school key; validated |
| Store name | alpha(30) | Displayed |

### User Authorised School (SCHUALL1)
| Field | Type | Description |
|---|---|---|
| User number | numeric(5) | Key (first part); from MENUPRF |
| Store number | numeric(3) | Key (second part); scope check (290212) |
| Default store (STRNUM) | numeric(3) | Default school when none passed in |

### User Profile Map (MENUPRF)
| Field | Type | Description |
|---|---|---|
| User profile | alpha(10) | Key; current USERID |
| Internal user number | numeric(5) | Zero when unregistered |

---

## 4. Relationship Descriptions

- **School receives SMS History Batch:** batches belong to a school; the
  enquiry lists batches of one school (when entered) or all authorised
  schools.
- **Batch contains SMS Message Detail:** each batch has per-recipient
  detail rows; mobile/reference/type criteria match at this level, and only
  batches with at least one matching detail are listed.
- **User Profile Map authorised for User Authorised School:** the internal
  user number resolves the authorised-school rows; the first row's default
  store is used when no store is passed in.
- **User Authorised School scopes listing of SMS History Batch:** the
  290212 chain (user + batch store) excludes unauthorised batches.

---

## 5. Key Design Notes

- Read-only module: the SMS history is written by the SMS send side (see
  modules S591-S594 and the send programs), not here.
- Two-level listing: batch rows (MKTSMH) with detail matching (MKTSMD) --
  a natural messages + recipients pair for migration.
- The listing key is type + date (logical L2 per 161214/020318 amendments);
  the physical-to-logical change is documented only via the staged file
  specs.
- The mobile# list column (YMDTEL) exists in the screen but is not
  populated by current code.

---

## 6. Known Gaps and Migration Notes

- MKTSMH/MKTSMD physical definitions are not staged; field layout is
  inferred from usage.
- STTYPE and SMHSTS table contents (code meanings) are not staged: business
  labels "Unable to determine from source code."
- SST865 detail view and SGM526 school search are not staged.
- The menu path and whether the menu passes a store number are not in the
  staged source.
