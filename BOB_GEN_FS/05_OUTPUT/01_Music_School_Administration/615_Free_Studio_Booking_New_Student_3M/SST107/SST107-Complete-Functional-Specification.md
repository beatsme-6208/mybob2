# SST107 -- Free Studio Booking-New Student-3M
## Functional Specification and Logical Design Document

| Item | Value |
|---|---|
| Module (S No) | S615 |
| Menu name | Free Studio Booking-New Student-3M |
| Business area | Music School Administration |
| Called program | SST107CL (CL controller) / SST107 (OPM RPG) |
| Display file | SST107FM (records SCRN1, SCRN2, SCRN3, SCRN4) |
| Source library | BIBASSRC (staged source basis; live library not consulted) |
| Original program date | 18/04/2023 (JANICE TAY) |
| Document version | 1.0 (Business View v2 standard, md-only batch build) |
| Generated | 2026-12-20 |

## Diagram Files

All diagrams in this batch are provided as fenced mermaid placeholder code blocks
only (no rendering, no image files, per the S601-S765 md-only build rules).

| Diagram | Section | Format |
|---|---|---|
| Component graph | 4 | mermaid flowchart (placeholder) |
| Process flow | 5.2 | mermaid flowchart TD (placeholder) |
| Program call hierarchy | 19 | ASCII tree + mermaid (placeholder) |
| Component dependency diagram | 20 | mermaid flowchart (placeholder) |
| Entity relationship diagram | 9A | mermaid erDiagram (placeholder) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full Business Rules Wiki content)
9. User Stories (full User Stories content)
9A. Embedded ERD (Business View, full)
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
23. Technical Observations (incl. Modification History)
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

SST107 ("Free Studio Booking-New Student-3M", S615) sends a promotional SMS about
free studio booking for the first 3 months to new students of a selected class.
The CL controller SST107CL authorises the school user via SGM580 (access type
"SCH", minimum level 1, program "SST107"), creates a private per-session work
member in the batch files (WRKLBL, WRKLBLL1, WRKFIL) via MBRGET/ADDMBR/ADDLFMBR,
and calls the OPM RPG main program SST107.

SST107 shows an entry screen (SST107-1) with a live preview of the hardcoded SMS
template number 56, a class number search (SGM602) with class existence,
cross-school authorisation (SGM527) and class-actual-commence-date window
validation, and a school SMS contact resolver (auto when unique, else SST862
pick). Accepting on screen 1 loads the class detail and today's schedule and
opens the selection screen (SST107-2), a paged subfile of the class's currently
enrolled students with the phone number to be used per student (own valid mobile,
or parent/guardian number from the household phone list when the student is below
the configured household age limit or has no valid own number). Accepting a
selection (rows marked "X") writes one batch-list row and one per-student message
row per selected student, returns "OK", and the controller calls the shared SMS
delivery program SST895, then removes the overrides and work members (DLTOVR,
ZAPMBR).

Key characteristics:

- Template 56 is hardcoded; wording is not editable in this module.
- SMS balance (from the OPTIONE control record) must cover the count of
  selectable students.
- The "new student, first 3 months" window is enforced by the class actual
  commence date (previous month) for users whose authority level is below the
  program-specific level for SST107 (SCHPAL).
- All SMS sent are logged centrally; the screen warns the operator is responsible
  for the content.

### 1.1 Source Files Analyzed

| File | Lines (staged) | Role |
|---|---|---|
| SST107CL.CLP | 54 | CL controller |
| SST107.RPG | 834 | OPM RPG main program |
| SST107FM.DSPF | 196 | DDS display file (4 records) |

Staged folder: 01_SOURCE_FILE\SST107CL_Free_Studio_BookingNew_Student3M\. The
program identities in the source (header comment "PROGRAM NAME: SST107", CLP
&PRGNM='SST107') were verified against the module table before documentation.

### 1.2 Scope

In scope: the controller, the main program, the display file, and all staged
dependencies that are referenced. Out of scope / not staged (documented as
"Unable to determine from source code" where behaviour matters): SST895 (SMS
delivery), SST862 (school contact pick), CHKMBL (mobile validation), and the DDS
definitions of the referenced physical files (MENUCTL, OPTIONE, OPTIONS, SCHUAL,
SCHPAL, TBLSTR, SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, STCMSX, SSTMSX, SSTMST,
SSTMTML2, SSTHHYL1, MKTSMT, MKTSTE).

## 2. Program Overview

### 2.1 SST107CL (CLP, controller)

Declaration of note: &MSGTXT (LEN 160) is declared but commented out (line 10);
the active message variables are &MSGTX1 (LEN 256) and &MSGTX2 (LEN 203), plus
&TXT2H (LEN 200, value ' ').

Sequence:

1. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- signed-on user id.
2. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)`
   with &MINLVL = 1 (hardcoded), &INNBR = 0, &PRGNM = 'SST107'.
   - If &CANCOD *NE 'OK' -> `GOTO CMDLBL(ENDALL)` (immediate end, no work files
     created, no cleanup needed).
3. START: `CALL PGM(MBRGET) PARM(&MBR1)` -- private member name.
4. `CALL PGM(ADDMBR) PARM('WRKLBL' &MBR1)`; `CALL PGM(ADDMBR) PARM('WRKFIL' &MBR1)`;
   `CALL PGM(ADDLFMBR) PARM('WRKLBLL1' 'WRKLBL' &MBR1)`.
5. `OVRDBF FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)`; same for WRKLBLL1 and WRKFIL.
6. SCR01: `CALL PGM(SST107) PARM(&INNBR &STRNUM &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &TXT2H &CANCOD)`.
   Parameter-to-PLIST mapping: INUSR#=&INNBR, INSTR#=&STRNUM, WMHSRC=&MSGSRC,
   WMHTYP=&MSGTYP, WMDSRC=&REFSRC, OUTSTR=&SCH, WMHTXT=&MSGTX1, WMHTX2=&MSGTX2,
   WTXT2H=&TXT2H, CANCOD=&CANCOD.
7. If &CANCOD *NE 'OK' -> `GOTO CMDLBL(END)` (skip delivery, run cleanup).
8. `CALL PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2)` -- SMS
   delivery of the accepted batch.
9. END: `DLTOVR FILE(*ALL)`; `CALL ZAPMBR('WRKLBLL1' &MBR1)`; `CALL ZAPMBR('WRKLBL' &MBR1)`;
   `CALL ZAPMBR('WRKFIL' &MBR1)`.
10. ENDALL: `ENDPGM`.

### 2.2 SST107 (RPG, main program)

Header: "PROGRAM NAME: SST107 -- Send to inform Free Studio Booking for new
student for first 3 months", DATE WRITTEN 18/04/2023, WRITTEN BY JANICE TAY.
Header change entry: "201224 TAYLH Chg msg text request by EDU/MD -- If age <
household limit will send to Parent or guardian". Header note: "Hard code message
template number 56".

PLIST (10 parameters): INUSR#(50), INSTR#(30), WMHSRC(6), WMHTYP(3), WMDSRC(1),
OUTSTR(30), WMHTXT(256), WMHTX2(203), WTXT2H(200), CANCOD(2).

File usage:

| File | Usage | Role |
|---|---|---|
| SST107FMC | WORKSTN, KINFDS/INFDS, R RN KSFILE SCRN3 | Display file (entry screen, subfile) |
| MENUCTL | I F E, opened and closed at start | User menu control record |
| OPTIONE | I F E K | SMS balance (CTLQNV) |
| OPTIONS | I F E K | Household age limit (CTLQNV); I-spec fields CTLQAL/RTLQAL added by change 20124 |
| SCHUAL | I F E K, KEYS1 = (INUSR#, INSTR#) | User authority level at default school (SCHALN) |
| SCHPAL | I F E K, keyed by program name 'SST107' | Program-specific authority level (SCHPSL -> YCHPSL) |
| TBLSTR | I F E K | School name (STRNAM) |
| SGMCLS | I F E K | Class master (existence, school STRNUM, course unit SGUNUM, dates SCLASD/SCLAED) |
| SGMCLJ | I F E K | Class schedule (today's day/time/teacher) |
| SGMCLJL1 | I F E K | Schedule lookup (teacher fallback SCJTCH); R spec `RSGMCLJ K RENAME WGMCLJL1` |
| SGMCCU | I F E K | Course unit (SGUSNM/SGUDSC) |
| SSTMSX | I F E K | Student master name (SSNAME -> YSNAME) |
| SSTMST | I F E K | Student detail (SSNAME -> QSNAME, SSBDAT, household number SSHHDN) |
| STHHD | I F E K -- COMMENTED OUT (change 07122) | Older household master, superseded by SSTHHYL1 |
| SSTHHYL1 | I F E K | Household phone list (SHYHPN, SHYTYP) |
| STCMSX | I F E K | Teacher contact name (STASNM) |
| SSTMTML2 | I F E K | Student class enrolment by class (SSMCSD/SSMCED, SSNUMB) |
| MKTSMT | I F E K | SMS template (SMTSTS, SMTTXT) |
| MKTSTE | I F E K | School contact (STETYP, STEPHN, STENAM) |
| WRKLBLL1 | U F E K A | Batch list (logical view of the session member) |
| WRKFIL | UF E K A | Batch text (session member) |

Keyed lists: KEYS1 = (INUSR#, INSTR#).

Internal data structures (I-spec): date fields YMD8/YM6/DD2 over the system
date; ERRMSG/ERRCLS (class error text overlay); MSG00(1-256)/MSG01(1-5)/MSG02
(6-49)/MSG03(50-256) and MSG10(1-202)/MSG11(1-96)/MSGSCH(87-94)/MSGTEL(104-111)
overlays for template text assembly; HPHONE(1-20) with FIRST#/INI#(1-3)/APHONE
(4-11) phone parsing; SDS USERID (254-263) and TERMID (244-253).

Error text table (E-spec): `E SRC 1 4 68` (contact type labels) and
`E ERR 1 21 68` (14 numbered error messages) -- see section 17.

Initialisation (before screen 1):

1. CANCOD blank; WMHSRC='1 ' (by class #); WMHTYP='SCH' (from school);
   WMDSRC='C' (student).
2. OPEN MENUCTL; CHAIN MENUCTL (condition '1'); CLOSE MENUCTL.
3. CHAIN OPTIONE (condition '0183'): found -> WBALN = CTLQNV (SMS balance);
   not found -> WBALN = 0.
4. Z-ADD 0 WAGEL; CHAIN OPTIONS (condition '8220'): found -> WAGEL = CTLQNV
   (household age limit); (the CHAIN uses a literal condition, i.e. unconditional).
5. CHAIN SCHUAL KEYS1: not found (96) -> SCHALN = 0.
6. MOVEL 'SST107' WCHPGM; CHAIN SCHPAL WCHPGM: found -> YCHPSL = SCHPSL;
   not found (99) -> YCHPSL = 0.
7. DATE10 -> SCDATE (DDMMYYYY); DAT507 (DMY -> YMD) -> WSYSD (YYYYMMDD).
   WYM6 = WSYSD(1-6); WYM6 = WYM6 - 1; if the month part of WYM6 = '00' (i.e.
   original month was January) WYM6 = WYM6 - 88 (previous year December);
   WCUTD = WYM6 * 100 + 1 = first day of the previous month (YYYYMM01).
8. Delete all records in WRKLBLL1 and WRKFIL (SETLL *LOVAL + DOWEQ 0 + DELET).
9. WFIRST = 'Y'; YTRNUM = 0; WMTNUM = 56 (hardcoded); all message work fields
   blanked.
10. CHAIN MKTSMT WMTNUM: 91 -> ERR,11, SETON 21, GOTO SCR01.
11. N91: if SMTSTS <> 'A' -> ERR,9, SETON 21, GOTO SCR01. Else WMHTXT/MSG00/MSG10
    = SMTTXT.
12. YTRNUM = INSTR#; EXSR GETPHN (default school); MSGSCH (87-94) = TSNAM;
    MSGTEL (104-111) = WTEPHN; WMHTX1 = MSG00; WMHTX2 = MSG10;
    WMHTXT = WMHTX1 CAT WMHTX2:1.
13. TAG SCR01: EXFMT SCRN1; indicator 21 reset; ERROR blanked.

Subroutines:

- GETPHN: for school YTRNUM, count and capture the last type-"S" record in
  MKTSTE (YPHCNT, YTEPHN, YTENAM); if count >= 1 -> WTEPHN/TSNAM.
- GETALP: CALL 'GETALP' PARM XCLSN XALPHA 'L' -- numeric class number to
  alphabetic (left justified) for error text 03.
- INTDTL: blanks the subfile detail row fields (SEL, YSNUMB, YSNAME, YSPAGR,
  YHPTYP, YSMCSD, YSMCED, VSMCSD, VSMCED).
- LDSFLE: builds the student subfile (see 3.6).
- GETHHY: household phone resolution (see 3.6).
- GETTYP: maps household contact type SHYTYP 'F'/'M'/'G' to YHPTYP =
  SRC(2)/(3)/(4) = "Father"/"Mother"/"Guardian".

### 2.3 SST107FM (DSPF, display file)

24 x 80, CHGINPDFT(CS), MSGLOC(24), PRINT.

- SCRN1 (title 'SST107-1'): CF01, CF07, CF02; CF03 and CF05 condition on
  indicator 62 (class set). Fields: CTLCTR (control), SCDATE (date, HI), TIME,
  ERROR (68A, row 20, red), CTLSCR, message preview WMHTXT (459A, underlined),
  class number YCLSNM (8Y 0, edit code 4, reverse/protected on indicator 22),
  school contact WTEPHN (20A, reverse/protected on 24), TSNAM (8A, HI on 26).
  Text: "Free Studio Booking For New Student-3Mth", "Cmd 01 = Return",
  "Cmd 07 = Accept", "Cmd 02 = Search Class #", "Cmd 03 = School Contact#" (62),
  "Cmd 05 = View Class Detail" (62), "Name Appeared in SMS:", and the pink note
  "Please be reminded that all SMS sent will be logged. You are responsible for
  the message contents sent."
- SCRN3 (SFL, part of screen 2): KEEP; fields SEL (1A B, CHECK(ER),
  underlined/pin green by indicator 61), YSNUMB (8Y 0 O, edit Z, blue), YSNAME
  (25A, pink), YSMCSD / YSMCED (8Y 0 O, date edit, green), VSMCSD/VSMCED (8S 0
  H), YSPAGR (10A, red), YHPTYP (8A), QSNAME (44A H hidden).
- SCRN2 (SFLCTL(SCRN3), title 'SST107-2'): SFLSIZ(0007), SFLPAG(0006), CF01,
  CF07 (indicator 51), CF03, KEEP, BLINK, OVERLAY, SFLCSRRRN(&XXRN), SFLDSP on
  N50 51, SFLDSPCTL N50, SFLCLR 50, SFSTRT (SFLRCDNBR), XXRN. Header fields:
  YCLSNM, YTRNAM (school name), YGUSNM/YGUDSC (course unit), YCLASD/YCLAED
  (actual dates), YCJDAY (day), YCJSTI/YCJETI (times), YCJTCH/YCJTCT (teacher).
  Column heads: Sel, #, Name, Start Date, End Date, Phone From. Full message
  preview WMHTXT (459A) above the list.
- SCRN4 (overlay): CTLSCR (row 23), "Cmd 01 = Return", "Cmd 07 = Accept" (51),
  "Roll Keys to Page", "Cmd 03 = Class Details", ERROR (row 22, red).

## 3. Functional Specification

### 3.1 Initialisation and Session Workspace

See 2.2 (initialisation steps 1-13). The session work space is created by the
controller (private member, overrides with share); the main program deletes any
leftover records in both work files before the first screen (BR-002).

### 3.2 Entry Screen (SCRN1)

EXFMT SCRN1. After each EXFMT return, indicator 21 is reset and the error field
is blanked, then:

- Cmd 01 (Return, KA): CANCOD = 'NK'; GOTO END. Controller skips delivery and
  cleans up (BR-017).
- Cmd 02 (Search Class #, KB): YCLSNM zeroed; CALL 'SGM602' PARM INSTR# XTRNUM /
  XCLNUM. If XCLNUM = 0 return to SCR01; else YCLSNM = XCLNUM, then class
  validation (3.3).
- Cmd 03 (School Contact#, KC, only when indicator 62 set): CALL 'SST862'
  PARM YTRNUM OUTNM2 / ' ' INPHN / TSNAMX(8). If INPHN <> blank: WTEPHN = INPHN,
  TSNAM = TSNAMX, MSGTEL = INPHN, MSGSCH = TSNAMX, and the preview is rebuilt
  (WMHTX1 = MSG00, WMHTX2 = MSG10, WMHTXT = WMHTX1 CAT WMHTX2:1).
- Cmd 05 (View Class Detail, KE, only when indicator 62 set): CALL 'SGM601'
  PARM YCLSNM.
- Fall-through (any other key, including Cmd 07 = Accept): EXSR LDSFLE, then
  balance and selectable checks:
  - WCNT > WBALN -> ERR,5 (SETON 21), GOTO SCR01.
  - WCNT = 0 -> ERR,6, GOTO SCR01.
  - Preview rebuilt; NKG (not Cmd 07) -> GOTO SCR01.
  - Cmd 07 (Accept) -> class detail load (3.5) and TAG SCR02.

### 3.3 Class Search and Validation (Cmd 02)

1. YCLSNM = 0 -> SETON 22, SETOF 62, ERR,2, GOTO SCR01.
2. CHAIN SGMCLS YCLSNM: 92 -> SETON 22, EXSR GETALP, ERR,3 with ERRCLS = XALPHA,
   GOTO SCR01.
3. N92 (class found):
   - If STRNUM (class school) <> INSTR# (default school): MOVEL *BLANK OUTCD1;
     CALL 'SGM527' PARM INUSR# OUTNM1 / STRNUM OUTNM2 / OUTCD1. If OUTCD1 <>
     'Y' -> SETON 22, ERR,1, GOTO SCR01.
   - SETON 62 (class set).
   - If STRNUM <> YTRNUM: WFIRST = 'Y' (contact must be refreshed).
   - YTRNUM = STRNUM (active school = class school).
   - If SCHALN < YCHPSL (user level below program-specific level):
     - If SCLASD >= WSYSD -> SETON 22, ERR,13, GOTO SCR01.
     - Else if SCLASD < WCUTD -> SETON 22, ERR,14, GOTO SCR01.
4. Contact phone validation (after any of the above passes):
   - If WFIRST = 'Y': EXSR GETPHN; INPHN blank; if YPHCNT <> 1 -> CALL 'SST862'
     PARM YTRNUM OUTNM2 / ' ' INPHN / TSNAMX; if INPHN <> blank -> WTEPHN =
     INPHN, TSNAM = TSNAMX. WFIRST = 'N'.
   - Preview rebuilt with WTEPHN/TSNAM.
   - If WTEPHN = *BLANK -> ERR,7, SETON 24, GOTO SCR01.
   - If TSNAM = *BLANK -> ERR,10, SETON 24 and 26, GOTO SCR01.
   - (A commented conditional `WFIRST ANDEQ 'N'` sits beside this block and is
     not active.)

### 3.4 School Contact Resolution

GETPHN reads MKTSTE sequentially from the school key; every type-"S" record
counts (YPHCNT) and overwrites the captured phone/name, so the last type-"S"
record wins. Exactly one -> automatic; zero or several -> operator pick via
SST862 (BR-009).

### 3.5 Class Detail and Today's Schedule Lookup (Accept on Screen 1)

Reached only when Cmd 07 is pressed on SCRN1:

1. CHAIN TBLSTR YTRNUM: N98 -> YTRNAM = STRNAM. OUTSTR = YTRNUM (output school).
2. YGUSNM/YGUDSC blanked; YCLASD/YCLAED zeroed.
3. CHAIN SGMCCU SGUNUM: N98 -> YGUSNM = SGUSNM, YGUDSC = SGUDSC.
4. If SCLASD <> 0: DAT507 YMD -> DMY -> YCLASD. If SCLAED <> 0: DAT507 -> YCLAED.
5. SETOF 68. SETLL SGMCLJ YCLSNM; READE: while not 99, if SCJSDT <> SCJEDT AND
   SCJSDT <= WSYSD AND SCJEDT >= WSYSD -> SETON 68, LEAVE. (Schedule covering
   today.)
6. N68: CHAIN SGMCLJL1 YCLSNM: 97 -> SCJTCH = 0; N97 -> SETON 68. (Teacher
   fallback; SCJTCH taken from the found record.)
7. YCJSTI/YCJETI zeroed, YCJDAY/YCJTCT blanked, YCJTCH zeroed.
8. If 68 (schedule found): YCJSTI = SCJSTI, YCJETI = SCJETI, YCJTCH = SCJTCH;
   CHAIN STCMSX YCJTCH: N91 -> YCJTCT = STASNM; TBLNAM = 'SZDAYC', TBLVAL =
   SCJDAY, TBLDSC blank; CALL 'TBLF04' PARM TBLNAM/TBLVAL/TBLDSC/TBLYN; if
   TBLYN = 'Y' -> YCJDAY = TBLDSC.
9. TAG SCR02: WRITESCRN4 (command/error overlay); EXFMT SCRN2.

### 3.6 Student List Build (subroutine LDSFLE)

1. WCNT = 0, RRN = 0, SAVRRN = 0; SETON 50; WRITESCRN2 (clears/initialises the
   SFLCTL record); SETOF 50 51 55.
2. EXSR INTDTL; SAVRRN = RRN (0).
3. SETLL SSTMTML2 YCLSNM; READE -> 55; DOWEQ 0:
   - EXSR INTDTL; SAVRRN = RRN.
   - If SSMCSD = SSMCED OR SSMCED <> 0 -> GOTO NXTSST (only currently enrolled
     students with a start date are listed).
   - (Change 25085) If SSMCSD > WSYSD -> GOTO NXTSST (future enrolments skipped).
   - VSMCSD = SSMCSD, VSMCED = SSMCED; DAT507 YMD -> DMY -> YSMCSD / YSMCED
     (display format).
   - SETOF 61; YSNAME/QSNAME blanked; YSNUMB = SSNUMB.
   - CHAIN SSTMSX YSNUMB: N98 -> YSNAME = SSNAME.
   - CHAIN SSTMST YSNUMB: 98 -> skip student (ENDDO). Else:
     - AGE = 0; if SSBDAT <> 0: CALL 'SST509' PARM SSBDAT / WSYSD / AGE (age in
       years).
     - (Change 20124) If AGE < WAGEL: SETON 61; GOTO HHYHP (household routing).
     - If SSPAGR = *BLANK: SETON 61, SEL = ' '.
     - Else: HPHONE = SSPAGR; if FIRST# = '+' AND INI# = '+65': PHONE = APHONE
       (digits after the prefix), SSPAGR = PHONE; else SETON 61, GOTO OUTP1.
     - CALL 'CHKMBL' PARM SSPAGR / ERRHP#. If ERRHP# = 'Y' (invalid): SETON 61,
       SEL = ' '. Else: SEL = 'X', YHPTYP = SRC(1) = "Student", WCNT + 1.
     - OUTP1: if not 61: YSPAGR = SSPAGR.
   - HHYHP: if 61: EXSR GETHHY. Then (lines 689-692, active, added by 07122):
     if no household number was found (YSPAGR blank), SEL is set to blank and
     the row is marked not selectable.
   - SETON 51; RRN + 1; WRITESCRN3 (append subfile row).
   - ENDDO.
4. NXTSST: EXSR INTDTL; READE -> 55; ENDDO. SFSTRT = 1; SAVRRN = RRN.

GETHHY (household phone resolution):

- HPHONE/WHYHPN blanked.
- SETLL SSTHHYL1 SSHHDN; READE -> 97; DOWEQ 0:
  - HPHONE = SHYHPN; WHYHPN = SHYHPN.
  - If WHYHPN starts '+' AND '+65': WHYHPN = APHONE; else SETON 61, SEL = ' ',
    GOTO NXTHHY.
  - ERRHP1 blank; CALL 'CHKMBL' PARM WHYHPN / ERRHP1.
  - If ERRHP1 <> 'Y' (valid): SETOF 61, YSPAGR = WHYHPN, EXSR GETTYP (label
    Father/Mother/Guardian), SEL = 'X', WCNT + 1, GOTO ENDHHY.
  - NXTHHY: READE -> 97; ENDDO. ENDHHY: ENDSR.
- (The superseded household master chain `SSHHDN CHAIN STHHD 95` block is
  commented out above the EXSR GETHHY call -- change 07122.)

### 3.7 Review / Selection Screen (SCRN2 + SCRN3 subfile)

EXFMT SCRN2 (SFLCTL of SCRN3, 6 rows per page, OVERLAY on SCRN4). After return,
ERROR blanked; SFSTRT = SFLLOC:

- Cmd 01 (Return, KA): GOTO SCR01.
- Cmd 03 (Class Details, KC): CALL 'SGM601' PARM YCLSNM XCLNUM; GOTO SCR02.
- Fall-through:
  - If *IN51 = '0' (no subfile rows): ERR,4, GOTO SCR02.
  - If WCNT = 0 (no selectable rows): ERR,6, GOTO SCR02.
  - Selection discipline loop, rows 1..SAVRRN: CHAIN SCRN3 XRRN -> 57:
    if SEL = 'X' -> ZCNT + 1; else if SEL <> ' ' -> ERR,8. SEL always reset to
    blank and UPDATSCRN3.
  - If ERROR set -> GOTO SCR02.
  - If ZCNT = 0 -> ERR,6, GOTO SCR02.
  - NKG (not Cmd 07) -> GOTO SCR02.

### 3.8 Acceptance Processing (Cmd 07 on Screen 2)

1. Second pass over rows 1..SAVRRN: CHAIN SCRN3 XRRN -> 57:
   - If SEL = 'X':
     - WRITER WRKLBL: WSNUMB = YSNUMB, WSNAME = QSNAME (change 03015; the old
       `MOVEL YSNAME WSNAME` is commented out), WSADD1 = YSPAGR, WSPOST =
       YCLSNM, WTRNUM = YTRNUM, WSADD2 = YCJTCT, WGUNUM = YCJSTI, WGCNUM =
       YCJETI.
     - WRITER WRKFIL: WFKYF1 = YSNUMB (key); WFDAF1 = MSG01 (template 1-5) CAT
       QSNAME:1 (student name, 44 chars, replaces the template name area 6-49)
       CAT MSG03:0 (template 50-256); WFDAF2 = WMHTX2 (message part with school
       name and contact phone).
     - ZCNT + 1.
   - Else: SEL blank, UPDATSCRN3.
2. If ZCNT = 0 -> ERR,6, GOTO SCR02.
3. WTXT2H blank; CANCOD = 'OK'; TAG END; SETON LR (return to controller).

### 3.9 Controller Hand-Off and Cleanup

CANCOD = 'OK' -> controller calls SST895 with (&MSGSRC='1 ', &MSGTYP='SCH',
&SCH=selected school, &REFSRC='C', &MSGTX1, &MSGTX2) while the OVRDBF overrides
to the session member are still in effect; then DLTOVR FILE(*ALL) and ZAPMBR on
WRKLBLL1, WRKLBL, WRKFIL; ENDPGM. Any other status skips SST895 (BR-015/BR-017).

## 4. Logical Application Structure

```mermaid
flowchart TD
    A[Music School Administration menu option S615] --> B[SST107CL controller]
    B --> C[SGM580 school user authorisation]
    B --> D[MBRGET / ADDMBR / ADDLFMBR session member]
    B --> E[SST107 main program]
    B --> F[SST895 SMS delivery]
    E --> G[Screens SST107-1 and SST107-2]
    E --> H[SGM602 class search]
    E --> I[SGM527 cross-school authority]
    E --> J[SST862 contact pick]
    E --> K[SGM601 class details]
    E --> L[SST509 age compute]
    E --> M[CHKMBL mobile validation]
    E --> N[TBLF04 day lookup]
    E --> O[DATE10 and DAT507 date utils]
    E --> P[WRKLBL / WRKFIL session work files]
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option calls SST107CL.
2. Controller reads the user profile and calls SGM580 ('SCH', level 1,
   'SST107'); a non-"OK" cancel code ends the program immediately.
