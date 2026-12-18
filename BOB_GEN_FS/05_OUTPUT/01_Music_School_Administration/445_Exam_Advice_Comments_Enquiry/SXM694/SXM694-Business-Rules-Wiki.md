# Exam Advice Comments Enquiry -- Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S445 -- Exam Advice Comments Enquiry
> **Program:** SXM694 (main), SXM694CL (controller), SXM694FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\
> **Document Standard:** Business View v2 -- menu name is the title; program IDs appear only in metadata

---

## Purpose of This Wiki

This wiki records the business rules proven from the staged source of the Exam Advice
Comments Enquiry module (SXM694). Every rule cites its source lines. Where behaviour
cannot be proven from source, the rule states "Unable to determine from source code."
No business logic has been guessed.

The module is a search/browse/enquiry popup over the **Exam Advice Comment master**
(SXMCMM): for an exam code and a starting comment number, it lists the comment records
(comment number, group 1, group 2, description, status), lets the user open a full
detail popup per row (key 'I'), and returns the selected comment's identity (exam
number, comment number, group 1, group 2) to a calling program (key 'X').

---

## 1. Access and Security

### BR-001: The Controller Performs No Authentication Check

SXM694CL contains no security call. It declares two numeric variables (&QXCEX# and
&QXCMM#, both DEC 6, VALUE 0) and calls SXM694 directly with them. Protection depends
entirely on the calling menu's controls and IBM i object authority.

Source: SXM694CL.CLP lines 7-13.

### BR-002: The Menu Path Enters With an Empty Search

The controller passes exam number 0 and comment number 0. Because the exam NUMBER
parameter is 0, the program skips the exam-master chain at startup and opens the screen
with a blank exam code, blank exam name, and the status filter pre-set to 'A' (Active
records only).

Source: SXM694CL.CLP lines 9-13; SXM694.RPG lines 38-48.

---

## 2. Caller-Driven Entry (Selection Callers)

### BR-003: A Non-Zero Exam Number Parameter Pre-Fills the Search

When the program is called with a non-zero exam number (QXCEX# <> 0), it chains the
exam master (SGMEXM) by that number; when found, the exam name and exam code are
resolved onto the screen, indicator 23 is set (added 2022-03-21 for "cursor position at
comment#"), and the listing is loaded immediately (NEWOPT). When the number does not
resolve to an exam record, the screen simply opens without pre-fill.

Source: SXM694.RPG lines 42-48 (modification note line 8: "210321 TAYLH Cursor position
at comment#").

### BR-004: The Controller Passes Only Two of the Four Declared Parameters

SXM694's parameter list declares four parameters (exam number, comment number, group 1,
group 2 -- the two group parameters were added on 100222 per the modification notes).
SXM694CL (written 04/01/2022) passes only the first two. The group parameters are
output-only in this program (written only on a successful 'X' selection), so the menu
path is unaffected; the mismatch is flagged as a latent interface defect.

Source: SXM694.RPG lines 24-28 vs SXM694CL.CLP line 13; modification notes lines 7, 27-28.

---

## 3. Search Fields and Validation

### BR-005: The Exam Code Is Mandatory and Must Exist

On every Enter, the exam code (XXMSNM, 8 chars) must be non-blank -- otherwise message
01 "Exam code must be entered." (indicator 21). When present, it is chained on the exam
master logical (SGMEXML1): when found, the exam name is displayed beside the field;
when not found, the name is blanked and message 02 "Exam code is not valid."
(indicator 21) is shown. Validation failure returns to the screen.

Source: SXM694.RPG lines 59-73; error table lines 281-282.

### BR-006: The Status Filter Accepts Only A, I, or Blank

The "Sel All/Active/Inactive rec" filter (XXCSTS) defaults to 'A'. Valid values are
'A' (Active records), 'I' (Inactive records), or blank (all records). Any other value
raises message 03 "Status must be A, I or Blank." (indicator 22) and returns to the
screen.

Source: SXM694.RPG lines 75-82, line 39 (default 'A'); DSPF help text "(A-Active rec,
I-Inactive rec, Blank-All)"; error table line 283.

### BR-007: A Changed Search Reloads From the New Position

When any screen field changed (indicator 02), the program re-runs NEWOPT: it resolves
the exam code to the exam number, positions the comment master at (exam number, start
comment number), and reloads. The start comment number (XXCMM#, 6-digit) is the
positioning point -- the listing starts at that comment number and reads forward.

Source: SXM694.RPG lines 89-92, subroutine NEWOPT lines 129-150.

---

## 4. The Listing

### BR-008: The Listing Is the Exam's Advice Comments From the Start Number

The listing reads the Exam Advice Comment master (SXMCMM) in key order: positioned at
(exam number, start comment number) with SETLL, then read forward with READE until no
more records remain. Each record is kept only when it passes the status filter (filter
blank = keep all; otherwise the record's status must equal the filter value). The load
runs to end of file in one pass -- there is no page-cap loop in the code.

Source: SXM694.RPG subroutine LDSFLE lines 154-181 (status skip lines 161-164; READE
lines 158, 177).

### BR-009: Each Row Shows the Comment Number, Both Groups, Description, and Status

Subfile row fields: comment number (YXCMM#, pink, zero-suppressed), group 1 (YXCGP1,
yellow), group 2 (YXCGP2, blue), comment description (YXCDSC, 53 chars), status
(YXCSTS, red). The exam number is carried hidden (YXCEX#). The code meanings of the
group codes and of status A/I: Unable to determine from source code (the SXMCMM file
definition and the translation tables are not staged).

Source: SXM694.RPG lines 166-175; SXM694FM.DSPF SCRN2 lines 11-22.

### BR-010: The Subfile Holds 13 Rows and Displays 12 Per Page

The subfile is sized SFLSIZ 13 with SFLPAG 12. The help text says "Roll Keys to Page",
but the program contains no roll-up handler (no test of indicator 03 in the main loop),
so paging beyond the loaded window is not implemented in code. Behaviour when more than
13 matching records are read (subfile capacity exceeded): Unable to determine from
source code.

Source: SXM694FM.DSPF lines 27-28 (SFLSIZ/SFLPAG), line 98 ('Roll Keys to Page');
SXM694.RPG main loop lines 57-120 (no indicator-03 test); LDSFLE lines 154-181.

---

## 5. Selection and Detail Popup

### BR-011: Key 'X' Returns the Comment Identity and Ends

On Enter with no changes, all loaded subfile rows are scanned (READC). The FIRST row
marked 'X' returns four values to the caller -- exam number, comment number, group 1,
and group 2 (the two group values were added to the return set on 100222) -- and ends
the program. Later 'X' marks are never reached. Values other than 'X' and 'I' are left
as-is on the row (no clearing is coded).

Source: SXM694.RPG lines 97-120 (return lines 105-110; modification notes lines 7,
108-109).

### BR-012: Key 'I' Opens the Comment Detail Popup

A row marked 'I' is a detail request, not a selection: the mark is cleared on the row
(UPDAT) and the DSPDTL subroutine opens the SCRN4 popup for that comment. The popup
re-displays until Cmd01 (Return), then control goes back to the listing (the scan
continues with the next row; after the scan the listing redisplays).

Source: SXM694.RPG lines 112-116, subroutine DSPDTL lines 185-278 (popup loop lines
270-276); DSPF SCRN3 help "I-Enquiry Details".

### BR-013: The Detail Popup Shows the Full Comment With Resolved Texts

SCRN4 ("SXM694-2", title "Exam Advice Comments Enquiry -") shows: exam code/name
(resolved by chaining SGMEXM on the row's exam number), comment number, group 1 and its
description, group 2 and its description, the 180-char comment description, status and
its description, plus created and updated date/time/by. Group descriptions and the
status description are resolved through the translation program TBLF04 (table names
'SXCGP1', 'SXCGP2', 'SZSTSF'); a missing translation leaves the description blank.
Created/updated dates are converted YMD -> DMY with DAT507; the created/updated user
names are resolved by chaining the School User Master (SCHUSR) on the 5-digit user
number (missing user leaves the name blank). The detail chain uses the FOUR-field key
(exam number, comment number, group 1, group 2) -- per the 100222 modification, both
groups are part of the comment master key.

Source: SXM694.RPG subroutine DSPDTL lines 185-278 (TBLF04 calls lines 207-246; DAT507
lines 248-252, 259-263; SCHUSR chains lines 256-257, 267-268); modification notes
lines 7, 190-191.

---

## 6. Data and Screen Support

### BR-014: The Screen Date Comes From DAT508 With Century

At startup the program calls DAT508, which returns the screen date WITH century into
the 8-digit numeric field SCDATE displayed on both screens. (This module uses DAT508,
not the DATE10/DAT507 pair used by sibling enquiry screens.)

Source: SXM694.RPG lines 34-36; DSPF SCRN1 lines 44-48, SCRN4 lines 114-118.

### BR-015: System Control Supplies the Header and Footer

MENUCTL is opened, chained once (key 1 -- the codebase-wide pattern `1 CHAIN MENUCTL`),
and closed at startup. The centred system name (CTLCTR) and screen footer (CTLSCR)
reference MENUCTL fields on the listing screen. Note: the SCRN4 popup's header field is
a plain output field that the program never sets, so the popup header shows blank
(cosmetic).

Source: SXM694.RPG lines 30-32; DSPF SCRN1 line 41, SCRN3 line 92, SCRN4 line 112.

### BR-016: Three Error Messages, Shown in the Listing Screen's Error Field

The ERR table holds exactly three 60-character messages (01 "Exam code must be
entered.", 02 "Exam code is not valid.", 03 "Status must be A, I or Blank."). Messages
display in the ERROR field (SCRN3 overlay, row 22, red). Indicators 21 (exam-code
errors) and 22 (status error) also drive field highlighting on the search fields;
indicator 23 is the caller-entry cursor aid. Errors clear on the next screen write.

Source: SXM694.RPG lines 19, 53-54, 60-82; DSPF SCRN3 line 102.

### BR-017: No Write Operations Anywhere

Every database file (MENUCTL, SGMEXM, SGMEXML1, SXMCMM, SCHUSR) is opened input-only
(IF). The module never writes, updates, or deletes a database record; the only subfile
update is clearing an 'I' mark on the display record.

Source: SXM694.RPG F-spec lines 10-17; UPDAT at line 114 (subfile record only).

---

## 7. Known Gaps (Not Provable From Staged Source)

| Gap | Detail |
|---|---|
| SXMCMM definition not staged | Key field names, record layout, and the meanings of group codes and status values A/I: Unable to determine from source code. |
| SGMEXM / SGMEXML1 definitions not staged | Exam master layouts inferred from field usage only (SXMNAM name, SXMSNM code, exam number field staged as SXMNUM/SXCEX#). |
| TBLF04 table contents not staged | The meanings of table names SXCGP1 / SXCGP2 / SZSTSF and their translation values: Unable to determine from source code. |
| Calling programs out of scope | Which programs call SXM694 with a non-zero exam number / group parameters, and how they consume the returned values. |
| READE comparison with partial key | The listing key list uses 2 of the (apparent) 4 key fields; the exact record-comparison semantics at runtime are not determinable from source alone. |
| Subfile overflow behaviour | LDSFLE reads to end of file with no page cap against a 13-row subfile; behaviour beyond capacity is not determinable from source. |
| Commented-out code | None found -- all handlers in the staged source are active. |
| Garbled sequence-area markers | Several lines carry stray characters in the sequence/leading area (e.g. lines 1-3, 27-28, 34, 46, 50, 122, 126, 134, 156, 190-191, 270); in OPM fixed-format these are ignored (a line is a comment only when column 7 holds a star or dash). The Cmd01 test factor appears garbled ("KA") but CF01 is declared on the DSPF and the RPG comment reads "Cmd 01 = Return". |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial BR wiki for SXM694 from staged source |
| 2.0 | December 2026 | Business View v2 formatting (menu name as title) |

---

*End of SXM694 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM694CL.CLP, SXM694.RPG, SXM694FM.DSPF plus staged reference layouts MENUCTL.pf and SCHUSR.pf*
*Document standard: Business View v2 | December 2026*