# Teacher Master Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Master Listing module (STC597) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**Module type:** Report selection and batch submission. This module has ONE screen (a
minimal selection screen with a single input: the Teachers Base). The user selects the
course base to list teachers for (by typing the number or using Cmd02 search), then
accepts. The controller submits the report program (STC502) to a background job queue
resolved from system option 8228. The report layout itself is produced by STC502 and is
not part of this module's staged source.

Unlike the other modules in this batch, STC597CL DOES perform a School User
authentication check (SGM580). See Section 9.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Teacher Master Listing module lets an authorised user request a printed master
listing of the teachers attached to a given course base. The module is a minimal
selection screen:

- **Teachers Base** -- a single 3-digit course base number (mandatory). Can be typed or
  looked up with Cmd02 (course base search, program SGM539).
- No report month, no schedule: the listing is produced for the current state of the
  data, immediately, as a background job.

When the user accepts (Cmd07), the controller submits the report program STC502 as a
background job (job name STC502) to a job queue resolved from system option 8228 -- a
different option number from the 9322 used by the sibling report modules. A
confirmation message is shown and the user's session continues.

| Property | Value |
|---|---|
| Module Name | Teacher Master Listing |
| Primary Program | STC597 |
| Controller | STC597CL |
| Screen File | STC597FM (1 record format: SCRN1) |
| Batch report program | STC502 (Not found in staged source) |
| Reference files | SGMBSE (course base master), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher |
| Original write date | 14/03/2003 (TeeCH) |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu
(menu "Teacher Master Listing"). The exact menu option number is not confirmed from the
staged source.

Entry is gated by a School User authentication check in the controller (SGM580, user
group 'SCH', minimum level 1, program name 'STC597'). Users who are not registered
School Users at the required level are stopped before the screen opens. See Section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher reporting menu area |
| 3 | Select the Teacher Master Listing option |
| 4 | The controller authenticates the user (SGM580, min level 1) and opens the selection screen |
| 5 | The user enters the Teachers Base and presses Cmd07; the report job is submitted in the background |

---

## 3. User Stories

Short list -- full stories with acceptance criteria are in `STC597-User-Stories.md`.

| ID | Story |
|---|---|
| US-001 | Be authenticated as a School User before the screen opens |
| US-002 | Open the Teacher Master Listing selection screen |
| US-003 | Choose the Teachers Base, by typing or by search |
| US-004 | Submit the teacher master listing as a background batch job |
| US-005 | Return without submitting |

---

## 4. Business Rules

### BR-001: Entry is gated by a School User authentication check

**Rule:** STC597CL retrieves the signed-on user profile (RTVUSRPRF) and calls SGM580
with user group 'SCH', minimum level 1, and the program name 'STC597'. If the returned
cancel code is not 'OK', the controller ends immediately and the selection screen is
never opened.

**Business Impact:**
- Only registered School Users at access level 1 or above can use this module -- unlike
  the sibling report modules in this batch (STC591, STC626, STC595) which have no CLP
  auth gate.

Source: STC597CL.CLP lines 25-31 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL ...);
IF &CANCOD *NE 'OK' THEN GOTO END).

---

### BR-002: The Teachers Base is mandatory

**Rule:** The Teachers Base number cannot be blank (zero) when the selections are
accepted.

**Business Impact:**
- Fail: error "Teachers Base must not be blank !" is shown and the field must be
  completed.