3. Controller creates the session member (MBRGET -> ADDMBR WRKLBL/WRKFIL,
   ADDLFMBR WRKLBLL1) and overrides the three files (SHARE *YES).
4. Controller calls SST107 (user, default school, message tags, status).
5. SST107 initialises: menu control record, SMS balance, household age limit,
   user and program authority levels, system date and previous-month boundary
   (DATE10/DAT507), clears work-file leftovers, loads and validates template
   56, resolves the default school contact, and prepares the preview.
6. Screen 1 loop: search/validate class (SGM602, SGMCLS, SGM527, date window),
   resolve school contact (GETPHN / SST862), contact validation, rebuild
   student list (LDSFLE), balance and selectable checks.
7. Accept on screen 1: load class detail and today's schedule (TBLSTR, SGMCCU,
   SGMCLJ, SGMCLJL1, STCMSX, TBLF04) and open screen 2.
8. Screen 2 loop: browse the student subfile; mark rows "X"; Return (01) goes
   back to screen 1; Class Details (03) pops SGM601.
9. Accept on screen 2: validate selection (04/08/06), write WRKLBL and WRKFIL
   rows per selected student, set CANCOD='OK'.
10. Controller: cleanup (DLTOVR, ZAPMBR x3); if "OK", call SST895 first;
    ENDPGM.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls SST107CL] --> B[RTVUSRPRF get user id]
    B --> C[CALL SGM580 SCH level 1 SST107]
    C --> D{Cancel code OK}
    D -- no --> AH[ENDPGM no screens no send]
    D -- yes --> F[MBRGET private member]
    F --> G[ADDMBR WRKLBL WRKFIL and ADDLFMBR WRKLBLL1]
    G --> H[OVRDBF the three work files]
    H --> I[CALL SST107]
    I --> J[Load balance age limit authority levels dates]
    J --> K[Clear leftover work file records]
    K --> L[Load template 56]
    L --> M{Template exists and active}
    M -- no --> N[Error 11 or 09 on screen 1]
    M -- yes --> O[Screen 1 SST107-1 with preview]
    O --> P{Command on screen 1}
    P -- 01 Return --> AE[Cleanup DLTOVR and ZAPMBR]
    P -- 02 Search --> R[SGM602 class search]
    R --> S{Class exists school authorised date window ok}
    S -- no --> N
    S -- yes --> T[Resolve school SMS contact GETPHN or SST862]
    T --> U[Rebuild student list LDSFLE]
    U --> V{Balance sufficient and selectable count above zero}
    V -- no --> N
    V -- yes --> O
    P -- 03 Contact --> W[SST862 pick contact]
    W --> O
    P -- 05 Details --> X[SGM601 view class]
    X --> O
    P -- 07 Accept --> Y[Load class detail and today schedule]
    Y --> Z[Screen 2 SST107-2 student list]
    Z --> AA{Command on screen 2}
    AA -- 01 Return --> O
    AA -- 03 Details --> X
    AA -- other --> AB[Stay on screen 2 with checks 04 06 08]
    AB --> Z
    AA -- 07 Accept --> AC{Selection valid}
    AC -- no --> Z
    AC -- yes --> AD[Write WRKLBL and WRKFIL per student CANCOD OK]
    AD --> AE
    AE --> AF{CANCOD OK}
    AF -- yes --> AG[CALL SST895 send SMS]
    AF -- no --> AH
    AG --> AH
