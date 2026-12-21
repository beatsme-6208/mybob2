# SPM077 -- AdHoc Organization Booking Billing
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** S703 AdHoc Organization Booking Billing
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are saved separately in the `diagrams\` folder. Each section below
contains a placeholder showing exactly where each diagram should be inserted; the
mermaid source for each figure is embedded in the cited section of this document.

| Figure | File | Section | Mermaid Source Location | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5.2 Process Flow Diagram | Section 5.2 | to be rendered separately |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 20. Component Dependency Diagram | Section 20 | to be rendered separately |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 19. Program Call Hierarchy | Section 19 | to be rendered separately |
| Figure 4 | `diagrams\fig4_erd.jpg` | 12.5 ERD Diagram and Section 9A | Section 12.5 / Section 9A | to be rendered separately |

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

SPM077CL/SPM077 is the AdHoc Organization Booking Billing module (menu item S703) of the
Yamaha Music (Asia) AS/400 School Administration System. It is the entry screen of the
ad-hoc organization booking billing transaction. The module authenticates the user as a
registered School User (minimum access level 1), then presents a single screen (SCRN1) on
which the user types a payer number or opens a payer search screen (SPM064, Cmd02). The
entered payer number is validated against the Payer Account table (SPMPAX) using a fixed
type code of '0'; on success the payer name and account reference are displayed, and on
Cmd07 (Accept) the module hands the internal user number and the payer number to the
booking and billing screen (SPM078).

The module is strictly read-only: it performs no create, update, or delete of any record.
All booking and billing data processing happens in SPM078, whose source is not staged in
this project. SPM077 is a near-identical twin of SPM073 (View Organization Booking
Detail) in the SPM0xx organization/studio booking family; the differences between the two
are only the description comment, the next-screen target (SPM078 vs SPM076), and a
trailing key-flag branch present only in SPM073.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SPM077CL | CLP | 31 | BIBASSRC/SCSRC | CL controller -- authentication and program launch |
| SPM077 | RPG OPM | 132 | BIBASSRC/SCSRC | Main program (41 column-7 comment lines, 0 column-7 deletion lines) |
| SPM077FM | DDS DSPF | 57 | BIBASSRC/SCSRC | Display file (SCRN1 payer entry) |

### 1.2 Scope

This document covers the three staged members of the SPM077 family and their full call
tree as far as staged source allows: SGM580 (auth, known-available shared utility),
SPM064 (payer search -- Not found), SPM078 (next screen -- Not found), DAT508 and DAT507
(date utilities, staged in _SUBPROGRAMS) including DAT508's own sub-calls DATCHG and
DAT505. Behaviour inside SPM064 and SPM078 is marked "Unable to determine from source
code" wherever it cannot be proven from staged source.

---

## 2. Program Overview

### 2.1 SPM077CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SPM077CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Retrieves the AS/400 user profile, calls SGM580 for School User authentication, and passes the authenticated internal number to SPM077 |
| Entry Parameters | None (user profile retrieved via RTVUSRPRF) |
| External Calls | SGM580 (auth), SPM077 (main program) |
| Auth Check | SGM580 called with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) where &MINLVL = 1 (DEC(1 0) VALUE(1)) and &PRGNM = 'SPM077' (CHAR(8) literal). If &CANCOD *NE 'OK', program ends at label END without calling SPM077 |
| Batch Jobs | None -- no SBMJOB/SBMPGM in the staged entry point |

### 2.2 SPM077 -- AdHoc Organization Booking Billing RPG

| Attribute | Value |
|---|---|
| Program Name | SPM077 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 132 (41 col-7 comment lines, 0 col-7 deletion lines -- ground truth) |
| Header Comment | "Program Name : SPM077, Written By : TEECH, Written On : 01 July 2011, Description : AdHoc Studio Booking Billing" -- note the description says Studio, not Organization: copy/paste residue (see 23.2) |
| Entry Parameters | 1 -- INNUMB (5,0), the school user internal number from SPM077CL |
| Subroutines | None (linear mainline with START/NXTSCR/END tags) |
| Files Accessed | SPM077FM (workstation), MENUCTL (R -- screen header/footer), INVDAT (R -- opened/chained/closed at startup, result unused), SPMPAX (R -- payer lookup by key list), *PMIVHL1 (defined, never accessed -- stale) |
| External Calls | DAT508 (current date with century), DAT507 (date format conversion, result unused), SPM064 (Cmd02 payer search), SPM078 (Cmd07 next screen) |
| Message Table | ERR, 5 entries (01-05), 60 chars each; entries 01 and 02 referenced, 03-05 unused residue |

### 2.3 SPM077FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SPM077FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 57 |
| Record Formats | SCRN1 (payer entry, 24 rows x 80 columns, DS3) -- the only record format (a commented header mentions SCRN2, but no SCRN2 format exists in the staged DDS) |
| Screen Title | ' AdHoc Billing For Organization Booking ' (row 2, reverse image) |
| File-Level Keywords | REF(*LIBL/INVMST) -- stale reference, no field uses it; CHGINPDFT(CS); MSGLOC(24); PRINT; HELP(95 'help text') |
| Last Modified | 2011-07-04 09:48:48 by TEECH (REL-V6R1M0), per DDS TS comment; earlier stamps: 1991-12-19 TRACY, QPGMR REL-R08M00 |

---

## 3. Functional Specification

### 3.1 SPM077CL -- User Authentication and Program Launch

| Field | Description |
|---|---|
| Function Name | SPM077CL -- Controller |
| Description | Authenticates the user as a registered School User and launches SPM077 |
| Trigger | Called from menu option S703 |
| Inputs | None -- user profile retrieved via RTVUSRPRF into &ASUSR |
| Processing | 1. RTVUSRPRF RTNUSRPRF(&ASUSR). 2. CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) with &MINLVL = 1, &PRGNM = 'SPM077', &INNBR initialised to 0. 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL PGM(SPM077) PARM(&INNBR). |
| Outputs | Launches SPM077 with the authenticated school user internal number (&INNBR returned by SGM580) |
| Programs Called | SGM580 (auth), SPM077 (main) |
| Error Conditions | If &CANCOD is not 'OK', the program ends silently with no message to the user |

### 3.2 SPM077 -- Mainline Setup

| Field | Description |
|---|---|
| Function Name | Mainline (before START tag) |
| Description | Loads the screen header, reads the system date record, obtains the screen date and time, and prepares the payer lookup key |
| Trigger | Called by SPM077CL with INNUMB |
| Inputs | INNUMB (5,0) -- school user internal number |
| Processing | 1. CHAIN MENUCTL key 1 (miss on indicator 99, not acted on) -- loads CTLCTR (centred system name) and CTLSCR (footer). 2. OPEN INVDAT; CHAIN INVDAT key 1 (miss on 99, not acted on); CLOSE INVDAT -- the date read here is not used later. 3. CALL 'DAT508' PARM SCDATE -- current date with century into SCDATE (day-month-year); TIME TTIME with resulting indicator 60. 4. CALL 'DAT507' PARM SCDATE (DMY) -> OTDATE (YMD), error on 80; Z-ADD OTDATE to CURDTE with error on 80 -- CURDTE is never used afterwards (residue). 5. MOVEL '0' to STYPE (with trailing indicator 1) -- fixes the payer lookup type code to '0'. 6. RTRKEY KLIST with KFLD PAYNUM and KFLD STYPE -- builds the SPMPAX lookup key. |
| Files Used | MENUCTL (chain), INVDAT (open/chain/close) |
| Programs Called | DAT508, DAT507 |

### 3.3 SPM077 -- SCRN1 Display and Command Key Routing

| Field | Description |
|---|---|
| Function Name | START tag (main loop) |
| Description | Displays SCRN1, clears the error line, and routes on the command keys |
| Trigger | Program start, and after every validation failure, payer lookup, or return from SPM078 |
| Inputs | Command keys KA (CF01), KB (CF02), KG (CF07); Enter |
| Processing | 1. EXFMT SCRN1. 2. MOVEA '0000000' to indicator 21 (re-initialises the payer-field error flag bit pattern) and MOVEL *BLANKS ERROR (clears the error line). 3. KA (Cmd01): MOVE 'KA' to KEY3, GOTO END (program exit). 4. KB (Cmd02): CALL 'SPM064' PARM PAYNUM (error transfer on 80 -- label 80 not defined, see 17), then the payer validation block of 3.4. 5. After the KA/KB blocks: the payer validation block of 3.4 runs on every cycle (Enter, Cmd07, or after Cmd02). 6. If KG (Cmd07) was NOT pressed: GOTO START (re-display). 7. If KG was pressed: fall through to the NXTSCR tag (3.5). |
| Files Used | SPM077FM (EXFMT) |
| Programs Called | SPM064 (Cmd02) |

### 3.4 SPM077 -- Payer Validation and Lookup

| Field | Description |
|---|---|
| Function Name | Payer validation (runs after each SCRN1 cycle, after KA/KB routing) |
| Description | Validates that a payer number is present and exists, and loads the display fields |
| Inputs | PAYNUM (8,0, input field), STYPE = '0' (fixed) |
| Processing | 1. If PAYNUM = 0: MOVEL ERR,1 to ERROR ("Payer Number cannot be blank !"), SETON 21, GOTO START. (A column-7 comment on this check references a removed blank check on a surname field: "SURNAM ANDEQ*BLANK".) 2. If PAYNUM not 0: CHAIN SPMPAX by key (PAYNUM + STYPE), miss on 88. On hit: Z-ADD SPXAR# to ECUS#, MOVEL *BLANKS then MOVEL SPXNAM to PAYNAM (payer name and account reference displayed). 3. On miss (88): MOVEL *BLANK PAYNAM, MOVEL ERR,2 to ERROR ("Payer Number not exist, please check !"), SETON 21, GOTO START. 4. Else branch (PAYNUM = 0, redundant with step 1): MOVEL ERR,1 to ERROR, SETON 21, GOTO START. |
| Files Used | SPMPAX (chain read) |
| Error Codes | ERR,1 (message 01), ERR,2 (message 02) |

### 3.5 SPM077 -- SPM078 Handoff and Return Handling

| Field | Description |
|---|---|
| Function Name | NXTSCR tag |
| Description | Hands the payer to the booking and billing screen and reinitialises on return |
| Trigger | KG (Cmd07) pressed with a validated payer |
| Inputs | INNUMB (5,0), PAYNUM (8,0) |
| Processing | 1. CALL 'SPM078' PARM INNUMB, PARM PAYNUM. 2. On return: if KEY3 = 'KA': GOTO END (exit). Note: KEY3 is only set to 'KA' in the KA block, which exits the program directly, so this exit branch appears unreachable from the staged source. 3. Otherwise: Z-ADD 0 PAYNUM, MOVEL *BLANKS PAYNAM, Z-ADD 0 ECUS#, GOTO START (clean entry screen for the next payer). |
| Programs Called | SPM078 (booking and billing next screen -- Not found) |

### 3.6 SPM077 -- Program Exit

| Field | Description |
|---|---|
| Function Name | END tag |
| Description | Program termination |
| Processing | SETON LR, RETRN |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SPM077CL) | Verify user identity; gate entry | IBM i user profile | Authenticated internal number; go/no-go | SGM580 |
| Screen Setup (mainline) | Load header, dates, time; prepare lookup key | INNUMB | Decorated screen data; payer key (PAYNUM + STYPE='0') | MENUCTL, INVDAT, DAT508, DAT507 |
| Screen Controller (START tag) | Drive the SCRN1 loop; route command keys | User keystrokes | Screen display, validation, handoff | SPM077FM |
| Payer Validator | Check payer number present and existing; load display fields | PAYNUM from SCRN1 | Found/not-found; error text; PAYNAM/ECUS# | SPMPAX |
| Payer Search Router | Cmd02 opens the payer search and returns a number | KB from SCRN1 | PAYNUM filled by SPM064 | SPM064 |
| Booking Handoff (NXTSCR tag) | Pass internal number and payer number to SPM078; reinitialise on return | KG + validated PAYNUM | SPM078 call; reset screen state | SPM078 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SPM077CL** retrieves the AS/400 user profile (RTVUSRPRF) and calls SGM580 with the
   school user type, the user profile, minimum access level 1, and program name 'SPM077'.
   If the returned cancellation code is not 'OK', the program ends silently with no
   message.
2. On success, SPM077CL calls SPM077 passing the school user internal number (&INNBR).
3. **SPM077** chains MENUCTL for the centred system name and footer text, opens/chains/
   closes the INVDAT current-date record (result unused), calls DAT508 to obtain the
   current date with century (SCDATE) and TIME for the current time, calls DAT507 to
   convert the screen date to year-month-day (result stored in CURDTE, never used), fixes
   the payer type code STYPE to '0', and builds the SPMPAX key list (PAYNUM + STYPE).
4. The main screen (SCRN1) is displayed with the date (row 1), time (row 2), payer
   number entry (row 8), and the command keys Cmd01/Cmd02/Cmd07 (row 22).
5. **Command key routing on SCRN1:** Cmd01 exits the program. Cmd02 calls SPM064 (payer
   search), which returns a payer number into PAYNUM. On every cycle (Enter or Cmd07),
   the payer is validated: zero -> error 01; not found in SPMPAX (key = payer number +
   type code '0') -> payer name cleared, error 02; found -> payer name (SPXNAM) and
   account reference (SPXAR#) copied to the screen.
6. If Cmd07 (Accept) was not pressed in that cycle, control returns to SCRN1.
7. If Cmd07 was pressed, SPM078 is called with INNUMB and PAYNUM. When SPM078 returns,
   the program either exits (if the KEY3 return flag is 'KA' -- a branch that appears
   unreachable from staged source) or clears PAYNUM/PAYNAM/ECUS# and re-displays SCRN1
   for the next payer.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`
