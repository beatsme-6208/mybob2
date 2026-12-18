# SXM540 -- Examiner Master Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S464 -- Examiner Master Maintenance
> **Program:** SXM540 (main), SXM540CL (controller), SXM540FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\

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

The Examiner Master Maintenance module maintains the Examiner Master (SXMENR): one record
per examiner id, linking the examiner to a teacher -- a YMS student-teacher (STCMST, type
'1') or a non-YMS teacher (SXMTCH, type '0') -- with a teacher type, a last-seminar-
attended date (DDMMYYYY entry, YMD storage, must not be in the future), and a remark.

The module supports: searching an existing examiner (Cmd02 via SXM543CL or direct id
entry), viewing with resolved name/type/audit, adding (full validation, default type from
TBLFLD, duplicate-id rejection, grade-record initialisation via SXM545), changing (teacher
type/number changes guarded by the NRIC last-4 match), deleting (blocked while invigilate
grade records exist), and opening the Examiner Invigilate Grade Maintenance for the
selected examiner (Cmd04 via SXM545C2, grade number 999999). Cmd05 prints via SXM549CL.

The duplicate teacher#/type check added 22 Sep 2016 was removed 23 Sep 2016 (commented
out); message 13 is unreachable. The module has no change log and no CLP-level auth beyond
SGM580 in the controller.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM540CL.CLP | CL controller -- SGM580 authority check, then CALL SXM540 (no parameters) | 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\SXM540CL.CLP |
| SXM540.RPG | OPM RPG main program -- screens, validation, file I/O, delete | 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\SXM540.RPG |
| SXM540FM.DSPF | Display file -- SCRN1 (search), SCRN2 (maintenance) | 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\SXM540FM.DSPF |

### 1.2 Scope

In scope: the examiner lifecycle (search, view, add, change, delete), teacher resolution
and termination guard, NRIC change guard, seminar-date validation, grade-initialisation
hand-off (SXM545/SXM545C2), invigilate-grade delete guard. Out of scope: internals of
SXM543CL/SXM549CL/SXM545/SXM545C2/STC501/STC621/ARR004/TBLF03/TBLF04/SGM525/DAT506/
DAT507/DAT508/DEV500.

---

## 2. Program Overview

### 2.1 SXM540CL -- CL Controller

Declares &INNBR=0, &STRNUM, &ASUSR, &MINLVL=1, &SPELVL, &PRGNM='SXM540', &USRLVL,
&CANCOD, &KEY1. RTVUSRPRF -> &ASUSR; CALL SGM580('SCH', &ASUSR, &MINLVL, &INNBR,
&USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL); abort unless &CANCOD = 'OK'; CALL SXM540
with NO parameters.

### 2.2 SXM540 -- Examiner Master Maintenance (main RPG)

OPM RPG, created 07/08/2003 (Janice Tay); modifications: 18 Feb 2011 TeeCH (SXMTCH
address fields 30 -> 40 chars), 22 Sep 2016 (duplicate teacher#/type check), 23 Sep 2016
(allow teacher#/type change if NRIC# same; duplicate check removed), 020919 TAYLH (NRIC
last 4 chars). No CLP-passed parameters. Files: MENUCTL (IF), MENUPRF (IF, keyed), TBLFLD
(IF, keyed), SCHUSR (IF, keyed), SXMTCH (IF, keyed), STCMST (IF, keyed), SXMIVG (IF,
keyed), SXMENR (UF, keyed -- the maintained file); SXMENRL1 F-specs commented out. Calls:
DAT508, DAT507, DAT506, SGM525, SXM543CL, SXM549CL, SXM545, SXM545C2, STC501, STC621,
ARR004, TBLF03, TBLF04, DEV500. Subroutines: GTTNAM, GTNNAM, GETTYP. Flow: SCRN1 (search)
-> GETREC (display) -> SCR02 (maintenance: add or change) -> back.

### 2.3 SXM540FM -- Display File

SCRN1 ('SXM540-1'): examiner id (WXRNUM, 8Y0 input), teacher name (output, 40A), error
field, keys Cmd01/02/04/05/07/09, ROLLUP(88)/ROLLLDOWN(89). SCRN2 ('SXM540-2'): examiner
id (protected in change mode), teacher name (output), teacher # (5Y0 input), type (1A
input, '?' in add mode) + type description (output), last seminar attended (8Y0 DMY
input), remark (40A input), updated-by audit rows (view mode only), error field, keys
Cmd01/07, Cmd02+Cmd03 (add mode only), Cmd24 (change mode only). Device carries
REF(*LIBL/TBLBYR).

---

## 3. Functional Specification

### 3.1 SXM540CL -- Launch and Authority

RTVUSRPRF -> SGM580 (PRGNM 'SXM540'). On 'OK', CALL SXM540 (no PARM).

### 3.2 SXM540 -- Initialisation

CALL DAT508 -> SCDATE (screen date with century); DAT507 -> WSYSD (system date YMD);
OPEN/CHAIN(1)/CLOSE MENUCTL; CHAIN MENUPRF by USERID -> INUSR# (0 when missing). KENRL1
KLIST = WXETTY + WXRTNU (defined but its only use is commented out).

### 3.3 SXM540 -- Search Screen (SCRN1)

Cmd01 ends. Cmd02: SXM543CL examiner search; non-zero return -> chain SXMENR -> found ->
GETREC. Cmd05: CALL SXM549CL; return. Cmd09: indicator 51 on, id zeroed, GOTO GETREC
(coded path takes the DEV500 not-found branch -- BR-008, flagged). Enter validation: id
mandatory (01) + must exist (02); name resolved via STCMST/SXMTCH + ARR004; NRIC last 4
kept. Cmd04 (after validation): CALL SXM545C2 with the id and grade number 999999.
Cmd07: fall through to GETREC. Roll 88/89: READ/READPS over SXMENR with key resets;
resolve teacher name; stay on SCRN1.

### 3.4 SXM540 -- GETREC (Display Existing Record)

Clear work fields; chain SXMENR on WXRNUM (9998). Not found: DEV500 warning popup
(message 10 "Determine who is using event code before pressing Cmd 05.") with key-'1'
exit / retry loop. Found (N99): load teacher number/type (work ZXRTNU/ZXETTY keep the
originals), remark; resolve name via STCMST (type '1', GTTNAM) or SXMTCH (GTNNAM) +
ARR004; NRIC last 4 -> ZXNRIC; type description via TBLF04 'SXETTY'; seminar date YMD ->
DMY (DAT507) -> VXLSMR; updated audit: VXRSUD = DAT507(SXRSUD), WXRSUH = SXRSUH, WXRSUD =
SXRSUM, WXRSUT = SCHNAM (SCHUSR chain, best effort). For new records (51): TBLFLD default
-- READE table 'SXETTY' until TBLDEF='Y' -> WXETTY/WXETYT defaults. Then SCR02.

### 3.5 SXM540 -- SCR02 Commands and Validation (Cmd07)

Cmd01 -> SCR01. Cmd02 (add only): STC501 teacher search -> WXRTNU, type forced '1'.
Cmd03 (add only): STC621 -> WXRTNU, type forced '0'. Cmd24 (change only): SXMIVG chain --
grade record exists -> message 09 block; else DELE SXMENR -> SCR01. Add validation (51):
id mandatory (01) + must not exist (11). Both modes: teacher # mandatory (05/22); type
mandatory (03/23), '?' -> TBLF03 'SXETTY' (fallback XXETTY), GETTYP/TBLF04 validity
(04/23), XXETTY saved; type '1' -> STCMST chain: found -> GTTNAM + WXNRIC = NRIC last 4
+ STQDAT termination check (14/2223); type '0' -> SXMTCH chain: found -> GTNNAM + WXNRIC;
chain fail -> 06/22. Change mode: type/number changed -> NRIC last 4 must match (15/
2223). Seminar date: zero (07/24); SGM525 format (08/24); DAT506 range (24, DAT506 fills
ERROR); must be <= system date (12/24); convert DMY -> YMD.

