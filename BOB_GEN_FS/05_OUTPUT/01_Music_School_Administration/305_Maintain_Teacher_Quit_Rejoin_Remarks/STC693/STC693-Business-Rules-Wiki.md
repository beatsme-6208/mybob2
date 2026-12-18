# Maintain Tchr Quit/Rejoin Remarks
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Maintain Tchr Quit/Rejoin Remarks module (STC693) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide
sufficient evidence to make a definitive claim.

This module is a thin entry point for a larger function. STC693 (the program
documented here) presents a single screen where the user identifies a teacher,
validates that the teacher exists and that the teacher has a Quit/Rejoin Remarks
record, and then hands the confirmed teacher over to a second program (STC694)
which carries out the actual maintenance of the quit/rejoin remarks. STC693 itself
performs NO writes to any database file; it is a validated hand-off.

**Important scope note:** the actual maintenance screen (where the remarks are
entered or changed) belongs to STC694, whose source is not staged. Everything in
this document is provable from STC693CL, STC693, and STC693FM; the detailed
behaviour of the maintenance screen is marked "Unable to determine from source
code" where applicable.

**DDS screen references:** SCRN1 (entry and validation) -- the only record format --
confirmed from local read of
01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693FM.DSPF.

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

The Maintain Tchr Quit/Rejoin Remarks module lets users open the maintenance screen
for a teacher's quit/rejoin remarks. Before the maintenance screen is opened, this
module (STC693) acts as a gate:

- the teacher number is entered (or picked from the teacher search);
- the teacher must exist in the Teacher Master;
- the teacher must already have a Quit/Rejoin Remarks record;
- on success (Cmd07), the internal user number, the teacher number, and the
  teacher name are passed to the maintenance program STC694.

STC693 opens four files: the work-station screen, the system header file, the
Teacher Master (read-only), and the Quit/Rejoin Remarks file (read-only). It
performs no insert, update, or delete anywhere; all writes for this feature happen
in STC694 (source not staged).

| Property | Value |
|---|---|
| Module Name | Maintain Tchr Quit/Rejoin Remarks |
| Primary Program | STC693 |
| Controller | STC693CL |
| Screen File | STC693FM |
| DDS Record Formats | SCRN1 (entry and validation, the only format) |
| Next Program | STC694 -- maintenance of the Quit/Rejoin Remarks (source not staged) |
| Primary Database File | STCMSA -- Teacher Quit/Rejoin Remarks (existence check only in STC693; written by STC694) |
| Related Files | STCMST (Teacher Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Maintain Tchr Quit/Rejoin Remarks |
| 3 | Select the option |
| 4 | The controller retrieves the OS user ID, then calls the access-check program SGM580 (area 'SCH', minimum level 1, program 'STC693') |
| 5 | If the access check does not return 'OK', the controller ends silently (the user returns to the menu with no explanation) |
| 6 | If the access check returns 'OK', STC693 is called with the internal user number |
| 7 | The entry screen (SCRN1) opens with a blank Teacher Number field |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC693-User-Stories.md.

- **US-001:** Open the module (access-checked)
- **US-002:** Search a teacher (Cmd02)
- **US-003:** Validate a teacher for remarks maintenance (Enter / Cmd07 checks)
- **US-004:** Accept and open the remarks maintenance screen (Cmd07, STC694)
- **US-005:** Maintain the quit/rejoin remarks (STC694 scope -- detailed screen not staged)

---

## 4. Business Rules

### BR-001: Access Is Checked With A Standard Minimum Level

**Rule:** The controller (STC693CL) retrieves the current OS user ID and calls the
shared access-check program SGM580 with the school area code, the user ID, minimum
level 1, and the program name 'STC693'. If the check does not return 'OK', the
controller ends; the user simply returns to the menu.

**Business Impact:**
- Only school users whose access permits this module (minimum level 1) can reach it.
- Rejection is silent: no message is shown when access is denied.

Source: STC693CL.CLP lines 20-23 (RTVUSRPRF RTNUSRPRF(&ASUSR); CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) with
&MINLVL = 1 and &PRGNM = 'STC693'; IF &CANCOD *NE 'OK' THEN(GOTO CMDLBL(END))).

---

### BR-002: STC693 Performs No Writes -- It Is A Validated Hand-Off

**Rule:** STC693 opens its three database files read-only and contains no insert,
update, or delete operation. The program's only effect is to validate the teacher
and then call the maintenance program STC694 with the internal user number, the
teacher number, and the teacher name. All changes to the quit/rejoin remarks are
made by STC694.

**Business Impact:**
- This module cannot by itself alter any data.
- The scope of what can be changed, and how, is defined in STC694: Unable to
  determine from source code (STC694 not staged).

