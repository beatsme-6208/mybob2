# SXM693 -- Exam Advice Comments Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S463 -- Exam Advice Comments Maintenance
> **Program:** SXM693 (main), SXM693FM (display file) -- NO CLP wrapper
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\
> **Authorisation:** No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling menu and IBM i object authority.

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

The Exam Advice Comments Maintenance module maintains the Exam Comments master (SXMCMM):
the advice comments attached to an exam, keyed by exam number + comment number + comment
group 1 + comment group 2 (the two group key parts were added by the 2022-02-22 change).
Each record carries a 180-character description (upper-case enforced) and a record status,
both validated against translation tables (SXCGP1, SXCGP2, SZSTSF).

The module supports: searching an existing comment (via the SXM694 enquiry popup or direct
key entry), viewing a comment with translated descriptions and audit trail, adding a new
comment (full validation, duplicate rejection), and changing the description and status of
an existing comment (with a validation-date stamp when the status is set to 'I'). A print
command delegates to SXM688CL. The module has NO CLP wrapper and writes NO change-log
entries -- its audit is limited to the record's own created/updated/validation fields.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM693.RPG | OPM RPG main program -- screens, validation, file I/O | 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\SXM693.RPG |
| SXM693FM.DSPF | Display file -- SCRN1 (search), SCRN2 (maintenance) | 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\SXM693FM.DSPF |
| (no CLP) | No controller staged -- direct menu/job call | -- |

### 1.2 Scope

In scope: the comment lifecycle (search, view, add, change), table-driven validation,
duplicate rejection, roll-key paging, print hand-off. Out of scope: internals of
SXM694/SXM505/SXM688CL/TBLF03/TBLF04/DEV500 and the print layout.

---

## 2. Program Overview

### 2.1 SXM693 -- Exam Advice Comments Maintenance (main RPG)

OPM RPG, created 02/11/2021 (Janice Tay); Yamaha Req "Exam Comments Maintenance";
change 100222 (2022-02-22, TAYLH): "Add Group1 & Group2 as part of key". No CLP wrapper;
called directly. No parameters. Files: MENUCTL (IF), MENUPRF (IF, keyed), SCHUSR (IF,
keyed), SGMEXM (IF, keyed), SGMEXML1 (IF, keyed -- logical over RSGMEXM renamed
KRENAMEXGMEXML1), SXMCMM (UF, keyed -- the maintained file). Calls: DATE10, DAT507,
SXM505, SXM694, SXM688CL, TBLF03, TBLF04, DEV500. Subroutines: PRINT, INITS2. Flow:
SCRN1 (search) -> GETREC (display existing) / SCR02 (maintenance: add or change) -> back.

### 2.2 SXM693FM -- Display File