### 3.6 SXM540 -- Write, Update, and Add Hand-off

Change (N51): re-chain; found -> move teacher #, type, seminar date, remark; restamp
updated audit (SXRSUD = WSYSD, SXRSUH = TIME, SXRSUM = INUSR#); UPDAT RSXMENR; GOTO START
(search screen). Add (51): fill full record (id, teacher #, type, seminar YMD, remark,
created audit SXRSCD/SXRSCH/SXRSCM, updated audit); WRIT RSXMENR; CALL SXM545 with the
new id and grade code 0 (grade-record initialisation); zero the work id; GOTO GETREC
(record found -> redisplay; the TBLFLD default block re-runs because 51 is still on).

---

## 4. Logical Application Structure

Single RPG program, two screens, three subroutines (GTTNAM, GTNNAM, GETTYP), one ERR table
(15 messages, one unreachable). Control flow: SCRN1 loop with tags START, GETREC, RETRY,
SCR02; indicator 51 distinguishes add mode from view/change mode.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Controller checks authority (SGM580) and calls the program.
2. Startup: screen date (DAT508), system date, screen text, audit user number from
   MENUPRF.
3. Search screen: enter or search the examiner id (Cmd02/SXM543CL); roll keys page
   through the file; Cmd09 starts an add (coded path flagged); Cmd04 opens grade
   maintenance (SXM545C2); Cmd05 prints (SXM549CL).
4. Enter/Cmd07 validates the id and requires the record to exist; GETREC loads it.
5. Maintenance screen (view/change): teacher #, type, seminar date, remark editable;
   Cmd07 re-validates and updates in place; Cmd24 deletes (grade-guarded).
6. Maintenance screen (add): full entry; Cmd07 writes the record, initialises grade
   records via SXM545, and redisplays.
7. Cmd01 returns/exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu launch] --> B{SGM580 authority OK}
    B -- no --> Z[End program]
    B -- yes --> C[Init screen date DAT508, audit user from MENUPRF]
    C --> D[Search screen SCRN1]
    D --> E{Key chosen}
    E -- Cmd01 --> Z
    E -- Cmd02 --> F[SXM543CL examiner search] --> G{Record found}
    G -- yes --> H[GETREC load record] --> I[Maintenance screen SCRN2]
    G -- no --> D
    E -- Cmd04 --> J[Call SXM545C2 grade maint, grade 999999] --> D
    E -- Cmd05 print --> K[Call SXM549CL] --> D
    E -- Cmd09 add --> L[Add mode, zeroed id, coded path hits DEV500 warning - flagged] --> D
    E -- plain Enter --> M{Id valid and record exists}
    M -- errors --> D
    M -- Cmd07 found --> H
    I --> N{Cmd}
    N -- Cmd01 --> D
    N -- Cmd24 change mode --> O{Invigilate grade records exist}
    O -- yes --> P[Message 09 block delete] --> I
    O -- no --> Q[Delete record] --> D
    N -- Cmd07 add mode --> R{Validate id, teacher, type, termination, NRIC, date}
    R -- fail --> I
    R -- pass --> S[Write record, call SXM545 grade init, redisplay] --> I
    N -- Cmd07 change mode --> T{Validate fields, NRIC guard}
    T -- fail --> I
    T -- pass --> U[Update record, updated audit, return to search] --> D
