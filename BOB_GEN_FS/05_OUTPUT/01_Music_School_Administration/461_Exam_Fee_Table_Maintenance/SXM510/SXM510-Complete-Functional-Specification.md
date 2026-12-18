# SXM510 -- Exam Fee Table Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S461 -- Exam Fee Table Maintenance
> **Program:** SXM510 (main), SXM510CL (controller), SXM510FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\

---

## Diagram Files

| Figure | File | Status | Mermaid source in this document |
|---|---|---|---|
| Fig 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| Fig 2 -- Component Graph | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| Fig 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| Fig 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Sections 9A.2 and 12.6 |

---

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

The Exam Fee Table Maintenance module maintains the Examination Fee Table -- the fee
charged for each examination, priced per **exam grade** with a **fee start date** (and an
optional end date), split into three components (exam fee, facility fee, miscellaneous
fee), with a GST treatment (Y = fee inclusive of GST, N = fee exclusive of GST, A = no
GST) and an optional exam period (YYYYMM) for exams that track results by period.

The module is a classic two-screen maintenance: a search screen (by exam grade code or via
the fee search popup) and a maintenance screen with add / update / copy / delete
capabilities, full validation (grade existence, date validity, GST flag, amount
relationships, period overlaps), computed GST display figures, and a created/updated audit
trail stamped with the signed-on user number.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM510CL.CLP | CL controller -- SGM580 authority check, then CALL SXM510 PARM(user number) | 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\SXM510CL.CLP |
| SXM510.RPG | OPM RPG main program -- screens, validation, file I/O | 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\SXM510.RPG |
| SXM510FM.DSPF | Display file -- SCRN1 (search), SCRN2 (maintenance) | 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\SXM510FM.DSPF |

### 1.2 Scope

In scope: the fee table lifecycle (search, view, add, copy, update, delete), GST
computation and display, exam-period rules, clash prevention, print hand-off (SXM568CL),
authority check. Out of scope: the internals of the called search/print programs
(SXM516, SXM508, SXM568CL) and the utilities (DATE10, DAT507, DAT506, SGM525, GETGST);
the Examination Fee Table Listing print layout.

---

## 2. Program Overview

### 2.1 SXM510CL -- CL Controller

Declares variables (&FLAG, &INCNTR, &MINLVL=1, &NAME, &INNBR=0, &CMD, &STRNUM, &SPELVL,
&ASUSR, &PRGNM='SXM510', &USRLVL, &CANCOD). Retrieves the job user profile (RTVUSRPRF ->
&ASUSR), calls SGM580 with ('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM, &CANCOD,
&STRNUM, &SPELVL). If &CANCOD <> 'OK' the program ends. Otherwise CALL SXM510 PARM(&INNBR)
-- the user number resolved by SGM580 is the module's single parameter and is stamped on
every created/updated record.

### 2.2 SXM510 -- Exam Fee Table Maintenance (main RPG)

OPM RPG (no free-format; sequence-number area carries change tags 18016C/25026C/24070C/
19016C). One parameter (INNUMB, user number). File accesses: MENUCTL (IF), SGMEXE (IF,
keyed), SGMEXF (UF, keyed -- the maintained fee file, record format RSGMEXF), SGMGRD +
logical KRENAMEEXMGRD (IF), SCHUSR (IF), INVDAT (IF), OPTIONS (IF). Calls: DATE10, DAT507,
DAT506, SGM525, GETGST, SXM516, SXM508, SXM568CL. Subroutines: ASSVAL (load record for
display + gate indicators), RTRGST (fetch GST rate), INTVAL (zero the record buffer).
Main flow: START -> SCRN1 (search) -> TAG02 -> SCRN2 (maintenance) -> write/update/delete
-> back to START.

### 2.3 SXM510FM -- Display File

Two record formats. SCRN1 ('SXM510-1', "Maintain Examination Fee Table-"): exam grade code
input (SHRTNM, 8A), grade number/description outputs, fee start date input, error field,
function keys Cmd01/03/04/05/07/09. SCRN2 ('SXM510-2', header text "Maintain Examination
Grade Master" -- copy from the grade screen family, cosmetic): grade code/number/description,
fee start/end dates, exam period (YYYY/MM), GST rate and flag (help "( N=Not Inclusive,
Y=Inclusive,A=No-GST)"), the three amount inputs, three computed output amounts (Fee Excl.
GST / GST Amount / Total Exam Amount), audit-trail outputs (created/updated by/date/time),
error field, keys Cmd01/02/05/07/24. Commented-out fields: EXMAMT (examiner amount,
22016A***/18016A***), RECSTS/RECDSC (record status, 25026A***). ROLLUP(88)/ROLLLDOWN(89)
declared on the device.

---

## 3. Functional Specification

### 3.1 SXM510CL -- Launch and Authority

RTVUSRPRF -> SGM580 authority check (PRGNM 'SXM510'). On 'OK', CALL SXM510 with the user
number. No date overrides, no extra parameters.

### 3.2 SXM510 -- Initialisation

Zero the screen fields (grade number, fee start date, exam period), clear the add flag,
turn off the edit gates (33/34/35). CHAIN OPTIONS key 1 -> VCODE (2 chars, fallback blank).
CHAIN MENUCTL key 1. CALL DATE10 -> SCDATE (screen date with century). CALL DAT507 ->
WSYSD (system date YMD). WSYSYM = WSYSD / 100 (system month YYYYMM). EXSR RTRGST: CHAIN
INVDAT key 1 -> DATCUR/DATCEN, CALL GETGST(VCODE, ICENT, QDATE) -> IRATE/IVALID, GSTRA =
IRATE, GSTRAT = GSTRA. Open SCRN1.

### 3.3 SXM510 -- Search Screen (SCRN1)

Cmd01 ends the program. Cmd03 (fee search): CALL SXM516(INCDEX=EXGRNO, SYMD) -- on 0,
clear and redisplay; else WXEEDT = SYMD, EXSR ASSVAL, open SCRN2. Cmd04 (grade search):
CALL SXM508(SHRTNM) -- blank clears description/number; else chain SGMGRD to show
description and grade number (stays on SCRN1). Cmd05 (print): CALL SXM568CL, return to
SCRN1. Cmd09 (add): add flag 'A', gates 33/35 on, INTVAL zero buffer, clear all fields,
GSTRAT = GSTRA, open SCRN2. Roll keys 88/89 page through fee records (SETLL/READ or
READP/SETGT/READPS, converting the start date YMD -> DMY). Cmd07 (accept): validate grade
(01/12), exam flags (period-required -> indicator 13; GST-exempt -> GSTFLG 'A'/rate 0),
start date (02, SGM525 -> 07 on this path, indicator 25), no existing record at the key
(03, indicator 21); then EXSR ASSVAL and open SCRN2.

### 3.4 SXM510 -- Maintenance Screen (SCRN2)

Cmd01 returns to SCRN1 (gates off). Cmd02 re-runs the grade search (SXM508). Cmd05
(copy): add flag 'A', gates on, INTVAL, zero dates/period/audit, GSTRAT = GSTRA, redisplay.
Cmd24 (delete, gate indicator 34): CHAIN SGMEXF by FEEKEY; when found, DELETE; return to
SCRN1. Cmd07 (accept): full validation (sections 3.5/3.6), then update-or-write (section
3.7).

### 3.5 SXM510 -- Validation (Cmd07 on SCRN2)

Grade: blank -> 01/21; not in grade master -> 12/21; grade master -> exam master chain
sets indicator 13 (SXAPRF='Y') and may force GSTFLG='A'/rate 0 (SXAGST='N'). Start date:
zero -> 02/22; SGM525 invalid -> 04/22; convert DMY -> YMD (SXEEDT/WXEEDT), WXEEYM = /100.
Period (gated by indicator 13 and 33): zero -> 18/30; first-of-month SGM525 -> 19/30;
DAT506 year range -> fills ERROR/30; < system month -> 20/30; < start month -> 23/2230.
GST flag: blank or not Y/N/A -> 14/28; 'A' -> rate 0. Amounts: exam fee zero -> 08/24;
facility > exam fee -> 09/25; misc > exam fee -> 10/26. Totals: raw total = exam +
facility + misc; GST computed per flag ('N': add-on; 'Y': extract base; 'A': none) into
BGAMT/GAMT/TOTGST/TOTEXM display fields. End date (gate indicator 35): SGM525 -> 04/23;
< system date -> 13/23 (restored 18/1/2016); < start date -> 06/23. Add mode: existing
record at key -> 07/21. Clash scan (gates 33/35): SETLL/READE over the grade's records;
open ends = 99999999; self-record skipped in update; any overlap -> 21/212223.

