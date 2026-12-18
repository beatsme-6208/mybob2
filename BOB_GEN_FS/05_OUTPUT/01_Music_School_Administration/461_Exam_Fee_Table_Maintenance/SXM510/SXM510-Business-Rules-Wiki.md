# Exam Fee Table Maintenance -- Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S461 -- Exam Fee Table Maintenance
> **Program:** SXM510 (main), SXM510CL (controller), SXM510FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM510_Exam_Fee_Table_Maintenance\
> **Document Standard:** Business View v2 -- menu name is the title; program IDs appear only in metadata

---

## Purpose of This Wiki

This wiki records the business rules proven from the staged source of the Exam Fee Table
Maintenance module (SXM510). Every rule cites its source lines. Where behaviour cannot be
proven from source, the rule states "Unable to determine from source code." No business
logic has been guessed.

The module maintains the **Examination Fee Table** (physical file SGMEXF): one fee record
per exam grade per fee start date. Each record carries a fee start date, optional fee end
date, a three-part fee breakdown (exam fee, facility fee, miscellaneous fee), a GST
treatment flag (Y = fee inclusive of GST, N = fee exclusive of GST, A = no GST) with a
computed GST amount and total exam amount, an optional exam period (YYYYMM), and a full
created/updated audit trail. The user searches by exam grade code (or by exam fee via the
SXM516 search), opens the record in a maintenance screen, and can add, copy, update, or
delete fee records.

---

## 1. Access and Security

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

---

## 2. Search Screen (SCRN1 -- 'SXM510-1', "Maintain Examination Fee Table-")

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

---

## 3. Maintenance Screen (SCRN2 -- 'SXM510-2')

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

---

## 4. End Date, Uniqueness, and Clash Validation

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

---

## 5. Write Operations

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

---

## 6. Data and Screen Support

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

## 7. Error Messages

The ERR table holds 23 messages (01-23), shown in the ERROR field (60 chars, red) of each
screen. Messages 15/16 ("Valid Record" / "Invalid Record") and 17 ("Record Status must be
'A'ctive or 'I'nactive !") belong to the removed record-status feature and are referenced
only by commented-out code. Message 11 ("Examiner Amt must not be > Exam Fee Amt !")
belongs to the removed examiner amount. Messages 15-23 were extended/added by the 2016
changes (period, clash, GST-inclusive).

Source: SXM510.RPG error table lines 1095-1120; DSPF SCRN1 line 52, SCRN2 line 111.

---

## 8. Known Gaps (Not Provable From Staged Source)

| Gap | Detail |
|---|---|
| SXM516 not staged | The fee search popup called by Cmd03 is not in staging; its search criteria and returned values beyond the call interface (grade number, fee start date): Unable to determine from source code. |
| SGMEXF / SGMEXE / SGMGRD definitions not staged | Fee table, exam master, and exam grade master file layouts are inferred from RPG usage only (field names SXEEDT, SXENDT, SXEEXM, SXEFAC, SXEMIS, SXEEXR, SXEGST, SXESTS, SXEEPR, SXEC*/SXE* audit fields; SXMGNU, SXMGDS, SXMNUM, SXMGDS; SXAPRF, SXAGST). Full record layouts: Unable to determine from source code. |
| INVDAT definition not staged | Used only for the current date/century in RTRGST (DATCUR/DATCEN, chain key 1); full layout: Unable to determine from source code. |
| GETGST internals | GETGST.rpg is staged; the rate table contents and IVALID semantics beyond the call interface: Unable to determine from source code. |
| Message-number quirks | On the SCRN1 Cmd07 path, an invalid start date raises message 07 and an existing record raises message 03 -- both look like copy/paste slips (the maintenance path uses 04 and 07 correctly). Documented verbatim; flagged as latent defects. |
| SCRN2 title | SCRN2's header text reads "Maintain Examination Grade Master" (copy from the grade maintenance screen family); the module's real title is on SCRN1. Cosmetic, documented as-is. |
| ERR 22 enforcement | Message 22 ("Fee Start Date must be >= Current Date") exists and is raised by the exam-period-vs-start-month check (line 547); a standalone start-date >= system-date check on add appears only inside commented code. Proven enforcement: messages 02, 04, 23 (period path). |
| Commented-out code | Examiner amount (EXMAMT/ERR 11/indicator 27), record status (RECSTS/RECDSC/ERR 15/16/17/indicator 29), and one duplicate GST-inclusive computation block (lines 649-655) are commented out (18016C***/25026C***/24070C marks) -- noted per Fixed-Format rules, not ignored. |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial BR wiki for SXM510 from staged source |
| 2.0 | December 2026 | Business View v2 formatting (menu name as title) |

---

*End of SXM510 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM510CL.CLP, SXM510.RPG, SXM510FM.DSPF*
*Document standard: Business View v2 | December 2026*