```

## 6. Decision Logic

| # | Decision | Condition | True path | False path |
|---|---|---|---|---|
| D-01 | Authorised? | SGM580 cancel code = 'OK' | continue | ENDPGM (no cleanup needed) |
| D-02 | Option record present? | CHAIN OPTIONE found | WBALN = CTLQNV | WBALN = 0 |
| D-03 | Age limit configured? | CHAIN OPTIONS found | WAGEL = CTLQNV | WAGEL = 0 (rule disabled) |
| D-04 | User authority known? | CHAIN SCHUAL (user + default school) | SCHALN = level | SCHALN = 0 |
| D-05 | Program level known? | CHAIN SCHPAL 'SST107' | YCHPSL = SCHPSL | YCHPSL = 0 |
| D-06 | January rollover | month part of (YYYYMM - 1) = '00' | WYM6 = WYM6 - 88 | unchanged |
| D-07 | Template exists? | CHAIN MKTSMT 56 | continue | ERR,11 + SETON 21 |
| D-08 | Template active? | SMTSTS = 'A' | load text | ERR,9 + SETON 21 |
| D-09 | Class zero after search | YCLSNM = 0 | ERR,2, clear class | validate |
| D-10 | Class exists | CHAIN SGMCLS | validate school/dates | ERR,3 with alphabetic class |
| D-11 | Cross-school | class school <> default school AND SGM527 <> 'Y' | ERR,1 | continue |
| D-12 | Contact refresh | class school <> active school | WFIRST = 'Y' | keep contact |
| D-13 | Date window applies | SCHALN < YCHPSL | enforce D-14/D-15 | no date restriction |
| D-14 | Commence in past | SCLASD >= WSYSD | ERR,13 | check D-15 |
| D-15 | Commence within previous month | SCLASD < WCUTD | ERR,14 | continue |
| D-16 | Contact auto-select | YPHCNT = 1 | use captured contact | SST862 pick |
| D-17 | Phone present | WTEPHN = *BLANK | ERR,7 + SETON 24 | continue |
| D-18 | Store name present | TSNAM = *BLANK | ERR,10 + SETON 24/26 | continue |
| D-19 | Balance sufficient | WCNT > WBALN | ERR,5 + SETON 21 | continue |
| D-20 | Selectable students | WCNT = 0 | ERR,6 | continue |
| D-21 | Accept on screen 1 | Cmd 07 | class detail + screen 2 | GOTO SCR01 (NKG) |
| D-22 | Schedule covers today | SDT <> EDT AND SDT <= today <= EDT | use schedule day/time/teacher | chain SGMCLJL1 for teacher |
| D-23 | Enrolment listed | SSMCSD = SSMCED OR SSMCED <> 0 OR SSMCSD > WSYSD | skip row | include |
| D-24 | Age below household limit | AGE < WAGEL | household routing (61) | own-number path |
| D-25 | Own number usable | SSPAGR starts '+65' AND CHKMBL ok | SEL='X', "Student" | SETON 61 (household) |
| D-26 | Household number usable | starts '+65' AND CHKMBL ok | SEL='X', F/M/G label | next household row |
| D-27 | List not empty on accept | *IN51 = '0' | ERR,4 | continue |
| D-28 | Selection field valid | SEL <> 'X' AND SEL <> ' ' | ERR,8 + clear | count |
| D-29 | Anything selected | ZCNT = 0 | ERR,6 | write work files |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| NOT_STARTED | SGM580 fails | TERMINATED (no side effects) |
| NOT_STARTED | SGM580 ok, session member created, template valid | SCREEN1 |
| NOT_STARTED | template missing/inactive | SCREEN1 (error 11/09 shown, no send possible) |
| SCREEN1 | Cmd 02 valid class + contact + list checks | SCREEN1 (class set, indicator 62) |
| SCREEN1 | Cmd 07 (Accept) | SCREEN2 |
| SCREEN1 | Cmd 01 (Return) | TERMINATED (CANCOD NK, cleanup, no send) |
| SCREEN2 | Cmd 01 (Return) | SCREEN1 |
| SCREEN2 | Cmd 07 with invalid selection | SCREEN2 (error shown) |
| SCREEN2 | Cmd 07 with valid selection | ACCEPTED (CANCOD OK, work files written) |
| ACCEPTED | controller | SENT (SST895 called) then CLEANED_UP |
| SCREEN1/SCREEN2/ACCEPTED | any termination | CLEANED_UP (DLTOVR + ZAPMBR) then TERMINATED |

## 8. Business Rules

Full content of the Business Rules Wiki (SST107-Business-Rules-Wiki.md, section
4), embedded without abbreviation. Context: the wiki's System Overview, How to
Access, Process Flow, Validation Rules, Data Entities, External Interfaces,
Security, Error Messages, Known Gaps, Modernisation and Modification History
sections are mirrored in FS sections 1, 2, 5, 10, 11, 12, 16, 17, 18 and 23.

### BR-001: School User Authentication Required

The controller asks the shared authorisation program (SGM580) to verify the
signed-on user for access type "SCH" (school), at minimum access level 1, for
program "SST107". The authorisation result also supplies the user's default
school number, which is used throughout the session.

- Pass: the user is a valid school user with at least the minimum level; the
  module continues and the default school drives the initial screen.
- Fail: the authorisation program returns a non-"OK" cancel code; the controller
  ends the program immediately -- no screens, no temporary files, no SMS.

### BR-002: A Temporary Per-Session Work Space Is Created and Removed

For each session the controller creates a dedicated private member in the
temporary work files (batch list, batch text, and the logical view of the batch
list), overrides the files to that member, and after the main program finishes it
removes the overrides and deletes the members. Any leftover records from a
previous session in those members are also deleted at the start of the main
program.

- Pass: every session works on an isolated, empty work space; nothing is left
  behind.
- Fail: (no user-visible failure; this is session hygiene.)

### BR-003: SMS Template Number 56 Is Hardcoded And Must Exist And Be Active

The message wording is fixed: template number 56 is hardcoded in the program.
Before the entry screen is shown, the template must exist in the SMS template
file and its status must be active ("A").

- Pass: the template loads and its wording is shown as a live preview on the
  entry screen.
- Fail: if the template does not exist the operator sees
  "Template Message does not exist." (11); if it exists but is not active the
  operator sees "Template Message is not active, not allow to send." (09). No
  sending is possible.

### BR-004: SMS Balance Must Cover The Batch

The available SMS balance quantity is read from the system option file at
program start (zero if no option record exists). After the student list is
built, if the number of students who have a usable phone number exceeds the SMS
balance, the module stops with
"SMS bal qty is not sufficient for this class to send message." (05).

- Pass: the batch can proceed to selection.
- Fail: the operator must release SMS balance or choose a different class; the
  balance error remains on screen.

### BR-005: Younger Students Are Texted Via Their Household (Parent Or Guardian)

A household age limit is read from the options file at program start (zero when
no value is configured, which disables the rule). For each student, the age is
computed from the date of birth against the system date. When the student's age
is below the household age limit, the student's own number is not used; instead
the household phone list for the student's household is searched and the first
valid number is used, labelled with the contact's type (Father, Mother or
Guardian).

- Pass: the message reaches the parent or guardian of a young student.
- Fail: (silent routing rule -- no message; if no valid household number exists
  the student simply appears as not selectable, see BR-012.)

### BR-006: Class Must Exist And Be Entered

The class number may be typed directly on the entry screen or found through the
class search program (SGM602), which is offered with the user's default school
as the starting point. After a search, a zero class number is rejected with
"Please enter a valid class number." (02), and the class must exist in the class
master -- otherwise "Class #       does not exist !" (03) is shown, with the
class number rendered in alphabetic form.

- Pass: a valid, existing class is active and its school drives the contact and
  date rules.
- Fail: the operator stays on the entry screen with the error.

### BR-007: School Authorisation Is Re-checked For The Selected Class

When the selected class belongs to a school other than the user's default
school, the shared cross-school authorisation program (SGM527) is called with
the user and the class's school.

- Pass: the user is authorised for that school; processing continues.
- Fail: the user sees "You are not authorised to send sms for this class." (01)
  and must choose another class.

### BR-008: Class Actual Commence Date Must Fall In The Previous Month (For Lower Authority Users)

The user's own school authority level is compared with the program-specific
authority level recorded for SST107 in the school program authority file (zero
when no record exists). When the user's level is below that program-specific
level, the class's actual commence date is windowed:

- it must be earlier than the system date, otherwise
  "Not allow for class actual commence date >= system date." (13);
- it must be on or after the first day of the previous calendar month, otherwise
  "Class actual comm date must be within 1 mth before sys mth." (14).

Users whose authority level is at or above the program-specific level are exempt
from both date checks and may select any class.

- Pass: the class is treated as a "new student" class (commenced in the last
  month).
- Fail: the operator must pick a class that commenced within the allowed window.

### BR-009: The School SMS Contact Is Required (Phone And Store Name)

For the active class's school, the module fetches the school's SMS contact(s)
from the school contact file (contacts of type "S"). When exactly one such
contact exists, it is used automatically. When there is none or more than one,
the operator is prompted to pick one through the school contact selection
program (SST862). The operator may also re-pick the contact at any time via
command 03 on the entry screen.

- Fail cases: if no contact phone number is available the module shows
  "Contact phone number not found.Pls check SMS school contact file." (07); if
  the store name is blank it shows "Store Name is blank, check School Contac# !"
  (10).

### BR-010: The SMS Text Is Built From The Template With Placeholders Replaced

The final message is the template text with placeholders replaced:

- the school's store name and the contact phone number are written into fixed
  positions inside the template (positions 87-94 and 104-111 of the template);
- for each selected student, a per-student message is built by replacing the
  name area of the template (positions 6-49) with the student's name as held in
  the student detail record.

The message is tagged for the delivery program as: source "by class number",
origin "from school", destination "student".

- Pass: the preview on screen is exactly what will be sent.
- Fail: (build cannot fail independently; missing inputs are caught by BR-009
  and BR-012.)

### BR-011: Only Currently Enrolled Students Are Listed

The student list is built from the student class enrolment records of the
selected class. A student is included only when:

- the enrolment has an end date that is not set (still enrolled) and the
  enrolment start date differs from the end date; and
- the enrolment start date is not after the system date (enrolments that
  commence in the future are skipped -- change marker 25085).

The list also shows the enrolment start and end dates, and the list screen
header shows the class number, school name, course unit, class actual
commence/end dates, and -- when a schedule covering today exists for the class --
the teaching day, start/end time and teacher number/name for today's lesson.

- Pass: the list reflects the current class population.
- Fail: (no error; a class with no qualifying enrolments produces an empty list
  and error 06, see BR-013.)

### BR-012: A Student Is Selectable Only If A Valid Mobile Number Is Found

A phone number is usable only when it starts with the international prefix
"+65" and the digits after the prefix pass the mobile number validation program
(CHKMBL).

- Student's own number: if the student has a number that passes validation, the
  row is selectable and labelled "Student". A blank or invalid own number falls
  through to the household search (BR-005 routing also lands here).
- Household numbers: the household phone list is searched in order; the first
  number that starts with "+65" and passes validation is used, labelled
  "Father", "Mother" or "Guardian" according to the contact type stored against
  the number.
- A student for whom no valid number is found appears in the list but is not
  selectable.

### BR-013: Selection Discipline On The Student List

On the selection screen:

- the list must not be empty, otherwise
  "There is no record in the browse list. Please check." (04);
- every row's selection field must contain "X" (selected) or be blank; any other
  character is rejected with "Pls use 'X' to select student." (08) and the
  offending marks are cleared back to blank;
- at least one row must be marked "X", otherwise
  "There is no record selected for SMS to be sent." (06).

The same "at least one selectable" check runs on the entry screen after the list
is built (error 06), so an unusable class is flagged early.

### BR-014: On Final Acceptance, Per-Student Records Are Written To The Work Files

When the operator accepts the batch (command 07 on the selection screen), each
selected student produces two records in the session work files:

- a batch list record: student number, student name, phone number, class number,
  school number, teacher contact name, and the start/end time of the class
  schedule covering today;
- a batch text record keyed by student number: the per-student message (template
  with the student's name inserted) plus the message text part that carries the
  school name and contact phone.

- Pass: the work files hold exactly the accepted batch, ready for delivery.
- Fail: (validation failures are covered by BR-013; nothing is written and the
  operator stays on the selection screen.)

### BR-015: The Controller Hands An Accepted Batch To The SMS Sender Only On Success

Only when the main program returns the "OK" status does the controller call the
SMS delivery program (SST895), passing the message source ("1 " = by class
number), origin ("SCH" = from school), the selected school number, destination
("C" = student), and the message texts. The internal behaviour of the delivery
program is outside this module -- Unable to determine from source code (SST895
is not staged).

- Pass: the accepted batch is sent (and logged, per the screen note).
- Fail: on any other status the controller skips the delivery call and only
  cleans up.

### BR-016: The Batch Is Tagged By Class Number

The message source is set to the "by class number" mode and carries the user's
default structure number and the school number resolved from the menu control
record; the delivery program uses these tags to log which class and school the
SMS belongs to.

- Pass: every sent SMS can be traced back to a class and a school in the SMS
  log.
- Fail: (no user-visible failure.)

### BR-017: Returning From Entry Cancels Without Sending

Command 01 (Return) on either screen ends the module: the main program returns a
non-"OK" status, the controller performs no delivery call, and the temporary
work space is removed. No SMS is sent.

- Pass: the operator can back out at any time with no side effects.
- Fail: (n/a.)

## 9. User Stories

Full content of SST107-User-Stories.md, embedded without abbreviation.

### Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002 | Authorisation and clean temporary work space |
| Epic 2: Choosing the Class | US-003, US-004, US-005, US-006 | Template preview, class search, authorisation and date rules, class details |
| Epic 3: Recipient Contact and Message | US-007, US-008, US-009 | School contact, message preview, parent/guardian routing |
| Epic 4: Selecting Students and Sending | US-010, US-011, US-012 | Student list, selection and balance, hand-off to SMS delivery |
| Epic 5: Leaving Without Sending | US-013 | Cancel with no side effects |

### How to Access This Module

The module is opened from the Music School Administration menu, option "Free
Studio Booking-New Student-3M", which calls the controller program SST107CL. The
controller checks the signed-on user's school authorisation before any screen
appears.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- "Free Studio Booking-New Student-3M" | Unable to determine from source code (menu definition not staged) | SST107CL |

### Epic 1: Entry, Security and Session Setup

#### US-001 | Be authorised as a school user before the module runs

As a system owner, I want the module to verify that the signed-on user is an
authorised school user before anything is displayed, so that promotional SMS can
only be initiated by staff with the required school access.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the signed-on user, when the module starts, then the shared
    authorisation program is asked to check access type "SCH" at minimum level 1
    for program "SST107".
  - Given a user who passes the check, then the user's default school is used as
    the starting school for the session.
  - Given a user who fails the check, then the program ends immediately with no
    screen, no temporary data and no SMS.
- Business Rules Covered: BR-001

#### US-002 | Get a clean temporary work space for every session

As a system owner, I want each session to work in its own private, pre-cleared
temporary work space that is removed afterwards, so that one operator's batch can
never mix with another operator's or with leftovers from a crashed session.

- Priority: P1 | Confidence: High
- Acceptance Criteria:
  - Given a session start, then a private work member is created for the batch
    list, the batch text and the logical batch list.
  - Given leftover records from a previous session, then they are deleted before
    the entry screen appears.
  - Given session end (success or cancel), then the temporary members are
    deleted and the file overrides removed.
- Business Rules Covered: BR-002

### Epic 2: Choosing the Class

#### US-003 | See the fixed SMS template and its wording before entering anything

As a school administrator, I want the exact SMS wording to be visible as a
preview from the first screen, so that I always know what will be sent before I
pick a class.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given a start, then the fixed template (number 56, hardcoded) is loaded and
    displayed as a live preview.
  - Given the template does not exist, then "Template Message does not exist."
    (11) is shown and no further work is possible.
  - Given the template is not active, then "Template Message is not active, not
    allow to send." (09) is shown and no further work is possible.
  - Given the default school's SMS contact, then the preview already contains
    the store name and contact phone inserted into the template.
- Business Rules Covered: BR-003, BR-010
- User Interface: Free Studio Booking-New Student-3M, entry screen
  (green-screen title: 'SST107-1'), mode: Key Entry. Fields: system date and
  time, error line, message preview, class number, school contact phone, name
  appeared in SMS. Action keys: Cmd 01 = Return, Cmd 02 = Search Class #,
  Cmd 03 = School Contact# (after a class is set), Cmd 05 = View Class Detail
  (after a class is set), Cmd 07 = Accept.

#### US-004 | Pick a class by number or by searching

As a school administrator, I want to enter a class number directly or find one
through the class search, so that I can target the right class quickly.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the entry screen, when I press Cmd 02, then the class search program
    is offered with my default school as the starting point.
  - Given the search returns zero, then "Please enter a valid class number." (02)
    is shown.
  - Given the class does not exist in the class master, then
    "Class #       does not exist !" (03) is shown with the class number in
    alphabetic form.
  - Given a valid class, then the class becomes active and its school drives the
    subsequent contact and date checks.
- Business Rules Covered: BR-006
- User Interface: entry screen (green-screen title: 'SST107-1'), mode: Key
  Entry; class number field with numeric (4-digit display) editing.

#### US-005 | Be validated on school authorisation and the class commence date

As a system owner, I want cross-school access and the "new student" date window
to be enforced when a class is selected, so that users can only text classes
they are authorised for and only classes that genuinely belong to the campaign.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the selected class belongs to another school, when the cross-school
    authorisation check (SGM527) is made, then a non-"Y" result shows
    "You are not authorised to send sms for this class." (01).
  - Given the user's authority level is below the program-specific level for
    SST107, then the class actual commence date must be earlier than today,
    otherwise error 13.
  - Given the same lower-authority situation, then the class actual commence
    date must be on or after the first day of the previous month, otherwise
    error 14.
  - Given the user's authority level is at or above the program-specific level,
    then no commence-date restriction applies.
- Business Rules Covered: BR-007, BR-008

#### US-006 | View class details while working

As a school administrator, I want to pop up the class details from either
screen, so that I can confirm I am texting the right class without leaving the
module.

- Priority: P2 | Confidence: High
- Acceptance Criteria:
  - Given a class is active, when I press Cmd 05 on the entry screen or Cmd 03
    on the list screen, then the class details display program (SGM601) is shown
    for the class number.
  - Given I close the details, then I return to the screen I came from with my
    data intact.
- Business Rules Covered: --

### Epic 3: Recipient Contact and Message

#### US-007 | Choose the school contact that appears in the SMS

As a school administrator, I want the correct school contact (phone and store
name) to appear in the message, with automatic selection when there is exactly
one and a pick screen otherwise, so that the SMS carries a valid sender
identity.

- Priority: P1 | Confidence: High
- Acceptance Criteria:
  - Given the class's school has exactly one SMS-type contact, then it is used
    automatically without prompting.
  - Given the school has none or several SMS-type contacts, then the school
    contact selection program (SST862) prompts me to choose one.
  - Given I press Cmd 03 on the entry screen (after a class is set), then I can
    re-pick the contact at any time.
  - Given no contact phone can be resolved, then error 07 is shown.
  - Given the chosen contact's store name is blank, then error 10 is shown.
- Business Rules Covered: BR-009
- User Interface: entry screen (green-screen title: 'SST107-1'); fields: school
  contact phone, name appeared in SMS.

#### US-008 | See the full message that will be sent

As a school administrator, I want the complete message text shown on both
screens, so that I am never surprised by the wording that goes out.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given any change of class or contact, when I return to a screen, then the
    preview is rebuilt with the new store name and phone in the template
    placeholder positions.
  - Given the list screen, when it opens, then the same full message is shown
    above the student list.
- Business Rules Covered: BR-010
- User Interface: message preview field on both screens (green-screen titles:
  'SST107-1' and 'SST107-2').

#### US-009 | Have younger students texted through their parent or guardian

As a system owner, I want students younger than the configured household age
limit to receive the SMS via a parent or guardian number, so that minors are
reached through an adult.

- Priority: P1 | Confidence: Medium
- Acceptance Criteria:
  - Given the household age limit is configured, when a student's age is below
    the limit, then the student's own number is bypassed and the household phone
    list is used.
  - Given a household phone is used, then the list row is labelled "Father",
    "Mother" or "Guardian".
  - Given the age limit is not configured (zero), then the rule is disabled.
  - Given no valid household number exists, then the student appears in the list
    but is not selectable.
- Business Rules Covered: BR-005, BR-012

### Epic 4: Selecting Students and Sending

#### US-010 | See the list of class students with the phone number that will be used

As a school administrator, I want a paged list of the class's currently enrolled
students showing enrolment dates, the phone number to be used and its source, so
that I can verify recipients before sending.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given a class is active, when I accept on the entry screen, then the list
    screen opens with the class header (class number, school name, course unit,
    actual dates, and today's teaching day/time and teacher when a schedule
    covers today).
  - Given a student is currently enrolled (no end date, start not after today,
    start not equal to end), then the student appears in the list.
  - Given a valid own mobile, then the row shows that number labelled
    "Student".
  - Given the age-below-limit or household fallback applies, then the row shows
    the household number labelled "Father"/"Mother"/"Guardian".
  - Given no valid number is found, then the row appears but cannot be
    selected.
  - The list pages 6 rows at a time with roll keys.
- Business Rules Covered: BR-011, BR-012, BR-005
- User Interface: student list screen (green-screen title: 'SST107-2'), mode:
  Detail (subfile). Columns: Sel, #, Name, Start Date, End Date, Phone From.
  Action keys: Cmd 01 = Return, Cmd 03 = Class Details, Cmd 07 = Accept,
  "Roll Keys to Page".

#### US-011 | Select the students to be informed and respect the SMS balance

As a school administrator, I want to mark exactly the students who should
receive the SMS, with the system enforcing the SMS balance and selection
discipline, so that an over-balance or malformed batch can never be sent.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the selectable count exceeds the SMS balance, then error 05 is shown
    and the batch cannot proceed.
  - Given no selectable student, then error 06 is shown on the entry screen.
  - Given Accept on an empty list, then error 04 is shown.
  - Given an invalid selection character, then error 08 is shown and the marks
    are cleared.
  - Given no row marked "X" at Accept, then error 06 is shown.
- Business Rules Covered: BR-004, BR-013

#### US-012 | Hand the accepted batch to the SMS delivery program

As a school administrator, I want the accepted batch to be written up and handed
to the shared SMS delivery program, so that the messages are sent and logged
centrally.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given Accept with a valid selection, then per selected student a batch list
    row and a per-student message row are written.
  - Given the batch is accepted, then the controller calls SST895 with tags
    "by class number", "from school", "student", the school number and the
    message texts.
  - Given the operator returned without accepting, then no delivery call is
    made.
- Business Rules Covered: BR-014, BR-015, BR-016

### Epic 5: Leaving Without Sending

#### US-013 | Leave the module without sending anything

As a school administrator, I want to back out at any point without side effects,
so that I can check a class and decide not to send.

- Priority: P1 | Confidence: High
- Acceptance Criteria:
  - Given Cmd 01 on the entry screen, then the module ends, the work space is
    removed and no SMS is sent.
  - Given Cmd 01 on the list screen, then I return to the entry screen with my
    class and contact intact.
- Business Rules Covered: BR-017

### Known Gaps and Business Risks (from the User Stories document)

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Delivery program not staged | SST895 behaviour, failure handling and logging are Unable to determine from source code | US-012 |
| Contact selection prompt not staged | SST862 pick screen layout Unknown | US-007 |
| Mobile validation not staged | CHKMBL rules beyond the "+65" prefix Unknown | US-010 |
| Hardcoded template | Template 56 is hardcoded | US-003 |
| Household age limit source | Generic options-file value controls routing | US-009 |
| Leftover error message | Error 12 is a leftover from another module, never shown | -- |
| No re-sending guard | Same class can be texted again the same day | US-012 |

## 9A. Embedded ERD (Business View)

Full content of SST107-ERD.md, embedded without abbreviation.

### 9A.1 Entity Overview

| # | Entity (business term) | Source file(s) | Role in this module |
|---|---|---|---|
| 1 | CLASS_MASTER | SGMCLS | The class being texted; existence, school, course unit, actual dates |
| 2 | CLASS_SCHEDULE | SGMCLJ | Schedules of the class; the one covering today supplies day/time and teacher |
| 3 | CLASS_SCHEDULE_LOOKUP | SGMCLJL1 | Fallback lookup for the class teacher when no schedule covers today |
| 4 | COURSE_UNIT | SGMCCU | Course unit of the class (display) |
| 5 | TEACHER_MASTER | STCMSX | Teacher contact name for the schedule (display + batch list record) |
| 6 | STUDENT_MASTER | SSTMSX | Student full name (list display) |
| 7 | STUDENT_DETAIL | SSTMST | Student name used in the message, date of birth, own mobile, household number |
| 8 | STUDENT_CLASS_ENROLMENT | SSTMTML2 | Per-class enrolment records; determines who is listed |
| 9 | HOUSEHOLD_PHONE | SSTHHYL1 | Parent/guardian phone numbers and contact type (F/M/G) |
| 10 | SMS_TEMPLATE | MKTSMT | Fixed template 56 (wording, status) |
| 11 | SCHOOL_CONTACT | MKTSTE | School SMS contacts (type "S"): phone and store name |
| 12 | SCHOOL_MASTER | TBLSTR | School name for the list screen header |
| 13 | SCHOOL_USER_AUTHORITY | SCHUAL | User's authority level at the default school |
| 14 | SCHOOL_PROGRAM_AUTHORITY | SCHPAL | Program-specific authority level for SST107 (per school) |
| 15 | SYSTEM_OPTION | OPTIONE, OPTIONS | SMS balance quantity; household age limit |
| 16 | MENU_CONTROL | MENUCTL | User menu control record (control values at start) |
| 17 | SMS_BATCH_LIST | WRKLBL, logical WRKLBLL1 | Session work file: one row per selected student |
| 18 | SMS_BATCH_TEXT | WRKFIL | Session work file: per-student message, keyed by student number |

### 9A.2 ERD Diagram (mermaid placeholder)

```mermaid
erDiagram
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedules"
    CLASS_MASTER }o--|| SCHOOL_MASTER : "belongs to school"
    CLASS_MASTER }o--|| COURSE_UNIT : "offers course unit"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by teacher"
    CLASS_SCHEDULE_LOOKUP }o--|| CLASS_MASTER : "teacher fallback by class"
    STUDENT_CLASS_ENROLMENT }o--|| CLASS_MASTER : "enrolment in class"
    STUDENT_CLASS_ENROLMENT }o--|| STUDENT_DETAIL : "covers student"
    STUDENT_DETAIL }o--|| STUDENT_MASTER : "detail of student"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones by household no"
    SCHOOL_CONTACT }o--|| SCHOOL_MASTER : "SMS contact of school"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "template wording per student"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "one row per student no"
    SCHOOL_USER_AUTHORITY }o--|| SCHOOL_MASTER : "authorised school"
    SCHOOL_PROGRAM_AUTHORITY }o--|| SCHOOL_MASTER : "program level per school"

    CLASS_MASTER {
        number class_number "class number, key"
        number school "class school"
        number course_unit "course unit no"
        date actual_commence "actual commence date, windowed"
        date actual_end "actual end date, display"
    }
    CLASS_SCHEDULE {
        number class_number "class no, key"
        date schedule_start "schedule start"
        date schedule_end "schedule end"
        number start_time "start time"
        number end_time "end time"
        char day "day of week"
        number teacher "teacher no"
    }
    STUDENT_DETAIL {
        number student_no "student no, key"
        char name "name used in message"
        date birth_date "date of birth, age source"
        char mobile "own mobile, plus 65 check"
        number household_no "household no"
    }
    STUDENT_CLASS_ENROLMENT {
        number class_number "class no, key part 1"
        number student_no "student no, key part 2"
        date enrolment_start "start date, must be on or before today"
        date enrolment_end "end date, must be unset"
    }
    HOUSEHOLD_PHONE {
        number household_no "household no, key part 1"
        char phone "phone, plus 65 check"
        char contact_type "F father, M mother, G guardian"
    }
    SMS_TEMPLATE {
        number template_no "template no, key, fixed at 56"
        char status "must be A active"
        char text "wording with placeholders"
    }
    SCHOOL_CONTACT {
        number school "school no, key part 1"
        char contact_type "S for SMS contact"
        char phone "contact phone"
        char store_name "name appeared in SMS"
    }
    SMS_BATCH_LIST {
        number student_no "student no"
        char name "student name"
        char phone "phone to use"
        number class_no "class no"
        number school_no "school no"
        char teacher_contact "teacher contact name"
        number start_time "schedule start time"
        number end_time "schedule end time"
    }
    SMS_BATCH_TEXT {
        number student_no "student no, key"
        char message_part1 "template with student name inserted"
        char message_part2 "message with school and phone"
    }
