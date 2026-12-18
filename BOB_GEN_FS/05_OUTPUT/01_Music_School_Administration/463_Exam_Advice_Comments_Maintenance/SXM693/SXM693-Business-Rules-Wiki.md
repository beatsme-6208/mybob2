# Exam Advice Comments Maintenance -- Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S463 -- Exam Advice Comments Maintenance
> **Program:** SXM693 (main), SXM693FM (display file) -- NO CLP wrapper
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM693_Exam_Advice_Comments_Maintenance\
> **Document Standard:** Business View v2 -- menu name is the title; program IDs appear only in metadata

---

## Purpose of This Wiki

This wiki records the business rules proven from the staged source of the Exam Advice
Comments Maintenance module (SXM693). Every rule cites its source lines. Where behaviour
cannot be proven from source, the rule states "Unable to determine from source code." No
business logic has been guessed.

The module maintains the **Exam Comments** master (physical file SXMCMM): the advice
comments attached to an exam code, keyed by exam number + comment number + comment group 1
+ comment group 2. The user searches an existing comment (via SXM694 or direct entry),
views it with translated group/status descriptions, adds a new comment, or changes the
description and status of an existing one. Unlike its sibling modules, this program writes
NO change-log entries -- the only audit is the record's own created/updated/validation
fields.

**No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority.**

---

## 1. Access and Security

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

---

## 2. Search Screen (SCRN1 -- 'SXM693-1', "Exam Comments Maintenance -")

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

---

## 3. Record Display (GETREC)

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

---

## 4. Maintenance Screen (SCRN2 -- 'SXM693-2')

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

---

## 5. Data and Screen Support

### BR-018: Translation Tables Are Resolved at Display and Validation Time

Descriptions for group 1 / group 2 / status come from TBLF04 (tables SXCGP1 / SXCGP2 /
SZSTSF) -- at display time (GETREC) and at validation time (the description is refreshed
on every successful Enter). The '?' help keys use TBLF03 to fetch the first value of the
same tables. The DSPF carries REF(*LIBL/TBLBYR) -- a reference to the TBLBYR object; its
role beyond the reference: Unable to determine from source code.

Source: SXM693.RPG lines 260-297, 380-413, 424-457, 482-513; DSPF line 6.

---

## 6. Error Messages

The ERR table holds 13 messages (01-13): exam code mandatory/validity (01/02), comment
number mandatory (03), record existence (04), group 1 (05/06), group 2 (07/08), status
(09/10), the usage warning (11), duplicate (12), description mandatory (13). Messages
display in the ERROR field (60 chars, red) of each screen. Indicators: 21 exam code, 22
comment number, 23 group 1, 24 group 2, 25 description, 26 status; 21+22 together for the
record-existence errors (04, 12).

Source: SXM693.RPG error table lines 602-615; DSPF SCRN1 line 53, SCRN2 line 177.

---

## 7. Known Gaps (Not Provable From Staged Source)

| Gap | Detail |
|---|---|
| SXMCMM definition not staged | Comment file layout inferred from RPG usage only (SXCEX#, SXCMM#, SXCGP1, SXCGP2, SXCDSC, SXCSTS, SXCC*/SXCUD*/SXCV* audit fields). Full record layout: Unable to determine from source code. |
| SXM505 not staged | The Cmd02 exam code search program is absent from staging (no folder, no sub-program); its screen behaviour: Unable to determine from source code. |
| SXM688CL not staged | The Cmd05 print program is absent; note the PRINT banner says "Print Exam Payment Set" and the callee matches the payment set module's print -- copy/paste reuse. Print behaviour: Unable to determine from source code. |
| SGMEXM / SGMEXML1 definitions not staged | Exam master layout inferred from usage (SXCEX#, SXMSNM, SXMNAM, SXMNUM). |
| MENUPRF definition not staged | Chained by system user ID to fetch MENUSR; full layout: Unable to determine from source code. |
| TBLF04 table contents | The values behind tables SXCGP1 / SXCGP2 / SZSTSF are not staged; the code meanings (including status 'I'): Unable to determine from source code. |
| Cmd04 advertised, not programmed | SCRN1 footer shows "Cmd 04 = Srch Exam Comments" but no CF04 key and no RPG handler; latent defect, documented verbatim. |
| Group-2 blank branch clears WXCG1T | Line 418 clears the GROUP 1 description field when group 2 is blank -- copy/paste artifact; latent defect, documented verbatim. |
| No change log | No CHG001/WRTLOG anywhere; audit limited to record fields. |
| Validation stamp on status 'I' | SXCVDT/SXCVTI/SXCVID are stamped only when status = 'I'; the business meaning of 'I' and the validation fields' purpose: Unable to determine from source code. |
| Commented-out code | INITS2 lines 587 and 589: the WXCGP1/WXCGP2 clearing instructions are commented out (10022C*** marker); the Cmd09 handler clears those fields explicitly instead. Noted in Modification History terms, not ignored. |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial BR wiki for SXM693 from staged source |
| 2.0 | December 2026 | Business View v2 formatting (menu name as title) |

Source change history (from program header): 100222 (2022-02-22) TAYLH -- "Add Group1 &
Group2 as part of key". Commented-out instructions in INITS2 (lines 587, 589) noted above.

---

*End of SXM693 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM693.RPG, SXM693FM.DSPF (no CLP staged)*
*Document standard: Business View v2 | December 2026*