### 3.6 SXM510 -- ASSVAL (Load Record for Display)

Zero gates 34/35 and indicator 13, zero display totals. CHAIN SGMEXF by FEEKEY (98): when
found, move amounts (examiner amount display commented out), GST flag, period into WXEEPR,
recompute totals/GST display figures, GSTRAT = GSTRA; set indicator 34 when SXEEDT >
WSYSD (delete allowed); set indicator 35 when SXENDT = 0 or (SXENDT > WSYSD and <> 0)
(end-date edit allowed). Convert dates YMD -> DMY for display (start -> FEESDT, end ->
ENDDTE). Resolve audit: CREID/UPDID = SXECID/SXEUID; CRENAM/UPDNAM via SCHUSR chains (88/
89, blank when missing); CREDTE/UPDDTE via DAT507. Then chain SGMGRD for grade description
/name and SGMEXE for indicator 13.

### 3.7 SXM510 -- Write / Update

Chain SGMEXF by FEEKEY (10). Found + not add mode -> UPDAT: SXMGNU, SXEEXM=FEEAMT,
SXEFAC=FACAMT, SXEMIS=MISAMT, SXEEXR=0, SXEGST=GSTFLG, SXEEDT/SXENDT converted DMY -> YMD,
SXEUDI=SXEUTI=system, SXEUID=SXEUDT=screen date, INNUMB. Not found -> WRIT: same moves
plus SXEEPR = WXEEPR when indicator 13 else 0, SXESTS='A', SXECDT/SXECTI/SXECID = screen
date/system time/INNUMB; then clear the screen fields and return to START.

---

## 4. Logical Application Structure

Single RPG program, two screens, three subroutines (ASSVAL, RTRGST, INTVAL), one ERR table
(23 messages). Control flow is a two-state loop: START (search screen) and TAG02
(maintenance screen), with GOTO routing between them. Indicators gate editability:
13 = period mandatory, 33 = add/edit gate, 34 = delete gate, 35 = end-date gate.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Controller checks authority (SGM580) and calls the program with the user number.
2. Startup: vendor code, screen text, screen date, system date/month, GST rate.
3. Search screen: pick a grade (Cmd04), pick a fee record (Cmd03), add a new record
   (Cmd09), print the listing (Cmd05), or accept the entered grade + start date (Cmd07).
4. Maintenance screen: view/enter grade, dates, period, amounts, GST flag; computed
   figures update from the amounts and rate.
5. Cmd07 validates everything; on success updates the existing record or writes a new one
   (status 'A', examiner amount 0, period only when required), stamps the audit trail, and
   (for adds) returns to the search screen.
6. Cmd24 deletes a future-effective record; Cmd01 returns to the search screen.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu launch] --> B{SGM580 authority OK}
    B -- no --> Z[End program]
    B -- yes --> C[Init vendor code, screen date, GST rate]
    C --> D[Search screen SCRN1]
    D --> E{Key chosen}
    E -- Cmd01 --> Z
    E -- Cmd03 fee search --> F{Record returned}
    F -- no --> D
    F -- yes --> G[Load record, maintenance screen SCRN2]
    E -- Cmd04 grade search --> H[Resolve grade code] --> D
    E -- Cmd05 print --> I[Call SXM568CL listing] --> D
    E -- Cmd09 add --> J[Clear record, add mode] --> G
    E -- Cmd07 accept --> K{Grade and start date valid}
    K -- no --> D
    K -- yes --> G
    G --> L{Key chosen}
    L -- Cmd01 --> D
    L -- Cmd02 grade search --> G
    L -- Cmd05 copy --> M[Clear into add mode] --> G
    L -- Cmd24 delete when future effective --> N[Delete record] --> D
    L -- Cmd07 accept --> O{Full validation passes}
    O -- no --> G
    O -- yes --> P{Record exists and not add mode}
    P -- yes --> Q[Update record in place] --> G
    P -- no --> R[Write new record status A] --> D
