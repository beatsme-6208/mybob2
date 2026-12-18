# SXM687 -- Exam Payment Set Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S462 -- Exam Payment Set Maintenance
> **Program:** SXM687 (main), SXM687CL (controller), SXM687FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\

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

The Exam Payment Set Maintenance module maintains the Exam Payment Set master (SGMSET):
the payment terms attached to an **exam grade** when it is examined as part of a **bundle
of grades**. Each record is keyed by a fixed transaction code (32) + grade number + bundle
grade number and carries three value fields -- applicant type, payment option, and record
status -- each validated against a translation table (SXMTYP, SZTYPC, SZSTSF).

The module supports: searching an existing set (direct grade entry or via the SXM686
payment set search popup), viewing a set with translated descriptions and audit trail,
adding a new set (full validation, duplicate rejection, change-log entry), and changing
the three value fields of an existing set (re-validation, updated-audit stamp, before/after
change-log entry). A print command delegates to SXM688CL.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM687CL.CLP | CL controller -- SGM580 authority check, then CALL SXM687 (no parameters) | 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\SXM687CL.CLP |
| SXM687.RPG | OPM RPG main program -- screens, validation, file I/O, change log | 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\SXM687.RPG |
| SXM687FM.DSPF | Display file -- SCRN1 (search), SCRN2 (maintenance) | 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\SXM687FM.DSPF |

### 1.2 Scope

In scope: the payment set lifecycle (search, view, add, change), table-driven validation,
duplicate rejection, change-log writing, roll-key paging, print hand-off. Out of scope:
internals of SXM686/SXM508/SXM688CL/CHG001/TBLF03/TBLF04/DEV500 and the print layout.

---

## 2. Program Overview

### 2.1 SXM687CL -- CL Controller

Declares &MINLVL=1, &INNBR=0, &STRNUM, &SPELVL, &ASUSR, &PRGNM='SXM687', &USRLVL,
&CANCOD. RTVUSRPRF -> &ASUSR; CALL SGM580('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL,
&PRGNM, &CANCOD, &STRNUM, &SPELVL); abort unless &CANCOD = 'OK'; CALL SXM687 with NO
parameters.

### 2.2 SXM687 -- Exam Payment Set Maintenance (main RPG)

OPM RPG, created 08/08/2016 (Janice Tay). No parameters. Files: MENUCTL (IF), MENUPRF
(IF, keyed), SCHUSR (IF, keyed), SGMGRD (IF, keyed), SGMGRDL1 (IF, keyed -- logical over
RSGMGRD renamed KRENAMEXGMGRDL1), SGMSET (UF, keyed -- the maintained file). Calls:
DATE10, DAT507, SXM508, SXM686, SXM688CL, TBLF03, TBLF04, DEV500, CHG001. Subroutines:
PRINT, INITS2, WRTLOG. Flow: SCRN1 (search) -> GETREC (display existing) / SCR02
(maintenance: add or change) -> back.

### 2.3 SXM687FM -- Display File

SCRN1 ('SXM687-1'): exam grade code (WXMGNM, 8A), bundle exam grade code (WOMGNM, 8A),
descriptions/numbers as outputs, error field, keys Cmd01/02/03/04/05/07/09, ROLLUP(88)/
ROLLLDOWN(89). SCRN2 ('SXM687-2'): the two grade fields (protected when indicator 51 off),
grade numbers (outputs), applicant type / payment option / status inputs each with a '?'
help mark and a translated-description output, created/updated date-time-by audit rows,
error field, keys Cmd01/02/03/07. Device carries REF(*LIBL/TBLBYR).

---

## 3. Functional Specification

### 3.1 SXM687CL -- Launch and Authority

RTVUSRPRF -> SGM580 (PRGNM 'SXM687'). On 'OK', CALL SXM687 (no PARM).

### 3.2 SXM687 -- Initialisation

CALL DATE10 -> SCDATE (screen date with century); DAT507 -> WSYSDT (system date YMD);
TIME -> TTIME. OPEN/CHAIN(1)/CLOSE MENUCTL. CHAIN MENUPRF by USERID (job user ID) ->
INUSR# = MENUSR (0 when missing). KEYDTL KLIST = WGPTXN (set to constant 32) + WGPNUM +
WGPONM. INITS2 clears the screen-2 variables; indicator 51 off; open SCRN1.

### 3.3 SXM687 -- Search Screen (SCRN1)

Cmd01 ends. Cmd02/Cmd03: SXM508 grade search for the exam grade / bundle grade; on result
chain SGMGRDL1 to resolve description + grade number (blank result clears). Cmd04: SXM686
payment set search (passing the two grade numbers + flag 'M'); when SXM686 returns, chain
SGMSET on KEYDTL; found -> GETREC (view mode); not found -> fall to validation. Cmd05:
EXSR PRINT -> CALL SXM688CL; return. Cmd09: clear grades, INITS2, indicator 51 on, SCR02
(add mode). Roll 88/89: READ/READPS over SGMSET with key-window resets; resolve both grade
names/descriptions; stay on SCRN1. Validation on plain Enter / Cmd07 fall-through: grade
mandatory+valid (01/02), bundle mandatory+valid (03/04), existing record at key -> message
13 (transposed wording -- see 23.4); non-Cmd07 redisplays; Cmd07 with no existing record
falls to GETREC, which re-chains, finds nothing, and raises the DEV500 warning (message 11)
with a key-'1' exit / retry loop.

### 3.4 SXM687 -- GETREC (Display Existing Record)

Chain SGMSET on KEYDTL (9998). Found (N99): indicator 51 off (view mode); resolve both
grade numbers to codes/descriptions via SGMGRD; translate applicant type (SXMTYP), payment
option (SZTYPC), status (SZSTSF) via TBLF04 (missing translation -> blank description);
convert created/updated dates YMD -> DMY (DAT507); resolve user numbers to names via SCHUSR
(best effort). Open SCR02.

### 3.5 SXM687 -- SCR02 Validation (Cmd07)

