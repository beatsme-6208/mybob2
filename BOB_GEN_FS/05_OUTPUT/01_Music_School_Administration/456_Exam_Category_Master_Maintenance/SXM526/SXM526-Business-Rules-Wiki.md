# Exam Category Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Category Master Maintenance module (SXM526) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains Examination Category records -- the category codes (2 characters)
that classify examination subjects for re-take and all-subjects policy. The user first
locates a category record on a header screen by Examination Code and Category Code, then
maintains the detail screen: category description, default-category flag, allowed-to-
re-take flag, take-all-subjects flag, and record status (Active/Inactive). Records can be
added, updated, deleted, searched (via two companion search programs), and printed (via a
batch print job).

**DDS screen references:** SCRN1 (header/lookup screen) and SCRN2 (detail/maintenance
screen) -- confirmed from local read of
01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526FM.DSPF.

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

The Exam Category Master Maintenance module ("Maintain Examination Category Master" on
screen) lets an authorised user maintain examination category records.

The module works on two screens:

- **Header screen (SCRN1):** the user enters an Examination Code (8-character short name,
  with the numeric examination number and examination name shown once resolved) and a
  Category Code (2 characters). Cmd02 searches examination categories (companion program
  SXM527), Cmd03 searches the examination code (companion program SXM505), Cmd05 submits
  the category listing print job, Cmd09 starts an add-record session, and Cmd07 accepts
  into the detail screen.
- **Detail screen (SCRN2):** shows and maintains the category record -- category
  description, default-category flag (Y/N), allowed-to-re-take flag (Y/N), take-all-
  subjects flag (Y/N), and record status (A = Active / I = Inactive) -- plus read-only
  creation and update audit information (by whom, when). Cmd07 saves (update or add),
  Cmd24 deletes the record immediately, Cmd01 returns without saving, and Cmd03 re-searches
  the examination code.

Every category record belongs to one examination (exam number + category code form the
record key). Only ONE category per examination may be flagged as the default category --
the module enforces this when the default flag is set to 'Y'.