> Description: SPM077 main process flow -- authentication through SCRN1 key routing,
> payer validation, SPM078 handoff, and reinitialisation.

```mermaid
flowchart TD
    A[Menu option S703 selected] --> B[SPM077CL retrieves user profile via RTVUSRPRF]
    B --> C{SGM580 school user check with access level 1 returns OK}
    C -->|not authorised| X[Exit silently to menu]
    C -->|authorised| E[Load screen header from MENUCTL, read INVDAT, fetch current date and time via DAT508 and TIME]
    E --> G[SCRN1 displayed: payer number entry, date, time]
    G --> H{User action}
    H -->|Cmd01 Return| X
    H -->|Cmd02 Payer Search| J[SPM064 payer search screen returns a payer number]
    J --> N{Payer number zero}
    H -->|Enter or Cmd07 Accept| N
    N -->|yes| O[Error 01: Payer Number cannot be blank]
    N -->|no| P{Payer found in SPMPAX with type code 0}
    P -->|no| Q[Error 02: Payer Number not exist, payer name cleared]
    P -->|yes| L[Load payer name and account reference onto screen]
    L --> S{Cmd07 Accept pressed}
    S -->|no| G
    S -->|yes| T[SPM078 booking and billing screen called with internal number and payer number]
    T --> U{Return flag KA set}
    U -->|yes| X
    U -->|no| V[Clear payer number, payer name, account reference]
    V --> G
    O --> G
    Q --> G
```

---

## 6. Decision Logic

### 6.1 Command Key Routing (each SCRN1 cycle)

| Condition | Action |
|---|---|
| KA (Cmd01) pressed | KEY3 = 'KA'; GOTO END -- program exits |
| KB (Cmd02) pressed | CALL SPM064 (PAYNUM in/out, error transfer on 80); then payer validation (6.2) |
| Enter or KG (Cmd07) pressed, no KB | Payer validation (6.2) |
| After validation, KG not pressed | GOTO START -- re-display SCRN1 |
| After validation, KG pressed | Fall through to NXTSCR -- call SPM078 (3.5) |

### 6.2 Payer Validation (every cycle, after KA/KB blocks)

| Step | Condition | Action |
|---|---|---|
| 1 | PAYNUM = 0 | ERR,1 "Payer Number cannot be blank !"; indicator 21 set; GOTO START |
| 2 | PAYNUM not 0 | CHAIN SPMPAX by key (PAYNUM + STYPE='0'), miss on 88 |
| 3 | Chain hit | Z-ADD SPXAR# to ECUS#; PAYNAM = SPXNAM (blanks first) -- payer displayed |
| 4 | Chain miss (88) | PAYNAM blanked; ERR,2 "Payer Number not exist, please check !"; indicator 21 set; GOTO START |
| 5 | Else (PAYNUM = 0, redundant path) | ERR,1; indicator 21 set; GOTO START |

### 6.3 Return From SPM078 (NXTSCR tag)

| Condition | Action |
|---|---|
| KEY3 = 'KA' | GOTO END -- exit. Note: KEY3 is only set to 'KA' in the KA block, which exits directly, so this branch appears unreachable from staged source |
| Otherwise | PAYNUM = 0; PAYNAM blanks; ECUS# = 0; GOTO START (reinitialised entry screen) |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Program start (mainline) | SPM077CL calls SPM077 after SGM580 success | Header/date/time loaded; payer key prepared; SCRN1 displayed |
| SCRN1 awaiting input | EXFMT SCRN1 returns (any key) | Command key routing (6.1) |
| Payer search (Cmd02) | KB pressed | SPM064 runs; on return, payer validation (6.2) |
| Validation failure | PAYNUM zero or not found | Error line populated, indicator 21 set, SCRN1 re-displayed |
| Payer validated | SPMPAX hit | Payer name and account reference displayed; waiting for Cmd07 |
| Booking screen | KG pressed after validation | SPM078 runs with INNUMB + PAYNUM |
| Post-booking return | SPM078 returns | If KEY3 = 'KA': exit (appears unreachable); else fields cleared, SCRN1 re-displayed |
| Program exit | KA pressed on SCRN1 (or unreachable post-booking branch) | SETON LR, RETRN |

---

## 8. Business Rules

# AdHoc Organization Booking Billing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the AdHoc
Organization Booking Billing module (SPM077) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code (SPM077CL, SPM077, SPM077FM).
Statements marked "Unable to determine from source code" indicate areas where the staged
source does not provide sufficient evidence to make a definitive claim.

This module is the first (entry) screen of the ad-hoc organization booking billing
transaction. It identifies and validates the paying customer (payer), then hands the
payer over to the next screen (SPM078) where the actual booking and billing is entered.
SPM078's source is not staged; its behaviour is not described in this document.

**DDS screen references:** SCRN1 (payer entry) -- confirmed from local read of
SPM077FM.DSPF. Green-screen title: 'AdHoc Billing For Organization Booking '.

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

The AdHoc Organization Booking Billing module allows authorised school staff to start an
ad-hoc billing transaction for an organization's studio booking. On a single screen the
user enters or searches for a payer (paying customer), the system validates the payer
against the Payer Account table and displays the payer's name and account reference, and
-- on acceptance -- the system opens the next screen where the booking details and
billing are entered.

This module itself performs no create, update, or delete of any business record. It is a
read-only entry and validation step; all booking and billing data is handled by the next
screen's program (SPM078), whose source is not staged in this project.

| Property | Value |
|---|---|
| Module Name | AdHoc Organization Booking Billing |
| Module No. (source manifest) | S703 |
| Primary Program | SPM077 |
| Controller | SPM077CL |
| Screen File | SPM077FM |
| DDS Record Formats | SCRN1 (payer entry, 24 rows x 80 columns) |
| Primary Database File | SPMPAX -- Payer Account (lookup only) |
| Related Files | MENUCTL (screen header/footer), INVDAT (system current date) |
| Downstream Program | SPM078 -- booking/billing next screen (source not staged) |
| Business Area | Music School Administration -- organization/studio booking family |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The source manifest
("Menu and Programs - 16122026 SCH_Fritz.csv", row for S703) lists the called program as
SPM077CL. Access requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the AdHoc Organization Booking Billing option |
| 4 | The system silently checks the School User registration and access level |
| 5 | If authorised, the AdHoc Organization Booking Billing screen (SCRN1) opens |

If the access check fails, the program ends silently and the user is returned to the
calling menu with no message.

---

## 3. User Stories

The full user stories, acceptance criteria, and screen detail are in the companion
document SPM077-User-Stories.md.

- US-001: Secure Access to AdHoc Organization Booking Billing
- US-002: Enter and Validate a Payer Number
- US-003: Search for a Payer From the Payer Search Screen
- US-004: Accept the Payer and Open the Booking and Billing Screen
- US-005: Process Multiple Payers in One Session
- US-006: Exit the Module

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SPM077CL) retrieves the IBM i user profile and calls the
school user authority program SGM580 with the user profile, a fixed school user type, the
minimum access level, and the program name 'SPM077'. If the check does not return 'OK',
the program ends immediately with no message to the user.

**Business Impact:**
- Pass: SCRN1 (green-screen title: 'AdHoc Billing For Organization Booking ') opens.
- Fail: The program exits silently. The user returns to the calling menu.

Source: SPM077CL.CLP -- SGM580 call and cancellation-code check.

### BR-002: Access Level Minimum of 1 (Hardcoded)

**Rule:** The minimum access level required to use this module is 1.

**Detail:** The threshold is fixed in the controller program. It cannot be changed
through any configuration screen -- a source code change and recompile are required.

Source: SPM077CL.CLP -- minimum-level variable initialised to 1.

### BR-003: Payer Number Must Not Be Blank

**Rule:** A payer number must be present before the system will do anything with the
screen content. If the payer number is zero (blank) when the user presses Enter or the
Accept key, or when the payer search returns nothing, the system rejects the input.