Add mode (indicator 51): grade mandatory+valid (01/02), bundle mandatory+valid (03/04),
duplicate at key -> message 12. Then (both modes): applicant type mandatory (05) and must
translate (06), table SXMTYP; payment option mandatory (07) and must translate (08), table
SZTYPC; status mandatory (09) and must translate (10), table SZSTSF. '?' in any value field
calls TBLF03 for the table's first value (fallback: the previously displayed value).
Indicators 23/24/25 highlight the offending field.

### 3.6 SXM687 -- Write and Change

Add (indicator 51): fill buffer (SGPTXN = 32, SGPNUM, SGPONM, SGPOPT, SGPTYP, SGPSTS,
audit = WSYSDT/TTIME/INUSR# on both created and updated), WRIT RSGMSET, WRTLOG ('*ADD'),
INITS2, stay on SCR02. Change (indicator 51 off): re-chain; when found, move only the three
value fields, restamp updated audit, UPDAT RSGMSET, WRTLOG ('*CHG' with before/after
images), GOTO SCR01. WRTLOG: two CHG001 calls -- the operation row (LOGFIL 'SGMSET',
LOGPGM 'SXM687', LOGKEY = grade number + bundle grade number, LBF/LAF concatenated field
images) and the '*END' terminator row.

---

## 4. Logical Application Structure

Single RPG program, two screens, three subroutines (PRINT, INITS2, WRTLOG), one ERR table
(13 messages). Control flow: SCRN1 loop with tags GETREC and SCR02; indicator 51
distinguishes add mode from view/change mode.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Controller checks authority (SGM580) and calls the program.
2. Startup: screen date, system date, system time, screen text, audit user number from
   MENUPRF.
3. Search screen: enter or search the two grade codes; Cmd04 opens an existing set via
   SXM686; Cmd09 starts an add; roll keys page through the file.
4. Maintenance screen (add): enter grades + three value fields; Cmd07 validates and writes
   the record plus a change-log entry; screen stays for the next add.
5. Maintenance screen (view/change): fields locked except the three values; Cmd07
   re-validates and updates in place with a before/after change-log entry; returns to the
   search screen.
6. Cmd05 prints via SXM688CL; Cmd01 returns/exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu launch] --> B{SGM580 authority OK}
    B -- no --> Z[End program]
    B -- yes --> C[Init screen date, audit user from MENUPRF]
    C --> D[Search screen SCRN1]
    D --> E{Key chosen}
    E -- Cmd01 --> Z
    E -- Cmd02 or Cmd03 --> F[SXM508 grade search, resolve codes] --> D
    E -- Cmd04 payment set search --> G{Set found by SXM686}
    G -- yes --> H[GETREC load record, view mode] --> I[Maintenance screen SCRN2]
    G -- no --> D
    E -- Cmd05 print --> J[Call SXM688CL] --> D
    E -- Cmd09 add --> K[Clear, add mode] --> I
    E -- plain Enter --> L{Grades valid and set not existing}
    L -- errors --> D
    L -- Cmd07 no set --> M[DEV500 warning loop] --> D
    I --> N{Cmd}
    N -- Cmd01 --> O[Unlock file] --> D
    N -- Cmd07 add mode --> P{Validate grades, duplicate, three fields}
    P -- fail --> I
    P -- pass --> Q[Write record, ADD log entry] --> I
    N -- Cmd07 change mode --> R{Validate three fields}
    R -- fail --> I
    R -- pass --> S[Update record, CHG log entry] --> D