| Property | Value |
|---|---|
| Module Name | Exam Category Master Maintenance |
| Primary Program | SXM526 |
| Controller | SXM526CL |
| Screen File | SXM526FM (record formats SCRN1, SCRN2) |
| Primary Database Files | SXMECA (Examination Category records), SGMEXM (Examination Master) |
| Related Files | SXMECAL1 (category logical file), SCHUSR (School User master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs the
School User security check (SGM580, program type 'SCH', minimum access level 1, program
name 'SXM526') before launching the screen program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Category Master Maintenance |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM526') |
| 5 | If authorised, the Maintain Examination Category Master header screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM526-User-Stories.md.

- **US-001:** Secure access to the category maintenance
- **US-002:** Locate a category record by examination code and category code
- **US-003:** Search helpers for exam code and category
- **US-004:** Add a new category record
- **US-005:** Update an existing category record
- **US-006:** Enforce the one-default-category rule
- **US-007:** Delete a category record
- **US-008:** Print the category listing

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM526CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM526') before launching SXM526. If the
check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the maintenance screen opens; the controller passes the resolved internal user
  number to the program.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SXM526CL.CLP lines 20-29 (RTVUSRPRF &ASUSR; CALL SGM580 PARM 'SCH' &ASUSR
&MINLVL(1) &INNBR &USRLVL &PRGNM('SXM526') &CANCOD ..., IF &CANCOD *NE 'OK' GOTO END;
CALL PGM(SXM526) PARM(&INNBR)).

---

### BR-002: The Internal User Number Is Used for Audit Stamping

**Rule:** Unlike enquiry modules in this family, SXM526 uses the internal user number
passed by the controller (parameter INNUMB): every saved record is stamped with the
saving user's number as the creation-by (new records) or update-by (existing records)
value, and the program resolves the user's NAME from the School User master (SCHUSR) for
display on the detail screen.

Source: SXM526.RPG lines 26-27 (PARM INNUMB 50), 427/448 (Z-ADD INNUMB -> SXCUID/
SXCCID), 504-510 (CHAIN SCHUSR on SXCCID/SXCUID -> SCHNAM for CRENAM/UPDNAM display).

---

### BR-003: Two-Screen Pattern -- Header Lookup Then Detail Maintenance

**Rule:** The module is organised as a header screen (SCRN1) where the user locates the
category record by Examination Code + Category Code, and a detail screen (SCRN2) where
the record is displayed and maintained. Cmd07 on the header screen (after validation)
loads the detail screen with the located record. Cmd01 on the detail screen returns to
the header screen WITHOUT saving anything.

Source: SXM526.RPG lines 54-55 (START: EXFMT SCRN1), 247-250 (ASSVAL then TAG02:
EXFMT SCRN2), 254-260 (KA on SCRN2: UNLCK SXMECA, clear add flag, GOTO START).

---

### BR-004: Header Screen Lookup -- Both Codes Required, Record Must Exist

**Rule:** On the header screen, entering a blank Examination Code is rejected; the exam
code must exist in the Examination Master (otherwise "Exam Code not exist, please check !");
a blank Category Code is rejected ("Category Code must not be blank !"); and a
Category Code with no matching category record is rejected ("Examination Category Record
not exist, please check !"). Quirk: a BLANK examination code shows error text ERR,7
("Exam Category Record already exist,<ADD> not Allowed !") -- the source reuses ERR,7
where ERR,8 ("Exam Code must not be blanks !") was presumably intended.

**Business Impact:**
- The header screen only accepts lookups that resolve to a real category record (except
  in add mode started by Cmd09).

Source: SXM526.RPG lines 182-219 (SHRTNM blank -> ERR,7 + indicator 21; CHAIN EXMTBL
99 -> not found ERR,5 + 21; CCODE blank -> ERR,1 + 22; RTRCAT CHAIN SXMECA 91 -> not
found ERR,6 + indicators 21/22).

---

### BR-005: Cmd02 -- Search Examination Category (Companion Program SXM527)

**Rule:** Cmd02 calls companion program SXM527 (Examination Category Search), which
returns an Examination Code and Category Code. If SXM527 returns a blank code, the header
fields are reset. If a code is returned, the module chains the category record: when the
record exists it is loaded (ASSVAL) and the detail screen opens; when it does not exist
the error line shows ERR,5 ("Exam Code not exist, please check !") -- a message text that
belongs to the exam code, reused for a category-search miss (source quirk; ERR,6 is the
category-record message). SXM527's source is NOT staged -- its internal behaviour is
Unable to determine from source code.

Source: SXM526.RPG lines 64-95 (CALL 'SXM527' PARM SHRTNM EXMNUM CCODE; blank -> reset;
CHAIN SXMECA 91 -> found: EXSR ASSVAL, GOTO TAG02; not found: ERR,5, indicator 21).

---

### BR-006: Cmd03 -- Search Examination Code (Companion Program SXM505)

**Rule:** Cmd03 (on both screens) calls companion program SXM505 (Examination Master
Search), which returns an Examination Code (short name). A blank return resets the exam
fields. A returned code is chained against the Examination Master: when found, the
numeric exam number and exam name are loaded; when not found, "Exam Code not exist,
please check !" (ERR,5) is shown. On the header screen the module then returns to the
header; on the detail screen it redisplays the detail screen. SXM505's source is NOT
staged -- its internal behaviour is Unable to determine from source code.

Source: SXM526.RPG lines 100-127 (SCRN1) and 265-292 (SCRN2): CALL 'SXM505' PARM
SHRTNM; CHAIN EXMTBL 56 -> SXMSNM/SXMNUM loaded; not found -> ERR,5 + indicator 21.

---

### BR-007: Cmd05 -- Print the Category Listing via Batch Print Utility

**Rule:** Cmd05 (header screen) calls the shared batch-print utility SBMPGM with program
name 'SXM528', submitting the examination category listing as a batch print job. The
print program SXM528 is NOT staged -- its behaviour is Unable to determine from source
code.

Source: SXM526.RPG lines 133-137 (CALL 'SBMPGM' PARM 'SXM528' PGMNAM 10); DSPF label
'Cmd 05 = Print' at row 23, col 2.

---

### BR-008: Cmd09 -- Add a New Category Record

**Rule:** Cmd09 (header screen) clears ALL fields (exam code, exam number, exam name,
category code, category description, all flags, status, and all audit fields) and opens
the detail screen in ADD mode (indicator 14 on). In add mode the category code, status
and flags are input-capable; in normal (update) mode the key fields are protected.

Source: SXM526.RPG lines 143-148 (KI: MOVEL 'A' ADDFLG; EXSR INITA; SETON 14; GOTO
TAG02); subroutine INITA lines 517-539; DSPF indicator-14 protection/colour keywords on
CCODE, CATSTS, and the default-flag field.

---

### BR-009: Detail Screen Field Validation (Cmd07 Save)

**Rule:** Before saving, the detail screen validates:
- Default Category flag must be 'Y' or 'N' -- else "Please key in Y=Allowed, N=Not-allowed
  only !" is shown for the field (indicator 23). (Note: the message text says
  "Allowed/Not-allowed" but the field is the default-category flag -- source quirk.)
- Allowed To Re-take flag must be 'Y' or 'N' -- else the same ERR,2 text (indicator 24).
- To Take All Subjects flag must be 'Y' or 'N' -- else "Please key in Y=All Subjects,
  N=Otherwise only !" (ERR,3, indicator 25).
- Record Status must be 'A' or 'I' -- else ERR,3 is reused ("Please key in Y=All
  Subjects, N=Otherwise only !") with indicator 26 -- a message text that does not match
  the status field (source quirk).

Source: SXM526.RPG lines 319-369 (CCODE blank -> ERR,1/22; DFFLG blank or not Y/N ->
ERR,9/23; RETAKE -> ERR,2/24; ALLSUB -> ERR,3/25; CATSTS -> ERR,3/26).

---

### BR-010: Add Mode -- Duplicate Record Rejected

**Rule:** In add mode, if a category record already exists for the entered exam number +
category code, the save is rejected with "Exam Category Record already exist,<ADD> not
Allowed !" (ERR,7) and indicators 21/22.

Source: SXM526.RPG lines 371-379 (ADDFLG not blank: RTRCAT CHAIN SXMECA 10; found ->
ERR,7, SETON 21/22, GOTO TAG02).

---

### BR-011: Only One Default Category per Examination

**Rule:** When the Default Category flag is being set to 'Y', the module scans the
category logical file (SXMECAL1) positioned at the exam number with the default flag 'Y'
and skips the record being saved (same category code). If ANY OTHER category record for
the same examination already carries the default flag, the save is rejected with "There
is another Default Category Code exist, please check!" (ERR,10) and indicator 23. This
guarantees each examination has at most one default category.

Source: SXM526.RPG lines 383-404 (MOVEL 'Y' FLAG at line 47; DFFLG = 'Y': SETLL/READE
CATTBL loop, skip SXECAT = CCODE, first other record -> FOUND = 'Y' -> ERR,10 +
indicators 21/22/23).

---

### BR-012: Cmd07 Saves -- Update Existing or Write New, with Full Audit Stamp

**Rule:** On Cmd07 (Accept) from the detail screen, after validation passes:
- If the record EXISTS: it is UPDATED with the entered values; the update audit fields
  carry the current screen date (converted YMD), the current time, and the current user
  number.
- If the record does NOT exist (add mode): a new record is WRITTEN with both creation and
  update audit stamps (creation date/time/by = current screen date/time/user; update
  fields likewise).
After a successful save the module clears add mode and returns to the header screen.

Source: SXM526.RPG lines 410-459 (N10: UPDAT SXMECA with SXCUDT/SXCUID from DAT507
conversion of SCDATE and TIME; 10: WRIT SXMECA with SXCCDT/SXCCID/SXCCTI + SXCUDT/
SXCUID; then SETOF 14, ADDFLG blank, GOTO START).

---

### BR-013: Cmd24 Deletes Immediately -- No Confirmation

**Rule:** On the detail screen, Cmd24 (Delete) chains the category record; if it exists
it is DELETED immediately and the module returns to the header screen. There is no
confirmation prompt and no warning about dependent data.

Source: SXM526.RPG lines 298-303 (KY: RTRCAT CHAIN SXMECA 99; N99: DELE SXMECA; GOTO
START). DSPF label 'Cmd 24 = Delete' at SCRN2 row 23, col 65.

---

### BR-014: Roll Keys Step Through Category Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one category record at a time within the current positioning: Roll-Up positions at
the current exam + category key and reads the NEXT record; Roll-Down positions after the
current key and reads the PREVIOUS record. In either case the header fields (exam number,
category code, category description, exam short name/name) are refreshed from the record
reached.

Source: SXM526.RPG lines 150-180 (88: READ SXMECA / SETLL RTRCAT / READ SXMECA -> load
fields; 89: READP / SETGT RTRCAT / READP SXMECA -> load fields); DSPF ROLLUP(88)
ROLLDOWN(89).

---

### BR-015: Key Fields Are Protected in Update Mode

**Rule:** On the detail screen, the Category Code and Record Status fields are protected
(non-input) when the record is being UPDATED (indicator 14 off) and input-capable only in
ADD mode (indicator 14 on). The exam code field remains input-capable on both screens and
is re-resolved against the Examination Master on every save validation.

Source: DSPF indicator-14 keywords (N14 DSPATR(PR) on CCODE and CATSTS; 14 DSPATR(ND)/
colour keywords); SXM526.RPG lines 307-317 (SHRTNM CHAIN EXMTBL re-validation on every
detail-screen pass).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Category Master Maintenance] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM526: header screen SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 --> F[Program ends]
    E -- Cmd02 --> G[Call SXM527 category search, load record if found]
    E -- Cmd03 --> H[Call SXM505 exam code search, resolve exam number and name]
    E -- Cmd05 --> I[Submit SXM528 listing via SBMPGM batch print]
    E -- Cmd09 --> J[Clear fields, add mode, open detail SCRN2]
    E -- Cmd07 --> K{Validate exam code and category code, record must exist}
    K -- invalid --> L[Error on error line, field highlighted, redisplay] --> D
    K -- valid --> M[Load detail fields with audit info, open SCRN2]
    M --> N{User action on SCRN2}
    N -- Cmd01 --> O[Return without saving, clear add mode] --> D
    N -- Cmd24 --> P{Record exists?}
    P -- yes --> Q[Delete record immediately] --> D
    P -- no --> D
    N -- Cmd07 --> R{Validate flags Y/N, status A/I, add duplicate, one default per exam}
    R -- invalid --> S[Error, field highlighted, redisplay SCRN2] --> N
    R -- valid --> T{Record exists?}
    T -- yes --> U[Update record with audit stamp] --> D
    T -- no --> V[Write new record with creation and update audit stamps] --> D
    E -- Roll keys --> W[Step to next or previous category record, refresh header] --> D
```

Narrative:

1. The user selects the module from the menu. SXM526CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. The header screen opens. The user keys an Examination Code and Category Code (or uses
   Cmd02/Cmd03 searches, or Cmd09 to add a new record, or Cmd05 to print the listing).
3. Cmd07 on the header validates the codes and, when the record exists, opens the detail
   screen with the record loaded plus its creation/update audit information.
4. On the detail screen Cmd07 validates and saves (update or add); Cmd24 deletes; Cmd01
   returns without saving.
5. Roll keys step through category records.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Examination Code | Must not be blank; must exist in Examination Master | ERR,7 text (blank -- source quirk) or ERR,5 "Exam Code not exist, please check !", field highlighted (21) |
| V-003 | SCRN1 | Category Code | Must not be blank | ERR,1 "Category Code must not be blank !", field highlighted (22) |
| V-004 | SCRN1 | Category record | Must exist for exam number + category code | ERR,6 "Examination Category Record not exist, please check !", indicators 21/22 |
| V-005 | SCRN2 | Default Category flag | Must be 'Y' or 'N' | ERR,9 "Default Category must be in 'Y' or 'N' only !", indicator 23 |
| V-006 | SCRN2 | Allowed To Re-take flag | Must be 'Y' or 'N' | ERR,2 "Please key in Y=Allowed, N=Not-allowed only !", indicator 24 |
| V-007 | SCRN2 | Take All Subjects flag | Must be 'Y' or 'N' | ERR,3 "Please key in Y=All Subjects, N=Otherwise only !", indicator 25 |
| V-008 | SCRN2 | Record Status | Must be 'A' or 'I' | ERR,3 text reused (source quirk), indicator 26 |
| V-009 | SCRN2 (add mode) | Duplicate check | No existing record for the same exam number + category code | ERR,7 "Exam Category Record already exist,<ADD> not Allowed !", indicators 21/22 |
| V-010 | SCRN2 | Default uniqueness | No OTHER category record for the same exam may carry default flag 'Y' | ERR,10 "There is another Default Category Code exist, please check!", indicators 21/22/23 |

---

## 7. Data Entities

### Examination Category Record (SXMECA)

**Purpose:** The central data store: one record per examination + category code. Fields
provable from this module's source: exam number (SXEXM#), category code (SXECAT, 2
chars), category description (SXECDS), default-category flag (SXEDFT), allowed-to-re-take
flag (SXEREF), take-all-subjects flag (SXEASF), record status (SXECST), creation
date/time/by (SXCCDT/SXCCTI/SXCCID), update date/time/by (SXCUDT/SXCUTI/SXCUID). The
complete physical layout is Unable to determine from source code (the file source is not
staged).

### Examination Category Logical File (SXMECAL1)

**Purpose:** Logical view over the category records used for the one-default-per-exam
scan (positioned by exam number + default flag). Layout: Unable to determine from source
code (the file source is not staged).

### Examination Master (SGMEXM)

**Purpose:** Register of examinations; supplies the numeric exam number (SXMNUM) and exam
name (SXMNAM) for the exam short name (SXMSNM) the user keys. Read-only here. Complete
layout: Unable to determine from source code (the file source is not staged).

### School User Master (SCHUSR)

**Purpose:** Supplies user names for the creation-by/update-by audit display (chain by
user number SCHNUM -> SCHNAM). Staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only (staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM526CL | Controller (SGM580 gate + launch) | This module |
| SXM526 | Main screen program | This module |
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM527 | Examination Category Search (called by Cmd02) | Not found (not staged) |
| SXM505 | Examination Master Search (called by Cmd03) | Not found (not staged) |
| SBMPGM | Batch print submission utility (Cmd05 -> SXM528) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DEV500 | Development prompt utility (unused in practice -- see Technical Observations) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM528 | Category listing print program (submitted via SBMPGM) | Not found (not staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMECA | Read + Write + Update + Delete (keyed) | Category records; definition not staged |
| SXMECAL1 | Read (SETLL/READE) | Default-uniqueness scan; definition not staged |
| SGMEXM | Read (chain) | Examination master; definition not staged |
| SCHUSR | Read (chain) | User names for audit display; staged in _SUBPROGRAMS |
| MENUCTL | Read (chain key 1) | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM526CL with program type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM526CL; requires a source change to modify |
| Internal user number | Passed to the program and used for creation/update audit stamping |
| Per-school authority | None visible in the module -- any authorised user can maintain any category record |
| Write authority | Add / update / delete on the category records; delete is immediate with no confirmation |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements declared, 10
messages defined, 60 characters).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Category Code must not be blank !" | Category code left blank on header or detail screen | Error line (SCRN1 row 19 / SCRN2 row 20, col 11, red) |
| ERR,2 | "Please key in Y=Allowed, N=Not-allowed only !" | Allowed To Re-take flag not Y/N | Error line + indicator 24 |
| ERR,3 | "Please key in Y=All Subjects, N=Otherwise only !" | Take All Subjects flag not Y/N; ALSO reused (quirk) for Record Status not A/I | Error line + indicators 25/26 |
| ERR,4 | "Determine who is using Exam Category before pressing Cmd 0504" | DEV500 prompt text (block unreachable in practice) | n/a |
| ERR,5 | "Exam Code not exist, please check !" | Exam code not in Examination Master; ALSO reused (quirk) for category-search miss | Error line + indicator 21 |
| ERR,6 | "Examination Category Record not exist, please check !" | No category record for the entered codes | Error line + indicators 21/22 |
| ERR,7 | "Exam Category Record already exist,<ADD> not Allowed !" | Add-mode duplicate; ALSO reused (quirk) for blank exam code on header screen | Error line + indicators 21/22 |
| ERR,8 | "Exam Code must not be blanks !" | Declared but NEVER used in the staged source | -- |
| ERR,9 | "Default Category must be in 'Y' or 'N' only !" | Default Category flag not Y/N | Error line + indicator 23 |
| ERR,10 | "There is another Default Category Code exist, please check!" | Another default category exists for the same exam | Error line + indicators 21/22/23 |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Companion search programs not staged | SXM527 (category search) and SXM505 (exam code search) are called but not in staging; their internal behaviour cannot be documented. | BR-005, BR-006 |
| Print program not staged | SXM528 (category listing) is submitted via SBMPGM but not staged. | BR-007 |
| File definitions not staged | SXMECA, SXMECAL1, SGMEXM layouts are inferred from usage only. | Data Entities |
| Error-text mismatches | Three message texts are reused for fields they do not describe (blank exam code shows ERR,7; category-search miss shows ERR,5; invalid status shows ERR,3). Users see misleading text. | BR-004, BR-005, BR-009 |
| ERR,8 declared but never used | The message intended for a blank exam code ("Exam Code must not be blanks !") is dead. | BR-004 |
| Delete has no confirmation | Cmd24 deletes immediately; no prompt, no check for dependent data. | BR-013 |
| Dead DEV500 block | The "Determine who is using Exam Category" prompt block runs only if the record disappears between two consecutive chains; its re-prompt loop targets the active GETREC tag. | Technical Observations (FS sec 23.4) |
| Roll-down positioning | Roll-Down sets the exam-number field to high-value then positions after the key and reads previous -- behaviour on the first record is not fully provable from source. | BR-014 |

---

## 12. Considerations for Modernisation

1. **Fix the error-text mismatches** (ERR,7 for blank exam code, ERR,5 for category
   search miss, ERR,3 for invalid status) so users get accurate messages.
2. **Add a confirmation prompt to Cmd24 delete** and a dependent-data check before
   deletion.
3. **Recover the SXM527, SXM505 and SXM528 sources** (and the SXMECA/SXMECAL1/SGMEXM
   file definitions) from the live system before migration.
4. **Remove the dead DEV500 block** and the unused ERR,8 declaration.
5. **Consolidate the two screens** into a single maintenance grid in a modern UI.
6. **Replace shared utilities** (DATE10, DAT507, SBMPGM, DEV500) with native IBM i
   handling or documented services.

---

*End of SXM526 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526FM.DSPF*
*Business rules traced to local staged source: SXM526.RPG, SXM526CL.CLP, SXM526FM.DSPF, plus staged references SCHUSR.pf, MENUCTL.pf, DAT507.rpg, DATE10.rpg, DEV500.rpg, SBMPGM*
*Document standard: Business View v2 | December 2026*