**Business Impact:**
- Fail: Error "Payer Number cannot be blank !" is shown and the payer number field is
  marked. The user must enter a payer number before continuing.

Source: SPM077.RPG -- zero-check on payer number with error message 01.

### BR-004: Payer Number Must Exist in the Payer Account Table

**Rule:** The entered payer number must exist as a record in the Payer Account table.
The lookup key is the payer number combined with a fixed type code of '0' that the
program always supplies. If no matching record is found, the system rejects the input.

**Business Impact:**
- Fail: Error "Payer Number not exist, please check !" is shown, the payer name is
  cleared, and the payer number field is marked. The user must correct the number.

Source: SPM077.RPG -- payer account lookup by payer number plus fixed type code, error
message 02 on miss.

### BR-005: Payer Name and Account Reference Are Auto-Displayed (Read-Only)

**Rule:** When a valid payer is found, the payer's name and account reference (the
internal customer account number) are loaded from the Payer Account table and displayed
on the screen. Both are display-only; the user cannot edit them on this screen.

**Business Impact:**
- The user gets immediate confirmation of whose account will be billed before proceeding
  to the booking and billing screen. The account reference is also carried forward to
  the next screen.

Source: SPM077.RPG -- copy of account reference and payer name fields to the screen on a
successful lookup.

### BR-006: Cmd02 Opens the Payer Search Screen

**Rule:** Pressing Cmd02 (Payer Search) opens a separate payer search screen (SPM064)
where the user can find a payer. When the search returns, the returned payer number is
immediately validated against the Payer Account table exactly as if it had been typed in.

**Business Impact:**
- Users who do not know the payer number can still find and select the correct payer.
- Whatever the search screen returns is re-validated, so a stale or invalid number cannot
  reach the booking screen.

Source: SPM077.RPG -- Cmd02 block: call to SPM064 followed by payer account lookup.

### BR-007: Cmd07 Accept Hands the Payer to the Booking and Billing Screen

**Rule:** Pressing Cmd07 (Accept) with a validated payer number opens the next screen of
the transaction (SPM078). The system passes the authenticated user's internal number and
the payer number. What happens on that screen (booking entry, billing) is outside this
module.

**Business Impact:**
- Pass: The booking/billing screen opens for the selected payer.
- The payer validation of BR-003 and BR-004 must have passed for the user to reach this point.

Source: SPM077.RPG -- Accept block: call to SPM078 with internal number and payer number.

### BR-008: After Returning From the Booking Screen the Entry Screen Reinitialises

**Rule:** When control returns from the booking/billing screen, the program checks a
return flag. If the flag indicates the user chose to return to this module's start, the
module exits. Otherwise the payer number, payer name, and account reference are cleared
and the entry screen is displayed again for the next payer.

**Business Impact:**
- The user can process several organization booking billings in one session without
  re-entering through the menu.
- Note: in the staged source the return flag is only ever set when the user presses
  Cmd01 on this screen, which exits the program directly; the exit path after returning
  from the booking screen therefore appears to be unreachable. See Known Gaps.

Source: SPM077.RPG -- return handling after the call to SPM078.

### BR-009: Cmd01 Returns to the Menu

**Rule:** Pressing Cmd01 (Return) on the entry screen exits the module and returns to
the calling menu.

Source: SPM077.RPG -- Cmd01 block: sets the return flag and ends the program.

### BR-010: This Module Is Read-Only

**Rule:** SPM077 performs no create, update, or delete of any database record. It reads
the Payer Account table for lookups and the system control and current-date records for
screen decoration only. All booking and billing data changes happen in the downstream
program SPM078.

**Business Impact:**
- Running this module cannot corrupt booking or billing data. No records are written
  even if the user accepts a payer.

Source: SPM077.RPG -- no write, update, or delete operations present in the staged source.

### BR-011: Screen Shows the Current Date and Time

**Rule:** The entry screen header shows the current system date (converted to include
the century) and the current time. The date is obtained through shared date utility
programs rather than by reading the system date directly.

**Business Impact:**
- The user can see when the transaction is being processed. If the shared date utilities
  are unavailable in a target environment, the date/time display will fail.

Source: SPM077.RPG -- calls to the shared date utilities and the time function at
program start.

### BR-012: Screen Header and Footer Come From the System Control Record

**Rule:** The centred system name shown across the top of the screen and the footer
text line are taken from a single shared system control record (MENUCTL). The control
record is read at program start and is never updated by this module.

Source: SPM077.RPG -- chain to MENUCTL at program start.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option S703 selected] --> B[SPM077CL retrieves user profile]
    B --> C{SGM580 school user check with access level 1 passes}
    C -->|not authorised| X[Exit silently to menu]
    C -->|authorised| E[Load screen header from MENUCTL, fetch current date and time]
    E --> G[SCRN1 displayed: payer number entry, date, time]
    G --> H{User action}
    H -->|Cmd01 Return| X
    H -->|Cmd02 Payer Search| J[SPM064 payer search screen returns a payer number]
    J --> N{Payer number zero}
    H -->|Enter or Cmd07 Accept| N
    N -->|yes| O[Error 01: Payer Number cannot be blank]
    N -->|no| P{Payer found in Payer Account table with type code 0}
    P -->|no| Q[Error 02: Payer Number not exist]
    P -->|yes| L[Load payer name and account reference onto screen]
    L --> S{Cmd07 Accept pressed}
    S -->|no| G
    S -->|yes| T[SPM078 booking and billing screen called with internal number and payer number]
    T --> U{Return flag set to Return}
    U -->|yes| X
    U -->|no| V[Clear payer number, payer name, account reference]
    V --> G
    O --> G
    Q --> G
