# Examiner Invigilate Grade Maintenance -- Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S465 -- Examiner Invigilate Grade Maintenance
> **Program:** SXM545 (main), SXM545CL (controller), SXM545C2 (parameterized controller), SXM545FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\
> **Document Standard:** Business View v2 -- menu name is the title; program IDs appear only in metadata

---

## Purpose of This Wiki

This wiki records the business rules proven from the staged source of the Examiner
Invigilate Grade Maintenance module (SXM545). Every rule cites its source lines. Where
behaviour cannot be proven from source, the rule states "Unable to determine from source
code." No business logic has been guessed.

The module maintains the **Examiner Invigilate Grade** file (SXMIVG): one record per
examiner id + invigilate grade code + effective date, with an optional end date. It is
reached three ways: from the menu (blank start), from Examiner Master Maintenance Cmd04
(via SXM545C2 with grade number 999999), and directly after an examiner add (SXM540 calls
SXM545 with the new id and grade 0). Cmd06 offers a multi-grade mode: grade codes selected
in SXM548 are staged in a per-user work member of the generic work file WRKDPT, and one
Cmd07 then writes one SXMIVG record per selected grade.

**Source anomaly flagged up front (affects branch readings below):** many chain/READE
result indicators in this program are used with Nxx (not-found) conditioning where the
surrounding comments and business sense require the found branch (e.g. line 449
"N99 DO" under the comment "If rec was found, then"; line 735-736 duplicate check raising
"already exist" on the N99 branch). The pattern is systematic across the program. Each
rule below cites the literal indicator conditioning AND the evident intent per the source
comments; the polarity contradiction is flagged for verification against the live source
(see Technical Observations in the FS).

---

## 1. Access and Security

### BR-001: The Controllers Do No Authority Check -- They Set Up a Per-User Work Member

Neither SXM545CL nor SXM545C2 calls SGM580 (no auth in the CLPs). Both perform the same
work-file mechanism: MBRGET returns a unique member name (&MBR1); ADDMBR creates that
member on physical file WRKDPT; OVRDBF redirects WRKDPT to the new member; SXM545 is
called; then DLTOVR and ZAPMBR wipe the work member. SXM545CL is a PGM with NO PARM
clause -- it declares &EXMR=0 and &GRD=0 and calls SXM545 with those zeros (blank start,
BR-002). SXM545C2 is PGM PARM(&EXMR &GRD) and passes both through -- this is the
controller SXM540 Cmd04 uses (examiner id + grade number 999999). MBRGET, ADDMBR,
and ZAPMBR are library-UNKNOWN utilities: Not found per the dependency rule.

Source: SXM545CL.CLP lines 8-23 (no PARM clause line 8; DCL lines 10-12; mechanism lines
14-19; cleanup lines 21-22); SXM545C2.CLP lines 7-22 (PARM clause line 7; same mechanism).

### BR-002: Entry Branches Decide the Starting Mode From the Two Parameters

SXM545 receives PARM YXRNUM (examiner id, 8,0) and YXIGNU (grade number, 6,0) and branches:

