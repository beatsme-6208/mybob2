# SMS To Non YMS Student
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the SMS To Non
YMS Student module (SST938) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user send a single, free-text SMS to one specified
handphone number (a non-YMS student). The user types the number and the message, confirms
with Cmd07, and the system checks the school SMS balance before handing the message to
the shared SMS sending program.

**DDS screen references:** SCRN1 (single record format: cellphone number, message text,
error line, command-key labels) -- confirmed from local read of
01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938FM.DSPF.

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

The SMS To Non YMS Student module (screen title "SMS To Non YMS Student") is a single-screen
module. The screen shows the cellphone number entry field, a multi-line "The following
message will be sent:" text area (up to 306 characters), an error line, and two command
keys: Cmd01 = Return and Cmd07 = Confirm Send.

On Confirm Send the system validates the number and the text, checks that the sending
school has an SMS balance record and a positive remaining balance, logs the send to a
per-session work file, and passes the message to the shared SMS sending program (source
type 'By Others', message type 'Frm School', recipient type ' ', school number of the
signed-in user's school).

| Property | Value |
|---|---|
| Module Name | SMS To Non YMS Student |
| Primary Program | SST938 |
| Controller | SST938CL |
| Screen File | SST938FM (record format SCRN1) |
| Primary Database Files | OPTIONE (SMS balance), SCHUALL1 (user school resolution), WRKLBL (send log work file) |
| Related Files | MENUCTL (System Control), MENUPRF (User Profile Preferences) |
| Business Area | Music School Administration -- Student / SMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number was not confirmed from source code.

Note: the staged controller (SST938CL) contains NO school-user authentication call (no
SGM580 and no GETUSR). Access is therefore enforced by the calling menu and IBM i object
authority only.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers SMS To Non YMS Student |
| 3 | Select the option; the controller prepares a per-session work-file member and launches the screen |
| 4 | The screen opens showing the message text area and the cellphone number field |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST938-User-Stories.md.

- **US-001:** Access the single-SMS send screen
- **US-002:** Send a free-text SMS to a non-YMS student's handphone
- **US-003:** Confirm that the school has SMS balance before sending
- **US-004:** Return without sending (Cmd01)

---

## 4. Business Rules

### BR-001: No In-Program Authentication Gate

**Rule:** The controller prepares a per-session work-file member (MBRGET), adds members to
WRKLBL and WRKLBLL1 (logical over WRKLBL), overrides both files to that member, calls the
screen program, then removes all overrides and zeroes both work members on exit. There is
no SGM580/GETUSR call in the staged controller, so there is no school-user authentication
gate inside this module; access is enforced by the calling menu and IBM i object authority.

**Business Impact:**
- The module can be launched by any user profile who can reach the menu option and run the
  controller program.

Source: SST938CL.CLP lines 9-23 (MBRGET, ADDMBR WRKLBL, ADDLFMBR WRKLBLL1, OVRDBF x2, CALL
SST938, DLTOVR *ALL, ZAPMBR x2).

---

### BR-002: Signed-In Profile Resolves to an Internal User Number and a Sending School

**Rule:** On startup the module reads the signed-in user profile. It resolves the internal
user number from the User Profile Preferences file (if the profile is not registered, the
internal user number is 0). It then looks up the user's school in the school-all (user
school) logical file using the internal user number with a fixed search flag of 'Y'; the
school number found becomes the "Send Sch" parameter passed to the SMS sender. If no row is
found, the school number is left at 0.

Source: SST938.RPG lines 31-42 (OPEN/CHAIN MENUCTL key 1; CHAIN MENUPRF by USERID, not
found -> INUSR# = 0; KEYPAL KLIST INUSR# + XCHDFS 'Y'; CHAIN SCHUALL1, not found ->
WTRNUM/STRNUM = 0).

---

### BR-003: Screen Date Is the Current System Date

**Rule:** The Date shown on the screen is the current system date obtained from the shared
date utility (DAT508) in day-month-year form and converted to year-month-day for internal
use.

Source: SST938.RPG lines 45-54 (CALL DAT508 PARM SCDATE; CALL DAT507 DMY -> YMD into WSYSD).

---