```

---

## 6. Decision Logic

### 6.1 Examiner Id Validation (Both Screens)

SCRN1 Enter: zero -> message 01; chain failure -> message 02. Add mode: chain FOUND ->
message 11 (duplicate). Search Enter requires existence (view path); add forbids it.

### 6.2 Teacher Validation

Type '1': STCMST chain; found -> name + NRIC last 4 + termination check (STQDAT non-zero
and <= system date -> message 14). Type '0': SXMTCH chain; found -> name + NRIC last 4.
Chain failure (either type) -> message 06.

### 6.3 NRIC Change Guard (Change Mode Only)

If type OR teacher number differs from the loaded originals, WXNRIC (entered NRIC last 4)
must equal ZXNRIC (loaded NRIC last 4); mismatch -> message 15.

### 6.4 Seminar Date Validation

Zero -> 07; SGM525 format failure -> 08; DAT506 range failure -> indicator 24 (DAT506
fills ERROR); YMD value > system date -> 12.

### 6.5 Delete Guard

SXMIVG chain on examiner id: record exists -> message 09, block; else DELE SXMENR.

---

## 7. State Transitions

| State | Entry | Exit | Notes |
|---|---|---|---|
| Search screen (SCRN1) | Startup, post-update returns | Cmd02/04/05/09/rolls | Validation on Enter |
| View/change mode (SCRN2) | GETREC found record | Cmd01 -> SCR01; Cmd07 -> change; Cmd24 -> delete | Indicator 51 off; id protected |
| Add mode (SCRN2) | Cmd09 (coded path flagged) or post-add redisplay | Cmd07 -> write -> GETREC redisplay; Cmd01 -> SCR01 | Indicator 51 on |
| Warning loop | GETREC not found | Key '1' -> SCR01; other keys retry | DEV500 popup, message 10 |

---

## 8. Business Rules

### BR-001: The Controller Performs an SGM580 Authority Check Before Launching the Program

SXM540CL retrieves the current user profile (RTVUSRPRF), then calls SGM580 with group
'SCH', the user name, MINLVL = 1, and PRGNM = 'SXM540'. If the cancel code (&CANCOD) is
not 'OK', the controller ends. When authorised, it calls SXM540 with NO parameters -- the
program takes the user identity from the job: it reads the job's system user ID (SDS
positions 254-263), chains the Menu User Profile Master (MENUPRF), and takes MENUSR as
the user number INUSR# (0 when the chain fails). MENUCTL is opened, chained once (key 1),
and closed at startup for screen text.

Source: SXM540CL.CLP lines 19-28 (SGM580 call lines 20-21; abort lines 22-23; CALL SXM540
line 28 -- no PARM clause); SXM540.RPG lines 41-42 (SDS fields), lines 68-74 (MENUCTL /
MENUPRF chains -> INUSR#).

### BR-002: Screen Date Comes From DAT508 (Not DATE10)

Unlike most sibling modules, SXM540 calls DAT508 (not DATE10) for the screen date with
century (SCDATE), then DAT507 converts DMY -> YMD into WSYSD (the system date used for
audit stamps and date validations). TIME supplies the system time at update points.

Source: SXM540.RPG lines 51-60 (DAT508 -> SCDATE; DAT507 -> WSYSD), lines 511, 524 (TIME).

### BR-003: The Examiner Id Is the Record Key

The search screen holds a single input -- the examiner id (WXRNUM, 8,0). The SXMENR
record is chained on it (SXRNUM). A record carries: teacher number (SXRTNU), teacher type
(SXETTY: '1' = YMS/student-teacher, '0' = non-YMS teacher), last seminar attended date
(SXLSMR, YMD), remark (SXRDSC, 40 chars), created audit (SXRSCD/SXRSCH/SXRSCM), and
updated audit (SXRSUD/SXRSUH/SXRSUM).

Source: SXM540.RPG F-spec line 33 (SXMENR UF K); chains at lines 96, 162, 206, 343, 356,
504; DSPF SCRN1 line 41 (WXRNUM 8Y0 input).

### BR-004: Cmd02 -- Search Examiner (SXM543CL) Opens an Existing Record

Cmd02 calls SXM543CL passing the current examiner id and a return field; a zero return
cancels. When an id returns, the program chains SXMENR; when found, it jumps to GETREC
(display). SXM543CL is not staged; its search behaviour: Unable to determine from source
code.

Source: SXM540.RPG lines 90-98 (Cmd02 handler).

### BR-005: Enter on the Search Screen Validates the Examiner Id and Resolves the Name

On Enter, the examiner id must be non-zero (message 01 "Examiner Id must be entered.",
indicator 21) and must exist in SXMENR (message 02 "Examiner Id is not valid.", indicator
21 -- chain failure). When found, the teacher name is resolved: type '1' chains STCMST
(YMS student-teacher master) on the teacher number and runs GTTNAM; otherwise SXMTCH
(non-YMS teacher master) is chained and GTNNAM runs. Both name subroutines call ARR004,
which assembles a 44-character name from first/last/other name parts (STFNAM/STLNAM/
STONAM or SXFNAM/SXLNAM/SXONAM) and moves it to WXRNAM. The teacher's NRIC is split via
the NRIC data structure (XCP1 = positions 1-5, XCP2 = positions 6-9); per the 020919
change "Chg to last 4 char for NRIC", only the LAST 4 characters (XCP2) are kept for
display (ZXNRIC) and comparison (WXNRIC). A plain Enter that is not Cmd07 redisplays the
search screen; Cmd07 falls through to GETREC.

Source: SXM540.RPG lines 155-177 (validation), lines 188-189 (NKG), lines 545-567 (GTTNAM/
GTNNAM), lines 43-47 (NRIC DS), lines 235-255 (02099 NRIC last-4 handling in GETREC);
error table lines 589-603.

### BR-006: Cmd04 -- Mtd Invigilate Grade Opens SXM545C2

Cmd04 (after the id validation of BR-005) calls SXM545C2 passing the examiner id and the
constant grade number 999999, then returns to the search screen. The direct "CALL
'SXM545'" line immediately above is commented out (22096C*** marker). The meaning of
grade number 999999 beyond its use as the constant second parameter: Unable to determine
from source code. SXM545C2 is staged in the SXM545 folder (module S465).

Source: SXM540.RPG lines 180-186 (Cmd04 handler; commented CALL line 181).

### BR-007: Cmd05 -- Print (SXM549CL)

Cmd05 calls SXM549CL (no parameters) and returns to the search screen. SXM549CL is not
staged; the print layout: Unable to determine from source code.

Source: SXM540.RPG lines 101-104 (Cmd05 handler).

### BR-008: Cmd09 -- Add Rec (Coded Path Flagged)

Cmd09 turns ON indicator 51 (add mode), zeroes the examiner id, and jumps to GETREC. As
coded, GETREC chains SXMENR on the ZEROED id, which finds no record and takes the
not-found branch: the DEV500 warning popup (message 10 "Determine who is using event
code before pressing Cmd 05." -- note the message names "event code", a copy/paste artifact
from another module) is raised, and key '1' returns to the search screen while any other
key retries the chain. How add mode was intended to be reached beyond the coded path:
Unable to determine from source code. Flagged as a latent defect. (The add WRITE path
itself is fully coded -- see BR-020 -- and after a successful write the program re-enters
GETREC, where the new record is found and redisplayed.)

Source: SXM540.RPG lines 107-111 (Cmd09 handler; comment reads "CMD 05" -- artifact),
lines 191-225 (GETREC / DEV500 loop), line 535 (post-write GOTO GETREC).

### BR-009: Roll Keys Page Through the Examiner Master

ROLLUP (indicator 88) reads the next SXMENR record (READ; on end-of-file the key is reset
to zero, SETLL, and read again); ROLLDOWN (indicator 89) uses READPS/SETGT with a
high-values reset. Each loaded record resolves the teacher name via STCMST (type '1') or
SXMTCH (otherwise) + ARR004. The screen stays on SCRN1.

Source: SXM540.RPG lines 114-132 (indicator 88), lines 134-152 (indicator 89).

### BR-010: A Found Record Is Displayed With Resolved Name, Type Description, and Audit

When the examiner record is found (GETREC, chain indicator 9998), the program loads the
teacher number, teacher type (work ZXRTNU/ZXETTY keep the loaded originals for later
change comparison), and remark; resolves the teacher name via STCMST/SXMTCH + ARR004 and
keeps the NRIC last 4 (ZXNRIC); translates the teacher type through TBLF04 table 'SXETTY'
(WXETYT description); converts the last seminar date YMD -> DMY (DAT507) into VXLSMR; and
loads the updated audit: VXRSUD = DAT507(SXRSUD), WXRSUH = SXRSUH, WXRSUD = SXRSUM, and
WXRSUT = SCHNAM via a School User Master (SCHUSR) chain on SXRSUM (best effort). When the
record is NOT found, the DEV500 warning (message 10) loop runs (BR-008).

Source: SXM540.RPG lines 228-288 (N99 display block); TBLF04 lines 258-268; DAT507 lines
271-282; SCHUSR lines 286-287.

### BR-011: New Records Take the Default Teacher Type From TBLFLD

For a new record (indicator 51), the program reads the Table Field file (TBLFLD): SETLL +
READE on table name 'SXETTY' until a row with TBLDEF = 'Y' is found; that row's TBLVAL
becomes the default teacher type (WXETTY) and TBLDSC the default description (WXETYT).
This default block re-runs whenever GETREC is re-entered with indicator 51 still on
(including the redisplay after an add write).

Source: SXM540.RPG lines 291-304 (For New Rec 51 DO block).

### BR-012: Screen Keys and Field Protection

Cmd01 returns to the search screen. Cmd02 (add mode only -- CF02 conditioned on indicator
51) calls STC501 (teacher search); a zero return cancels; otherwise the returned teacher
number becomes WXRTNU and the type is forced to '1'. Cmd03 (add mode only) calls STC621
(non-YMS teacher search); otherwise the number becomes WXRTNU and the type is forced to
'0'. Cmd24 (change mode only -- CF24 conditioned on indicator N51) deletes the record
(BR-013). The examiner id is protected in change mode (N51 DSPATR(PR)); the teacher
number, type, seminar date, and remark are editable in both modes; the '?' help mark
beside the type appears in add mode. Source-marker note: the Cmd02 handler block (lines
318-324) carries '-' artifacts in the sequence area of its DO/END lines while its body
lines carry the '|' modification marker seen on other active 22096/23096 code; column 7
holds no comment marker, so the block reads as ACTIVE code; flagged for verification
against the live source.

Source: SXM540.RPG lines 314 (Cmd01), 318-324 (Cmd02/STC501), 327-333 (Cmd03/STC621),
336-346 (Cmd24); DSPF SCRN2 lines 68-72 (keys), 98 (N51 protect), 142 ('?' at 51).

### BR-013: Cmd24 -- Delete Requires No Invigilate Grade Records

Delete (change mode only): the program chains the Examiner Invigilate Grade file (SXMIVG)
on the examiner id; when a grade record EXISTS, message 09 "Examiner's invigilate grade
rec exist. Not allow to delete." is raised (indicator 21) and the delete is blocked. When
no grade record exists, the examiner record is re-chained and deleted (DELE SXMENR), then
the search screen redisplays. No delete audit or change-log entry is written.

Source: SXM540.RPG lines 336-346.

### BR-014: Add-Mode Validation of the Examiner Id

In add mode (indicator 51) the examiner id must be non-zero (message 01, indicator 21)
and must NOT already exist in SXMENR (message 11 "Examiner Id already exist.", indicator
21 -- chain found raises the error).

Source: SXM540.RPG lines 349-363 (Do 51 validation).

### BR-015: Teacher Number, Type, and Teacher Existence/Termination Checks

Teacher number (WXRTNU): zero -> message 05 "Teacher # must be entered." (indicator 22).
Teacher type (WXETTY): blank -> message 03 (indicator 23); '?' -> TBLF03 for table
'SXETTY' (fallback: previously entered value XXETTY); subroutine GETTYP translates the
type through TBLF04 table 'SXETTY' -- failure -> message 04 (indicator 23); the accepted
value is saved to XXETTY. Teacher existence: type '1' chains STCMST on the teacher
number; when found, the name is resolved (GTTNAM) and the NRIC last 4 loaded (WXNRIC),
and -- when the teacher's termination date STQDAT is non-zero AND <= the system date --
message 14 "Teacher already terminated." is raised (indicators 22, 23). Type '0' chains
SXMTCH; when found, GTNNAM resolves the name and loads the NRIC last 4. If the relevant
chain fails (either type), message 06 "Teacher # is not valid." is raised (indicator 22).

Source: SXM540.RPG lines 365-432 (teacher# 365-370, type 372-397, type-1 block 398-415,
type-0 block 416-427, chain-fail 428-432); GETTYP subroutine lines 571-586.

### BR-016: Changing Teacher or Type Requires the Same NRIC (Last 4)

In change mode (indicator 51 off -- 23096 check "*IN51 IFEQ '0'"), when the entered
teacher type differs from the loaded type (ZXETTY) OR the entered teacher number differs
from the loaded number (ZXRTNU), the NRIC last 4 must match: if WXNRIC differs from
ZXNRIC, message 15 "Teacher does not have same NRIC no. Not allow to change." is raised
(indicators 22, 23). This implements the 23 Sep 2016 change "Allow to change teacher#/
Type if NRIC# same" -- the same person may be re-linked, a different person may not.

Source: SXM540.RPG lines 434-444; header change notes lines 16-19.

### BR-017: The Duplicate Teacher#/Type Check Is Commented Out (Message 13 Unreachable)

The 22 Sep 2016 change added a duplicate check: KENRL1 (teacher type + teacher number)
chained against the SXMENRL1 logical, raising message 13 "Teacher#/Type already exist in
examiner master." (indicators 22, 23). The 23 Sep 2016 change removed it -- "allow to
have 2 examiner# 1 for higher grade and 1 for lower grade": the KENRL1 chain, the ERR-13
block, and the SXMENRL1 F-specs (lines 31-32) are all commented out (23096C** / 23096C*
markers). Message 13 remains in the ERR table but is currently UNREACHABLE; the same
teacher+type may therefore appear on two examiner records.

Source: SXM540.RPG lines 446-455 (commented block + note "Remove on 23/9/16"), lines
31-32 (commented F-specs), error table line 601 (message 13).

### BR-018: The Last Seminar Date Must Be Valid, In Range, and Not in the Future

Last seminar attended date (VXLSMR, entered DDMMYYYY): zero -> message 07 "Last seminar
attended date is not valid." (indicator 24). SGM525 validates the DDMMYYYY format --
failure -> message 08 (indicator 24). DAT506 validates the year range -- failure ->
indicator 24 (DAT506 writes the ERROR text itself; it is passed the ERROR field). The
date is then converted DMY -> YMD (DAT507) into WXLSMR, and must be <= the system date
(WSYSD), else message 12 "Last seminar attended date must be <= system date." (indicator
24).

Source: SXM540.RPG lines 457-498; error table lines 595-600.

### BR-019: Change Mode Updates Teacher, Type, Seminar Date, and Remark Only

When the screen was opened in view/change mode (indicator 51 off) and Cmd07 is pressed,
the program re-chains the record; when still found, teacher number, teacher type, last
seminar date, and remark are moved into the buffer, the updated audit is restamped (SXRSUD
= WSYSD, SXRSUH = TIME, SXRSUM = INUSR#), and the record is updated (UPDAT RSXMENR). The
key (examiner id) and the created audit are never changed. The program then returns to
the START tag and redisplays the search screen.

Source: SXM540.RPG lines 502-516 (N51 change block), line 538 (GOTO START).

### BR-020: Add Writes the Record, Then Initialises the Examiner's Grade Records

In add mode on Cmd07 (after all validations), the record buffer is filled: examiner id,
teacher number, teacher type, last seminar date (YMD), remark, created audit (SXRSCD =
WSYSD, SXRSCH = TIME, SXRSCM = INUSR#), and updated audit (SXRSUD/SXRSUH/SXRSUM). The
record is written (WRIT RSXMENR); then SXM545 is called directly with the new examiner id
and grade code 0 (initialising that examiner's invigilate grade records -- SXM545's
internals are module S465); the work examiner id is zeroed and the program jumps to
GETREC, where the new record is found and redisplayed (with indicator 51 still on, so the
TBLFLD default-type block of BR-011 re-runs on the redisplay).

Source: SXM540.RPG lines 517-536 (add write block; SXM545 call lines 531-533; GOTO
GETREC line 535).

### BR-021: No Change Log Is Written

SXM540 calls no change-log utility (no CHG001) -- there is no log subroutine anywhere in
the source, and deletes are not logged. The only audit is the record's own created/
updated fields. The reason: Unable to determine from source code.

Source: SXM540.RPG (absence of CHG001/log calls); delete path lines 336-346 (no log).

### BR-022: Teacher Master Resolution Depends on the Teacher Type

Type '1' = YMS student-teacher, resolved against STCMST (name parts STFNAM/STLNAM/
STONAM, NRIC STNRIC, termination date STQDAT). Type '0' = non-YMS teacher, resolved
against SXMTCH (name parts SXFNAM/SXLNAM/SXONAM, NRIC SXNRIC). ARR004 assembles the
display name from the three parts (44 chars). Per the 18 Feb 2011 change, SXMTCH address
fields were extended from 30 to 40 characters. The business meaning of the STQDAT
termination check (BR-015) beyond "terminated teachers cannot be new examiners": Unable to
determine from source code.

Source: SXM540.RPG lines 123-129, 143-149, 164-170, 233-255, 398-427; subroutines
lines 545-567; header note lines 7-10.

### BR-023: The Teacher Type Description Comes From TBLF04 Table 'SXETTY'

The type description (WXETYT) is translated through TBLF04 table 'SXETTY' at display time
(GETREC) and at validation time (GETTYP). The '?' help key uses TBLF03 to fetch the
table's first value. The DSPF carries REF(*LIBL/TBLBYR); its role beyond the reference:
Unable to determine from source code.

Source: SXM540.RPG lines 258-268, 571-586, 379-390; DSPF line 6.

---

## 9. User Stories

### US-001 | Reach the Examiner Master Through the Menu

**As a** School administration user,
**I want to** open the Examiner Master Maintenance from the menu,
**so that** I can search and maintain examiners.

**Acceptance Criteria**

- Given I select the module from the menu, then SXM540CL checks my authority via SGM580
  (group 'SCH', PRGNM 'SXM540', MINLVL 1) and aborts unless the cancel code is 'OK'
  (BR-001).
- Given the module opens, then the examiner id field is blank and the screen shows the
  current system date/time (BR-001, BR-002).
- Given the audit identity, then the user number is taken from the Menu User Profile Master
  (MENUPRF) by job user ID and stamped on every written record (BR-001).

**Business Rules Covered:** BR-001, BR-002

### US-002 | Search for an Examiner

**As a** Exam administration user,
**I want to** search for an examiner by examiner id,
**so that** I can view, change, or delete the record.

**Acceptance Criteria**

- Given I press Cmd02, then the examiner search (SXM543CL) returns an id; when the record
  exists, the maintenance screen opens in view/change mode (BR-004).
- Given I press Enter with a typed id, then the id must be non-zero (message 01) and must
  exist (message 02); the teacher name resolves from STCMST (type '1') or SXMTCH, with
  only the last 4 NRIC characters kept (BR-005).
- Given the Roll Up / Roll Down keys, then the program pages through examiner records,
  resolving the teacher name for the record landed on (BR-009).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-009, BR-010

### US-003 | Add a New Examiner

**As a** Exam administration user,
**I want to** create an examiner record linked to a teacher,
**so that** the teacher can invigilate exams.

**Acceptance Criteria**

- Given I press Cmd09, then add mode is set (indicator 51); as coded the program jumps to
  GETREC with a zeroed id and takes the DEV500 warning branch -- intended add entry:
  Unable to determine from source code; flagged latent defect (BR-008).
- Given the maintenance screen in add mode, then the teacher number must be entered
  (message 05) and the type entered (message 03) and translate via table SXETTY (message
  04); Cmd02/Cmd03 teacher searches (STC501 / STC621) force type '1' / '0' (BR-012,
  BR-015).
- Given the teacher, then it must exist in STCMST or SXMTCH per type (message 06); a
  terminated YMS teacher (STQDAT set and past) is rejected (message 14) (BR-015).
- Given the last seminar attended date, then it must be non-zero (message 07), valid
  DDMMYYYY (message 08), in range per DAT506, and not later than the system date (message
  12) (BR-018).
- Given the examiner id, then it must be non-zero (message 01) and not already exist
  (message 11) (BR-014).
- Given all checks pass, then the record is written with full created/updated audit, SXM545
  is called with the new id and grade code 0 to initialise grade records, and the record
  is redisplayed (BR-020). New records take the default teacher type from TBLFLD (BR-011).
  No change-log entry is written (BR-021).

**Business Rules Covered:** BR-008, BR-011, BR-012, BR-014, BR-015, BR-018, BR-020, BR-021

### US-004 | Change an Examiner's Teacher Link

**As a** Exam administration user,
**I want to** change the teacher, teacher type, seminar date, or remark of an existing
examiner,
**so that** examiner records stay accurate.

**Acceptance Criteria**

- Given a record opened in view/change mode, then the examiner id is protected; teacher
  number, type, seminar date, and remark are editable (BR-012).
- Given I change the teacher number or type, then the NRIC last 4 must match the loaded
  person's, else message 15 blocks the change (BR-016).
- Given I press Cmd07, then validations re-run (messages 03-08, 12, 14); the record is
  updated with the updated audit stamp only; key and created audit are immutable; the
  search screen redisplays (BR-019).
- Given two examiner records for the same teacher+type, then they are allowed -- the
  duplicate check was removed 23 Sep 2016 (message 13 unreachable) (BR-017).

**Business Rules Covered:** BR-012, BR-015, BR-016, BR-017, BR-018, BR-019, BR-021

### US-005 | Delete an Examiner

**As a** Exam administration user,
**I want to** delete an examiner record,
**so that** examiners who no longer invigilate are removed.

**Acceptance Criteria**

- Given I press Cmd24 (change mode only), then the program checks the Examiner Invigilate
  Grade file: if a grade record exists, deletion is blocked (message 09) (BR-013).
- Given no grade record exists, then the examiner record is deleted and the search screen
  redisplays; no delete audit is written (BR-013, BR-021).

**Business Rules Covered:** BR-012, BR-013, BR-021

### US-006 | Maintain the Examiner's Invigilate Grades and Print

**As a** Exam administration user,
**I want to** open the invigilate grade maintenance for an examiner and print the listing,
**so that** I can manage grades and keep paper records.

**Acceptance Criteria**

- Given I press Cmd04 with a valid examiner id, then SXM545C2 is called with the examiner
  id and the constant grade number 999999 (meaning: Unable to determine from source code)
  (BR-006).
- Given I press Cmd05, then SXM549CL is called and control returns to the search screen;
  the report layout: Unable to determine from source code (BR-007).

**Business Rules Covered:** BR-006, BR-007

### US-007 | Exit the Module

**As a** Exam administration user,
**I want to** close the module at any time,
**so that** I can return to the menu.

**Acceptance Criteria**

- Given I press Cmd01 on the search screen, then the program ends.
- Given I press Cmd01 on the maintenance screen, then the search screen redisplays without
  changes (BR-012).

**Business Rules Covered:** BR-005, BR-012

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Master Maintenance (SXM540CL / SXM540)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMENR, STCMST, SXMTCH, SXMIVG, TBLFLD, MENUPRF, MENUCTL, SCHUSR
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Seven database files are accessed directly by the SXM540 module. There is NO change-log
file. The central entity is the **Examiner** (SXMENR -- the maintained file, keyed by
examiner id). Each examiner links to one **Teacher Person** -- either a YMS student-teacher
(STCMST, type '1') or a non-YMS teacher (SXMTCH, type '0'). The **Examiner Invigilate
Grade** file (SXMIVG) holds the grades an examiner may invigilate; its existence blocks
deletion of the examiner, and it is initialised (via SXM545) when an examiner is added.
The **Table Field** file (TBLFLD) supplies the default teacher type. The **Menu User
Profile Master** (MENUPRF) supplies the audit user number. System Control (MENUCTL)
provides screen text; the **School User Master** (SCHUSR) resolves the updated-by user
number.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner | SXMENR | SCSRC | Examiner Id (SXRNUM) | Central -- add / update / delete one examiner record |
| YMS Student-Teacher Master | STCMST | SCSRC | Teacher Number (STFNAM parts, STNRIC, STQDAT) | Type '1' teacher source: name, NRIC (last 4), termination date |
| Non-YMS Teacher Master | SXMTCH | SCSRC | Teacher Number (SXFNAM parts, SXNRIC) | Type '0' teacher source: name, NRIC (last 4) |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner Id (first key part, inferred) | Read -- existence blocks examiner deletion |
| Table Field | TBLFLD | MMSRC | Table Name + value rows | Default teacher type for new records (TBLDEF='Y' row of table 'SXETTY') |
| Menu User Profile Master | MENUPRF | SCSRC (staged as MENUPRF.pf in _SUBPROGRAMS) | System user ID | Supplies MENUSR -> INUSR#, the audit user number |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves the updated-by user number to a name (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER {
        numeric ExaminerIdKey
        numeric TeacherNumber
        string TeacherType
        numeric LastSeminarDate
        string Remark
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
        string NricNumber
        numeric TerminationDate
    }
    NON_YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
        string NricNumber
    }
    EXAM_INVIGILATE_GRADE {
        numeric ExaminerIdKey
        string GradeKeyParts
    }
    TABLE_FIELD_DEFAULT {
        string TableName
        string TableValue
        string TableDescription
        string DefaultFlag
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
    EXAMINER }o--o| YMS_TEACHER : "type 1 teacher"
    EXAMINER }o--o| NON_YMS_TEACHER : "type 0 teacher"
    EXAMINER ||--o{ EXAM_INVIGILATE_GRADE : "grades"
    EXAM_INVIGILATE_GRADE }o--|| EXAMINER : "blocks delete"
    TABLE_FIELD_DEFAULT ||--o{ EXAMINER : "default type for"
    EXAMINER }o--o| MENU_USER_PROFILE : "audit user from"
    EXAMINER }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER : "screen header for"
```