```

---

## 6. Decision Logic

### 6.1 Grade Validation

Grade code blank -> message 01, indicator 21. Code not in grade master -> message 12,
indicator 21. Found -> grade number + description resolved; exam master chain sets
indicator 13 (period required) and may force GSTFLG='A' with rate 0.

### 6.2 Date Validation

Start date zero -> 02/22. SGM525 invalid -> 04/22 (maintenance path) or 07/25 (search
screen Cmd07 path -- latent quirk, see 23.4). End date: SGM525 -> 04/23; earlier than the
system date -> 13/23; earlier than the record start -> 06/23.

### 6.3 Exam Period (Indicator 13 Gated)

Zero -> 18/30. Not YYYYMM (SGM525 on first-of-month) -> 19/30. DAT506 year-range failure
-> message text filled by DAT506, indicator 30. < system month -> 20/30. < fee start month
-> 23/2230.

### 6.4 GST Flag and Amounts

Flag blank or not Y/N/A -> 14/28. 'A' forces rate 0. Exam fee zero -> 08/24. Facility or
misc > exam fee -> 09/25 or 10/26. Examiner amount check removed (commented).

### 6.5 Uniqueness and Clash

Add mode: existing key -> 07/21. Clash scan over the grade's records (SETLL/READE): any
period overlap (open end = 99999999; self skipped) -> 21/212223.

### 6.6 Update vs Write

FEEKEY chain found and not add mode -> UPDAT; otherwise WRIT (add) with SXESTS='A' and
conditional SXEEPR.

---

## 7. State Transitions

| State | Entry | Exit | Notes |
|---|---|---|---|
| Search screen (SCRN1) | Startup, Cmd01/Cmd24/write-return | Cmd03/07/09 -> maintenance | Cmd04/05 stay on search |
| Maintenance, view mode | ASSVAL load, gates 33/35 off per data | Cmd01 -> search; Cmd07 when gates allow | Amounts/audit read-only by indicator logic |
| Maintenance, edit/add mode | Cmd09 or Cmd05 copy (gates 33/35 on) | Cmd07 success -> write/update; Cmd01 -> search | Validation on every Cmd07 |
| Delete offered | Indicator 34 on (start date > system date) | Cmd24 -> delete -> search | Past/current fees never deletable |

---

## 8. Business Rules

### BR-001: The Controller Performs an SGM580 Authority Check Before Launching the Program

SXM510CL retrieves the current user profile (RTVUSRPRF), then calls SGM580 with group
'SCH', the user name, MINLVL = 1, and PRGNM = 'SXM510'. If the returned cancel code
(&CANCOD) is not 'OK', the controller ends without calling SXM510. When authorised, the
controller passes the user number (&INNBR, DEC 5) returned by SGM580 as the program's only
parameter -- this user number is stored on every created/updated fee record.

Source: SXM510CL.CLP lines 4-29 (SGM580 call lines 21-22; abort line 23; CALL SXM510
PARM(&INNBR) line 29).

### BR-002: Menu Entry Opens the Search Screen With a Blank Grade and the Current GST Rate

The program initialises the exam grade number and fee start date to zero, the exam period
to zero, and the add flag to blank, then opens the search screen (SCRN1). Before the loop,
it retrieves: the vendor/context code VCODE from the OPTIONS file (chain key 1), the screen
date with century via DATE10, the system date in YMD form (WSYSD) via DAT507, the system
month (WSYSYM = WSYSD / 100), and the current GST rate via subroutine RTRGST (INVDAT chain
key 1 for the current date and century, then GETGST with VCODE).

Source: SXM510.RPG lines 56-101; RTRGST subroutine lines 1050-1071.

### BR-003: Cmd03 -- Examination Fee Search (SXM516) Loads an Existing Record

Cmd03 calls the fee search program SXM516, passing the exam grade number (INCDEX) and
receiving the fee start date (SYMD, YMD). When SXM516 returns grade number 0, the search
screen fields are cleared and the screen redisplays. Otherwise the grade number is placed
on the screen, the fee record is loaded by grade + start date (subroutine ASSVAL), and the
maintenance screen (SCRN2) opens in view mode.

Source: SXM510.RPG lines 106-136 (Cmd03 handler); SXM516 not staged -- its internal search
behaviour: Unable to determine from source code.

### BR-004: Cmd04 -- Examination Grade Code Search (SXM508) Fills the Grade Fields Only

Cmd04 calls the exam grade search program SXM508, passing the grade code field. When the
returned code is blank, the grade description and grade number are cleared. When found,
the grade is chained on the Exam Grade Master (SGMGRD via KRENAMEEXMGRD) by grade code and
the grade description (SXMGDS) and grade number (SXMGNU) are displayed. The screen does not
open the maintenance screen -- the user still presses Cmd07 to accept the search.

Source: SXM510.RPG lines 138-155 (Cmd04 handler); lines 267-269 (chain evidence).

### BR-005: Cmd05 -- Print Exam Fee Listing

Cmd05 calls SXM568CL (Examination Fee Table Listing print chain) and returns to the search
screen. The listing itself is produced by that program, not by SXM510.

Source: SXM510.RPG lines 157-162; staged folder 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing.

### BR-006: Cmd09 -- Add Clears the Screen and Switches to Add Mode

Cmd09 sets the add flag to 'A', turns on indicators 33 and 35 (edit-allowed gates), zeroes
the whole fee record buffer (subroutine INTVAL), clears every screen field (grade, dates,
amounts, audit trail, GST flag), and defaults the GST rate display from the rate retrieved
at startup (GSTRA). The screen then shows the blank maintenance screen (SCRN2) ready for a
new fee record.

Source: SXM510.RPG lines 165-208 (Cmd09 handler); INTVAL subroutine lines 1075-1093.

### BR-007: Cmd07 -- Accept on the Search Screen Validates Grade, Exam, and Start Date

On Cmd07 the program validates: (1) the grade code is not blank (else message 01 "Exam
Grade Code must not be blank !" and redisplay); (2) the grade code exists in the Exam Grade
Master (else message 12 "Exam Grade Code is not exist, please check !"); the exam master
(SGMEXE, chained by the grade's exam number) then drives two flags -- when the exam's
"period required" flag (SXAPRF) is 'Y' indicator 13 is set (exam period becomes mandatory
on the maintenance screen), and when the exam's GST flag (SXAGST) is 'N' the GST treatment
is forced to 'A' with rate 0; (3) the fee start date is not zero (else message 02 "Exam
Fee Start Date must not be blank !"); (4) the date passes the SGM525 date validity check
(else message 07 is raised with indicator 25 on this path -- see Technical Observations,
the sibling maintenance path uses message 04); (5) no fee record already exists for the
grade + start date key (else message 03 "Exam Fee Record not exist, please check !" is
raised with indicator 21 -- again flagged as a latent message-number quirk; the record found
means Cmd07 cannot proceed as an add). All validation failures return to the search screen.

Source: SXM510.RPG lines 257-343 (Cmd07 handler); error table lines 1098-1120.

### BR-008: Cmd01 Returns to the Search Screen; Cmd02 Re-Searches the Grade

On the maintenance screen, Cmd01 turns off the edit gates (indicators 33/35) and returns to
the search screen. Cmd02 calls SXM508 again to re-select the exam grade code; a blank
result clears the grade description and number; the screen redisplays otherwise.

Source: SXM510.RPG lines 352-375 (Cmd01/Cmd02 handlers).

### BR-009: Cmd05 on the Maintenance Screen -- Copy Record

Cmd05 (shown only when the edit gates allow, indicators 33/35) copies the current record
into a new one: the add flag is set to 'A', the edit gates turn on, the record buffer is
zeroed (INTVAL), the fee start date, end date, exam period, and the entire audit trail are
cleared, and the GST rate defaults from GSTRA. The grade identity stays for re-entry. The
new record still has to pass all add validations (see BR-011 to BR-018).

Source: SXM510.RPG lines 377-399 (Cmd05 copy handler, added 18/1/2016 per header notes
lines 25-27).

### BR-010: Cmd24 -- Delete Is Allowed Only When the Fee's Effective Date Is After the System Date

Cmd24 (shown only under indicator 34) chains the fee record by grade + start date and
deletes it when found, then returns to the search screen. Indicator 34 is turned on in
subroutine ASSVAL only when the loaded record's fee start date (SXEEDT) is greater than the
system date (WSYSD) -- i.e. only future-effective fee records can be deleted. The code
comment "TO ADD IN CHECKING, ONLY ALLOW INACTIVE FEE CODE TO BE DELETED" and the 18/1/2016
change note "Allow delete from 18/1/2016" document the intent; the proven gate is the
future-effective-date test.

Source: SXM510.RPG lines 402-411 (Cmd24 handler); ASSVAL lines 970-973 (indicator 34 gate);
header notes lines 25, 406.

### BR-011: Grade Validation on Accept (Maintenance Screen)

On Cmd07 of the maintenance screen (edit gate indicator 33) the grade is re-validated:
blank grade raises message 01 (indicator 21); a grade code not found in the Exam Grade
Master raises message 12 (indicator 21); when found, the grade number and description are
re-resolved and the exam master chain sets indicator 13 (period required) and can force
GSTFLG = 'A' / rate 0 for GST-exempt exams (SXAGST = 'N').

Source: SXM510.RPG lines 414-452 (validation block Do 33).

### BR-012: Fee Start Date Validation

The fee start date must not be zero (message 02, indicator 22) and must pass the SGM525
date validity check (message 04 "Invalid Date key in, please check !", indicator 22). It is
then converted DMY -> YMD (DAT507) into the key fields SXEEDT/WXEEDT, and the start month
WXEEYM = SXEEDT / 100. (The 15/1/2008 change allowed a fee end date before the current
date; the 18/1/2016 header added "Fee Start Date must be >= Current Date" as message 22 --
the source contains the ERR 22 message text but the start-date-vs-system-date check itself
is inside the commented/exam-period block; proven enforcement points are messages 02 and 04.)

Source: SXM510.RPG lines 454-491; error table lines 1099, 1101, 1119.

### BR-013: Exam Period Validation (Only When the Exam Requires a Period, Indicator 13)

When indicator 13 is on (exam's SXAPRF = 'Y') and in add mode (indicator 33): the exam
period (WXEEPR, YYYYMM) must not be blank (message 18 "Exam period must not be blank !",
indicator 30); it is converted to a first-of-month date and checked by SGM525 (message 19
"Exam period must be in YYYYMM format.", indicator 30); DAT506 checks the year range and
fills the error message itself (indicator 30); the period must be >= the system month
(message 20 "Exam period must be >= system month.", indicator 30); and the period must be
>= the fee start month (message 23 "Exam period must be >= fee start month.", indicators
22 and 30).

Source: SXM510.RPG lines 493-551 (Do 33 period block, added 18/1/2016 per header lines
23-24).

### BR-014: GST Flag Validation and Forced Values

The GST treatment flag must be 'Y', 'N', or 'A' (else message 14 "GST Flag must be 'Y',
'N' or 'A' !", indicator 28). Flag 'A' forces the GST rate and computed GST to 0. For
GST-exempt exams (SGMEXE.SXAGST = 'N') the program forces GSTFLG = 'A' and GSTRAT = 0
before validation.

Source: SXM510.RPG lines 553-570; forced-value lines 280-286 and 437-443; DSPF help text
line 210 "( N=Not Inclusive,Y=Inclusive,A=No-GST)".

### BR-015: Amount Validation

The Exam Fee Amount must not be zero (message 08 "Exam Fee Amount must not be zero, please
check !", indicator 24). The Facility Amount must not exceed the Exam Fee Amount (message
09, indicator 25). The Miscellaneous Amount must not exceed the Exam Fee Amount (message
10, indicator 26). The Examiner Amount field and its check (message 11, indicator 27) are
commented out in the 2016 change -- the examiner amount is no longer maintained here and is
always written to the file as 0.

Source: SXM510.RPG lines 572-601 (message 11 block commented 18016C***); lines 795-799 and
834-838 (SXEEXR forced to 0 on update and add); header notes lines 23-31.

### BR-016: Total Exam Amount and GST Computation

The Total Exam Amount (raw) = Exam Fee + Facility + Misc (the examiner add-on is
commented out). Then, when the total is not zero: flag 'N' (fee exclusive of GST) --
Fee Excl. GST (BGAMT) = raw total, GST Amount = raw total x rate (half-adjust truncation),
Total Exam Amount (displayed) = raw + GST; flag 'Y' (fee inclusive of GST) -- GST factor =
1 + rate, Fee Excl. GST (BGAMT) = raw total / (1 + rate) (half-adjust), GST Amount = raw
total - base; flag 'A' (no GST) -- Fee Excl. GST = raw total, GST Amount = 0, Total Exam
Amount = raw total. The three display fields (Fee Excl. GST, GST Amount, Total Exam Amount)
are output-only under the row header "Fee Excl. GST / GST Amount / Total Exam Amount".
The same computation runs when a record is loaded for display (ASSVAL).

Source: SXM510.RPG lines 603-657 (validate path), lines 925-968 (ASSVAL path); DSPF lines
194-227 (display fields and header).

### BR-017: Fee End Date Validation (Edit Gate Indicator 35)

When the end date is not blank it must pass the SGM525 date check (message 04, indicator
23). A zero end date means "open-ended". The end date must be the current date or a future
date (message 13 "End Date must be current or future date !", indicator 23) -- this check
was removed on 15/1/2008 and put back on 18/1/2016 per the code comments. The end date
must not be earlier than the record's fee start date (message 06 "End Date must be later
than Start Date, please check !", indicator 23). Indicator 35 (end-date edit allowed) is
turned on in ASSVAL only when the record's stored end date is 0 or after the system date.

Source: SXM510.RPG lines 682-735 (Do 35 block); ASSVAL lines 975-980; header notes lines
8-10, 717-718.

### BR-018: Add Mode Rejects an Existing Record With the Same Key

In add mode (indicator 33), if a fee record already exists for the grade + fee start date
key, the program raises message 07 "Fee Record already exist, <ADD> is not allow, please
check !" (indicator 21) and redisplays.

Source: SXM510.RPG lines 737-745.

### BR-019: No Fee Period Clash Within the Same Exam Grade

For add or update (indicators 33/35), the program positions on the fee file by grade number
(SETLL) and reads forward through that grade's records (READE). An open-ended end date is
treated as 99999999. When editing an existing record, the record itself is skipped (its own
start date is excluded from the comparison). For every other record of the same grade the
program tests date-range overlap between the new/edited period (start WXEEEDT/WXEEDT, end
SXENDT/WXENDT) and the stored period (SXEEDT, SXENDT); any overlap raises message 21
"Fee record clash with other record." (indicators 21, 22, 23) and redisplays. The test is
the full overlap condition: new start <= stored end AND stored start <= new end, in both
directions as coded (lines 765-770).

Source: SXM510.RPG lines 747-778 (clash loop), CHKNXT tag lines 775-777.

### BR-020: Update Path -- Record Exists and the Screen Was Not in Add Mode

When the fee record exists at the key and the program is not in add mode, the record is
updated in place (UPDAT RSGMEXF): grade number, exam fee (SXEEXM), facility fee (SXEFAC),
miscellaneous fee (SXEMIS), examiner fee forced to 0 (SXEEXR), GST flag (SXEGST), start and
end dates converted DMY -> YMD, updated date/time from the system clock and screen date,
updated-by user number = INNUMB (the user number passed by the controller). The screen does
not close after an update.

Source: SXM510.RPG lines 782-828 (update block).

### BR-021: Add Path -- Record Does Not Exist

When no record exists at the key, a new record is written (WRIT RSGMEXF): the same field
moves as the update path plus the exam period -- SXEEPR is written only when indicator 13
is on (exam requires period), otherwise 0; status (SXESTS) is forced to 'A'; created
date/time/user number = screen date, system time, INNUMB. After the write the screen fields
are cleared (grade, dates, GST flag, rate) and the program returns to the search screen
(START).

Source: SXM510.RPG lines 830-888 (add block; SXEEPR gate lines 856-861; SXESTS = 'A' line
839).

### BR-022: The Active/Inactive Record Status Was Removed From the Screen

The Record Status field ('A' = Valid, 'I' = Invalid) and its validation (message 17,
indicator 29) are commented out in the 25/2/2016 change ("Remove Active/Inactive flg - Not
allow to extend end date so user not allow to set active/inactive flag for fee rec", header
lines 28-30). New records are still written with status 'A' (BR-021); existing records keep
whatever status they carry; the user can no longer view or set it (the RECSTS/RECDSC fields
in the display file are commented out too). Messages 15 "Valid Record" and 16 "Invalid
Record" are now referenced only by commented-out code.

Source: SXM510.RPG lines 659-678 (commented RECSTS block), 915-923 (ASSVAL, commented);
DSPF lines 215-229 (commented RECSTS/RECDSC); header notes lines 28-30.

### BR-023: Audit Trail Display Resolves User Names Best-Effort

When a record is loaded (ASSVAL), the created-by and updated-by user numbers (SXECID /
SXEUID) are chained on the School User Master (SCHUSR) to display the names CRENAM /
UPDNAM; a missing user leaves the name blank. Created/updated dates and times (SXECDT,
SXECTI, SXEUDT, SXEUTI) are converted YMD -> DMY (DAT507) for display. The audit fields are
display-only (shown when the edit gates are off, indicator 33/35 logic on the DSPF).

Source: SXM510.RPG ASSVAL lines 982-1016 (SCHUSR chains lines 1038-1044); DSPF lines
119-136.

### BR-024: System Control Supplies Header and Footer; Screen Date From DATE10

MENUCTL is opened input-only and chained once (key 1) at startup; the centred system name
(CTLCTR) and screen footer (CTLSCR) are referenced by both screens. The screen date field
(SCDATE, 8Y0) is filled by DATE10 (with century) and displayed on both screens with the
system TIME.

Source: SXM510.RPG lines 33, 77-83; DSPF SCRN1 lines 24, 31, 42; SCRN2 lines 86, 93, 102.

### BR-025: Roll Keys Page the Screens

The display file declares ROLLUP(88) / ROLLDOWN(89) and the program handles indicators 88
and 89 by repositioning on the fee file (SETLL + READ for roll-up: first record at or after
the current key; READP + SETGT + READPS for roll-down: previous record), converting the
stored start date YMD -> DMY onto the screen. This lets the user page through fee records
of the current grade window.

Source: DSPF lines 9-10; SXM510.RPG lines 210-255 (indicators 88/89 handlers).

---

## 9. User Stories

### US-001 | Reach the Exam Fee Table Through the Menu

**As a** School administration user,
**I want to** open the Exam Fee Table Maintenance from the menu,
**so that** I can search and maintain examination fee records.

**Acceptance Criteria**

- Given I select the module from the menu, then SXM510CL checks my authority via SGM580
  (group 'SCH', PRGNM 'SXM510', MINLVL 1) and aborts unless the cancel code is 'OK'
  (BR-001).
- Given the module opens, then the search screen shows a blank exam grade code, blank
  grade description, zero fee start date, and the current system date/time (BR-002).
- Given startup, then the current GST rate has been retrieved (OPTIONS + INVDAT + GETGST)
  and the system date/month are available for validation (BR-002).

**Business Rules Covered:** BR-001, BR-002

### US-002 | Search for a Fee Record by Exam Grade

**As a** Exam administration user,
**I want to** search for a fee record by exam grade code,
**so that** I can view or change the fee for that grade.

**Acceptance Criteria**

- Given I key an exam grade code and press Cmd04, then the grade description and grade
  number are resolved from the Exam Grade Master and shown; the search screen stays open
  (BR-004).
- Given I press Cmd03, then the fee search popup (SXM516) lets me pick a grade and fee
  start date; when a record is chosen, the maintenance screen opens with that record loaded
  in view mode (BR-003).
- Given the fee search returns nothing (grade number 0), then the search screen is cleared
  and redisplays (BR-003).
- Given I press Cmd07 on the search screen, then the grade code is validated (non-blank,
  must exist), the exam's period-required flag drives the mandatory exam period, a
  GST-exempt exam forces GST treatment 'A' with rate 0, the start date is validated, and
  the record is loaded onto the maintenance screen (BR-007).

**Business Rules Covered:** BR-003, BR-004, BR-007

### US-003 | Add a New Fee Record for an Exam Grade

**As a** Exam administration user,
**I want to** add a fee record (exam fee, facility fee, miscellaneous fee, GST treatment,
optional exam period) for an exam grade,
**so that** the new fee becomes effective from its start date.

**Acceptance Criteria**

- Given I press Cmd09 on the search screen, then the maintenance screen opens blank in add
  mode with the GST rate defaulted from the current rate (BR-006).
- Given I press Cmd07, then: the grade is re-validated; the fee start date must be entered
  and a valid date (messages 02/04); the exam period is mandatory when the exam requires a
  period (message 18), must be YYYYMM (message 19), within the valid year range (DAT506),
  >= the system month (message 20), and >= the fee start month (message 23); the GST flag
  must be Y/N/A (message 14); the exam fee amount must not be zero (message 08); facility
  and miscellaneous amounts must not exceed the exam fee (messages 09/10) (BR-011 to
  BR-015).
- Given the amounts, then Fee Excl. GST, GST Amount, and Total Exam Amount are computed and
  displayed per the GST treatment: 'N' adds GST on top, 'Y' extracts the base from a
  GST-inclusive total, 'A' applies no GST (BR-016).
- Given an existing record with the same grade + start date, then the add is rejected
  (message 07); given any period overlap with another record of the same grade, then the
  add is rejected (message 21) (BR-018, BR-019).
- Given all checks pass, then a new record is written with status 'A', the exam period only
  when the exam requires it, created audit = screen date / system time / my user number,
  and the screen clears back to the search screen (BR-021).

**Business Rules Covered:** BR-006, BR-011, BR-012, BR-013, BR-014, BR-015, BR-016,
BR-018, BR-019, BR-021

### US-004 | Update or Copy a Fee Record

**As a** Exam administration user,
**I want to** change an existing fee record or copy it into a new one,
**so that** fee changes and new effective periods can be set up without re-keying the whole
record.

**Acceptance Criteria**

- Given a loaded record, then the fee start/end dates, amounts, GST flag, and (when the
  exam requires a period) the exam period can be edited; Cmd02 re-searches the grade; Cmd01
  returns to the search screen (BR-008).
- Given I press Cmd05 (Copy), then the record buffer is cleared into add mode: dates,
  period, and audit trail are zeroed while the grade identity remains; the GST rate
  defaults from the current rate (BR-009).
- Given I press Cmd07 on an existing record, then the same validations as add apply, plus
  the end-date rules (valid date, current-or-future, not before the start date) and the
  clash check that skips the record itself (BR-017, BR-019).
- Given the checks pass on an existing record, then the record is updated in place:
  examiner amount is forced to 0, updated audit = screen date / system time / my user
  number (BR-020).

**Business Rules Covered:** BR-008, BR-009, BR-011 to BR-020

### US-005 | Delete a Future-Effective Fee Record

**As a** Exam administration user,
**I want to** delete a fee record that has not taken effect yet,
**so that** mistakes made during setup can be removed.

**Acceptance Criteria**

- Given a loaded record whose fee start date is after the system date, then the delete
  command (Cmd24) is offered and, on use, the record is deleted by grade + start date and
  the program returns to the search screen (BR-010).
- Given a record already effective (start date <= system date), then the delete command is
  not offered (indicator gate off) -- past or current fees cannot be deleted here.

**Business Rules Covered:** BR-010

### US-006 | Print the Fee Table Listing

**As a** Exam administration user,
**I want to** print the examination fee table listing from this module,
**so that** I have a paper record of current fee data.

**Acceptance Criteria**

- Given I press Cmd05 on the search screen, then SXM568CL is called to produce the
  Examination Fee Table Listing and control returns to the search screen (BR-005).

**Business Rules Covered:** BR-005

### US-007 | Review the Audit Trail and Page Records

**As a** Exam administration user,
**I want to** see who created/updated a fee record and when, and page through the grade's
records,
**so that** I can verify the record's history and find neighbouring fee periods.

**Acceptance Criteria**

- Given a loaded record, then the created and updated by/date/time are displayed; user
  numbers are resolved to names via the School User Master (blank when the user is
  missing) (BR-023).
- Given the Roll Up / Roll Down keys, then the program repositions on the fee file
  (first record at/after, or previous record) and loads it onto the screen (BR-025).
- Given the header/footer, then the system name and footer come from System Control (MENUCTL)
  and the screen date from DATE10 (BR-024).

**Business Rules Covered:** BR-023, BR-024, BR-025

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Fee Table Maintenance (SXM510CL / SXM510)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMEXF, SGMEXE, SGMGRD (KRENAMEEXMGRD), SCHUSR, MENUCTL, OPTIONS, INVDAT
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Seven database files are accessed by the SXM510 module. The central entity is the
**Examination Fee Table** (SGMEXF -- the maintained file, keyed by exam grade number +
fee start date). The **Exam Grade Master** (SGMGRD via logical KRENAMEEXMGRD) resolves
grade codes to grade numbers and exam numbers. The **Examination Master** (SGMEXE) carries
the exam-level flags that drive the screen (period required, GST exempt). The **School
User Master** (SCHUSR) resolves audit user numbers; System Control (MENUCTL) provides
screen text; the Options record and Invoice Date record supply the GST-rate context.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Fee Record | SGMEXF | SCSRC | Exam Grade Number + Fee Start Date (FEEKEY KLIST; the older third key part SXEEDT was commented out 18/1/2016 and replaced by WXEEDT) | Central -- add / update / delete / display one fee record per grade per start date |
| Exam Grade Master | SGMGRD (logical KRENAMEEXMGRD, record format RSGMGRD renamed KRENAMEEXMGRD) | SCSRC | Grade Code (8 chars, program field SHRTNM) | Validates the entered grade code; supplies grade number (SXMGNU), description (SXMGDS), and exam number (SXMNUM) |
| Examination Master | SGMEXE | SCSRC | Exam Number (numeric, program field SXMNUM) | Supplies SXAPRF (period required flag) and SXAGST (GST flag) that drive the exam-period and GST rules |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1 -- codebase-wide pattern) | Screen header and footer text |
| Options Record | OPTIONS | (staged copy: 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf) | Chain key 1 | Supplies CTLQAL (2 chars) -> VCODE, the vendor/context code passed to GETGST |
| Invoice Date Record | INVDAT | SCSRC (definition not staged) | Chain key 1 | Supplies the current date (DATCUR) and century (DATCEN) used to fetch the GST rate |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_FEE_RECORD {
        numeric GradeNumberKey
        numeric FeeStartDateKey
        numeric FeeEndDate
        numeric ExamFeeAmount
        numeric FacilityFeeAmount
        numeric MiscFeeAmount
        numeric ExaminerFeeAmountAlwaysZero
        string GstFlag
        string RecordStatus
        numeric ExamPeriod
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
        numeric ExamNumber
    }
    EXAMINATION {
        numeric ExamNumber PK
        string PeriodRequiredFlag
        string GstFlag
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    GST_CONTEXT {
        string VendorCode
        numeric CurrentDate
        numeric Century
        numeric GstRate
    }
    EXAM_FEE_RECORD }o--|| EXAM_GRADE : "priced for grade"
    EXAM_GRADE }o--|| EXAMINATION : "belongs to exam"
    EXAM_FEE_RECORD }o--o| SCHOOL_USER : "created by"
    EXAM_FEE_RECORD }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_FEE_RECORD : "screen header for"
    GST_CONTEXT ||--o{ EXAM_FEE_RECORD : "rates the GST"
```