Source: STC597.RPG lines 81-85 (BASE# = 0 -> ERR,1).

---

### BR-003: The Teachers Base must exist in the course base master

**Rule:** The entered (or searched) base number must exist in the course base master
(SGMBSE). If not found, the error is shown and the user must correct the number.

**Business Impact:**
- Fail: error "Teachers Base not exist, please check !" is shown.

Source: STC597.RPG lines 87-93 (CHAIN SGMBSE -> 98 -> ERR,2).

---

### BR-004: Cmd02 opens the course base search

**Rule:** Cmd02 (Search Base) launches the course base search program SGM539. Before the
call the sub-base, category and sub-category parameters are zeroed; SGM539 returns the
chosen base number and an 8-character short name, which is echoed on the screen beside
the base number. After the search returns, the base number is re-validated against the
course base master (BR-003 still applies).

**Business Impact:**
- Only the 3-digit base number is passed on to the report job; any sub-base/category/
  sub-category returned by the search is used for the echo only and does not narrow the
  report.

Source: STC597.RPG lines 62-77 (KB: zero SBSNUM/CATNUM/SCTNUM; CALL SGM539 PARM BASE#
SBSNUM CATNUM SCTNUM PASSIN; MOVEL PASSIN SGBSNM; CHAIN SGMBSE).

---

### BR-005: The listing runs as a background batch job produced by STC502

**Rule:** On accept, the controller resolves the target job queue from system option
8228 (via the shared option utility MENU16) and submits the report program STC502 as a
background job named STC502, passing the base number (as characters). A confirmation
message is shown via the job-queue message utility (MSGJOBQ, key 'STC502'). The user's
session returns immediately; the report is never produced inside the user's job.

**Detail:** Option 8228 (not the 9322 used by the STC591/STC626/STC595 report
modules) determines the job queue for this listing family. There is NO scheduling: the
job is always submitted immediately (no run at date/time fields exist on this screen).

Source: STC597CL.CLP lines 40-55 (MENU16 CTLQS 8228; SBMJOB CALL PGM(STC502)
PARM(&BASEC) JOB(STC502) JOBQ(&JOBQ); MSGJOBQ 'STC502').

---

### BR-006: Returning does not submit anything

**Rule:** Cmd01 (Return) sets the key code 'KA'; the controller detects it and ends
without submitting any job. No work files are created by this module, so there is
nothing to clean up.

Source: STC597.RPG lines 57-60 (KA -> XCMDKY 'KA'); STC597CL.CLP line 39 (IF &KEY1 *EQ
'KA' GOTO END).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Teacher Master Listing] --> B[Controller: SGM580 auth check SCH min level 1]
    B --> C{Auth OK?}
    C -->|No| D[End - screen never opens]
    C -->|Yes| E[Open selection screen SCRN1]
    E --> F{Which key?}
    F -->|Cmd01 Return| G[End - nothing submitted]
    F -->|Cmd02 Search Base| H[Course base search SGM539]
    H --> I[Base number and short name echoed]
    I --> E
    F -->|Cmd07 Accept| J{Base valid?}
    J -->|Blank| K[Error: Teachers Base must not be blank]
    J -->|Not in course base master| L[Error: Teachers Base not exist]
    K --> E
    L --> E
    J -->|Yes| M[Resolve job queue from option 8228 via MENU16]
    M --> N[Submit STC502 job STC502 immediately]
    N --> O[Show job queue confirmation message]
    O --> P[End; user session continues]
