# Student Master Change Name
## Business Rules Wiki

**Module:** Student Master Change Name
**Primary Program:** SST554CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to correct a student's name when it was entered incorrectly. Strict conditions apply: only the staff member who created the student record may change it, and only on the same day the record was created. The student must also hold only a single (fresh) member profile. Changes update SSTMST, SSTMSX, and ECMMBR, and ECM605CL is called to synchronise the rest of the profile. Record locking is managed via ECMLCK and SSTLCK.

| Program | Type | Purpose |
|---|---|---|
| SST554CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST554 with user number and student number |
| SST554 | RPG OPM | Main 529-line program; name change with locking and profile update |
| ECM605CL | CL | Updates the rest of the customer profile after name change |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST554CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST554'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Search for a Student | P0 |
| US-002 | Change Student Name with Eligibility Check | P0 |
| US-003 | Handle Concurrent Access Locks | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST554'. Terminates if CANCOD != 'OK'.

### BR-002: Student Number Is Mandatory
Student number cannot be zero. ERR,01 ("Student Number must not be blank !").

### BR-003: Student Must Exist in Student Master
Student number must exist in SSTMST. ERR,02 ("Student Not exist, please check !").

### BR-004: Student Must Be a Valid Member (Fresh Member Only)
The student must have a single member record linkable via MKTCIDL1 (source type 'C'). If not found, ERR,03 ("Student# keyed in is not a valid member, change not allowed !"). If multiple member profiles found (MEMCNT > 1), ERR,04 ("Student has multiple PROFILE, change is not allowed !").

### BR-005: Record Must Have Been Created Today
The student master creation date (SSMSCD) must equal the current system date (CURDTE). ERR,08 ("Only record created today is allowed to change !").

### BR-006: Only the Creator May Change the Name
The user number who created the record (SSMSCM) must equal the current user (INNUMB). ERR,07 ("Name only allowed to be changed by the STAFF who created it !").

### BR-007: Surname Is Mandatory on the Change Screen
On the second screen (SCRN2), the surname (SURNM) must not be blank. ERR,05 ("Surname must not be blank !").

### BR-008: Given Name Is Mandatory on the Change Screen
Given name (GIVENM) must not be blank. ERR,06 ("Given Name must not be blank !").

### BR-009: Changes Update SSTMST, ECMMBR, and SSTMSX
The name change updates SSTMST (SSFNAM, SSLNAM, SSONAM), ECMMBR (EMBFNM, EMBMNM, EMBLNM, EMBNAM), and SSTMSX (SSNAME). ECM605CL is then called to synchronise the full member profile.

### BR-010: ECM605CL Is Called After Update to Synchronise Profile
ECM605CL is called with member number, source type 'C', customer type 'YMS', member reference (student number), and address fields. Added 29/07/2011. Recompiled 04/01/2021.

### BR-011: Changes Were Logged in ECMMLG (Now Commented Out)
The WRTMLG subroutine (which wrote change history to ECMMLG) is commented out in the current source. Change logging to ECMMLG is no longer active.

### BR-012: Student Record Lock Written to SSTLCK
When proceeding to the change screen, a lock record is written to SSTLCK using option 8241 to generate a sequence number. DEV500 is called if the student is locked by another user (locked in SSTMST), prompting the user to retry or exit.