SCRN1 ('SXM693-1'): exam code (WXMSNM, 8A), exam name/number outputs, exam comment number
(WXCMM#, 6Y0), comment group 1/2 (WXCGP1/WXCGP2, 6A), error field, keys Cmd01/02/03/07/09,
ROLLUP(88)/ROLLDOWN(89); footer also advertises a Cmd04 that is not programmed. SCRN2
('SXM693-2'): exam code / comment number / group 1 / group 2 (protected unless indicator
51 add mode; '?' help marks on the groups in add mode), description (180A, CHECK(LC)),
status (1A with '?'), created/updated audit rows (view mode only), error field, keys
Cmd01/02(51)/07. Device carries REF(*LIBL/TBLBYR).

---

## 3. Functional Specification

### 3.1 SXM693 -- Initialisation

CALL DATE10 -> SCDATE (screen date with century); DAT507 -> WSYSDT (system date YMD);
TIME -> TTIME. OPEN/CHAIN(1)/CLOSE MENUCTL. CHAIN MENUPRF by USERID (job user ID) ->
INUSR# = MENUSR (0 when missing). KCMM KLIST = WXCEX# + WXCMM# + WXCGP1 + WXCGP2. Key
fields cleared; INITS2; indicator 51 off; open SCRN1.

### 3.2 SXM693 -- Search Screen (SCRN1)

Cmd01 ends. Cmd02: SXM505 exam code search; result chained on SGMEXML1 to resolve exam
name + number (blank/failed chain clears silently). Cmd03: SXM694 comments search (four
key parts passed); zero return cancels; otherwise loads the key and resolves the exam name
via SGMEXM chain. Cmd05: EXSR PRINT -> CALL SXM688CL; return. Cmd09: clear keys, INITS2,
indicator 51 on, SCR02 (add mode). Roll 88/89: READ/READPS over SXMCMM with key-window
resets; resolve exam name; stay on SCRN1. Validation on Enter: exam code mandatory+valid
(01/02, ind 21), comment number non-zero (03, ind 22), four-part key must find an existing
record (04 otherwise, ind 21+22); non-Cmd07 redisplays; Cmd07 falls through to GETREC.
Cmd04 is advertised in the footer but has no CF04 key and no handler -- inert.

### 3.3 SXM693 -- GETREC (Display Existing Record)

Chain SXMCMM on KCMM (9998). Not found: DEV500 warning popup (message 11 "Determine who
is using exam comments B4 pressing Cmd 05.") with key-'1' exit / retry loop. Found (N99):
indicator 51 off (view mode); resolve exam name via SGMEXM chain; copy groups, description,
status; translate group 1 (SXCGP1), group 2 (SXCGP2), status (SZSTSF) via TBLF04 (missing
translation -> blank description); convert created/updated dates YMD -> DMY (DAT507);
resolve user numbers to names via SCHUSR (best effort). Open SCR02.

### 3.4 SXM693 -- SCR02 Validation (Cmd07)

Add mode (indicator 51): exam code mandatory+valid (01/02), comment number non-zero (03),
group 1 mandatory (05) + '?' help (TBLF03 SXCGP1) + must translate (06, TBLF04 SXCGP1),
group 2 mandatory (07) + '?' help (TBLF03 SXCGP2) + must translate (08, TBLF04 SXCGP2),
duplicate at key -> message 12 (ind 21+22). Then (both modes): description mandatory (13,
ind 25); status mandatory (09) + '?' help (TBLF03 SZSTSF) + must translate (10, TBLF04
SZSTSF), ind 26.

### 3.5 SXM693 -- Write and Change

Add (indicator 51): fill buffer (SXCEX#, SXCMM#, SXCGP1, SXCGP2, SXCDSC, SXCSTS, audit =
WSYSDT/TTIME/INUSR# on both created and updated), WRIT RSXMCMM, INITS2, then GOTO SCR01
(the search screen redisplays -- the screen does NOT stay open). Change (indicator 51
off): re-chain; when found, move group 1, group 2, description, status into the buffer
(groups are screen-protected in this mode), restamp updated audit, and -- only when status
= 'I' -- stamp SXCVDT/SXCVTI/SXCVID with the same values; UPDAT RSXMCMM; GOTO SCR01.
No change-log write exists in this module.

---

## 4. Logical Application Structure

Single RPG program, two screens, two subroutines (PRINT, INITS2), one ERR table (13
messages). Control flow: SCRN1 loop with tags GETREC and SCR02; indicator 51 distinguishes
add mode from view/change mode.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu/job calls SXM693 directly (no CLP; authorisation by menu + object authority).
2. Startup: screen date, system date, system time, screen text, audit user number from
   MENUPRF.
3. Search screen: enter or search the exam code (Cmd02/SXM505) and the comment key
   (Cmd03/SXM694); roll keys page through the file; Cmd09 starts an add.
4. Enter/Cmd07 validates the key and requires the record to exist; GETREC loads it in
   view/change mode.
5. Maintenance screen (add): enter keys, groups, description, status; Cmd07 validates and
   writes the record; returns to the search screen.
6. Maintenance screen (view/change): only description and status editable; Cmd07
   re-validates and updates in place; returns to the search screen.
7. Cmd05 prints via SXM688CL; Cmd01 returns/exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu or job call - no CLP] --> C[Init screen date, audit user from MENUPRF]
    C --> D[Search screen SCRN1]
    D --> E{Key chosen}
    E -- Cmd01 --> Z[End program]
    E -- Cmd02 --> F[SXM505 exam code search, resolve name and number] --> D
    E -- Cmd03 --> G[SXM694 comments search, load key parts] --> D
    E -- Cmd05 print --> J[Call SXM688CL] --> D
    E -- Cmd09 add --> K[Clear, add mode] --> I[Maintenance screen SCRN2]
    E -- plain Enter --> L{Key valid and record exists}
    L -- errors --> D
    L -- Cmd07 found --> H[GETREC load record, view mode] --> I
    I --> N{Cmd}
    N -- Cmd01 --> O[Unlock file] --> D
    N -- Cmd07 add mode --> P{Validate code, number, groups, duplicate, desc, status}
    P -- fail --> I
    P -- pass --> Q[Write record, return to search] --> D
    N -- Cmd07 change mode --> R{Validate desc and status}
    R -- fail --> I
    R -- pass --> S[Update record, stamp validation when status I, return to search] --> D
```

---

## 6. Decision Logic

### 6.1 Exam Code Validation (Both Screens)

Blank -> message 01 (ind 21); chain SGMEXML1 failure -> message 02 (ind 21). Success
resolves the exam number used in KCMM.

### 6.2 Existence Checks

Search screen Enter: record must EXIST at the key, else message 04 (ind 21+22). Add mode:
record must NOT exist, else message 12 (duplicate, ind 21+22). Change mode: record must
still exist at the re-chain (silent skip when it vanished). GETREC fallback: not found ->
DEV500 warning 11 loop.

### 6.3 Coded Field Validation

Each of group 1 / group 2 / status: blank -> mandatory message (05/07/09); TBLF04
translation failure -> invalid message (06/08/10). '?' -> TBLF03 first-value suggestion.
Description: blank -> message 13 (ind 25).

### 6.4 Add vs Change

Indicator 51 on -> full write with full audit. Off -> update of description/status (plus
re-moved protected group fields) with updated-audit restamp; validation stamp added only
when status = 'I'.

---

## 7. State Transitions

| State | Entry | Exit | Notes |
|---|---|---|---|
| Search screen (SCRN1) | Startup, post-write returns | Cmd02/03/05/09/rolls | Validation on Enter |
| View/change mode (SCRN2) | GETREC found record | Cmd01 -> SCR01; Cmd07 -> change | Indicator 51 off; keys protected |
| Add mode (SCRN2) | Cmd09 | Cmd07 -> write -> SCR01; Cmd01 -> SCR01 | Indicator 51 on |
| Warning loop | GETREC not found | Key '1' -> SCR01; other keys retry | DEV500 popup, message 11 |

---

## 8. Business Rules

### BR-001: No CLP Wrapper -- Authorisation Is Delegated to the Menu

No CL controller is staged for this module. The RPG is called directly; authorisation is
enforced by the calling menu and IBM i object authority. The program takes the user
identity from the job itself: it reads the job's system user ID (SDS positions 254-263),
chains the Menu User Profile Master (MENUPRF), and takes MENUSR as the user number INUSR#
(0 when the chain fails). MENUCTL is opened, chained once (key 1), and closed at startup
for screen text.

Source: no CLP in 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\; SXM693.RPG
lines 21-26 (SDS fields TERMID/USERID), lines 43-49 (MENUCTL chain, MENUPRF chain ->
INUSR#).

### BR-002: Exam Code and Comment Number Identify a Comment

The search screen holds an exam code short name (WXMSNM, 8 chars), the exam comment number
(WXCMM#, 6,0), and the two comment group codes (WXCGP1, WXCGP2, 6 chars each). Cmd02
searches the exam code via SXM505 and resolves the exam name (WXMNAM) and exam number
(WXCEX#) by chaining the Exam Master logical (SGMEXML1, renamed KRENAMEXGMEXML1) on the
short name; a blank search result or a failed chain silently clears the name/number. Cmd03
calls the Exam Comments enquiry program SXM694, passing the current key parts; when SXM694
returns a selection (both exam number and comment number non-zero), the key parts are
loaded and the exam name is resolved by chaining the Exam Master (SGMEXM) on the exam
number.

Source: SXM693.RPG lines 76-88 (Cmd02 handler), lines 91-113 (Cmd03 handler); F-spec
lines 14-16 (SGMEXM + SGMEXML1/KRENAMEXGMEXML1). SXM505 Not found in staging; SXM694
staged in 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry.

### BR-003: The Comment Key Is a Four-Part Key (Groups Added 2022-02-22)

The KCMM key list is: exam number (WXCEX#) + exam comment number (WXCMM#) + comment group
1 (WXCGP1) + comment group 2 (WXCGP2). The program header records the 100222 (2022-02-22,
TAYLH) change "Add Group1 & Group2 as part of key" -- before that date the key was the
exam number + comment number only. All chains (search validation, GETREC, duplicate
check, change re-chain) use this four-part key.

Source: SXM693.RPG lines 51-55 (KCMM KLIST, 10022C lines), header change note line 8.

### BR-004: Enter on the Search Screen Requires the Comment to Exist

On Enter, the exam code must be non-blank (message 01 "Exam code must be entered.",
indicator 21) and must resolve through SGMEXML1 (message 02 "Exam code is not valid.",
indicator 21). The comment number must be non-zero (message 03 "Comment# must be entered.",
indicator 22). The four-part key is then chained against SXMCMM: when NO record exists,
message 04 "Comment for the exam code is not valid." is raised (indicators 21, 22) -- the
Enter path is a view path and requires the record to exist. A plain Enter that is not
Cmd07 redisplays the search screen; Cmd07 with an existing record falls through to GETREC.

Source: SXM693.RPG lines 188-222 (validation), lines 221-222 (NKG / GOTO SCR01); error
table lines 603-615.

### BR-005: Cmd05 -- Print (Delegates to SXM688CL)

Cmd05 runs subroutine PRINT, which calls SXM688CL, then returns to the search screen. The
subroutine banner comment reads "PRINT -- Print Exam Payment Set" and the callee is the
same SXM688CL used by the payment set module -- a copy/paste reuse; what SXM688CL actually
prints for this module: Unable to determine from source code (program not staged).

Source: SXM693.RPG lines 115-118 (Cmd05 handler), lines 561-565 (PRINT subroutine); SXM688CL
Not found in staging.

### BR-006: Cmd09 -- Add Rec Opens the Maintenance Screen in Add Mode

Cmd09 clears the exam code, exam name, comment number, exam number, and both group codes,
initialises the screen-2 variables (subroutine INITS2), turns ON indicator 51 (add mode),
and opens the maintenance screen (SCRN2). Note: the handler comment reads "CMD 05" -- a
copy/paste artifact; the handler is keyed on indicator KI (Cmd09).

Source: SXM693.RPG lines 121-131 (Cmd09 handler, comment quirk line 121); INITS2
subroutine lines 569-600.

### BR-007: Roll Keys Page Through the Comment File

ROLLUP (indicator 88) reads the next SXMCMM record (READ; on end-of-file the key is reset
to low-values, SETLL, and read again); ROLLDOWN (indicator 89) uses READPS/SETGT with a
high-values reset (after which the key fields are cleared to zeros/blanks before the
record is loaded). Each loaded record copies exam number, comment number, and both group
codes from the record and resolves the exam name via an SGMEXM chain (best effort). The
screen stays on SCRN1.

Source: SXM693.RPG lines 134-155 (indicator 88), lines 157-184 (indicator 89).

### BR-008: Cmd04 Is Advertised but Not Programmed

The SCRN1 footer prints "Cmd 04 = Srch Exam Comments" (line 68 of the DSPF), but the
display file defines no CF04 key on SCRN1 and the RPG has no handler for the Cmd04
indicator -- pressing Cmd04 does nothing. A template leftover (the sibling payment set
module uses Cmd04 for its search popup); documented verbatim, flagged as a latent defect.

Source: SXM693FM.DSPF SCRN1 keys lines 14-20 (CF01/02/03/07/09 only), footer line 68;
SXM693.RPG (no KD/Cmd04 handler).

### BR-009: A Found Record Is Displayed With Translated Descriptions and Audit Trail

When the comment record is found (GETREC, chain indicator 9998), the program: sets view
mode (indicator 51 off); resolves the exam number to the exam code/name via the Exam
Master (SGMEXM chain); copies the group codes, description, and status from the record;
translates the three coded fields through TBLF04 -- group 1 (table 'SXCGP1'), group 2
(table 'SXCGP2'), status (table 'SZSTSF') -- a missing translation leaves the description
blank; converts created/updated dates YMD -> DMY (DAT507) and resolves the created/updated
user numbers to names via the School User Master (SCHUSR, best effort -- blank when
missing). The maintenance screen then opens in view/change mode. When the record is NOT
found (race with the earlier chain), the program raises the DEV500 warning popup (message
11 "Determine who is using exam comments B4 pressing Cmd 05.") and loops: key '1' returns
to the search screen, any other key retries the chain.

Source: SXM693.RPG lines 225-244 (GETREC / DEV500 loop), lines 247-328 (N99 display
block); TBLF04 calls lines 260-297; DAT507 lines 303-307, 318-322; SCHUSR chains lines
311-312, 326-327.

### BR-010: Cmd01 Returns to the Search Screen and Unlocks the File

On Cmd01 the program unlocks SXMCMM (UNLCK) and returns to the search screen. In view
mode (indicator 51 off) the display file protects the exam code, comment number, and both
group fields (N51 DSPATR(PR)); only the comment description and the status are editable.
The '?' help marks beside the group fields appear only in add mode (indicator 51).

Source: SXM693.RPG lines 338-341; DSPF SCRN2 lines 111, 123, 135, 138, 155, 158 (N51
protect / 51 '?' marks).

### BR-011: Add-Mode Validation of the Exam Code and Comment Number

In add mode (indicator 51) the exam code must be non-blank (message 01, indicator 21) and
resolve through SGMEXML1 (message 02); the comment number must be non-zero (message 03,
indicator 22).

Source: SXM693.RPG lines 344-369 (Do 51 validation).

### BR-012: The Comment Groups Must Be Entered and Must Translate

Group 1 (WXCGP1): blank -> message 05 "Comment group 1 must be entered." (indicator 23);
'?' -> TBLF03 for table 'SXCGP1' (blank value factor; falls back to the previously entered
group 1 value XXCGP1 when the table is empty); a non-blank value must translate through
TBLF04 table 'SXCGP1' or message 06 (indicator 23); the successful value is saved to XXCGP1.
Group 2 (WXCGP2): identical pattern with table 'SXCGP2', messages 07/08 (indicator 24),
fallback XXCGP2. Quirk: the group-2 blank branch clears WXCG1T (the GROUP 1 description)
instead of WXCG2T -- a copy/paste artifact; documented verbatim, flagged as a latent
defect.

Source: SXM693.RPG lines 372-457 (group 1 lines 372-413, group 2 lines 416-457; quirk
line 418); DSPF '?' marks lines 138, 158.

### BR-013: Add Mode Rejects a Duplicate Comment

If a comment record already exists at the four-part key, message 12 "This exam comment
no. for this exam code already exist." is raised (indicators 21, 22) and the screen
redisplays.

Source: SXM693.RPG lines 458-465.

### BR-014: The Description and Status Are Mandatory; the Status Must Translate

Comment description (WXCDSC, 180 chars, CHECK(LC) forced upper case): blank -> message 13
"Comment description must be entered." (indicator 25). Status (WXCSTS): blank -> message 09
"Rec status must be entered." (indicator 26); '?' -> TBLF03 for table 'SZSTSF' (current
value factor; fallback XXCSTS); a non-blank value must translate through TBLF04 table
'SZSTSF' or message 10 (indicator 26). Both fields are validated in add AND change mode.

Source: SXM693.RPG lines 467-513 (description 467-472, status 474-513); DSPF lines 143-148
(status '?' mark line 146), 188-192 (description CHECK(LC)).

### BR-015: Add Writes the Record With Full Audit and Returns to the Search Screen

On Cmd07 in add mode, the record buffer is filled: exam number, comment number, both group
codes, description, status, created and updated date/time/user = system date (WSYSDT via
DAT507 from DATE10), system time (TTIME), and INUSR# (from MENUPRF). The record is written
(WRIT RSXMCMM), INITS2 re-initialises the screen variables, and the program returns to the
search screen (SCR01) -- unlike the payment set module, the screen does NOT stay open for
the next add.

Source: SXM693.RPG lines 517-534 (write block), line 556 (GOTO SCR01).

### BR-016: Change Mode Updates the Editable Fields and Stamps Validation When Status Is 'I'

When the screen was opened in view mode (indicator 51 off) and Cmd07 is pressed, the
program re-chains the record; when still found, group 1, group 2, description, and status
are moved into the buffer (the group fields are screen-protected in this mode, so they
carry their existing values), the updated date/time/user are restamped (WSYSDT / TTIME /
INUSR#), and -- only when the status field equals 'I' -- the validation date/time/user
(SXCVDT / SXCVTI / SXCVID) are stamped with the same values. The record is updated (UPDAT
RSXMCMM) and the screen returns to the search screen. The key fields and the created audit
are never changed. The business meaning of status value 'I': Unable to determine from
source code (the SZSTSF table is not staged).

Source: SXM693.RPG lines 536-556 (N51 change block; status-'I' stamp lines 547-551).

### BR-017: No Change Log Is Written

SXM693 calls no change-log utility (no CHG001) -- there is no WRTLOG subroutine and no
log call anywhere in the source. The only audit of a comment's history is the record's own
created/updated (and validation) fields. Compared with sibling maintenance modules that
write before/after images to a change log, this module's audit trail is thinner; the
reason: Unable to determine from source code.

Source: SXM693.RPG (absence of CHG001/WRTLOG); contrast: the payment set module writes
'*ADD'/'*CHG'/'*END' rows via CHG001.

### BR-018: Translation Tables Are Resolved at Display and Validation Time

Descriptions for group 1 / group 2 / status come from TBLF04 (tables SXCGP1 / SXCGP2 /
SZSTSF) -- at display time (GETREC) and at validation time (the description is refreshed
on every successful Enter). The '?' help keys use TBLF03 to fetch the first value of the
same tables. The DSPF carries REF(*LIBL/TBLBYR) -- a reference to the TBLBYR object; its
role beyond the reference: Unable to determine from source code.

Source: SXM693.RPG lines 260-297, 380-413, 424-457, 482-513; DSPF line 6.

---

## 9. User Stories

### US-001 | Reach the Exam Comments Through the Menu

**As a** School administration user,
**I want to** open the Exam Advice Comments Maintenance from the menu,
**so that** I can search and maintain exam comments.

**Acceptance Criteria**

- Given I select the module from the menu, then the program is called directly (no CLP
  wrapper); authorisation is enforced by the calling menu and IBM i object authority
  (BR-001).
- Given the module opens, then the exam code, comment number, and group fields are blank
  and the screen shows the current system date/time (BR-001, BR-002).
- Given the audit identity, then the user number is taken from the Menu User Profile Master
  (MENUPRF) by job user ID and stamped on every written record (BR-001).

**Business Rules Covered:** BR-001, BR-002

### US-002 | Search for an Existing Exam Comment

**As a** Exam administration user,
**I want to** search for an exam comment by exam code and comment number,
**so that** I can view or change its description and status.

**Acceptance Criteria**

- Given I press Cmd02, then the exam code search (SXM505) fills the exam code; the exam
  name and number resolve from the exam master logical; a blank result clears silently
  (BR-002).
- Given I press Cmd03, then the exam comments search (SXM694) fills the key parts
  (exam number, comment number, both groups); a zero return cancels the search
  (BR-002).
- Given I press Cmd07 with valid keys, then the exam code is validated (messages 01/02),
  the comment number must be non-zero (message 03), and the four-part key must find an
  existing record (message 04 otherwise); the record opens in view/change mode with
  translated descriptions and the audit trail (BR-004, BR-009).
- Given the Roll Up / Roll Down keys, then the program pages through comment records,
  resolving the exam name for the record landed on (BR-007).
- Given I press Cmd04, then nothing happens -- the key is advertised in the footer but not
  programmed (BR-008, flagged defect).

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-007, BR-008, BR-009

### US-003 | Add a New Exam Comment

**As a** Exam administration user,
**I want to** create an exam comment for an exam code with its group codes, description,
and status,
**so that** the exam has advice content.

**Acceptance Criteria**

- Given I press Cmd09, then the screen clears into add mode (indicator 51) (BR-006).
- Given I enter the exam code and comment number and press Cmd07, then the exam code must
  be non-blank and resolve (messages 01/02), the comment number non-zero (message 03)
  (BR-011).
- Given the group fields, then group 1 and group 2 must each be entered and must translate
  through tables SXCGP1 / SXCGP2 (messages 05-08); the '?' key beside each field offers the
  table's first value as a suggestion (BR-012).
- Given a comment already exists at the four-part key, then message 12 is raised
  (BR-013).
- Given the description and status, then the description must be entered (message 13,
  upper-case enforced) and the status must be entered and translate through SZSTSF
  (messages 09/10) (BR-014).
- Given all checks pass, then the record is written with full created/updated audit
  (system date, time, my user number) and the program returns to the search screen
  (BR-015). No change-log entry is written (BR-017).

**Business Rules Covered:** BR-006, BR-011, BR-012, BR-013, BR-014, BR-015, BR-017

### US-004 | Change the Description or Status of an Existing Comment

**As a** Exam administration user,
**I want to** change the comment description or status of an existing comment,
**so that** advice content can be corrected or a comment deactivated/reactivated.

**Acceptance Criteria**

- Given a record opened in view mode, then the exam code, comment number, and both group
  fields are protected and only the description and status can be edited (BR-010).
- Given I press Cmd07, then the description and status are re-validated (messages 09/10/13);
  the record is re-chained and updated with the description, status, and the updated audit
  stamp; when the status equals 'I', the validation date/time/user fields are also stamped
  (BR-014, BR-016).
- Given Cmd01, then the file is unlocked and the search screen redisplays without changes
  (BR-010).

**Business Rules Covered:** BR-010, BR-014, BR-016, BR-017

### US-005 | Print the Exam Comments Listing

**As a** Exam administration user,
**I want to** print the exam comments from this module,
**so that** I have a paper record of current comment content.

**Acceptance Criteria**

- Given I press Cmd05, then SXM688CL is called and control returns to the search screen
  (BR-005).
- Given the print program is not staged (and its banner names the payment set print),
  then the report layout: Unable to determine from source code.

**Business Rules Covered:** BR-005

### US-006 | Exit the Module

**As a** Exam administration user,
**I want to** close the module at any time,
**so that** I can return to the menu.

**Acceptance Criteria**

- Given I press Cmd01 on the search screen, then the program ends.
- Given I press Cmd01 on the maintenance screen, then the record file is unlocked and the
  search screen redisplays (BR-010).

**Business Rules Covered:** BR-004, BR-010

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Advice Comments Maintenance (SXM693) -- no CLP wrapper
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMCMM, SGMEXM (KRENAMEXGMEXML1 logical), MENUPRF, MENUCTL, SCHUSR
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Five database files are accessed directly by the SXM693 module. There is NO change-log
file -- unlike sibling maintenance modules, this program writes no change-log rows. The
central entity is the **Exam Comment** (SXMCMM -- the maintained file, keyed by exam
number + comment number + comment group 1 + comment group 2). The **Exam Master** (SGMEXM
via logical KRENAMEXGMEXML1) resolves exam short names to exam numbers and back. The
**Menu User Profile Master** (MENUPRF) supplies the audit user number. System Control
(MENUCTL) provides screen text; the **School User Master** (SCHUSR) resolves audit user
numbers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Comment | SXMCMM | SCSRC | Exam Number + Comment Number + Group 1 + Group 2 (KCMM KLIST) | Central -- add / update / display one comment per key |
| Exam Master | SGMEXM (logical KRENAMEXGMEXML1 over RSGMEXM) | SCSRC | Short name (KRENAMEXGMEXML1 chain) / Exam Number (SGMEXM chain) | Validates the exam code; resolves exam number, name, and short name |
| Menu User Profile Master | MENUPRF | SCSRC (definition not staged) | System user ID | Supplies MENUSR -> INUSR#, the audit user number |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_COMMENT {
        numeric ExamNumberKey
        numeric CommentNumberKey
        string CommentGroup1Key
        string CommentGroup2Key
        string CommentDescription
        string RecordStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
        numeric ValidatedDate
        numeric ValidatedTime
        numeric ValidatedBy
    }
    EXAM_MASTER {
        string ExamShortName PK
        numeric ExamNumber
        string ExamName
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
    EXAM_COMMENT }o--|| EXAM_MASTER : "exam number"
    EXAM_COMMENT }o--o| MENU_USER_PROFILE : "audit user from"
    EXAM_COMMENT }o--o| SCHOOL_USER : "created by"
    EXAM_COMMENT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_COMMENT : "screen header for"
```

> **Rendering note:** EXAM_COMMENT reaches EXAM_MASTER once (by exam number) and
> SCHOOL_USER twice (created-by / updated-by). The comment key field names are not staged;
> the key shown is the program-side KCMM evidence (exam number + comment number + group 1
> + group 2, the two group parts added by the 2022-02-22 change). No change-log entity
> exists for this module.

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Comment (SXMCMM)

**Purpose:** The central maintained store: one comment per exam number + comment number +
group 1 + group 2. Add / update (description, status, and -- in add mode -- the group
codes) / display; the only file written directly by this module.

> **Gap:** the SXMCMM file source is not staged. Fields below provable from SXM693.RPG
> usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number (key) | SXCEX# | Numeric 6,0 | Key part 1 (inferred) | From the exam master's SXMNUM |
| Comment Number (key) | SXCMM# | Numeric 6,0 | Key part 2 (inferred) | Entered or returned by the SXM694 search |
| Comment Group 1 (key) | SXCGP1 | Character 6 | Key part 3 (inferred, added 2022-02-22) | Translated via TBLF04 table 'SXCGP1' |
| Comment Group 2 (key) | SXCGP2 | Character 6 | Key part 4 (inferred, added 2022-02-22) | Translated via TBLF04 table 'SXCGP2' |
| Comment Description | SXCDSC | Character 180 | -- | CHECK(LC) upper-case entry on screen |
| Record Status | SXCSTS | Character 1 | -- | Translated via TBLF04 table 'SZSTSF'; value 'I' triggers the validation stamp |
| Created Date | SXCCDT | Numeric 8,0 (YMD) | -- | WSYSDT (system date) at add |
| Created Time | SXCCTI | Numeric 6,0 | -- | TTIME (system time) at add |
| Created By | SXCCID | Numeric 5,0 | -- | INUSR# (from MENUPRF) |
| Updated Date | SXCUDT | Numeric 8,0 (YMD) | -- | WSYSDT at add and every change |
| Updated Time | SXCUTI | Numeric 6,0 | -- | TTIME at add and every change |
| Updated By | SXCUID | Numeric 5,0 | -- | INUSR# at add and every change |
| Validated Date | SXCVDT | Numeric 8,0 (YMD) | -- | Stamped ONLY when status = 'I' (meaning of 'I': Unable to determine from source code) |
| Validated Time | SXCVTI | Numeric 6,0 | -- | Same condition as Validated Date |
| Validated By | SXCVID | Numeric 5,0 | -- | Same condition as Validated Date |

#### 9A.3.2 Exam Master (SGMEXM / KRENAMEXGMEXML1)

**Purpose:** Register of exams. Read-only. Chained two ways: by short name (SGMEXML1,
renamed KRENAMEXGMEXML1) to resolve the exam number, and by exam number (SGMEXM) to
resolve the short name and name for display.

> **Gap:** the SGMEXM file source is not staged. Fields below provable from SXM693.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Short Name | SXMSNM (program field WXMSNM) | Character 8 | PK of the KRENAMEXGMEXML1 chain (inferred) | The search/maintenance code field |
| Exam Number | SXMNUM | Numeric 6,0 | -- | Becomes SXCEX#; SGMEXM chained by it |
| Exam Name | SXMNAM | Character 40 | -- | Displayed as WXMNAM |

#### 9A.3.3 Menu User Profile Master (MENUPRF)

**Purpose:** Maps the job's system user ID to the school user number used for the audit
stamp. Read-only. Chained on USERID (SDS 254-263); MENUSR -> INUSR# (0 when missing).

> **Gap:** the MENUPRF file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (chain key from USERID) | Character 10 | PK (inferred) | Job user profile name |
| Menu User Number | MENUSR | Numeric 5,0 | -- | Becomes INUSR#, stamped SXCCID / SXCUID / SXCVID |

#### 9A.3.4 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chains 97 resolve the created-by /
updated-by names for display (best effort -- blank when missing).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXCCID / SXCUID) |
| User Name | SCHNAM | Character 30 | Displayed as Created By / Updated By name |

#### 9A.3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained once (key 1), closed at startup.
Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed row 1 col 18 |
| Screen Title | CTLSCR | Character 78 | Footer row 21 (SCRN1) / 22 (SCRN2) |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Comment | Exam Master | SXMCMM -> SGMEXM | Many-to-one (by exam number) | Confirmed | A comment belongs to one exam; the exam code is validated against the master (by short name) before any write, and the exam number is the first key part. |
| R-002 | Exam Comment | Menu User Profile Master | SXMCMM -> MENUPRF | Many-to-one, read-only | Confirmed | The job user ID resolves to the audit user number stamped on every write. |
| R-003 | Exam Comment | School User Master | SXMCMM -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | Created-by / updated-by numbers resolve to names for display; missing reference leaves the name blank. |
| R-004 | Exam Comment | System Control | SXMCMM -> MENUCTL | n/a (screen header) | Confirmed | Screen text read once at startup. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Four-part key | KCMM = exam number + comment number + group 1 + group 2; the two group parts were added 2022-02-22 ("Add Group1 & Group2 as part of key"). Every chain uses this key. |
| Add vs change split | Add mode (indicator 51) writes a full record with full audit; change mode updates description, status (and re-moves the protected group fields), plus the updated audit. Key fields and created audit are immutable. |
| Validation stamp on status 'I' | SXCVDT/SXCVTI/SXCVID are stamped only when the status field equals 'I'; the business meaning of 'I': Unable to determine from source code. |
| Translation-driven validation | A coded field is valid only when TBLF04 finds its description in the table (SXCGP1 / SXCGP2 / SZSTSF); '?' keys fetch the table's first value via TBLF03. |
| No change log | No CHG001 call anywhere; the record's own audit fields are the only history. |
| Audit user from MENUPRF | The program resolves INUSR# itself from MENUPRF by job user ID (no CLP to pass it). |
| Roll keys read sequentially | Indicators 88/89 use READ/READPS over SXMCMM (not chain), resetting the key window at end of file / start of file. |
| Warning popup on missing record | The GETREC not-found path raises DEV500 warning 11 and loops on any key except '1'; purpose beyond the coded behaviour: Unable to determine from source code. |

---

## 10. Validation Rules

| # | Rule | Message | Indicator |
|---|---|---|---|
| 1 | Exam code must be entered / valid | 01 / 02 | 21 |
| 2 | Comment number must be entered | 03 | 22 |
| 3 | Comment must exist for the key (search Enter) | 04 | 21, 22 |
| 4 | Group 1 entered + translates (SXCGP1) | 05 / 06 | 23 |
| 5 | Group 2 entered + translates (SXCGP2) | 07 / 08 | 24 |
| 6 | Description must be entered | 13 | 25 |
| 7 | Status entered + translates (SZSTSF) | 09 / 10 | 26 |
| 8 | Comment must NOT already exist (add mode) | 12 | 21, 22 |
| 9 | Missing record at GETREC fallback | 11 (DEV500 warning) | -- |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| KCMM | KLIST | Exam number + comment number + group 1 + group 2 |
| ERR | Table | 13 error message texts (01-13) |
| WSYSDT / TTIME | Values | System date (YMD) / system time -- audit stamps |
| INUSR# | Value | Audit user number from MENUPRF |
| XXCGP1 / XXCGP2 / XXCSTS | Values | Previously entered group/status values ('?' fallbacks) |
| SXCVDT / SXCVTI / SXCVID | Record fields | Validation stamp, set only when status = 'I' |

---

## 12. Database Analysis

### 12.1 SXMCMM -- Exam Comment (maintained)

Opened UF (updatable), keyed. Operations: CHAIN (search validation, GETREC, duplicate,
change re-chain), READ/READPS (roll keys), WRIT (add), UPDAT (change), UNLCK (Cmd01). Key:
exam number + comment number + group 1 + group 2. Full layout: Unable to determine from
source code (file source not staged); provable fields in 9A.3.1.

### 12.2 SGMEXM / KRENAMEXGMEXML1 -- Exam Master (read-only)

Opened IF, keyed; logical over RSGMEXM. Chain by short name fetches SXMNUM/SXMNAM; chain
by exam number fetches SXMSNM/SXMNAM. Full layout: Unable to determine from source code.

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
    EXAM_COMMENT {
        numeric ExamNumberKey
        numeric CommentNumberKey
        string CommentGroup1Key
        string CommentGroup2Key
        string CommentDescription
        string RecordStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
        numeric ValidatedDate
        numeric ValidatedTime
        numeric ValidatedBy
    }
    EXAM_MASTER {
        string ExamShortName PK
        numeric ExamNumber
        string ExamName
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
    EXAM_COMMENT }o--|| EXAM_MASTER : "exam number"
    EXAM_COMMENT }o--o| MENU_USER_PROFILE : "audit user from"
    EXAM_COMMENT }o--o| SCHOOL_USER : "created by"
    EXAM_COMMENT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_COMMENT : "screen header for"