Source: STC693.RPG file specifications (lines 8-10: MENUCTL IF, STCMST IF K,
STCMSA IF K -- all input only) and the single program effect, CALL 'STC694'
(lines 95-98).

---

### BR-003: The Audit Identity Passed On Is The Authenticated Internal User Number

**Rule:** Because access is checked with SGM580 (BR-001), the internal user number
returned by SGM580 (&INNBR) is passed to STC693 and on to STC694. Whatever audit
stamping STC694 performs is based on this authenticated number, so the identity is
reliable for users who pass the access check.

Source: STC693CL.CLP line 29 (CALL PGM(STC693) PARM(&INNBR)); STC693.RPG lines
21-22 (PARM INNUMB 50) and 96 (PARM INNUMB to STC694).

---

### BR-004: A Single Screen Captures The Teacher Number

**Rule:** The module presents one screen (SCRN1). The only input field is the
Teacher Number (5-digit, zero-edited). The teacher's display name is shown as
output once a valid teacher is confirmed. There is no record browsing on this
screen (see BR-009).

Source: STC693FM.DSPF lines 47-51 (TCHNUM 5Y 0 input at 8,27; TNAME 40A output at
8,33); STC693.RPG (single EXFMT SCRN1 at line 33).

---

### BR-005: Teacher Number Is Mandatory

**Rule:** On both Enter and Cmd07, if the Teacher Number is zero (blank on the
screen), the entry is rejected.

**Business Impact:**
- Fail: "Teacher Number cannot be blank !" with the Teacher Number field
  highlighted.

Source: STC693.RPG lines 60-65 (TCHNUM IFEQ 0 -> ERR,1, indicator 21, GOTO START).

---

### BR-006: The Teacher Must Exist In The Teacher Master

**Rule:** The Teacher Number is looked up in the Teacher Master. If it is not
found, the entry is rejected. If it is found, the display name is assembled from
the teacher's three name parts (via the shared name program SST508).

**Business Impact:**
- Fail: "Teacher not exist, please check !" with the Teacher Number field
  highlighted.

Source: STC693.RPG lines 67-80 (CHAIN STCMST; not found -> ERR,2, indicator 21;
found -> CALL SST508 with STFNAM 12, STLNAM 16, STONAM 16 into TNAME).

---

### BR-007: The Teacher Must Already Have A Quit/Rejoin Remarks Record

**Rule:** After the teacher existence check passes, the Quit/Rejoin Remarks record
of the teacher is looked up. If no record exists for this teacher, the entry is
rejected -- the maintenance screen cannot be opened for a teacher who has no
remarks record yet.

**Business Impact:**
- Fail: "Teacher has no Quit/Rejoin Remarks to maitain !" (wording as in source,
  including the spelling) with the Teacher Number field highlighted.
- Consequence: records in this area are created elsewhere in the system (for
  example, when a teacher quits or rejoins); this module only maintains existing
  records. (The creating module is outside this batch: Unable to determine from
  source code.)

Source: STC693.RPG lines 82-87 (CHAIN STCMSA; not found -> ERR,3, indicator 21,
GOTO START).

---

### BR-008: Cmd07 Accepts And Hands Over To The Maintenance Program

**Rule:** When Cmd07 (Accept) is pressed and all three validations pass, STC694 is
called with the internal user number, the teacher number, and the teacher name.
When plain Enter is pressed instead, the same validations run (so the user can see
any error) but STC694 is NOT called and the entry screen re-displays.

**Business Impact:**
- Cmd07 is the only action that opens the remarks maintenance screen.
- The maintenance screen's behaviour is defined in STC694: Unable to determine
  from source code (STC694 not staged).

Source: STC693.RPG lines 89 (NKG GOTO START -- plain Enter stops after
validation), 93-100 (NEXTS tag: CALL STC694 PARM INNUMB, TCHNUM, TNAME; GOTO
START).

---

### BR-009: The Roll Keys Are Declared But Do Nothing

**Rule:** The display file declares the roll-up and roll-down key functions, but
the program contains no handlers for them. Pressing the roll keys on this screen
has no effect -- there is no browsing of teachers or of remarks records here.

Source: STC693FM.DSPF lines 9-10 (ROLLUP(88), ROLLDOWN(89)) with no 88/89
processing anywhere in STC693.RPG.

---

### BR-010: Teacher Search (Cmd02) -- Cancel Returns To The Entry Screen

**Rule:** Cmd02 (Search Teacher) opens the shared teacher search program STC501.

- If the user cancels the search (no teacher returned): the entry screen
  re-displays with the Teacher Number unchanged (the search is not re-opened).
