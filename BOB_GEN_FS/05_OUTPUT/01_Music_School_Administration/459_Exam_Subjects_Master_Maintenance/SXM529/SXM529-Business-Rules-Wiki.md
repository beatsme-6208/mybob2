# Exam Subjects Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Subjects Master Maintenance module (SXM529) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains Examination Subject records -- each subject code (SXMSBJ, 8 chars)
with a description (SXMSDS) and a record status (SXMSST, 'A' = Active / 'I' = Inactive).
The user locates a subject on the header screen by Subject Code, then maintains the
detail screen: description and record status. Cmd02 searches subjects (companion program
SXM588), Cmd05 submits the subject listing print job (SXM587 via SBMPGM), Cmd09 starts
an add-record session, Cmd07 accepts (opens the detail screen from the header, or saves
on the detail screen), Cmd24 deletes -- but ONLY when the subject is not referenced in
the application subject details file (SXMESJ); the Delete key and label are hidden on
the screen when the subject is in use. A usage check added under change marker 04057
protects subjects that are still in use.

**DDS screen references:** SCRN1 (header/lookup screen, 'SXM529-1') and SCRN2
(detail/maintenance screen, 'SXM529-2') -- confirmed from local read of
01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529FM.DSPF.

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

The Exam Subjects Master Maintenance module ("Maintain Examination Subject Master" on
screen) lets an authorised user maintain examination subject records.

The module works on two screens:

- **Header screen (SCRN1):** the user enters a Subject Code (8 characters). Cmd02
  searches subjects (SXM588), Cmd05 submits the listing print, Cmd09 starts an add
  session. Pressing Enter resolves the code against the subject master and shows the
  description; a code with no record shows "Grade Subject Record not exist, please
  check !" (ERR,6). Cmd07 (Accept) opens the detail screen for an existing record; a
  missing record triggers the DEV500 "Determine who is using Grade Subject" prompt loop.
  Roll keys page through subject records.
- **Detail screen (SCRN2):** shows and maintains the subject record -- description
  (editable) and record status (A/I). The subject code is editable only in add mode
  (indicator 14). Read-only creation/update audit information is displayed. Cmd07 saves
  (update existing or create new), Cmd24 deletes -- the Delete key and label appear only
  when the subject is NOT in use (indicator 61 off, per the SXMESJ usage check), Cmd01
  returns without saving and clears add mode.

