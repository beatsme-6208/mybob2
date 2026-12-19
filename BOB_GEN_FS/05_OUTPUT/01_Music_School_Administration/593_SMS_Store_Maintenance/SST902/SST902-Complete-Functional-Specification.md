# SST902 -- SMS Store Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | section 9A / 12.x |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

SST902 ("SMS Store Maintenance") is a browse/create/update/delete program
for the SMS store contact records in MKTSTE (type 'S'). These records hold
the contact phone and "name appeared in SMS" that the SMS sending modules
S591 (SST572) and S592 (SST580) resolve at send time. There is no CLP and no
in-program authorisation call in the staged source; access is enforced by the
calling menu and IBM i object authority. Every add/change/delete is written
to the change log via CHG001 with before/after values, and record locking is
handled by the DEV500 lock handler with a user warning and retry.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST902.RPG | 353 | Main program: browse, detail, CRUD, audit |
| SST902FM.DSPF | 120 | Display file: SCRN1 (browse), SCRN2 (detail) |

No CLP is staged for this module.

### 1.2 Scope

In scope: all behaviour of the two staged files. Out of scope: SST903 search
popup internals, the change-log physical file (CHG001 destination), the menu
definition, and the store types in MKTSTE other than 'S'.

## 2. Program Overview

### 2.1 No Controller (no CLP)

No CLP is staged and no authorisation program call exists in the staged entry
point. The menu calls SST902 directly; access is enforced by the calling
menu and IBM i object authority.

### 2.2 SST902.RPG -- Main Program (353 lines)

SCR01 browse over MKTSTE (KEYSTR = store number + phone; roll keys 88/89
wrap). Cmd 02 search (SST903) with GETREC chain + DEV500 lock handler.
Cmd 09 new record (indicator 51). SCRN2 detail: new-record and update
validation, Cmd 24 delete (existing record only). WRTLOG subroutine writes
CHG001 change-log entries ('MKTSTE ' data entry + '*END    ' closing entry).

### 2.3 SST902FM.DSPF -- Display File

