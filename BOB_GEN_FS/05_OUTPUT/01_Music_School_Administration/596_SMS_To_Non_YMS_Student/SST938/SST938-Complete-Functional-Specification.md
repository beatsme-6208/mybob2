# SST938 -- SMS To Non YMS Student
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Fig 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Fig 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.7 / 9A.2 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The SMS To Non YMS Student module (SST938 / SST938CL) lets an authorised school user send a
single, free-text SMS to one specified handphone number (a non-YMS student). The user types
the number and the message on a single screen, confirms with Cmd07, and the system validates
the number and text, checks the school SMS balance, logs the send to a per-session work
file, and hands the message to the shared SMS sending program (MKT660).

### 1.1 Source Files Analyzed

| File | Type | Staged Path |
|---|---|---|
| SST938CL.CLP | CL Controller | 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938CL.CLP |
| SST938.RPG | Main screen RPG | 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938.RPG |
| SST938FM.DSPF | Display File | 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938FM.DSPF |

### 1.2 Scope

This specification covers the staged sources only. The internal behaviour of MKT660 (the SMS
dispatcher), CHKMBL (mobile format check), MBRGET/ADDMBR/ADDLFMBR/ZAPMBR (work-member
utilities), and the layout of the OPTIONE / SCHUALL1 / WRKLBL files is Unable to determine
from source code (those files/programs are not staged in the same form, or their internal
logic is not traceable). The controller chain is documented at its interface only.

---

## 2. Program Overview

### 2.1 SST938CL -- CL Controller

**Purpose:** Wrap the screen program with a per-session work-file member.

**Behaviour (from staged source):**
1. Declare the work member name variable.
2. Obtain a work member name (MBRGET).
3. Add a member to WRKLBL (ADDMBR) and a logical member to WRKLBLL1 (ADDLFMBR).
4. Override WRKLBL and WRKLBLL1 to that member with SHARE(*YES) (OVRDBF).
5. Call the screen program SST938.
6. Remove all overrides (DLTOVR *ALL).
7. Zero the two work members (ZAPMBR).

**Called by:** the menu / calling job. **Calls:** MBRGET, ADDMBR, ADDLFMBR, SST938, ZAPMBR.
**No authentication gate** is present in this controller (no SGM580, no GETUSR).

### 2.2 SST938 -- Main Screen RPG

**Purpose:** The single-screen program that composes, validates, and dispatches one SMS.

**Files:**
- SST938FM (CF, workstn) -- display file (SCRN1).
- MENUCTL, MENUPRF, OPTIONE, SCHUALL1 (IF, disk) -- read-only reference/config.
- WRKLBL (O, disk) -- per-session send-log work file.

**Subroutines:**
- GETTXT -- blanks two sender-name fields (MSGSCH, MSGTEL) before dispatch.

**Key variables (business meaning):**
- INUSR# (internal user number), WTRNUM/STRNUM (sending school number).
- WHPNO (handphone), WMHTXT (message text 306A).
- WBALN (SMS balance), WSYSD (system date YMD).
- ZMHTX1/ZMHTX2 (the two message segments passed to the sender).
- CANCOD (not used -- program ends via LR).

**Called by:** SST938CL. **Calls:** MENUCTL/MENUPRF/SCHUALL1 (chain), DAT508, DAT507,
CHKMBL, MKT660.

### 2.3 SST938FM -- Display File

**Record formats:** SCRN1 (single, 24x80).
**Fields (business meaning):**
- CTLCTR / CTLSCR (system name centred / screen title, from MENUCTL).
- SCDATE (screen date, day/month/year).
- WHPNO (Handphone, 8A).
- WMHTXT (message text, 306A, multi-line display area).
- ERROR (error line, 60A).

**Command keys:** Cmd01 = Return (F3/KA); Cmd07 = Confirm Send.
**Indicators used:** 71 (Confirm Send), 21 (return path), 22 (handphone error highlight),
23 (text error highlight).

---

## 3. Functional Specification

### 3.1 Startup Initialisation (before the loop)