| Property | Value |
|---|---|
| Module Name | Exam Subjects Master Maintenance |
| Primary Program | SXM529 |
| Controller | SXM529CL |
| Screen File | SXM529FM (record formats SCRN1, SCRN2) |
| Primary Database Files | SXMMSJ (Examination Subject master records) |
| Related Files | SXMESJ (application subject details -- usage check), SCHUSR (School User master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs the
School User security check (SGM580, program type 'SCH', minimum access level 1, program
name 'SXM529') before launching the screen program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Subjects Master Maintenance |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM529') |
| 5 | If authorised, the Maintain Examination Subject Master header screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM529-User-Stories.md.

- **US-001:** Secure access to the subject maintenance
- **US-002:** Locate a subject record by subject code
- **US-003:** Search helper for subject codes
- **US-004:** Add a new subject record
- **US-005:** Update an existing subject record
- **US-006:** Delete a subject only when it is not in use
- **US-007:** Print the subject listing
- **US-008:** Page through subject records with the roll keys

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM529CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM529') before launching SXM529. If the
check fails, the program ends silently with no message.

Source: SXM529CL.CLP lines 13-29 (DCL &PRGNM 'SXM529'; RTVUSRPRF &ASUSR; CALL SGM580
PARM 'SCH' ...; IF &CANCOD *NE 'OK' GOTO END; CALL PGM(SXM529) PARM(&INNBR)).

---

### BR-002: The Internal User Number Is Used for Audit Stamping

**Rule:** The internal user number passed by the controller (parameter INNUMB) is stamped
into the record's creation-by (new records) and update-by (update and new records)
fields; the program resolves the users' names from the School User master (SCHUSR) for
the audit display on the detail screen.

Source: SXM529.RPG lines 22-23 (PARM INNUMB 50), 247/260/263 (Z-ADD INNUMB ->
SXMUID/SXMCID), 325-331 (CHAIN SCHUSR on SXMCID/SXMUID -> SCHNAM for CRENAM/UPDNAM).

---

### BR-003: Two-Screen Pattern -- Header Lookup Then Detail Maintenance

**Rule:** The header screen (SCRN1) locates the subject record by Subject Code; the
detail screen (SCRN2) maintains it. On the header, a blank subject code shows "Subject
Code must not be blank !" (ERR,1). Enter resolves the code against the subject master:
an existing code loads the record and redisplays the header; a missing code shows "Grade
Subject Record not exist, please check !" (ERR,6). Cmd07 (Accept) opens the detail
screen for an existing record. Cmd01 on the detail screen returns to the header WITHOUT
saving and clears add mode.

Source: SXM529.RPG lines 125-141 (blank check -> ERR,1; CHAIN SXMMSJ -> found: RTRREC;
not found: ERR,6; NKG -> START), 143-167 (GETREC: CHAIN SXMMSJ 9998; DEV500 loop; found
-> RTRREC -> TAG02), 178-184 (KA: UNLCK, SETOF 33, SETOF 14, ADDFLG blank, START).

---

### BR-004: Missing Subject Record Triggers the DEV500 Prompt Loop

**Rule:** When Cmd07 is pressed on the header with a subject code that has no record, the
module calls DEV500 with the program name 'SXM529', file name 'SXMMSJ', and the warning
text "Determine who is using Grade Subject before pressing Cmd 05" (ERR,4). If the
operator answers '1' the module returns to the header screen; any other answer re-chains
and re-prompts (loop).

Source: SXM529.RPG lines 143-163 (GETREC: SCODE CHAIN SXMMSJ 9998; 98 DO: CALL 'DEV500'
PARM CMDKEY PGMNAM('SXM529') FILNAM('SXMMSJ') CMD01('Y') WRNMSG(ERR,4); CMDKEY='1' ->
START; ELSE -> GOTO GETREC).

---

### BR-005: Cmd02 -- Search Subject Codes (Companion Program SXM588)

**Rule:** Cmd02 calls companion program SXM588 (Exam Subject Records Search), which
returns a subject code. A blank return clears the description and returns to the header.
A returned code is chained against the subject master: when found, the record is loaded
(RTRREC) and the detail screen opens; when not found, "Subject does not exist, please
check !" (ERR,5) is shown and the header redisplays. SXM588's source is NOT staged --
its internal behaviour is Unable to determine from source code.

Source: SXM529.RPG lines 53-78 (KB: CALL 'SXM588' PARM SCODE; blank -> reset + START;
ELSE SETOF 91, CHAIN SXMMSJ: found -> RTRREC + TAG02; not found -> ERR,5 + SETON 21 +
START).

---

### BR-006: Cmd05 -- Print the Subject Listing via Batch Print Utility

**Rule:** Cmd05 (header screen) calls the shared batch-print utility SBMPGM with program
name 'SXM587', submitting the examination subject listing as a batch print job. The
print program SXM587 is NOT staged -- its behaviour is Unable to determine from source
code.

Source: SXM529.RPG lines 84-88 (KE: CALL 'SBMPGM' PARM 'SXM587' PGMNAM 10); DSPF label
'Cmd 05 = Print' at row 22, col 63.

---

### BR-007: Cmd09 -- Add a New Subject Record

**Rule:** Cmd09 (header screen) sets add mode (indicator 14, add flag 'A'), clears ALL
fields (subject code, description, status, and all audit fields) via subroutine INITA,
and opens the detail screen. In add mode the subject code becomes editable; outside add
mode it is protected (DSPATR driven by indicator 14 in the display file).

Source: SXM529.RPG lines 94-99 (KI: MOVEL 'A' ADDFLG; EXSR INITA; SETON 14; GOTO TAG02);
INITA lines 277-292; DSPF SCRN2 subject code field keywords N14 DSPATR(PR) / 14
COLOR(TRQ).

---

### BR-008: Record Status Must Be A (Active) or I (Inactive)

**Rule:** Before saving, the record status is validated: a blank status or any value
other than 'A' or 'I' shows "Please key in A or I only !" (ERR,2, indicator 22). The
screen hint reads "( A=Active, I=Inactive )".

Source: SXM529.RPG lines 206-217 (STS IFEQ *BLANK -> ERR,2/22; STS IFNE 'A' ANDNE 'I'
-> ERR,2/22); DSPF row 9 col 31 hint text.

---

### BR-009: Add Mode -- Duplicate Subject Code Rejected

**Rule:** When saving in add mode, if a subject record already exists for the entered
subject code, the save is rejected with "Grade Subject Record already exist,<ADD> not
Allowed !" (ERR,7, indicator 21).

Source: SXM529.RPG lines 219-227 (ADDFLG IFNE *BLANK: SETOF 10, CHAIN SXMMSJ by SCODE;
record exists -> ERR,7, SETON 21, redisplay).

---

### BR-010: Cmd07 on the Detail Screen Saves -- Update Existing or Write New

**Rule:** On Cmd07 (Accept) from the detail screen, after validation passes, the current
screen date is converted (DAT507 DMY->YMD) and:
- If the record EXISTS: it is UPDATED with the description and status; the update audit
  fields carry the converted date, the current time, and the current user number.
- If the record does NOT exist: a new record is WRITTEN with the subject code,
  description, status, and full creation and update audit stamps.
After saving, add mode is cleared (indicator 14 off, add flag blank) and the module
returns to the header screen.

Source: SXM529.RPG lines 229-269 (DAT507; SCODE CHAIN SXMMSJ 10: record exists -> UPDAT
with SXMUTI/SXMUDT/SXMUID; not exists -> WRIT with SXMSBJ/SXMSDS/SXMSST + SXMCID/
SXMCDT/SXMCTI + update stamps; then SETOF 14, ADDFLG blank, START).

---

### BR-011: Cmd24 -- Delete Only When the Subject Is Not in Use

**Rule:** On the detail screen, Cmd24 (Delete) is offered ONLY when the subject code is
NOT referenced in the application subject details file (SXMESJ): the display file
activates the CF24 key and shows the 'Cmd 24 = Delete' label only while indicator 61 is
off, and the delete block in the program is conditioned on the same indicator (together
with Cmd24 pressed and add mode off). When offered, the module chains the subject record
and deletes it when found, then returns to the header. No confirmation prompt is visible
in the staged source.

The usage check (change marker 04057) runs inside the record-load subroutine: it scans
SXMESJ from the beginning and turns indicator 61 on when a record's subject code
(SXSSJC) equals the current subject code.

Source: SXM529.RPG lines 190-196 (delete block, conditioned per the staged factor
"KYN14N61"; the older simple "KY DO" header is commented out under the same change
marker), 334-344 (usage scan: SETLL SXMESJ *LOVAL; READ loop; SXSSJC = SCODE -> SETON
61, LEAVE); SXM529FM.DSPF lines 68, 82-83 (N61-conditioned CF24 key and Delete label).

---

### BR-012: Roll Keys Page Through Subject Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one subject record at a time: Roll-Up reads the NEXT record after the current
position and Roll-Down the PREVIOUS record, refreshing the header (subject code =
SXMSBJ, description = SXMSDS).

Source: SXM529.RPG lines 103-123 (88: READ SXMMSJ, SETLL/READ on 55; 89: READP, SETGT
*HIVAL, READP); DSPF ROLLUP(88) ROLLDOWN(89).

---

### BR-013: Subject Records Carry Description and Status Only

**Rule:** Each subject record carries the subject code (key), description, and record
status ('A'/'I'). No marks, grades, or grade-subject attributes are maintained in this
module -- the unused error messages about grade codes, maximum/passing marks and grades
(ERR,8 to ERR,14) suggest such fields existed or were planned elsewhere; their meaning
in this module: Unable to determine from source code (they are declared but never used).

Source: SXM529.RPG error table lines 350-363 (ERR,8-14 defined, never referenced); F-spec
SXMMSJ usage (SXMSBJ/SXMSDS/SXMSST + audit fields only).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Subjects Master Maintenance] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM529: header screen SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 --> F[Program ends]
    E -- Cmd02 --> G[Call SXM588 subject search]
    G -- found --> H[Load record, open SCRN2]
    G -- not found --> I[ERR,5 Subject does not exist] --> D
    E -- Cmd05 --> J[Submit SXM587 listing via SBMPGM batch print] --> D
    E -- Cmd09 --> K[Add mode, clear fields, open SCRN2]
    E -- Roll keys --> L[Page subject records, refresh header] --> D
    E -- Enter --> M{Subject code blank?}
    M -- yes --> N[ERR,1 code blank] --> D
    M -- no --> O{Subject record exists?}
    O -- yes --> P[Load record, redisplay header] --> D
    O -- no --> Q[ERR,6 record not exist] --> D
    E -- Cmd07 --> R{Subject record exists?}
    R -- yes --> S[Load record, open SCRN2]
    R -- no --> T[DEV500 prompt: Determine who is using Grade Subject]
    T -- answer 1 --> D
    T -- other answer --> R
    S --> U{User action on SCRN2}
    U -- Cmd01 --> V[Unlock, clear add mode, return without saving] --> D
    U -- Cmd24 --> W{Subject not in use per SXMESJ check?}
    W -- yes --> X[Delete record] --> D
    W -- no --> U
    U -- Cmd07 --> Y{Validate status A or I, duplicate check in add mode}
    Y -- invalid --> Z[Error message, field highlighted, redisplay SCRN2] --> U
    Y -- valid --> AA{Record exists?}
    AA -- yes --> AB[Update record with update audit stamp] --> D
    AA -- no --> AC[Write new record with creation and update stamps] --> D