```

Numbered walkthrough:

1. The user selects AdHoc Organization Booking Billing from the menu. SPM077CL
   retrieves the user profile and calls SGM580 (school user type, minimum level 1,
   program name SPM077). On failure the program exits silently.
2. On success SPM077 loads the system control record (screen header/footer), reads the
   system current-date record, obtains the current date with century via the shared date
   utility, and displays SCRN1 with the date and time.
3. The user either types a payer number, or presses Cmd02 to open the payer search
   screen (SPM064) and select one.
4. On every screen cycle (Enter or Cmd07), the system checks:
   - Payer number is zero: error 01 "Payer Number cannot be blank !", back to SCRN1.
   - Payer number not found in the Payer Account table (payer number plus fixed type
     code '0'): error 02 "Payer Number not exist, please check !", payer name cleared,
     back to SCRN1.
   - Payer found: payer name and account reference are displayed.
5. If Cmd07 (Accept) was not pressed in that cycle, control returns to SCRN1.
6. If Cmd07 was pressed, SPM078 is called with the internal number and payer number.
   When SPM078 returns, the program either exits (return flag) or clears the payer
   fields and re-displays SCRN1 for the next payer.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Payer Number (Enter, Cmd07, or after Cmd02) | Must not be zero/blank | "Payer Number cannot be blank !" -- payer field marked, back to SCRN1 |
| V-002 | SCRN1 | Payer Number (Enter, Cmd07, or after Cmd02) | Must exist in the Payer Account table, key = payer number plus fixed type code '0' | "Payer Number not exist, please check !" -- payer name cleared, payer field marked, back to SCRN1 |
| V-003 | SCRN1 | Return from Cmd02 payer search (SPM064) | The search program must return normally | The program has a defined error transfer for a failed search call, but the transfer target is not defined in the staged source. Unable to determine from source code. |

---

## 7. Data Entities

### Payer Account (SPMPAX)

**Purpose:** Register of payers (paying customers) for the school. This module reads it
only, to validate the entered payer and to display the payer name and account reference.
The file definition is not staged; only the fields used by SPM077 are documented here.

| Business Field Name | Description | Rule |
|---|---|---|
| Payer Number | Numeric identifier of the payer; entered by the user on SCRN1 | 8-digit numeric entry field; must exist with type code '0' (BR-004) |
| Type Code | Fixed part of the Payer Account lookup key supplied by this program | Always '0' in this module; business meaning of the code values: Unable to determine from source code |
| Account Reference | Internal customer account number of the payer | Display-only on row 9 of SCRN1; carried forward to SPM078 |
| Payer Name | Name of the payer | Display-only on row 8 of SCRN1 (pink) |

### System Control (MENUCTL)

**Purpose:** Single shared control record providing the centred system name (screen
header, row 1) and the screen footer text (row 21). Read-only for this module.

| Business Field Name | Description |
|---|---|
| System Name (centred) | Shown centred in the top header row |
| Screen Name | Footer line shown at the bottom of SCRN1 |

### Current Date (INVDAT)

**Purpose:** System current-date record. The module opens and reads it at startup, but
the displayed date is actually derived through the shared date utility (BR-011); the
record read at startup is not used further by any visible screen logic.

### School User (via SGM580)

**Purpose:** Register of authorised school staff. Used by the authentication gate before
SCRN1 opens. The authenticated user's internal number is passed to SPM077 and forwarded
to SPM078.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (called by SPM077CL with minimum level 1 and program name 'SPM077') | Available (known-available shared utility, batch spec 10.5 list) |
| SPM064 | Payer search screen (Cmd02); returns the selected payer number | Not found (source not staged) |
| SPM078 | Booking and billing next screen (Cmd07); receives internal number and payer number | Not found (source not staged) |
| DAT508 | Current date with century for the screen header | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT507 | Date format conversion (day-month-year to year-month-day) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DATCHG | Date conversion sub-utility (called by DAT508, not directly by SPM077) | Available (known-available shared utility) |
| DAT505 | Date utility (called by DAT508, not directly by SPM077) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SPMPAX -- Payer Account | Read (lookup by payer number plus type code) | File definition not staged; fields PAYNUM, STYPE, SPXAR#, SPXNAM used |
| MENUCTL -- System Control | Read (single control record at startup) | Available (CTLSRC, staged) |
| INVDAT -- Current Date | Read (opened, read, closed at startup) | System current-date file; staged copy available |
| SPMIVHL1 -- Invoice View (logical file on SPMIVH) | Defined in the program's file section but never accessed | Stale definition carried over from a template; the logical file definition is staged (SPMIVHL1.lf), the base file SPMIVH is not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SPM077CL with the IBM i user profile, school user type, minimum level 1, and program name 'SPM077' |
| Access level | Hardcoded as 1 in SPM077CL; requires a source change to modify |
| Failure behaviour | If the authority check does not return 'OK', the controller ends the program silently with no message |
| Record locking | Not applicable -- the module performs no writes |
| No confirmation prompts | Not applicable -- no deletions or updates in this module |
| Downstream authority | SPM078 (next screen) is called from within an already-authenticated session; its own checks: Unable to determine from source code (SPM078 not staged) |

---

## 10. Error Messages

All error messages are stored in a compile-time message table in SPM077 (5 entries,
60 characters each). Only messages 01 and 02 are referenced by the staged source.

| ID | Message Text (verbatim) | When Shown | Screen Location |
|---|---|---|---|
| 01 | "Payer Number cannot be blank !" | Payer number is zero on Enter, Cmd07, or after a Cmd02 search that returned nothing | SCRN1 row 20, highlighted red; payer number field marked |
| 02 | "Payer Number not exist, please check !" | Payer number (with type code '0') not found in the Payer Account table | SCRN1 row 20, highlighted red; payer name cleared; payer number field marked |
| 03 | "Payer has no Booking to View, please check !" | Not referenced anywhere in the staged SPM077 source | -- (stale template message; the twin program SPM073 contains a commented-out block that uses this message for an outstanding-invoice check) |
| 04 | "This is not Organization Customer, please check !" | Not referenced anywhere in the staged SPM077 source | -- (stale message; the organization-customer check, if any, would be in SPM078: Unable to determine from source code) |
| 05 | "This customer has record in StudioBooking, key in by Payer!" | Not referenced anywhere in the staged SPM077 source | -- (stale message relating to studio booking records) |

> **Note:** Messages 03, 04 and 05 are carried over from the family template (see SPM073,
> the near-identical sibling module). Their wording is preserved verbatim as it appears in
> the source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Downstream screen source not staged | SPM078 (the booking and billing screen) is not staged. What the user actually enters, what is billed, and what records are written after Cmd07 Accept cannot be documented from this module. | BR-007, BR-008 |
| Payer search program not staged | SPM064 (Cmd02 payer search) is not staged. The search criteria and results layout are unknown; only its interface (returns a payer number) is provable. | BR-006 |
| Payer Account file definition not staged | SPMPAX's full field list, key structure and library are unknown; only the four fields used by SPM077 are documented. | BR-004, BR-005 |
| Unused message 04 suggests a missing check | "This is not Organization Customer, please check !" is defined but never raised by SPM077. If the organization-customer validation lives in SPM078, it is not verifiable from staged source. | BR-004 |
| Copy/paste residue in the source | The RPG header comment says "AdHoc Studio Booking Billing" (the studio variant, not organization); the display file references the INVMST file without using it; an invoice-view file (SPMIVHL1) is defined but never accessed; a date conversion is performed whose result is never used; the system date record is read at startup and never used. These leftovers are harmless at runtime but complicate maintenance and migration. | -- |
| Return-from-next-screen exit path appears unreachable | After SPM078 returns, the program can only exit if a return flag was set; that flag is only ever set when the user presses Cmd01 on this screen, which exits directly. The exit branch after the next screen therefore appears to be dead code in the staged source. | BR-008 |
| Undefined error transfer for the search call | If the SPM064 search call fails, the program is written to transfer to a label that is not defined in the staged source. Behaviour in that situation: Unable to determine from source code. | V-003 |
| Minimum access level hardcoded | Level 1 is fixed in the controller; changing it requires a code change and recompile. | BR-002 |
| Shared date utilities | Date display depends on DAT508/DAT507 (and their sub-utilities). If they are absent from a target environment, the screen date/time will not display. | BR-011 |

---

## 12. Considerations for Modernisation

1. **Consolidate the family entry screens.** SPM077 is a near-identical twin of SPM073
   (View Organization Booking Detail) and its siblings in the SPM0xx booking family. A
   single shared "select and validate payer" component would remove the duplicated code
   and the divergent stale messages.

2. **Remove the copy/paste residue.** Delete the unused invoice-view file definition,
   the unused INVMST display-file reference, the unused date conversion, the unused
   system-date read, and the unused error messages 03-05 (or wire them to real checks).

3. **Fix the header description.** The RPG header comment reads "AdHoc Studio Booking
   Billing" but the module is the organization variant; correct the comment so future
   maintainers are not misled.

4. **Make the access level configurable.** The minimum level (1) is hardcoded in the
   controller; it should be a security configuration parameter.

5. **Replace shared date utilities with built-in date handling.** Modern IBM i handles
   date formats natively, removing the DAT508/DAT507/DATCHG/DAT505 dependency chain.

6. **Define explicit error handling for the payer search call.** The failed-search error
   transfer currently points at an undefined label; replace with an explicit, tested
   error path.

7. **Review the return handling from the booking screen.** The exit branch after SPM078
   appears unreachable; either the next screen should return a real flag or the branch
   should be removed, and the reinitialise behaviour (clear payer fields) should be the
   documented path.

8. **Verify the organization-customer rule end-to-end.** Message 04 implies a business
   rule (only organization customers may use this entry) that cannot be confirmed from
   this module's source; confirm where and how it is enforced with the business owners.

---

*End of SPM077 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\ (SPM077.RPG, SPM077CL.CLP, SPM077FM.DSPF)*
*Document standard: Business View v2 | December 2026*

---

## 9. User Stories

# AdHoc Organization Booking Billing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the AdHoc Organization
Booking Billing module (SPM077CL/SPM077) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

This module is the entry screen of the ad-hoc organization booking billing transaction.
It identifies and validates the paying customer (payer) and then hands the payer to the
booking and billing screen (SPM078), whose source is not staged and whose behaviour is
therefore outside the scope of these stories.

---

## Metadata

| Field | Value |
|---|---|
| Module | AdHoc Organization Booking Billing |
| Module No. | S703 |
| Primary Program | SPM077 |
| Controller | SPM077CL |
| Menu | Music School Administration (source manifest row S703) |
| Access Level | 1 (hardcoded in the controller) |
| Source Files | SPM077CL.CLP, SPM077.RPG, SPM077FM.DSPF |
| Business Area | Music School Administration -- organization/studio booking family |
| Primary Users | School administration users (fee/billing staff) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the AdHoc Organization Booking Billing module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Identifying the Payer | US-002, US-003 | Entering or searching the paying customer |
| Epic 3: AdHoc Booking and Billing Entry | US-004, US-005 | Accepting the payer and processing several in a row |
| Epic 4: Session and Exit | US-006 | Leaving the module cleanly |

---

## How to Access This Module

This module is accessed from the Music School Administration menu, per the source
manifest ("Menu and Programs - 16122026 SCH_Fritz.csv", row S703). Access is subject to
the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | S703 -- AdHoc Organization Booking Billing | SPM077CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the AdHoc Organization Booking Billing module and
what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to AdHoc Organization Booking Billing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the AdHoc Organization Booking
Billing module,
**so that** organization booking billing data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member selects the module, when the system checks the user's identity
  against the list of registered School Users at the minimum access level for this
  module, then only users who pass the check are allowed in.
- Given an authorised user passes the access check, then the payer entry screen opens
  immediately with the current date and time shown in the header.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access
level 1 applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date
user accounts and access levels. If the register or the authority program is
unavailable, no one can open this module.

#### User Interface

No screen is presented to the user during the access check. The check runs silently
before any screen is displayed. If the user passes, the AdHoc Organization Booking
Billing screen opens immediately. If the user does not pass, the system returns quietly
to the calling menu. (green-screen title: 'AdHoc Billing For Organization Booking ')

---

## Epic 2: Identifying the Payer

This epic covers how the user identifies the paying customer (payer) for the ad-hoc
organization booking billing -- either by typing the payer number or by using the payer
search screen.

---

### US-002 | Enter and Validate a Payer Number

**As a** school administration user,
**I want to** type the payer number directly and have the system confirm whose account
it is,
**so that** I bill the correct organization without having to look the number up.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a valid payer number and press Enter: the system looks up the payer in
  the Payer Account table (the lookup always uses the fixed type code '0') and displays
  the payer's name and account reference on the screen.
- Given I type a payer number that does not exist in the Payer Account table and press
  Enter: the system shows "Payer Number not exist, please check !", clears the payer
  name, marks the payer number field, and waits for a corrected number.
- Given I press Enter with no payer number: the system shows "Payer Number cannot be
  blank !" and waits for a number.
- Given a payer is validated: the payer name and account reference are display-only; I
  cannot edit them on this screen.

**Business Rules Covered:** BR-003 (payer number must not be blank), BR-004 (payer must
exist in the Payer Account table with type code '0'), BR-005 (payer name and account
reference auto-displayed)

#### User Interface

**Screen:** AdHoc Organization Booking Billing (green-screen title: 'AdHoc Billing For
Organization Booking '). A full-screen form (24 rows x 80 columns). Header shows the
system name, the current date (row 1) and time (row 2). Body: "Payer Number.:" entry
field (numeric, up to 8 digits) on row 8; payer name displayed in pink on row 8; account
reference displayed on row 9. Footer: "Cmd 01 = Return", "Cmd 02 = Payer Search",
"Cmd 07 = Accept". Errors appear in red on row 20.

---

### US-003 | Search for a Payer From the Payer Search Screen

**As a** school administration user,
**I want to** open a payer search screen and select a payer without knowing the number,
**so that** I can bill the correct organization even when I only remember the name or
other details.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the entry screen: a separate payer search screen opens.
- Given I select a payer in the search screen and return: the payer number is filled in
  on the entry screen and immediately re-validated against the Payer Account table.
- Given the search returns nothing: the entry screen shows "Payer Number cannot be
  blank !" and waits for input.
- Note: the search screen's own layout and search criteria are not documented here --
  its program (SPM064) is not staged. Unable to determine from source code.

**Business Rules Covered:** BR-006 (Cmd02 opens the payer search and the result is
re-validated), BR-003, BR-004 (validation applies to the returned number)

#### User Interface

**Screen:** AdHoc Organization Booking Billing -- Payer Search (the entry screen offers
the "Cmd 02 = Payer Search" key on row 22). The search itself runs on a separate screen
owned by program SPM064. (green-screen title: 'AdHoc Billing For Organization Booking '
on the entry screen; search screen title not available -- SPM064 not staged)

---

## Epic 3: AdHoc Booking and Billing Entry

This epic covers the hand-off of the validated payer to the booking and billing screen
and the ability to process several payers in one session.

---

### US-004 | Accept the Payer and Open the Booking and Billing Screen

**As a** school administration user,
**I want to** accept a validated payer and have the booking and billing screen open for
that payer,
**so that** I can enter the ad-hoc organization booking and the related billing in one
continuous transaction.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a payer number has been validated (payer name and account reference displayed)
  and I press Cmd07 (Accept): the booking and billing screen (SPM078) opens, receiving
  my user identity and the payer number.
- Given I have not validated a payer: I cannot reach the booking screen -- the blank
  check (error 01) and the existence check (error 02) block the path first.
- Given the booking screen is open: everything that happens there (booking entry,
  billing, records written) is handled by SPM078 and is outside this module. Unable to
  determine from source code for SPM078.

**Business Rules Covered:** BR-007 (Cmd07 hands the payer to SPM078 with the internal
number and payer number), BR-003, BR-004 (validation is a precondition)

#### User Interface

**Screen:** AdHoc Organization Booking Billing -- Accept (the "Cmd 07 = Accept" key is
shown in red at row 22). On acceptance the booking and billing screen (SPM078) takes
over. (green-screen title: 'AdHoc Billing For Organization Booking ' on the entry
screen; SPM078 screen title not available -- SPM078 not staged)

---

### US-005 | Process Multiple Payers in One Session

**As a** school administration user,
**I want to** return to a clean entry screen after finishing one organization's
booking billing,
**so that** I can process the next payer immediately without re-entering the menu.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I have been working on the booking and billing screen and control returns to
  this module: the payer number, payer name, and account reference are cleared and the
  clean payer entry screen is displayed again.
- Given I want to stop working: I can exit the module from the entry screen (see US-006).
- Note: the staged source contains an additional "exit after the booking screen" branch
  keyed on a return flag, but that flag is only ever set when the user presses Cmd01 on
  the entry screen (which exits directly). As staged, the post-booking-screen exit
  branch appears unreachable. Unable to determine from source code how the running
  system actually behaves when the next screen requests an exit.

**Business Rules Covered:** BR-008 (reinitialise on return from the booking screen),
BR-010 (no records are written by this module)

#### User Interface

**Screen:** AdHoc Organization Booking Billing (green-screen title: 'AdHoc Billing For
Organization Booking '). On return from the booking screen, row 8 (payer number, payer
name) and row 9 (account reference) are blank and ready for the next payer.

---

## Epic 4: Session and Exit

This epic covers how the user leaves the module.

---

### US-006 | Exit the Module

**As a** school administration user,
**I want to** leave the module at any time from the entry screen,
**so that** I can return to the menu without affecting any data.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I am on the payer entry screen and I press Cmd01 (Return): the module closes
  and I am returned to the calling menu.
- Given I exit: no records are created, updated, or deleted by this module (it is
  read-only), so exiting is always safe.

**Business Rules Covered:** BR-009 (Cmd01 exits), BR-010 (read-only module)

#### User Interface

**Screen:** AdHoc Organization Booking Billing (green-screen title: 'AdHoc Billing For
Organization Booking '). The "Cmd 01 = Return" key is shown at row 22, column 3.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Downstream screen not documented | The booking and billing screen (SPM078) is where the actual billing happens, but its source is not staged. Nothing in this module's documentation describes what is entered or written there. | US-004, US-005 |
| Payer search not documented | The payer search screen (SPM064) source is not staged; its search criteria and layout are unknown. | US-003 |
| Payer table structure unknown | Only the four payer fields used by this module are known; the full Payer Account table definition is not staged. | US-002 |
| Organization-customer check unverified | A message defined in this module ("This is not Organization Customer, please check !") is never raised here. If a business rule restricts this entry to organization customers, the enforcement point cannot be confirmed from staged source. | US-002, US-004 |
| Copy/paste residue | The module was clearly copied from the studio booking variant (wrong description in the program header, unused invoice-view file definition, unused file reference, unused date conversion, unused system-date read, three unused error messages). Harmless at runtime, but a maintenance and migration risk. | All |
| Post-booking-screen exit branch appears unreachable | The branch that would exit the module after the booking screen relies on a flag that the staged source never sets on that path. The real exit behaviour of the running transaction is unproven. | US-005 |
| Minimum access level is hardcoded | The required access level (1) is set in the program source code. Changing it requires a code change and recompile, not a configuration setting. | US-001 |
| Shared date utilities | Date/time display depends on shared utility programs that are not part of this module. If they are unavailable in a target environment, the header date/time will not display. | US-001 |

---

## Considerations for Modernisation

1. **Share the payer-selection step across the booking family.** The entry screens of
   the SPM0xx organization/studio booking modules are near-identical copies. A single
   shared "select and validate payer" component (web or modernized) would eliminate the
   duplicated code and the divergent stale messages.

2. **Document or remove the unused messages.** Messages 03, 04 and 05 ("no Booking to
   View", "not Organization Customer", "record in StudioBooking") are never raised by
   this module. Confirm with the business owners which screen is meant to raise them and
   wire them up, or remove them.

3. **Fix the module description.** The program header says "AdHoc Studio Booking
   Billing" while the module is the organization variant; correct the comment and the
   display-file leftovers (unused file reference, unused invoice-view definition).

4. **Make the access level configurable.** The minimum access level is currently a fixed
   value in the controller. In a modern system this should be configurable through the
   security administration screens.

5. **Replace shared date utilities with built-in date handling.** The header date/time
   depends on a chain of external date utilities. Modern IBM i handles date formats
   natively, removing the dependency.

6. **Define explicit error handling for the payer search call.** If the search program
   fails, the staged code transfers to a label that is not defined. A modern
   implementation needs an explicit, tested error path (for example, an on-screen
   "search failed, please retry" message).

7. **Clarify the return contract with the booking screen.** The next screen (SPM078) and
   this screen have an implicit return-flag convention that appears broken as staged.
   Define and test the contract: what does the booking screen return, and how does the
   user exit the whole transaction.

8. **Verify the organization-customer rule end-to-end.** If only organization customers
   may use this entry, confirm where the check happens (this module or the booking
   screen) and make it visible to users.

---

*Document standard: Business View v2 | December 2026*
*Stories traced to local staged source: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\ (SPM077.RPG, SPM077CL.CLP, SPM077FM.DSPF)*

---

## 9A. Embedded ERD (Business View)

# AdHoc Organization Booking Billing
## Entity Relationship Diagram (Business View)

> **Module:** AdHoc Organization Booking Billing (SPM077CL / SPM077)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMPAX, MENUCTL, INVDAT, SPMIVH (via SPMIVHL1, defined but not accessed)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

This module is read-only. It does not create, update, or delete any business record. The
entities below show what the module reads and how the screen relates to them.

| Business Entity | Physical File | Key (known parts) | Role in this module |
|---|---|---|---|
| Payer Account | SPMPAX | Payer number + type code (file definition not staged; key used by lookup = payer number plus fixed type code '0') | Central lookup -- payer validated, payer name and account reference displayed |
| AdHoc Billing Entry Screen | SPM077FM (display record SCRN1) | -- | The screen record of this module: payer number entry, payer name and account reference display |
| School User | (via SGM580; register file not staged) | Internal user number | Authentication gate before the screen opens; internal number passed to SPM078 |
| System Control | MENUCTL | single control record (chained on key 1) | Screen header (centred system name) and footer text |
| Current Date | INVDAT | single current-date record | Read at startup; displayed date is derived via the shared date utility |
| Invoice View (student/class/start date, active invoices) | SPMIVH via logical file SPMIVHL1 | STNUMB + STTYPE + SCLNUM + SIHCSD (per staged SPMIVHL1.lf) | Defined in the program's file section but NEVER accessed by SPM077 -- stale template definition |

---

## 2. ERD Diagrams

> **Figure 1 -- AdHoc Organization Booking Billing: Entity Structure and Usage**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Description: The AdHoc Billing Entry screen (SCRN1) at the centre, looked-up Payer
> Account records, the School User authentication source, and the System Control and
> Current Date records that decorate the screen.

```mermaid
erDiagram
    ADHOC_BILLING_ENTRY_SCREEN {
        num PayerNumber "entered, up to 8 digits"
        char PayerName "display only"
        num AccountReference "display only, from payer account"
        num InternalUserNumber "passed from auth, forwarded to next screen"
    }
    PAYER_ACCOUNT {
        num PayerNumber PK "lookup key part 1"
        char TypeCode PK "lookup key part 2, fixed 0 in this module"
        num AccountReference "internal customer account number"
        char PayerName "name of the payer"
    }
    SCHOOL_USER {
        num InternalNumber PK "school user internal number"
        char UserName "display name"
        num AccessLevel "minimum 1 required for this module"
    }
    SYSTEM_CONTROL {
        char SystemNameCentred "screen header row 1"
        char ScreenTitle "screen footer row 21"
    }
    SYSTEM_DATE {
        date CurrentDate "system current date record"
    }
    ADHOC_BILLING_ENTRY_SCREEN }o--o| PAYER_ACCOUNT : "looked up by payer number and type code"
    SCHOOL_USER ||--o{ ADHOC_BILLING_ENTRY_SCREEN : "authorised user operates"
    ADHOC_BILLING_ENTRY_SCREEN }o--|| SYSTEM_CONTROL : "screen header and footer"
    ADHOC_BILLING_ENTRY_SCREEN }o--|| SYSTEM_DATE : "current date and time display"
