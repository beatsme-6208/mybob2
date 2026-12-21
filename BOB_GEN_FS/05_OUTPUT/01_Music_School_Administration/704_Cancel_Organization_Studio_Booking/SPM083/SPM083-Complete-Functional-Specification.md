# SPM083 -- Cancel Organization Studio Booking
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** S704 Cancel Organization Studio Booking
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
| Figure 4 | `diagrams\fig4_erd.jpg` | 12.6 ERD Diagram and Section 9A | Section 12.6 / Section 9A | to be rendered separately |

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

SPM083CL/SPM083 is the Cancel Organization Studio Booking module (menu item S704) of the
Yamaha Music (Asia) AS/400 School Administration System. It is the entry screen of the
organization studio booking cancellation process. The module authenticates the user as a
registered School User (minimum access level 1), then presents a single screen (SCRN1) on
which the user types a payer number or opens the payer search screen (SPM064, Cmd02). The
entered payer number is validated against the Organization Payer master (SPMPAX) using a
fixed payer type of '0'; the program then scans the payer's studio booking headers
(SROHDRL1) for bookings in the pre-billing status 'W' -- the only bookings cancellable at
this screen -- and detects, but as staged no longer rejects, booking details (SRODTL) that
already carry an invoice number. On Cmd07 (Accept) the module hands the internal user
number and the payer number to the cancellation detail screen (SPM084), where the
cancellation itself is performed.

A change of 23 September 2013 moved the "already billed" rejection out of this screen: the
rejection code for details with an invoice number is commented out in the staged source,
and the program header note states the validation will be added in SPM084, the next screen.

The module is strictly read-only: it performs no create, update, or delete of any record.
It is part of the SPM0xx organization/studio booking family; the sibling modules S700
(SPM990 booking entry), S701 (SPM073 booking detail view), S702 (SPM068 debit note) and
S703 (SPM077 ad-hoc billing) share the same payer-validation idiom documented here.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SPM083CL | CLP | 31 | BIBASSRC/SCSRC | CL controller -- authentication and program launch |
| SPM083 | RPG OPM | 188 | BIBASSRC/SCSRC | Main program (61 column-7 comment lines, 0 column-7 deletion lines) |
| SPM083FM | DDS DSPF | 57 | BIBASSRC/SCSRC | Display file (SCRN1 payer entry) |

### 1.2 Scope

This document covers the three staged members of the SPM083 family and their full call
tree as far as staged source allows: SGM580 (auth, staged in 01_SOURCE_FILE\_SUBPROGRAMS),
DAT508 and DAT507 (date utilities, staged in 01_SOURCE_FILE\_SUBPROGRAMS; DAT508 itself
calls DATCHG and DAT505, both staged), SPM064 (payer search -- Not found), SPM084
(cancellation detail screen -- Not found). Behaviour inside SPM064 and SPM084 is marked
"Unable to determine from source code" wherever it cannot be proven from staged source.

---

## 2. Program Overview

### 2.1 SPM083CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SPM083CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Retrieves the AS/400 user profile, calls SGM580 for School User authentication, and passes the authenticated internal number to SPM083 |
| Entry Parameters | None (user profile retrieved via RTVUSRPRF) |
| External Calls | SGM580 (auth), SPM083 (main program) |
| Auth Check | SGM580 called with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) where &MINLVL = 1 (DEC(1 0) VALUE(1)) and &PRGNM = 'SPM083' (CHAR(8) VALUE('SPM083')) -- the module's own program name, no cross-naming quirk. If &CANCOD *NE 'OK', program ends at label END without calling SPM083 |
| Batch Jobs | None -- no SBMJOB/SBMPGM/MSGJOBQ in the staged entry point |
| Notes | Variables &FLAG, &INCNTR, &NAME, &CMD, &STRNUM, &SPELVL and &USRLVL are declared but not otherwise used in the controller (family boilerplate). The comment block "Business Table" near the END label contains no business-table operation |

### 2.2 SPM083 -- Cancel Organization Studio Booking RPG

| Attribute | Value |
|---|---|
| Program Name | SPM083 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 188 (61 col-7 comment lines, 0 col-7 deletion lines -- ground truth) |
| Header Comment | "Program Name : SPM083, Written By : TEECH, Written On : 14 July 2011, Description : Cancel Organization StudioBooking. Cancellation only allowed for booking before Billing. Otherwise cannot cancel." |
| Modification Note | "Modified By : TeeCH, Modified On : 23 Sept 2013, Description : Take away validation on records in SRODTL where records with INVOICE# exist. Validation will be added in SPM084, the next screen" |
| Entry Parameters | 1 -- INNUMB (5,0), the school user internal number from SPM083CL |
| Subroutines | None (linear mainline with tags START, OUTHDR, OUTDTL, NXTSCR, END and loop tags NXTHDR, NXTDTL) |
| Files Accessed | SPM083FM (workstation), MENUCTL (R -- screen header/footer), INVDAT (R UC -- opened/chained/closed at startup, result unused), SPMPAX (R -- payer lookup by key list), SROHDRL1 (R -- booking header scan by payer), SRODTL (R -- booking detail scan by booking number) |
| External Calls | DAT508 (current date with century), DAT507 (date format conversion, result unused), SPM064 (Cmd02 payer search), SPM084 (Cmd07 cancellation detail screen) |
| Message Table | ERR, 4 entries (01-04), 60 chars each; entries 01-03 referenced by active code, entry 04 defined but its rejection code is commented out (23 Sept 2013 change) |
| Staged Copy Notes | No D-spec section is present in the staged member: standalone field definitions (TTIME, CURDTE, OTDATE, GOTREC, GOTINV, KEY3, STYPE and the DAT507 parameter fields) are not staged; their types and lengths are inferred from PARM specifications and screen-field usage. The sequence-number area (columns 1-6) carries house change markers stored as invalid high bytes in the staged copy (column 2 on 13 lines, column 5 on 16 lines) -- staging artifact; logic verified from column 7 onward |

### 2.3 SPM083FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SPM083FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 57 |
| Record Formats | SCRN1 (payer entry, 24 rows x 80 columns, DS3) -- the only record format (a commented header mentions SCRN2, but no SCRN2 format exists in the staged DDS) |
| Screen Title | ' Cancel Organization StudioBook-ing ' (row 2, reverse image; literal split across two DDS lines) |
| File-Level Keywords | REF(*LIBL/INVMST) -- stale reference, no field uses it; CHGINPDFT(CS); MSGLOC(24); PRINT; HELP(95 'help text') |
| Function Keys | CF01, CF02, CF07 declared on the format; ROLLUP(88)/ROLLDOWN(89) declared; KEEP and BLINK declared |
| Last Modified | 2013-09-23 15:10:20 by TEECH (REL-V6R1M0 5761-WDS), matching the 23 Sept 2013 program change; earlier stamps: 1991-12-19 TRACY (REL-R03M00 5728-PW1), QPGMR (REL-R08M00 5714-UT1) |

---

## 3. Functional Specification

### 3.1 SPM083CL -- User Authentication and Program Launch

| Field | Description |
|---|---|
| Function Name | SPM083CL -- Controller |
| Description | Authenticates the user as a registered School User and launches SPM083 |
| Trigger | Called from menu option S704 (Cancel Organization Studio Booking) |
| Inputs | None -- user profile retrieved via RTVUSRPRF into &ASUSR |
| Processing | 1. RTVUSRPRF RTNUSRPRF(&ASUSR). 2. CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) with &MINLVL = 1, &PRGNM = 'SPM083', &INNBR initialised to 0. 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL PGM(SPM083) PARM(&INNBR). |
| Outputs | Launches SPM083 with the authenticated school user internal number (&INNBR returned by SGM580) |
| Programs Called | SGM580 (auth), SPM083 (main) |
| Error Conditions | If &CANCOD is not 'OK', the program ends silently with no message to the user (no MONMSG anywhere in the controller) |

### 3.2 SPM083 -- Mainline Setup

| Field | Description |
|---|---|
| Function Name | Mainline (before START tag) |
| Description | Loads the screen header, reads the system date record, obtains the screen date and time, and prepares the payer lookup key |
| Trigger | Called by SPM083CL with INNUMB |
| Inputs | INNUMB (5,0) -- school user internal number |
| Processing | 1. CHAIN MENUCTL key 1 (miss on indicator 99, not acted on) -- loads CTLCTR (centred system name) and CTLSCR (footer). 2. OPEN INVDAT; CHAIN INVDAT key 1 (miss on 99, not acted on); CLOSE INVDAT -- the date read here is not used later (dead read). 3. CALL 'DAT508' PARM SCDATE -- current date with century into SCDATE (day-month-year). 4. TIME TTIME with resulting indicator 60 -- the time is stored in program field TTIME, which is NOT the screen's TIME field; the screen time area is never written (see 23.2). 5. CALL 'DAT507' with the staged parameters: PARM SCDATE (to INDATE, 80), PARM 'DMY' (to INFORM, 3), PARM 'YMD' (to OTFORM, 3), PARM OTDATE (80) -- day-month-year screen date converted to year-month-day; then Z-ADD OTDATE to CURDTE (80) -- CURDTE is never used afterwards (dead computation). 6. MOVEL '0' to STYPE (trailing indicator 1; the staged copy is column-reflowed, so the live behaviour is consistent with unconditional setting). 7. RTRKEY KLIST with KFLD PAYNUM and KFLD STYPE -- builds the SPMPAX lookup key (payer number + payer type '0'). |
| Files Used | MENUCTL (chain), INVDAT (open/chain/close) |
| Programs Called | DAT508, DAT507 |

### 3.3 SPM083 -- SCRN1 Display and Command Key Routing

| Field | Description |
|---|---|
| Function Name | START tag (main loop) |
| Description | Displays SCRN1, clears the error line, and routes on the command keys |
| Trigger | Program start, and after every validation failure, payer lookup, or return from SPM084 |
| Inputs | Command keys KA (CF01), KB (CF02), KG (CF07); Enter |
| Processing | 1. EXFMT SCRN1. 2. MOVEA '0000000' to indicators 21-27 (re-initialises the payer-field error flag bit pattern) and MOVEL *BLANKS ERROR (clears the error line). 3. KA (Cmd01): MOVE 'KA' to KEY3, GOTO END (program exit -- the detail screen is never called and nothing is written). 4. KB (Cmd02): CALL 'SPM064' PARM PAYNUM (error transfer on 80 -- label 80 not defined, see 17), then CHAIN SPMPAX on the key list (PAYNUM + STYPE, indicator 86): on the hit path Z-ADD SPXAR# to ECUS# and refresh PAYNAM from SPXNAM (display fields updated from the payer master); the miss path takes no corrective action of its own. 5. After the KA/KB blocks: the payer validation and booking scan of 3.4 run on every cycle (Enter, Cmd07, or after Cmd02). 6. If KG (Cmd07) was NOT pressed: GOTO START (re-display). 7. If KG was pressed: fall through to the OUTHDR/OUTDTL checks, then to the NXTSCR tag (3.5). |
| Files Used | SPM083FM (EXFMT), SPMPAX (chain after Cmd02) |
| Programs Called | SPM064 (Cmd02) |

### 3.4 SPM083 -- Payer Validation and Cancellable-Booking Scan