### BR-004: Cmd07 (Confirm Send) Is the Only Sending Path

**Rule:** The screen re-displays on every Enter. A send is attempted only when the Cmd07
(Confirm Send) indicator is on; in that pass all validation rules in BR-005 to BR-008 run
first, and only if every check passes is the SMS handed to the sending program.

Source: SST938.RPG lines 58 (SETON 71 Confirm Txn) and 61-132 (EXFMT SCRN1; validation chain
under indicator 71; MKT660 call after all checks).

---

### BR-005: The School SMS Balance Record Must Exist

**Rule:** Before any other validation, the system checks that the sending school (option
0183 of the system options file) has an SMS balance record. If the record does not exist,
"SMS bal qty record does not exist.Pls check with ITD." is shown and no send is attempted.

Source: SST938.RPG lines 68-73 (CHAIN OPTIONE 0183; not found -> ERR,4, GOTO SCR01).

---

### BR-006: Handphone Number Must Be Entered and Must Be a Valid Format

**Rule:** On Confirm Send the cellphone number must not be blank. It is then validated by
the shared mobile-format program CHKMBL; a number that fails the format check is rejected
with "Student Handphone input format is incorrect, please check."

**Business Impact:**
- Blank: "Student Handphone must be entered." and the number field is highlighted.
- Invalid format: "Student Handphone input format is incorrect, please check." and the
  number field is highlighted.

Source: SST938.RPG lines 75-89 (WHPNO IFEQ *BLANK -> ERR,7, indicator 22; CALL CHKMBL PARM
WHPNO, ERRHP# 'Y' -> ERR,6, indicator 22). The internal logic of CHKMBL is Unable to
determine from source code (not staged).

---

### BR-007: The Message Text Must Not Be Blank

**Rule:** The message text (up to 306 characters) must be entered. A blank text on Confirm
Send is rejected with "Please enter message text." and the text area is highlighted.

Source: SST938.RPG lines 91-96 (WMHTXT IFEQ *BLANK -> ERR,8, indicator 23) and DSPF line 40
(WMHTXT 306A, indicator 23 highlight).

---

### BR-008: The School SMS Balance Must Be Positive

**Rule:** On the send pass the current SMS balance for the school is read from the options
file. If the balance is zero or less, "SMS bal qty is not sufficient to send message." is
shown and no SMS is sent. The staged source does not show the balance being decremented
by this module.

Source: SST938.RPG lines 100-109 (CHAIN OPTIONE 0183 -> WBALN from CTLQNV field 103;
WBALN IFLE 0 -> ERR,5, GOTO SCR01).

---

### BR-009: The Send Is Logged to a Per-Session Work File

**Rule:** Immediately before the SMS is dispatched, a record carrying the destination
handphone number (plus the school number) is written to the WRKLBL work file (the member
created for this session by the controller). The complete layout and downstream use of
WRKLBL are Unable to determine from source code (work file not staged).

Source: SST938.RPG lines 112-114 (MOVEL WHPNO WSADD1; WRITER WRKLBL).

---

### BR-010: The SMS Is Dispatched by the Shared Sender MKT660

**Rule:** The assembled message (two segments: 256 characters and 203 characters) is passed
to the shared SMS sending program MKT660 with: message source '3' (By Others), message type
'SCH' (From School), the sending school number, source type ' ' (blank), and the two text
segments. What happens inside MKT660 (gateway, delivery status, balance decrement) is
Unable to determine from source code (MKT660 not staged).

Source: SST938.RPG lines 116-128 (MOVEL WMHTXT into ZMHTX1 256 and ZMHTX2 203; CALL MKT660
PARM '3', 'SCH', WTRNUM, ' ', ZMHTX1 256, ZMHTX2 203).

---

### BR-011: Cmd01 (Return) Exits Without Sending

**Rule:** Pressing Cmd01 (Return) at any time ends the program. The controller then removes
the file overrides and zeroes the two work members; no SMS is sent.

Source: SST938.RPG lines 65-66 (KA indicator -> GOTO END; SETON LR) and SST938CL.CLP lines
19-22.

---

### BR-012: Subroutine GETTXT Clears Sender Fields

**Rule:** A subroutine (GETTXT) that blanks two sender-name fields (school message name and
telephone name) runs on every send pass. Neither field is subsequently populated anywhere in
this program, so both are always blank when MKT660 is called.

Source: SST938.RPG lines 110 (EXSR GETTXT) and 136-139 (GETTXT BEGSR: MOVEL *BLANK MSGSCH 8,
MOVEL *BLANK MSGTEL 8; ENDSR).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: SMS To Non YMS Student] --> B[SST938CL: get work member, create WRKLBL and WRKLBLL1 members, override files]
    B --> C[SST938: resolve user number and sending school, set screen date]
    C --> D[SCRN1: cellphone number and message text open]
    D --> E{User action}
    E -- Cmd01 Return --> F[End, controller removes overrides and zeroes work members]
    E -- Enter --> D
    E -- Cmd07 Confirm Send --> G{School SMS balance record exists}
    G -- no --> H[Error: balance record does not exist] --> D
    G -- yes --> I{Handphone entered and valid format}
    I -- no --> J[Error: enter / invalid handphone] --> D
    I -- yes --> K{Message text present}
    K -- no --> L[Error: enter message text] --> D
    K -- yes --> M{SMS balance positive}
    M -- no --> N[Error: balance not sufficient] --> D
    M -- yes --> O[Write send log to WRKLBL]
    O --> P[Call MKT660 with source 3, type SCH, school number, two text segments]
    P --> Q[End; controller cleanup]