```

Narrative:

1. The menu option runs STC597CL; SGM580 authenticates the user ('SCH', min level 1).
2. If auth fails, the controller ends; otherwise STC597 displays SCRN1 with the
   Teachers Base field.
3. Cmd02 opens the course base search; Cmd01 returns; Cmd07 accepts.
4. On accept the base is validated (not blank; exists in SGMBSE).
5. On success the controller resolves the job queue (option 8228 via MENU16), submits
   STC502 as job STC502 immediately, shows the confirmation message, and ends.

---

## 6. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | Teachers Base (Cmd07) | Not blank | "Teachers Base must not be blank !" |
| V-002 | Teachers Base (Cmd07) | Exists in course base master | "Teachers Base not exist, please check !" |
| V-003 | User (entry) | Registered School User, min level 1 | Controller ends silently; screen never opens (SGM580) |

---

## 7. Data Entities

Business names are used below; the physical file name is shown in parentheses.

### Course Base Master (SGMBSE)

**Purpose:** Reference list of course bases. Read-only in this module. The entered base
is validated against it; the base number is passed to the report job.

| Business Field | Description | Rule in this module |
|---|---|---|
| Course Base Number | 3-digit base number (key) | Mandatory; must exist |
| Course Base Description | 40-char description | Not displayed; the search echo shows the 8-char short name |
| Short Name | 8-char short name | Echoed next to the number after a Cmd02 search |

### System Control (MENUCTL)

**Purpose:** Screen header data. Read once at program start; never updated.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC597CL | School User authority check ('SCH', min level 1) | Available |
| MENU16 | STC597CL | Read system option 8228 to resolve the report job queue | Available (CTLSRC) |
| MSGJOBQ | STC597CL | Show "job submitted" confirmation message | Available (CTLSRC) |
| STC502 | STC597CL (batch) | The actual teacher master listing report | Not found |
| SGM539 | STC597 (Cmd02) | Course base search | Available |
| DAT508 | STC597 | Retrieve screen system date with century | Available (CTLSRC) |
| DAT507 | STC597 | Date format conversion (DMY to YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMBSE | Read (chain) | Base validation |
| MENUCTL | Read (chain 1) | Screen header text |

No work files are created or written by this module.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called by STC597CL: user group 'SCH', minimum level 1, program name 'STC597'. Failure (CANCOD not 'OK') ends the controller before the screen opens |
| Access level | 1 (MINLVL declared as 1 in the CLP) |
| Data isolation | Not applicable -- no per-user work files in this module |
| Sensitive data | The report (teacher master listing) is produced by STC502; its own security is "Unable to determine from source code" |
| Menu name as PRGNM | The CLP passes its own name ('STC597') to SGM580 -- no PRGNM mismatch |

---

## 10. Error Messages

All messages are stored in a compile-time error array (15 positions, 60 characters
each). Positions 3-15 are unused.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Teachers Base must not be blank !" | Teachers Base zero on accept |
| ERR,2 | "Teachers Base not exist, please check !" | Teachers Base not in the course base master |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report program not in staging | STC502 (the teacher master listing) is not staged. Its report layout, the data it reads (presumably the teacher master restricted to the base) and its printer destination are "Unable to determine from source code." | BR-005 |
| Different job queue option | This module uses option 8228 for its job queue, not 9322 like the sibling report modules. If 8228 is not maintained, this listing goes to the default/undefined queue. | BR-005 |
| Search echo only | The Cmd02 search can return sub-base/category/sub-category, but only the base number is passed to the report; a user who searches a specific sub-base gets the FULL base listing. This may surprise users. | BR-004 |
| Point-in-time listing | There is no month or date parameter; the listing always reflects current data. Historical teacher listings are not possible from this module. | BR-005 |
| Silent auth failure | When SGM580 rejects the user, the controller simply ends (no explicit message from this module); the user sees the menu return. | BR-001 |
| No work file cleanup needed | Unlike sibling modules, nothing is created per session, so there is no cleanup risk. | -- |

---

## 12. Considerations for Modernisation

1. **Surface the sub-base scope.** If users expect a sub-base search to narrow the
   listing, pass the full base hierarchy to the report -- or document that the listing
   is always per base.
2. **Document the job queue option (8228)** alongside 9322 in the operations manual;
   two different options determine where teacher reports go.
3. **Confirm the auth minimum level (1)** is still the intended business level; the CLP
   declares it but it is easy to lose track of across the family.
4. **Replace the single-echo search pattern** (zeroed params + CALL + echo) with a
   reusable lookup component if other screens need the same base search.
5. **Use native date handling** for the header date display instead of DAT508/DAT507.
6. **Consider an on-screen count or preview** (number of teachers in the base) before
   submitting, so users can sanity-check the scope.

---

*End of STC597 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local source: STC597.RPG, STC597CL.CLP, STC597FM.DSPF*
*Document standard: Business View v2 | December 2026*