```

### 9A.3 Entity Definitions

- CLASS_MASTER (SGMCLS): key class number; class school, course unit number,
  actual commence/end dates. Existence (error 03), school (contact +
  cross-school) and commence date (errors 13/14) are enforced.
- CLASS_SCHEDULE (SGMCLJ, lookup SGMCLJL1): key class number, multiple rows.
  The row whose start/end dates straddle today supplies day, times and teacher;
  otherwise SGMCLJL1 is chained for the class teacher. Day translated via
  TBLF04 ('SZDAYC' table).
- COURSE_UNIT (SGMCCU): key course unit number; number + description displayed.
- TEACHER_MASTER (STCMSX): key teacher number; contact name for display and the
  batch list record.
- STUDENT_MASTER (SSTMSX): key student number; full name for the list column.
- STUDENT_DETAIL (SSTMST): key student number; name inserted into the message
  and batch list record (change 03015), date of birth (age), own mobile,
  household number.
- STUDENT_CLASS_ENROLMENT (SSTMTML2): key class + student; sequential read by
  class; inclusion: end date unset, start <> end, start not after today
  (change 25085).
- HOUSEHOLD_PHONE (SSTHHYL1): key household number; first valid "+65" number
  used; type F/M/G mapped to Father/Mother/Guardian. Older household master
  (STHHD) reference commented out (change 07122).
- SMS_TEMPLATE (MKTSMT): key template number (fixed 56); status must be "A";
  placeholders: name 6-49, store name 87-94, phone 104-111.
- SCHOOL_CONTACT (MKTSTE): key school; type "S" records; last type-"S" read
  wins; count <> 1 triggers SST862 pick.
- SCHOOL_MASTER (TBLSTR): key school number; school name for the header.
- SCHOOL_USER_AUTHORITY (SCHUAL): key user + default school; user level (0 if
  absent).
- SCHOOL_PROGRAM_AUTHORITY (SCHPAL): keyed by program name 'SST107'; program-
  specific level (0 if absent).
- SYSTEM_OPTION (OPTIONE, OPTIONS): OPTIONE supplies the SMS balance (0 if
  absent); OPTIONS supplies the household age limit (0 disables routing).
- MENU_CONTROL (MENUCTL): user control record chained at start-up.
- SMS_BATCH_LIST (WRKLBL, logical WRKLBLL1): session file, one row per selected
  student (student no, name, phone, class, school, teacher contact, schedule
  times); private member per session; leftovers cleared; removed at end.
- SMS_BATCH_TEXT (WRKFIL): session file keyed by student number; message part 1
  (template with name inserted) and message part 2 (school name + phone text);
  consumed by SST895 after acceptance.

### 9A.4 Relationship Descriptions

1. CLASS_MASTER 1 -- many CLASS_SCHEDULE (row covering today is used).
2. CLASS_SCHEDULE many -- 1 TEACHER_MASTER.
3. CLASS_MASTER many -- 1 SCHOOL_MASTER (drives contact + cross-school).
4. CLASS_MASTER many -- 1 COURSE_UNIT.
5. STUDENT_CLASS_ENROLMENT many -- 1 CLASS_MASTER (list read by class).
6. STUDENT_CLASS_ENROLMENT many -- 1 STUDENT_DETAIL.
7. STUDENT_DETAIL 1 -- many HOUSEHOLD_PHONE (first valid "+65" used for young
   or number-less students).
8. SCHOOL_CONTACT many -- 1 SCHOOL_MASTER (type "S" only).
9. SMS_TEMPLATE 1 -- many SMS_BATCH_TEXT (template 56 supplies every message).
10. SMS_BATCH_LIST 1 -- 1 SMS_BATCH_TEXT (aligned by student number).
11. SCHOOL_USER_AUTHORITY / SCHOOL_PROGRAM_AUTHORITY: both keyed to the school
    context; together gate the commence-date window.

### 9A.5 Key Design Notes

- The two session work files are the module's output contract: the controller
  creates a private member per session, the main program fills it on
  acceptance, and SST895 (not staged) consumes it while the overrides are in
  effect.
- The "new student, first 3 months" window is enforced via the class actual
  commence date (previous month) for lower-authority users; the enrolment-level
  rule adds "still enrolled and already started".
- Recipient resolution cascade: own valid mobile -> (age below limit or own
  invalid/missing) household valid mobile -> not selectable.
- The message is one template with positional placeholders; per-student
  variation is only the inserted name.
- The SMS balance is checked against the count of selectable (not selected)
  students, so an over-balance class is blocked before selection.

### 9A.6 Known Gaps and Migration Notes

- Physical file DDS definitions (except SST107FM) are not staged; field layouts
  beyond what the source uses are Unable to determine from source code.
- SST895, SST862 and CHKMBL are not staged; their behaviour is Unable to
  determine from source code.
- The household age limit and SMS balance sit in generic option-file quantity
  fields; migration should give them named configuration entries.
- The commented-out household master (STHHD) reference should be dropped in
  migration; the active source is SSTHHYL1.
- Leftover error message 12 should be removed.

## 10. Validation Rules

| # | Rule | Field / Condition (source) | Failure behaviour |
|---|---|---|---|
| V-01 | School user authorisation | SGM580 'SCH', &MINLVL 1, 'SST107' (CLP) | ENDPGM before any screen |
| V-02 | Template exists | CHAIN MKTSMT WMTNUM=56 -> 91 | ERR,11; SETON 21; GOTO SCR01 |
| V-03 | Template active | SMTSTS = 'A' | ERR,9; SETON 21; GOTO SCR01 |
| V-04 | Class not zero | YCLSNM = 0 after SGM602 | SETON 22; SETOF 62; ERR,2; GOTO SCR01 |
| V-05 | Class exists | CHAIN SGMCLS YCLSNM -> 92 | SETON 22; GETALP; ERR,3 + ERRCLS; GOTO SCR01 |
| V-06 | Cross-school authority | STRNUM <> INSTR# and SGM527 OUTCD1 <> 'Y' | SETON 22; ERR,1; GOTO SCR01 |
| V-07 | Commence in past | SCHALN < YCHPSL and SCLASD >= WSYSD | SETON 22; ERR,13; GOTO SCR01 |
| V-08 | Commence within previous month | SCHALN < YCHPSL and SCLASD < WCUTD | SETON 22; ERR,14; GOTO SCR01 |
| V-09 | Contact phone present | WTEPHN = *BLANK | ERR,7; SETON 24; GOTO SCR01 |
| V-10 | Store name present | TSNAM = *BLANK | ERR,10; SETON 24 and 26; GOTO SCR01 |
| V-11 | SMS balance | WCNT > WBALN | ERR,5; SETON 21; GOTO SCR01 |
| V-12 | Selectable students exist | WCNT = 0 | ERR,6; GOTO SCR01 |
| V-13 | Subfile not empty at accept | *IN51 = '0' | ERR,4; GOTO SCR02 |
| V-14 | Selection field values | SEL <> 'X' and SEL <> ' ' | ERR,8; SEL cleared; UPDATSCRN3 |
| V-15 | At least one selected | ZCNT = 0 (both passes) | ERR,6; GOTO SCR02 |
| V-16 | Valid mobile (student) | SSPAGR starts '+65' and CHKMBL ERRHP# <> 'Y' | SETON 61 (household path) or SEL ' ' |
| V-17 | Valid mobile (household) | WHYHPN starts '+65' and CHKMBL ERRHP1 <> 'Y' | skip to next household row |
| V-18 | Enrolment currently active | SSMCSD = SSMCED OR SSMCED <> 0 OR SSMCSD > WSYSD | row skipped (GOTO NXTSST) |

## 11. Business Objects

| Object | Built from | Purpose |
|---|---|---|
| Message preview (WMHTXT, 256 + trailing char) | MKTSMT 56 with TSNAM at 87-94 and WTEPHN at 104-111 | Live preview on both screens |
| Per-student message (WFDAF1) | MSG01 (1-5) + QSNAME + MSG03 (50-256) | Text written to WRKFIL per student |
| Message part 2 (WFDAF2) | WMHTX2 (MSG10, 202 chars) | Second text field for the delivery program |
| Batch list row (WRKLBL) | YSNUMB, QSNAME, YSPAGR, YCLSNM, YTRNUM, YCJTCT, YCJSTI, YCJETI | Recipient batch for SST895 |
| Class header block (screen 2) | TBLSTR, SGMCCU, SGMCLS, SGMCLJ/SGMCLJL1, STCMSX, TBLF04 | Context shown above the list |
| Student row (SCRN3) | SSTMTML2, SSTMSX, SSTMST, SSTHHYL1 | Recipient with resolved phone and type |
| Date window boundary (WCUTD) | WSYSD via DATE10/DAT507, previous month | Commence-date validation |

## 12. Database Analysis

Files used (I/F/U specs as in 2.2). Observations:

- All lookup files are input-only, keyed, except WRKLBLL1 (update-only, keyed)
  and WRKFIL (update, keyed) -- the session output files.
- WRKLBL is physical with a logical mirror WRKLBLL1 (ADDLFMBR); the main
  program reads WRKLBLL1 and writes WRKLBL (the CLP overrides both to the same
  member).
- The R spec `RSGMCLJ K RENAME WGMCLJL1` provides a keyed renamed view used with
  the SGMCLJL1 chain for the teacher fallback.
- The F spec for the household master (STHHD) is commented out; only SSTHHYL1
  is active (change 07122).
- No DDS for the referenced physical files is staged; key compositions are
  inferred from the CHAIN/SETLL usage in the source (e.g. SCHUAL keyed
  (user, school) via KEYS1; MKTSTE and SSTHHYL1 setll'ed by school/household
  number).

## 13. Data Flow

1. SGM580 -> controller: user level, structure (default) school, cancel code.
2. Controller -> SST107: INUSR#, INSTR# (default school), message tag
   placeholders (WMHSRC/WMHTYP/WMDSRC), OUTSTR (returned school), message text
   placeholders, CANCOD.
3. OPTIONE -> WBALN (balance); OPTIONS -> WAGEL (age limit); SCHUAL -> SCHALN;
   SCHPAL -> YCHPSL; DATE10/DAT507 -> WSYSD/WCUTD.
4. MKTSMT -> SMTTXT -> WMHTXT/MSG00/MSG10 (template).
5. MKTSTE -> WTEPHN/TSNAM (contact) -> MSGTEL/MSGSCH placeholders in the
   template.
6. SGMCLS -> STRNUM/SGUNUM/SCLASD/SCLAED; TBLSTR -> YTRNAM; SGMCCU ->
   YGUSNM/YGUDSC; SGMCLJ/SGMCLJL1 -> YCJDAY/YCJSTI/YCJETI/SCJTCH; STCMSX ->
   YCJTCT; TBLF04 -> day description.
7. SSTMTML2 + SSTMSX + SSTMST (+ SSTHHYL1) -> subfile rows (SCRN3) and WCNT.
8. SST107 -> WRKLBL/WRKFIL (accepted batch); SST107 -> controller: CANCOD.
9. Controller -> SST895: &MSGSRC, &MSGTYP, &SCH, &REFSRC, &MSGTX1, &MSGTX2
   (SST895 reads the overridden WRKFIL/WRKLBLL1 members; internal behaviour
   Unable to determine from source code).
10. Controller -> MBRGET/ADDMBR/ADDLFMBR/ZAPMBR: member lifecycle.

## 14. User Interface Analysis

Screen 1 -- Free Studio Booking-New Student-3M, entry screen (green-screen
title: 'SST107-1'), 24 x 80:

| Area | Content |
|---|---|
| Row 1 | Control field, 'SST107-1', Date (system date), Time |
| Row 2 | 'Free Studio Booking For New Student-3Mth' (reversed), pink note (rows 18-19): all SMS logged; operator responsible for contents |
| Row 20 | Error line (68 chars, red) |
| Row 22 | 'Cmd 01 = Return', 'Cmd 07 = Accept' (green) |
| Row 5 | Message preview (459 chars, underlined, yellow) |
| Row 13 | 'Class #.............:' + class number (8 digits, edit 4; reversed/protected once a class is set) |
| Row 16 | 'School Contact#.....:' + contact phone (20 chars, reversed/protected when a contact is set); 'Name Appeared in SMS:' + store name (HI when set) |
| Row 22/23 | 'Cmd 02 = Search Class #' (always); 'Cmd 03 = School Contact#' and 'Cmd 05 = View Class Detail' (only when a class is set) |

Commands: 01 Return (PF1 style), 02 Search Class #, 03 School Contact#
(class set), 05 View Class Detail (class set), 07 Accept.

Screen 2 -- Free Studio Booking-New Student-3M, student list screen (green-
screen title: 'SST107-2'), OVERLAY on SCRN4:

| Area | Content |
|---|---|
| Rows 1-7 | 'SST107-2', class number, school name, course unit, actual commence/end dates, day, start/end time, teacher #/name, control field, Date, Time |
| Row 8 | Full message preview (459 chars, underlined) |
| Rows 14-15 | Column heads: Sel, #, Name, Start Date, End Date, Phone From |
| Rows 16-21 | Subfile (SFLSIZ 7, SFLPAG 6): SEL (CHECK ER; pin/green when selectable), student #, name (25), enrolment start/end (date edit), phone (10, red), phone-from label |
| Row 22 | Error line (red) |
| Row 23-24 | 'Cmd 01 = Return', 'Cmd 03 = Class Details', 'Cmd 07 = Accept' (shown when rows exist, indicator 51), 'Roll Keys to Page' |

Selection: type 'X' in the Sel column of rows to include; roll keys page the
subfile.

## 15. Reports

No print file or report output is part of this module (the display file has the
PRINT keyword, but no print records are written by the program). The SMS
delivery and its logging are performed by SST895 -- Unable to determine from
source code (not staged).

## 16. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGM580 | School user authorisation (CLP) | Available (CTLSRC) |
| SST895 | SMS delivery of the accepted batch (CLP) | Not found (not staged) |
| SGM602 | Class number search (Cmd 02) | Available (SCSRC) |
| SGM527 | Cross-school user authorisation | Available (SCSRC) |
| SST862 | School SMS contact selection | Not found (not staged) |
| SGM601 | View class details (Cmd 05 / Cmd 03) | Available (SCSRC) |
| SST509 | Age computation from date of birth | Available (SCSRC) |
| GETALP | Numeric-to-alphabetic class number | Available (SCSRC, staged in _SUBPROGRAMS) |
| CHKMBL | Mobile phone validation | Not found (not staged) |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| TBLF04 | Table lookup (day of week) | Available (MMSRC) |
| MBRGET | Session member name (CLP) | Not found (staged stub only) |
| ADDMBR | Add session members (CLP) | Not found (staged stub only) |
| ADDLFMBR | Add logical session member (CLP) | Not found (staged stub only) |
| ZAPMBR | Delete session members (CLP) | Not found (staged stub only) |
| SST107FM | Display file | Staged with this module |
| MENUCTL, OPTIONE, OPTIONS, SCHUAL, SCHPAL, TBLSTR, SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, STCMSX, SSTMSX, SSTMST, SSTMTML2, SSTHHYL1, MKTSMT, MKTSTE | Referenced physical files (no staged DDS) | Not found (DDS not staged) |
| WRKLBL, WRKLBLL1, WRKFIL | Session work files (members created per session) | Created by the controller each session |

## 17. Error Handling

Errors are raised by copying numbered text from the E-spec table (`E ERR 1 21 68`)
into the ERROR field, optionally with SETON of screen-state indicators, and a
GOTO back to the current screen. The error line is cleared on every EXFMT
return. Verbatim table (contact labels from `E SRC 1 4 68`):

| No | Message (verbatim) | Raised at (source context) |
|---|---|---|
| 01 | You are not authorised to send sms for this class. | SGM527 result <> 'Y' (cross-school) |
| 02 | Please enter a valid class number. | YCLSNM = 0 after SGM602 search |
| 03 | Class #       does not exist ! | CHAIN SGMCLS not found (ERRCLS = alphabetic class via GETALP) |
| 04 | There is no record in the browse list. Please check. | Accept on screen 2 with *IN51 = '0' |
| 05 | SMS bal qty is not sufficient for this class to send message. | WCNT > WBALN |
| 06 | There is no record selected for SMS to be sent. | WCNT = 0 (screen 1) or ZCNT = 0 (screen 2, both passes) |
| 07 | Contact phone number not found.Pls check SMS school contact file. | WTEPHN blank after contact resolution |
| 08 | Pls use 'X' to select student. | SEL holds other than 'X'/blank (marks cleared + UPDATSCRN3) |
| 09 | Template Message is not active, not allow to send. | SMTSTS <> 'A' |
| 10 | Store Name is blank, check School Contac# ! | TSNAM blank after contact resolution |
| 11 | Template Message does not exist. | CHAIN MKTSMT 56 not found |
| 12 | Please enter road name, period of road closure. | NOT referenced anywhere in this program (leftover from another module) |
| 13 | Not allow for class actual commence date >= system date. | SCHALN < YCHPSL and SCLASD >= WSYSD |
| 14 | Class actual comm date must be within 1 mth before sys mth. | SCHALN < YCHPSL and SCLASD < WCUTD |

Contact labels: 01 Student, 02 Father, 03 Mother, 04 Guardian.

No error handling for SST895 delivery failure is visible in this module (the
controller does not inspect a return status after the call) -- Unable to
determine from source code.

## 18. Security

- Program-level gate: SGM580, PARM('SCH', user id, 1, 0, user level(out),
  'SST107', cancel code(out), structure school(out), special level(out)).
  &MINLVL is hardcoded to 1. Non-'OK' -> ENDPGM before any file creation.
- Cross-school gate: SGM527 (user, class school) must return 'Y' when the class
  school differs from the user's default school.
- Authority-window gate: user level (SCHUAL by user + default school) vs
  program-specific level (SCHPAL by 'SST107'); lower level => commence-date
  window (previous month only).
- Session isolation: private work members (MBRGET) with OVRDBF SHARE(*YES);
  ZAPMBR at the end.
- Content control: template 56 is fixed and must be active; the screen warns
  that all SMS are logged and the operator is responsible for the contents.
- Object authority on SST107CL/SST107 and the referenced files is enforced by
  the IBM i environment (not visible in source).

## 19. Program Call Hierarchy

```
SST107CL (CL controller)
+-- SGM580        [school user authorisation]
+-- MBRGET        [session member name]
+-- ADDMBR x2     [WRKLBL, WRKFIL members]
+-- ADDLFMBR      [WRKLBLL1 logical member]
+-- SST107        [OPM RPG main]
|   +-- DATE10    [system date]
|   +-- DAT507    [date format conversion, x4 call sites]
|   +-- SGM602    [class search, Cmd 02]
|   +-- SGM527    [cross-school authority]
|   +-- SST862    [school contact pick, x2 call sites]
|   +-- SGM601    [class details, x2 call sites]
|   +-- SST509    [age computation]
|   +-- GETALP    [class number to alphabetic]
|   +-- TBLF04    [day-of-week table lookup]
|   +-- CHKMBL    [mobile validation, x2 call sites]
+-- SST895        [SMS delivery, only on CANCOD = OK]
+-- ZAPMBR x3     [session member cleanup]
```

```mermaid
flowchart TD
    A[SST107CL] --> B[SGM580]
    A --> C[MBRGET]
    A --> D[ADDMBR]
    A --> E[ADDLFMBR]
    A --> F[SST107]
    A --> G[SST895]
    A --> H[ZAPMBR]
    F --> I[DATE10]
    F --> J[DAT507]
    F --> K[SGM602]
    F --> L[SGM527]
    F --> M[SST862]
    F --> N[SGM601]
    F --> O[SST509]
    F --> P[GETALP]
    F --> Q[TBLF04]
    F --> R[CHKMBL]