| Field | Description |
|---|---|
| Function Name | Validation block (runs after each SCRN1 cycle, after KA/KB routing) |
| Description | Validates that a payer number is present and exists, then scans the payer's studio bookings for a cancellable (pre-billing) booking |
| Inputs | PAYNUM (8,0, input field), STYPE = '0' (fixed), GOTREC/GOTINV flags (blanked each pass) |
| Processing | Payer presence: 1. If PAYNUM = 0: MOVEL ERR,1 to ERROR ("Payer Number cannot be blank !"), SETON 21, GOTO START. (A column-7 comment on this check references a removed blank check on a surname field: "SURNAM ANDEQ*BLANK".) Payer existence: 2. If PAYNUM not 0: CHAIN SPMPAX by key (PAYNUM + STYPE), indicator 88. The hit path fills the display fields: Z-ADD SPXAR# to ECUS# and PAYNAM = SPXNAM (blanks first). The miss path blanks PAYNAM, loads ERR,2 ("Payer Number not exist, please check !"), SETON 21, GOTO START. 3. The ELSE arm (PAYNUM = 0, loading ERR,1) is unreachable -- the earlier zero check already leaves the pass (dead code). Cancellable-booking scan: 4. Blank GOTREC and GOTINV. SETLL SROHDRL1 by PAYNUM; loop NXTHDR: READE SROHDRL1 by PAYNUM (indicator 93). For each booking header read: if the booking status field SRHSTS equals 'W' (the only status cancellable at this screen), scan that booking's detail lines: SETLL/READE SRODTL by the header's booking number SRHNU# (loop NXTDTL, indicator 92). If any detail's invoice number SRDINV is non-zero, the booking is already billed: GOTREC = 'Y', GOTINV = 'Y', GOTO OUTDTL. If the detail scan ends with no billed detail: GOTREC = 'Y' (a cancellable booking exists), GOTO OUTHDR. Headers with a status other than 'W' are skipped (next header). 5. At OUTHDR: if GOTREC is still blank (the payer has no booking header with status 'W'): MOVEL ERR,3 ("Payer has no BOOKING to cancel, please check !"), SETON 21, GOTO START. 6. At OUTDTL: if GOTINV is non-blank (a billed booking was found), the rejection code (ERR,4 "Studio Booking Batch already process, CANCEL not allow !", lock, re-display) is COMMENTED OUT in the staged source (column-7 '*' lines 149-151, 23 Sept 2013 change): as staged nothing happens and the pass continues. The business meaning of the booking status code 'W' itself is Unable to determine from source code (the file definition is not staged). |
| Files Used | SPMPAX (chain read), SROHDRL1 (SETLL/READE scan), SRODTL (SETLL/READE scan) |
| Error Codes | ERR,1 (message 01), ERR,2 (message 02), ERR,3 (message 03); ERR,4 (message 04) defined but dormant |

### 3.5 SPM083 -- Cmd07 Handoff to the Cancellation Detail Screen (NXTSCR tag)

| Field | Description |
|---|---|
| Function Name | NXTSCR tag |
| Description | Hands the payer to the cancellation detail screen |
| Trigger | KG (Cmd07) pressed after a clean validation pass |
| Inputs | INNUMB (5,0), PAYNUM (8,0) |
| Processing | 1. CALL 'SPM084' PARM INNUMB, PARM PAYNUM. 2. When SPM084 returns, continue at 3.6. |
| Programs Called | SPM084 (cancellation detail screen -- Not found; what it shows and writes is Unable to determine from source code) |

### 3.6 SPM083 -- Return Handling and Program Exit

| Field | Description |
|---|---|
| Function Name | After CALL SPM084; END tag |
| Description | Decides between repeat and end from the return key code, then terminates |
| Processing | 1. If KEY3 = 'KA': GOTO END (exit). KEY3 is set to 'KA' by the Cmd01 block before exiting, and may also be set by the detail screen itself (shared return-key code; SPM084 is not staged). 2. Otherwise: Z-ADD 0 to PAYNUM, MOVEL *BLANKS to PAYNAM, Z-ADD 0 to ECUS#, GOTO START (clean entry screen for the next organization). 3. A further test of KEY3 = 'TA' (return to first screen) follows at lines 172-175 but is unreachable dead code: both outcomes of the preceding IF/ELSE already leave the block. 4. END tag: SETON LR, RETRN. |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SPM083CL) | Verify user identity; gate entry | IBM i user profile | Authenticated internal number; go/no-go | SGM580 |
| Screen Setup (mainline) | Load header, dates, time; prepare lookup key | INNUMB | Decorated screen data; payer key (PAYNUM + STYPE='0') | MENUCTL, INVDAT, DAT508, DAT507 |
| Screen Controller (START tag) | Drive the SCRN1 loop; route command keys | User keystrokes | Screen display, validation, handoff | SPM083FM |
| Payer Validator | Check payer number present and existing; load display fields | PAYNUM from SCRN1 | Found/not-found; error text; PAYNAM/ECUS# | SPMPAX |
| Payer Search Router | Cmd02 opens the payer search and returns a number | KB from SCRN1 | PAYNUM filled by SPM064 | SPM064 |
| Booking Eligibility Scanner | Walk the payer's booking headers and details; find a cancellable (status 'W') booking; detect billed bookings (detection only as staged) | PAYNUM | GOTREC/GOTINV flags; ERR,3 when no cancellable booking | SROHDRL1, SRODTL |
| Cancellation Handoff (NXTSCR tag) | Pass internal number and payer number to SPM084; reinitialise on return | KG + validated PAYNUM | SPM084 call; reset screen state | SPM084 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SPM083CL** retrieves the AS/400 user profile (RTVUSRPRF) and calls SGM580 with the
   school user type, the user profile, minimum access level 1, and program name 'SPM083'.
   If the returned cancellation code is not 'OK', the program ends silently with no
   message.
2. On success, SPM083CL calls SPM083 passing the school user internal number (&INNBR).
3. **SPM083** chains MENUCTL for the centred system name and footer text, opens/chains/
   closes the INVDAT current-date record (result unused), calls DAT508 to obtain the
   current date with century (SCDATE) and TIME for the current time (into program field
   TTIME, which no screen field shows), calls DAT507 to convert the screen date to
   year-month-day (result stored in CURDTE, never used), fixes the payer type code STYPE
   to '0', and builds the SPMPAX key list (PAYNUM + STYPE).
4. The main screen (SCRN1) is displayed with the date (row 1), time area (row 2, never
   filled), payer number entry (row 8), and the command keys Cmd01/Cmd02/Cmd07 (row 22).