```

---

## 6. Decision Logic

### 6.1 Grade Validation (Both Screens)

Blank -> mandatory message (01/03); chain SGMGRDL1 failure -> invalid message (02/04).
Success resolves the grade number used in KEYDTL.

### 6.2 Existence Checks

Search screen: record EXISTS at key -> message 13 (transposed text -- flagged). Add mode:
record EXISTS -> message 12 (duplicate). Change mode: record must still exist at the
re-chain (silent skip when it vanished).

### 6.3 Value Field Validation

Each of applicant type / payment option / status: blank -> mandatory message (05/07/09);
TBLF04 translation failure -> invalid message (06/08/10). '?' -> TBLF03 first-value
suggestion.

### 6.4 Add vs Change

Indicator 51 on -> full write (fixed transaction 32, full audit). Off -> three-field update
with updated-audit restamp.

---

## 7. State Transitions

| State | Entry | Exit | Notes |
|---|---|---|---|
| Search screen (SCRN1) | Startup, post-write returns | Cmd02/03/04/05/09/rolls | Validation on Enter |
| View mode (SCRN2) | GETREC found record | Cmd01 -> SCR01; Cmd07 -> change | Indicator 51 off; grade fields protected |
| Add mode (SCRN2) | Cmd09 | Cmd07 -> write -> stay; Cmd01 -> SCR01 | Indicator 51 on |
| Warning loop | Cmd07 fall-through, no record | Key '1' -> SCR01; other keys retry | DEV500 popup, message 11 |

---

## 8. Business Rules

### BR-001: The Controller Performs an SGM580 Authority Check Before Launching the Program

SXM687CL retrieves the current user profile (RTVUSRPRF), then calls SGM580 with group
'SCH', the user name, MINLVL = 1, and PRGNM = 'SXM687'. If the cancel code (&CANCOD) is
not 'OK', the controller ends. When authorised, it calls SXM687 with NO parameters -- the
program takes the user identity from the job instead (see BR-002).

Source: SXM687CL.CLP lines 3-24 (SGM580 call lines 16-17; abort line 18; CALL SXM687 line
24 -- no PARM clause).

### BR-002: The Audit User Number Comes From the Menu User Profile Master (MENUPRF)

SXM687 reads the job's system user ID (SDS positions 254-263), chains the Menu User
Profile Master (MENUPRF) on it, and takes MENUSR as the user number INUSR# (0 when the
chain fails). INUSR# is stamped on every created/updated record. MENUCTL is opened, chained
once (key 1), and closed at startup for screen text.

Source: SXM687.RPG lines 20-25 (SDS fields TERMID/USERID), lines 40-48 (MENUCTL chain,
MENUPRF chain -> INUSR#).

### BR-003: Two Grade Fields Define the Payment Set Key

The search screen holds an exam grade code (WXMGNM, 8 chars) and a bundle exam grade code
(WOMGNM, 8 chars). Cmd02 searches the exam grade via SXM508 and resolves the description
(WXMGDS) and grade number (WGPNUM) by chaining the Exam Grade Master logical (SGMGRDL1 /
KRENAMEXGMGRDL1). Cmd03 does the same for the bundle grade (WOMGDS / WGPONM). A blank
search result clears the pair and redisplays.

Source: SXM687.RPG lines 70-94 (Cmd02/Cmd03 handlers); F-spec lines 13-15 (SGMGRD +
KRENAMEXGMGRDL1).

### BR-004: Cmd04 -- Search Exam Payment Set (SXM686) Opens an Existing Record

Cmd04 calls the Exam Payment Set Enquiry program SXM686, passing the two grade numbers
(current values or zeros) and the flag 'M'. When SXM686 returns a selection, the program
chains the payment set file (SGMSET) on the full key (transaction code 32 + grade number +
bundle grade number); when found, the record is loaded for display (GETREC) in view mode.
When not found, the search screen validation runs (BR-005).

Source: SXM687.RPG lines 96-110 (Cmd04 handler); SXM686 staged in
01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry (its internals out of scope).

### BR-005: Cmd07 on the Search Screen Validates Both Grades and Rejects an Existing Set

On Enter, the exam grade must be non-blank (message 01 "Exam grade must be entered.",
indicator 21) and must exist in the grade master (message 02 "Exam grade is not valid.",
indicator 21); the bundle grade must be non-blank (message 03, indicator 22) and exist
(message 04, indicator 22). If a payment set record ALREADY EXISTS at the key, message 13
"Exam payment set does not exist in table." is raised (indicators 21, 22) -- the message
text appears transposed against its condition (found vs not found); documented verbatim and
flagged as a latent defect. A plain Enter that is not Cmd07 redisplays the search screen.
On Cmd07 with valid grades and NO existing record, the program falls through to GETREC,
which re-chains, finds nothing, and raises the DEV500 warning popup (message 11 "Determine
who is using payment set before pressing Cmd 05."); pressing key '1' returns to the search
screen, any other key retries the chain. The intended purpose of that warning loop beyond
the coded behaviour: Unable to determine from source code.

Source: SXM687.RPG lines 186-233 (validation), lines 235-255 (GETREC / DEV500 loop); error
table lines 714-726.

### BR-006: Cmd05 -- Print Exam Payment Set

Cmd05 runs subroutine PRINT, which calls SXM688CL (the payment set print chain), then
returns to the search screen. SXM688CL is not staged; the print layout: Unable to determine
from source code.

Source: SXM687.RPG lines 111-115 (Cmd05 handler), lines 636-640 (PRINT subroutine); SXM688CL
Not found in staging.

### BR-007: Cmd09 -- Add Rec Opens the Maintenance Screen in Add Mode

Cmd09 clears both grade codes, initialises the screen-2 variables (subroutine INITS2:
record buffer and work fields to zero/blank), turns ON indicator 51 (add mode), and opens
the maintenance screen (SCRN2).

Source: SXM687.RPG lines 117-124 (Cmd09 handler); INITS2 subroutine lines 644-675.

### BR-008: Roll Keys Page Through the Payment Set File

ROLLUP (indicator 88) reads the next SGMSET record (READ; on end-of-file the key is reset
to low-values and the chain position cleared); ROLLDOWN (indicator 89) reads the previous
record (READPS/SETGT; high-values reset at the start). Each loaded record resolves both
grade names/descriptions by chaining the grade master twice. The screen stays on SCRN1.

Source: SXM687.RPG lines 126-185 (indicators 88/89 handlers); DSPF lines 15-16.

### BR-009: A Found Record Is Displayed With Translated Descriptions and Audit Trail

When the payment set record is found (GETREC, chain indicator 9998), the program: sets view
mode (indicator 51 off); resolves both grade numbers to grade codes/descriptions via the
grade master; translates the three value fields through TBLF04 -- applicant type (table
'SXMTYP'), payment option (table 'SZTYPC'), status (table 'SZSTSF') -- a missing translation
leaves the description blank; converts created/updated dates YMD -> DMY (DAT507) and
resolves the created/updated user numbers to names via the School User Master (SCHUSR,
best effort -- blank when missing). The maintenance screen then opens in view mode.

Source: SXM687.RPG lines 257-348 (N99 display block); TBLF04 calls lines 280-287, 295-302,
310-317; SCHUSR chains lines 331-332, 346-347.

### BR-010: Cmd01 Returns to the Search Screen and Unlocks the File

On Cmd01 the program unlocks SGMSET (UNLCK) and returns to the search screen. Indicator 51
(add mode) is off for records loaded through GETREC, so the grade/bundle fields are
protected (DSPF indicator-51 logic) and only the three value fields can be edited.

Source: SXM687.RPG lines 357-361; DSPF SCRN2 lines 102-104, 111-113 (N51 protect).

### BR-011: Add-Mode Validation of the Two Grades

In add mode (indicator 51) the exam grade must be non-blank (message 01, indicator 21) and
exist (message 02); the bundle grade must be non-blank (message 03, indicator 22) and exist
(message 04). Both are resolved to grade numbers on the screen.

Source: SXM687.RPG lines 363-400 (Do 51 validation).

### BR-012: Add Mode Rejects a Duplicate Set

If a payment set record already exists at the key (transaction 32 + grade number + bundle
grade number), message 12 "This exam payment set already exist." is raised (indicators 21,
22) and the screen redisplays.

Source: SXM687.RPG lines 402-408.

### BR-013: The Three Value Fields Must Be Entered and Must Translate

Applicant type (WGPTYP): blank -> message 05 "Applicant type must be entered." (indicator
23); a non-blank value must translate through TBLF04 table 'SXMTYP' or message 06 "Applicant
type is not valid." (indicator 23). Payment option (WGPOPT): blank -> message 07 (indicator
24); invalid -> message 08 (indicator 24), table 'SZTYPC'. Status (WGPSTS): blank -> message
09 (indicator 25); invalid -> message 10 (indicator 25), table 'SZSTSF'. The '?' key beside
each field calls TBLF03 for the table, which returns the first table value as a suggested
entry (falling back to the previously displayed value when the table is empty).

Source: SXM687.RPG lines 412-532 (three validation blocks; TBLF03 '?' handlers lines
420-431, 462-473, 502-513); DSPF '?' marks lines 122, 130, 138.

### BR-014: Add Writes the Record With Fixed Transaction Code 32 and Full Audit

On Cmd07 in add mode, the record buffer is filled: transaction code (SGPTXN) = 32 (the
program constant WGPTXN), grade number, bundle grade number, payment option, applicant
type, status, created and updated date/time/user = system date (WSYSDT via DAT507 from
DATE10), system time (TTIME), and INUSR# (from MENUPRF). The record is written (WRIT
RSGMSET), a change-log entry is written, and the screen is re-initialised for the next add
(INITS2) -- the screen stays open.

Source: SXM687.RPG line 54 (Z-ADD32 WGPTXN; KEYDTL definition), lines 536-550 (write
block), lines 552-574 (log).

### BR-015: Change Mode Updates Only the Three Value Fields

When the screen was opened in view mode (indicator 51 off) and Cmd07 is pressed, the
program re-chains the record; when still found, only payment option, applicant type, and
status are moved into the buffer, the updated date/time/user are restamped (WSYSDT / TTIME
/ INUSR#), and the record is updated (UPDAT RSGMSET). The key fields (transaction, grade
number, bundle grade number) and the created audit are never changed. The screen returns to
the search screen after the update.

Source: SXM687.RPG lines 577-631 (N51 change block).

### BR-016: Every Add and Change Is Written to the Change Log

Subroutine WRTLOG calls the CHG001 utility twice per operation: once for the operation row
(LOGFLD = '*ADD  ' or '*CHG  ', LOGFIL = 'SGMSET', LOGPGM = 'SXM687', LOGKEY = grade
number concatenated with bundle grade number, LBF = before-image fields, LAF = after-image
fields) and once with LOGFLD = '*END    ' as the terminator. For adds, LBF is blank; for
changes, LBF holds the before-image and LAF the after-image (fields concatenated: grade
number, bundle grade number, applicant type, payment option, status).

Source: SXM687.RPG lines 552-573 (add log), 581-627 (change log), WRTLOG subroutine lines
679-711.

### BR-017: The Payment Set Key Carries a Fixed Transaction Code 32

The KEYDTL key list is: transaction code (WGPTXN, 20 positions, always 32), grade number
(WGPNUM, 6), bundle grade number (WGPONM, 6). All chains (Cmd04, validation, GETREC,
duplicate check, change re-chain) use this three-field key. The meaning of value 32 beyond
its use as the constant first key part: Unable to determine from source code.

Source: SXM687.RPG lines 50-54 (KEYDTL + Z-ADD32), chains at lines 104, 225, 236, 403,
579.

### BR-018: Translation Tables Are Resolved at Display and Validation Time

Descriptions for applicant type / payment option / status come from TBLF04 (tables SXMTYP /
SZTYPC / SZSTSF) -- at display time (GETREC) and at validation time (the description is
refreshed on every successful Enter). The '?' help keys use TBLF03 to fetch the first value
of the same tables. The DSPF carries REF(*LIBL/TBLBYR) -- a reference to the TBLBYR object;
its role beyond the reference: Unable to determine from source code.

Source: SXM687.RPG lines 274-317, 420-431, 462-473, 502-513; DSPF line 6.

---

## 9. User Stories

### US-001 | Reach the Exam Payment Set Through the Menu

**As a** School administration user,
**I want to** open the Exam Payment Set Maintenance from the menu,
**so that** I can search and maintain payment sets.

**Acceptance Criteria**

- Given I select the module from the menu, then SXM687CL checks my authority via SGM580
  (group 'SCH', PRGNM 'SXM687', MINLVL 1) and aborts unless the cancel code is 'OK'
  (BR-001).
- Given the module opens, then both grade code fields are blank and the screen shows the
  current system date/time (BR-002).
- Given the audit identity, then the user number is taken from the Menu User Profile Master
  (MENUPRF) by job user ID and stamped on every written record (BR-002).

**Business Rules Covered:** BR-001, BR-002

### US-002 | Search for a Payment Set by Grade Pair

**As a** Exam administration user,
**I want to** search for a payment set by exam grade code and bundle exam grade code,
**so that** I can view or change its payment terms.

**Acceptance Criteria**

- Given I press Cmd02, then the exam grade search (SXM508) fills the grade code; the
  description and grade number resolve from the grade master (BR-003).
- Given I press Cmd03, then the same search fills the bundle grade code and its
  description/number (BR-003).
- Given I press Cmd04, then the payment set search (SXM686, flag 'M') lets me pick an
  existing set; when found, the maintenance screen opens in view mode with translated
  descriptions and the audit trail (BR-004, BR-009).
- Given I press Cmd07 with valid grades, then both grades are validated (messages 01-04);
  an existing set at the key raises message 13 (wording transposed -- flagged); no existing
  set falls to the warning popup path (BR-005).
- Given the Roll Up / Roll Down keys, then the program pages through payment set records,
  resolving both grade names for the record landed on (BR-008).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-008, BR-009

### US-003 | Add a New Payment Set

**As a** Exam administration user,
**I want to** create a payment set for an exam grade + bundle grade pair,
**so that** the pair has defined payment terms.

**Acceptance Criteria**

- Given I press Cmd09, then the screen clears into add mode (indicator 51) (BR-007).
- Given I enter both grades and press Cmd07, then each grade must be non-blank and valid
  (messages 01-04); a duplicate set raises message 12 (BR-011, BR-012).
- Given the value fields, then applicant type, payment option, and status must each be
  entered and must translate through their tables (messages 05-10); the '?' key beside each
  field offers the table's first value as a suggestion (BR-013).
- Given all checks pass, then the record is written with fixed transaction code 32, full
  created/updated audit (system date, time, my user number), and a '*ADD' change-log entry;
  the screen stays open for the next add (BR-014, BR-016).

**Business Rules Covered:** BR-007, BR-011, BR-012, BR-013, BR-014, BR-016, BR-017

### US-004 | Change the Payment Terms of an Existing Set

**As a** Exam administration user,
**I want to** change the applicant type, payment option, or status of an existing payment
set,
**so that** payment terms can be corrected or updated.

**Acceptance Criteria**

- Given a record opened in view mode, then the grade/bundle fields are protected and only
  the three value fields can be edited (BR-010).
- Given I press Cmd07, then the three fields are re-validated (messages 05-10); the record
  is re-chained and updated with only the three value fields plus the updated audit stamp;
  a '*CHG' change-log entry records the before and after images (BR-013, BR-015, BR-016).
- Given Cmd01, then the file is unlocked and the search screen redisplays without changes
  (BR-010).

**Business Rules Covered:** BR-010, BR-013, BR-015, BR-016

### US-005 | Print the Payment Set Listing

**As a** Exam administration user,
**I want to** print the exam payment set from this module,
**so that** I have a paper record of current payment terms.

**Acceptance Criteria**

- Given I press Cmd05, then SXM688CL is called and control returns to the search screen
  (BR-006).
- Given the print program is not staged, then the report layout: Unable to determine from
  source code.

**Business Rules Covered:** BR-006

### US-006 | Exit the Module

**As a** Exam administration user,
**I want to** close the module at any time,
**so that** I can return to the menu.

**Acceptance Criteria**

- Given I press Cmd01 on the search screen, then the program ends.
- Given I press Cmd01 on the maintenance screen, then the record file is unlocked and the
  search screen redisplays (BR-010).

**Business Rules Covered:** BR-005, BR-010

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Payment Set Maintenance (SXM687CL / SXM687)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMSET, SGMGRD (KRENAMEXGMGRDL1), MENUPRF, MENUCTL, SCHUSR, CHGLOG (via CHG001)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Five database files are accessed directly by the SXM687 module, plus the change-log file
written indirectly through the CHG001 utility. The central entity is the **Exam Payment
Set** (SGMSET -- the maintained file, keyed by transaction code 32 + grade number + bundle
grade number). The **Exam Grade Master** (SGMGRD via logical KRENAMEXGMGRDL1) resolves
grade codes to grade numbers. The **Menu User Profile Master** (MENUPRF) supplies the audit
user number. System Control (MENUCTL) provides screen text; the **School User Master**
(SCHUSR) resolves audit user numbers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Payment Set | SGMSET | SCSRC | Transaction code (32) + Grade Number + Bundle Grade Number (KEYDTL KLIST) | Central -- add / update / display one payment set per grade pair |
| Exam Grade Master | SGMGRD (logical KRENAMEXGMGRDL1 over RSGMGRD) | SCSRC | Grade code (8 chars) | Validates both grade codes; resolves grade numbers, descriptions, and codes for display |
| Menu User Profile Master | MENUPRF | SCSRC (definition not staged) | System user ID | Supplies MENUSR -> INUSR#, the audit user number |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Change Log | CHGLOG (written via CHG001) | (utility-managed) | File 'SGMSET' + key = grade number + bundle grade number | Receives '*ADD' / '*CHG' / '*END' audit rows for every write |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_SET {
        numeric TransactionCodeAlways32
        numeric GradeNumberKey
        numeric BundleGradeNumberKey
        string ApplicantType
        string PaymentOption
        string RecordStatus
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
    }
    MENU_USER_PROFILE {
        string SystemUserID PK
        numeric MenuUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    CHANGE_LOG_ROW {
        string OperationFlag
        string FileID
        string ProgramID
        string KeyFields
        string BeforeImage
        string AfterImage
    }
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE : "priced grade"
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE : "bundled grade"
    EXAM_PAYMENT_SET }o--o| MENU_USER_PROFILE : "audit user from"
    EXAM_PAYMENT_SET }o--o| SCHOOL_USER : "created by"
    EXAM_PAYMENT_SET }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_PAYMENT_SET : "screen header for"
    EXAM_PAYMENT_SET ||--o{ CHANGE_LOG_ROW : "audited by"
```