> **Rendering note:** EXAMINER reaches YMS_TEACHER or NON_YMS_TEACHER depending on the
> teacher type ('1' or '0') -- application-enforced, not a database constraint. The NRIC
> is reduced to its last 4 characters (XCP2 of the NRIC data structure) on the examiner
> side for the change-guard comparison. EXAM_INVIGILATE_GRADE's remaining key parts are
> not provable from this module (only the examiner-id chain is used here). No change-log
> entity exists for this module.

### 9A.3 Entity Definitions

#### 9A.3.1 Examiner (SXMENR)

**Purpose:** The central maintained store: one record per examiner id. Add / update /
delete; the only file written (or deleted) directly by this module.

> **Gap:** the SXMENR file source is not staged. Fields below provable from SXM540.RPG
> usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id (key) | SXRNUM | Numeric 8,0 | PK (inferred) | The single search/maintenance field |
| Teacher Number | SXRTNU | Numeric 5,0 | -- | Joins STCMST (type '1') or SXMTCH (type '0') |
| Teacher Type | SXETTY | Character 1 | -- | '1' = YMS student-teacher, '0' = non-YMS; translated via TBLF04 table 'SXETTY'; default from TBLFLD |
| Last Seminar Date | SXLSMR | Numeric 8,0 (YMD) | -- | Entered DDMMYYYY, validated (SGM525/DAT506), stored YMD; must be <= system date |
| Remark | SXRDSC | Character 40 | -- | Free-text remark |
| Created Date | SXRSCD | Numeric 8,0 (YMD) | -- | WSYSD at add |
| Created Time | SXRSCH | Numeric 6,0 | -- | TIME at add |
| Created By | SXRSCM | Numeric 5,0 | -- | INUSR# at add |
| Updated Date | SXRSUD | Numeric 8,0 (YMD) | -- | WSYSD at add and every change |
| Updated Time | SXRSUH | Numeric 6,0 | -- | TIME at add and every change |
| Updated By | SXRSUM | Numeric 5,0 | -- | INUSR# at add and every change; resolved to a name via SCHUSR for display |