```

---

## 13. Data Flow

1. Menu/job -> SXM693 directly (no CLP).
2. Job user ID -> MENUPRF -> INUSR# (audit stamp).
3. Screen exam code -> SGMEXML1 chain -> exam number -> KCMM -> SXMCMM chain.
4. Group/status fields -> TBLF04 translation (SXCGP1 / SXCGP2 / SZSTSF) -> validity + description.
5. Validated record -> SXMCMM WRIT/UPDAT with audit stamp (validation stamp when status 'I').
6. Loaded record -> GETREC -> SCHUSR name resolution + DAT507 date conversion -> display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ('SXM693-1')

Title "Exam Comments Maintenance -". Fields: exam code (input, 8A), exam name (output,
40A pink), exam number (output, 6Y0 blue), exam comment number (input, 6Y0), comment group
1 / group 2 (inputs, 6A). Error field (60A red, row 20). Keys: Cmd01 Return, Cmd02 Srch
Exam Code, Cmd03 Srch Exam Comments, Cmd07 Accept, Cmd09 Add Rec. Roll Up/Roll Down
paging. Footer also prints "Cmd 04 = Srch Exam Comments" -- not programmed (BR-008).

### 14.2 SCRN2 -- Maintenance Screen ('SXM693-2')

Fields: exam code / comment number / group 1 / group 2 (inputs; protected when indicator
51 off; '?' help marks on the groups in add mode), exam number (output), group description
outputs (40A), comment description (input, 180A, CHECK(LC) upper case, ind 25), status
(input, 1A, '?' mark, ind 26), created/updated date/time/by audit rows (view mode only),
error field row 21. Keys: Cmd01 Return, Cmd02 Srch Exam Code (add mode only), Cmd07
Accept.

---

## 15. Reports

No report is produced by SXM693 itself. Cmd05 calls SXM688CL (print chain; the subroutine
banner names the payment set print -- copy/paste reuse). SXM688CL is not staged; layout:
Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SXM505 | Exam code search (Cmd02) | Not found |
| SXM694 | Exam comments search popup (Cmd03) | Available (staged folder SXM694_Exam_Advice_Comments_Enquiry) |
| SXM688CL | Print (Cmd05) | Not found |
| TBLF03 | Table first-value fetch ('?' help) | Available (MMSRC; staged in _SUBPROGRAMS) |
| TBLF04 | Value translation | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Warning popup (GETREC fallback) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Records | Notes |
|---|---|---|
| SXM693FM | SCRN1, SCRN2 | REF(*LIBL/TBLBYR); ROLLUP/ROLLDOWN on SCRN1 |

---

## 17. Error Handling

Validation failures write ERR-table messages into the screen ERROR field and set field-
highlight indicators (21-26); the screen redisplays. The GETREC fallback path uses DEV500
for a warning popup with a key-driven exit/retry loop. No MONMSG handlers are coded in the
RPG; file errors would surface as job errors -- Unable to determine from source code beyond
the absence of handlers.

---

## 18. Security

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. The audit user number is resolved inside the program from
MENUPRF by job user ID. No further user-level checks inside SXM693.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu or job - no CLP] --> RPG[SXM693]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S505[SXM505 exam code search - Not found]
    RPG --> S694[SXM694 comments search]
    RPG --> S688[SXM688CL print - Not found]
    RPG --> T03[TBLF03 table first value]
    RPG --> T04[TBLF04 translation]
    RPG --> D500[DEV500 warning popup]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 1 | (menu/job -- no CLP staged) | Direct call; authorisation by menu + object authority |
| 2 | SXM693 | Main RPG |
| 3 | SXM505, SXM694, SXM688CL, DATE10, DAT507, TBLF03, TBLF04, DEV500 | Callees |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    RPG[SXM693] --> DSPF[SXM693FM]
    RPG --> F1[(SXMCMM exam comments)]
    RPG --> F2[(SGMEXM exam master)]
    RPG --> F3[(MENUPRF user profiles)]
    RPG --> F4[(SCHUSR users)]
    RPG --> F5[(MENUCTL)]
```