> **Rendering note:** EXAM_PAYMENT_SET reaches EXAM_GRADE twice (the priced grade and the
> bundle grade) and SCHOOL_USER twice (created-by / updated-by). The payment set key field
> names are not staged; the key shown is the program-side KEYDTL evidence (transaction code
> constant 32 + grade number + bundle grade number). CHANGE_LOG_ROW is written indirectly
> through the CHG001 utility, not by direct file access from SXM687.

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Payment Set (SGMSET)

**Purpose:** The central maintained store: one payment set per exam grade + bundle grade
pair. Add / update (value fields only) / display; the only file written directly by this
module.

> **Gap:** the SGMSET file source is not staged. Fields below provable from SXM687.RPG
> usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Transaction Code (key) | SGPTXN | Numeric (20-position field, value 32) | Key part 1 (inferred) | Hard-coded constant WGPTXN = 32; meaning: Unable to determine from source code |
| Grade Number (key) | SGPNUM | Numeric 6,0 | Key part 2 (inferred) | From the exam grade master's SXMGNU |
| Bundle Grade Number (key) | SGPONM | Numeric 6,0 | Key part 3 (inferred) | From the bundle grade's SXMGNU |
| Applicant Type | SGPTYP | Character 1 | -- | Translated via TBLF04 table 'SXMTYP' |
| Payment Option | SGPOPT | Character 1 | -- | Translated via TBLF04 table 'SZTYPC' |
| Record Status | SGPSTS | Character 1 | -- | Translated via TBLF04 table 'SZSTSF' |
| Created Date | SGPCDT | Numeric 8,0 (YMD) | -- | WSYSDT (system date) at add |
| Created Time | SGPCTI | Numeric 6,0 | -- | TTIME (system time) at add |
| Created By | SGPCID | Numeric 5,0 | -- | INUSR# (from MENUPRF) |
| Updated Date | SGPUDT | Numeric 8,0 (YMD) | -- | WSYSDT at add and every change |
| Updated Time | SGPUTI | Numeric 6,0 | -- | TTIME at add and every change |
| Updated By | SGPUID | Numeric 5,0 | -- | INUSR# at add and every change |

