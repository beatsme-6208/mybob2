# Examiner Master Maintenance -- Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S464 -- Examiner Master Maintenance
> **Program:** SXM540 (main), SXM540CL (controller), SXM540FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM540_Examiner_Master_Maintenance\
> **Document Standard:** Business View v2 -- menu name is the title; program IDs appear only in metadata

---

## Purpose of This Wiki

This wiki records the business rules proven from the staged source of the Examiner Master
Maintenance module (SXM540). Every rule cites its source lines. Where behaviour cannot be
proven from source, the rule states "Unable to determine from source code." No business
logic has been guessed.

The module maintains the **Examiner Master** (physical file SXMENR): one record per
examiner id, linking an examiner to a teacher (YMS student-teacher STCMST or non-YMS
teacher SXMTCH) with a teacher type, a last-seminar-attended date, and a remark. The
teacher type plus teacher number identify the person; the NRIC (last 4 characters) guards
teacher changes. Adding an examiner also initialises that examiner's invigilate grade
records via SXM545, and Cmd04 opens the Examiner Invigilate Grade Maintenance (SXM545C2)
for the selected examiner.

---

## 1. Access and Security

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

---

## 2. Search Screen (SCRN1 -- 'SXM540-1', "Examiner Maintenance -")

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
itself is fully coded -- see BR-016 -- and after a successful write the program re-enters
GETREC, where the new record is found and redisplayed.)

Source: SXM540.RPG lines 107-111 (Cmd09 handler; comment reads "CMD 05" -- artifact),
lines 191-225 (GETREC / DEV500 loop), line 535 (post-write GOTO GETREC).

### BR-009: Roll Keys Page Through the Examiner Master

ROLLUP (indicator 88) reads the next SXMENR record (READ; on end-of-file the key is reset
to zero, SETLL, and read again); ROLLDOWN (indicator 89) uses READPS/SETGT with a
high-values reset. Each loaded record resolves the teacher name via STCMST (type '1') or
SXMTCH (otherwise) + ARR004. The screen stays on SCRN1.

Source: SXM540.RPG lines 114-132 (indicator 88), lines 134-152 (indicator 89).

---

## 3. Record Display (GETREC)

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

---

## 4. Maintenance Screen (SCRN2 -- 'SXM540-2')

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

Source: SXM693-style comment: SXM540.RPG lines 446-455 (commented block + note "Remove
on 23/9/16"), lines 31-32 (commented F-specs), error table line 601 (message 13).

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

---

## 5. Data and Screen Support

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

## 6. Error Messages

The ERR table holds 15 messages (01-15): examiner id mandatory/validity/duplicate
(01/02/11), teacher type (03/04), teacher # (05/06), seminar date (07/08/12), delete
block (09), usage warning (10 -- names "event code", a copy/paste artifact), duplicate
teacher#/type (13 -- UNREACHABLE, check commented out), teacher terminated (14), NRIC
mismatch (15). Messages display in the ERROR field (60 chars) of each screen. Indicators:
21 examiner id, 22 teacher #, 23 type, 24 seminar date.

Source: SXM540.RPG error table lines 588-603; DSPF SCRN1 line 45, SCRN2 line 124.

---

## 7. Known Gaps (Not Provable From Staged Source)

| Gap | Detail |
|---|---|
| SXMENR definition not staged | Examiner master layout inferred from RPG usage only (SXRNUM, SXRTNU, SXETTY, SXLSMR, SXRDSC, SXRSC*/SXRSU* audit fields). Full record layout: Unable to determine from source code. |
| SXM543CL not staged | The Cmd02 examiner search program is absent; its behaviour: Unable to determine from source code. |
| SXM549CL not staged | The Cmd05 print program is absent; print behaviour: Unable to determine from source code. |
| STC621 not staged | The Cmd03 non-YMS teacher search program is absent (STC501 IS staged); its behaviour: Unable to determine from source code. |
| SXMTCH / SXMIVG definitions not staged | Non-YMS teacher master and invigilate grade file layouts inferred from usage. STCMST definition staged only as a reference copy in the SST930 folder. |
| Grade number 999999 semantics | Cmd04 passes the constant 999999 as the grade number to SXM545C2; meaning: Unable to determine from source code. |
| Cmd09 coded path | Cmd09 jumps to GETREC with a zeroed id, which as coded takes the DEV500 not-found warning branch; intended add entry: Unable to determine from source code (latent defect, BR-008). |
| Message 10 wording | "Determine who is using event code before pressing Cmd 05." names the wrong entity ("event code") -- copy/paste artifact; documented verbatim. |
| Message 13 unreachable | Duplicate teacher#/type check commented out 23 Sep 2016; message remains in the table but cannot fire. |
| Cmd02 block markers | Lines 318/324 carry '-' artifacts in the sequence area (DO/END); body lines carry the '|' modification marker; no column-7 comment marker -- read as active, flagged for verification. |
| No change log / delete audit | No CHG001 calls; deletes leave no trace beyond the missing record. |
| Commented-out code | Lines 31-32 (SXMENRL1 F-specs), line 181 (direct CALL SXM545), lines 446-455 (duplicate check block + KENRL1 chain) -- all noted per Fixed-Format rules, not ignored. |
| TBLBYR reference | DSPF REF(*LIBL/TBLBYR) unexplained. |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial BR wiki for SXM540 from staged source |
| 2.0 | December 2026 | Business View v2 formatting (menu name as title) |

Source change history (from program header): 18 Feb 2011 TeeCH -- SXMTCH address fields
30 -> 40 chars; 22 Sep 2016 Janice -- duplicate teacher#/type check; 23 Sep 2016 Janice
-- allow teacher#/type change if NRIC# same (and removal of the duplicate check);
020919 TAYLH -- NRIC last 4 characters. Commented-out blocks noted in section 7.

---

*End of SXM540 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM540CL.CLP, SXM540.RPG, SXM540FM.DSPF*
*Document standard: Business View v2 | December 2026*