```

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    subgraph Controller
        A[SST107CL]
    end
    subgraph Main program
        B[SST107]
        C[SST107FM screens]
    end
    subgraph Session files
        D[WRKLBL / WRKLBLL1]
        E[WRKFIL]
    end
    subgraph Referenced files
        F[MENUCTL OPTIONE OPTIONS SCHUAL SCHPAL]
        G[TBLSTR SGMCLS SGMCLJ SGMCLJL1 SGMCCU STCMSX]
        H[SSTMSX SSTMST SSTMTML2 SSTHHYL1 MKTSMT MKTSTE]
    end
    subgraph Services
        I[SGM580 SGM527]
        J[SGM602 SGM601 SST862]
        K[SST509 GETALP CHKMBL TBLF04 DATE10 DAT507]
    end
    subgraph Delivery
        L[SST895]
    end
    A --> B
    A --> D
    A --> E
    A --> L
    B --> C
    B --> F
    B --> G
    B --> H
    B --> I
    B --> J
    B --> K
    B --> D
    B --> E
    L --> E
```

## 21. Logical Architecture

- Entry layer: menu -> SST107CL (auth, session workspace, delivery hand-off,
  cleanup).
- Presentation layer: SST107FM (two user screens + subfile + overlay) driven by
  the SST107 EXFMT loops (SCR01 / SCR02 tags).