1. Blank the message text. Set the "Confirm Txn" indicator (71) on.
2. Open MENUCTL; chain the control record (key 1) to load the screen header/footer; close.
3. Chain MENUPRF by the signed-in user profile. If not found, set the internal user number
   to 0; otherwise use the user number from the profile.
4. Build the school-resolution key (internal user number + fixed flag 'Y').
5. Chain SCHUALL1 with that key to obtain the sending school number. If not found, set the
   school number to 0.
6. Call DAT508 to obtain the current date (day-month-year); call DAT507 to convert it to
   year-month-day (WSYSD).
7. Set the screen status flag to 'X'.

### 3.2 Main Loop (SCRN1)

1. Display SCRN1 (EXFMT). Clear the temporary indicators and the error line.
2. If Cmd01 (Return, KA indicator) is pressed, end the program (SETON LR).
3. On the Confirm Send pass (indicator 71), run the validation chain in order:
   - Chain OPTIONE (0183). If the balance record is missing, show error 4 and re-display.
   - Validate the handphone: if blank, show error 7; else call CHKMBL and, if invalid, show
     error 6.
   - Validate the message text: if blank, show error 8.
   - If Enter (not Cmd07) was pressed, re-display (NKG).
   - Re-chain OPTIONE to read the balance. If the balance is zero or less, show error 5.
4. On success: run GETTXT (blank sender fields), write the send-log record to WRKLBL,
   assemble the two message segments, and call MKT660 to dispatch.
5. End (SETON LR).

### 3.3 GETTXT Subroutine

Blanks the two sender-name fields (MSGSCH 8A, MSGTEL 8A). Neither is subsequently populated
in this program, so both travel to MKT660 as blank.

---

## 4. Logical Application Structure

```
Menu / calling job
   |
   +-- SST938CL (CL controller)
          |-- MBRGET            (work member name)
          |-- ADDMBR            (WRKLBL member)
          |-- ADDLFMBR          (WRKLBLL1 member)
          |-- OVRDBF x2
          |-- SST938 (RPG screen)
          |      |-- MENUCTL (chain)
          |      |-- MENUPRF (chain)
          |      |-- SCHUALL1 (chain)
          |      |-- DAT508 / DAT507 (date)
          |      |-- CHKMBL (mobile check)
          |      |-- MKT660 (SMS dispatch)
          |      |-- WRKLBL (write log)
          |-- DLTOVR *ALL
          +-- ZAPMBR x2
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SST938CL. The controller obtains a work member, creates WRKLBL and
   WRKLBLL1 members, and overrides both files to that member.
2. SST938 initialises: reads the screen header/footer, resolves the internal user number and
   the sending school, and sets the screen date.
3. The screen opens. The user may press Cmd01 to return at any time (no send).
4. On Cmd07 (Confirm Send), the validation chain runs. Any failure re-displays the screen
   with an error message and (where applicable) a highlighted field.
5. On success, the send is logged to WRKLBL and MKT660 is called with the two message
   segments. The program ends.
6. The controller removes the overrides and zeroes the two work members.

### 5.2 Process Flow Diagram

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
    I -- no --> J[Error: enter or invalid handphone] --> D
    I -- yes --> K{Message text present}
    K -- no --> L[Error: enter message text] --> D
    K -- yes --> M{SMS balance positive}
    M -- no --> N[Error: balance not sufficient] --> D
    M -- yes --> O[Write send log to WRKLBL]
    O --> P[Call MKT660 with source 3, type SCH, school number, two text segments]
    P --> Q[End; controller cleanup]
```

---

## 6. Decision Logic

| Decision | Condition | True Branch | False Branch |
|---|---|---|---|
| Return | Cmd01 (KA) pressed | End program | Continue |
| Confirm pass | Indicator 71 on | Run validation chain | Re-display |
| Balance record | OPTIONE 0183 chained | Continue | Error 4, re-display |
| Handphone blank | WHPNO = *BLANK | Error 7, re-display | Format check |
| Handphone format | CHKMBL returns 'Y' (error) | Error 6, re-display | Continue |
| Text blank | WMHTXT = *BLANK | Error 8, re-display | Continue |
| Re-display | Enter (NKG) without Cmd07 | Re-display | Proceed to balance |
| Balance positive | WBALN > 0 | Dispatch | Error 5, re-display |

