# Teacher Class Relief Entry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Class Relief Entry module (STC721) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The Teacher Class Relief Entry module lets an authorised teacher (or administrator)
select a teacher leave application and proceed to the class relief entry screens. The
module itself is a thin selector screen: the user supplies a Leave Application number
(by typing it or by searching), the module validates it against the Leave Application
master, and then hands control to the relief entry detail program (STC722).

**DDS screen references:** SCRN1 (Leave Application number entry / search trigger) --
confirmed from local read of 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\STC721FM.DSPF.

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

The program header describes STC721 as "Teacher Medical Leave Class Relief Entry"
(created 12 Mar 2013; display header text changed 15 Oct 2014). It is the entry point
into the class relief process for a teacher who is on leave: a relief (replacement)
teacher must be arranged for each class affected by the leave.

The module provides a single screen (SCRN1) with one input field -- the Leave
Application number -- and two ways to supply it:

- **Cmd02 (Search Application#):** opens the leave application search (STC720), which
  returns a selected application number.
- **Direct entry:** the user types the Leave Application number.

In both cases the module validates the number against the Leave Application master
(STCAPL): the number must not be blank, the application must exist, and the application
must not be VOIDED. Once validation passes, the module calls the relief entry detail
program (STC722), passing the logged-in user's teacher number and the validated
application number.

| Property | Value |
|---|---|
| Module Name | Teacher Class Relief Entry |
| Primary Program | STC721 |
| Controller | STC721CL |
| Screen File | STC721FM |
| DDS Record Formats | SCRN1 (Leave Application number entry) |
| Primary Database File | STCAPL -- Leave Application (read-only, chain by application number) |
| Related Files | MENUCTL (System Control -- screen header/footer text) |
| Called Programs | STC720 (application search), STC722 (relief entry detail), DAT507 / DAT508 (date utilities), SGM580 (auth, in CLP) |
| Business Area | Music School Administration -- Teacher Leave / Class Relief |

---

## 2. How to Access This Module

This module is accessed from the Teacher Leave / Class Relief area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Class Relief Entry |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program name 'STC721') |
| 5 | If authorised, the Teacher Class Relief Entry screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC721-User-Stories.md.

- **US-001:** Secure access to Teacher Class Relief Entry
- **US-002:** Select a leave application by search (Cmd02)
- **US-003:** Select a leave application by direct number entry
- **US-004:** Proceed to class relief entry for a validated application (Cmd07)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account (access level 1 or higher)
can open this module.

**Detail:** The CL controller (STC721CL) retrieves the IBM i user profile and calls
SGM580 with program name 'STC721' and minimum level 1 before launching STC721. If the
check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the School User's teacher number is returned and SCRN1 opens.
- Fail: the program exits silently and the user returns to the calling menu.

Source: STC721CL.CLP lines 20-29 (RTVUSRPRF, CALL SGM580 PARM('SCH' user 1 ... 'STC721'), IF &CANCOD *NE 'OK' GOTO END, CALL STC721 PARM(&INNBR)).

---

### BR-002: Leave Application Number Cannot Be Blank

**Rule:** A Leave Application number must be supplied before the module will proceed.

**Detail:** If the Leave Application number field is zero/blank when the user accepts
(Cmd07) or when a search returns nothing, the error message "Leave Application# must
not be BLANK !" is displayed in red on the screen.