SCRN1: WTESTR (store#), WTRNAM (name), WTEPHN (phone); Cmd 01/02/07/09; roll
88/89. SCRN2: + WTENAM (name entry); Cmd 24 delete visible when an existing
record is loaded (indicator 54).

## 3. Functional Specification

### 3.1 Browse (SCRN1)
List of store contact records in store# + phone order; roll keys page with
wrap-around at both ends. Cmd 01 returns to the menu.

### 3.2 Search (Cmd 02)
SST903 popup returns a store number; GETREC chains MKTSTE; on lock, DEV500
(PGMNAM='SST902', FILNAM='MKTSTE') shows ERR,8 and the lookup retries.

### 3.3 Create (Cmd 09 -> SCRN2, indicator 51)
Store# must be non-zero and in TBLSTR (ERR,1); phone required (ERR,2); name
required (ERR,3); duplicate store# + phone rejected (ERR,5). On save:
STETYP = 'S', WRITE to MKTSTE, WRTLOG.

### 3.4 Update (SCRN2 existing)
Record located by store# + current phone (KEYST2). If phone changed,
duplicate check re-applies (ERR,5). WRTLOG, then STEPHN/STENAM cleared and
refilled, UPDATE.

### 3.5 Delete (Cmd 24, existing record only)
Located by store# + original phone; WRTLOG first; on success ERR,6 "deleted
successfully", on miss ERR,7 "record not found".

### 3.6 Audit (WRTLOG)
CHG001 with LOGFIL='MKTSTE ', LOGKEY=store#, LOGPGM='SST902', LOGFLD
'*ADD '/'*CHG '/'*DEL ', LBF/LAF = store# + name + phone before/after;
written only when values differ; second CHG001 with LOGFIL='*END    '
closes the entry.

## 4. Logical Application Structure

- Presentation: SST902FM (SCRN1 browse, SCRN2 detail), SST903 popup.
- Processing: SST902 (validation, CRUD, lock handling, audit).
- Data: MKTSTE (read/write), TBLSTR (reference), MENUCTL (command keys),
  change-log file via CHG001 (write).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
The program opens on the browse screen. The user can page (wrap-around
roll keys), search (Cmd 02, popup + lock-checked chain), or add a new record
(Cmd 09). The detail screen validates store/phone/name/duplicate rules, then
logs and writes/updates/deletes MKTSTE. Every change produces a before/after
change-log entry. Cmd 01 returns to the menu.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| Decision | True path | False path |
|---|---|---|
| New record (indicator 51) | new-record validation + WRITE | existing-record path |
| Store# = 0 or not in TBLSTR | ERR,1 | continue |
| Phone blank | ERR,2 | continue |
| Name blank | ERR,3 | continue |
| Duplicate store# + phone | ERR,5 | continue |
| Phone changed on update | re-run duplicate check | skip |
| Existing record on screen (indicator 54) | Cmd 24 visible | Cmd 24 hidden |
| Delete locate found | WRTLOG + DELETE + ERR,6 | ERR,7 |
| MKTSTE chain locked | DEV500 warning + retry (ERR,8) | proceed |
| Before = after values | skip data log entry | write CHG001 entry |

## 7. State Transitions

BROWSE -> DETAIL (search found or new) -> SAVED (write/update) or DELETED ->
DETAIL/BROWSE. Record states in MKTSTE are not status-coded for type 'S';
the lifecycle is presence/absence of the row.

## 8. Business Rules

(Complete business rules, same as the Business Rules Wiki section 4.)

### BR-001: No Controller -- Direct Program Entry
No CLP staged; no authorisation program call in the staged entry point.
Access enforced by the calling menu and IBM i object authority.
Source: SST902.RPG (no auth CALL).

### BR-002: Only SMS-Type Store Records Are Maintained Here
New records written with STETYP = 'S' (SMS). The screens deal with the
contact records used by the SMS modules. Source: SST902.RPG write path.

### BR-003: Browse Order and Wrap-Around
List in store# + phone order (KEYSTR); roll keys 88/89 page and wrap at the
ends. Source: SST902.RPG SCR01.

### BR-004: Search Opens a Popup and Locks the Found Record
Cmd 02 -> SST903; GETREC chain; on lock DEV500 (PGNNAM='SST902',
FILNAM='MKTSTE') shows ERR,8 and retries. Source: SST902.RPG Cmd02/GETREC.

### BR-005: New Record Validation
Store# non-zero and in TBLSTR (ERR,1); phone required (ERR,2); name
required (ERR,3); duplicate store# + phone (ERR,5). Source: SST902.RPG
SCRN2 new path.

### BR-006: Update Validation
Located by store# + current phone (KEYST2); phone change re-triggers the
duplicate check (ERR,5); name/phone re-validated. Source: SST902.RPG SCRN2
update path.

### BR-007: Delete Is Restricted to Existing Records
Cmd 24 visible only on existing record; located by store# + original phone;
ERR,6 success / ERR,7 not found; WRTLOG written before the delete.
Source: SST902.RPG Cmd24 block.

### BR-008: Every Change Is Logged (Before and After)
CHG001 entries: LOGFIL='MKTSTE ', LOGKEY=store#, LOGPGM='SST902', LOGFLD
'*ADD '/'*CHG '/'*DEL ', LBF/LAF = store# + name + phone; written only when
values differ; closing CHG001 with LOGFIL='*END    '. Source: SST902.RPG
WRTLOG.

### BR-009: Cross-Module Impact
MKTSTE type 'S' records are what SST572 (S591) and SST580 (S592) GETPHN
subroutines read; zero or multiple 'S' rows per school forces the manual
contact popup or blocks sending in those modules. Source: SST572.RPG /
SST580.RPG GETPHN.

## 9. User Stories

(Complete user stories with acceptance criteria, same as
SST902-User-Stories.md.)

### US-001 | As an administrator, I browse the SMS store contact records
So that I can see which schools have a maintained SMS contact.
Acceptance criteria:
1. The browse screen lists store number, store name and contact phone.
2. The list is in store number + phone order.
3. Roll-up/roll-down keys page and wrap around at the ends.
Trace: SST902.RPG SCR01 (KEYSTR; roll 88/89).

### US-002 | As an administrator, I search for a specific store's contact
record
So that I can open it directly instead of paging.
Acceptance criteria:
1. Cmd 02 opens the SST903 search popup.
2. Selecting a store opens its record on the detail screen.
3. A locked record raises a warning and retries instead of failing
   silently.
Trace: SST902.RPG Cmd02/GETREC/DEV500 (ERR,8).

### US-003 | As an administrator, I create a new SMS store contact record
So that a school can be given the contact shown in its SMS messages.
Acceptance criteria:
1. Cmd 09 opens the detail screen in new-record mode; the record is written
   as SMS type 'S'.
2. Store# must be entered and valid (ERR,1).
3. Contact phone required (ERR,2).
4. Store name required (ERR,3).
5. Duplicate store# + phone rejected (ERR,5).
Trace: SST902.RPG SCRN2 new path.

### US-004 | As an administrator, I update an existing contact record
So that the phone or name shown in SMS stays current.
Acceptance criteria:
1. The record is located by store# + current phone.
2. A phone change re-triggers the duplicate check.
3. Name and phone re-validated on save.
4. Before/after values logged when they differ.
Trace: SST902.RPG SCRN2 update path.

### US-005 | As an administrator, I delete an existing contact record
So that a school's SMS contact can be withdrawn.
Acceptance criteria:
1. Cmd 24 available only on an existing record.
2. Success shows "Deleted successfully." (ERR,6).
3. Miss shows "Record not found." (ERR,7).
4. Deletion logged before removal.
Trace: SST902.RPG Cmd24 block.

### US-006 | As an administrator, changes I make are audited and safe from
concurrent users
So that there is a trail of who changed the contact data and no lost
updates.
Acceptance criteria:
1. Every add/change/delete writes a CHG001 entry (file 'MKTSTE ', key =
   store#, program 'SST902', action '*ADD '/'*CHG '/'*DEL ', before/after
   store# + name + phone).
2. Log written only on value difference, followed by a '*END    ' closing
   entry.
3. A record held by another user raises a lock warning and retries.
Trace: SST902.RPG WRTLOG; DEV500 call.

## 9A. Embedded ERD (Business View)

(Full ERD content, same as SST902-ERD.md.)

### Entity Overview

| Business Entity | Physical File | Key | Role |
|---|---|---|---|
| Store Contact | MKTSTE | store# + phone | Maintained SMS contact (read/write) |
| Store | TBLSTR | store# | Store validity and name |
| Change Log | CHG001 log file (name not staged) | log key (store#) | Before/after audit |
| Command Key Table | MENUCTL | 1 | Command key labels |

### Entity Relationships Diagram

```mermaid
erDiagram
    STORE ||--o{ STORE_CONTACT : "has contact"
    STORE_CONTACT ||--o{ CHANGE_LOG : "audited by"
```

### Relationship Descriptions
- Store has Store Contact: a store may hold several contact rows; the
  duplicate rule is on (store#, phone). The SMS modules require exactly one
  'S' row per school for automatic contact resolution.
- Store Contact audited by Change Log: every add/change/delete produces a
  before/after entry plus a closing '*END' entry.

### Key Design Notes
- Data source behind S591/S592 school contact resolution (GETPHN reads
  MKTSTE type 'S').
- Per-record concurrency protection (DEV500 warning + retry).
- Value-based audit (log only when values differ).

### Known Gaps
- Change-log physical file and layout: "Unable to determine from source
  code."
- SST903 not staged.
- Access policy (menu/object authority only) not in staged source.
- MKTSTE types other than 'S' maintained elsewhere.

## 10. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | Store# entered and in store table (new) | ERR,1 |
| V2 | Contact phone required | ERR,2 |
| V3 | Store name required | ERR,3 |
| V4 | Record exists (detail/delete) | ERR,4 |
| V5 | No duplicate store# + phone | ERR,5 |
| V6 | Delete only on found record | ERR,7 (success ERR,6) |
| V7 | Lock handled with warning + retry | ERR,8 |

## 11. Business Objects

| Object | Carried by | Notes |
|---|---|---|
| Store contact record | MKTSTE row (type 'S') | store#, phone, name |
| Change-log entry | WRTLOG -> CHG001 | before/after, action code |
| Browse row | SCRN1 | store#, name, phone |
| Detail row | SCRN2 | + name entry |

## 12. Database Analysis

| File | Access | Key used | Purpose |
|---|---|---|---|
| SST902FM | CF | - | SCRN1 browse, SCRN2 detail |
| MENUCTL | IF | 1 | Command key labels |
| TBLSTR | IF | store# | Store validity/name |
| MKTSTE | IF/UP | store# + phone | Store contact records |
| CHG001 log file | via CHG001 | store# | Change audit |

### 12.1 ERD Diagram
See section 9A (embedded ERD) and SST902-ERD.md.

## 13. Data Flow

Menu -> SST902 (SCRN1 browse; Cmd 02 SST903 -> GETREC + DEV500; Cmd 09 new;
SCRN2 validate -> WRTLOG (CHG001) -> WRITE/UPDATE/DELETE MKTSTE) ->
SCRN1/SCRN2 -> Cmd 01 -> menu.

## 14. User Interface Analysis

### SCRN1 -- Browse
WTESTR (store#), WTRNAM (name), WTEPHN (phone); Cmd 01 return, Cmd 02
search, Cmd 07, Cmd 09 new; roll keys 88/89 with wrap.

### SCRN2 -- Detail
Store#, phone, name entry (WTENAM); Cmd 24 delete visible only when an
existing record is loaded (indicator 54); new-record mode under indicator
51.

## 15. Reports

None. No printed output.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose |
|---|---|---|
| SST903 | SST902 | SMS store search popup |
| DATE10 | SST902 | System date with century |
| DEV500 | SST902 | Record-lock handler (MKTSTE) |
| CHG001 | SST902 | Change-log writer |

### 16.2 Display Files

SST902FM (SCRN1, SCRN2).

## 17. Error Handling

| # | Message (as in source) | Trigger |
|---|---|---|
| 01 | Store must be entered. | New record: store# blank/invalid |
| 02 | Contact no required. | Phone blank |
| 03 | Store name required. | Name blank |
| 04 | Record does not exist. | Detail on missing record |
| 05 | Dup store# + contact#. | Duplicate pair |
| 06 | Deleted successfully. | Delete success |
| 07 | Record not found. | Delete/locate miss |
| 08 | Determine who is using sms store rec before pressing Cmd 05. | Record locked |

Technical observation: ERR,8 text references "Cmd 05" (DDS wording) while
the code raises it from the lock path on the lookup.

## 18. Security

- No CLP; no in-program auth call; menu + IBM i object authority only.
- Record lock protection via DEV500 (warning + retry).
- CHG001 before/after audit on all mutations.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    M[Menu] --> MAIN[SST902]
    MAIN --> SST903[SST903]
    MAIN --> DEV500[DEV500]
    MAIN --> DATE10[DATE10]
    MAIN --> CHG001[CHG001]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    SST902 --> SST902FM
    SST902 --> MKTSTE
    SST902 --> TBLSTR
    SST902 --> MENUCTL
    SST902 --> CHG001
    SST902 --> SST903
    SST902 --> DEV500
    SST902 --> DATE10
```

## 21. Logical Architecture

Single-program CRUD over one data file with two reference files. The audit
(CHG001) and lock handling (DEV500) are shared utilities; the module itself
adds no intermediate data structures.

## 22. Diagram Index

| Figure | Topic | Mermaid source |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependencies | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD (business view) | section 9A |

## 23. Technical Observations

### 23.1 Code Complexity
353 lines, two screens, straightforward CRUD with audit; lowest complexity of
the S591-S595 batch.

### 23.2 Notable Patterns
Value-based before/after audit (CHG001 with '*END' closer); DEV500
lock-warning/retry; wrap-around browse; indicator-gated delete key (54).

### 23.3 Missing Documentation
SST903, change-log physical file, menu path, and the access policy are not
in staged source.

### 23.4 Commented-out / removed code
ERR,8 wording references a key ("Cmd 05") that does not appear on the staged
screens -- likely stale DDS text.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| TBLSTR | Not found |
| MKTSTE | Not found (definition) |
| CHG001 log file | Not found |

### A.2 Programs

| Program | Mark |
|---|---|
| SST902 | Available (staged in this folder) |
| CHG001 | Available (staged in _SUBPROGRAMS) |
| DEV500 | Available (CTLSRC / _SUBPROGRAMS) |
| DATE10 | Available (CTLSRC / _SUBPROGRAMS) |
| SST903 | **Not found** |

### A.3 Display Files

| File | Mark |
|---|---|
| SST902FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary
2 staged files in module folder. Not found: SST903 (search popup), TBLSTR,
MKTSTE (definitions), change-log file.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST902.RPG | 353 | 01_SOURCE_FILE\SST902_SMS_Store_Maintenance\ |
| SST902FM.DSPF | 120 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S593 (SST902) from staged source, per S501-S600 build instructions |

## Appendix D: Program Call Matrix

### SST902.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SST903 | Search popup | Not found |
| DATE10 | System date | _SUBPROGRAMS (CTLSRC) |
| DEV500 | Lock handler | _SUBPROGRAMS (CTLSRC) |
| CHG001 | Change log | _SUBPROGRAMS |

---

*End of SST902 Functional Specification (Business View v2.0) -- Module S593*