---

## 7. State Transitions

The module is stateless across screens (single screen). The only "state" is the per-session
work-file member created by the controller.

| From | Event | To |
|---|---|---|
| Screen open | Cmd01 Return | Ended (no send) |
| Screen open | Cmd07, validation fail | Screen open (error shown) |
| Screen open | Cmd07, validation pass | Dispatching (MKT660) |
| Dispatching | MKT660 returns | Ended; controller cleanup |

---

## 8. Business Rules

The full business rules list is reproduced below (mirrors SST938-Business-Rules-Wiki.md).

### BR-001: No In-Program Authentication Gate

The controller prepares a per-session work-file member (MBRGET), adds members to WRKLBL and
WRKLBLL1, overrides both files, calls the screen program, then removes all overrides and
zeroes both work members on exit. There is no SGM580/GETUSR call in the staged controller, so
there is no school-user authentication gate inside this module; access is enforced by the
calling menu and IBM i object authority.

Source: SST938CL.CLP lines 9-23.

### BR-002: Signed-In Profile Resolves to an Internal User Number and a Sending School

On startup the module reads the signed-in user profile, resolves the internal user number
from MENUPRF (0 when not registered), and looks up the user's school in SCHUALL1 using the
internal user number with a fixed search flag of 'Y'. The school number found becomes the
"Send Sch" parameter passed to the SMS sender. If no row is found, the school number is left
at 0.

Source: SST938.RPG lines 31-42.

### BR-003: Screen Date Is the Current System Date

The Date shown on the screen is the current system date obtained from DAT508 (day-month-year)
and converted to year-month-day for internal use.

Source: SST938.RPG lines 45-54.

### BR-004: Cmd07 (Confirm Send) Is the Only Sending Path

A send is attempted only when the Cmd07 indicator is on; all validation rules (BR-005 to
BR-008) run first, and only if every check passes is the SMS handed to the sending program.

Source: SST938.RPG lines 58, 61-132.

### BR-005: The School SMS Balance Record Must Exist

Before any other validation, the system checks that the sending school (option 0183 of the
system options file) has an SMS balance record. If missing, "SMS bal qty record does not
exist.Pls check with ITD." is shown and no send is attempted.

Source: SST938.RPG lines 68-73.

### BR-006: Handphone Number Must Be Entered and Must Be a Valid Format

On Confirm Send the cellphone number must not be blank and must pass the shared
mobile-format program CHKMBL. Blank -> "Student Handphone must be entered."; invalid format
-> "Student Handphone input format is incorrect, please check." CHKMBL internals: Unable to
determine from source code (not staged).

Source: SST938.RPG lines 75-89.

### BR-007: The Message Text Must Not Be Blank

The message text (up to 306 characters) must be entered. A blank text on Confirm Send is
rejected with "Please enter message text." and the text area is highlighted.

Source: SST938.RPG lines 91-96.

### BR-008: The School SMS Balance Must Be Positive

On the send pass the current SMS balance for the school is read from the options file. If the
balance is zero or less, "SMS bal qty is not sufficient to send message." is shown and no SMS
is sent. The staged source does not show the balance being decremented by this module.

Source: SST938.RPG lines 100-109.

### BR-009: The Send Is Logged to a Per-Session Work File

Immediately before the SMS is dispatched, a record carrying the destination handphone number
and the school number is written to the WRKLBL work file. The complete layout and downstream
use of WRKLBL are Unable to determine from source code (work file not staged).

Source: SST938.RPG lines 112-114.

### BR-010: The SMS Is Dispatched by the Shared Sender MKT660

The assembled message (two segments: 256 and 203 characters) is passed to MKT660 with:
message source '3' (By Others), message type 'SCH' (From School), the sending school number,
source type ' ' (blank), and the two text segments. What happens inside MKT660 is Unable to
determine from source code (MKT660 not staged).

Source: SST938.RPG lines 116-128.

### BR-011: Cmd01 (Return) Exits Without Sending

Pressing Cmd01 (Return) at any time ends the program. The controller then removes the file
overrides and zeroes the two work members; no SMS is sent.

Source: SST938.RPG lines 65-66 and SST938CL.CLP lines 19-22.