```

> **Rendering note:** Entity names are business terms (UPPER_SNAKE); the physical file
> name appears in the Entity Overview table and the Entity Definitions headings only.
> The Invoice View (SPMIVH/SPMIVHL1) is deliberately omitted from the diagram because
> SPM077 never accesses it -- it is documented in Key Design Notes as a stale definition.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, the data
shape, and a note. Physical field names are those referenced by the staged SPM077 source.
Where a file definition is not staged, unknown fields are not listed.

---

### 3.1 Payer Account (SPMPAX)

**Purpose:** Register of payers (paying customers) for the school. SPM077 reads it to
validate the entered payer number and to display the payer name and account reference.
File definition not staged -- only the fields used by SPM077 are documented.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Payer Number | PAYNUM (as used in the lookup key) | Numeric, up to 8 digits | Identifier of the payer; entered on the screen; key part 1 |
| Type Code | STYPE | Character 1 | Key part 2; SPM077 always supplies the fixed value '0'. Business meaning of the code values: Unable to determine from source code |
| Account Reference | SPXAR# | Numeric 9,0 | Internal customer account number of the payer; displayed on screen row 9 |
| Payer Name | SPXNAM | Character 40 | Name of the payer; displayed on screen row 8 |

**Key design facts:**
- SPM077 builds its lookup key from Payer Number plus Type Code and always uses type
  code '0'; the full key structure of SPMPAX: Unable to determine from source code
  (file definition not staged).
- Read-only access in this module.

---

### 3.2 AdHoc Billing Entry Screen (SPM077FM, record SCRN1)

**Purpose:** The display record of this module. Not a database file -- it is the 24x80
green-screen form. Shown as an entity here because it is the hub of the module's data
flow.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Payer Number | PAYNUM | Numeric 8,0 (input) | User entry field, row 8; marked (highlighted + cursor) when an error occurs |
| Payer Name | PAYNAM | Character 40 (output) | Display only, row 8, pink |
| Account Reference | ECUS# | Numeric 9,0 (output) | Display only, row 9; value copied from the Payer Account record |
| Screen Date | SCDATE | Date 8,0 (output) | Current date with century, row 1, day-month-year display |
| Screen Time | TIME | Time (output) | Current time, row 2 |
| Error Message | ERROR | Character 60 (output) | Error text, row 20, red highlight |
| System Name (centred) | CTLCTR | Character 40 (output) | Header row 1, from System Control |
| Screen Title (footer) | CTLSCR | Character 78 (output) | Footer row 21, from System Control |

---

### 3.3 School User (via SGM580)

**Purpose:** Register of authorised school staff, used by the SGM580 authority check
before the screen opens. The register file definition is not staged; the interface is
known from the controller call (user profile, school user type, minimum level, internal
number out).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Internal User Number | (returned by SGM580 as &INNBR) | Numeric 5,0 | Passed into SPM077 and forwarded to SPM078 |
| Access Level | (checked by SGM580) | Numeric 1,0 | Minimum 1 for this module (hardcoded in SPM077CL) |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Single shared control record providing screen header and footer text.
Read-only. Source library: BIBASSRC/CTLSRC (staged in 01_SOURCE_FILE\_SUBPROGRAMS).
Accessed by chaining on key 1.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name (centred) | CTLCTR | Character 40 | Centred system name in header row 1 |
| Screen Title (footer) | CTLSCR | Character 78 | Footer line on row 21 |

---

### 3.5 Current Date (INVDAT)

**Purpose:** System current-date record. SPM077 opens it, chains it, and closes it at
startup; the displayed date is actually derived through the shared date utility (DAT508
reads the same record internally). A staged copy of the file definition is available
(01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Current Date | DATCUR | Numeric 6,0 | System date in day-month-year |
| Current Century | DATCEN | Numeric 1,0 | Century indicator used to build the full date |

---

## 4. Relationship Descriptions

All relationships in this module are **application-level usage relationships**. There
are no database-level foreign key constraints involved, and SPM077 writes nothing.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | AdHoc Billing Entry Screen (SCRN1) | Payer Account (SPMPAX) | Many-to-one lookup | Confirmed | The entered payer number plus the fixed type code '0' is used to look up the payer record. On a hit, the account reference (SPXAR#) and payer name (SPXNAM) are copied to the screen. On a miss, error 02 is raised. |
| R-002 | School User | AdHoc Billing Entry Screen (SCRN1) | One-to-many usage | Confirmed | The SGM580 check in SPM077CL gates access; the user's internal number is passed to SPM077 and forwarded to SPM078 on acceptance. |
| R-003 | AdHoc Billing Entry Screen (SCRN1) | System Control (MENUCTL) | Many-to-one read | Confirmed | The centred system name (row 1) and footer title (row 21) are read from MENUCTL at program start. No writes. |
| R-004 | AdHoc Billing Entry Screen (SCRN1) | Current Date (INVDAT) | Many-to-one read | Confirmed | The current-date record is read at startup; the header date is displayed via the shared date utility (DAT508, which also reads INVDAT). |
| R-005 | AdHoc Billing Entry Screen (SCRN1) | Invoice View (SPMIVH via SPMIVHL1) | None (defined, unused) | Confirmed | The program's file section defines the SPMIVHL1 logical file (invoice view by student/class/start date, active invoices only), but no statement in SPM077 ever opens, chains, or reads it. Stale template definition. |
| R-006 | Payer Account (SPMPAX) | Booking/Billing data (SPM078) | Not assessable | Not found | SPM078 receives the payer number and internal number; what it reads or writes (booking records, billing records): Unable to determine from source code (SPM078 not staged). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | SPM077 contains no write, update, or delete operations. It is a pure entry/validation screen. |
| Fixed type code in the payer lookup | The program always sets the type code to '0' before building the lookup key. The business meaning of the type code values cannot be determined from staged source; the sibling modules in the SPM0xx family use the same pattern. |
| Payer Account key partially unknown | SPMPAX's file definition is not staged; the key parts used by SPM077 (payer number plus type code) are confirmed from the program, the full key structure is not. |
| Stale invoice-view file definition | The F-spec defines *PMIVHL1 (logical file SPMIVHL1 on SPMIVH). The staged SPMIVHL1.lf confirms it is an invoice view (active invoices only, keyed by store number, store type, class number, invoice start date). SPM077 never accesses it. The twin program SPM073 defines the same file and contains a commented-out block that would use it for an outstanding-invoice check -- evidence this definition is template residue. |
| Unused date conversion | The program converts the screen date from day-month-year to year-month-day (DAT507) and stores the result in a field that is never used afterwards. Template residue. |
| Unused system-date read | The INVDAT open/chain/close at startup retrieves the current date record, but no visible screen logic uses it; the displayed date comes from the DAT508 utility. |
| Display file references INVMST | The DSPF has a file-level reference to the INVMST file, but no field uses REF-qualified inheritance from it, so it has no runtime effect. Template residue. |
| No database-level integrity | All lookups and validations are application-enforced; there are no foreign keys or constraints involved in this module. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Payer Account definition not staged | SPMPAX full field list, key structure, and library are unknown. | Migration and integration risk |
| Downstream entities unknown | SPM078 (booking/billing screen) is not staged; the booking and billing entities it maintains cannot be modelled. | Incomplete end-to-end ERD for the transaction |
| Payer search screen unknown | SPM064 (Cmd02) is not staged; the search screen and any files it uses are unmodelled. | Incomplete navigation model |
| Type code semantics unknown | The fixed type code '0' in the payer lookup has no documented meaning in staged source. | Business rule risk on migration |
| Stale definitions must be cleaned up | SPMIVHL1 file definition, INVMST display-file reference, unused date conversion, unused INVDAT read, and unused error messages 03-05 all carry over from the family template. | Maintenance and migration clutter |
| No constraints by design | The module relies entirely on application checks; direct database access bypasses everything. | Data integrity risk in full system context |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 (Section 2) | AdHoc Organization Booking Billing entity structure and usage relationships (business-term entity names) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder.
> **To view inline:** Open this `.md` file in VS Code, GitHub, or any Markdown renderer.
> The mermaid source in Section 2 renders the diagram directly.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for S703 / SPM077 (Business View v2, business-term UPPER_SNAKE entity names, mermaid source embedded) |

---

*End of SPM077 ERD (Business View v2.0)*
*Physical field names confirmed from local staged source: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\ (SPM077.RPG, SPM077FM.DSPF), 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf, 01_SOURCE_FILE\_SUBPROGRAMS\SPMIVHL1.lf, 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf*

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Payer number present | PAYNUM = 0 on Enter, Cmd07, or after Cmd02 | ERR,1 "Payer Number cannot be blank !" -- indicator 21 set (payer field highlighted + cursor), GOTO START |
| V-002 | Payer exists in Payer Account table | CHAIN SPMPAX (key PAYNUM + STYPE='0') not found | PAYNAM blanked; ERR,2 "Payer Number not exist, please check !" -- indicator 21 set, GOTO START |
| V-003 | Payer search call returns normally | SPM064 call errors (transfer indicator 80) | Transfer to label 80, which is not defined in the staged source. Unable to determine from source code. |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Payer Account | Payer (paying customer) record used for validation and display | PAYNUM, STYPE, SPXAR#, SPXNAM | SPMPAX | Lookup only (read); never written |
| AdHoc Billing Entry Screen | The SCRN1 display record of this module | PAYNUM (input), PAYNAM, ECUS# (output), SCDATE, TIME, ERROR | SPM077FM | Display and error handling only |
| School User | Authenticated user of this module | internal number (INNUMB), access level | via SGM580 | Auth gate; internal number forwarded to SPM078 |
| System Control | Screen header and footer text | CTLCTR, CTLSCR | MENUCTL | Read once at startup |
| Current Date | System current-date record | DATCUR, DATCEN | INVDAT | Read at startup (result unused); DAT508 re-reads it internally for the screen date |
| Invoice View (unused) | Active-invoice view by student/class/start date | STNUMB, STTYPE, SCLNUM, SIHCSD | SPMIVH via SPMIVHL1 | Defined in the F-spec, never accessed -- stale template residue |

---

## 12. Database Analysis

### 12.1 SPMPAX -- Payer Account File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payer Number | (key part 1, matched against screen field PAYNUM) | Numeric, up to 8 digits | PK1 (used) | User entry; file definition not staged |
| Type Code | STYPE | Character 1 | PK2 (used) | SPM077 always supplies '0'; meaning of the code values: Unable to determine from source code |
| Account Reference | SPXAR# | Numeric 9,0 | -- | Copied to screen field ECUS# (row 9) |
| Payer Name | SPXNAM | Character 40 | -- | Copied to screen field PAYNAM (row 8) |

Full field list, key structure, and library: Unable to determine from source code (file
definition not staged).

### 12.2 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name | CTLNAM | Character 40 | -- | Not used by SPM077 |
| System Name Centred | CTLCTR | Character 40 | -- | Displayed row 1, col 18 (reverse image) |
| Short Name | CTLSHT | Character 10 | -- | Not used by SPM077 |
| Screen Title | CTLSCR | Character 78 | -- | Displayed row 21, col 3 |

Chained on key 1 at program start (miss on indicator 99, not acted on). Read-only.
Available (CTLSRC, staged in 01_SOURCE_FILE\_SUBPROGRAMS).

### 12.3 INVDAT -- Current Date File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Current Date | DATCUR | Numeric 6,0 | -- | System date (day-month-year) |
| Current Century | DATCEN | Numeric 1,0 | -- | Century indicator |

Opened, chained (key 1, miss on 99, not acted on), and closed at program start. No
screen logic uses the read values; the displayed date comes from DAT508, which reads the
same record internally. Staged definition: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf.

### 12.4 SPMIVH via SPMIVHL1 -- Invoice View (defined, never accessed)

The F-spec defines *PMIVHL1 as a keyed disk file. The staged logical file definition
(01_SOURCE_FILE\_SUBPROGRAMS\SPMIVHL1.lf) shows it is "Invoice View By Student/Class/
StartDate -- Active invoices only", keyed by STNUMB + STTYPE + SCLNUM + SIHCSD with
select SIHSTS EQ 'A', over physical file SPMIVH. No statement in SPM077 references the
file. The twin SPM073 defines the same file and contains a commented-out block that
would use it for an outstanding-invoice check -- confirming this is template residue.
Base file SPMIVH: Not found (not staged).

### 12.5 ERD Diagram

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Description: AdHoc Organization Booking Billing entity structure and usage
> relationships (business-term entity names). The full ERD document, including this
> diagram, is embedded in Section 9A.

```mermaid
erDiagram
    ADHOC_BILLING_ENTRY_SCREEN {
        num PayerNumber "entered, up to 8 digits"
        char PayerName "display only"
        num AccountReference "display only, from payer account"
        num InternalUserNumber "passed from auth, forwarded to next screen"
    }
    PAYER_ACCOUNT {
        num PayerNumber PK "lookup key part 1"
        char TypeCode PK "lookup key part 2, fixed 0 in this module"
        num AccountReference "internal customer account number"
        char PayerName "name of the payer"
    }
    SCHOOL_USER {
        num InternalNumber PK "school user internal number"
        char UserName "display name"
        num AccessLevel "minimum 1 required for this module"
    }
    SYSTEM_CONTROL {
        char SystemNameCentred "screen header row 1"
        char ScreenTitle "screen footer row 21"
    }
    SYSTEM_DATE {
        date CurrentDate "system current date record"
    }
    ADHOC_BILLING_ENTRY_SCREEN }o--o| PAYER_ACCOUNT : "looked up by payer number and type code"
    SCHOOL_USER ||--o{ ADHOC_BILLING_ENTRY_SCREEN : "authorised user operates"
    ADHOC_BILLING_ENTRY_SCREEN }o--|| SYSTEM_CONTROL : "screen header and footer"
    ADHOC_BILLING_ENTRY_SCREEN }o--|| SYSTEM_DATE : "current date and time display"