#### 9A.3.2 YMS Student-Teacher Master (STCMST)

**Purpose:** Register of YMS student-teachers. Read-only (type '1'). Chained by teacher
number to resolve the name parts, NRIC, and termination date.

> **Gap:** the STCMST file source is staged only as a reference copy in the SST930 folder.
> Fields below are provable from SXM540.RPG usage only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key, program field WXRTNU/SXRTNU) | Numeric 5,0 | PK (inferred) | From the examiner record |
| First Name | STFNAM | Character -- | -- | ARR004 name assembly part 1 |
| Last Name | STLNAM | Character -- | -- | ARR004 name assembly part 2 |
| Other Name | STONAM | Character -- | -- | ARR004 name assembly part 3 |
| NRIC Number | STNRIC | Character 9 | -- | Only the last 4 chars (XCP2) are kept for the change guard |
| Termination Date | STQDAT | Numeric 8,0 | -- | Non-zero AND <= system date -> "Teacher already terminated" (message 14) |

#### 9A.3.3 Non-YMS Teacher Master (SXMTCH)

**Purpose:** Register of non-YMS teachers. Read-only (type '0'). Chained by teacher
number to resolve the name parts and NRIC. Per the 18 Feb 2011 change, its address fields
were extended from 30 to 40 characters (not used by this module beyond the note).