### BR-012: Subroutine GETTXT Clears Sender Fields

A subroutine (GETTXT) that blanks two sender-name fields runs on every send pass. Neither
field is subsequently populated anywhere in this program, so both are always blank when
MKT660 is called.

Source: SST938.RPG lines 110, 136-139.

---

## 9. User Stories

The full user stories are reproduced below (mirrors SST938-User-Stories.md).

### US-001 | Access the Single-SMS Send Screen

**As a** school administration user, **I want to** open a screen where I can send one SMS to
a handphone number outside the student records, **so that** I can reach non-YMS students
directly by message.

Acceptance criteria:
- A per-session work-file member is created and the screen opens showing the date, the
  message text area, the "Handphone..." field, and the "Cmd 01 = Return" / "Cmd 07 = Confirm
  Send" keys.
- If the user profile is not registered, the internal user number resolves to 0 and the
  sending school resolves to 0 (no error at open time).
- There is no school-user authentication prompt before the screen opens (access enforced by
  the calling menu and IBM i object authority only).

Business Rules Covered: BR-001, BR-002, BR-003.

### US-002 | Send a Free-Text SMS to a Non-YMS Student's Handphone

**As a** school administration user, **I want to** type a handphone number and a free-text
message and confirm the send, **so that** the message is delivered to that number by the
shared SMS service.

Acceptance criteria:
- On Cmd07 the system checks (in order): balance record exists, number not blank, number
  passes the mobile format check, text not blank, balance positive.
- Any failure shows the corresponding error and sends nothing.
- On success a send-log record is written to the session work file and the message is passed
  to the shared sender (source "By Others", type "From School", sending school, two text
  segments of 256 + 203 characters).
- The program ends and the user returns to the menu.

Business Rules Covered: BR-004, BR-006, BR-007, BR-009, BR-010, BR-012.

### US-003 | Confirm the School Has SMS Balance Before Sending

**As a** school administration user, **I want to** the system to refuse a send when my school
has no SMS balance record or no remaining balance, **so that** we do not attempt sends we
have not paid for.

Acceptance criteria:
- Missing balance record -> "SMS bal qty record does not exist.Pls check with ITD.", nothing
  sent.
- Zero or negative balance -> "SMS bal qty is not sufficient to send message.", nothing sent.
- A positive balance lets the send proceed (this module does not itself decrement the
  balance; whether the shared sender does is Unable to determine from source code).

Business Rules Covered: BR-005, BR-008.

### US-004 | Return Without Sending

**As a** school administration user, **I want to** leave the screen at any time without
sending, **so that** a mistyped message costs nothing.

Acceptance criteria:
- Cmd01 at any point ends the module, sends nothing, and leaves no work-file records (the
  controller removes overrides and zeroes the work members).
- Enter (rather than Cmd07) simply re-displays the screen and sends nothing.

Business Rules Covered: BR-011.

---

## 9A. Embedded ERD (Business View)

The full ERD content is embedded below (mirrors SST938-ERD.md).

### 9A.1 Entity Overview