```

Narrative:

1. The user selects the module from the menu. SXM529CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. The header screen opens. The user keys a subject code (Enter resolves and redisplays;
   Cmd07 opens the detail screen; Cmd09 adds; Cmd02 searches; Cmd05 prints; roll keys
   page).
3. A missing record on Cmd07 triggers the DEV500 prompt loop.
4. On the detail screen Cmd07 validates and saves (update or add); Cmd24 deletes only
   when the subject is not in use (key hidden otherwise); Cmd01 returns without saving.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Subject Code | Must not be blank | ERR,1 "Subject Code must not be blank !", error line |
| V-003 | SCRN1 | Subject record existence | Chain SXMMSJ by subject code | ERR,6 "Grade Subject Record not exist, please check !" |
| V-004 | SCRN1 (Cmd07) | Subject record existence | Chain SXMMSJ | DEV500 prompt with ERR,4 text; answer 1 returns to header |
| V-005 | SCRN1 (Cmd02) | Returned code | Chain SXMMSJ | ERR,5 "Subject does not exist, please check !" |
| V-006 | SCRN2 | Subject Code | Must not be blank | ERR,1, field highlighted (21) |
| V-007 | SCRN2 | Record Status | Must be 'A' or 'I' | ERR,2 "Please key in A or I only !", indicator 22 |
| V-008 | SCRN2 (add mode) | Duplicate check | No existing record for the same subject code | ERR,7 "Grade Subject Record already exist,<ADD> not Allowed !", indicator 21 |
| V-009 | SCRN2 (Cmd24) | Usage check | Subject code not referenced in SXMESJ (indicator 61 off) | Delete key/label hidden; delete block not entered |

---

## 7. Data Entities

### Examination Subject Master (SXMMSJ)

**Purpose:** The central data store: examination subject records, keyed by subject code
(SXMSBJ) and update-capable (UF). Fields provable from this module's source: subject
code (SXMSBJ, 8 chars), description (SXMSDS, 40 chars), record status (SXMSST, 'A'/'I'),
creation date/time/by (SXMCDT/SXMCTI/SXMCID), update date/time/by (SXMUDT/SXMUTI/
SXMUID). The complete physical layout and key definition are Unable to determine from
source code (the file source is not staged).

### Application Subject Details (SXMESJ)

**Purpose:** Read-only usage-check file (added under change marker 04057). The program
scans it from the beginning for records whose subject code (SXSSJC) equals the current
subject code; a match turns indicator 61 on ("subject in use") and suppresses the delete
function. The file's owning module and full layout are Unable to determine from source
code (not staged).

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
| SXM529CL | Controller (SGM580 gate + launch) | This module |
| SXM529 | Main screen program | This module |
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM588 | Exam Subject Records Search (called by Cmd02) | Not found (not staged) |
| SBMPGM | Batch print submission utility (Cmd05 -> SXM587) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DEV500 | Development prompt utility (missing subject record prompt) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT508 | Screen date with century (startup) | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| SXM587 | Subject listing print program (submitted via SBMPGM) | Not found (not staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMMSJ | Read + Write + Update + Delete (UF, keyed) | Subject master; definition not staged |
| SXMESJ | Read (IF, SETLL/READ scan) | Usage check; definition not staged |
| SCHUSR | Read (chain) | User names for audit display; staged in _SUBPROGRAMS |
| MENUCTL | Read (chain key 1) | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM529CL with program type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM529CL; requires a source change to modify |
| Internal user number | Passed to the program and used for creation/update audit stamping |
| Per-school authority | None visible in the module -- any authorised user can maintain any subject record |
| Write authority | Add / update / delete; delete suppressed while the subject is in use (SXMESJ check) |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements declared, 14
messages defined, 60 characters).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Subject Code must not be blank !" | Subject code blank on header Enter or detail save | Error line (SCRN1 row 19 / SCRN2 row 20, col 11, red) |
| ERR,2 | "Please key in A or I only !" | Record status blank or not 'A'/'I' at save | Error line + indicator 22 |
| ERR,3 | "Please key in P or W only !" | Declared but never used in the staged source | -- |
| ERR,4 | "Determine who is using Grade Subject before pressing Cmd 05" | DEV500 prompt text for a subject code with no record | n/a (DEV500 prompt) |
| ERR,5 | "Subject does not exist, please check !" | Cmd02 returned a code with no record | Error line + indicator 21 |
| ERR,6 | "Grade Subject Record not exist, please check !" | Header code has no record (Enter or Cmd07) | Error line + indicators 21/22 |
| ERR,7 | "Grade Subject Record already exist,<ADD> not Allowed !" | Add-mode duplicate subject code | Error line + indicator 21 |
| ERR,8 | "Grade Code must not be blanks !" | Declared but never used | -- |
| ERR,9 | "Please key in Y or N only !" | Declared but never used | -- |
| ERR,10 | "Please key in M or G only !" | Declared but never used | -- |
| ERR,11 | "Please key in Maximum Mark for the subject !" | Declared but never used | -- |
| ERR,12 | "Please key in Maximum Grade for the subject !" | Declared but never used | -- |
| ERR,13 | "Please key in Passing Mark for the subject !" | Declared but never used | -- |
| ERR,14 | "Please key in Passing Grade for the subject !" | Declared but never used | -- |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Companion programs not staged | SXM588 (subject search) and SXM587 (listing print) are called but not in staging; their internal behaviour cannot be documented. | BR-005, BR-006 |
| File definitions not staged | SXMMSJ and SXMESJ layouts are inferred from usage only; the owning module of SXMESJ is not identifiable from staged source. | Data Entities, BR-011 |
| Header blank-code error highlights nothing | On the header, ERR,1 sets indicator 22, but the header's subject code field is highlighted by indicator 21 -- the message shows but the field highlight does not trigger. | BR-003 |
| Indicator reuse | Indicators 88/89 serve both as roll-key indicators (display file) and as CHAIN result indicators in the record-load subroutine; harmless in the staged flow but fragile. | Technical Observations (FS sec 23) |
| Unused error messages | ERR,3 and ERR,8-14 (grade code, marks, grades, Y/N, M/G) are declared but never used -- they reference fields this module does not maintain. | BR-013 |
| Delete without confirmation | Cmd24 deletes immediately (when the subject is not in use); no confirmation prompt in the source. | BR-011 |
| Dead code in Cmd02 path | After the found/not-found branches (both of which jump away), a residual SETOF 33 / GOTO START block remains unreachable. | BR-005 |
| Unused indicator 33 | Indicator 33 is set/cleared by the program but not referenced by the display file. | Technical Observations (FS sec 23) |

---

## 12. Considerations for Modernisation

1. **Recover the SXM588 and SXM587 sources** (and the SXMMSJ/SXMESJ file definitions,
   including the owning module of SXMESJ) from the live system before migration.
2. **Fix the header blank-code highlight** (ERR,1 should set indicator 21 on SCRN1, or
   the field keyword should key off 22).
3. **Add a delete confirmation prompt** before DELE.
4. **Replace the DEV500 prompt loop** with a proper "record not found" message.
5. **Remove dead declarations** (ERR,3, ERR,8-14, indicator 33, the unreachable Cmd02
   tail) when re-implementing.
6. **Separate the roll-key and chain-result uses of indicators 88/89.**
7. **Replace shared utilities** (DAT508, DAT507, SBMPGM, DEV500) with native IBM i
   handling or documented services.

---

*End of SXM529 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529FM.DSPF*
*Business rules traced to local staged source: SXM529.RPG, SXM529CL.CLP, SXM529FM.DSPF, plus staged references SCHUSR.pf, MENUCTL.pf, DAT507.rpg, DAT508.rpg, DEV500.rpg, SBMPGM*
*Document standard: Business View v2 | December 2026*