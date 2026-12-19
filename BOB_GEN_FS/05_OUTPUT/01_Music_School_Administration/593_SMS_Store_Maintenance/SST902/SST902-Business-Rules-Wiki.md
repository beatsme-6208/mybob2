# SMS Store Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of
the SMS Store Maintenance module (SST902, module S593) in plain business
language. It is intended for business stakeholders, system analysts, testers,
and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code (SST902.RPG,
SST902FM.DSPF). Statements marked "Unable to determine from source code"
indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module maintains the SMS store contact records (the "name appeared in
SMS" contact per school/store) that the SMS sending modules S591 (SST572) and
S592 (SST580) read when resolving the school contact block.

---

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

| Property | Value |
|---|---|
| Module Name | SMS Store Maintenance |
| Module No. | S593 |
| Primary Program | SST902 |
| Controller | None (no CLP staged) |
| Screen File | SST902FM |
| DDS Record Formats | SCRN1 (browse: store#, store name, contact phone; Cmd 01/02/07/09 + roll keys 88/89), SCRN2 (detail: + store name entry; Cmd 24 delete visible on existing record) |
| Primary Database File | MKTSTE (store contact; type 'S' = SMS contact) -- read and write |
| Reference Files | MENUCTL (command keys), TBLSTR (store name lookup) |
| Business Area | Music School Administration -- SMS / Reference Data |

---

## 2. How to Access This Module

No controller program is staged for this module and no authorisation program
call exists in the staged entry point (SST902.RPG). Access is enforced by the
calling menu and by IBM i object authority on SST902 and its files; no
SGM580-style user-level gate is present in the source. In-program, store
validity is checked against the store table (TBLSTR) on create.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in
SST902-User-Stories.md.

- **US-001:** Browse the SMS store contact records
- **US-002:** Search for a specific store's contact record
- **US-003:** Create a new SMS store contact record
- **US-004:** Update an existing contact record
- **US-005:** Delete an existing contact record
- **US-006:** See a warning when the record is locked by another user

---

## 4. Business Rules

### BR-001: No Controller -- Direct Program Entry

**Rule:** No CLP is staged. The menu calls SST902 directly; there is no
SGM580-style gate in the staged source. Access relies on the calling menu and
IBM i object authority.

Source: SST902.RPG (no CALL to an auth program; single program entry point).

### BR-002: Only SMS-Type Store Records Are Maintained Here

**Rule:** New records are written with store type 'S' (SMS). The browse and
detail screens deal with the store contact records used by the SMS modules
(the contact phone and "name appeared in SMS" shown to recipients).

Source: SST902.RPG (STETYP = 'S' on write).

### BR-003: Browse Order and Wrap-Around

**Rule:** The browse screen lists store contact records in store-number +
phone order (KEYSTR = store number + phone). Roll-up and roll-down keys
(88/89) page through the list and wrap around at the ends.

Source: SST902.RPG SCR01 (KEYSTR; roll-key handling).

### BR-004: Search Opens a Popup and Locks the Found Record

**Rule:** Cmd 02 opens the SMS store search popup (SST903). When a store is
returned, the record is located by chain (GETREC); if the record is locked by
another user, the record-lock handler (DEV500, PGMNAM='SST902',
FILNAM='MKTSTE') displays a warning (ERR,8) and the lookup is retried.

Source: SST902.RPG Cmd02 / GETREC / DEV500 call.

### BR-005: New Record Validation

**Rule:** For a new record (Cmd 09): the store number must be entered and
must exist in the store table (ERR,1); the contact phone is required (ERR,2);
the store name is required (ERR,3); and the same store number + contact phone
combination must not already exist (ERR,5).

Source: SST902.RPG SCRN2 new-record path (TBLSTR chain; duplicate chain).

### BR-006: Update Validation

**Rule:** When updating an existing record, the record is located by store
number + current phone. If the phone is changed, the duplicate store# + phone
check is re-applied (ERR,5). The store name and phone are re-validated as in
BR-005.

Source: SST902.RPG SCRN2 update path (KEYST2 chain; duplicate re-check).

### BR-007: Delete Is Restricted to Existing Records

**Rule:** Cmd 24 (delete) is visible only when an existing record is on the
detail screen. The record is located by store number + the original phone; on
success "deleted successfully" (ERR,6) is shown, and if the record cannot be
found, "record not found" (ERR,7) is shown.

Source: SST902.RPG Cmd24 block (KEYST2; ERR,6 / ERR,7).

### BR-008: Every Change Is Logged (Before and After)

**Rule:** Create, update and delete each write a change-log entry (CHG001)
with file 'MKTSTE', key = store number, program 'SST902', action '*ADD ',
'*CHG ' or '*DEL ', and before/after values of store number + name + phone.
The log is written only when the values actually differ, and a final '*END'
log call completes each logged operation.

Source: SST902.RPG WRTLOG subroutine (CHG001 calls; LOGFIL 'MKTSTE ' and
'*END    ').

### BR-009: Cross-Module Impact

**Rule:** The records maintained here (MKTSTE type 'S') are exactly what the
urgent-matters SMS modules S591 (SST572) and S592 (SST580) read to resolve
the school contact phone and the "name appeared in SMS". A missing or
ambiguous record (zero or more than one 'S' row per school) forces those
modules into the manual contact-selection popup or blocks sending.

Source: SST572.RPG / SST580.RPG GETPHN subroutines (MKTSTE type 'S' read).

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu] --> B[SCRN1 browse store contacts]
    B -->|Cmd 02| C[SST903 search popup]
    C --> D{Record found and not locked}
    D -->|locked| E[DEV500 warning, retry]
    E --> D
    D -->|yes| F[SCRN2 detail]
    B -->|Cmd 09| G[SCRN2 new record]
    F --> H{Action}
    G --> H
    H -->|update| I[Validate store, phone, name, duplicate]
    H -->|Cmd 24 delete| J[Validate existing record]
    I --> K{Validation OK}
    J --> K
    K -->|no| F
    K -->|yes| L[Log before/after via CHG001]
    L --> M[WRITE or UPDATE or DELETE MKTSTE]
    M --> N[Back to detail or browse]
    B -->|Cmd 01| O[Return to menu]
```

---

## 6. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | Store number entered and exists in store table (new record) | ERR,1 |
| V2 | Contact phone required | ERR,2 |
| V3 | Store name required | ERR,3 |
| V4 | Record exists (detail/delete) | ERR,4 |
| V5 | No duplicate store# + contact phone | ERR,5 |
| V6 | Delete only on found record | ERR,7 (success: ERR,6) |
| V7 | Record lock handled with warning and retry | ERR,8 |

---

## 7. Data Entities

### Store Contact (MKTSTE)
| Field | Type | Description |
|---|---|---|
| Store number (STESTR) | numeric(3) | Key (first part) |
| Contact phone (STEPHN) | alpha(20) | Key (second part); the SMS contact number |
| Contact name (STENAM) | alpha(8) | "Name appeared in SMS" |
| Store type (STETYP) | alpha(1) | 'S' = SMS contact (set on create) |

### Store Table (TBLSTR)
Store number -> store name; used to validate the store number on new records
and to display the store name.

### Command Key Table (MENUCTL)
Command key labels for the screens.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose |
|---|---|
| SST903 | SMS store search popup (Cmd 02) |
| DATE10 | System date with century |
| DEV500 | Record-lock handler (warning + retry) on MKTSTE chain |
| CHG001 | Change-log writer (before/after values) |

### Database Files Used

Read: SST902FM, MENUCTL, TBLSTR, MKTSTE.
Write: MKTSTE.

---

## 9. Security and Authorization

- No CLP and no in-source authorisation program call: access is enforced by
  the calling menu and IBM i object authority on SST902 and MKTSTE.
- Record-level concurrency is protected by the DEV500 lock handler on
  MKTSTE.
- Every add/change/delete is audit-logged via CHG001, giving an after-the-fact
  audit trail instead of a front-end gate.

---

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 01 | Store must be entered. |
| 02 | Contact no required. |
| 03 | Store name required. |
| 04 | Record does not exist. |
| 05 | Dup store# + contact#. |
| 06 | Deleted successfully. |
| 07 | Record not found. |
| 08 | Determine who is using sms store rec before pressing Cmd 05. |

Note: message 08 refers to "Cmd 05" in the DDS text, but the code raises it
from the record-lock path on the lookup (Cmd 01/02 area) -- a technical
observation, transcribed as-is.

---

## 11. Known Gaps and Business Risks

- SST903 (search popup) and the CHG001 log file layout are not fully
  determined: CHG001 itself is staged, but the change-log file it writes to
  is "Unable to determine from source code" within this module's source.
- The menu option that invokes SST902 is not part of the staged source.
- No in-program user authority check exists; the actual access policy is
  "Unable to determine from source code" (menu and object authority only).
- The ERR,8 text mentions "Cmd 05", a key not present on the staged screens;
  the intended key mapping is "Unable to determine from source code."

---

## 12. Considerations for Modernisation

- Add an explicit authorisation check (or role-based access) at entry;
  currently only object authority applies.
- Re-implement the browse/detail over MKTSTE with standard CRUD and
  optimistic locking; keep the CHG001-style before/after audit.
- Validate that exactly one SMS contact ('S') exists per school at the point
  of use, or surface the ambiguity in this maintenance screen (it currently
  only prevents duplicate store# + phone, not duplicate store# rows).
- Align the ERR,8 wording with the actual key that triggers it.