- If the user picks a teacher: the Teacher Number is filled and the same
  validation chain runs (teacher existence, name resolution, remarks-record
  existence). The user is then on the entry screen and must press Cmd07 to open
  the maintenance screen.
- If the picked teacher number is not found in the Teacher Master (a data
  anomaly): no error message is shown on this path; the name is left blank and
  the entry screen re-displays.

Source: STC693.RPG lines 42-58 (KB DO: CALL STC501 PARM TCHNUM; TCHNUM zero ->
GOTO START; else CHAIN STCMST; not found -> SST508 with blank parts -> GOTO
START; found -> fall through to the common validation).

---

### BR-011: Error Handling Is Screen-Level With Field Highlighting

**Rule:** All validation failures are shown on the error line (row 19, red) with
the Teacher Number field highlighted (reverse video plus protected, so the user
must change it). The user corrects and retries; nothing is ever written by this
program. The error message line and the highlight indicators are reset at the
start of every screen pass.

Source: STC693.RPG lines 34-35 (MOVEA '0000000' *IN,21 clears the highlight
indicator group; MOVEL *BLANKS ERROR) and lines 62, 70, 84 (ERROR loads with
SETON 21).

---

### BR-012: Screen Header And Date/Time

**Rule:** The screen shows the centred system name and the screen title from the
System Control record, the current date with century (day/month/year display,
via the shared DATE10 utility) and the current time in the top right. The
System Control chain failure is silent (no header rather than an error).

Source: STC693.RPG lines 24-30 (CHAIN MENUCTL with indicator 99, no error path;
CALL DATE10 PARM SCDATE; TIME TTIME); STC693FM.DSPF lines 19-39.

---

### BR-013: The Maintenance Screen (STC694) Scope

**Rule:** What happens after the hand-off -- the remarks fields, their
validation, the save and delete behaviour, and the audit details -- is defined
entirely by STC694.

**Business Impact:**
- Unable to determine from source code (STC694 not staged).

Source: the only evidence in the staged batch is the hand-off call itself
(STC693.RPG lines 95-98).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Maintain Tchr Quit/Rejoin Remarks] --> B[STC693CL: get OS user ID, call SGM580 area SCH min level 1 program STC693]
    B --> B2{Access check returned OK?}
    B2 -- no --> C[Controller ends silently, user returns to menu]
    B2 -- yes --> D[STC693 called with internal user number, SCRN1 opens blank]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 Search Teacher --> G[Open teacher search STC501] --> G2{Teacher picked?}
    G2 -- no, cancel --> D
    G2 -- yes --> H
    E -- Enter or Cmd07 --> H{Teacher number non-zero?}
    H -- no --> I[Error: Teacher Number cannot be blank, field highlighted] --> D
    H -- yes --> J{Teacher exists in Teacher Master?}
    J -- no --> K[Error: Teacher not exist, please check, field highlighted] --> D
    J -- yes --> L{Teacher has a Quit/Rejoin Remarks record?}
    L -- no --> M[Error: Teacher has no Quit/Rejoin Remarks to maitain, field highlighted] --> D
    L -- yes --> N{Cmd07 pressed?}
    N -- no, plain Enter --> D
    N -- yes --> O[Call STC694 with internal user number, teacher number, teacher name]
    O --> P[STC694 maintenance screen -- source not staged, behaviour Unable to determine from source code]