---

## 21. Logical Architecture

Presentation layer: SXM693FM (two screens, function-key routing). Application layer: SXM693
(SCRN1/GETREC/SCR02 tags, subroutines PRINT/INITS2, ERR table). Data layer: SXMCMM
(read/write), SGMEXM/MENUPRF/SCHUSR/MENUCTL (read-only). Utility layer: DATE10, DAT507,
TBLF03, TBLF04, DEV500. Search/print delegation: SXM505, SXM694, SXM688CL. Authority:
none in-program -- delegated to the calling menu and IBM i object authority (no CLP).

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

The two group validation blocks (lines 372-457) are near-duplicates of each other, and the
status block (lines 474-513) follows the same pattern -- verbose but mechanical. The
change-log-free design keeps the write path short (one WRIT / one UPDAT, no log calls).

### 23.2 Notable Patterns

- Indicator 51 doubles as add-mode flag and DSPF protect logic for the key fields.
- '?' in coded fields is intercepted as a TBLF03 lookup before validation -- a data-entry
  aid pattern; the previously entered value (XX*) serves as fallback.
- Roll keys use sequential READ over the keyed file rather than chain-from-key.
- The validation stamp (SXCVDT/SXCVTI/SXCVID) is written only on the status-'I' path.

### 23.3 Missing Documentation