> **Gap:** the SXMTCH file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key, program field WXRTNU/SXRTNU) | Numeric 5,0 | PK (inferred) | From the examiner record |
| First Name | SXFNAM | Character -- | -- | ARR004 name assembly part 1 |
| Last Name | SXLNAM | Character -- | -- | ARR004 name assembly part 2 |
| Other Name | SXONAM | Character -- | -- | ARR004 name assembly part 3 |
| NRIC Number | SXNRIC | Character 9 | -- | Only the last 4 chars (XCP2) are kept for the change guard |

#### 9A.3.4 Examiner Invigilate Grade (SXMIVG)

**Purpose:** Grades an examiner may invigilate. Read-only here: the module chains SXMIVG
on the examiner id; existence blocks deletion (message 09). The file is populated by
SXM545 (called on add with grade code 0; opened via SXM545C2 from Cmd04 with grade
999999) -- module S465.

> **Gap:** the SXMIVG file source is not staged; only the examiner-id chain is provable.
> Remaining key parts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | (chain key, program field WXRNUM) | Numeric 8,0 | Key part 1 (inferred) | Chain-only use in this module |

#### 9A.3.5 Table Field (TBLFLD)

**Purpose:** Table field definitions/defaults. Read-only. For new records: SETLL + READE
on table name 'SXETTY' until TBLDEF = 'Y'; TBLVAL becomes the default teacher type,
TBLDSC the default description.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Table Name | TBLNAM (program field) | Character 6 | 'SXETTY' |
| Table Value | TBLVAL | Character 6 | Default type value |
| Table Description | TBLDSC | Character 35 | Default type description |
| Default Flag | TBLDEF | Character 1 | 'Y' marks the default row |

#### 9A.3.6 Menu User Profile Master (MENUPRF)

**Purpose:** Maps the job's system user ID to the school user number used for the audit
stamp. Read-only. Chained on USERID (SDS 254-263); MENUSR -> INUSR# (0 when missing).

> **Note:** the MENUPRF layout is staged as _SUBPROGRAMS\MENUPRF.pf; fields below are the
> ones provable from SXM540.RPG usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (chain key from USERID) | Character 10 | PK (inferred) | Job user profile name |
| Menu User Number | MENUSR | Numeric 5,0 | -- | Becomes INUSR#, stamped SXRSCM / SXRSUM |

#### 9A.3.7 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chains 96 resolve the updated-by name
for display (best effort -- blank when missing).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXRSUM) |
| User Name | SCHNAM | Character 30 | Displayed as Last Updated By name |

#### 9A.3.8 System Control (MENUCTL)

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
| R-001 | Examiner | YMS Student-Teacher Master | SXMENR -> STCMST | Many-to-one, read-only, when type = '1' | Confirmed | The teacher must exist in STCMST; name + NRIC last 4 resolved; terminated teachers (STQDAT set and past) are rejected on add. |
| R-002 | Examiner | Non-YMS Teacher Master | SXMENR -> SXMTCH | Many-to-one, read-only, when type = '0' | Confirmed | The teacher must exist in SXMTCH; name + NRIC last 4 resolved. |
| R-003 | Examiner | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | Deletion blocked while any grade record exists for the examiner (message 09). |
| R-004 | Examiner | Table Field | SXMENR -> TBLFLD | n/a (default source) | Confirmed | The TBLDEF='Y' row of table 'SXETTY' supplies the default teacher type for new records. |
| R-005 | Examiner | Menu User Profile Master | SXMENR -> MENUPRF | Many-to-one, read-only | Confirmed | The job user ID resolves to the audit user number stamped on every write. |
| R-006 | Examiner | School User Master | SXMENR -> SCHUSR | Many-to-one, read-only, best effort | Confirmed | The updated-by number resolves to a name for display; missing reference leaves the name blank. |
| R-007 | Examiner | System Control | SXMENR -> MENUCTL | n/a (screen header) | Confirmed | Screen text read once at startup. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Type-dependent teacher join | SXETTY '1' -> STCMST; '0' -> SXMTCH. The join target is chosen by the type field; both chains are read-only. |
| NRIC last-4 guard | Changing teacher number or type requires the NRIC last 4 (XCP2 of a 9-char NRIC) to match the loaded person's (message 15) -- 23 Sep 2016 change. |
| Duplicate check removed | The KENRL1 (type + teacher#) duplicate check against SXMENRL1 was commented out 23 Sep 2016; two examiner ids may share one teacher+type (higher/lower grade rationale in the source note). Message 13 is unreachable. |
| Delete guarded by grades | Cmd24 deletes only when SXMIVG holds no record for the examiner; no delete audit. |
| Add initialises grades | After WRIT, SXM545 is called directly with the new examiner id and grade code 0; Cmd04 re-enters SXM545 (via SXM545C2) with grade number 999999. |
| Default type from TBLFLD | New records take WXETTY/WXETYT from the TBLDEF='Y' row of table 'SXETTY'; the block re-runs on every GETREC with indicator 51 on. |
| Audit user from MENUPRF | SXM540CL passes no parameter; the program resolves INUSR# itself from MENUPRF. |
| No change log | No CHG001 calls; audit limited to the record's created/updated fields. |
| Screen date via DAT508 | This module uses DAT508 (not DATE10) for the screen date. |

---

## 10. Validation Rules

| # | Rule | Message | Indicator |
|---|---|---|---|
| 1 | Examiner id must be entered / valid / not duplicate | 01 / 02 / 11 | 21 |
| 2 | Teacher # must be entered | 05 | 22 |
| 3 | Teacher type entered + translates (SXETTY) | 03 / 04 | 23 |
| 4 | Teacher must exist in STCMST/SXMTCH per type | 06 | 22 |
| 5 | YMS teacher not terminated (STQDAT check) | 14 | 22, 23 |
| 6 | Teacher#/type change requires same NRIC last 4 | 15 | 22, 23 |
| 7 | Seminar date non-zero / DDMMYYYY / year range / <= system date | 07 / 08 / (DAT506 text) / 12 | 24 |
| 8 | Delete blocked while invigilate grade records exist | 09 | 21 |
| 9 | Duplicate teacher#/type -- CHECK COMMENTED OUT, unreachable | 13 | (22, 23) |
| 10 | Missing record at GETREC fallback | 10 (DEV500 warning; names "event code") | -- |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| KENRL1 | KLIST | Teacher type + teacher number (defined; its chain use is commented out) |
| ERR | Table | 15 error message texts (01-15; 13 unreachable) |
| NRIC DS (XCP1/XCP2/XCCHAR) | Data structure | Splits a 9-char NRIC; XCP2 (last 4) is the guard value |
| WSYSD / TTIME | Values | System date (YMD) / system time -- audit stamps |
| INUSR# | Value | Audit user number from MENUPRF |
| ZXRTNU / ZXETTY / ZXNRIC | Values | Loaded originals for the change-guard comparison |
| XXETTY | Value | Previously entered type ('?' fallback) |
| VXLSMR / WXLSMR | Values | Seminar date as entered (DMY) / as stored (YMD) |

---

## 12. Database Analysis

### 12.1 SXMENR -- Examiner Master (maintained)

Opened UF (updatable), keyed. Operations: CHAIN (validation, GETREC, delete re-chain,
change re-chain), READ/READPS (roll keys), WRIT (add), UPDAT (change), DELE (Cmd24). Key:
examiner id (SXRNUM). Full layout: Unable to determine from source code (file source not
staged); provable fields in 9A.3.1.

### 12.2 STCMST -- YMS Student-Teacher Master (read-only)

Chained by teacher number when type '1': name parts (STFNAM/STLNAM/STONAM -> ARR004),
NRIC (STNRIC, last 4), termination date (STQDAT). Reference definition staged in the
SST930 folder; full layout: Unable to determine from source code beyond usage.

### 12.3 SXMTCH -- Non-YMS Teacher Master (read-only)

Chained by teacher number when type '0': name parts (SXFNAM/SXLNAM/SXONAM -> ARR004),
NRIC (SXNRIC, last 4). Address fields extended 30 -> 40 chars (18 Feb 2011). Full layout:
Unable to determine from source code.

### 12.4 SXMIVG -- Examiner Invigilate Grade (read-only)

Chained by examiner id; existence blocks deletion. Populated by SXM545 (module S465).

### 12.5 TBLFLD -- Table Field (read-only)

SETLL + READE on table 'SXETTY' for the TBLDEF='Y' default row (new-record type default).

### 12.6 MENUPRF / SCHUSR / MENUCTL (read-only)

MENUPRF: USERID -> INUSR#. SCHUSR: SXRSUM -> SCHNAM (best effort). MENUCTL: screen text
(chain key 1).

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER {
        numeric ExaminerIdKey
        numeric TeacherNumber
        string TeacherType
        numeric LastSeminarDate
        string Remark
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
        string NricNumber
        numeric TerminationDate
    }
    NON_YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
        string NricNumber
    }
    EXAM_INVIGILATE_GRADE {
        numeric ExaminerIdKey
        string GradeKeyParts
    }
    TABLE_FIELD_DEFAULT {
        string TableName
        string TableValue
        string TableDescription
        string DefaultFlag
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
    EXAMINER }o--o| YMS_TEACHER : "type 1 teacher"
    EXAMINER }o--o| NON_YMS_TEACHER : "type 0 teacher"
    EXAMINER ||--o{ EXAM_INVIGILATE_GRADE : "grades"
    EXAM_INVIGILATE_GRADE }o--|| EXAMINER : "blocks delete"
    TABLE_FIELD_DEFAULT ||--o{ EXAMINER : "default type for"
    EXAMINER }o--o| MENU_USER_PROFILE : "audit user from"
    EXAMINER }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER : "screen header for"