```

Narrative:

1. The user selects the module from the menu. STC693CL retrieves the OS user ID
   and runs the SGM580 access check (school area, minimum level 1, program
   'STC693'). If the check fails, the user silently returns to the menu.
2. SCRN1 opens blank. The user may: exit (Cmd01); search a teacher (Cmd02,
   STC501); or key in a Teacher Number and press Enter (validate only) or Cmd07
   (validate and continue).
3. The validation chain runs in order: teacher number present, teacher exists,
   teacher has a remarks record. Any failure shows the message and highlights the
   Teacher Number field; the user corrects and retries.
4. On Cmd07 with all checks passed, STC694 is called with the internal user
   number, the teacher number, and the resolved teacher name. The entry screen
   re-displays afterwards (the program loops; the return point from STC694 is the
   entry screen).

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter or Cmd07) | Must not be zero | "Teacher Number cannot be blank !" |
| V-002 | SCRN1 | Teacher Number (Enter or Cmd07) | Must exist in Teacher Master (STCMST) | "Teacher not exist, please check !" |
| V-003 | SCRN1 | Teacher Number (Enter or Cmd07) | Must have a Quit/Rejoin Remarks record (STCMSA) | "Teacher has no Quit/Rejoin Remarks to maitain !" |

All three checks run in order on both the plain-Enter and the Cmd07 paths. The
only difference between the two paths is that plain Enter stops after validation
while Cmd07 continues to the STC694 call.

---

## 7. Data Entities

### Teacher Quit/Rejoin Remarks (STCMSA)

**Purpose:** The record holding a teacher's quit/rejoin remarks. STC693 performs
an existence check on it only; the actual maintenance is done by STC694.

| Business Field Name | Description | Rule |
|---|---|---|
| Teacher Number | Links the record to a teacher | Chained by this module; one record per teacher expected from the single-record existence check |

The complete layout, field list, and key definitions: Unable to determine from
source code (STCMSA file source is not staged).

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the
teacher number and resolve the display name (via SST508).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen title shown on the
screen. Read-only.

---

## 8. External Interfaces

### Programs Called By This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (controller; area 'SCH', min level 1, program 'STC693') | Available (SCSRC) |
| STC693 | This module (called by the controller with the internal user number) | This module |
| STC501 | Teacher search popup (Cmd02) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC694 | Quit/Rejoin Remarks maintenance (Cmd07 hand-off; parms: internal user number, teacher number, teacher name) | Not found |
| SST508 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century (DDMMYYYY) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCMSA | Read (existence check only) | Primary entity of the feature; written by STC694 (not staged) |
| STCMST | Read | Teacher existence check and name resolution |
| MENUCTL | Read | Screen header text |

No file is opened for update by STC693; no printer file is used in this module.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, area 'SCH', minimum level 1, program 'STC693'; silent rejection on failure (return to menu) |
| User identity | Internal user number returned by SGM580 (&INNBR), passed to STC693 and on to STC694 |
| Write authority | None in STC693 (all files read-only); all writes are in STC694 |
| Delete | Not present in STC693; in STC694: Unable to determine from source code |
| Concurrent use | No lock handling in STC693 (no writes); in STC694: Unable to determine from source code |

---

## 10. Error Messages

The compile-time array declares 15 elements of 60 characters, but only 3 messages
are assigned and used in this program.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Teacher Number cannot be blank !" | Teacher Number is zero |
| ERR,2 | "Teacher not exist, please check !" | Teacher not found in Teacher Master |
| ERR,3 | "Teacher has no Quit/Rejoin Remarks to maitain !" (spelling as in source) | No Quit/Rejoin Remarks record for the teacher |

The remaining 12 declared elements are unused in this program.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Maintenance screen source missing | STC694 (the actual remarks maintenance) has no staged source; the fields, validations, save/delete behaviour, and audit of the feature cannot be documented or re-implemented from staging alone. | BR-013 |
| Silent access denial | When SGM580 rejects the user, the controller ends with no message; the user is not told why the module did not open. | BR-001 |
| Record must already exist | Teachers without a remarks record cannot be opened here; if such records are normally created by other processes, a missing record produces a confusing error to first-time users. | BR-007 |
| No browsing on the entry screen | The declared roll keys do nothing; a long list of teachers can only be reached through the Cmd02 search. | BR-009 |
| Search anomaly path shows no error | If STC501 returns a number that is not in the Teacher Master, the search path shows a blank name and no error message (the common validation path would show the error, but the search path returns to the screen first). | BR-010 |
| Primary file definition missing | The STCMSA physical file source is not staged; the complete record layout and key definitions cannot be confirmed. | BR-007, BR-013 |
| Shared date/name/search dependencies | DATE10, SST508, and STC501 are external shared programs required for date display, name resolution, and the search screen. | BR-006, BR-010, BR-012 |

---

## 12. Considerations for Modernisation

1. **Recover or rebuild the missing artifacts.** STC694 (the maintenance screen)
   and the STCMSA file definition must be located or rebuilt before any migration
   can guarantee identical behaviour for this feature.

2. **Explain access denial.** A message on SGM580 failure (or the standard menu
   behaviour used elsewhere) would remove the silent rejection.

3. **Remove the dead roll keys.** Either implement a browse or drop the ROLLUP /
   ROLLDOWN declarations so the screen does not advertise keys that do nothing.

4. **Unify the search error path.** The path where a picked teacher number is not
   in the Teacher Master should use the same error message as the direct-entry
   path.

5. **Trim the error table.** 12 of the 15 declared error slots are unused; a
   modern rewrite should declare only what is used.

6. **Replace shared date and name utilities with built-ins.** DATE10 and the
   SST508 name assembly can be replaced by native date handling and simple string
   concatenation.

7. **Fix the message spelling.** "maitain" in ERR,3 should be corrected to
   "maintain" when the module is revisited.