```

---

## 13. Data Flow

### 13.1 AdHoc Organization Booking Billing Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i user profile | SGM580 auth check (MINLVL=1, PRGNM='SPM077') | Authenticated internal number (&INNBR); go/no-go |
| Mainline | INNUMB | CHAIN MENUCTL; OPEN/CHAIN/CLOSE INVDAT; CALL DAT508; TIME; CALL DAT507; STYPE='0'; KLIST (PAYNUM + STYPE) | CTLCTR, CTLSCR, SCDATE, TTIME, CURDTE (unused), payer key |
| SCRN1 display | (none) | EXFMT SCRN1; clear error line; reset indicator 21 bit pattern | Screen with date, time, payer entry |
| Payer search (Cmd02) | (none initially) | CALL SPM064 | PAYNUM filled from search result |
| Payer validation | PAYNUM | Zero check; CHAIN SPMPAX (PAYNUM + '0') | ERR,1 or ERR,2, or PAYNAM + ECUS# loaded |
| Booking handoff (Cmd07) | INNUMB, PAYNUM | CALL SPM078 | Booking/billing session for the payer |
| Post-booking return | KEY3 (return flag) | If 'KA': exit; else clear PAYNUM/PAYNAM/ECUS# | Reinitialised SCRN1 |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- AdHoc Organization Booking Billing Entry (SPM077FM, record format: SCRN1)

**Screen identifier:** 'SPM077' (column 3, row 1, WHITE)
**Title:** ' AdHoc Billing For Organization Booking ' (row 2, columns 18-46, Reverse Image, WHITE)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'SPM077' | Literal | WHITE |
| 1 | 18 | CTLCTR (40A) | Output | System name centred, Reverse Image, WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date with century, EDTWRD('  /  /    '), YELLOW, highlight |
| 2 | 18 | ' AdHoc Billing For Organization Booking ' | Literal | Reverse Image, WHITE (literal split across two DDS lines: 'AdHoc Billing For Organization Bo-' + 'oking ') |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW, highlight |
| 8 | 8 | 'Payer Number.:' | Literal | WHITE |
| 8 | 23 | PAYNUM (8Y,0) | Input (B) | EDTCDE(Z), YELLOW; on indicator 21: DSPATR(RI) + DSPATR(PC) |
| 8 | 32 | PAYNAM (40A) | Output | Payer name, PINK |
| 9 | 32 | ECUS# (9Y,0) | Output | Account reference, EDTCDE(Z); no on-screen label |
| 20 | 9 | ERROR (60A) | Output | Error message, HIGHLIGHT + RED |
| 21 | 3 | CTLSCR (78A) | Output | Screen footer from MENUCTL, WHITE |
| 22 | 3 | 'Cmd 01 = Return' | Literal | WHITE |
| 22 | 30 | 'Cmd 02 = Payer Search' | Literal | WHITE |
| 22 | 66 | 'Cmd 07 = Accept' | Literal | RED |

Note: the DSPF declares MSGLOC(24) and CHGINPDFT(CS); the program-written error text is
output on row 20 via the ERROR field. ROLLUP(88)/ROLLDOWN(89) and KEEP/BLINK are
declared on the format, but the program performs no roll navigation on SCRN1.

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit program (KEY3 = 'KA', GOTO END) |
| CF02 | KB | Payer search (CALL SPM064), then payer validation |
| CF07 | KG | Accept -- hand payer to SPM078 (after validation passes) |
| ROLLUP | *IN88 | Declared in DDS ('roll up'); no program handling |
| ROLLDOWN | *IN89 | Declared in DDS ('roll backward'); no program handling |

#### SCRN1 Indicators Used by the Program

| Indicator | Meaning |
|---|---|
| *IN21 | Payer field error flag -- DSPATR(RI) + DSPATR(PC) on PAYNUM; SETON 21 on validation errors; re-initialised at START by MOVEA '0000000' *IN,21 |
| *IN86 | SPMPAX chain miss after Cmd02 search -- no DO block acts on it (display fields simply not updated) |
| *IN88 | SPMPAX chain miss on the main validation -- error 02 path |
| *IN99 | MENUCTL/INVDAT chain miss -- declared, not acted on |
| *IN60 | E-spec message transfer indicator; also set as resulting indicator by TIME -- label 60 not defined, transfer path inert |
| *IN15 | E-spec message indicator -- never SETON anywhere in the staged source; the formal message-display path is dormant (errors are shown via the plain ERROR output field) |
| *IN80 | CALL error transfer indicator (DAT507 and SPM064) -- label 80 not defined in the staged source |
| *INLR | Program reset (END tag) |

---

## 15. Reports

None. This module produces no reports and submits no batch jobs. There is no PRTF
dependency in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SGM580 | SPM077CL | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'SPM077', &CANCOD, &STRNUM, &SPELVL | School User authentication gate | Available (known-available shared utility, batch spec 10.5) |
| SPM064 | SPM077 (Cmd02) | PAYNUM (in/out), error transfer on 80 | Payer search screen; returns the selected payer number | Not found (source not staged) |
| SPM078 | SPM077 (Cmd07) | INNUMB (5,0), PAYNUM | Booking and billing next screen | Not found (source not staged) |
| DAT508 | SPM077 (mainline) | SCDATE (out) | Current date with century (day-month-year) for the screen header | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT507 | SPM077 (mainline) | SCDATE, 'DMY', 'YMD', OTDATE (out), error on 80 | Date format conversion; result (CURDTE) unused | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DATCHG | DAT508 (indirect) | date + format codes | Date conversion sub-utility | Available (known-available shared utility) |
| DAT505 | DAT508 (indirect) | century, date, 0 | Builds the 8-digit screen date | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SPM077FM | SPM077 | Main display file (single record format SCRN1) |
| (SPM064 display file) | SPM064 | Payer search screen -- Not found (source not staged) |
| (SPM078 display file) | SPM078 | Booking/billing screen -- Not found (source not staged) |

---

## 17. Error Handling

| ID | Error Message (verbatim) | Condition | Display Mechanism |
|---|---|---|---|
| ERR,1 | "Payer Number cannot be blank !" | PAYNUM = 0 on Enter, Cmd07, or after Cmd02 search | Text copied to ERROR field (row 20, red highlight); indicator 21 set (PAYNUM reverse image + cursor); GOTO START |
| ERR,2 | "Payer Number not exist, please check !" | SPMPAX chain miss (key PAYNUM + STYPE='0') | PAYNAM blanked; text copied to ERROR field; indicator 21 set; GOTO START |
| ERR,3 | "Payer has no Booking to View, please check !" | Not referenced in staged SPM077 source | -- (stale template message) |
| ERR,4 | "This is not Organization Customer, please check !" | Not referenced in staged SPM077 source | -- (stale template message) |
| ERR,5 | "This customer has record in StudioBooking, key in by Payer!" | Not referenced in staged SPM077 source | -- (stale template message) |

Mechanism notes:

- The five messages live in a compile-time table (E-spec, format ERR, message list
  starting at ID 1, message indicator 15, transfer indicator 60).
- Errors are displayed by MOVEL of the message text into the plain ERROR output field
  plus SETON 21. The E-spec message indicator (15) is never SETON in the staged source,
  so the formal message-display path is dormant.
- The E-spec transfer indicator (60) and the CALL error-transfer indicators (80) point
  at labels 60 and 80, neither of which is defined in the staged source. The transfer
  paths are effectively inert (label 60) or undefined (label 80: behaviour if SPM064 or
  DAT507 return an error -- Unable to determine from source code).
- The SPM064 call error transfer (80) is the only error path with undefined behaviour
  that could be triggered in normal use; it is tracked as validation rule V-003.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth check in SPM077CL (PARM 'SCH', MINLVL=1, PRGNM='SPM077') | User must be a registered School User |
| Access level | &MINLVL = 1 hardcoded in SPM077CL | Cannot be changed without source code modification |
| Failure behaviour | &CANCOD *NE 'OK' -> GOTO END | Program ends silently, no message |
| Record locking | Not applicable | The module performs no writes |
| Downstream session | SPM078 runs inside the authenticated session | SPM078's own checks: Unable to determine from source code |

---

## 19. Program Call Hierarchy

### Call Hierarchy Diagram

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`
> Description: SPM077 program call hierarchy from SPM077CL through to all callee programs.