> **Rendering note:** EXAM_FEE_RECORD reaches SCHOOL_USER twice (created-by and
> updated-by user numbers). GST_CONTEXT is a derived context entity, not a single file:
> the vendor code comes from the Options record, the date/century from the Invoice Date
> record, and the rate from the GETGST utility. The fee record's key field names are not
> staged; the key shown is the program-side FEEKEY KLIST evidence (grade number + fee
> start date).

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Fee Record (SGMEXF)

**Purpose:** The central maintained store: one fee record per exam grade per fee start
date, keyed by grade number + fee start date. Add / update / delete / display; the only
file written by this module.

> **Gap:** the SGMEXF file source is not staged. The fields below are those provable
> from SXM510.RPG usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Grade Number (key) | SXMGNU | Numeric 6,0 | Key part 1 (inferred) | Chained/set-ll for the clash scan; from the grade master's SXMGNU |
| Fee Start Date (key) | SXEEDT | Numeric 8,0 (YMD) | Key part 2 (inferred) | Displayed DMY; the FEEKEY second part; > system date enables delete |
| Fee End Date | SXENDT | Numeric 8,0 (YMD) | -- | 0 = open-ended (treated as 99999999 in the clash scan); must be current-or-future and >= start |
| Exam Fee Amount | SXEEXM | Numeric (packed, 2dp inferred) | -- | The mandatory fee base; message 08 when zero |
| Facility Fee Amount | SXEFAC | Numeric (packed, 2dp inferred) | -- | Must be <= Exam Fee Amount |
| Misc Fee Amount | SXEMIS | Numeric (packed, 2dp inferred) | -- | Must be <= Exam Fee Amount |
| Examiner Fee Amount | SXEEXR | Numeric (packed, 2dp inferred) | -- | Removed from the screen 2016; always written as 0 |
| GST Treatment Flag | SXEGST | Character 1 | -- | 'Y' inclusive / 'N' exclusive / 'A' no-GST |
| Record Status | SXESTS | Character 1 | -- | Screen field removed 2016; new records written 'A'; existing values untouched |
| Exam Period | SXEEPR | Numeric 6,0 (YYYYMM) | -- | Written only when the exam's period-required flag (SXAPRF) = 'Y', else 0 |
| Created Date | SXECDT | Numeric 8,0 (YMD) | -- | Screen date (DATE10) at add |
| Created Time | SXECTI | Numeric 6,0 | -- | System TIME at add |
| Created By | SXECID | Numeric 5,0 | -- | INNUMB parameter (user number from SGM580) |
| Updated Date | SXEUDT | Numeric 8,0 (YMD) | -- | Screen date at update/add |
| Updated Time | SXEUTI | Numeric 6,0 | -- | System TIME at update/add |
| Updated By | SXEUID | Numeric 5,0 | -- | INNUMB parameter |
| (Initialised-only field) | SXECOM | Numeric | -- | Zeroed by INTVAL before every add/copy; purpose: Unable to determine from source code |