1. **Called from another maintenance program** -- YXRNUM <> 0 AND <> 99999999 AND YXIGNU =
   0: the examiner id becomes the work id, both parameter fields are zeroed, the examiner
   record is chained and the teacher name resolved (the 22 Sep 2016 change "Get
   teacher#/Type if examiner#<>0"), indicator 51 is turned ON (add mode), and control goes
   to GETREC. This is the path SXM540 uses right after writing a new examiner record
   (SXM540 calls SXM545 directly with the new id and grade code 0 -- see S464 BR-020).
2. **Cmd04 path** -- YXRNUM <> 0 AND <> 99999999 AND YXIGNU = 999999: the examiner id
   becomes the work id (name resolved below), then the grade work fields are blanked and
   control falls through to the search screen. This is the SXM540 Cmd04 / SXM545C2 path
   (grade number 999999 constant; its deeper meaning: Unable to determine from source
   code).
3. **Blank start** -- YXRNUM = 99999999 OR 0: all work ids zeroed; the search screen opens
   empty. This is the menu path (SXM545CL passes 0,0).

Source: SXM545.RPG lines 90-111 (branch 1, 22096 marker on the chain), lines 113-119
(branch 2), lines 121-128 (branch 3), lines 130-147 (shared name resolution and blanking).

### BR-003: Startup -- Screen Date, System Date, Audit User, Screen Text

DAT508 returns the screen date with century (SCDATE); DAT507 converts DMY -> YMD into
WSYSD (system date used for audit stamps and the end-date rule of BR-013). The job's user
ID (SDS 254-263) chains MENUPRF; MENUSR becomes INUSR# (0 when the chain fails). MENUCTL
is opened, chained once (key 1), and closed for the screen header/footer text.

Source: SXM545.RPG lines 68-77 (DAT508/DAT507), lines 80-88 (MENUPRF/MENUCTL), lines
35-40 (SDS fields).

---

## 2. Search Screen (SCRN1 -- 'SXM545-1', "Examiner Invigilate Grade Maintenance")

### BR-004: The Record Key Is Examiner Id + Grade Number + Effective Date

KEYS1 (WXRNUM + WXIGNU + WXISDT) is the SXMIVG key used for every exact chain (search
validation, GETREC, delete, change update). The search screen shows: examiner id (input),
examiner name (output), invigilate grade code (WXMGNM, 8A input), grade description
(output), and effective date (VXISDT, entered DDMMYYYY, displayed DMY).

Source: SXM545.RPG lines 46-49 (KEYS1); DSPF SCRN1 lines 42-81 (fields).

### BR-005: Cmd02 -- Invigilate Rec Search (SXM546)

Cmd02 calls SXM546 (Examiner Invigilate Grade Enquiry -- staged folder) passing the current
examiner id, grade number, and start date as three return fields. A zero grade number
returns to SCRN1. Otherwise the returned examiner id / grade number / start date become
the work key; the grade master (SGMGRD) is chained on the grade number to load the grade
description and grade master number; the start date is converted YMD -> DMY (DAT507) for
display; then the exact SXMIVG record is chained on KEYS1 -- when absent, control goes to
GETREC, which raises the DEV500 warning (BR-012).

Source: SXM545.RPG lines 167-193 (Cmd02 handler).

### BR-006: Cmd03 -- Examiner Search (SXM543CL)

Cmd03 calls SXM543CL with the current examiner id as a return field; a zero return cancels;
otherwise the returned id is chained against SXMENR and the teacher name resolved
(STCMST type '1' via GTTNAM, SXMTCH otherwise via GTNNAM). SXM543CL is not staged: its
search behaviour: Unable to determine from source code. (SCRN2 Cmd03 calls the sibling
SXM543 instead -- also not staged.)

Source: SXM545.RPG lines 195-214 (SCRN1 Cmd03); lines 505-524 (SCRN2 Cmd03, CALL 'SXM543').

### BR-007: Cmd04 -- Exam Grade Search (SXM508)

Cmd04 calls SXM508 (Exam Grade Enquiry -- staged folder) with a blank grade-code field; a
blank return cancels. Otherwise the returned grade code becomes WXMGNM; the grade-master
logical SGMGRDL1 is chained on it to load the grade description (WXMGDS), the grade number
(WXIGNU), and the grade master number (WXMNUM).

Source: SXM545.RPG lines 216-227 (SCRN1 Cmd04); lines 526-537 (SCRN2 Cmd04, DO conditioned
on marker "KDN28" -- reads as Cmd04 with N28; DSPF shows CF04 conditioned on N28 51).

### BR-008: Cmd05 -- Print (SXM551CL)

Cmd05 calls SXM551CL (no parameters) and returns to SCRN1. SXM551CL is not staged; the
print layout: Unable to determine from source code.

Source: SXM545.RPG lines 229-233 (Cmd05 handler).

### BR-009: Cmd09 -- Add New Rec

Cmd09 turns ON indicator 51 (add mode), runs INTDTL (clears grade number, grade code,
description, effective and end dates), and jumps to GETREC. Unlike SXM540's Cmd09, this
path is coherent: GETREC chains the zeroed KEYS1, finds no record, and the DEV500 warning
loop of BR-012 is the intended "nothing to show yet" entry; any key other than '1' retries
the chain, key '1' returns to SCRN1. (The same DEV500 loop also guards the normal
found-record path -- see BR-012.) The Cmd09 handler comment reads "CMD 05" -- a
copy/paste artifact.

Source: SXM545.RPG lines 235-240 (Cmd09 handler; DO conditioned on marker "KI", comment
"CMD 05"), lines 873-881 (INTDTL).

### BR-010: Roll Keys Page Through the Invigilate Grade File

ROLLUP (indicator 88) reads the next SXMIVG record (READ; on end-of-file the three key
fields are zeroed, SETLL on KEYS1, and read again -- wraps to the beginning); ROLLDOWN
(indicator 89) uses READPS/SETGT with a high-values reset (wraps to the end). Each landed
record loads: examiner name (chain SXMENR, teacher name via GTTNAM/GTNNAM by type), grade
description + grade master number (chain SGMGRD on the grade number), and effective date
YMD -> DMY (DAT507). The screen redisplays SCRN1 with the loaded values.

Source: SXM545.RPG lines 242-279 (indicator 88), lines 281-317 (indicator 89).

### BR-011: Enter on SCRN1 Validates Id, Grade, and Effective Date, Then Requires the Record

On Enter the program validates, in order: (1) examiner id -- zero -> message 01 "Examiner
Id must be entered." (indicator 21); the SXMENR chain branch resolves the teacher name,
the other branch raises message 02 "Examiner Id is not valid." (indicator 21). (2) Exam
grade -- blank code -> message 03 (indicator 22); the SGMGRDL1 chain on the grade code
loads description/number/master-number, failure -> message 04 (indicator 22). (3) Effective
date -- zero -> message 06 (indicator 23); SGM525 DDMMYYYY format -> message 07 (indicator
23); DAT506 year-range -> indicator 23 (DAT506 writes the ERROR text itself); then
DMY -> YMD conversion into WXISDT. (4) The exact SXMIVG record must EXIST: when the chain
fails, message 09 "Examiner invigilate grade rec does not exist." (indicators 21 22 23)
blocks entry. A plain Enter that is not Cmd07 redisplays SCRN1; Cmd07 falls through to
GETREC. (Indicator conditioning of blocks 1, 2, and 4 follows the program-wide Nxx pattern
flagged in the preamble; message texts and indicators are quoted verbatim.)

Source: SXM545.RPG lines 320-346 (examiner id), lines 348-367 (grade), lines 369-404
(start date), lines 406-412 (record-exists check, message 09), lines 414-415 (NKG);
error table lines 928-941.

---

## 3. Record Display and Maintenance Screen (SCRN2 -- 'SXM545-2')

### BR-012: GETREC -- Missing Record Raises the DEV500 Warning (Message 05 Artifact)

GETREC clears the end-date and audit work fields, then chains SXMIVG on KEYS1 (indicators
9998). When the record is NOT found (indicator 98), the DEV500 warning popup runs with
PGNAM 'SXM545', FILNAM 'SXMIVG', and message 05 "Determine who is using event code before
pressing Cmd 05." -- note the message names "event code", a copy/paste artifact from
another module. Key '1' returns to SCRN1; any other key retries the chain (RETRY loop).
When found, execution falls through to the display block.

Source: SXM545.RPG lines 417-445 (GETREC/RETRY, DEV500 call lines 428-439); error table
line 933 (message 05).

### BR-013: Display Block -- Open End Date Means "Editable and Unbounded for the Delete Guard"

The display block (commented "If rec was found, then" -- see preamble on indicator
conditioning): when the record's end date (SXIEDT) is 0 OR >= the system date (WSYSD),
the work value QXIEDT is set to 99999999 and indicator 52 is turned ON. Indicator 52 makes
the end date field editable on SCRN2 (DSPATR PR conditioned N52N51) and enables Cmd07
(CF07 conditioned on 52 or 51). The block then chains SXMENR to resolve the teacher name
and type (GTTNAM/GTNNAM + GETTYP), converts the record end date YMD -> DMY (VXIEDT), and
loads the audit display: VXIUDT = DAT507(SXIUDT), WXIUID = SXIUID, WXIUIT = SCHNAM via a
SCHUSR chain (best effort). SCRN2 then formats. Business meaning of indicator 52 beyond
screen conditioning: Unable to determine from source code.

Source: SXM545.RPG lines 447-491 (display block; 09115C markers on lines 448, 452); DSPF
SCRN2 lines 88-89 (CF07 at 52/51), 177-185 (end date protection at N52N51).

### BR-014: SCRN2 Keys and Field Protection

Cmd01 returns to the search screen (also runs INTDTL + CLRFLE -- clearing the work
member, BR-023). Cmd07 (Accept) is offered only in add mode (51) or when indicator 52 is
on (BR-013). Cmd24 (Delete) is offered only in change mode (N51). Cmd03 (examiner search,
SXM543) is offered in add mode; Cmd04 (exam grade search) in add mode with N28; Cmd06
(Multi Invigilate grade) in add mode. Protection: examiner id protected in change mode
(N51 DSPATR(PR)); grade code protected in change mode or multi mode (N51 / AO 28);
effective date protected in change mode (N51); end date protected when neither 52 nor 51
(N52N51). Teacher number / type / type description / grade number are output-only.

Source: SXM545.RPG lines 492-503 (Cmd01), 505-524 (Cmd03), 526-537 (Cmd04), 539-556
(Cmd06), 558-596 (Cmd24); DSPF SCRN2 lines 87-93 (keys), 116-185 (protection).

### BR-015: Cmd06 -- Multi-Select Grade Codes Into the Work Member (Indicator 28)

Cmd06 calls SXM548 (multi-select grade code program -- NOT staged; behaviour: Unable to
determine from source code) passing a blank flag MEXGRD. When SXM548 returns 'Y': the
grade number is zeroed, the grade code/description cleared, indicator 28 turned ON
(write protect on the grade code), and WXMGDS takes the description DSC,1 (the multi-mode
header text). Otherwise: indicator 28 off, MEXGRD forced 'N', grade fields cleared. In
multi mode (28) the grade code, grade number, and effective/end dates are handled per
BR-017/BR-019: grade codes come from the WRKDPT work member instead of the screen.

Source: SXM545.RPG lines 539-556 (Cmd06 handler); DSPF SCRN2 line 143 (CF04 at N28 51),
line 186 (Cmd 06 label), lines 163-167 (grade code protect at 28).

### BR-016: Cmd24 -- Delete Is Blocked While an Invigilate Schedule Exists (091115 Change)

Delete (change mode): the program scans the schedule-detail header logical SXMSDHL1
(set-equal + read loop on KEYS2 = grade master number + effective date) for rows whose
schedule end date (SXSDTE) falls between the record's effective date (WXISDT) and
QXIEDT -- the 09 Nov 2015 change "if schedule exist not allow to delete" replaced the
original "less than the record end date" condition (old line 09115C*** marker, commented
out) -- AND whose examiner fields SXEEM1/SXEEM2/SXEEM3 include the record's examiner id.
For each such header row it reads the schedule-detail data file SXMSDD (on branch SXSBCH);
when a detail row's grade (SXDGRD) equals the record's grade number, indicator 70 is set
and the scan stops (the ENDSDH tag is commented out; the loop exits via the indicator).
Indicator 70 set: message 13 "Invigilate grade rec not allow to del.Schedule exist."
(indicators 21 22 23), back to SCRN2 -- delete blocked. Indicator 70 clear: the SXMIVG
record is chained on KEYS1 and deleted (DELE), indicator 70 reset, and control returns to
the search screen. No delete audit is written.

Source: SXM545.RPG lines 558-596 (Cmd24 handler; DO conditioned on marker "KYN51" -- reads
as change mode N51; 09115C markers lines 565-566, 584; commented ENDSDH tag line 583).

### BR-017: Add-Mode Validation -- Duplicate and Overlap Guards (Single and Multi)

In add mode (51) on Cmd07, validation runs in order: (1) examiner id -- zero -> message 01;
chain branch resolves name (note: the GETTYP call appears ONLY in the non-YMS branch --
source asymmetry, flagged); other branch -> message 02 (indicators 21). (2) Grade (single
mode only, N28) -- blank -> message 03; SGMGRDL1 chain failure -> message 04 (indicator
22). (3) Effective date -- zero -> message 06; SGM525 -> message 07; DAT506 range ->
indicator 23; convert to YMD (WXISDT). For ALL records: (4) end date -- when non-zero it
must pass SGM525 (message 08, indicator 24) and DAT506 (indicator 24) and convert (WXIEDT);
a non-zero end date earlier than the effective date -> message 10 "End date must be >=
effective date." (indicators 23 24). For NEW records only (51): (5) duplicate guard --
single mode: exact KEYS1 chain on SXMIVG raises message 11 "Examiner invigilate grade rec
already exist.Pls check." (indicators 21 22 23) per the found-branch reading of the Nxx
pattern; then a KEYS4 (examiner + grade) SETLL/READE scan flags message 12 "Examiner
invigilate grade rec clashes with other rec." (indicators 21 22 23) when an existing row's
start date (SXISDT, 0 treated as 99999999) OR end date (SXIEDT, 0 treated as 99999999)
falls within [WXISDT, WXIEDT/new end]. Multi mode (28): the same two guards run per WRKDPT
work row via KEYS3 (examiner + ASNUM + effective date) and KEYS5 (examiner + ASNUM) scans,
messages 11/12 with LEAVE on first clash. After any error, indicators 21/22/23 send
control back to SCRN2.

Source: SXM545.RPG lines 597-626 (id), 628-649 (grade, N28), 651-687 (start date),
690-727 (end date + end>=effective), 729-800 (duplicate + overlap guards; single block
734-762, multi block 765-799).

### BR-018: Change Mode Cmd07 Updates End Date and Audit Only

In change mode (51 off) on Cmd07: the record is re-chained on KEYS1; on the (found) chain,
the end date work value is moved into SXIEDT, the audit is restamped (SXIUDT = WSYSD,
SXIUTI = TIME, SXIUID = INUSR#), and the record is updated (UPDAT RSXMIVG); control then
returns to the search screen (START) regardless of the chain result. The key fields
(examiner id, grade number, effective date) are never changed.

Source: SXM545.RPG lines 806-818 (N51 change block).

### BR-019: Add Cmd07 Writes One Record -- Single Grade, or One Per Work-Member Row

In add mode (51) on Cmd07 after validation: the record buffer is filled (SXIRNM = examiner
id, SXISDT = effective date YMD, SXIEDT = end date YMD, created audit SXICDT/SXICTI/SXICID
= WSYSD/TIME/INUSR#, updated audit SXIUDT/SXIUTI/SXIUID likewise). Single mode (N28):
SXIGNU = WXIGNU and the record is written (WRIT RSXMIVG). Multi mode (28): every WRKDPT
row is read from the beginning and one record is written per row with SXIGNU = ASNUM (the
work row's grade number). After the write(s): INTDTL + CLRFLE clear the screen and the
work member, indicator 28 is turned off, the examiner id/number/name/type are zeroed, and
the program STAYS on SCRN2 (cleared) for the next add -- it does not return to the search
screen.

Source: SXM545.RPG lines 820-852 (add block; multi loop lines 834-842; clear/stay lines
843-851).

### BR-020: No Change Log Is Written

SXM545 calls no change-log utility (no CHG001) -- no log subroutine exists in the source,
and deletes are not logged. The only audit is the record's own created/updated fields.
The reason: Unable to determine from source code.

Source: SXM545.RPG (absence of CHG001/log calls); delete path lines 590-595 (no log).

---

## 4. Data and Screen Support

### BR-021: Teacher Resolution Mirrors Examiner Master Maintenance

Type '1' = YMS student-teacher: chain STCMST on the teacher number, GTTNAM assembles the
name via ARR004 (STFNAM/STLNAM/STONAM -> NAME1, 44 chars -> WXRNAM). Type '0' = non-YMS
teacher: chain SXMTCH, GTNNAM (SXFNAM/SXLNAM/SXONAM). GETTYP translates the type through
TBLF04 table 'SXETTY' into WXETYT. Name resolution repeats at startup, search validation,
GETREC, roll keys, and add validation (the same DO pattern five times).

Source: SXM545.RPG subroutines GTTNAM lines 860-869, GTNNAM lines 885-894, GETTYP lines
909-924; resolution blocks lines 97-108, 131-144, 203-213, 258-267, 296-305, 328-339,
455-467, 607-619.

### BR-022: The Exam Grade Master (SGMGRD via Logical SGMGRDL1) Drives Grade Codes

The grade code (WXMGNM, 8 chars) is chained against the grade-master logical SGMGRDL1
(record rename GRDL1 of SGMGRD) to load: grade description (SXMGDS -> WXMGDS), grade
number (SXMGNU -> WXIGNU), and grade master number (SXMNUM -> WXMNUM). The grade master
number WXMNUM is itself part of KEYS2 (schedule scan) and of the grade display. Grade
code validity (message 04) is therefore "code not in the exam grade master".

Source: SXM545.RPG F-specs lines 22-24 (SGMGRD + SGMGRDL1 rename), lines 223-226,
356-361, 533-536, 637-642; KEYS2 lines 51-53.

### BR-023: WRKDPT -- A Generic Work File Repurposed as the Multi-Grade Basket

WRKDPT (staged as _SUBPROGRAMS\WRKDPT.pf) is physically a vendor/department work file
("Vendor/Dept/Sub Dept as Key", fields ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR, REF
INVMST). SXM545 uses ONLY its ASNUM field as the list of grade numbers chosen in Cmd06
(SXM548); the CLP isolates each run in a freshly created, per-user member (MBRGET/ADDMBR/
OVRDBF ... ZAPMBR). CLRFLE deletes every WRKDPT row from *LOVAL (used after an add and on
SCRN2 Cmd01). Note: the staged layout shows no explicit grade-code field; the program
reads only ASNUM -- the mapping SXM548 performs: Unable to determine from source code
(SXM548 not staged).

Source: SXM545.RPG lines 29 (F-spec WRKDPT UF K), 55-58 (KEYS3), 64-66 (KEYS5), 766-797
(multi validation), 834-842 (multi write), 898-905 (CLRFLE); _SUBPROGRAMS\WRKDPT.pf
(full 8-line layout); SXM545CL.CLP lines 14-22.

---

## 5. Error Messages

The ERR table holds 13 messages: 01 examiner id mandatory, 02 examiner id not valid, 03
grade mandatory, 04 grade not valid, 05 usage warning (names "event code" -- copy/paste
artifact), 06 effective date not valid, 07 effective date DDMMYYYY format, 08 end date
DDMMYYYY format, 09 record does not exist, 10 end date >= effective date, 11 record
already exist, 12 record clashes with other rec, 13 delete blocked -- schedule exists.
Indicators: 21 examiner id, 22 grade, 23 effective date, 24 end date. Messages display in
the ERROR field (60 chars) of each screen.

Source: SXM545.RPG error table lines 926-941; DSPF SCRN1 line 47, SCRN2 line 122.

---

## 6. Known Gaps (Not Provable From Staged Source)

| Gap | Detail |
|---|---|
| Indicator polarity anomaly | Systematic Nxx (not-found) conditioning on chain/READE result indicators where comments and business sense require the found branch (e.g. line 449 "N99 DO" under "If rec was found, then"; lines 735-736 duplicate check). Rules above cite the literal conditioning AND the comment-intent; verification against live source required. |
| SGMGRD / SGMGRDL1 definitions not staged | Exam grade master layout inferred from usage (SXMGNU, SXMNUM, SXMGDS). |
| SXMSDHL1 / SXMSDD definitions not staged | Schedule header-logical (SXSDTE, SXEEM1/2/3, branch SXSBCH) and schedule detail (SXDGRD) layouts inferred from the delete-guard usage. |
| SXM543CL / SXM543 not staged | Examiner search programs (SCRN1/SCRN2 Cmd03); behaviour: Unable to determine from source code. |
| SXM551CL not staged | Cmd05 print program; layout: Unable to determine from source code. |
| SXM548 not staged | Cmd06 multi-select program; how it fills WRKDPT (only ASNUM is read): Unable to determine from source code. |
| Grade number 999999 | SXM540 Cmd04 passes 999999 as the grade parameter; deeper meaning: Unable to determine from source code. Entry 99999999 as examiner id: same. |
| Indicator 52 semantics | Set when the record end date is 0 or >= system date; drives end-date editability and Cmd07 availability; business meaning beyond screen conditioning: Unable to determine from source code. |
| DO conditioning markers | "KI" (Cmd09, comment reads "CMD 05"), "KDN28" (Cmd04), "KYN51" (Cmd24) -- sequence/conditioning artifacts noted verbatim. |
| GETTYP asymmetry | In the add-validation name-resolution block, GETTYP runs only in the non-YMS (type '0') branch (line 617); the YMS branch lacks it. |
| Commented-out code | Line 566 (old delete-guard condition "SXSDTE ANDLESXIEDT", 09115C*** marker); line 583 (ENDSDH tag); line 448/452 QXIEDT init/setting carries 09115C markers. Noted per Fixed-Format rules, not ignored. |
| No change log / delete audit | No CHG001 calls; deletes leave no trace beyond the missing record. |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial BR wiki for SXM545 from staged source |
| 2.0 | December 2026 | Business View v2 formatting (menu name as title) |

Source change history (from program header): 18 Feb 2011 TeeCH -- SXMTCH address fields
30 -> 40 chars; 09 Nov 2015 TAYLH -- delete blocked while an invigilate schedule exists;
22 Sep 2016 TAYLH -- get teacher#/type when examiner# <> 0. Commented-out blocks noted in
section 6.

---

*End of SXM545 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM545CL.CLP, SXM545C2.CLP, SXM545.RPG, SXM545FM.DSPF, _SUBPROGRAMS\WRKDPT.pf*
*Document standard: Business View v2 | December 2026*