```mermaid
flowchart TD
    R[SPM077CL controller] --> A[SGM580 school user auth]
    R --> P[SPM077 main program]
    P --> S1[SPM064 payer search -- Not found]
    P --> S2[SPM078 booking and billing next screen -- Not found]
    P --> S3[DAT508 current date utility]
    P --> S4[DAT507 date format utility]
    S3 --> S5[DATCHG date conversion]
    S3 --> S6[DAT505 date builder]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SPM077CL | SGM580 | School User authentication | Program entry |
| SPM077CL | SPM077 | Main program | After auth success |
| SPM077 | DAT508 | Current date with century | Mainline startup |
| SPM077 | DAT507 | Date format conversion (result unused) | Mainline startup |
| SPM077 | SPM064 | Payer search screen | Cmd02 on SCRN1 |
| SPM077 | SPM078 | Booking and billing next screen | Cmd07 on SCRN1 after validation |
| DAT508 | DATCHG | Date conversion | Inside DAT508 |
| DAT508 | DAT505 | 8-digit date build | Inside DAT508 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`
> Description: SPM077 component dependency graph showing all programs, files, and utilities.

```mermaid
flowchart TD
    M[Music School Administration menu option S703] --> C[SPM077CL controller]
    C --> A[SGM580 school user auth]
    C --> P[SPM077 main program]
    P --> F[SPM077FM display file SCRN1]
    P --> U1[SPM064 payer search -- Not found]
    P --> U2[SPM078 booking and billing screen -- Not found]
    P --> D1[DAT508 current date utility]
    P --> D2[DAT507 date format utility]
    P --> G1[SPMPAX payer account file -- definition Not found]
    P --> G2[MENUCTL system control file]
    P --> G3[INVDAT current date file]
    P --> G4[SPMIVHL1 invoice view file -- defined but not accessed]
    D1 --> D3[DATCHG]
    D1 --> D4[DAT505]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SPM077CL | CLP | Controller (auth + launch) | Available (staged) |
| SPM077 | RPG OPM | Main program | Available (staged) |
| SPM077FM | DSPF | Display file (SCRN1) | Available (staged) |
| SGM580 | Program | Auth gate | Available (known-available, spec 10.5) |
| SPM064 | Program | Payer search | Not found |
| SPM078 | Program | Booking/billing next screen | Not found |
| DAT508 | RPG | Current date utility | Available (staged _SUBPROGRAMS) |
| DAT507 | RPG | Date format utility | Available (staged _SUBPROGRAMS) |
| DATCHG | RPG | Date conversion (via DAT508) | Available (known-available, spec 10.5) |
| DAT505 | RPG | Date builder (via DAT508) | Available (staged _SUBPROGRAMS) |
| SPMPAX | PF | Payer Account | Not found (definition not staged; runtime use confirmed) |
| MENUCTL | PF | System Control | Available (CTLSRC, staged) |
| INVDAT | PF | Current Date | Available (staged copy) |
| SPMIVHL1 | LF | Invoice view (unused) | Available (SPMIVHL1.lf staged); base file SPMIVH Not found |

---

## 21. Logical Architecture

SPM077CL/SPM077 follows the standard two-tier architecture common to the Yamaha Music
(Asia) system:

**Tier 1 -- Controller (CLP):** SPM077CL handles authentication (SGM580) and program
invocation only. No business logic lives in the CLP. No batch jobs are submitted.

**Tier 2 -- Screen Program (OPM RPG):** SPM077 contains all screen logic, the payer
validation rules, file lookups, and sub-program calls. It is a linear OPM mainline with
three tags (START, NXTSCR, END) and no subroutines. All processing is read-only.

**Supporting Programs:** SPM064 (payer search, Cmd02) and SPM078 (booking/billing,
Cmd07) are called dynamically; neither is staged.

**Shared Utilities:** DAT508 and DAT507 are shared date utilities called dynamically at
startup; SGM580 is the shared authority gate.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5.2 | Main process flow |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams\fig4_erd.jpg` | 12.5 and 9A | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 132 (ground truth) |
| Column-7 comment lines | 41 |
| Column-7 deletion lines | 0 |
| Subroutines | 0 (tags START, NXTSCR, END only) |
| External program calls | 4 (DAT508, DAT507, SPM064, SPM078) |
| Files accessed at runtime | 4 (MENUCTL, INVDAT, SPMPAX, SPM077FM); 1 defined but never accessed (*PMIVHL1) |
| Indicators used | KA, KB, KG, *IN21, *IN86, *IN88, *IN99, *IN60, *IN15 (dormant), *IN80, *INLR |
| Error messages defined | 5 (01-05); only 01 and 02 referenced |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Family twin (copy/paste) | SPM077 is a near-identical copy of SPM073 (View Organization Booking Detail). Differences found in staged source: header description, next-screen target (SPM078 vs SPM076), and a trailing KEY3='TA' branch present only in SPM073. The SPM073 twin carries the commented-out SPMIVHL1 outstanding-invoice check block that SPM077 omits entirely. |
| Wrong header description | The RPG H-spec comment reads "Description : AdHoc Studio Booking Billing" -- the studio variant's title. The menu and the green-screen title say Organization. Copy/paste residue, no runtime effect. |
| Stale file definition | The F-spec defines *PMIVHL1 (logical file SPMIVHL1 on SPMIVH, "Invoice View By Student/Class/StartDate -- Active invoices only"). No C-spec references it. Stale template residue (SPM073 shows the intended use, commented out). |
| Stale display-file reference | SPM077FM declares REF(*LIBL/INVMST) at file level; no field uses REF-qualified inheritance, so it has no runtime effect. |
| Unused date conversion | CALL DAT507 converts SCDATE (DMY) to YMD into OTDATE, which is zero-filled into CURDTE (error on 80). CURDTE is never read afterwards. |
| Unused system-date read | OPEN/CHAIN/CLOSE of INVDAT at startup; no subsequent statement uses the read values (the screen date comes from DAT508, which reads INVDAT internally). |
| Dormant E-spec message path | The E-spec declares message indicator 15 and transfer indicator 60, but indicator 15 is never SETON and label 60 is not defined. Errors are actually displayed by copying ERR text into the plain ERROR output field. |
| Undefined CALL error transfer | The SPM064 and DAT507 calls transfer on error to indicator/label 80, which has no DO block or TAG in the staged source. Behaviour on those errors: Unable to determine from source code. |
| Unreachable exit branch | After SPM078 returns, the program exits only if KEY3 = 'KA'; KEY3 is set to 'KA' exclusively in the KA block, which exits the program directly. The post-booking exit branch therefore appears dead code in the staged source. |
| MOVEL STYPE with trailing indicator | The statement fixing the type code to '0' carries a trailing indicator (1). Because the staged copy is column-reflowed, it cannot be determined from source code whether this is a resulting indicator or an execute-if-ON condition; live behaviour (lookups using type code '0') is consistent with unconditional setting. |
| Non-ASCII staging bytes | A small number of header (H-spec) lines in the staged copy contain a non-printing byte in the sequence-number area (columns 1-5). Staging artifact; no effect on the program logic as parsed. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SPM064 | Payer search program (Cmd02). Not staged -- layout, search criteria, and files used are unknown. |
| SPM078 | Booking and billing next screen (Cmd07). Not staged -- the core billing behaviour of this transaction is undocumented in this project. |
| SPMPAX | Payer Account physical file definition not staged; full field list and key structure unknown (fields PAYNUM, STYPE, SPXAR#, SPXNAM confirmed used). |
| SPMIVH | Base file of the unused SPMIVHL1 logical view. Not staged. |
| Type code '0' semantics | Business meaning of the fixed type code in the SPMPAX key: Unable to determine from source code. |

### 23.4 Commented-out / removed code

- Column-7 deletion lines: 0 (ground truth) -- no '-' deletion lines in SPM077.RPG.
- Column-7 comment (RPG line 75): "SURNAM ANDEQ*BLANK" inside the payer-zero check --
  references a removed blank check on a surname field that no longer exists in this
  program.
- The twin SPM073 (SPM073.RPG lines 74-83 and 118-123, all column-7 comments) contains
  a commented-out block that would CHAIN SPMIVHL1 and raise error 03
  ("Payer has no Booking to View, please check !") when the payer has outstanding
  invoices. SPM077 omits this block entirely (it is not even present as a comment),
  which confirms that SPM077 was trimmed from the family template rather than extended.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SPMPAX | Unknown (not staged) | PF | Payer Account (lookup only) | Not found (definition not staged; runtime use confirmed by SPM077) |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header/footer) | Available (CTLSRC, staged) |