```

---

## 13. Data Flow

1. Menu -> SXM540CL -> SGM580 (authority) -> CALL SXM540 (no parameters).
2. Job user ID -> MENUPRF -> INUSR# (audit stamp).
3. Screen examiner id -> SXMENR chain -> record; teacher # + type -> STCMST/SXMTCH chain
   -> ARR004 name + NRIC last 4.
4. Type -> TBLF04 'SXETTY' -> description; new-record default -> TBLFLD TBLDEF='Y' row.
5. Seminar date DDMMYYYY -> SGM525 + DAT506 -> DAT507 -> YMD -> record.
6. Validated record -> SXMENR WRIT/UPDAT/DELE with audit stamp -> SXM545 grade
   initialisation on add.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ('SXM540-1')

Title "Examiner Maintenance -". Fields: examiner id (input, 8Y0, EDTCDE(4)), teacher name
(output, 40A). Error field (60A, row 19). Keys: Cmd01 Return, Cmd02 Search Examiner ID,
Cmd04 Mtd Invigilate Grade, Cmd05 Print, Cmd07 Accept, Cmd09 Add Rec, "Roll keys to
Page".

### 14.2 SCRN2 -- Maintenance Screen ('SXM540-2')

Fields: examiner id (input; protected in change mode), teacher name (output), Non
YMS/Teacher# (input, 5Y0, ind 22), Type (input, 1A, ind 23, '?' mark in add mode) + type
description (output, 35A), Last Seminar Attended (input, 8Y0 DMY, ind 24), Remark (input,
40A), Last Updated By / Date rows (output, view mode only). Error field row 21. Keys:
Cmd01 Return, Cmd07 Accept, Cmd24 Delete (change mode), Cmd02 Teacher Search (add mode),
Cmd03 Non-YMS Teacher Search (add mode).

---

## 15. Reports

No report is produced by SXM540 itself. Cmd05 calls SXM549CL (not staged). Layout:
Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (controller) | Available (SCSRC) |
| DAT508 | Screen date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT506 | Date year-range validation | Available (staged in _SUBPROGRAMS) |
| SGM525 | DDMMYYYY format validation | Available (staged in _SUBPROGRAMS) |
| SXM543CL | Examiner search (Cmd02) | Not found |
| SXM549CL | Print (Cmd05) | Not found |
| SXM545 | Grade-record initialisation after add (direct RPG call) | Available (staged, SXM545 folder) |
| SXM545C2 | Invigilate grade maintenance (Cmd04, grade 999999) | Available (staged, SXM545 folder) |
| STC501 | Teacher search, YMS (SCRN2 Cmd02) | Available (staged in _SUBPROGRAMS) |
| STC621 | Teacher search, non-YMS (SCRN2 Cmd03) | Not found |
| ARR004 | Name assembly from parts | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Table first-value fetch ('?' help) | Available (MMSRC; staged in _SUBPROGRAMS) |
| TBLF04 | Value translation | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Warning popup (GETREC fallback) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Records | Notes |
|---|---|---|
| SXM540FM | SCRN1, SCRN2 | REF(*LIBL/TBLBYR); ROLLUP/ROLLLDOWN on SCRN1 |

---

## 17. Error Handling

Validation failures write ERR-table messages into the screen ERROR field and set field-
highlight indicators (21-24); the screen redisplays. The DAT506 year-range failure writes
its own text into the ERROR field. The GETREC fallback path uses DEV500 for a warning
popup with a key-driven exit/retry loop. No MONMSG handlers are coded in the RPG; file
errors would surface as job errors -- Unable to determine from source code beyond the
absence of handlers.

---

## 18. Security

SGM580 authority check in the controller: group 'SCH', PRGNM 'SXM540', MINLVL 1; abort on
cancel code <> 'OK'. The audit user number is resolved inside the program from MENUPRF by
job user ID. No further user-level checks inside SXM540.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM540CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> RPG[SXM540]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> D506[DAT506]
    RPG --> G525[SGM525]
    RPG --> S543[SXM543CL exam search - Not found]
    RPG --> S549[SXM549CL print - Not found]
    RPG --> S545[SXM545 grade init on add]
    RPG --> S545C2[SXM545C2 grade maint Cmd04]
    RPG --> STC501[STC501 teacher search]
    RPG --> STC621[STC621 non-YMS search - Not found]
    RPG --> ARR[ARR004 name assembly]
    RPG --> T03[TBLF03]
    RPG --> T04[TBLF04]
    RPG --> D500[DEV500 warning popup]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 1 | SXM540CL | Controller -- authority + call |
| 2 | SXM540 | Main RPG |
| 3 | DAT508, DAT507, DAT506, SGM525, SXM543CL, SXM549CL, SXM545, SXM545C2, STC501, STC621, ARR004, TBLF03, TBLF04, DEV500 | Callees |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM540CL] --> RPG[SXM540]
    DSPF[SXM540FM] --> RPG
    RPG --> F1[(SXMENR examiner master)]
    RPG --> F2[(STCMST YMS teachers)]
    RPG --> F3[(SXMTCH non-YMS teachers)]
    RPG --> F4[(SXMIVG invigilate grades)]
    RPG --> F5[(TBLFLD table fields)]
    RPG --> F6[(MENUPRF user profiles)]
    RPG --> F7[(SCHUSR users)]
    RPG --> F8[(MENUCTL)]
```