```

Narrative:

1. The user selects the module. SST938CL creates a per-session work-file member and
   overrides WRKLBL/WRKLBLL1 to it.
2. SST938 resolves the internal user number and the sending school number, then opens the
   single screen.
3. The user enters the handphone number and the free-text message and presses Cmd07.
4. The validation chain (balance record, number present and valid, text present, positive
   balance) runs; any failure re-displays with an error.
5. On success the send is logged to WRKLBL and MKT660 dispatches the message. The program
   ends and the controller cleans up the work member.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Confirm Send pass | School SMS balance record (option 0183) exists | "SMS bal qty record does not exist.Pls check with ITD." |
| V-002 | SCRN1 | Handphone number | Must not be blank (Confirm Send) | "Student Handphone must be entered." + highlight |
| V-003 | SCRN1 | Handphone number | Must pass CHKMBL format check (Confirm Send) | "Student Handphone input format is incorrect, please check." + highlight |
| V-004 | SCRN1 | Message text | Must not be blank (Confirm Send) | "Please enter message text." + highlight |
| V-005 | SCRN1 | SMS balance | Must be greater than 0 (Confirm Send) | "SMS bal qty is not sufficient to send message." |

---

## 7. Data Entities

### SMS Balance / System Options (OPTIONE)

**Purpose:** Carries, among other system options, the school SMS balance (read from field
position 103 of the option 0183 record). Read-only in this module. Full layout: Unable to
determine from source code (file source not staged).

### User School / School All (SCHUALL1)

**Purpose:** Maps an internal user number (with a search flag) to the user's school number.
Read-only. Used once at startup to obtain the sending school. Full layout: Unable to
determine from source code (file source not staged).

### User Profile Preferences (MENUPRF)

**Purpose:** Maps the signed-in user profile to the internal user number (0 when unknown).
Read-only.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the screen.
Read-only, single control record.

### Work Label File (WRKLBL, with logical WRKLBLL1)

**Purpose:** Per-session work file. The controller creates and later zeroes a member; the
screen program writes one send-log record (destination number, school) before the send.
Definition not staged: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | (not called by this module -- no auth gate) | Available (SCSRC) -- noted for contrast |
| SST938 | Main screen program | This module |
| MBRGET | Obtain work-file member name (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDMBR | Add member to work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDLFMBR | Add member to logical work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ZAPMBR | Zero a work-file member (controller cleanup) | Available (staged in _SUBPROGRAMS per README) |
| DAT508 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| CHKMBL | Mobile number format check | Not found |
| MKT660 | Shared SMS sending program (dispatches the message) | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| OPTIONE | Read (chain by option 0183) | SMS balance; definition not staged |
| SCHUALL1 | Read (chain by user number + flag) | Sending school resolution; definition not staged |
| MENUPRF | Read (chain by user profile) | User profile to internal user number |
| MENUCTL | Read (chain by key 1) | Screen header/footer |
| WRKLBL | Write (one send-log record per send) | Controller work file; definition not staged |
| WRKLBLL1 | Read/position only (logical over WRKLBL) | Controller work file; definition not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in program -- SST938CL contains no SGM580 or GETUSR call; access is enforced by the calling menu and IBM i object authority |
| Internal user number | Resolved from MENUPRF at startup; 0 when the profile is unknown |
| Sending school | Resolved from SCHUALL1 by internal user number with flag 'Y'; 0 when not found (the SMS is then sent with school number 0 -- see Known Gaps) |
| Write authority | The screen program writes only to the per-session WRKLBL work file |
| Failure behaviour | There is no in-program unauthorised-entry behaviour because no in-program check exists |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,4 | "SMS bal qty record does not exist.Pls check with ITD." | Option 0183 balance record missing on Confirm Send | Error line (row 20) |
| ERR,5 | "SMS bal qty is not sufficient to send message." | Balance is zero or less on Confirm Send | Error line |
| ERR,6 | "Student Handphone input format is incorrect, please check." | CHKMBL rejects the number | Error line |
| ERR,7 | "Student Handphone must be entered." | Number blank on Confirm Send | Error line |
| ERR,8 | "Please enter message text." | Message text blank on Confirm Send | Error line |

> **Note:** ERR,1 ("Please enter school number."), ERR,2 ("Please eneter a valid school
> number." -- typo as in source), and ERR,3 ("You are not authorised to access this school
> records.") are declared in the array but never assigned in the staged source of this
> program. They belong to a school-entry variant of this screen family: Unable to
> determine from source code.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No in-program authentication gate | The controller performs no SGM580/GETUSR check (unlike most sibling modules). Who may reach this menu option is controlled only by the menu/IBMi authority setup. | BR-001 |
| SMS sender not staged | MKT660 is the actual dispatcher; delivery mechanics, gateway, and any balance decrement are not documented from source. | BR-010 |
| Mobile check not staged | CHKMBL is called but not staged; the exact accepted formats are Unknown. | BR-006 |
| Balance record missing or zero | If option 0183 is absent the module simply cannot send; the school must be configured with ITD (error 4). The staged source does not decrement the balance. | BR-005, BR-008 |
| School resolution can yield 0 | If SCHUALL1 has no row for the signed-in user, the send goes out with school number 0 and the balance check runs against option 0183; the downstream effect is Unable to determine from source code. | BR-002 |
| Unused error texts | ERR,1 to ERR,3 (school number entry/authorisation) are declared but unused, suggesting a related screen variant that takes a school input. | BR-002 |
| Program header says "Reminder of Trial Lesson" | The RPG header comment names the program "Reminder of Trial Lesson" while the menu, screen, and CLP all say "SMS To Non YMS Student"; the header is stale relative to the delivered function. | -- |

---

## 12. Considerations for Modernisation

1. **Add an explicit authentication gate.** Introduce the standard SGM580 school-user check
   (or equivalent) in the controller so access is not solely menu-driven.

2. **Recover or rebuild the SMS chain.** MKT660 (sender) and CHKMBL (format check) must be
   located or rewritten before migration can guarantee identical delivery behaviour,
   including how the SMS balance is decremented.

3. **Guard the school resolution.** Reject the send (or require a school entry) when the
   user's school cannot be resolved, instead of dispatching with school number 0.

4. **Make the balance configurable per school** (it currently lives in a fixed option
   record 0183 field).

5. **Replace shared date utilities** (DAT508, DAT507) with native IBM i RPG IV date
   handling.

6. **Clean up unused error texts and the stale program header** so the source matches the
   delivered function.

---

*End of SST938 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938FM.DSPF*
*Business rules traced to local staged source: SST938.RPG, SST938CL.CLP, SST938FM.DSPF*
*Provenance: S596 -- copied+adapted from S586 set (same program SST938 under two S Nos); S-No metadata updated*
*Document standard: Business View v2 | December 2026*