- Application layer: SST107 subroutines (GETPHN, GETALP, INTDTL, LDSFLE, GETHHY,
  GETTYP) implementing contact resolution, list build, household routing and
  acceptance.
- Data layer: keyed lookup files (class, schedule, course unit, teacher,
  students, enrolment, household, template, contacts, schools, authority,
  options) plus the per-session output files WRKLBL/WRKLBLL1/WRKFIL.
- Integration layer: SST895 (SMS delivery, external, not staged) consuming the
  session files and message tags.

## 22. Diagram Index

| # | Diagram | Section |
|---|---|---|
| 1 | Component graph | 4 |
| 2 | Process flow (flowchart TD) | 5.2 |
| 3 | Program call hierarchy (ASCII + mermaid) | 19 |
| 4 | Component dependency diagram | 20 |
| 5 | Entity relationship diagram (erDiagram) | 9A.2 |

All diagrams are mermaid placeholder blocks only (no rendered images in this
md-only batch).

## 23. Technical Observations

1. The staged source is in a reflowed fixed-format layout: the change-date
   markers occupy the sequence area (columns 1-5, e.g. "20124", "25085",
   "07122", "03015"); a '|' marker in the sequence area (col 3) is a house
   convention for lines touched by a change and is compiler-ignored (those
   lines are active code). Only column-7 '*'/'-' lines are comments.