---

## 21. Logical Architecture

Presentation layer: SXM540FM (two screens, function-key routing). Application layer: SXM540
(START/SCR01/GETREC/RETRY/SCR02 tags, subroutines GTTNAM/GTNNAM/GETTYP, ERR table). Data
layer: SXMENR (read/write/delete), STCMST/SXMTCH/SXMIVG/TBLFLD/MENUPRF/SCHUSR/MENUCTL
(read-only). Utility layer: DAT508, DAT507, DAT506, SGM525, ARR004, TBLF03, TBLF04,
DEV500. Search/print delegation: SXM543CL, SXM549CL, STC501, STC621. Grade hand-off:
SXM545 (add), SXM545C2 (Cmd04). Authority: SGM580 in the controller.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process Flow | Section 5.2 |
| fig2_component_graph.jpg | Component Dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call Hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.7 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The type '1' and type '0' teacher blocks (lines 398-427) are near-duplicates (name
subroutine, NRIC last-4 extraction, chain); the NRIC extraction itself is repeated four
times (GETREC x2, validation x2) with the same XCCHAR/XCP2 pattern. The GETTYP
subroutine centralises the type translation.

### 23.2 Notable Patterns

- Indicator 51 doubles as add-mode flag and DSPF protect/key-conditioning logic (CF02/
  CF03 at 51, CF24 at N51).
- Work fields ZXRTNU/ZXETTY/ZXNRIC hold the LOADED originals; WX* hold the EDITED values;
  the change guard compares the two sets.
- The NRIC data structure (XCP1/XCP2/XCCHAR) exists solely to extract the last 4
  characters (020919 change).
- '?' in the type field is intercepted as a TBLF03 lookup before validation.
- Delete is the only DELE operation in the family of modules documented so far; it is
  guarded by SXMIVG existence and leaves no audit.

### 23.3 Missing Documentation

Change history is rich in the header (2003 creation; 2011, 2016 x2, 020919 modifications)
but there is no in-line documentation of the KENRL1 key's intended future use (its chain
is commented out) or of the grade number 999999. SXMENR/SXMTCH/SXMIVG definitions
and SXM543CL/SXM549CL/STC621 are not staged. The TBLBYR reference on the DSPF is
unexplained.

### 23.4 Commented-out / Removed Code and Latent Defects

- Commented-out code: lines 31-32 (SXMENRL1 F-spec + record rename, 23096F* markers);
  line 181 (direct CALL 'SXM545' under Cmd04, replaced by SXM545C2); lines 446-455
  (duplicate teacher#/type check: KENRL1 chain + ERR-13 block, removed 23/9/16); line 400
  / 247 / 236 (old N99/N97 conditioning superseded by unconditional calls). All noted per
  Fixed-Format rules, not ignored.
- Latent defect: Cmd09 jumps to GETREC with a zeroed id and, as coded, takes the DEV500
  not-found warning branch (BR-008); intended add entry unprovable.
- Latent defect: message 10 names "event code" -- copy/paste artifact from another module.
- Latent defect: message 13 (duplicate teacher#/type) is unreachable while its check stays
  commented out.
- Source-marker ambiguity: the Cmd02/STC501 handler block (lines 318-324) shows '-'
  artifacts in the sequence area of its DO/END lines and '|' modification markers on the
  body lines, with no column-7 comment marker; read as active, flagged for verification
  against the live source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SXMENR | UF (read/write/delete) | Not found (definition not staged; usage from SXM540.RPG) |
| STCMST | IF (chain) | Available (reference copy staged in SST930 folder) |
| SXMTCH | IF (chain) | Not found (definition not staged) |
| SXMIVG | IF (chain) | Not found (definition not staged) |
| TBLFLD | IF (SETLL/READE) | Available (staged as TBLFLD.pf in _SUBPROGRAMS) |
| MENUPRF | IF (chain) | Available (staged as MENUPRF.pf in _SUBPROGRAMS) |
| SCHUSR | IF (chain) | Available (staged as SCHUSR.pf in _SUBPROGRAMS) |
| MENUCTL | IF (chain key 1) | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM540CL | Available (staged, this folder) |
| SXM540 | Available (staged, this folder) |
| SXM540FM | Available (staged, this folder) |
| SXM543CL | Not found |
| SXM549CL | Not found |
| SXM545 | Available (staged, SXM545 folder) |
| SXM545C2 | Available (staged, SXM545 folder) |
| SGM580 | Available (SCSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| STC501 | Available (staged in _SUBPROGRAMS) |
| STC621 | Not found |
| ARR004 | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Available (MMSRC; staged in _SUBPROGRAMS) |
| TBLF04 | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM540FM | Available (staged, this folder) |

### A.4 Printer Files

None used directly by SXM540 (printing delegated to SXM549CL).

### A.5 Summary

8 database files touched (1 written/deleted directly: SXMENR), 15 callee programs (3 Not
found: SXM543CL, SXM549CL, STC621), 1 display file, 0 printer files, no change-log
dependency.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM540CL.CLP | 30 | 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\SXM540CL.CLP |
| SXM540.RPG | 603 | 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\SXM540.RPG |
| SXM540FM.DSPF | 151 | 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\SXM540FM.DSPF |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 SXM540CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Authority check (PRGNM 'SXM540') | BIBASSRC/SCSRC |
| SXM540 | Main program (no parameters) | This folder |

### D.2 SXM540 (14 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | Date conversion | BIBASSRC/CTLSRC |
| DAT506 | Date year-range validation | _SUBPROGRAMS\DAT506.rpg |
| SGM525 | DDMMYYYY format validation | _SUBPROGRAMS\SGM525.rpg |
| SXM543CL | Examiner search (Cmd02) | Not found |
| SXM549CL | Print (Cmd05) | Not found |
| SXM545 | Grade-record initialisation (after add) | SXM545 folder |
| SXM545C2 | Invigilate grade maintenance (Cmd04) | SXM545 folder (SXM545C2.CLP) |
| STC501 | Teacher search YMS (SCRN2 Cmd02) | _SUBPROGRAMS\STC501.rpg |
| STC621 | Teacher search non-YMS (SCRN2 Cmd03) | Not found |
| ARR004 | Name assembly (GTTNAM/GTNNAM) | _SUBPROGRAMS\ARR004.rpg |
| TBLF03 | '?' table first value | _SUBPROGRAMS\TBLF03.rpg |
| TBLF04 | Value translation | _SUBPROGRAMS\TBLF04.rpg |
| DEV500 | Warning popup (GETREC fallback) | _SUBPROGRAMS\DEV500.rpg |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Called programs (CLP) | 2 |
| Called programs (RPG) | 14 |
| Database files accessed | 8 (1 written/deleted directly: SXMENR) |
| Error messages | 15 (1 unreachable: message 13) |
| Commented-out code blocks | 4 areas (F-specs, Cmd04 CALL, duplicate check, old conditioning) |

---

*End of SXM540 Complete Functional Specification -- Business View v2.0*
*All statements traced to staged source: SXM540CL.CLP, SXM540.RPG, SXM540FM.DSPF*
*Document standard: Business View v2 | December 2026*