#### 9A.3.2 Exam Grade Master (SGMGRD / KRENAMEEXMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by grade code (SHRTNM, 8 chars)
to validate the entered code and to resolve grade number, description, and owning exam
number. The record format RSGMGRD is renamed KRENAMEEXMGRD in the F-spec.

> **Gap:** the SGMGRD file source is not staged. Fields below are provable from SXM510.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (program field SHRTNM) | Character 8 | PK of the chain (inferred) | The search/maintenance field |
| Grade Number | SXMGNU | Numeric 6,0 | -- | Becomes the fee record key part 1 |
| Grade Description | SXMGDS | Character (inferred 40) | -- | Displayed as EXGRDS beside the code |
| Exam Number | SXMNUM | Numeric | -- | Chains the Examination Master (SGMEXE) |

#### 9A.3.3 Examination Master (SGMEXE)

**Purpose:** Register of examinations. Read-only. Chained by exam number (from the grade
master's SXMNUM) to fetch the two flags that drive screen behaviour.

> **Gap:** the SGMEXE file source is not staged. Fields below are provable from SXM510.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric | PK (inferred) | Chain key |
| Period Required Flag | SXAPRF | Character 1 | -- | 'Y' -> indicator 13 on -> exam period mandatory and written to SXEEPR |
| GST Flag | SXAGST | Character 1 | -- | 'N' -> fee record GST forced to 'A' with rate 0 (GST-exempt exam) |

#### 9A.3.4 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chained by user number (5,0) to resolve
the created-by / updated-by names on the maintenance screen (best effort -- a missing user
leaves the name blank).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXECID / SXEUID) |
| User Name | SCHNAM | Character 30 | Displayed as Created By / Updated By name |