2. Literal conditions '0183' (CHAIN OPTIONE) and '8220' (CHAIN OPTIONS) are
   used as unconditional-operation markers.
3. `MOVEA '000000' *IN,21` is used to clear indicator 21 (message display off)
   after each EXFMT.
4. The CLP skips the SST895 call but still runs cleanup (END) on non-OK; on
   authorisation failure it jumps to ENDALL (no cleanup needed because no work
   files were created).
5. WFDAF1 assembly (MSG01 + QSNAME + MSG03:0) relies on the template name area
   being exactly positions 6-49; a template text change must preserve the
   placeholder positions (87-94 store name, 104-111 phone) or the message will
   be malformed.
6. GETPHN captures the last type-"S" contact of the school (sequential read
   overwrite); YPHCNT counts them; exactly one is the only auto-select case.
7. The 'NKG' conditions (not command 07) route non-Accept keys back to the
   current screen; command 07 is the only fall-through path forward (DDS CF07
   on both screens).
8. Indicator 51 (SFLDSP/SFLCSRRRN) drives subfile display and the visibility of
   Cmd 07 on the list screen; *IN51 = '0' at accept means an empty list.
9. WRKLBLL1 (update-only logical) is read for the leftover cleanup while WRKLBL
   (physical) is written for the batch rows -- both overridden to the same
   member.
10. Error 12 is a dead message (road closure) copied from another SMS module.

### Modification History (including commented-out code)

From the source header and change markers:

| Change | Description |
|---|---|
| 18/04/2023 (original, JANICE TAY) | Created: "Send to inform Free Studio Booking for new student for first 3 months". Header note: hard code message template number 56. |
| 201224 (TAYLH) | Message text change requested by EDU/MD: if age < household limit, send to parent or guardian. Added the OPTIONS-file age limit read (CTLQNV -> WAGEL, with the I-spec fields for OPTIONS), the SST509 age computation, and the age-below-limit household routing; the CHAIN OPTIONS line (condition 8220, '|'-marked in the sequence area) is active code (column 7 is a space, byte-verified) and performs the age-limit lookup. |
| 25085 | Skip enrolments whose start date is after the system date in the list build. |
| 07122 | Household lookup switched to SSTHHYL1; the STHHD file spec and its chain block are commented out. Added the active check after the household lookup: if no household number was found, the row is blanked and marked not selectable. GETHHY/GETTYP subroutines introduced. |
| 03015 | Batch list record name changed from the student master name (YSNAME) to the detail-record name (QSNAME); the old MOVEL line is commented out. |

Commented-out code (column 7 = '*'), per the project rule noted here rather
than ignored:

- CLP line 10: `DCL VAR(&MSGTXT) TYPE(*CHAR) LEN(160)` -- old single message
  variable, superseded by &MSGTX1/&MSGTX2.
- RPG: the F spec for the household master (STHHD) is commented out (07122).
- RPG: the `SSHHDN CHAIN STHHD 95` block above EXSR GETHHY is commented out
  (07122), superseded by the SSTHHYL1 lookup.
- RPG: the pipe ('|') and 5-digit change dates (07122, 20124, 25085, 03015)
  in the sequence area (columns 1-5) are house change markers and are
  compiler-ignored; the lines carrying them are active code. Only a '*' or '-'
  in column 7 marks a commented-out line (byte-verified against the staged
  file on 2026-12-20).
- RPG: `MOVEL YSNAME WSNAME` is commented out and replaced by `MOVEL QSNAME
  WSNAME` (03015).
- RPG: a combined conditional test `WFIRST ANDEQ 'N'` beside the contact-phone
  check is commented out and not active.
- E-spec: error text 12 ("Please enter road name, period of road closure.") is
  present but never referenced by any MOVEL ERR,12.

## Appendix A: Dependency Inventory

| Dependency | Type | Called by | Availability |
|---|---|---|---|
| SST107 | OPM RPG | SST107CL | Available (staged with this module) |
| SGM580 | OPM RPG | SST107CL | Available (CTLSRC) |
| MBRGET | OPM RPG | SST107CL | Not found (staged stub only) |
| ADDMBR | CL | SST107CL | Not found (staged stub only) |
| ADDLFMBR | CL | SST107CL | Not found (staged stub only) |
| ZAPMBR | CL | SST107CL | Not found (staged stub only) |
| SST895 | OPM RPG (assumed) | SST107CL | Not found (not staged) |
| SGM602 | OPM RPG | SST107 | Available (SCSRC) |
| SGM527 | OPM RPG | SST107 | Available (SCSRC) |
| SST862 | OPM RPG | SST107 | Not found (not staged) |
| SGM601 | OPM RPG | SST107 | Available (SCSRC) |
| SST509 | OPM RPG | SST107 | Available (SCSRC) |
| GETALP | OPM RPG | SST107 | Available (SCSRC, staged in _SUBPROGRAMS) |
| TBLF04 | OPM RPG | SST107 | Available (MMSRC) |
| CHKMBL | OPM RPG | SST107 | Not found (not staged) |
| DATE10 | OPM RPG | SST107 | Available (CTLSRC) |
| DAT507 | OPM RPG | SST107 | Available (CTLSRC) |
| SST107FM | DDS DSPF | SST107 | Staged with this module |
| MENUCTL | PF | SST107 | Not found (DDS not staged) |
| OPTIONE | PF | SST107 | Not found (DDS not staged) |
| OPTIONS | PF | SST107 | Not found (DDS not staged) |
| SCHUAL | PF | SST107 | Not found (DDS not staged) |
| SCHPAL | PF | SST107 | Not found (DDS not staged) |
| TBLSTR | PF | SST107 | Not found (DDS not staged) |
| SGMCLS | PF | SST107 | Not found (DDS not staged) |
| SGMCLJ | PF | SST107 | Not found (DDS not staged) |
| SGMCLJL1 | PF | SST107 | Not found (DDS not staged) |
| SGMCCU | PF | SST107 | Not found (DDS not staged) |
| STCMSX | PF | SST107 | Not found (DDS not staged) |
| SSTMSX | PF | SST107 | Not found (DDS not staged) |
| SSTMST | PF | SST107 | Not found (DDS not staged) |
| SSTMTML2 | PF | SST107 | Not found (DDS not staged) |
| SSTHHYL1 | PF | SST107 | Not found (DDS not staged) |
| MKTSMT | PF | SST107 | Not found (DDS not staged) |
| MKTSTE | PF | SST107 | Not found (DDS not staged) |
| WRKLBL / WRKLBLL1 | PF / LF | SST107CL, SST107 | Session members (created per session) |
| WRKFIL | PF | SST107CL, SST107, SST895 | Session members (created per session) |

Not-found programs (no usable staged source): SST895, SST862, CHKMBL, MBRGET,
ADDMBR, ADDLFMBR, ZAPMBR.

## Appendix B: Source Code Listing

Staged source files analysed (no live AS/400 access used):

| File | Staged path | Lines |
|---|---|---|
| SST107CL.CLP | 01_SOURCE_FILE\SST107CL_Free_Studio_BookingNew_Student3M\SST107CL.CLP | 54 |
| SST107.RPG | 01_SOURCE_FILE\SST107CL_Free_Studio_BookingNew_Student3M\SST107.RPG | 834 |
| SST107FM.DSPF | 01_SOURCE_FILE\SST107CL_Free_Studio_BookingNew_Student3M\SST107FM.DSPF | 196 |

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | 2026-12-20 | Built under the S601-S765 md-only batch instructions (S601_S765_DOC_BUILD_INSTRUCTIONS.md, sections 1-8 standard) and the v2 Business View standard (00_PROMPTS\BUSINESS_VIEW_PROMPT.md); structure aligned to the completed S606/SST896 sibling set. |

## Appendix D: Program Call Matrix

| Caller | Callee | When | Parameters (summary) | Return used |
|---|---|---|---|---|
| SST107CL | SGM580 | start, before anything else | 'SCH', user id, 1 (min level), 0, user level(out), 'SST107', cancel code(out), structure school(out), special level(out) | &CANCOD = 'OK' required |
| SST107CL | MBRGET | after authorisation | member name(out) | member name |
| SST107CL | ADDMBR | after MBRGET | 'WRKLBL', member | -- |
| SST107CL | ADDMBR | after MBRGET | 'WRKFIL', member | -- |
| SST107CL | ADDLFMBR | after MBRGET | 'WRKLBLL1', 'WRKLBL', member | -- |
| SST107CL | SST107 | after overrides | user, default school, msg src, msg typ, msg dst, school, msg tx 1, msg tx 2, txt 2 h, cancel code(out) | CANCOD 'OK' -> deliver |
| SST107CL | SST895 | only on CANCOD = 'OK' | msg src, msg typ, school, msg dst, msg tx 1, msg tx 2 | (not inspected in source) |
| SST107CL | ZAPMBR | end (x3) | 'WRKLBLL1'/'WRKLBL'/'WRKFIL', member | -- |
| SST107 | DATE10 | init | 0, date out(DDMMYYYY) | system date |
| SST107 | DAT507 | init + date formats (4 sites) | date in, 'YMD'/'DMY' forms, date out | converted date |
| SST107 | SGM602 | Cmd 02 | INSTR# (school), class no(out) | XCLNUM |
| SST107 | SGM527 | class of another school | user, class school, status(out) | 'Y' required |
| SST107 | SST862 | contact auto-select fails / Cmd 03 | school, phone(out), name(out) | phone/name if <> blank |
| SST107 | SGM601 | Cmd 05 (screen 1) / Cmd 03 (screen 2) | class no | display only |
| SST107 | SST509 | per student, birth date <> 0 | birth date, system date, age(out) | age in years |
| SST107 | GETALP | class not found | numeric class, alpha out, 'L' | alpha class for error text |
| SST107 | TBLF04 | schedule found | 'SZDAYC', day, description(out), valid(out) | day description |
| SST107 | CHKMBL | per candidate phone (2 sites) | phone, error flag(out) | 'Y' = invalid |