Five database files are accessed by the SST938 module. The module is write-light: it reads
four reference/configuration files and writes a single send-log record to the per-session
work file.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183 record used) | Supplies the school SMS balance (CTLQNV field at position 103) |
| User School Mapping | SCHUALL1 | SCSRC (inferred) | Internal user number + search flag | Resolves the sending school number for the signed-in user |
| User Profile Preferences | MENUPRF | CTLSRC | User profile (MENPRF) | Resolves the signed-in profile to the internal user number |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Send Log Work File | WRKLBL | -- | Multi-member (member per run) | Per-session send log; one record written per send |
| Send Log Work Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Logical view of the work file prepared by the controller |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PROFILE_PREFS {
        string UserProfile PK
        numeric InternalUserNumber
    }
    USER_SCHOOL_MAPPING {
        numeric InternalUserNumber
        string SearchFlag
        numeric SchoolNumber
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SEND_LOG_WORK {
        string DestinationHandphone
        numeric SchoolNumber
    }
    USER_PROFILE_PREFS ||--o| USER_SCHOOL_MAPPING : "resolves to"
    USER_SCHOOL_MAPPING }o--|| SYSTEM_OPTIONS : "balance checked for"
    SYSTEM_CONTROL ||--o{ SEND_LOG_WORK : "header context for"
```

> **Rendering note:** the USER_PROFILE_PREFS to USER_SCHOOL_MAPPING relationship is an
> application-level lookup (chain by internal user number plus fixed flag 'Y'), not a
> database relationship. SYSTEM_OPTIONS is a configuration file keyed by option number; this
> module reads only the record for option 0183.

### 9A.3 Entity Definitions

#### System Options / SMS Balance (OPTIONE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Zero or less blocks sending; missing record blocks sending |

The OPTIONE file source is not staged; the full record layout is Unable to determine from
source code.

#### User School Mapping (SCHUALL1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Internal User Number | INUSR# (klist field) | Numeric 5,0 (inferred) | K1 | From MENUPRF resolution (0 when unknown) |
| Search Flag | XCHDFS (klist field) | Character 1 | K2 | Hardcoded 'Y' in this module |
| School Number | (result field WTRNUM) | Numeric 3,0 (inferred) | -- | Becomes the "Send Sch" parameter of the SMS sender; 0 when no row found |

The SCHUALL1 file source is not staged; the full record layout is Unable to determine from
source code.

#### User Profile Preferences (MENUPRF)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The signed-in IBM i user profile |
| User Number | MENUSR | Numeric 5,0 | -- | Internal user number; 0 when the profile is unknown |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf (staged copy).

#### System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 19) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN1 row 21 |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (staged copy).

#### Send Log Work File (WRKLBL) and Logical (WRKLBLL1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Destination Handphone | WSADD1 | Character 8 (inferred) | -- | Copy of the entered number |
| School Number | WTRNUM | Numeric 3,0 (inferred) | -- | The sending school resolved at startup |

The work-file definition is not staged; Unable to determine from source code.

### 9A.4 Relationship Descriptions

All relationships are application-enforced only. No database-level foreign key constraints
exist.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | User Profile Preferences | User School Mapping | MENUPRF -> SCHUALL1 | One-to-one lookup | Confirmed | The internal user number (or 0) plus fixed flag 'Y' chains SCHUALL1 for the sending school. |
| R-002 | User School Mapping | System Options | SCHUALL1 -> OPTIONE | Application-level check | Confirmed | The resolved school determines whether a send is allowed (balance record 0183 must exist and be positive). |
| R-003 | System Control | Send Log Work | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read at startup. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Single-write module | The only write is one send-log record to the per-session WRKLBL member. |
| Work files are transient | The controller creates a member per session, overrides the two work files to it, and zeroes the member at the end. |
| Balance is read, not written | The SMS balance is read from option 0183 and never decremented in this module. |
| Fixed option record | The balance lives in a fixed option number (0183), not in a per-school table. |
| School resolution is best-effort | A missing SCHUALL1 row leaves the sending school at 0 with no error. |
| Date handling | The screen date comes from DAT508 and is converted to year-month-day by DAT507. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Confirm Send pass | School SMS balance record (option 0183) exists | "SMS bal qty record does not exist.Pls check with ITD." |
| V-002 | SCRN1 | Handphone number | Must not be blank (Confirm Send) | "Student Handphone must be entered." + highlight |
| V-003 | SCRN1 | Handphone number | Must pass CHKMBL format check (Confirm Send) | "Student Handphone input format is incorrect, please check." + highlight |
| V-004 | SCRN1 | Message text | Must not be blank (Confirm Send) | "Please enter message text." + highlight |
| V-005 | SCRN1 | SMS balance | Must be greater than 0 (Confirm Send) | "SMS bal qty is not sufficient to send message." |

---

## 11. Business Objects

| Object | Business Meaning | Backing File |
|---|---|---|
| Sending School | The school number resolved for the signed-in user; identifies whose SMS balance is consumed | SCHUALL1 |
| SMS Balance | The remaining sendable messages for the school | OPTIONE (0183, field 103) |
| SMS Message | The free-text message to be sent, split into two segments (256 + 203 chars) | composed in SST938 |
| Destination Handphone | The single handphone number the SMS is sent to | entered on SCRN1 (WHPNO) |
| Send Log Record | The per-send audit entry (destination + school) | WRKLBL |

---

## 12. Database Analysis

### 12.1 OPTIONE -- System Options / SMS Balance

Read-only. Chained on option 0183; the balance is read from CTLQNV position 103. Definition
not staged: Unable to determine from source code.

### 12.2 SCHUALL1 -- User School Mapping

Read-only. Chained by (internal user number, 'Y'). Supplies the sending school number.
Definition not staged: Unable to determine from source code.

### 12.3 MENUPRF -- User Profile Preferences

Read-only. Chained by user profile; supplies the internal user number.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### 12.4 MENUCTL -- System Control

Read-only. Single control record (key 1); supplies header/footer text.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### 12.5 WRKLBL -- Send Log Work File

Write (one record per send). Per-session member created and zeroed by the controller.
Definition not staged: Unable to determine from source code.

### 12.6 WRKLBLL1 -- Send Log Work Logical

Logical over WRKLBL. Per-session member created by the controller. Definition not staged:
Unable to determine from source code.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See Section 9A.2 for the Mermaid source.

---

## 13. Data Flow

1. The signed-in user profile (from the system area) is read.
2. MENUPRF is chained by the profile -> internal user number (or 0).
3. SCHUALL1 is chained by (user number, 'Y') -> sending school number (or 0).
4. The user enters the handphone number and message text on SCRN1.
5. OPTIONE (0183) is chained -> SMS balance.
6. On success, a send-log record (destination, school) is written to WRKLBL.
7. The message (two segments) plus source/type/school parameters are passed to MKT660.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Main Screen (SST938FM)

A single 24x80 record format.

| Field | Business Meaning | Position (row/col) | Type |
|---|---|---|---|
| CTLCTR | System name (centred) | 1/19 | O (40A) |
| Date | Screen date | 1/71 | O (8Y0, day/month/year) |
| "SMS To Non YMS Student" | Screen title | 2/19 | literal |
| Time | Screen time | 2/71 | O |
| "Handphone..." | Label for the destination number | 5/3 | literal |
| WHPNO | Destination handphone | 5/24 | B (8A) |
| "The following message will be sent:" | Label for the message text | 7/1 | literal |
| WMHTXT | Message text (multi-line area) | 8/1 | B (306A) |
| ERROR | Error line | 20/9 | O (60A) |
| CTLSCR | Screen footer title | 21/2 | O (78A) |
| "Cmd 01 = Return" | Return key label | 22/2 | literal |
| "Cmd 07 = Confirm Send" | Confirm key label | 22/29 | literal |
| "Roll Key To Page" | Help label | 22/62 | literal |

Command keys: Cmd01 = Return (F3/KA); Cmd07 = Confirm Send.

---

## 15. Reports

This module produces no printed reports. It sends an SMS (via MKT660) and writes a send-log
record to the per-session work file.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST938CL | Obtain work-file member name | Available (_SUBPROGRAMS) |
| ADDMBR | SST938CL | Add member to WRKLBL | Available (_SUBPROGRAMS) |
| ADDLFMBR | SST938CL | Add member to WRKLBLL1 | Available (_SUBPROGRAMS) |
| SST938 | SST938CL | Main screen program | This module |
| ZAPMBR | SST938CL | Zero work-file members | Available (_SUBPROGRAMS) |
| MENUCTL (chain) | SST938 | Screen header/footer | Available (CTLSRC) |
| MENUPRF (chain) | SST938 | User profile -> user number | Available (CTLSRC) |
| SCHUALL1 (chain) | SST938 | User -> sending school | Not staged |
| OPTIONE (chain) | SST938 | Read SMS balance | Not staged |
| DAT508 | SST938 | Current date (day-month-year) | Available (CTLSRC) |
| DAT507 | SST938 | Date format conversion (DMY->YMD) | Available (CTLSRC) |
| CHKMBL | SST938 | Mobile number format check | Not found |
| MKT660 | SST938 | Dispatch the SMS | Not found |

### 16.2 Display Files

| Display File | Record Formats | Used By |
|---|---|---|
| SST938FM | SCRN1 | SST938 |

---

## 17. Error Handling

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters each).
On failure the message is moved to the ERROR field and the screen re-displays; the failing
field is highlighted via the applicable indicator.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,4 | "SMS bal qty record does not exist.Pls check with ITD." | Option 0183 balance record missing |
| ERR,5 | "SMS bal qty is not sufficient to send message." | Balance is zero or less |
| ERR,6 | "Student Handphone input format is incorrect, please check." | CHKMBL rejects the number |
| ERR,7 | "Student Handphone must be entered." | Number blank |
| ERR,8 | "Please enter message text." | Message text blank |

ERR,1 ("Please enter school number."), ERR,2 ("Please eneter a valid school number."), and
ERR,3 ("You are not authorised to access this school records.") are declared but never
assigned in this program.

No CLP-level error handling is present; an unhandled RPG error would abort the program and
the controller would still run its cleanup (DLTOVR + ZAPMBR).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in program -- SST938CL has no SGM580 or GETUSR call; access is enforced by the calling menu and IBM i object authority |
| Internal user number | Resolved from MENUPRF at startup; 0 when unknown |
| Sending school | Resolved from SCHUALL1 by user number with flag 'Y'; 0 when not found |
| Write authority | Writes only to the per-session WRKLBL work file |
| Data sensitivity | The module handles a handphone number and a free-text message; no master data is modified |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu / calling job] --> CL[SST938CL]
    CL --> MBR[MBRGET]
    CL --> ADD[ADDMBR]
    CL --> ADDL[ADDLFMBR]
    CL --> RPG[SST938]
    CL --> ZAP[ZAPMBR]
    RPG --> DAT508
    RPG --> DAT507
    RPG --> CHK[CHKMBL]
    RPG --> MKT[MKT660]
```

### Hierarchy Table

| Caller | Callee | Purpose |
|---|---|---|
| Menu/calling job | SST938CL | Launch the module |
| SST938CL | MBRGET | Work member name |
| SST938CL | ADDMBR | Create WRKLBL member |
| SST938CL | ADDLFMBR | Create WRKLBLL1 member |
| SST938CL | SST938 | Run the screen |
| SST938CL | ZAPMBR | Zero work members |
| SST938 | DAT508 | Current date |
| SST938 | DAT507 | Date conversion |
| SST938 | CHKMBL | Mobile format check |
| SST938 | MKT660 | Dispatch SMS |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SST938CL --> SST938
    SST938CL --> MBRGET
    SST938CL --> ADDMBR
    SST938CL --> ADDLFMBR
    SST938CL --> ZAPMBR
    SST938 --> SST938FM
    SST938 --> MENUCTL
    SST938 --> MENUPRF
    SST938 --> OPTIONE
    SST938 --> SCHUALL1
    SST938 --> WRKLBL
    SST938 --> DAT508
    SST938 --> DAT507
    SST938 --> CHKMBL
    SST938 --> MKT660
```

---

## 21. Logical Architecture

- **Presentation:** A single 5250 display screen (SCRN1) driven by EXFMT with command-key
  routing (Cmd01 return, Cmd07 confirm).
- **Application:** One OPM RPG program (SST938) containing a mainline loop and a single
  subroutine (GETTXT).
- **Services:** Shared date utilities (DAT508, DAT507), a mobile-format checker (CHKMBL),
  and a shared SMS dispatcher (MKT660).
- **Data:** Four read-only reference/configuration files (MENUCTL, MENUPRF, OPTIONE,
  SCHUALL1) and one per-session work file (WRKLBL/WRKLBLL1) prepared by the controller.
- **Cross-cutting:** No in-program authentication; access control relies on the calling menu
  and IBM i object authority.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Process Flow | diagrams/fig1_process_flow.jpg | 5.2 |
| Component Dependency | diagrams/fig2_component_graph.jpg | 20 |
| Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | 19 |
| ERD | diagrams/fig4_erd.jpg | 9A.2 / 12.7 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The module is small (one screen, one subroutine, ~130 lines of calculation). Complexity is
low; the main subtlety is the ordering of the validation chain on the Confirm Send pass and
the two-stage OPTIONE chain (existence check, then balance read).

### 23.2 Notable Patterns

- **Per-session work-file member pattern:** the controller creates and zeroes a work-file
  member per run (MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR) -- a standard pattern for transient
  audit/send logs.
- **Fixed option record for the balance:** the SMS balance is stored in a fixed option
  number (0183) field, not a per-school table.
- **Best-effort school resolution:** a missing SCHUALL1 row silently yields school number 0.
- **Two-segment message:** the text is split into 256 + 203 character segments for the
  sender, matching the shared SMS interface.

### 23.3 Missing Documentation

- The internal logic of MKT660 (delivery, balance decrement, gateway) and CHKMBL (accepted
  formats) is not documented from source (not staged).
- The layout and downstream consumer of WRKLBL is not staged.
- The layouts of OPTIONE and SCHUALL1 are not staged.

### 23.4 Commented-out / Removed Code

- The RPG header comment names the program "Reminder of Trial Lesson", while the menu,
  screen title, and CLP all say "SMS To Non YMS Student". The header is stale relative to
  the delivered function.
- Three error texts (ERR,1 to ERR,3) relate to a school-entry/authorisation variant that is
  not present in this program; they are declared but unused.
- No active code is commented out in the staged sources of this module.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| OPTIONE | Read (chain 0183) | Not staged | SMS balance |
| SCHUALL1 | Read (chain) | Not staged | User -> school |
| MENUPRF | Read (chain) | Available (CTLSRC) | Profile -> user number |
| MENUCTL | Read (chain key 1) | Available (CTLSRC) | Header/footer |
| WRKLBL | Write (log) | Not staged | Per-session send log |
| WRKLBLL1 | Read (logical) | Not staged | Logical over WRKLBL |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SST938 | This module | Main screen |
| SST938CL | This module | Controller |
| MBRGET | Available (_SUBPROGRAMS) | Work member name |
| ADDMBR | Available (_SUBPROGRAMS) | Add work member |
| ADDLFMBR | Available (_SUBPROGRAMS) | Add logical member |
| ZAPMBR | Available (_SUBPROGRAMS) | Zero work member |
| DAT508 | Available (CTLSRC) | Current date |
| DAT507 | Available (CTLSRC) | Date conversion |
| CHKMBL | Not found | Mobile format check |
| MKT660 | Not found | SMS dispatcher |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SST938FM | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

- 6 database files (2 staged as CTLSRC, 4 not staged).
- 10 programs (1 this module, 6 available, 2 not found, plus the controller).
- 1 display file.
- 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SST938CL.CLP | CL | 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938CL.CLP |
| SST938.RPG | RPG | 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938.RPG |
| SST938FM.DSPF | DSPF | 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938FM.DSPF |

Full text is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 |
| 2.0 (S596) | December 2026 | Copied+adapted from S586 set (same program SST938 under two S Nos); S-No metadata updated |

---

## Appendix D: Program Call Matrix

### D.1 SST938CL (4 called programs)

| Call Target | Purpose | Where Staged |
|---|---|---|
| MBRGET | Work member name | _SUBPROGRAMS |
| ADDMBR | Create WRKLBL member | _SUBPROGRAMS |
| ADDLFMBR | Create WRKLBLL1 member | _SUBPROGRAMS |
| SST938 | Main screen | This module |
| ZAPMBR | Zero work members | _SUBPROGRAMS |

### D.2 SST938 (6 active external calls)

| Call Target | Purpose | Where Staged |
|---|---|---|
| MENUCTL (chain) | Header/footer | CTLSRC |
| MENUPRF (chain) | User number | CTLSRC |
| SCHUALL1 (chain) | Sending school | Not staged |
| OPTIONE (chain) | SMS balance | Not staged |
| DAT508 | Current date | CTLSRC |
| DAT507 | Date conversion | CTLSRC |
| CHKMBL | Mobile check | Not found |
| MKT660 | Dispatch SMS | Not found |

### D.3 Summary Statistics

- Total distinct called programs: 13.
- Available: 8. Not found / not staged: 5 (SCHUALL1, OPTIONE, WRKLBL, CHKMBL, MKT660).

---

*End of SST938 Complete Functional Specification (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