#### 9A.3.2 Exam Grade Master (SGMGRD / KRENAMEXGMGRDL1)

**Purpose:** Register of exam grades. Read-only. Chained by grade code to validate the
entered codes and to resolve grade numbers, codes, and descriptions (both for the priced
grade and the bundle grade).

> **Gap:** the SGMGRD file source is not staged. Fields below provable from SXM687.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (program field WXMGNM / WOMGNM) | Character 8 | PK of the chain (inferred) | The two search/maintenance fields |
| Grade Number | SXMGNU | Numeric 6,0 | -- | Becomes SGPNUM / SGPONM |
| Grade Description | SXMGDS | Character 40 | -- | Displayed as WXMGDS / WOMGDS |
| Grade Name | SXMGNM | Character 8 | -- | Resolved back to the code fields on roll-key loads |

#### 9A.3.3 Menu User Profile Master (MENUPRF)

**Purpose:** Maps the job's system user ID to the school user number used for the audit
stamp. Read-only. Chained on USERID (SDS 254-263); MENUSR -> INUSR# (0 when missing).

> **Gap:** the MENUPRF file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (chain key from USERID) | Character 10 | PK (inferred) | Job user profile name |
| Menu User Number | MENUSR | Numeric 5,0 | -- | Becomes INUSR#, stamped SGPCID / SGPUID |