### BR-013: ECMLCK Prevents Concurrent Access to Global Membership
Before displaying the change screen, ECMLCK is checked. If another terminal has the member locked, ERR,10 ("Member is currently in use by [terminal ID]") is shown. If the same terminal holds the lock, it is deleted and re-created. After save or cancel, ECMLCK is deleted and SSTLCK is released.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST554CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SST554 called - display SCRN1]
    E --> F{Input}
    F -- Cmd01=Exit --> G[End]
    F -- Cmd02=Student search --> H[Call SST501 - fill student number]
    H --> E
    F -- Student entered --> I[Validate SSTMST SSMSCD=today SSMSCM=user]
    I --> J[Validate MKTCIDL1 single profile only]
    J --> K{CHKMEM - lock check}
    K -- Locked by other --> L[ERR,09/10 DEV500 or error]
    K -- OK --> M[Write SSTLCK and ECMLCK - display SCRN2]
    M --> N{SCRN2 input}
    N -- Cmd01=Cancel --> O[Delete ECMLCK - release SSTLCK - goto SCRN1]
    N -- Cmd07=Save --> P[Validate SURNM GIVENM not blank]
    P --> Q{Valid}
    Q -- No --> M
    Q -- Yes --> R[Update SSTMST ECMMBR SSTMSX]
    R --> S[Call ECM605CL to sync profile]
    S --> T[Delete ECMLCK - release SSTLCK - goto SCRN1]
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Error |
|---|---|---|
| Student Number | Must not be zero | ERR,01: Student Number must not be blank ! |
| Student Number | Must exist in SSTMST | ERR,02: Student Not exist, please check ! |
| Member Link | Must exist in MKTCIDL1 source 'C' | ERR,03: Not a valid member, change not allowed |
| Member Count | Must be exactly 1 profile | ERR,04: Multiple PROFILE, change not allowed |
| Creation Date | SSMSCD must equal system date | ERR,08: Only record created today is allowed to change ! |
| Creating User | SSMSCM must equal current user | ERR,07: Name only allowed to be changed by the STAFF who created it ! |
| Surname | Must not be blank on SCRN2 | ERR,05: Surname must not be blank ! |
| Given Name | Must not be blank on SCRN2 | ERR,06: Given Name must not be blank ! |
| SSTLCK | Student must not be locked by another session | ERR,09: Pls check who is accessing student |
| ECMLCK | Member must not be locked by another terminal | ERR,10: Member is currently in use by [terminal] |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| Change name | Same user who created the record; same day only |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read/Update | Student Number |
| Student Name Cross-Reference | SSTMSX | Read/Update | Student Number |
| Member Cross-Reference | MKTCIDL1 | Read | Source type + Reference |
| Member Cross-Reference (physical) | MKTCID | Read | Member Number |
| Global Membership | ECMMBR | Read/Update | Member Number |
| Member Lock | ECMLCK | Read/Write/Delete | Member Number |
| Student Lock | SSTLCK | Read/Write/Delete | Student Number |
| System Options | OPTIONS | Read/Update | Option Number |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Number | Text | Trigger |
|---|---|---|
| ERR,01 | Student Number must not be blank ! | STUDN = 0 |
| ERR,02 | Student Not exist, please check ! | SSTMST chain fails |
| ERR,03 | Student# keyed in is not a valid member, change not allowed! | MKTCIDL1 chain fails |
| ERR,04 | Student has multiple PROFILE, change is not allowed ! | MEMCNT > 1 |
| ERR,05 | Surname must not be blank ! | SURNM blank on SCRN2 |
| ERR,06 | Given Name must not be blank ! | GIVENM blank on SCRN2 |
| ERR,07 | Name only allowed to be changed by the STAFF who created it! | SSMSCM != INNUMB |
| ERR,08 | Only record created today is allowed to change ! | SSMSCD != CURDTE |
| ERR,09 | Pls check who is accessing student before pressing Cmd 05. | SSTMST locked in DEV500 or SSTLCK conflict |
| ERR,10 | Member is currently in use by [terminal ID] | ECMLCK held by another terminal |

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SST501 | Student search popup (Cmd 02) | Available |
| ECM605CL | Synchronise customer profile after name change | Available |
| DEV500 | Record locked notification dialog | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT508 | Get current date | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| ECMMLG change logging commented out | No audit trail of name changes in ECMMLG |
| Condition is very strict (same day, same user) | Legitimate corrections after the creation day require supervisor override or alternative procedure |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