| INVDAT | System | PF | Current Date (read at startup, unused) | Available (staged copy) |
| SPMIVH | Unknown (not staged) | PF | Base file of unused invoice view | Not found |
| SPMIVHL1 | Unknown (not staged) | LF (on SPMIVH) | Invoice view -- defined, never accessed | Available (SPMIVHL1.lf staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SPM077CL | BIBASSRC/SCSRC | CLP | Controller | Available (staged) |
| SPM077 | BIBASSRC/SCSRC | RPG OPM | Main program | Available (staged) |
| SGM580 | BIBASSRC (per spec 10.5 list) | Program | School User auth gate | Available (known-available, batch spec 10.5) |
| SPM064 | Unknown | Program | Payer search (Cmd02) | Not found |
| SPM078 | Unknown | Program | Booking/billing next screen (Cmd07) | Not found |
| DAT508 | BIBASSRC/CTLSRC | RPG | Current date with century | Available (staged _SUBPROGRAMS) |
| DAT507 | BIBASSRC/CTLSRC | RPG | Date format conversion | Available (staged _SUBPROGRAMS) |
| DATCHG | BIBASSRC/CTLSRC or MMSRC | RPG | Date conversion (via DAT508) | Available (known-available, batch spec 10.5) |
| DAT505 | BIBASSRC/CTLSRC | RPG | Date builder (via DAT508) | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SPM077FM | BIBASSRC/SCSRC | SPM077 | Available (staged) |
| (SPM064 display file) | Unknown | SPM064 | Not found |
| (SPM078 display file) | Unknown | SPM078 | Not found |

### A.4 Printer Files

None -- this module produces no reports and submits no batch jobs.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 3 (MENUCTL, INVDAT, SPMIVHL1) | 2 (SPMPAX, SPMIVH) | 5 |
| Programs | 7 | 2 (SPM064, SPM078) | 9 |
| Display Files | 1 | 2 (SPM064, SPM078 display files) | 3 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Staged Path | Notes |
|---|---|---|---|---|
| SPM077CL | CLP | 31 | 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\SPM077CL.CLP | Controller; full text in staged source folder |
| SPM077 | RPG OPM | 132 | 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\SPM077.RPG | Main program; 41 col-7 comment lines, 0 col-7 deletion lines; header: TEECH, 01 July 2011 |
| SPM077FM | DDS DSPF | 57 | 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\SPM077FM.DSPF | 1 record format (SCRN1); last modified 2011-07-04 TEECH; full text in staged source folder |

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation (Business View v2) from local staged source files in 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\; Business Rules Wiki embedded as Section 8, User Stories as Section 9, ERD as Section 9A |

---

## Appendix D: Program Call Matrix

### D.1 SPM077CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL (1), &INNBR, &USRLVL, &PRGNM ('SPM077'), &CANCOD, &STRNUM, &SPELVL | School User authentication |
| 2 | SPM077 | &INNBR | Main program |

### D.2 SPM077 (4 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DAT508 | SCDATE (out) | Current date with century for the screen header |
| Mainline | DAT507 | SCDATE, 'DMY', 'YMD', OTDATE (out), error 80 | Date format conversion (result CURDTE unused) |
| KB (Cmd02) | SPM064 | PAYNUM (in/out), error 80 | Payer search screen |
| NXTSCR (Cmd07) | SPM078 | INNUMB, PAYNUM | Booking and billing next screen |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 9 (SPM077CL, SPM077, SGM580, SPM064, SPM078, DAT508, DAT507, DATCHG, DAT505) |
| Programs available | 7 of 9 (SPM064 and SPM078 Not found) |
| Total database files | 5 (SPMPAX, MENUCTL, INVDAT, SPMIVH, SPMIVHL1) |
| Total display files | 1 staged (SPM077FM); 2 unknown (SPM064, SPM078) |
| Total printer files | 0 |
| Batch jobs submitted | 0 |

---

*End of SPM077 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\*
*Document standard: Business View v2 | December 2026*