#### 9A.3.4 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chains 97 resolve the created-by /
updated-by names for display (best effort -- blank when missing).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SGPCID / SGPUID) |
| User Name | SCHNAM | Character 30 | Displayed as Created By / Updated By name |

#### 9A.3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained once (key 1), closed at startup.
Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed row 1 col 18 |
| Screen Title | CTLSCR | Character 78 | Footer row 21 (SCRN1) / 22 (SCRN2) |

#### 9A.3.6 Change Log Row (CHGLOG, written via CHG001)

**Purpose:** Audit trail of every add and change. SXM687 never touches the log file
directly; it calls CHG001 with the row components.

| Business Field Name | Program Field | Type | Notes |
|---|---|---|---|
| File ID | LOGFIL | Character 10 | 'SGMSET' |
| Key Fields | LOGKEY | Character 15 | Grade number concatenated with bundle grade number |
| Program ID | LOGPGM | Character 10 | 'SXM687' |
| Operation Flag | LOGFLD | Character 6-8 | '*ADD  ', '*CHG  ', or '*END    ' (terminator row) |
| Before Image | LBF | Character 40 | Fields concatenated: grade number, bundle grade number, applicant type, payment option, status (blank for adds) |
| After Image | LAF | Character 40 | Same concatenation of the new values |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Set | Exam Grade Master | SGMSET -> SGMGRD | Many-to-one, twice (by grade number) | Confirmed | A payment set joins one priced grade and one bundle grade; both codes are validated against the grade master before any write. |
| R-002 | Exam Payment Set | Menu User Profile Master | SGMSET -> MENUPRF | Many-to-one, read-only | Confirmed | The job user ID resolves to the audit user number stamped on every write. |
| R-003 | Exam Payment Set | School User Master | SGMSET -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | Created-by / updated-by numbers resolve to names for display; missing reference leaves the name blank. |
| R-004 | Exam Payment Set | System Control | SGMSET -> MENUCTL | n/a (screen header) | Confirmed | Screen text read once at startup. No writes. |
| R-005 | Exam Payment Set | Change Log Row | SGMSET -> CHGLOG (via CHG001) | One-to-many, write-only | Confirmed | Every add and change produces '*ADD'/ '*CHG' plus '*END' rows keyed by the grade pair. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Three-part key with constant | KEYDTL = transaction code (always 32) + grade number + bundle grade number; every chain uses this key. |
| Add vs change split | Add mode (indicator 51) writes a full record with fixed transaction 32 and full audit; change mode updates ONLY applicant type, payment option, and status plus the updated audit. Key fields are immutable. |
| Translation-driven validation | A value field is valid only when TBLF04 finds its description in the table (SXMTYP / SZTYPC / SZSTSF); '?' keys fetch the table's first value via TBLF03. |
| Change-log discipline | Two CHG001 calls per operation (operation row + '*END' terminator); before/after images are hand-concatenated field strings. |
| Audit user from MENUPRF | Unlike sibling maintenance modules that receive the user number as a parameter, SXM687CL passes no parameter; the program resolves INUSR# itself from MENUPRF. |
| Roll keys read sequentially | Indicators 88/89 use READ/READPS over SGMSET (not chain), resetting the key window at end of file. |
| Warning popup on missing record | The Cmd07 fall-through path raises DEV500 warning 11 and loops on any key except '1'; purpose beyond the coded behaviour: Unable to determine from source code. |

---

## 10. Validation Rules

| # | Rule | Message | Indicator |
|---|---|---|---|
| 1 | Exam grade must be entered / valid | 01 / 02 | 21 |
| 2 | Bundle exam grade must be entered / valid | 03 / 04 | 22 |
| 3 | Set must not already exist (search screen Cmd07) | 13 (transposed wording) | 21, 22 |
| 4 | Set must not already exist (add mode) | 12 | 21, 22 |
| 5 | Applicant type entered + translates (SXMTYP) | 05 / 06 | 23 |
| 6 | Payment option entered + translates (SZTYPC) | 07 / 08 | 24 |
| 7 | Status entered + translates (SZSTSF) | 09 / 10 | 25 |
| 8 | Missing record at GETREC fallback | 11 (DEV500 warning) | -- |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| KEYDTL | KLIST | Transaction code (32) + grade number + bundle grade number |
| ERR | Table | 13 error message texts (01-13) |
| WGPTXN | Constant | 32 -- the fixed transaction code key part |
| WSYSDT / TTIME | Values | System date (YMD) / system time -- audit stamps |
| INUSR# | Value | Audit user number from MENUPRF |
| LBF / LAF | Values | Before / after change-log images (40 chars) |
| LOGKEY / LOGFIL / LOGPGM / LOGFLD | Values | CHG001 call components |