#### 9A.3.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on both
screens. Opened input-only and chained once (key 1) at startup. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | REFFLD on both screens (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line (row 21, col 2) |

#### 9A.3.6 Options Record (OPTIONS) and Invoice Date Record (INVDAT)

**Purpose:** GST-rate context. OPTIONS is chained key 1; field CTLQAL (2 chars) is moved
to VCODE. INVDAT is chained key 1; DATCUR (current date, YMD) and DATCEN (century) feed
the GETGST call (VCODE, century, date -> rate, valid flag). OPTIONS.pf is staged
(`01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`); INVDAT is not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Vendor/Context Code | CTLQAL (OPTIONS) | Character 2 | Moved to VCODE; input to GETGST |
| Current Date | DATCUR (INVDAT) | Numeric (YMD, 6-position) | Input to GETGST |
| Century | DATCEN (INVDAT) | Numeric (YMD-CENTRY) | Input to GETGST |
| GST Rate | (GETGST output IRATE) | Numeric 5,2 | Stored as GSTRA/GSTRAT; displayed as the rate percent |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Fee Record | Exam Grade Master | SGMEXF -> SGMGRD | Many-to-one (by grade number) | Confirmed | Every fee record is priced for one exam grade; the grade code entered on the screen resolves to the grade number used as key part 1. |
| R-002 | Exam Grade Master | Examination Master | SGMGRD -> SGMEXE | Many-to-one (by exam number) | Confirmed | Each grade belongs to one exam; the exam's flags drive the period-required and GST-exempt rules. |
| R-003 | Examination Fee Record | School User Master | SGMEXF -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | Created-by / updated-by user numbers (SXECID / SXEUID) chain SCHUSR for names; missing reference leaves the name blank. |
| R-004 | Examination Fee Record | System Control | SGMEXF -> MENUCTL | n/a (screen header) | Confirmed | Screen text from System Control, read once at startup. No writes. |
| R-005 | Examination Fee Record | GST Context (OPTIONS + INVDAT + GETGST) | SGMEXF -> OPTIONS, INVDAT | Derived, read-only | Confirmed | The GST rate used for display computations and the add/copy default comes from GETGST(VCODE, century, date); the rate is not stored on the fee record -- only the flag SXEGST is stored. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Two-part fee key | FEEKEY = grade number + fee start date. The 18/1/2016 change replaced the old third key part SXEEDT with WXEEDT; the clash scan positions by grade number only (SETLL/READE). |
| Date-range uniqueness | No two records of the same grade may have overlapping fee periods; open end dates are treated as 99999999; the record being edited is excluded from its own clash scan. |
| GST is computed, not stored per amount | Only the flag (SXEGST) and the three input amounts are stored; Fee Excl. GST / GST Amount / Total Exam Amount are recomputed on every display and validation. |
| Examiner fee retired | SXEEXR is always written as 0; the EXMAMT screen field and its validation are commented out (18016C***). |
| Status retired from the screen | SXESTS is written 'A' on add and never changed thereafter by this module; the RECSTS/RECDSC fields and validation are commented out (25026C***). |
| Exam period is conditional | SXEEPR is written only when the exam's SXAPRF = 'Y' (indicator 13); otherwise 0. |
| Delete gate | Cmd24 is offered only when the record's start date > system date (indicator 34); end-date editing only when the stored end date is 0 or > system date (indicator 35). |
| Audit user number | INNUMB (from SGM580 via the controller) is stored on every create/update as SXECID / SXEUID. |

---

## 10. Validation Rules

| # | Rule | Message | Indicator |
|---|---|---|---|
| 1 | Grade code not blank | 01 | 21 |
| 2 | Fee start date not blank | 02 | 22 |
| 3 | No existing record at key (Cmd07 search path) | 03 | 21 |
| 4 | Date validity (SGM525) | 04 (maintenance) / 07 (search path quirk) | 22/25 |
| 5 | End date later than start | 06 | 23 |
| 6 | Add rejected when record exists | 07 | 21 |
| 7 | Exam fee amount not zero | 08 | 24 |
| 8 | Facility amount <= exam fee | 09 | 25 |
| 9 | Misc amount <= exam fee | 10 | 26 |
| 10 | Grade code exists in grade master | 12 | 21 |
| 11 | End date current or future | 13 | 23 |
| 12 | GST flag Y/N/A | 14 | 28 |
| 13 | Exam period not blank (when required) | 18 | 30 |
| 14 | Exam period YYYYMM (SGM525) | 19 | 30 |
| 15 | Exam period year range (DAT506) | filled by DAT506 | 30 |
| 16 | Exam period >= system month | 20 | 30 |
| 17 | Exam period >= fee start month | 23 | 22, 30 |
| 18 | No fee period clash within the grade | 21 | 21, 22, 23 |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| FEEKEY | KLIST | Grade number + fee start date -- the fee record key |
| ERR | Table | 23 error message texts (01-23) |
| ADDFLG | Flag | 'A' = add/copy mode |
| WSYSD / WSYSYM | Values | System date (YMD) / system month (YYYYMM) |
| GSTRA / GSTRAT / GST | Values | Current GST rate (percent), display rate, computed factor |
| ORIAMT / XX / BGAMT / GAMT / TOTGST / TOTEXM | Values | Raw total, accumulator, fee excl GST, GST amount, GST display, total exam display |
| SXEEDT / SXENDT / WXEEDT / WXENDT / WXEEYM / XXEEDT | Values | Stored/working start/end dates and start month |

---

## 12. Database Analysis

### 12.1 SGMEXF -- Examination Fee Table (maintained)

Opened UF (updatable), keyed, record format RSGMEXF. Operations: CHAIN (Cmd07/ASSVAL/
delete), SETLL+READE (clash scan), READ/READP (roll keys), DELET (Cmd24), UPDAT (update
path), WRIT (add path). Key: grade number + fee start date (FEEKEY). Full layout: Unable
to determine from source code (file source not staged); provable fields listed in 9A.3.1.

### 12.2 SGMEXE -- Examination Master (read-only)

Opened IF, keyed by exam number. Chain fetches SXAPRF (period required) and SXAGST (GST
flag). Full layout: Unable to determine from source code.

### 12.3 SGMGRD / KRENAMEEXMGRD -- Exam Grade Master (read-only)

Opened IF, keyed; logical over record format RSGMGRD (renamed KRENAMEEXMGRD). Chain by
grade code fetches SXMGNU, SXMGDS, SXMNUM. Full layout: Unable to determine from source code.

### 12.4 SCHUSR -- School User Master (read-only)

Opened IF, keyed. Chains 88/89 resolve created/updated user numbers to SCHNAM.

### 12.5 MENUCTL -- System Control (read-only)

Opened IF, chained key 1 at startup for CTLCTR/CTLSCR.

### 12.6 OPTIONS / INVDAT -- GST Context (read-only)

OPTIONS chained key 1 -> CTLQAL -> VCODE (staged copy OPTIONS.pf). INVDAT chained key 1 ->
DATCUR/DATCEN (not staged). Both feed GETGST.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_FEE_RECORD {
        numeric GradeNumberKey
        numeric FeeStartDateKey
        numeric FeeEndDate
        numeric ExamFeeAmount
        numeric FacilityFeeAmount
        numeric MiscFeeAmount
        numeric ExaminerFeeAmountAlwaysZero
        string GstFlag
        string RecordStatus
        numeric ExamPeriod
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
        numeric ExamNumber
    }
    EXAMINATION {
        numeric ExamNumber PK
        string PeriodRequiredFlag
        string GstFlag
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    GST_CONTEXT {
        string VendorCode
        numeric CurrentDate
        numeric Century
        numeric GstRate
    }
    EXAM_FEE_RECORD }o--|| EXAM_GRADE : "priced for grade"
    EXAM_GRADE }o--|| EXAMINATION : "belongs to exam"
    EXAM_FEE_RECORD }o--o| SCHOOL_USER : "created by"
    EXAM_FEE_RECORD }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_FEE_RECORD : "screen header for"
    GST_CONTEXT ||--o{ EXAM_FEE_RECORD : "rates the GST"
```

---

## 13. Data Flow

1. Menu -> SXM510CL -> SGM580 (authority) -> user number -> SXM510 parameter.
2. OPTIONS/INVDAT -> VCODE + date/century -> GETGST -> GST rate (display/validation).
3. Screen grade code -> SGMGRD chain -> grade number + description + exam number ->
   SGMEXE chain -> period-required / GST-exempt flags -> screen behaviour.
4. Screen inputs -> validation chain (SGM525, DAT506, grade/exam chains, clash scan) ->
   amount moves + GST computation -> display fields (BGAMT/GAMT/TOTEXM).
5. Validated record -> SGMEXF UPDAT or WRIT with audit stamp (screen date, system time,
   INNUMB).
6. Loaded record -> ASSVAL -> SCHUSR name resolution -> audit display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ('SXM510-1')

Title "Maintain Examination Fee Table-". Fields: exam grade code (input, 8A), grade
description (output, 40A blue), grade number (output, 6Y0 green, zero-suppressed), fee
start date (input, 8Y0 turquoise, DD/MM/YYYY). Error field (60A red, row 19). Footer:
Cmd01 Return, Cmd03 Srch Exam Fee, Cmd04 Srch Exam Grade, Cmd05 Print, Cmd07 Accept,
Cmd09 Add. Date/time display top-right.

### 14.2 SCRN2 -- Maintenance Screen ('SXM510-2')

Header text "Maintain Examination Grade Master" (copy artifact -- see 23.4). Fields:
grade code (input), grade number/description (outputs), exam fee start date and end date
(inputs), exam period (input, YYYY/MM), GST rate (output, 5Y2, percent), GST flag (input,
1A, help "N=Not Inclusive,Y=Inclusive,A=No-GST"), Exam Fee Amount / Exam Facility Amt /
Exam Misc. Amount (inputs, 7Y2), Fee Excl. GST / GST Amount / Total Exam Amount (outputs
14-row, under header "Fee Excl. GST / GST Amount / Total Exam Amount"), created and
updated by/date/time (outputs, audit rows). Commented-out fields: Exam Examiner Amt
(EXMAMT) and Record Status (RECSTS/RECDSC with help "A=Valid Record,I=Invalid Record").
Error field row 20. Keys: Cmd01 Return, Cmd02 Srch Exam Grade, Cmd05 Copy (when gates
allow), Cmd07 Accept, Cmd24 Delete (when gate 34 on).

---

## 15. Reports

No report is produced by SXM510 itself. Cmd05 on the search screen calls SXM568CL, the
Examination Fee Table Listing print chain (staged folder
01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (called by the controller) | Available (SCSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY <-> YMD) | Available (CTLSRC) |
| DAT506 | Year-range validation (fills the error message) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| GETGST | GST rate fetch (VCODE, century, date -> rate) | Available (staged in _SUBPROGRAMS; MMSRC per AGENTS.md) |
| SXM516 | Examination fee search popup (Cmd03) | Not found |
| SXM508 | Exam grade code search (Cmd04/Cmd02) | Available (staged folder SXM508_Exam_Grade_Enquiry) |
| SXM568CL | Examination Fee Table Listing print chain (Cmd05) | Available (staged folder SXM568_Examination_Fee_Table_Listing) |

### 16.2 Display Files

| File | Records | Notes |
|---|---|---|
| SXM510FM | SCRN1, SCRN2 | ROLLUP/ROLLLDOWN declared; ERR messages via MSGLOC(24) |

---

## 17. Error Handling

All validation failures write a message text from the ERR table (23 entries, 60 chars) into
the screen ERROR field and set an indicator that highlights the offending field; the screen
redisplays. Messages 15/16/17 (record status) and 11 (examiner amount) are retained in the
table but only referenced by commented-out code. DAT506 fills the ERROR field itself on
year-range failure. No program messages (MONMSG) are coded in the RPG; file errors would
surface as job errors -- Unable to determine from source code beyond the absence of handlers.

---

## 18. Security

SGM580 authority check in the controller: group 'SCH', PRGNM 'SXM510', MINLVL 1; abort on
cancel code <> 'OK'. The resolved user number is passed to the program and stored on every
created/updated record (SXECID / SXEUID). No further user-level checks inside SXM510.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM510CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> RPG[SXM510]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> D506[DAT506]
    RPG --> V525[SGM525]
    RPG --> GST[GETGST]
    RPG --> S516[SXM516 fee search -- Not found]
    RPG --> S508[SXM508 grade search]
    RPG --> S568[SXM568CL fee listing print]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 1 | SXM510CL | Controller -- authority + call |
| 2 | SXM510 | Main RPG |
| 3 | SXM516, SXM508, SXM568CL, DATE10, DAT507, DAT506, SGM525, GETGST | Callees |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM510CL] --> RPG[SXM510]
    DSPF[SXM510FM] --> RPG
    RPG --> F1[(SGMEXF fee table)]
    RPG --> F2[(SGMEXE exam master)]
    RPG --> F3[(SGMGRD grade master)]
    RPG --> F4[(SCHUSR users)]
    RPG --> F5[(MENUCTL)]
    RPG --> F6[(OPTIONS)]
    RPG --> F7[(INVDAT)]
```

---

## 21. Logical Architecture

Presentation layer: SXM510FM (two screens, function-key routing). Application layer: SXM510
(two-state loop START/TAG02, subroutines ASSVAL/RTRGST/INTVAL, ERR table). Data layer:
SGMEXF (read/write), SGMEXE/SGMGRD/SCHUSR/MENUCTL/OPTIONS/INVDAT (read-only). Utility
layer: DATE10, DAT507, DAT506, SGM525, GETGST. Search/print delegation: SXM516, SXM508,
SXM568CL. Authority: SGM580 in the controller.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process Flow | Section 5.2 |
| fig2_component_graph.jpg | Component Dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call Hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.6 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The validate block (lines 414-778) is the densest region: nested indicator gates (33/35/
13), a hand-rolled date-range overlap scan, and duplicated GST computation (validate path
and ASSVAL path repeat the same arithmetic -- a maintenance hazard). The program mixes
screen logic, validation, and persistence in one RPG cycle.

### 23.2 Notable Patterns

- Sequence-number change tags (18016C, 25026C, 24070C, 19016C) mark the 2016 change waves;
  commented lines keep the pre-2016 code visible.
- Gate indicators (13/33/34/35) drive DSPF display/protect logic -- the same indicators
  guard server-side validation.
- INVDAT chain key 1 is used purely as a "current date" carrier before GETGST.
- The clash scan is the only set-based check; there is no database-level uniqueness.

### 23.3 Missing Documentation

No job-side documentation beyond the header change log. SXM516 (fee search) is not staged,
so the Cmd03 criteria are unprovable. The OPTIONS/INVDAT/GETGST rate context is documented
only by code.

### 23.4 Commented-out / Removed Code and Latent Defects

- EXMAMT (examiner amount) field, its validation (ERR 11 / indicator 27), and its adds to
  the total: commented out 18/1/2016 (18016C***); SXEEXR now always written 0.
- RECSTS/RECDSC (record status) fields, validation (ERR 17 / indicator 29), and the
  Valid/Invalid descriptions (ERR 15/16): commented out 25/2/2016 (25026C***); new records
  still written 'A'.
- Duplicate GST-inclusive computation block (lines 649-655): commented out (18016C****).
- Old key part SXEEDT in FEEKEY replaced by WXEEDT (18016C****, line 75).
- Latent defect: on the SCRN1 Cmd07 path, an invalid start date raises ERR 07 ("Fee Record
  already exist") with indicator 25, and an existing record raises ERR 03 ("Exam Fee Record
  not exist") with indicator 21 -- both texts appear transposed relative to their conditions
  (the maintenance path uses 04 and 07 correctly). Documented verbatim; not corrected.
- SCRN2 header text says "Maintain Examination Grade Master" -- copy from the grade screen
  family; cosmetic only.
- The 15/1/2008 change allowed end dates before the current date; the 18/1/2016 change
  restored the "End Date must be current or future date" check (line 717 comment).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SGMEXF | UF (read/write) | Not found (definition not staged; usage from SXM510.RPG) |
| SGMEXE | IF (chain) | Not found (definition not staged) |
| SGMGRD + KRENAMEEXMGRD | IF (chain) | Not found (definition not staged) |
| SCHUSR | IF (chain) | Available (staged reference in _SUBPROGRAMS) |
| MENUCTL | IF (chain key 1) | Available (CTLSRC) |
| OPTIONS | IF (chain key 1) | Available (staged copy OPTIONS.pf in _SUBPROGRAMS) |
| INVDAT | IF (chain key 1) | Not found (definition not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM510CL | Available (staged, this folder) |
| SXM510 | Available (staged, this folder) |
| SXM510FM | Available (staged, this folder) |
| SXM516 | Not found |
| SXM508 | Available (staged folder SXM508_Exam_Grade_Enquiry) |
| SXM568CL | Available (staged folder SXM568_Examination_Fee_Table_Listing) |
| SGM580 | Available (SCSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| GETGST | Available (staged in _SUBPROGRAMS; MMSRC per AGENTS.md) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM510FM | Available (staged, this folder) |

### A.4 Printer Files

None used directly by SXM510 (printing delegated to SXM568CL).

### A.5 Summary

7 database files (1 written), 9 callee programs (1 Not found: SXM516), 1 display file,
0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM510CL.CLP | 31 | 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\SXM510CL.CLP |
| SXM510.RPG | 1120 | 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\SXM510.RPG |
| SXM510FM.DSPF | 245 | 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\SXM510FM.DSPF |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 SXM510CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Authority check (PRGNM 'SXM510') | BIBASSRC/SCSRC |
| SXM510 | Main program (PARM: user number) | This folder |

### D.2 SXM510 (8 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Screen date with century | BIBASSRC/CTLSRC |
| DAT507 | Date conversion | BIBASSRC/CTLSRC |
| DAT506 | Year-range validation | _SUBPROGRAMS\DAT506.rpg |
| SGM525 | Date validity check | _SUBPROGRAMS\SGM525.rpg |
| GETGST | GST rate fetch | _SUBPROGRAMS\GETGST.rpg |
| SXM516 | Fee search popup (Cmd03) | Not found |
| SXM508 | Grade search (Cmd04/Cmd02) | SXM508_Exam_Grade_Enquiry |
| SXM568CL | Fee listing print (Cmd05) | SXM568_Examination_Fee_Table_Listing |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Called programs (CLP) | 2 |
| Called programs (RPG) | 8 |
| Database files accessed | 7 (1 written: SGMEXF) |
| Error messages | 23 (4 referenced only by commented-out code) |
| Commented-out feature blocks | 3 (examiner amount, record status, duplicate GST block) |

---

*End of SXM510 Complete Functional Specification -- Business View v2.0*
*All statements traced to staged source: SXM510CL.CLP, SXM510.RPG, SXM510FM.DSPF*
*Document standard: Business View v2 | December 2026*