5. **Command key routing on SCRN1:** Cmd01 exits the program. Cmd02 calls SPM064 (payer
   search), which returns a payer number into PAYNUM; on a hit in SPMPAX the payer name
   and organization customer number are refreshed on screen. On every cycle (Enter or
   Cmd07), the payer is validated: zero -> error 01; not found in SPMPAX (key = payer
   number + type code '0') -> payer name cleared, error 02; found -> payer name (SPXNAM)
   and organization customer number (SPXAR#) copied to the screen.
6. **Booking scan (every cycle with a non-zero payer):** the payer's studio booking
   headers (SROHDRL1) are walked by payer number; only headers with booking status 'W'
   are examined; for each, the detail lines (SRODTL) are walked by booking number and any
   non-zero invoice number marks the booking as billed (GOTREC/GOTINV flags). If no 'W'
   header exists, error 03 ("Payer has no BOOKING to cancel, please check !") is shown.
   As staged, a billed booking is detected but NOT rejected -- the rejection code is
   commented out (23 Sept 2013 change; the check is expected in SPM084).
7. If Cmd07 (Accept) was not pressed in that cycle, control returns to SCRN1. If Cmd07
   was pressed after a clean pass, SPM084 is called with INNUMB and PAYNUM.
8. When SPM084 returns, the program either exits (return key code 'KA') or clears
   PAYNUM/PAYNAM/ECUS# and re-displays SCRN1 for the next organization. Cmd01 (Return)
   at any point ends the module without calling SPM084.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`
> Description: SPM083 main process flow -- authentication through SCRN1 key routing,
> payer validation, cancellable-booking scan, SPM084 handoff, and reinitialisation.

```mermaid
flowchart TD
    A["Menu S704: Cancel Organization Studio Booking"] --> B["Controller SPM083CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM083"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no cancellation"]
    D -- "yes" --> F["Screen SPM083: date shown, payer field blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search via SPM064"]
    I --> J["Validate on every pass: payer present, payer exists, booking in status W"]
    J -- "validation fails" --> K["Error message shown, payer field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM084 cancellation detail screen with user number and payer number"]
    L --> M{"SPM084 return key"}
    M -- "KA" --> H
    M -- "other" --> N["Clear payer fields, re-display first screen"]
    N --> F
```

---

## 6. Decision Logic

### 6.1 Command Key Routing (each SCRN1 cycle)

| Condition | Action |
|---|---|
| KA (Cmd01) pressed | KEY3 = 'KA'; GOTO END -- program exits; SPM084 never called |
| KB (Cmd02) pressed | CALL SPM064 (PAYNUM in/out, error transfer on 80); CHAIN SPMPAX (indicator 86): hit refreshes PAYNAM/ECUS# from the payer master; then payer validation (6.2) |
| Enter or KG (Cmd07) pressed, no KB | Payer validation and booking scan (6.2, 6.3) |
| After validation, KG not pressed | GOTO START -- re-display SCRN1 |
| After validation, KG pressed | Fall through to NXTSCR -- call SPM084 (3.5) |

### 6.2 Payer Validation (every cycle, after KA/KB blocks)

| Step | Condition | Action |
|---|---|---|
| 1 | PAYNUM = 0 | ERR,1 "Payer Number cannot be blank !"; indicator 21 set; GOTO START |
| 2 | PAYNUM not 0 | CHAIN SPMPAX by key (PAYNUM + STYPE='0'), indicator 88 |
| 3 | Payer found | Z-ADD SPXAR# to ECUS#; PAYNAM = SPXNAM (blanks first) -- payer name and organization customer number displayed |
| 4 | Payer not found | PAYNAM blanked; ERR,2 "Payer Number not exist, please check !"; indicator 21 set; GOTO START |
| 5 | Else (PAYNUM = 0, redundant path) | ERR,1; indicator 21 set; GOTO START -- unreachable (step 1 already leaves the pass) |

### 6.3 Cancellable-Booking Scan (every cycle with a non-zero payer)

| Step | Condition | Action |
|---|---|---|
| 1 | Start of pass | GOTREC = blank; GOTINV = blank; SETLL SROHDRL1 by PAYNUM |
| 2 | Booking header read (loop NXTHDR) | If SRHSTS = 'W': scan details (step 3); other statuses: next header |
| 3 | Detail line read (loop NXTDTL, by SRHNU#) | If SRDINV non-zero (billed): GOTREC = 'Y', GOTINV = 'Y', GOTO OUTDTL; else next detail |
| 4 | Detail scan ends, no billed detail | GOTREC = 'Y' (cancellable booking exists); GOTO OUTHDR |
| 5 | Header scan ends (no more headers for the payer) | Fall through to OUTHDR |
| 6 | OUTHDR: GOTREC blank | ERR,3 "Payer has no BOOKING to cancel, please check !"; indicator 21 set; GOTO START |
| 7 | OUTDTL: GOTINV non-blank (billed booking found) | As staged: nothing -- the ERR,4 rejection is commented out (23 Sept 2013); the pass continues to the accept-key test |

### 6.4 Return From SPM084 (after NXTSCR)

| Condition | Action |
|---|---|
| KEY3 = 'KA' | GOTO END -- exit |
| Otherwise | PAYNUM = 0; PAYNAM blanks; ECUS# = 0; GOTO START (reinitialised entry screen) |
| KEY3 = 'TA' test (lines 172-175) | Unreachable dead code -- both outcomes of the preceding IF/ELSE already leave the block |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Program start (mainline) | SPM083CL calls SPM083 after SGM580 success | Header/date/time loaded; payer key prepared; SCRN1 displayed |
| SCRN1 awaiting input | EXFMT SCRN1 returns (any key) | Command key routing (6.1) |
| Payer search (Cmd02) | KB pressed | SPM064 runs; on return, payer master refreshed on hit, then payer validation (6.2) |
| Validation failure | PAYNUM zero, payer not found, or no cancellable booking | Error line populated, indicator 21 set, SCRN1 re-displayed |
| Payer validated, booking found | SPMPAX hit and a status-'W' header exists | Payer name/customer number and scan results held; waiting for Cmd07 |
| Cancellation screen | KG pressed after validation | SPM084 runs with INNUMB + PAYNUM |
| Post-cancellation return | SPM084 returns | If KEY3 = 'KA': exit; else fields cleared, SCRN1 re-displayed |
| Program exit | KA pressed on SCRN1 (or 'KA' returned from SPM084) | SETON LR, RETRN |

---

## 8. Business Rules

# Cancel Organization Studio Booking

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Cancel Organization Studio Booking
module (menu S704: controller program SPM083CL, interactive program SPM083,
display file SPM083FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the first screen of the organization studio booking
cancellation process. An authorized school user keys in (or searches) the
payer number of the organization whose studio booking is to be cancelled.
The program validates that the payer exists, that the payer holds at least
one studio booking in the pre-billing status, and then -- on Cmd 07 Accept --
hands the payer to the cancellation detail screen (program SPM084), where the
cancellation itself is performed. SPM084 and the payer search program SPM064
are not staged, so their screens and checks are documented only as far as the
call wiring in the staged source proves.

A change of 23 September 2013 moved the "already billed" rejection out of
this screen: booking details that already carry an invoice number no longer
block the handoff at this screen (the rejection code is commented out in the
staged source); the program's header note states that this validation will be
added in SPM084, the next screen.

Source basis: staged members SPM083CL.CLP (31 lines), SPM083.RPG (188 lines),
SPM083FM.DSPF (57 lines) in
01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers that are stored as invalid high bytes in the
staged copy (column 2 on 13 lines, column 5 on 16 lines). Those markers are
not comment markers; a line is a comment only when column 7 is '*'. Ground
truth verified for SPM083.RPG: 188 lines, 61 comment lines (column 7 =
'*'), 0 commented-out code lines (column 7 = '-'); three of the '*' lines
are the commented-out "already billed" rejection (see BR-008).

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

## 1. System Overview

The Cancel Organization Studio Booking menu option is the front door of the
organization studio booking cancellation process. Organizations (corporate
customers) that book a studio are billed monthly; the program's header
comment states that a booking can be cancelled only before it has been
billed. This screen identifies the payer (the organization), confirms that
the payer holds a booking in the cancellable state, and hands the payer to
the cancellation detail screen (SPM084), where the booking is actually
cancelled.

The user is presented with a single entry screen. The current date and time
are shown. The user keys in the payer number of the organization (optionally
found via the Cmd 02 payer search); when the payer is found, the payer name
and the organization's customer number are displayed beside the field. On
Cmd 07 (Accept) the program calls the cancellation detail screen.

| Program | Type | Purpose |
|---|---|---|
| SPM083CL | CL controller | access check (SGM580); pass the user's internal number to the screen program and run it; end on access failure |
| SPM083 | Interactive RPG | one entry screen: validate the payer and its pre-billing bookings; on accept call the cancellation detail screen SPM084 and handle its return (repeat or end) |
| SPM083FM | Display file | the entry screen (green-screen title "Cancel Organization StudioBooking"); legends Cmd 01 = Return, Cmd 02 = Payer Search, Cmd 07 = Accept |
| SPM084 | Cancellation detail screen (called by SPM083) | the next screen where the studio booking cancellation itself is performed. Source not staged: behaviour is Unable to determine from source code |
| SPM064 | Payer search (called on Cmd 02) | returns a payer number into the screen. Source not staged: the search screen is Unable to determine from source code |

The module performs no update to any master file: the staged screen program
is read-only with respect to all master files; whatever the cancellation
itself changes is done by SPM084 (not staged).

## 2. How to Access This Module

This module is offered as menu option "Cancel Organization Studio Booking"
(S No 704) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SPM083'); a user who fails the check never sees the
screen. All subsequent work -- the entry screen and the cancellation detail
screen -- runs in the same interactive job: no batch job is submitted and no
job-queue announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 704) | (option number not confirmed from source) | SPM083CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM083-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Cancel Organization Studio Booking Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Key In the Payer Number | P0 | BR-004, BR-005 |
| US-003 | Find the Payer with Cmd 02 Payer Search | P1 | BR-006 |
| US-004 | Verify the Payer Has a Cancellable Booking | P0 | BR-007, BR-008 |
| US-005 | See Clear Validation Feedback | P0 | BR-004 to BR-007 |
| US-006 | Accept and Proceed to the Cancellation Detail Screen | P0 | BR-009 |
| US-007 | Cancel Another Booking or Return | P0 | BR-010, BR-011 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SPM083'. If the check does not return OK, the controller ends
immediately: no screen, no cancellation, and no message raised by the
controller itself (the failure presentation is the shared check program's
own). The program name passed to the check matches this module's own program
name -- no cross-naming quirk. The access check's internal user number is
then passed to the screen program and, on accept, is handed to the
cancellation detail screen (BR-009).

Source: SPM083CL.CLP -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SPM083'; IF &CANCOD *NE 'OK' THEN GOTO END; CALL
PGM(SPM083) PARM(&INNBR).

### BR-002: All work runs in the user's interactive job (no batch job)

This controller never submits a job: the entry screen and the cancellation
detail screen all run in the user's own job. There is no SBMJOB and no
MSGJOBQ call anywhere in the staged controller.

Source: SPM083CL.CLP -- no SBMJOB/MSGJOBQ statements; RTVUSRPRF, CALL
PGM(SGM580), then CALL PGM(SPM083) PARM(&INNBR), then ENDPGM.

### BR-003: The screen control lines and the date header are pre-loaded at open

At start the screen program chains the menu control record on the literal
key 1 (a miss does not stop the run -- the result indicator is never tested;
the same-named control fields fill the screen's two control lines), opens
the system date record file, chains it on the literal key 1 (same: not a
gate) and closes it again (no field of the record is consumed -- a dead
read), takes the current date with century for the screen header, computes
the screen time (which goes to a program field that no screen field shows --
see Known Gaps), and converts the date from day-month-year to year-month-day
into an internal system date that is never used again (dead computation).
The payer search key is initialized with the payer number and a fixed payer
type of zero.

Source: SPM083.RPG -- CHAIN MENUCTL on the literal key 1 (indicator 99 never
tested); OPEN/CHAIN(literal key 1, indicator 99 never tested)/CLOSE INVDAT;
CALL 'DAT508' (screen date with century); TIME statement into a program time
field; CALL 'DAT507' (DMY to YMD) into a program date field, copied to a
system date field that is never referenced again; MOVEL '0' to the payer
type field; RTRKEY key list (payer number, payer type).

### BR-004: A payer number must be entered

The booking can only be cancelled for a named payer. If the payer number
field is zero (blank) when the user presses any key, "Payer Number cannot be
blank !" is shown on the red error line, the payer field is locked (reverse
video with the cursor), and the screen re-displays.

Source: SPM083.RPG -- payer number equal to zero: message ERR,1 loaded onto
the error line, lock indicator 21 set, GOTO START.

### BR-005: The payer number must exist in the organization payer master, which supplies the payer name and the organization customer number

When a payer number is present, it is chained (on the key of payer number
and the payer type zero) to the organization payer master on every screen
pass. A miss is rejected with "Payer Number not exist, please check !" and
the payer field is locked. A hit fills the payer name shown beside the field
and the payer record's organization customer number, displayed on the line
under the payer number.

Source: SPM083.RPG -- payer non-zero: CHAIN organization payer master by
the key list (miss: blank the payer name, message ERR,2, lock indicator 21;
hit: copy the payer's customer number to the screen and fill the payer name
from the master's payer name field).

### BR-006: Cmd 02 searches the payer through the payer selection program

Cmd 02 (Payer Search) calls the payer selection program SPM064, which
returns the payer number into the screen field; the payer name and the
organization customer number displayed beside the field are then filled from
the organization payer master when the number is found there. SPM064 is not
staged: the search screen it presents is Unable to determine from source
code.

Source: SPM083.RPG -- key KB block: CALL 'SPM064' PARM PAYNUM; CHAIN
organization payer master by the key list; on a hit the payer name and the
customer number fields are filled.

### BR-007: Only bookings in the pre-billing status can be cancelled at this screen

On every pass in which the payer exists, the program scans the payer's
studio booking headers in sequence. Only headers whose booking status is 'W'
are considered cancellable; other statuses are skipped. If the payer has no
booking header with status 'W', "Payer has no BOOKING to cancel, please
check !" is shown, the payer field is locked, and the screen re-displays.
The program's header comment states that cancellation is only allowed for
bookings before billing; the business meaning of the status code 'W' itself
is Unable to determine from source code (the booking file definition is not
staged).

Source: SPM083.RPG -- SETLL/READE the studio booking header file by the
payer number; per header: if the status field equals 'W' the header's
detail lines are scanned; if no 'W' header is found the "no BOOKING to
cancel" message (ERR,3) is shown with the payer lock.

### BR-008: Billed bookings are no longer blocked at this screen (change of 23 September 2013)

For a booking in status 'W', the program checks the booking's detail lines
for an invoice number (the marker that the booking has already been billed).
As staged, if a billed detail is found the program no longer rejects the
cancellation: the rejection code (the message "Studio Booking Batch already
process, CANCEL not allow !", the payer lock, and the re-display) is
commented out, and the program simply proceeds. The program's modification
note (23 September 2013) states that this validation was taken away from
this screen and will be added in SPM084, the next screen. The message text
remains defined in the message table but is not displayed by any active
code.

Source: SPM083.RPG -- detail scan: if any detail's invoice number is
non-zero the "billed" flag is set; at the point where the billed flag would
raise message ERR,4, the three rejection statements are column-7 '*'
commented out (lines 149-151); RPG header note: "Take away validation on
records in SRODTL where records with INVOICE# exist. Validation will be
added in SPM084, the next screen."

### BR-009: Accept (Cmd 07) hands the payer to the cancellation detail screen

When every validation on the pass succeeds and Cmd 07 (Accept) is pressed,
the program calls the cancellation detail program SPM084 with, in order: the
user's internal number (from the access check) and the payer number. SPM084
is not staged: what the detail screen shows and what it changes is Unable to
determine from source code.

Source: SPM083.RPG -- after the NKG (Cmd 07 not pressed) re-display test:
CALL 'SPM084' with the internal user number and the payer number.

### BR-010: The detail screen's return key decides between repeat and end

When SPM084 returns: if the return key is 'KA', the module ends (the user
cancels out of the whole module). For any other return value, the payer
number, the payer name and the displayed organization customer number are
all cleared and the first screen re-displays so that the next organization
can be cancelled. A further return key value ('TA', return to the first
screen) is checked in the staged source, but that branch is unreachable dead
code because both outcomes of the preceding check already leave the block
(see Known Gaps).

Source: SPM083.RPG -- after CALL 'SPM084': return key 'KA': GOTO end (LR
set, return); else: zero the payer number, blank the payer name, zero the
customer number, GOTO start; the 'TA' test (lines 172-175) follows two
unconditional GOTOs and is never reached.

### BR-011: Cmd 01 (Return) cancels the module at any time

Cmd 01 (Return) at any time sets the return key to 'KA' and ends the module:
the cancellation detail screen is never called and nothing is written.

Source: SPM083.RPG -- key KA block: set the return key to 'KA', GOTO end;
end: SETON LR, RETRN.

### BR-012: The module is read-only with respect to all master files

The staged source contains no UPDATE, INSERT or DELETE: the screen program
only chains and reads (organization payer master, studio booking headers,
studio booking details, menu control, system date record). Whatever the
cancellation itself changes is done by the unstaged detail program SPM084.

Source: SPM083.RPG -- file references are all input (F-spec usage I);
operations are CHAIN/SETLL/READE only.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Cancel Organization Studio Booking" from the menu; the
   controller SPM083CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SPM083'). If the check does not return OK, the run ends
   silently.
3. The screen program reads the control record and the system date record
   (neither is a gate), takes the current date and time, and initializes the
   payer key.
4. The entry screen is displayed: date, time, the payer number field, and
   the legends.
5. The user optionally presses Cmd 02 (payer search, via SPM064) to fill
   the payer number, and/or keys it in directly.
6. Every keypress runs the validation set in source order: the payer number
   is present, the payer exists in the organization payer master (name and
   customer number filled on a hit), and the payer holds at least one
   booking in status 'W' (billed details are detected but no longer
   rejected -- BR-008). On any failure the message shows, the payer field
   locks, and the screen re-displays.
7. Cmd 07 (Accept) after a clean pass calls the cancellation detail program
   SPM084 with the user's internal number and the payer number.
8. When SPM084 returns: a 'KA' return key ends the module; any other return
   clears the payer fields and re-displays the first screen for the next
   organization. Cmd 01 (Return) at any point ends the module without
   calling SPM084.

```mermaid
flowchart TD
    A["Menu S704: Cancel Organization Studio Booking"] --> B["Controller SPM083CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM083"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no cancellation"]
    D -- "yes" --> F["Screen SPM083: date shown, payer field blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search via SPM064"]
    I --> J["Validate on every pass: payer present, payer exists, booking in status W"]
    J -- "validation fails" --> K["Error message shown, payer field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM084 cancellation detail screen with user number and payer number"]
    L --> M{"SPM084 return key"}
    M -- "KA" --> H
    M -- "other" --> N["Clear payer fields, re-display first screen"]
    N --> F
```

## 6. Validation Rules

All validations run in the screen program on every screen pass after the
screen display (they are not gated on the accept key); a failure loads the
message onto the red error line (row 20), locks the payer field (reverse
video with the cursor), and re-displays the screen. Accept (Cmd 07) takes
effect only after a pass in which every check succeeds. Cmd 01 (Return) is
handled before the validations.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Payer number present | Payer number is zero (blank) | "Payer Number cannot be blank !"; payer field locked |
| V2 | Payer exists | Payer not in the organization payer master | "Payer Number not exist, please check !"; payer field locked |
| V3 | Cancellable booking exists | No booking header with status 'W' for the payer | "Payer has no BOOKING to cancel, please check !"; payer field locked |
| V4 | Booking not yet billed (retired) | A detail line of the status 'W' booking carries an invoice number | As staged: nothing -- the rejection is commented out and the handoff proceeds (the check is meant to live in SPM084, which is not staged) |

The checks run in source order (V1, then V2, then V3/V4) on every keypress
after the screen display -- not only for Cmd 07 -- and only then is the
accept key tested.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Organization payer master (SPMPAX) | Payer records for organizations that book a studio: payer number, payer name, organization customer number | payer validation (BR-005, BR-006); file definition not staged |
| Studio booking header (SROHDRL1) | One record per organization studio booking: payer number (key), booking number, booking status ('W' = cancellable at this screen) | cancellable-booking scan (BR-007); file definition not staged |
| Studio booking detail (SRODTL) | Detail lines of a booking, keyed by the booking number: carries the invoice number that marks a billed booking | billed-booking detection (BR-008); file definition not staged |
| Menu control (MENUCTL) | Control record read once at start | screen control lines; not a gate (BR-003); definition staged in _SUBPROGRAMS |
| System date record (INVDAT) | Date table record read once at start (key 1) | read and closed; no field consumed (BR-003); definition not staged |

## 8. External Interfaces

### Programs Called by This Module

Controller (SPM083CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SPM083') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM083 | The entry program (this module) | Available (SCSRC) -- staged with this module |

Screen program (SPM083):

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current system date with century for the screen header | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD at start; result unused) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM064 | Payer selection (Cmd 02) | Not found |
| SPM084 | Cancellation detail screen (accept handoff and repeat/end handling) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM083FM | SPM083 | The entry screen (display file; also declares a PRINT attribute that no staged output specification references and a REF to the customer master file INVMST) | Available (SCSRC) -- staged with this module |
| SPMPAX | SPM083 | Organization payer master (payer validation, payer name, organization customer number) | Not found (file definition not staged) |
| SROHDRL1 | SPM083 | Studio booking header (cancellable-booking scan by payer, status 'W' check) | Not found (file definition not staged) |
| SRODTL | SPM083 | Studio booking detail (invoice number check by booking number) | Not found (file definition not staged) |
| MENUCTL | SPM083 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM083 | System date record: OPEN/CHAIN(key 1)/CLOSE at start | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SPM083' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Cancel a booking | No per-school, per-payer or per-booking re-check in the staged screen source | Access is otherwise enforced by the calling menu and IBM i object authority |
| The cancellation itself | No password, ticket, or re-check in the staged source | The detail program SPM084 is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SPM083' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs
  in the user's interactive job.
- Unlike the sibling entry module S700 (SPM990), this screen has no
  school/store field and no per-school authorization check inside the screen
  program; the only authorization visible in the staged source is the SGM580
  entry check.
- The menu control chain and the system date record read on the screen are
  not gates (their miss indicators are never tested).
- The user's internal number (from the access check) is passed to the detail
  screen on accept, so SPM084 can perform its own per-user checks (Unable to
  determine from source code -- not staged).

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source,
including original spacing.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Payer Number cannot be blank ! | Payer number is zero (blank) on a screen pass |
| 2 | Payer Number not exist, please check ! | Payer not in the organization payer master |
| 3 | Payer has no BOOKING to cancel, please check ! | Payer has no booking header in status 'W' |
| 4 | Studio Booking Batch already process, CANCEL not allow ! | Defined in the message table, but not shown by any active code: the code that used to show it (the billed-booking rejection) is commented out as of the 23 September 2013 change (BR-008) |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Detail screen not staged | SPM084 (the cancellation detail screen) is not staged; everything that actually performs the cancellation -- screens, fields, validations, files written -- is Unable to determine from source code | BR-009, BR-010; US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | BR-006; US-003 |
| Booking file definitions not staged | SPMPAX, SROHDRL1 and SRODTL layouts and full keys are not in staging; field lists beyond the names referenced by this program (payer name, customer number, booking status, booking number, invoice number) cannot be documented, and the business meaning of the booking status code 'W' is Unable to determine from source code | BR-005 to BR-008; US-002, US-004 |
| Billed-booking rejection retired at this screen | As staged, a booking that already carries an invoice number is no longer rejected here (the rejection code is commented out); the program note says the check will be added in SPM084, which is not staged: whether billed bookings are in fact blocked anywhere before the cancellation is performed is Unable to determine from source code | BR-008; US-004 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return from the detail screen clears the fields and re-displays the first screen | BR-010; US-007 |
| Defensive dead branch | The ELSE arm of the payer existence check (payer zero leading to the "cannot be blank" message) can never be reached because the earlier payer-zero check already leaves the pass; harmless but dead | BR-004, BR-005; US-002 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set, including the booking scan, before re-display; errors can appear without an accept attempt | BR-004 to BR-007; US-005 |
| Command key wiring not visible | The staged display file definition does not carry the option that ties the CF01/CF02/CF07 command fields to the program's return-key indicators (the sibling S700 screen definition does); how Cmd 01/02/07 set those indicators is Unable to determine from source code | BR-006, BR-009, BR-011; US-003, US-006, US-007 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank (the computed time goes to a program field that no screen field shows) | BR-003; US-001 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the system date record read (open/chain/close) consumes no field | BR-003; US-001 |
| CLP has no error handling | No MONMSG and no result check around the access call beyond the cancel code; the controller ends silently on a failed check | BR-001; US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 13 lines, column 5 on 16 lines) are invalid bytes in the staged copy; the logic was verified from column 7 onward (188 lines, 61 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SPM084 and SPM064** so the cancellation detail
   screen and the payer search can be documented and tested before any
   replacement is scoped.
2. **Re-establish the billed-booking check deliberately**: the "already
   process" rejection was commented out and pushed to the next screen;
   document (or re-implement) where a billed booking is actually blocked, so
   a cancel-after-billing cannot slip through.
3. **Document the booking status codes**: replace the undocumented 'W'
   status test with named booking states (for example Waiting / Billed /
   Cancelled).
4. **Remove the dead code**: the unreachable 'TA' branch, the unreachable
   payer-zero ELSE arm, the dead date computation, and the unused system
   date record read.
5. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
6. **Replace the shared date utilities** (DAT508, DAT507) with native IBM i
   date handling.
7. **Fill the time area** (or remove it) so the screen's "Time:" label is
   not misleading, and add a label for the customer number displayed under
   the payer line.
8. **Add controller error handling** (MONMSG) so a failed access check or an
   abnormal end of the screen program is visible to the user.

---

## 9. User Stories

# Cancel Organization Studio Booking

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Cancel
Organization Studio Booking module (SPM083CL/SPM083) from the perspective of
the people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

This module is the first screen of the cancellation process: the actual
cancellation is performed on the next screen (program SPM084), which is not
staged.

---

## Metadata

| Field | Value |
|---|---|
| Module | Cancel Organization Studio Booking (S704) |
| Primary Program | SPM083 |
| Controller | SPM083CL |
| Display file | SPM083FM |
| Batch job program | none -- no job is submitted; the entry screen and the handoff to the cancellation detail screen run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- studio booking (organization studio booking cancellation) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM083CL.CLP, SPM083.RPG, SPM083FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check) |
| Epic 2: Payer Selection | US-002, US-003 | Keying the payer number, or finding it with Cmd 02 Payer Search |
| Epic 3: Booking Eligibility | US-004 | The payer must hold a booking in the cancellable (pre-billing) status |
| Epic 4: Validation Feedback | US-005 | Clear error messages and the payer field lock on every keypress |
| Epic 5: Accept, Repeat, End | US-006, US-007 | Handoff to the cancellation detail screen; repeat for another payer or return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Cancel Organization Studio Booking" (S No 704; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SPM083').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM083CL |

---

## Epic 1: Access

---

### US-001 | Open the Cancel Organization Studio Booking Screen

**As a** school administration user,
**I want to** open the "Cancel Organization Studio Booking" screen,
**so that** I can cancel a studio booking for an organization customer.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM083'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then all work runs in my interactive job: no
  batch job is submitted and no job-queue announcement is made.
- Given the screen opens, then it shows the program reference 'SPM083' at row
  1 column 2, the reverse-video title at row 2 (which is split across the
  row-80 limit as "Cancel Organization StudioBook-" / "ing"), the current
  date with century beside "Date:", a "Time:" area, the "Payer Number.:"
  field, and the legends 'Cmd 01 = Return', 'Cmd 02 = Payer Search' (row 22)
  and 'Cmd 07 = Accept' (row 22, red).
- Given the screen opens, then the payer number field, the payer name, and
  the organization customer number all start blank (zero).
- Given the screen opens, then the control lines at rows 1 and 21 are filled
  from the menu control record (a miss does not stop the run); the current
  time is computed but the "Time:" area is never filled and always displays
  blank (see Known Gaps).
- Given I am on the screen, then nothing is written to any master file: the
  staged screen program is read-only with respect to every master file; the
  cancellation itself is performed by the next screen (program SPM084, not
  staged).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (date, time and control lines pre-loaded) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Cancel Organization Studio Booking (record SCRN1, 24 rows by 80
columns). (green-screen title: 'Cancel Organization StudioBook-' with the
remainder 'ing' on the continuation of the title line)

Row 1: 'SPM083' at column 2, the control line at column 18 (reverse video),
"Date:" at column 65, the current date at column 71 (dd/mm/yyyy, yellow).
Row 2: the reverse-video title at column 18 (row 80 limits the title to
"Cancel Organization StudioBook-" with "ing" on the wrap), "Time:" at column
65 and the time area at column 71 (never filled, see Known Gaps). Row 8:
'Payer Number.:' at column 8, the 8-digit payer field at column 23 (yellow,
reverse video with the cursor when the payer field is locked) and the payer
name at column 32 (pink, 40 characters). Row 9: the organization customer
number (9 digits) at column 32 -- no label is shown for this field (see Known
Gaps). Row 20: the red error line at column 9. Row 21: the second control
line at column 3. Row 22: 'Cmd 01 = Return' (column 3), 'Cmd 02 = Payer
Search' (column 30), 'Cmd 07 = Accept' (column 66, red).

---

## Epic 2: Payer Selection

---

### US-002 | Key In the Payer Number

**As a** school administration user,
**I want to** key in the payer number of the organization whose studio
booking is to be cancelled,
**so that** the system can identify the organization and its bookings.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the payer number blank (zero) and press any key, then "Payer
  Number cannot be blank !" is shown on the red error line and the payer
  field is locked (reverse video with the cursor); the screen re-displays.
- Given I key a payer number that does not exist in the organization payer
  master, then "Payer Number not exist, please check !" is shown and the
  payer field is locked.
- Given I key a payer number that exists, then the payer name is shown beside
  the field and the payer record's organization customer number is shown on
  the line under the payer field.
- Note: the first keypress after the screen opens -- before I have keyed
  anything -- already runs these checks, so the "Payer Number cannot be blank
  !" message appears on that first pass (see Known Gaps).

**Business Rules Covered:** BR-004 (payer number present), BR-005 (payer
exists, name and customer number filled) -- Business Rules Wiki section 4

#### User Interface

'Payer Number.:' at row 8 column 8; the 8-digit field at column 23 (yellow,
reverse video with the cursor while the payer field is locked); the payer
name (40 characters, pink) at column 32; the organization customer number (9
digits) at row 9 column 32, with no label on the screen.

---

### US-003 | Find the Payer with Cmd 02 Payer Search

**As a** school administration user,
**I want to** find the payer number with the Cmd 02 payer search instead of
remembering it,
**so that** I can select the correct organization.

**Priority:** P1 -- Should Have | **Confidence:** Low-Medium (the payer
search program SPM064 is not staged)

#### Acceptance Criteria

- Given I press Cmd 02 (Payer Search), then the payer selection program
  SPM064 is called and, on return, the payer number it selected fills the
  payer field; the payer search screen itself is not staged: what it presents
  is Unable to determine from source code.
- Given the payer search returns a number, then the payer name and the
  organization customer number displayed beside and under the field are
  filled from the organization payer master on the following validation pass;
  if that number is not in the organization payer master, the "Payer Number
  not exist, please check !" message is shown and the payer field is locked.
- Note: on the search pass itself the field is locked (reverse video with the
  cursor) and the payer name is blanked before the search returns; the name
  and customer number appear on the next pass.

**Business Rules Covered:** BR-006 (Cmd 02 payer search) -- Business Rules
Wiki section 4

#### User Interface

The 'Cmd 02 = Payer Search' legend is at row 22 column 30. The payer field
(row 8, column 23) receives the number the search returns.

---

## Epic 3: Booking Eligibility

---

### US-004 | Verify the Payer Has a Cancellable Booking

**As a** school administration user,
**I want to** be told immediately that the payer has nothing to cancel,
**so that** I do not waste time pressing accept on a payer with no
cancellable booking.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the payer exists and I press any key, then the program scans the
  payer's studio booking headers in sequence and considers only the bookings
  in the cancellable status ('W'; the business meaning of the status code is
  Unable to determine from source code -- the booking file definition is not
  staged).
- Given the payer has no booking in that status, then "Payer has no BOOKING
  to cancel, please check !" is shown, the payer field is locked, and the
  screen re-displays.
- Given the payer has a booking in that status, then the pass continues to
  the accept test; for each such booking the program looks at its detail
  lines for the invoice number (the marker of a billing).
- Note (change of 23 September 2013): as staged, a booking that already
  carries an invoice number is no longer rejected at this screen -- the
  rejection code (the message "Studio Booking Batch already process, CANCEL
  not allow !") is commented out and the handoff proceeds; the program note
  states the check will be added in SPM084, the next screen, which is not
  staged.

**Business Rules Covered:** BR-007 (only pre-billing status bookings are
cancellable here), BR-008 (billed-booking rejection retired at this screen)
-- Business Rules Wiki section 4

#### User Interface

No dedicated screen area: eligibility is determined by the scan after every
keypress; a failure uses the red error line at row 20 and the payer field
lock.

---

## Epic 4: Validation Feedback

---

### US-005 | See Clear Validation Feedback

**As a** school administration user,
**I want to** get a clear message and a locked field whenever my input is not
acceptable,
**so that** I know exactly what to correct before accepting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any check fails, then the message is shown on the red error line at
  row 20 and the payer field is shown in reverse video with the cursor placed
  on it; the screen re-displays with my input preserved.
- Given I press a key, then the checks run in source order -- payer number
  present, payer exists in the organization payer master, the payer holds a
  booking in the cancellable status -- so an error can appear on a plain
  Enter without an accept attempt (see Known Gaps).
- Given all checks pass, then the error line is blank and the screen
  re-displays (or, if I pressed Cmd 07, proceeds to the handoff).
- Given I press Cmd 07 (Accept) on a pass in which every check succeeded,
  then the cancellation detail screen is called (see US-006).
- Given I correct the payer and press a key again, then the previous lock is
  cleared before the new pass (the field lock is cleared on every display
  pass), so no stale lock remains after a correction.

**Business Rules Covered:** BR-004 to BR-007 (the full validation set and its
messages) -- Business Rules Wiki section 6

#### User Interface

The error line is row 20 column 9 (60 characters, red, high intensity). The
payer field (row 8, column 23) shows in reverse video with the cursor while
locked. The lock is cleared before every display pass, so a corrected
re-entry shows no stale lock.

---

## Epic 5: Accept, Repeat, End

---

### US-006 | Accept and Proceed to the Cancellation Detail Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) and be taken to the cancellation detail
screen with my payer resolved,
**so that** I can select and cancel the booking for that organization.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM084 is not staged)

#### Acceptance Criteria

- Given all validations pass and I press Cmd 07 (F7), then the cancellation
  detail program (SPM084) is called with, in order: my internal user number
  (from the access check) and the payer number.
- Note: what the detail screen shows and what it changes (the cancellation
  itself, and where the "already billed" check now lives after the 23
  September 2013 change) is Unable to determine from source code (SPM084 not
  staged). There is no confirmation message in the staged source before the
  handoff.

**Business Rules Covered:** BR-009 (accept handoff and parameter set) --
Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 22 column 66 (red). After a clean
pass, pressing F7 leaves the screen for the detail program.

---

### US-007 | Cancel Another Booking or Return

**As a** school administration user,
**I want to** stay in the module to cancel the next organization booking, or
return when I am done,
**so that** I can process several cancellations in one session without
re-entering the menu.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the detail screen returns with the "end" return key ('KA'), then the
  module ends: nothing more is displayed and nothing is written.
- Given the detail screen returns with any other key, then the payer number,
  the payer name and the displayed organization customer number are all
  cleared and the first screen re-displays, ready for the next organization.
- Given I press Cmd 01 (Return, F1) at any time, then the module ends without
  ever calling the detail screen.
- Note: a further return key value ('TA', return to the first screen) is
  checked in the staged source, but that branch is unreachable dead code; as
  coded, every non-'KA' return clears the fields and re-displays the first
  screen (see Known Gaps).

**Business Rules Covered:** BR-010 (detail screen return key: repeat or end),
BR-011 (Cmd 01 cancels) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 3. On repeat, the cleared
first screen re-displays with the payer field blank and the error line blank.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Detail screen not staged | SPM084 (the cancellation detail screen) is not staged; everything that actually performs the cancellation -- screens, fields, validations, files written -- is Unable to determine from source code | US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | US-003 |
| Payer and booking file definitions not staged | SPMPAX, SROHDRL1 and SRODTL layouts and full keys are not in staging; field lists beyond the names referenced by this program (payer name, customer number, booking status, booking number, invoice number) cannot be documented, and the business meaning of the booking status code 'W' is Unable to determine from source code | US-002, US-004 |
| Billed-booking rejection retired at this screen | As staged, a booking that already carries an invoice number is no longer rejected here (the rejection code is commented out); the program note says the check will be added in SPM084, which is not staged: whether billed bookings are in fact blocked anywhere before the cancellation is performed is Unable to determine from source code | US-004 |
| First pass shows a blank-payer error | The first keypress after the screen opens already runs the validation set, so "Payer Number cannot be blank !" is shown before the user has typed anything; this is by construction of the staged code, not a configurable prompt | US-002, US-005 |
| Payer search fill appears on the next pass | The payer name and customer number filled by the Cmd 02 search appear on the following validation pass, not on the search pass itself | US-003 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set, including the booking scan, before re-display; errors can appear without an accept attempt | US-002 to US-005 |
| Command key wiring not visible | The staged display file definition does not carry the option that ties the CF01/CF02/CF07 command fields to the program's return-key indicators (the sibling S700 screen definition does); how Cmd 01/02/07 set those indicators is Unable to determine from source code | US-003, US-006, US-007 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank (the computed time goes to a program field that no screen field shows) | US-001 |
| Customer number has no label | The organization customer number shown at row 9 column 32 has no screen label; its meaning is inferable only from context | US-002 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return from the detail screen clears the fields and re-displays the first screen | US-007 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the system date record read (open/chain/close) consumes no field | US-001 |
| CLP has no error handling | No MONMSG and no result check beyond the access-check cancel code; the controller ends silently on a failed check | US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 13 lines, column 5 on 16 lines) are invalid bytes in the staged copy; the logic was verified from column 7 onward (188 lines, 61 comment lines, 0 commented-out code lines) | all |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM084 and SPM064** so the cancellation detail
   screen and the payer search can be documented and tested before any
   replacement is scoped.
2. **Re-establish the billed-booking check deliberately**: the "already
   process" rejection was commented out and pushed to the next screen;
   document (or re-implement) where a billed booking is actually blocked, so
   a cancel-after-billing cannot slip through.
3. **Document the booking status codes**: replace the undocumented 'W'
   status test with named booking states (for example Waiting / Billed /
   Cancelled).
4. **Remove the dead code**: the unreachable 'TA' branch, the dead date
   computation, and the unused system date record read.
5. **Run accept-only validations on accept**, so a plain Enter (and the
   first keypress) never produces error messages.
6. **Replace the shared date utilities** (DAT508, DAT507) with native IBM i
   date handling.
7. **Fill the time area** (or remove it) so the screen's "Time:" label is not
   misleading, and add a label for the customer number displayed under the
   payer line.
8. **Add controller error handling** (MONMSG) so a failed access check or an
   abnormal end of the screen program is visible to the user.

---

## 9A. Embedded ERD (Business View)

# Cancel Organization Studio Booking

## Entity Relationship Diagram (Business View)

> **Module:** Cancel Organization Studio Booking (SPM083CL / SPM083)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMPAX, SROHDRL1, SRODTL, MENUCTL, INVDAT (all read);
> SPM083FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| ORG_PAYER | SPMPAX | Payer number (8 0) + payer type (1 0, fixed '0' for organization payers) | Organization payer master: existence check; supplies the payer name (SPXNAM) and the organization customer number (SPXAR#) |
| STUDIO_BOOKING_HEADER | SROHDRL1 | Payer number (SETLL/READE key) | One record per organization studio booking: booking number and booking status ('W' = cancellable at this screen) |
| STUDIO_BOOKING_DETAIL | SRODTL | Booking number (SETLL/READE key) | Detail lines of a booking; carries the invoice number that marks a billed booking |
| CANCEL_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted entry handed to SPM084: the internal user number (5 0) and the payer number (8 0) |
| MENU_CONTROL | MENUCTL | Chain key 1 (the staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| SYSTEM_DATE_RECORD | INVDAT | Chain key 1 | System date record OPENed/CHAINed/CLOSEd at start; not a gate; no field consumed by the program |
| USER | (no file access in this program) | n/a | The signed-in user's internal number (INNBR, 5 0) returned by the access check SGM580; entry parameter of the screen program and part of the handoff to SPM084 |

Note: this module writes no master data file: the staged screen program only
chains, sets and reads. The cancellation itself -- whatever it changes -- is
performed by SPM084, which is not staged: Unable to determine from source
code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| CANCEL_REQUEST : "one request per accepted entry"
    USER ||--o{ ORG_PAYER : "the user may cancel bookings for any organization payer"
    ORG_PAYER ||--o{ STUDIO_BOOKING_HEADER : "a payer holds the studio booking headers"
    STUDIO_BOOKING_HEADER ||--o{ STUDIO_BOOKING_DETAIL : "a booking header has its detail lines"
    ORG_PAYER ||--o| CANCEL_REQUEST : "the payer number and name resolve the request"
    MENU_CONTROL ||--o| CANCEL_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| CANCEL_REQUEST : "date record read once at start, not a gate"

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, first key part, chained as the payer number"
        char PAYER_TYPE_PK "1 0, second key part, fixed 0 for organization payers"
        string PAYER_NAME "SPXNAM, shown beside the payer field"
        numeric ORG_CUSTOMER_NO "SPXAR# 9 0, the organization customer number, shown under the payer field"
    }

    STUDIO_BOOKING_HEADER {
        numeric PAYER_NO_PK "chained as the scan key (SETLL / READE by payer number)"
        numeric BOOKING_NO "SRHNU#, the booking number; key of the detail scan"
        char BOOKING_STATUS "SRHSTS 1A, only the W status is cancellable at this screen"
    }

    STUDIO_BOOKING_DETAIL {
        numeric BOOKING_NO_PK "SETLL / READE by the booking number of the header"
        numeric INVOICE_NO "SRDINV, non-zero marks a billed booking (detection only as staged)"
    }

    CANCEL_REQUEST {
        numeric INTERNAL_USER_NO "5 0, from the access check SGM580"
        numeric PAYER_NO "8 0, the payer being cancelled"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR 40A, fills the screen control line"
        string SCREEN_NAME "CTLSCR 78A, fills the screen legend line"
    }

    SYSTEM_DATE_RECORD {
        string CONTENT "definition not staged, no field consumed"
    }

    USER {
        numeric INTERNAL_USER_NO "INNBR 5 0, entry parameter from the controller"
    }
```

## 3. Entity Definitions

### 3.1 ORG_PAYER (SPMPAX)

Physical file SPMPAX, input, externally described, keyed. Chained by the key
list of the payer number (8 0) and the payer type, which is set to the
literal '0' (organization payers). Used in two places: the Cmd 02 payer
search pass (fill the payer name and customer number after the search
program returns) and the validation pass on every keypress -- a miss rejects
the payer ("Payer Number not exist, please check !") and a hit fills the
payer name (SPXNAM) and the payer record's organization customer number
(SPXAR#), displayed under the payer field. Definition Not found (file
definition not staged).

### 3.2 STUDIO_BOOKING_HEADER (SROHDRL1)

Physical file SROHDRL1, input, externally described, keyed. Scanned on every
validation pass: SETLL/READE by the payer number. One record per organization
studio booking. Only headers whose booking status field (SRHSTS) holds 'W'
are considered cancellable at this screen; other statuses are skipped. The
business meaning of the status code 'W' is Unable to determine from source
code (the file definition is not staged). The booking number (SRHNU#) of a
'W' header is the key of the detail scan. Definition Not found.

### 3.3 STUDIO_BOOKING_DETAIL (SRODTL)

Physical file SRODTL, input, externally described, keyed. For each 'W' header
the file is SETLL/READEd by the header's booking number (SRHNU#); detail lines
are read in sequence. Any detail line whose invoice number (SRDINV) is
non-zero marks the booking as already billed. As staged, that detection sets
a flag whose only effect was the now-commented-out rejection (the 23
September 2013 change): the flag has no visible effect as coded. Definition
Not found.

### 3.4 CANCEL_REQUEST (no physical file -- logical parameter set)

The accepted entry handed to the cancellation detail program SPM084, in call
order: the user's internal number (5 0, from the access check) and the payer
number (8 0). The detail program may return a value the screen program tests
('KA' ends the module; any other value clears the payer fields and
re-displays). SPM084 is not staged: what it shows and writes -- including
where the retired billed-booking check now lives -- is Unable to determine
from source code.

### 3.5 MENU_CONTROL (MENUCTL)

Control file CHAINed once at start on the literal key 1 (miss indicator 99
never tested; the F-spec declares the file without a key specification and
the staged definition has no key field). Same-named fields merge into the
display file: CTLCTR (40A) fills the row-1 control line and CTLSCR (78A)
fills the row-21 line. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.6 SYSTEM_DATE_RECORD (INVDAT)

Physical file INVDAT, input, externally described (UC), opened, CHAINed on
the literal key 1 (miss indicator 99 never tested) and closed at start. No
field of the record is consumed by the staged program (a dead read). Not a
gate. Definition Not found.

### 3.7 USER (no file access in this program)

The signed-in user is resolved by the controller's access check (SGM580),
which returns the internal user number (&INNBR, 5 0) passed as the screen
program's entry parameter. The screen program itself performs no user-file
lookup; the internal number is handed to the detail program on accept as the
first parameter of CANCEL_REQUEST. SGM580 is staged in _SUBPROGRAMS; its own
file accesses are outside this module's scope.

## 4. Relationship Descriptions

- USER to CANCEL_REQUEST (one-to-zero-or-one): one request per accepted
  entry by the signed-in user; the request carries the user's internal number
  and the payer number.
- USER to ORG_PAYER (one-to-zero-or-many): the user may cancel bookings for
  any organization payer; the staged screen source performs no per-user
  restriction on the payer (see the Business Rules Wiki, Security section).
- ORG_PAYER to STUDIO_BOOKING_HEADER (one-to-zero-or-many): a payer holds the
  studio booking headers; the eligibility scan walks them by the payer number.
- STUDIO_BOOKING_HEADER to STUDIO_BOOKING_DETAIL (one-to-zero-or-many): a
  booking header has its detail lines, walked by the booking number; a detail
  line's invoice number marks the booking as billed (detection only as
  staged).
- ORG_PAYER to CANCEL_REQUEST (one-to-zero-or-one): the accepted entry
  resolves the payer (existence check) and carries its number to the detail
  program.
- MENU_CONTROL to CANCEL_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.
- SYSTEM_DATE_RECORD to CANCEL_REQUEST (one-to-zero-or-one): the date record
  is read once at start of every run (not a gate, no field consumed).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs, SETLLs and READs; no UPDATE, INSERT or DELETE appears anywhere in
  the staged source. The cancellation itself is performed by SPM084 (not
  staged).
- The eligibility decision is derived, not stored: on every keypress the
  program re-walks the payer's booking headers (status 'W') and their detail
  lines (invoice number), so the screen always reflects the current file
  state at the moment of accept.
- The handoff is deliberately thin: only the internal user number and the
  payer number cross the program boundary; the detail program re-reads
  everything else (Unable to determine from source code -- SPM084 not staged).
- The retired billed-booking rejection (23 September 2013) left the
  invoice-number detection in place at this screen but removed its effect;
  the check is expected to live in SPM084.
- The menu control and system date record reads are not gates: both miss
  indicators are never tested, so a miss in either file does not stop the
  run.

## 6. Known Gaps and Migration Notes

- File definitions SPMPAX, SROHDRL1 and SRODTL are not staged: field lists
  beyond the names referenced by this program (SPXNAM, SPXAR#, SRHSTS,
  SRHNU#, SRDINV) and the full key structures are Unable to determine from
  source code; the business meaning of the booking status code 'W' is Unable
  to determine from source code.
- SPM084 (the cancellation detail screen) and SPM064 (the payer search) are
  not staged: the cancellation itself and the payer search cannot be
  documented; in particular, where the billed-booking check now lives after
  the 23 September 2013 change is Unable to determine from source code.
- The INVDAT definition is not staged; its record content is unknown and no
  field is consumed by this program.
- Migration to a relational schema would model ORG_PAYER as a payer table
  (payer number, payer type, name, linked customer number),
  STUDIO_BOOKING_HEADER as a booking table keyed by payer, and
  STUDIO_BOOKING_DETAIL as a line table keyed by the booking number; the
  eligibility scan becomes a join on payer number and status.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking); Business View v2 standard |

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Payer number present | PAYNUM = 0 on Enter, Cmd07, or after Cmd02 | ERR,1 "Payer Number cannot be blank !" -- indicator 21 set (payer field highlighted + cursor), GOTO START |
| V-002 | Payer exists in Organization Payer master | CHAIN SPMPAX (key PAYNUM + STYPE='0') not found | PAYNAM blanked; ERR,2 "Payer Number not exist, please check !" -- indicator 21 set, GOTO START |
| V-003 | Cancellable booking exists | No SROHDRL1 booking header with status 'W' for the payer | ERR,3 "Payer has no BOOKING to cancel, please check !" -- indicator 21 set, GOTO START |
| V-004 | Booking not yet billed (retired at this screen) | A SRODTL detail line of the status-'W' booking carries a non-zero invoice number | As staged: nothing -- the ERR,4 rejection ("Studio Booking Batch already process, CANCEL not allow !") is commented out (23 Sept 2013 change) and the handoff proceeds; the check is expected to live in SPM084: Unable to determine from source code |
| V-005 | Payer search call returns normally | SPM064 call errors (transfer indicator 80) | Transfer to label 80, which is not defined in the staged source. Unable to determine from source code. |

All validations run in the screen program on every screen pass after the screen display
(they are not gated on the accept key); a failure loads the message onto the red error
line (row 20), locks the payer field (reverse video with the cursor), and re-displays the
screen. Accept (Cmd07) takes effect only after a pass in which every check succeeds.
Cmd01 (Return) is handled before the validations.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Organization Payer | Payer (paying organization) record used for validation and display | PAYNUM, STYPE, SPXAR#, SPXNAM | SPMPAX | Lookup only (read); never written |
| Studio Booking Header | One record per organization studio booking | PAYNUM (scan key), SRHNU#, SRHSTS | SROHDRL1 | Eligibility scan only (read); never written |
| Studio Booking Detail | Detail lines of a booking; the invoice number marks a billed booking | SRHNU#, SRDINV | SRODTL | Billed-booking detection only (read); never written |
| Cancellation Request | The accepted entry handed to SPM084: the internal user number and the payer number | INNUMB, PAYNUM | (logical parameter set) | SPM084 call |
| Cancel Entry Screen | The SCRN1 display record of this module | PAYNUM (input), PAYNAM, ECUS# (output), SCDATE, ERROR | SPM083FM | Display and error handling only |
| School User | Authenticated user of this module | internal number (INNUMB), access level | via SGM580 | Auth gate; internal number forwarded to SPM084 |
| System Control | Screen header and footer text | CTLCTR, CTLSCR | MENUCTL | Read once at startup |
| System Date Record | Current-date record read once at startup | (no field consumed) | INVDAT | Dead read (open/chain/close); the displayed date comes from DAT508 |

---

## 12. Database Analysis

### 12.1 SPMPAX -- Organization Payer Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payer Number | (key part 1, matched against screen field PAYNUM) | Numeric, up to 8 digits | PK1 (used) | User entry or payer-search result; file definition not staged |
| Type Code | STYPE | Character 1 | PK2 (used) | SPM083 always supplies '0' (organization payers); meaning of the code values: Unable to determine from source code |
| Account Reference | SPXAR# | Numeric 9,0 | -- | Copied to screen field ECUS# (row 9) -- the organization customer number |
| Payer Name | SPXNAM | Character 40 | -- | Copied to screen field PAYNAM (row 8) |

Full field list, key structure, and library: Unable to determine from source code (file
definition not staged).

### 12.2 SROHDRL1 -- Studio Booking Header File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payer Number | (scan key, matched against PAYNUM) | Numeric | SETLL/READE key (used) | The payer whose bookings are being cancelled |
| Booking Number | SRHNU# | Numeric | -- | Key of the detail scan |
| Booking Status | SRHSTS | Character 1 | -- | Only status 'W' is cancellable at this screen; business meaning of 'W': Unable to determine from source code |

File definition not staged: Unable to determine from source code beyond the fields this
program references.

### 12.3 SRODTL -- Studio Booking Detail File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Booking Number | (scan key, matched against SRHNU#) | Numeric | SETLL/READE key (used) | Links the detail line to its booking header |
| Invoice Number | SRDINV | Numeric | -- | Non-zero marks the booking as already billed (detection only as staged) |

File definition not staged: Unable to determine from source code beyond the fields this
program references.

### 12.4 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | -- | Displayed row 1, col 18 (reverse image) |
| Screen Title | CTLSCR | Character 78 | -- | Displayed row 21, col 3 |

Chained on key 1 at program start (miss on indicator 99, not acted on). Read-only.
Available (CTLSRC, staged in 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

### 12.5 INVDAT -- System Date Record File

Opened, chained (key 1, miss on indicator 99, not acted on), and closed at program start.
No field of the record is consumed by the staged program (a dead read); the displayed date
comes from DAT508, which reads the same record internally. Not found (definition not
staged with this module). Cross-reference: a staged copy of the INVDAT definition exists
under a sibling module folder (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf);
its availability elsewhere does not change this module's dead-read behaviour.

### 12.6 ERD Diagram

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Description: Cancel Organization Studio Booking entity structure and usage relationships
> (business-term entity names). The full ERD document, including this diagram, is embedded
> in Section 9A.

```mermaid
erDiagram
    SCHOOL_USER ||--o| CANCEL_REQUEST : "one request per accepted entry"
    ORG_PAYER ||--o| CANCEL_REQUEST : "the payer number and name resolve the request"
    ORG_PAYER ||--o{ STUDIO_BOOKING_HEADER : "a payer holds the studio booking headers"
    STUDIO_BOOKING_HEADER ||--o{ STUDIO_BOOKING_DETAIL : "a booking header has its detail lines"
    MENU_CONTROL ||--o| CANCEL_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| CANCEL_REQUEST : "date record read once at start, not a gate"

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, first key part, chained as the payer number"
        char PAYER_TYPE_PK "1 0, second key part, fixed 0 for organization payers"
        string PAYER_NAME "shown beside the payer field"
        numeric ORG_CUSTOMER_NO "the organization customer number, shown under the payer field"
    }

    STUDIO_BOOKING_HEADER {
        numeric PAYER_NO_PK "chained as the scan key"
        numeric BOOKING_NO "the booking number; key of the detail scan"
        char BOOKING_STATUS "only the W status is cancellable at this screen"
    }

    STUDIO_BOOKING_DETAIL {
        numeric BOOKING_NO_PK "read by the booking number of the header"
        numeric INVOICE_NO "non-zero marks a billed booking, detection only as staged"
    }

    CANCEL_REQUEST {
        numeric INTERNAL_USER_NO "from the access check SGM580"
        numeric PAYER_NO "the payer being cancelled"
    }

    MENU_CONTROL {
        string CONTROL_LINE "fills the screen control line"
        string SCREEN_NAME "fills the screen legend line"
    }

    SYSTEM_DATE_RECORD {
        string CONTENT "definition not staged, no field consumed"
    }

    SCHOOL_USER {
        numeric INTERNAL_USER_NO "entry parameter from the controller"
    }
```

---

## 13. Data Flow

### 13.1 Cancel Organization Studio Booking Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i user profile | SGM580 auth check (MINLVL=1, PRGNM='SPM083') | Authenticated internal number (&INNBR); go/no-go |
| Mainline | INNUMB | CHAIN MENUCTL; OPEN/CHAIN/CLOSE INVDAT; CALL DAT508; TIME; CALL DAT507; STYPE='0'; KLIST (PAYNUM + STYPE) | CTLCTR, CTLSCR, SCDATE, TTIME (unused by screen), CURDTE (unused), payer key |
| SCRN1 display | (none) | EXFMT SCRN1; clear error line; reset indicator 21 bit pattern | Screen with date, time area, payer entry |
| Payer search (Cmd02) | (none initially) | CALL SPM064; CHAIN SPMPAX | PAYNUM filled from search result; PAYNAM/ECUS# refreshed on hit |
| Payer validation | PAYNUM | Zero check; CHAIN SPMPAX (PAYNUM + '0') | ERR,1 or ERR,2, or PAYNAM + ECUS# loaded |
| Booking scan | PAYNUM | SETLL/READE SROHDRL1 by payer; per status-'W' header: SETLL/READE SRODTL by booking number; invoice-number check | GOTREC/GOTINV flags; ERR,3 when no cancellable booking; billed detection (no rejection as staged) |
| Cancellation handoff (Cmd07) | INNUMB, PAYNUM | CALL SPM084 | Cancellation session for the payer (Unable to determine from source code -- not staged) |
| Post-cancellation return | KEY3 (return key code) | If 'KA': exit; else clear PAYNUM/PAYNAM/ECUS# | Reinitialised SCRN1 |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Cancel Organization Studio Booking Entry (SPM083FM, record format: SCRN1)

**Screen identifier:** 'SPM083' (column 2, row 1, WHITE)
**Title:** ' Cancel Organization StudioBook-ing ' (row 2, columns 18 ff., Reverse Image, WHITE; literal split across two DDS lines: 'Cancel Organization StudioBook-' + 'ing ')
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 2 | 'SPM083' | Literal | WHITE |
| 1 | 18 | CTLCTR (40A) | Output | System name centred, Reverse Image, WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date with century, EDTWRD('  /  /    '), YELLOW, highlight |
| 2 | 18 | ' Cancel Organization StudioBook-ing ' | Literal | Reverse Image, WHITE |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | YELLOW, highlight -- NEVER written by the program: the TIME statement stores into program field TTIME, which no screen field shows; the area always displays blank |
| 8 | 8 | 'Payer Number.:' | Literal | WHITE |
| 8 | 23 | PAYNUM (8Y,0) | Input (B) | EDTCDE(Z), YELLOW; on indicator 21: DSPATR(RI) + DSPATR(PC) |
| 8 | 32 | PAYNAM (40A) | Output | Payer name, PINK |
| 9 | 32 | ECUS# (9Y,0) | Output | Organization customer number, EDTCDE(Z); no on-screen label |
| 20 | 9 | ERROR (60A) | Output | Error message, HIGHLIGHT + RED |
| 21 | 3 | CTLSCR (78A) | Output | Screen footer from MENUCTL, WHITE |
| 22 | 3 | 'Cmd 01 = Return' | Literal | WHITE |
| 22 | 30 | 'Cmd 02 = Payer Search' | Literal | WHITE |
| 22 | 66 | 'Cmd 07 = Accept' | Literal | RED |

Note: the DSPF declares MSGLOC(24) and CHGINPDFT(CS); the program-written error text is
output on row 20 via the ERROR field. ROLLUP(88)/ROLLDOWN(89) and KEEP/BLINK are declared
on the format, but the program performs no roll navigation on SCRN1.

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit program (KEY3 = 'KA', GOTO END) |
| CF02 | KB | Payer search (CALL SPM064), then payer validation |
| CF07 | KG | Accept -- hand payer to SPM084 (after validation passes) |
| ROLLUP | *IN88 | Declared in DDS ('roll up'); no program handling (note: indicator 88 doubles as the SPMPAX chain result indicator -- see 23.2) |
| ROLLDOWN | *IN89 | Declared in DDS ('roll backward'); no program handling |

The staged display file does not carry the option that ties the CF01/CF02/CF07 command
fields to the program's return-key indicators; how Cmd01/Cmd02/Cmd07 set indicators
KA/KB/KG is Unable to determine from source code (the production display file may differ
from the staged copy).

#### SCRN1 Indicators Used by the Program

| Indicator | Meaning |
|---|---|
| *IN21 | Payer field error flag -- DSPATR(RI) + DSPATR(PC) on PAYNUM; SETON 21 on validation errors; re-initialised at START by MOVEA '0000000' *IN,21 |
| *IN86 | SPMPAX chain result after Cmd02 search -- hit path refreshes the display fields; miss path takes no corrective action |
| *IN88 | SPMPAX chain result on the main validation -- hit fills display fields; miss raises error 02 |
| *IN92 | SRODTL detail READE result (detail scan loop) |
| *IN93 | SROHDRL1 header READE result (booking scan loop) |
| *IN99 | MENUCTL/INVDAT chain miss -- declared, not acted on |
| *IN60 | TIME resulting indicator; also the E-spec message transfer indicator -- label 60 not defined, transfer path inert |
| *IN15 | E-spec message indicator -- never SETON anywhere in the staged source; the formal message-display path is dormant (errors are shown via the plain ERROR output field) |
| *IN80 | CALL error transfer indicator (DAT507 and SPM064) -- label 80 not defined in the staged source |
| *INLR | Program reset (END tag) |

---

## 15. Reports

None. This module produces no reports and submits no batch jobs. The display file carries
a PRINT file-level keyword, but no output specification in the staged source references
it, and there is no PRTF dependency.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SGM580 | SPM083CL | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'SPM083', &CANCOD, &STRNUM, &SPELVL | School User authentication gate | Available (CTLSRC; staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| SPM064 | SPM083 (Cmd02) | PAYNUM (in/out), error transfer on 80 | Payer search screen; returns the selected payer number | Not found (source not staged) |
| SPM084 | SPM083 (Cmd07) | INNUMB (5,0), PAYNUM (8,0) | Cancellation detail screen -- where the cancellation itself is performed | Not found (source not staged) |
| DAT508 | SPM083 (mainline) | SCDATE (out) | Current date with century (day-month-year) for the screen header | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT507 | SPM083 (mainline) | SCDATE (to INDATE, 80), 'DMY' (to INFORM, 3), 'YMD' (to OTFORM, 3), OTDATE (out, 80), error on 80 | Date format conversion; result (CURDTE) unused | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DATCHG | DAT508 (indirect) | date + format codes | Date conversion sub-utility | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT505 | DAT508 (indirect) | century, date, 0 | Builds the 8-digit screen date | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SPM083FM | SPM083 | Main display file (single record format SCRN1) |
| (SPM064 display file) | SPM064 | Payer search screen -- Not found (source not staged) |
| (SPM084 display file) | SPM084 | Cancellation detail screen -- Not found (source not staged) |

---

## 17. Error Handling

| ID | Error Message (verbatim) | Condition | Display Mechanism |
|---|---|---|---|
| ERR,1 | "Payer Number cannot be blank !" | PAYNUM = 0 on Enter, Cmd07, or after Cmd02 search | Text copied to ERROR field (row 20, red highlight); indicator 21 set (PAYNUM reverse image + cursor); GOTO START |
| ERR,2 | "Payer Number not exist, please check !" | SPMPAX chain miss (key PAYNUM + STYPE='0') on the main validation | PAYNAM blanked; text copied to ERROR field; indicator 21 set; GOTO START |
| ERR,3 | "Payer has no BOOKING to cancel, please check !" | No SROHDRL1 booking header with status 'W' for the payer | Text copied to ERROR field; indicator 21 set; GOTO START |
| ERR,4 | "Studio Booking Batch already process, CANCEL not allow !" | Would fire when a billed booking is found -- but the rejection code is COMMENTED OUT (column-7 '*' lines 149-151, 23 Sept 2013 change) | -- (dormant message; defined in the table, never displayed by active code) |

Mechanism notes:

- The four messages live in a compile-time table (E-spec, format ERR, message list
  starting at ID 1, message indicator 15, transfer indicator 60).
- Errors are displayed by MOVEL of the message text into the plain ERROR output field
  plus SETON 21. The E-spec message indicator (15) is never SETON in the staged source,
  so the formal message-display path is dormant.
- The E-spec transfer indicator (60) and the CALL error-transfer indicators (80) point at
  labels 60 and 80, neither of which is defined in the staged source. The transfer paths
  are effectively inert (label 60) or undefined (label 80: behaviour if SPM064 or DAT507
  return an error -- Unable to determine from source code).
- The SPM064 call error transfer (80) is the only error path with undefined behaviour
  that could be triggered in normal use; it is tracked as validation rule V-005.
- The controller has no MONMSG: a failed access check ends the run silently; an abnormal
  end of SPM083 is not caught.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth check in SPM083CL (PARM 'SCH', MINLVL=1, PRGNM='SPM083') | User must be a registered School User; PRGNM matches the module's own name (no cross-naming quirk) |
| Access level | &MINLVL = 1 hardcoded in SPM083CL | Cannot be changed without source code modification |
| Failure behaviour | &CANCOD *NE 'OK' -> GOTO END | Program ends silently, no message; the failure presentation is SGM580's own |
| In-screen authorisation | None | No per-school, per-payer or per-booking re-check in the staged screen source; access is otherwise enforced by the calling menu and IBM i object authority |
| Record locking | Not applicable | The module performs no writes |
| Downstream session | SPM084 runs inside the authenticated session and receives the internal user number | SPM084's own checks: Unable to determine from source code (not staged) |

---

## 19. Program Call Hierarchy

### Call Hierarchy Diagram

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`
> Description: SPM083 program call hierarchy from SPM083CL through to all callee programs.

```mermaid
flowchart TD
    R[SPM083CL controller] --> A[SGM580 school user auth]
    R --> P[SPM083 main program]
    P --> S1[SPM064 payer search -- Not found]
    P --> S2[SPM084 cancellation detail screen -- Not found]
    P --> S3[DAT508 current date utility]
    P --> S4[DAT507 date format utility]
    S3 --> S5[DATCHG date conversion]
    S3 --> S6[DAT505 date builder]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SPM083CL | SGM580 | School User authentication | Program entry |
| SPM083CL | SPM083 | Main program | After auth success |
| SPM083 | DAT508 | Current date with century | Mainline startup |
| SPM083 | DAT507 | Date format conversion (result unused) | Mainline startup |
| SPM083 | SPM064 | Payer search screen | Cmd02 on SCRN1 |
| SPM083 | SPM084 | Cancellation detail screen | Cmd07 on SCRN1 after validation |
| DAT508 | DATCHG | Date conversion | Inside DAT508 (two call sites) |
| DAT508 | DAT505 | 8-digit date build | Inside DAT508 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`
> Description: SPM083 component dependency graph showing all programs, files, and utilities.

```mermaid
flowchart TD
    M[Music School Administration menu option S704] --> C[SPM083CL controller]
    C --> A[SGM580 school user auth]
    C --> P[SPM083 main program]
    P --> F[SPM083FM display file SCRN1]
    P --> U1[SPM064 payer search -- Not found]
    P --> U2[SPM084 cancellation detail screen -- Not found]
    P --> D1[DAT508 current date utility]
    P --> D2[DAT507 date format utility]
    P --> G1[SPMPAX organization payer master -- definition Not found]
    P --> G2[SROHDRL1 studio booking header -- definition Not found]
    P --> G3[SRODTL studio booking detail -- definition Not found]
    P --> G4[MENUCTL system control file]
    P --> G5[INVDAT system date file]
    D1 --> D3[DATCHG]
    D1 --> D4[DAT505]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SPM083CL | CLP | Controller (auth + launch) | Available (staged) |
| SPM083 | RPG OPM | Main program | Available (staged) |
| SPM083FM | DSPF | Display file (SCRN1) | Available (staged) |
| SGM580 | Program | Auth gate | Available (CTLSRC; staged _SUBPROGRAMS) |
| SPM064 | Program | Payer search | Not found |
| SPM084 | Program | Cancellation detail screen | Not found |
| DAT508 | RPG | Current date utility | Available (staged _SUBPROGRAMS) |
| DAT507 | RPG | Date format utility | Available (staged _SUBPROGRAMS) |
| DATCHG | RPG | Date conversion (via DAT508) | Available (staged _SUBPROGRAMS) |
| DAT505 | RPG | Date builder (via DAT508) | Available (staged _SUBPROGRAMS) |
| SPMPAX | PF | Organization Payer master | Not found (definition not staged; runtime use confirmed) |
| SROHDRL1 | PF | Studio booking header | Not found (definition not staged; runtime use confirmed) |
| SRODTL | PF | Studio booking detail | Not found (definition not staged; runtime use confirmed) |
| MENUCTL | PF | System Control | Available (CTLSRC, staged) |
| INVDAT | PF | System Date record | Not found (definition not staged with this module; sibling staged copy cross-referenced in 12.5) |

---

## 21. Logical Architecture

SPM083CL/SPM083 follows the standard two-tier architecture common to the Yamaha Music
(Asia) system:

**Tier 1 -- Controller (CLP):** SPM083CL handles authentication (SGM580) and program
invocation only. No business logic lives in the CLP. No batch jobs are submitted.

**Tier 2 -- Screen Program (OPM RPG):** SPM083 contains all screen logic, the payer
validation rules, the cancellable-booking scan, file lookups, and sub-program calls. It
is a linear OPM mainline with tags (START, OUTHDR, OUTDTL, NXTSCR, END) plus loop tags
(NXTHDR, NXTDTL) and no subroutines. All processing is read-only.

**Supporting Programs:** SPM064 (payer search, Cmd02) and SPM084 (cancellation detail
screen, Cmd07) are called dynamically; neither is staged. The cancellation itself is
performed entirely by SPM084.

**Shared Utilities:** DAT508 and DAT507 are shared date utilities called dynamically at
startup; SGM580 is the shared authority gate.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5.2 | Main process flow |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams\fig4_erd.jpg` | 12.6 and 9A | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 188 (ground truth) |
| Column-7 comment lines | 61 |
| Column-7 deletion lines | 0 |
| Subroutines | 0 (tags START, OUTHDR, OUTDTL, NXTSCR, END; loop tags NXTHDR, NXTDTL) |
| External program calls | 4 (DAT508, DAT507, SPM064, SPM084) |
| Files accessed at runtime | 6 (SPM083FM, MENUCTL, INVDAT, SPMPAX, SROHDRL1, SRODTL) |
| Indicators used | KA, KB, KG, *IN21, *IN86, *IN88, *IN92, *IN93, *IN99, *IN60, *IN15 (dormant), *IN80, *INLR |
| Error messages defined | 4 (01-04); 01-03 referenced, 04 dormant (rejection commented out) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Family twin (copy/paste) | SPM083 shares the payer-validation idiom (KB search block, payer presence/existence block, dead ELSE arm) with siblings SPM068 (S702), SPM073 (S701) and SPM077 (S703); it adds the studio-booking eligibility scan (SROHDRL1/SRODTL, ERR,3) that the siblings do not have, and its own cancellation handoff target (SPM084). |
| Retired billed-booking rejection (23 Sept 2013) | The ERR,4 rejection block (MOVEL ERR,4 / SETON 21 / GOTO START) is column-7 commented out at lines 149-151; the header modification note states the validation is moved to SPM084 ("Take away validation on records in SRODTL where records with INVOICE# exist. Validation will be added in SPM084, the next screen"). The invoice-number detection remains and still sets the GOTREC/GOTINV flags, but as coded the flags have no visible effect on the billed path. Message 04 remains defined but is never displayed. |
| Result-indicator branch polarity | The staged source guards the populate branches with N-prefixed indicators (N86/N88 after CHAIN, N92/N93 after READE) and the rejection branches with the bare indicator. Under standard RPG semantics (a CHAIN/READE result indicator is turned ON when a record IS found), the guards would place the populate and rejection branches opposite to the message text; the message texts, the header comments and the sibling-set documentation read the populate branch as the hit path. Which reading the live compiler applies cannot be proven from the staged copy: Unable to determine from source code. SPM068 and SPM077 share the identical pattern; this batch's sibling sets document it both ways. |
| Dead code -- unreachable ELSE arm | The ELSE arm of the payer-existence check (PAYNUM = 0 -> ERR,1) can never be reached: the earlier payer-zero check already leaves the pass. Harmless but dead. |
| Dead code -- unreachable 'TA' branch | After SPM084 returns, KEY3 = 'KA' exits and the ELSE arm clears the fields and re-displays; both outcomes leave the block, so the following KEY3 = 'TA' test (lines 172-175) is never reached. |
| Dead code -- date computation | CALL DAT507 converts SCDATE (DMY) to YMD into OTDATE, which is zero-filled into CURDTE (error on 80). CURDTE is never read afterwards. |
| Dead code -- system-date read | OPEN/CHAIN/CLOSE of INVDAT at startup; no subsequent statement uses the read values (the screen date comes from DAT508, which reads INVDAT internally). |
| Time area never filled | The TIME statement stores into program field TTIME; the display file's TIME field (row 2, col 71) is a different name and is never written -- the "Time:" area always displays blank. |
| Indicator 88 double duty | The display file declares ROLLUP(88) (roll-up key indicator) while the program uses *IN88 as the SPMPAX chain result indicator; *IN89 (ROLLDOWN) is unused by the program. |
| Command-key wiring not visible | The staged DSPF does not carry the option that ties CF01/CF02/CF07 to the program's KA/KB/KG key indicators; how the command keys set those indicators is Unable to determine from source code (the production display file may differ from the staged copy). |
| Stale display-file reference | SPM083FM declares REF(*LIBL/INVMST) at file level; no field uses REF-qualified inheritance, so it has no runtime effect. |
| Dormant E-spec message path | The E-spec declares message indicator 15 and transfer indicator 60, but indicator 15 is never SETON and label 60 is not defined. Errors are actually displayed by copying ERR text into the plain ERROR output field. |
| Undefined CALL error transfer | The SPM064, DAT507 calls and the Z-ADD/MOVE operations transfer on error to indicator/label 80, which has no TAG in the staged source. Behaviour on those errors: Unable to determine from source code. |
| Unused CLP variables | &FLAG, &INCNTR, &NAME, &CMD, &STRNUM, &SPELVL and &USRLVL are declared in SPM083CL but not otherwise used; the "Business Table" comment block near END contains no operation. |
| Non-ASCII staging bytes | The sequence-number area (columns 1-6) of the staged RPG carries house change markers stored as invalid high bytes (column 2 on 13 lines, column 5 on 16 lines; 29 lines total, all inside columns 1-6). Staging artifact; the logic was verified from column 7 onward (188 lines, 61 comment lines, 0 commented-out deletion lines). |
| No D-spec section staged | The staged member contains no D-specs: standalone field definitions (TTIME, CURDTE, OTDATE, GOTREC, GOTINV, KEY3, STYPE, INNUMB and the DAT507 parameter fields) are not staged; types and lengths are inferred from PARM specifications (INNUMB 5,0), message-table usage and screen-field definitions. |
| MOVEL STYPE with trailing indicator | The statement fixing the payer type code to '0' carries a trailing indicator (1). Because the staged copy is column-reflowed, it cannot be determined from source code whether this is a resulting indicator or an execute-if-ON condition; live behaviour (lookups using type code '0') is consistent with unconditional setting. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SPM064 | Payer search program (Cmd02). Not staged -- layout, search criteria, and files used are unknown. |
| SPM084 | Cancellation detail screen (Cmd07). Not staged -- the core cancellation behaviour of this transaction, including where the retired billed-booking check now lives, is undocumented in this project. |
| SPMPAX | Organization Payer physical file definition not staged; full field list and key structure unknown (fields SPXAR#, SPXNAM confirmed used). |
| SROHDRL1 | Studio booking header file definition not staged; full field list and key structure unknown (fields SRHNU#, SRHSTS confirmed used). |
| SRODTL | Studio booking detail file definition not staged; full field list and key structure unknown (field SRDINV confirmed used). |
| INVDAT | Definition not staged with this module (sibling staged copy cross-referenced in 12.5); no field is consumed by this program in any case. |
| Booking status code 'W' | Business meaning of the fixed status test in the booking scan: Unable to determine from source code. |
| D-spec field definitions | Standalone program field definitions are not present in the staged RPG member (see 2.2). |
| Command-key indicator mapping | The staged DSPF does not show how CF01/CF02/CF07 set KA/KB/KG: Unable to determine from source code. |

### 23.4 Commented-out / removed code

- Column-7 deletion lines: 0 (ground truth) -- no '-' deletion lines in SPM083.RPG.
- Column-7 comment (lines 149-151): the retired billed-booking rejection -- "MOVEL ERR,4
  ERROR", "SETON 21", "GOTO START" -- commented out by the 23 Sept 2013 change; the
  message text (ERR,4) remains in the message table but no active code displays it.
- Column-7 comment (line 84): "SURNAM ANDEQ*BLANK" inside the payer-zero check --
  references a removed blank check on a surname field that no longer exists in this
  program.
- The display file's commented header mentions a second record format (SCRN2) that does
  not exist in the staged DDS.
- The controller's "Business Table" comment block contains no commented-out operation --
  it is an empty family-template heading.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SPMPAX | Unknown (not staged) | PF | Organization Payer master (lookup only) | Not found (definition not staged; runtime use confirmed by SPM083) |
| SROHDRL1 | Unknown (not staged) | PF | Studio booking header (eligibility scan) | Not found (definition not staged; runtime use confirmed by SPM083) |
| SRODTL | Unknown (not staged) | PF | Studio booking detail (billed-booking detection) | Not found (definition not staged; runtime use confirmed by SPM083) |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header/footer) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| INVDAT | Unknown (not staged) | PF | System Date record (read at startup, unused) | Not found (definition not staged with this module; sibling staged copy cross-referenced in 12.5) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SPM083CL | BIBASSRC/SCSRC | CLP | Controller | Available (staged) |
| SPM083 | BIBASSRC/SCSRC | RPG OPM | Main program | Available (staged) |
| SGM580 | BIBASSRC/CTLSRC | Program | School User auth gate | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SPM064 | Unknown | Program | Payer search (Cmd02) | Not found |
| SPM084 | Unknown | Program | Cancellation detail screen (Cmd07) | Not found |
| DAT508 | BIBASSRC/CTLSRC | RPG | Current date with century | Available (staged _SUBPROGRAMS) |
| DAT507 | BIBASSRC/CTLSRC | RPG | Date format conversion | Available (staged _SUBPROGRAMS) |
| DATCHG | BIBASSRC/CTLSRC or MMSRC | RPG | Date conversion (via DAT508) | Available (staged _SUBPROGRAMS) |
| DAT505 | BIBASSRC/CTLSRC | RPG | Date builder (via DAT508) | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SPM083FM | BIBASSRC/SCSRC | SPM083 | Available (staged) |
| (SPM064 display file) | Unknown | SPM064 | Not found |
| (SPM084 display file) | Unknown | SPM084 | Not found |

### A.4 Printer Files

None -- this module produces no reports and submits no batch jobs.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 1 (MENUCTL) | 4 (SPMPAX, SROHDRL1, SRODTL, INVDAT) | 5 |
| Programs | 7 | 2 (SPM064, SPM084) | 9 |
| Display Files | 1 | 2 (SPM064, SPM084 display files) | 3 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Staged Path | Notes |
|---|---|---|---|---|
| SPM083CL | CLP | 31 | 01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking\SPM083CL.CLP | Controller; full text in staged source folder |
| SPM083 | RPG OPM | 188 | 01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking\SPM083.RPG | Main program; 61 col-7 comment lines, 0 col-7 deletion lines; header: TEECH, 14 July 2011; modified 23 Sept 2013 (billed-booking validation moved to SPM084); full text in staged source folder |
| SPM083FM | DDS DSPF | 57 | 01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking\SPM083FM.DSPF | 1 record format (SCRN1); last modified 2013-09-23 TEECH; full text in staged source folder |

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation (Business View v2) from local staged source files in 01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking\; Business Rules Wiki embedded as Section 8, User Stories as Section 9, ERD as Section 9A |

---

## Appendix D: Program Call Matrix

### D.1 SPM083CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL (1), &INNBR, &USRLVL, &PRGNM ('SPM083'), &CANCOD, &STRNUM, &SPELVL | School User authentication |
| 2 | SPM083 | &INNBR | Main program |

### D.2 SPM083 (4 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DAT508 | SCDATE (out) | Current date with century for the screen header |
| Mainline | DAT507 | SCDATE (to INDATE, 80), 'DMY' (to INFORM, 3), 'YMD' (to OTFORM, 3), OTDATE (out, 80), error 80 | Date format conversion (result CURDTE unused) |
| KB (Cmd02) | SPM064 | PAYNUM (in/out), error 80 | Payer search screen |
| NXTSCR (Cmd07) | SPM084 | INNUMB, PAYNUM | Cancellation detail screen |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 9 (SPM083CL, SPM083, SGM580, SPM064, SPM084, DAT508, DAT507, DATCHG, DAT505) |
| Programs available | 7 of 9 (SPM064 and SPM084 Not found) |
| Total database files | 5 (SPMPAX, SROHDRL1, SRODTL, MENUCTL, INVDAT) |
| Total display files | 1 staged (SPM083FM); 2 unknown (SPM064, SPM084) |
| Total printer files | 0 |
| Batch jobs submitted | 0 |

---

*End of SPM083 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SPM083CL_Cancel_Organization_Studio_Booking\*
*Document standard: Business View v2 | December 2026*
