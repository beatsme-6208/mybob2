# Exam Payment Set Maintenance -- Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S462 -- Exam Payment Set Maintenance
> **Program:** SXM687 (main), SXM687CL (controller), SXM687FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM687_Exam_Payment_Set_Maintenance\
> **Document Standard:** Business View v2 -- menu name is the title; program IDs appear only in metadata

---

## Purpose of This Wiki

This wiki records the business rules proven from the staged source of the Exam Payment Set
Maintenance module (SXM687). Every rule cites its source lines. Where behaviour cannot be
proven from source, the rule states "Unable to determine from source code." No business
logic has been guessed.

The module maintains the **Exam Payment Set** master (physical file SGMSET): one record
per **exam grade + bundle exam grade** pair, carrying an applicant type, a payment option,
and a record status -- the payment terms attached to a grade when it is sold as part of a
bundle. The user searches an existing set (or adds a new one), views the set with
translated descriptions, and changes only the three value fields (applicant type, payment
option, status). Every add and change is written to the change log (CHGLOG) through the
CHG001 utility.

---

## 1. Access and Security

### BR-001: The Controller Performs an SGM580 Authority Check Before Launching the Program

SXM687CL retrieves the current user profile (RTVUSRPRF), then calls SGM580 with group
'SCH', the user name, MINLVL = 1, and PRGNM = 'SXM687'. If the cancel code (&CANCOD) is
not 'OK', the controller ends. When authorised, it calls SXM687 with NO parameters -- the
program takes the user identity from the job instead (see BR-002).

Source: SXM687CL.CLP lines 3-24 (SGM580 call lines 16-17; abort line 18; CALL SXM687 line
24 -- no PARM clause).

### BR-002: The Audit User Number Comes From the Menu User Profile Master (MENUPRF)

SXM687 reads the job's system user ID ( SDS positions 254-263), chains the Menu User
Profile Master (MENUPRF) on it, and takes MENUSR as the user number INUSR# (0 when the
chain fails). INUSR# is stamped on every created/updated record. MENUCTL is opened, chained
once (key 1), and closed at startup for screen text.

Source: SXM687.RPG lines 20-25 (SDS fields TERMID/USERID), lines 40-48 (MENUCTL chain,
MENUPRF chain -> INUSR#).

---

## 2. Search Screen (SCRN1 -- 'SXM687-1', "Exam Payment Set Maintenance-")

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

---

## 3. Record Display (GETREC)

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

---

## 4. Maintenance Screen (SCRN2 -- 'SXM687-2')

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

---

## 5. Data and Screen Support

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

## 6. Error Messages

The ERR table holds 13 messages (01-13): grade/bundle mandatory and validity (01-04),
applicant type (05/06), payment option (07/08), status (09/10), the usage warning (11),
duplicate (12), and not-exist (13). Messages display in the ERROR field (60 chars, red) of
each screen. Message 13's text ("does not exist") is raised when a record IS found on the
search screen -- transposed wording, flagged in BR-005.

Source: SXM687.RPG error table lines 713-726; DSPF SCRN1 line 55, SCRN2 line 157.

---

## 7. Known Gaps (Not Provable From Staged Source)

| Gap | Detail |
|---|---|
| SGMSET definition not staged | Payment set file layout inferred from RPG usage only (SGPTXN, SGPNUM, SGPONM, SGPTYP, SGPOPT, SGPSTS, SGPC*/SGPU* audit fields). Full record layout: Unable to determine from source code. |
| SXM688CL not staged | The Cmd05 print chain program is absent from staging; print behaviour: Unable to determine from source code. |
| SGMGRD / SGMGRDL1 definitions not staged | Grade master layout inferred from usage (SXMGNU, SXMGNM, SXMGDS). |
| MENUPRF definition not staged | Chained by system user ID to fetch MENUSR; full layout: Unable to determine from source code. |
| TBLF04 table contents | The values behind tables SXMTYP / SZTYPC / SZSTSF are not staged; the code meanings: Unable to determine from source code. |
| Transaction code 32 semantics | WGPTXN is a hard-coded constant 32; its business meaning: Unable to determine from source code. |
| DEV500 warning loop purpose | The GETREC not-found path raises warning 11 via DEV500 and loops on any key except '1'; the intended user flow: Unable to determine from source code. |
| Message 13 transposition | ERR 13 ("does not exist") is raised when the record IS found (search-screen Cmd07 path). Documented verbatim; latent defect, not corrected. |
| Commented-out code | None found -- all handlers in the staged source are active. |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial BR wiki for SXM687 from staged source |
| 2.0 | December 2026 | Business View v2 formatting (menu name as title) |

---

*End of SXM687 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM687CL.CLP, SXM687.RPG, SXM687FM.DSPF*
*Document standard: Business View v2 | December 2026*