---

## 12. Database Analysis

### 12.1 SGMSET -- Exam Payment Set (maintained)

Opened UF (updatable), keyed. Operations: CHAIN (Cmd04, validation, GETREC, duplicate,
change re-chain), READ/READPS (roll keys), WRIT (add), UPDAT (change), UNLCK (Cmd01). Key:
transaction 32 + grade number + bundle grade number. Full layout: Unable to determine from
source code (file source not staged); provable fields in 9A.3.1.

### 12.2 SGMGRD / KRENAMEXGMGRDL1 -- Exam Grade Master (read-only)

Opened IF, keyed; logical over RSGMGRD. Chain by grade code fetches SXMGNU, SXMGNM,
SXMGDS. Full layout: Unable to determine from source code.

### 12.3 MENUPRF -- Menu User Profile Master (read-only)

Opened IF, keyed. Chain by system user ID fetches MENUSR -> INUSR#. Full layout: Unable to
determine from source code.

### 12.4 SCHUSR -- School User Master (read-only)

Chains 97 resolve created/updated user numbers to SCHNAM (best effort).

### 12.5 MENUCTL -- System Control (read-only)

Opened, chained key 1, closed at startup.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_SET {
        numeric TransactionCodeAlways32
        numeric GradeNumberKey
        numeric BundleGradeNumberKey
        string ApplicantType
        string PaymentOption
        string RecordStatus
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
    }
    MENU_USER_PROFILE {
        string SystemUserID PK
        numeric MenuUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    CHANGE_LOG_ROW {
        string OperationFlag
        string FileID
        string ProgramID
        string KeyFields
        string BeforeImage
        string AfterImage
    }
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE : "priced grade"
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE : "bundled grade"
    EXAM_PAYMENT_SET }o--o| MENU_USER_PROFILE : "audit user from"
    EXAM_PAYMENT_SET }o--o| SCHOOL_USER : "created by"
    EXAM_PAYMENT_SET }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_PAYMENT_SET : "screen header for"
    EXAM_PAYMENT_SET ||--o{ CHANGE_LOG_ROW : "audited by"
```

---

## 13. Data Flow

1. Menu -> SXM687CL -> SGM580 (authority) -> CALL SXM687 (no parameters).
2. Job user ID -> MENUPRF -> INUSR# (audit stamp).
3. Screen grade codes -> SGMGRDL1 chain -> grade numbers -> KEYDTL -> SGMSET chain.
4. Value fields -> TBLF04 translation (SXMTYP / SZTYPC / SZSTSF) -> validity + description.
5. Validated record -> SGMSET WRIT/UPDAT with audit stamp -> CHG001 change-log rows.
6. Loaded record -> GETREC -> SCHUSR name resolution + DAT507 date conversion -> display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ('SXM687-1')

Title "Exam Payment Set Maintenance-". Fields: exam grade code (input, 8A), bundle exam
grade code (input, 8A), both descriptions (outputs, 40A), grade numbers (outputs, 6Y0
blue). Error field (60A red, row 20). Keys: Cmd01 Return, Cmd02 Srch Exam Grade, Cmd03
Srch Bundle Exam Grade, Cmd04 Srch Exam Payment Set, Cmd05 Print (coded in RPG; not listed
in the SCRN1 footer text), Cmd07 Accept, Cmd09 Add Rec. Roll Up/Roll Down paging.

### 14.2 SCRN2 -- Maintenance Screen ('SXM687-2')

Fields: both grade codes (inputs; protected when indicator 51 off), both grade numbers
(outputs), applicant type / payment option / status (1A inputs, each with a '?' help mark
and a 40A translated-description output), created and updated date/time/by audit rows.
Error field row 21. Keys: Cmd01 Return, Cmd02 Srch Exam Grade, Cmd03 Srch bundle Exam
Grade (when indicator 51), Cmd07 Accept.

---

## 15. Reports

No report is produced by SXM687 itself. Cmd05 calls SXM688CL (payment set print chain).
SXM688CL is not staged; layout: Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (controller) | Available (SCSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SXM508 | Exam grade code search (Cmd02/Cmd03) | Available (staged folder SXM508_Exam_Grade_Enquiry) |
| SXM686 | Exam payment set search popup (Cmd04, flag 'M') | Available (staged folder SXM686_Exam_Payment_Set_Enquiry) |
| SXM688CL | Payment set print (Cmd05) | Not found |
| TBLF03 | Table first-value fetch ('?' help) | Available (MMSRC; staged in _SUBPROGRAMS) |
| TBLF04 | Value translation | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Warning popup (GETREC fallback) | Available (staged in _SUBPROGRAMS) |
| CHG001 | Change-log writer | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Records | Notes |
|---|---|---|
| SXM687FM | SCRN1, SCRN2 | REF(*LIBL/TBLBYR); ROLLUP/ROLLLDOWN on SCRN1 |

---

## 17. Error Handling

Validation failures write ERR-table messages into the screen ERROR field and set field-
highlight indicators (21-25); the screen redisplays. The GETREC fallback path uses DEV500
for a warning popup with a key-driven exit/retry loop. No MONMSG handlers are coded in the
RPG; file errors would surface as job errors -- Unable to determine from source code beyond
the absence of handlers.

---

## 18. Security

SGM580 authority check in the controller: group 'SCH', PRGNM 'SXM687', MINLVL 1; abort on
cancel code <> 'OK'. The audit user number is resolved inside the program from MENUPRF by
job user ID (the controller does not pass it). No further user-level checks inside SXM687.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM687CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> RPG[SXM687]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S508[SXM508 grade search]
    RPG --> S686[SXM686 payment set search]
    RPG --> S688[SXM688CL print -- Not found]
    RPG --> T03[TBLF03 table first value]
    RPG --> T04[TBLF04 translation]
    RPG --> D500[DEV500 warning popup]
    RPG --> CHG[CHG001 change log]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 1 | SXM687CL | Controller -- authority + call |
| 2 | SXM687 | Main RPG |
| 3 | SXM508, SXM686, SXM688CL, DATE10, DAT507, TBLF03, TBLF04, DEV500, CHG001 | Callees |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM687CL] --> RPG[SXM687]
    DSPF[SXM687FM] --> RPG
    RPG --> F1[(SGMSET payment set)]
    RPG --> F2[(SGMGRD grade master)]
    RPG --> F3[(MENUPRF user profiles)]
    RPG --> F4[(SCHUSR users)]
    RPG --> F5[(MENUCTL)]
```

---

## 21. Logical Architecture

Presentation layer: SXM687FM (two screens, function-key routing). Application layer: SXM687
(SCRN1/GETREC/SCR02 tags, subroutines PRINT/INITS2/WRTLOG, ERR table). Data layer: SGMSET
(read/write), SGMGRD/MENUPRF/SCHUSR/MENUCTL (read-only). Utility layer: DATE10, DAT507,
TBLF03, TBLF04, DEV500, CHG001. Search/print delegation: SXM508, SXM686, SXM688CL.
Authority: SGM580 in the controller.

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

The change-log image building (lines 552-573 and 581-627) repeats the same six-field
concatenation pattern twice (add and change) with MOVEL/CAT chains -- verbose and
error-prone but mechanical. The three value-field validation blocks are near-duplicates
(differing only in field, table name, and message numbers).

### 23.2 Notable Patterns

- Indicator 51 doubles as add-mode flag and DSPF protect logic for the key fields.
- The fixed transaction code 32 is set once at initialisation and never changes.
- '?' in value fields is intercepted as a TBLF03 lookup before validation -- a data-entry
  aid pattern.
- Roll keys use sequential READ over the keyed file rather than chain-from-key.

### 23.3 Missing Documentation

No change-log header beyond the creation block (08/08/2016, Janice Tay). SXM688CL and the
SGMSET/MENUPRF file definitions are not staged. The TBLBYR reference on the DSPF is
unexplained.

### 23.4 Commented-out / Removed Code and Latent Defects

- No commented-out code blocks found in the staged RPG.
- Latent defect: message 13 ("Exam payment set does not exist in table.") is raised when
  the chain FINDS a record (search-screen Cmd07 path, lines 225-230); the wording is
  transposed against the condition. Documented verbatim; not corrected.
- Latent quirk: the Cmd07 fall-through with valid grades and no record enters the DEV500
  warning loop (message 11 mentions "before pressing Cmd 05"), which retries the chain on
  any key except '1' -- the intended flow is not determinable from source.
- Cmd05 (print) is coded in the RPG but has no footer text on SCRN1; SCRN2 lists "Cmd 05 =
  Copy" nowhere -- the print command is discoverable only from the RPG handler.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SGMSET | UF (read/write) | Not found (definition not staged; usage from SXM687.RPG) |
| SGMGRD + KRENAMEXGMGRDL1 | IF (chain) | Not found (definition not staged) |
| MENUPRF | IF (chain) | Not found (definition not staged) |
| SCHUSR | IF (chain) | Available (staged reference in _SUBPROGRAMS) |
| MENUCTL | IF (chain key 1) | Available (CTLSRC) |
| CHGLOG | Written via CHG001 (no direct F-spec) | Not found (definition not staged; utility-managed) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM687CL | Available (staged, this folder) |
| SXM687 | Available (staged, this folder) |
| SXM687FM | Available (staged, this folder) |
| SXM508 | Available (staged folder SXM508_Exam_Grade_Enquiry) |
| SXM686 | Available (staged folder SXM686_Exam_Payment_Set_Enquiry) |
| SXM688CL | Not found |
| SGM580 | Available (SCSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| TBLF03 | Available (MMSRC; staged in _SUBPROGRAMS) |
| TBLF04 | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Available (staged in _SUBPROGRAMS) |
| CHG001 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM687FM | Available (staged, this folder) |

### A.4 Printer Files

None used directly by SXM687 (printing delegated to SXM688CL).

### A.5 Summary

6 database files touched (1 written directly: SGMSET; CHGLOG via utility), 12 callee
programs (1 Not found: SXM688CL), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM687CL.CLP | 26 | 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\SXM687CL.CLP |
| SXM687.RPG | 726 | 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\SXM687.RPG |
| SXM687FM.DSPF | 167 | 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\SXM687FM.DSPF |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 SXM687CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Authority check (PRGNM 'SXM687') | BIBASSRC/SCSRC |
| SXM687 | Main program (no parameters) | This folder |

### D.2 SXM687 (9 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Screen date with century | BIBASSRC/CTLSRC |
| DAT507 | Date conversion | BIBASSRC/CTLSRC |
| SXM508 | Grade search (Cmd02/Cmd03) | SXM508_Exam_Grade_Enquiry |
| SXM686 | Payment set search (Cmd04) | SXM686_Exam_Payment_Set_Enquiry |
| SXM688CL | Print (Cmd05) | Not found |
| TBLF03 | '?' table first value | _SUBPROGRAMS\TBLF03.rpg |
| TBLF04 | Value translation | _SUBPROGRAMS\TBLF04.rpg |
| DEV500 | Warning popup (GETREC fallback) | _SUBPROGRAMS\DEV500.rpg |
| CHG001 | Change-log writer | _SUBPROGRAMS\CHG001.rpg |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Called programs (CLP) | 2 |
| Called programs (RPG) | 9 |
| Database files accessed | 6 (1 written directly: SGMSET) |
| Error messages | 13 |
| Commented-out code blocks | None found |

---

*End of SXM687 Complete Functional Specification -- Business View v2.0*
*All statements traced to staged source: SXM687CL.CLP, SXM687.RPG, SXM687FM.DSPF*
*Document standard: Business View v2 | December 2026*