Source: STC721.RPG lines 76-80 and 56/76 (MAPP# IFEQ 0 -> MOVELERR,1 -> SETON 21 -> GOTO START); message table line 112 (ERR 01).

---

### BR-003: Leave Application Must Exist in the Leave Application Master

**Rule:** The entered or searched Leave Application number must correspond to an
existing application record.

**Detail:** The module chains the Leave Application master (STCAPL) on the entered
number. If no record is found, the error message "Leave Application# is not exist,
please check !" is displayed.

Source: STC721.RPG lines 57/82 (CHAIN STCAPL, result indicator 98), lines 58-62 / 83-87 (98 -> MOVELERR,2 -> SETON 21); message table line 113 (ERR 02).

---

### BR-004: VOIDED Leave Applications Are Blocked

**Rule:** A leave application whose status is VOIDED ('V') cannot be used for relief
entry.

**Detail:** After the record is found, its status field is checked. If the status is
'V', the error message "Leave Application batch is VOIDED, not allowed to proceed!" is
displayed and processing stops. Only non-void applications proceed.

Source: STC721.RPG lines 64-68 and 89-93 (SAPSTS IFEQ 'V' -> MOVELERR,04 -> SETON 21 -> GOTO START); message table line 115 (ERR 04).

---

### BR-005: Search (Cmd02) Delegates to the Application Search Program

**Rule:** Cmd02 opens the leave application search; the picked application is validated
by the same rules as direct entry.

**Detail:** On Cmd02 the module calls STC720 passing the Leave Application number
field, which STC720 fills with the user's selection. A return of zero means nothing was
selected (error 01). A returned number is then chained and validated exactly as in
BR-003 / BR-004. An earlier search call to STC723 is commented out in the source.

Source: STC721.RPG lines 50-74 (KB block: CALL 'STC720' PARM MAPP#; validation; GOTO NEXTS), line 53 (commented-out CALL 'STC723').

---

### BR-006: Class Relief Entry Is Delegated to STC722

**Rule:** This module performs no relief entry processing itself; the detail screens
are provided by STC722.

**Detail:** When a valid, non-void application is selected (via Cmd02, or via Cmd07 on
a directly entered number), the module calls STC722 with two parameters: the logged-in
user's teacher number and the validated Leave Application number. STC722's internal
behaviour is not staged.

Source: STC721.RPG lines 98-104 (NEXTS: CALL 'STC722' PARM INNUMB PARM MAPP#, GOTO START).

---

### BR-007: Teacher Number Comes from the Authenticated School User

**Rule:** Relief entry is always performed for the teacher linked to the logged-in
school user profile.

**Detail:** The CL controller initialises the teacher number variable to zero and passes
it to SGM580, which returns the school user's teacher number; that value is passed to
STC721 as its single program parameter (INNUMB) and forwarded to STC722.

Source: STC721CL.CLP lines 8/21-22/29 (&INNBR VALUE(0), CALL SGM580 PARM ... &INNBR ..., CALL STC721 PARM(&INNBR)); STC721.RPG lines 23-24 (*ENTRY PLIST PARM INNUMB).

---

### BR-008: Cmd01 Returns; Enter Alone Only Redisplays

**Rule:** Cmd01 exits the module. Pressing Enter without a command key re-displays the
screen after validating the number silently -- it does not proceed to relief entry.

**Detail:** Cmd01 sets the exit path. After validation succeeds on a non-Cmd02 screen
refresh, the program returns to the display step unless Cmd07 (Accept) was pressed;
only then is STC722 called.

Source: STC721.RPG line 47 (KA GOTO END), line 96 (NKG GOTO START), lines 98-104 (NEXTS reached only when validation passes and a command key was pressed).

---

### BR-009: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

**Rule:** The system date shown on the screen is converted for display.

**Detail:** At start-up the module calls DAT508 (century-inclusive date) and DAT507 to
convert the date from day/month/year display form to year/month/day stored form, and
displays the result in the Date field.

Source: STC721.RPG lines 30-38 (CALL 'DAT508' PARM SCDATE; CALL 'DAT507' DMY->YMD; Z-ADD OTDATE CURDTE); STC721FM.DSPF line 39 (SCDATE 8Y 0O at 1,71 with edit word '  /  /    ').

---

### BR-010: Screen Header and Footer Text Come from System Control

**Rule:** The screen title/control text is maintained centrally.

**Detail:** The record format chains the System Control file (MENUCTL) at start-up and
the display file references its control fields for the header (CTLCTR) and footer
(CTLSCR) lines.

Source: STC721.RPG line 26 (CHAIN MENUCTL 99); STC721FM.DSPF lines 21, 28 (REFFLD(CTLCTR MENUCTL), REFFLD(CTLSCR MENUCTL)).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module SCRN1] --> B{Cmd01 Return}
    B -->|yes| Z[End program]
    B -->|no| C{Cmd02 Search Application Number}
    C -->|yes| D[Call STC720 leave application search]
    D --> E{Application number returned}
    E -->|zero| F[Error: Leave Application number must not be blank]
    E -->|returned| G[Chain leave application master]
    G --> H{Record found}
    H -->|no| I[Error: Leave application does not exist]
    H -->|yes| J{Status is VOIDED}
    J -->|yes| K[Error: batch VOIDED not allowed to proceed]
    J -->|no| N[Call STC722 relief entry detail with teacher number and application number]
    C -->|no| L{Application number entered and valid}
    L -->|blank| F
    L -->|not found| I
    L -->|voided| K
    L -->|valid, Cmd07 Accept| N
    L -->|valid, Enter only| A
    F --> A
    I --> A
    K --> A
    N --> A
```

---

## 6. Validation Rules

| # | Field / Action | Condition | On Failure |
|---|---|---|---|
| V-001 | Leave Application number (Cmd02 result or direct entry) | Must not be blank/zero on Accept or after search | Error 01: "Leave Application# must not be BLANK !" |
| V-002 | Leave Application number | Must exist in the Leave Application master (STCAPL) | Error 02: "Leave Application# is not exist, please check !" |
| V-003 | Leave Application status | Must not be 'V' (VOIDED) | Error 04: "Leave Application batch is VOIDED, not allowed to proceed!" |

Errors are shown in red in the on-screen message field; the screen then redisplays.

---

## 7. Data Entities

### Leave Application (STCAPL)

Header record of a teacher leave application. Read-only in this module (chain by
application number). Fields used by STC721: application number (key), status.
Additional fields (teacher number, leave type, start/end dates, day/hour flag, audit
fields) are proven by the sibling module STC772's staged source; the STCAPL record
definition itself is not staged.

### System Control (MENUCTL)

Screen header/footer control text, chained at start-up.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC721CL | School User authority check (min level 1); returns teacher number | Available (SCSRC) |
| STC720 | STC721 (Cmd02) | Leave application search; fills the application number | Not found |
| STC722 | STC721 (NEXTS) | Class relief entry detail (receives teacher number + application number) | Not found |
| STC723 | STC721 -- CALL is commented out | Replaced search program (inference; see Known Gaps) | Not found |
| DAT508 | STC721 | Century-inclusive system date | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC721 | Date format conversion (DMY <-> YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STC721FM | Workstation | Screen SCRN1 |
| STCAPL | Read (chain by application number) | Validate leave application existence and status |
| MENUCTL | Read (chain) | Screen control text |

---

## 9. Security and Authorization

Authentication is performed by the CL controller: it retrieves the IBM i user profile,
calls SGM580 ('SCH', user profile, minimum level 1, program name 'STC721'), and exits
silently if the returned cancellation code is not 'OK'. SGM580 also returns the school
user's teacher number, which is passed to STC721 and forwarded to STC722 -- relief
entry is therefore always tied to the authenticated teacher.

Source: STC721CL.CLP lines 20-29.

---

## 10. Error Messages

All messages are defined in the program's message table and shown in red on SCRN1.

| Code | Message (verbatim) | Trigger |
|---|---|---|
| 01 | Leave Application# must not be BLANK ! | Number blank/zero on Accept, or search returned nothing |
| 02 | Leave Application# is not exist, please check ! | No STCAPL record for the number |
| 03 | Student Not exist, please check ! | Defined in the message table but never referenced by this program |
| 04 | Leave Application batch is VOIDED, not allowed to proceed! | STCAPL status = 'V' |
| 05 | Pls check who is accessing student before pressing Cmd 05. | Defined in the message table but never referenced by this program |

---

## 11. Known Gaps and Business Risks

- **STC720 and STC722 are not staged.** The search behaviour and the relief entry
  detail processing cannot be documented from source. Where their internals matter,
  this document says "Unable to determine from source code."
- **STC723 call is commented out** (line 53, marked with ***). Inference (flagged, not
  fact): STC723 was an earlier search program replaced by STC720. Unable to confirm
  STC723's role from source code.
- **Unused messages 03 and 05** reference students and a "Cmd 05" access check that
  this screen does not offer. They appear to be leftovers from a shared message block;
  no behaviour is attached to them in this program.
- **Error 05 mentions "Cmd 05"** but the screen defines only Cmd01/Cmd02/Cmd07.
- The exact menu option number for this module was not confirmed from source code.

---

## 12. Considerations for Modernisation

- The selector screen is a good candidate for consolidation with the search screen:
  today the user must either search (Cmd02) or know the application number.
- Validation (existence + not voided) is duplicated on the Cmd02 and Cmd07 paths; a
  modern service layer would validate once.
- STCAPL status handling is a single-character code ('V' checked here); a status
  reference table would make the domain explicit.
- The commented-out STC723 call and unused error messages should be cleaned up during
  migration.
- The teacher number dependency on SGM580's return value should be re-expressed as an
  explicit session context in any replacement architecture.