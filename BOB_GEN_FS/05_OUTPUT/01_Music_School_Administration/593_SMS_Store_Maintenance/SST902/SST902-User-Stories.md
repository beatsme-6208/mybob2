# SMS Store Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the SMS Store Maintenance module (S593, SST902), written in
plain business language. Acceptance criteria are traceable to the staged
source (SST902.RPG, SST902FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S593 -- SMS Store Maintenance |
| Primary Program | SST902 |
| Controller | None (no CLP staged -- direct menu call) |
| Menu | SMS / reference data area -- exact menu option number not confirmed from source code |
| Access Level | Menu-level and IBM i object authority (no in-program auth call staged) |
| Source Files | 01_SOURCE_FILE\SST902_SMS_Store_Maintenance\ (SST902.RPG, SST902FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Browse and search | US-001, US-002 |
| Epic 2: Create | US-003 |
| Epic 3: Update and delete | US-004, US-005 |
| Epic 4: Concurrency and audit | US-006 |

---

## Epic 1: Browse and search

### US-001 | As an administrator, I browse the SMS store contact records

So that I can see which schools have a maintained SMS contact.

**Acceptance criteria**
1. The browse screen lists store contact records showing store number, store
   name and contact phone.
2. The list is in store number + phone order.
3. Roll-up and roll-down keys page through the list and wrap around at the
   ends.

Trace: SST902.RPG SCR01 (KEYSTR store# + phone; roll keys 88/89).

### US-002 | As an administrator, I search for a specific store's contact
record

So that I can open it directly instead of paging.

**Acceptance criteria**
1. Cmd 02 opens the SMS store search popup (SST903).
2. Selecting a store opens its record on the detail screen.
3. If the record is locked by another user, a warning is shown and the lookup
   is retried rather than failing silently.

Trace: SST902.RPG Cmd02 / GETREC / DEV500 (ERR,8).

---

## Epic 2: Create

### US-003 | As an administrator, I create a new SMS store contact record

So that a school can be given the contact shown in its SMS messages.

**Acceptance criteria**
1. Cmd 09 opens the detail screen in new-record mode with the record written
   as SMS type ('S').
2. The store number must be entered and must be a valid store; otherwise
   "Store must be entered." is shown.
3. The contact phone is required ("Contact no required.").
4. The store name is required ("Store name required.").
5. A store number + contact phone combination that already exists is
   rejected ("Dup store# + contact#.").

Trace: SST902.RPG SCRN2 new path (TBLSTR chain; duplicate chain; STETYP =
'S'; ERR,1 / ERR,2 / ERR,3 / ERR,5).

---

## Epic 3: Update and delete

### US-004 | As an administrator, I update an existing contact record

So that the phone or name shown in SMS stays current.

**Acceptance criteria**
1. An existing record can be located on the detail screen by store number +
   current phone.
2. Changing the phone re-triggers the duplicate store# + phone check.
3. Name and phone are re-validated on save.
4. The before and after values are written to the change log when they
   differ.

Trace: SST902.RPG SCRN2 update path (KEYST2; WRTLOG; UPDATE).

### US-005 | As an administrator, I delete an existing contact record

So that a school's SMS contact can be withdrawn.

**Acceptance criteria**
1. The delete command (Cmd 24) is available only when an existing record is
   on screen.
2. On success "Deleted successfully." is shown.
3. If the record cannot be located, "Record not found." is shown.
4. The deletion is logged to the change log before the record is removed.

Trace: SST902.RPG Cmd24 block (WRTLOG; DELETE; ERR,6 / ERR,7).

---

## Epic 4: Concurrency and audit

### US-006 | As an administrator, changes I make are audited and safe from
concurrent users

So that there is a trail of who changed the contact data and no lost updates.

**Acceptance criteria**
1. Every add, change and delete writes a change-log entry with file
   'MKTSTE', key = store number, program 'SST902', action '*ADD ', '*CHG ' or
   '*DEL ', and before/after store number + name + phone.
2. The log entry is written only when values actually differ, followed by a
   final '*END' log call.
3. If another user holds the record, a lock warning is shown and the lookup
   is retried instead of overwriting.

Trace: SST902.RPG WRTLOG (CHG001 calls; LOGFIL 'MKTSTE ' / '*END    ');
DEV500 call.