No change history beyond the creation block (02/11/2021, Janice Tay) and the 100222 key
change note. SXMCMM, SGMEXM, and MENUPRF file definitions and SXM505/SXM688CL are not
staged. The TBLBYR reference on the DSPF is unexplained.

### 23.4 Commented-out / Removed Code and Latent Defects

- Commented-out code: INITS2 lines 587 and 589 -- the WXCGP1 / WXCGP2 clearing
  instructions are commented out (10022C*** marker); the Cmd09 handler clears those fields
  explicitly instead (lines 126-127). Noted, not ignored.
- Latent defect: SCRN1 footer advertises "Cmd 04 = Srch Exam Comments" but no CF04 key is
  defined and no RPG handler exists -- the key is inert (BR-008).
- Latent defect: the group-2 blank branch (line 418) clears WXCG1T (group 1's description)
  instead of WXCG2T -- copy/paste artifact (BR-012).
- Copy/paste artifacts: the PRINT banner says "Print Exam Payment Set" and the Cmd09
  handler comment says "CMD 05"; the SCRN1 layout carries a stray WGPNUM output field
  overlapping the exam number position (row 8 col 39) from the template.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SXMCMM | UF (read/write) | Not found (definition not staged; usage from SXM693.RPG) |
| SGMEXM + KRENAMEXGMEXML1 | IF (chain) | Not found (definition not staged) |
| MENUPRF | IF (chain) | Not found (definition not staged) |
| SCHUSR | IF (chain) | Available (staged as SCHUSR.pf in _SUBPROGRAMS) |
| MENUCTL | IF (chain key 1) | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM693 | Available (staged, this folder) |
| (no CLP wrapper) | -- |
| SXM505 | Not found |
| SXM694 | Available (staged folder SXM694_Exam_Advice_Comments_Enquiry) |
| SXM688CL | Not found |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| TBLF03 | Available (MMSRC; staged in _SUBPROGRAMS) |
| TBLF04 | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM693FM | Available (staged, this folder) |

### A.4 Printer Files

None used directly by SXM693 (printing delegated to SXM688CL).

### A.5 Summary

5 database files touched (1 written directly: SXMCMM), 8 callee programs (2 Not found:
SXM505, SXM688CL), 1 display file, 0 printer files, no change-log dependency.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM693.RPG | 615 | 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\SXM693.RPG |
| SXM693FM.DSPF | 192 | 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\SXM693FM.DSPF |

Full text in the staged source folder. No CLP staged.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 SXM693 (8 called programs; no CLP wrapper)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Screen date with century | BIBASSRC/CTLSRC |
| DAT507 | Date conversion | BIBASSRC/CTLSRC |
| SXM505 | Exam code search (Cmd02) | Not found |
| SXM694 | Comments search (Cmd03) | SXM694_Exam_Advice_Comments_Enquiry |
| SXM688CL | Print (Cmd05) | Not found |
| TBLF03 | '?' table first value | _SUBPROGRAMS\TBLF03.rpg |
| TBLF04 | Value translation | _SUBPROGRAMS\TBLF04.rpg |
| DEV500 | Warning popup (GETREC fallback) | _SUBPROGRAMS\DEV500.rpg |

### D.2 Summary Statistics

| Metric | Value |
|---|---|
| Called programs (CLP) | 0 -- no CLP staged |
| Called programs (RPG) | 8 |
| Database files accessed | 5 (1 written directly: SXMCMM) |
| Error messages | 13 |
| Change-log writes | None |
| Commented-out code blocks | 2 instructions (INITS2 lines 587, 589) |

---

*End of SXM693 Complete Functional Specification -- Business View v2.0*
*All statements traced to staged source: SXM693.RPG, SXM693FM.DSPF (no CLP staged)*
*Document standard: Business View v2 | December 2026*