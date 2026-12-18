# Exam Fee Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam Fee
Enquiry module (SXM517) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is an enquiry screen over the Examination Fee records. For an exam grade code
(the listing's starting point) and an exam grade status filter (A = Active, I = Inactive,
blank = All), it lists every examination fee record from the positioning point to the end
of the file, showing the grade, description, fee start date, fee end date, the total fee
(inclusive of GST according to the fee record's GST flag), and the fee record status. The
fee total is computed from the four fee components on the fee record, with GST added for
fee records flagged as exclusive, passed through for GST-inclusive records, and not
adjusted for records flagged as no-GST (external-body collections such as ABRSM).

**DDS screen references:** SCRN1 (control record with the grade code and status filter
fields), SCRN2 (subfile detail rows), SCRN3 (overlay: error line, footer, command-key
labels) -- confirmed from local read of
01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517FM.DSPF.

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

The Exam Fee Enquiry module ("Examination Fee Enquiry" on screen) lets an authorised user
review the examination fee table. The user enters an Exam Grade Code (optional -- blank
starts at the beginning of the grade master) and an Exam Grade Status filter, then the
module lists the fee records.

Subfile columns (14 rows per page): Grade code, Description, Fee Start Date, Fee End
Date, Fee (with the GST treatment per the record's GST flag), and Status. The grade code
field doubles as a lookup: when a code is entered, the numeric grade number it resolves
to is displayed beside it.

The GST rate is fetched once at startup from the shared GST program GETGST, using the
company alpha value from the Options file (OPTIONS, key 7503) and the current date and
century from the Invoice Date Control file (INVDAT, key 1). The rate is stored as a
percentage divided by 100.

This is a pure enquiry: there is no selection column, no update function, and no delete.
Cmd01 (Return) exits. Changing a field and pressing Enter reloads the listing from the
new starting point; Roll-Up pages forward.

| Property | Value |
|---|---|
| Module Name | Exam Fee Enquiry |
| Primary Program | SXM517 |
| Controller | SXM517CL |
| Screen File | SXM517FM (record formats SCRN1, SCRN2, SCRN3) |
| Primary Database Files | SGMGRDL1 (Examination Grade Master), SGMEXF (Examination Fee records) |
| Related Files | OPTIONS (system options), INVDAT (date control), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs the
School User security check (SGM580, program type 'SCH', minimum access level 1, program
name 'SXM517') before launching the screen program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Fee Enquiry |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM517') |
| 5 | If authorised, the Examination Fee Enquiry screen (SCRN1/SCRN2) opens with the status filter defaulted to 'A' (Active) |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM517-User-Stories.md.

- **US-001:** Secure access to the fee enquiry
- **US-002:** List examination fee records for a grade and status
- **US-003:** Read the GST-inclusive fee total
- **US-004:** Filter by grade status (Active / Inactive / All)
- **US-005:** Page through the fee listing and exit

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM517CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM517') before launching SXM517. If the
check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the fee enquiry screen opens; the controller passes the resolved internal user
  number to the program.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SXM517CL.CLP lines 12-23 (RTVUSRPRF, CALL SGM580 PARM 'SCH' &ASUSR &MINLVL
&INNBR &USRLVL &PRGNM='SXM517' &CANCOD ..., IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: The Internal User Number Is Passed but Not Used

**Rule:** The controller resolves the internal user number (INNBR) via SGM580 and passes
it to SXM517, but the program never uses it: there is no per-user or per-school filtering
anywhere in the listing. Any authorised user sees the whole fee table.

Source: SXM517CL.CLP line 29 (CALL PGM(SXM517) PARM(&INNBR)); SXM517.RPG line 48 (PARM
INNBR 50) with no further reference to INNBR in the program.

---

### BR-003: GST Rate Is Fetched Once at Startup

**Rule:** At startup the module fetches the current GST rate from the shared GST program
GETGST. The inputs are: the company alpha value from the Options file (OPTIONS, chained
at key 7503 -- when the option is missing the value passed is blank), the current date
and century from the Invoice Date Control file (INVDAT, chained by relative record number 1 (no key defined in the program)). GETGST returns
a rate; the module stores it divided by 100 (a rate of zero leaves the GST factor at
zero).

Source: SXM517.RPG lines 70-80 (CHAIN OPTIONS 7503 -> VCODE = CTLQAL; subroutine RTRGST
lines 273-292: CHAIN INVDAT 1 -> QDATE = DATCUR, ICENT = DATCEN; CALL 'GETGST' PARM
VCODE, ICENT, QDATE, IRATE 52, IVALID 1; GSTRAT = IRATE; GST = GSTRAT / 100 when
non-zero, else 0).

---

### BR-004: Status Filter Defaults to Active

**Rule:** The Exam Grade Status filter defaults to 'A' (Active) when the screen opens.
Accepted values are 'A' (Active), 'I' (Inactive), or blank (All).

Source: SXM517.RPG line 82 (MOVEL 'A' GSTS); DSPF field GSTS at (4,21) with hint
"( A=Active, I=Inactive, Blank=All )" at (4,23).

---

### BR-005: Status Filter Must Be A, I, or Blank

**Rule:** On every screen pass the Exam Grade Status must be 'A', 'I', or blank. Any
other value is rejected before the listing is reloaded.

**Business Impact:**
- Fail: "Please key in A=Active, I-Inactive or Blank only !" is shown and the status
  field is highlighted.

Source: SXM517.RPG lines 98-104 (GSTS IFNE *BLANK ANDNE 'A' ANDNE 'I' -> ERR,1,
SETON 22, GOTO START); error table line 299.

---

### BR-006: The Listing Starts at the Entered Grade Code (or the Beginning)

**Rule:** The Exam Grade Code field is optional. When a code is entered, the module
chains the Examination Grade Master on it: if the code exists, the numeric grade number
it resolves to is displayed beside the field (INCDE), and the fee listing is positioned
at that code (SETLL). If the code does not exist, the resolved number is zeroed and the
positioning still happens (the read starts at the next existing code at or after it). A
blank code starts at the beginning of the grade master. No error is raised for a
non-existent code.

Source: SXM517.RPG subroutine NEWOPT lines 144-157 (GRDCDE CHAIN SGMGRDL1 99; N99 ->
INCDE = SXMGNU; 99 -> INCDE = 0; GRDCDE SETLL SGMGRDL1).

---

### BR-007: Active Filter -- Only Current, Non-Expired Fee Records

**Rule:** With the status filter 'A', a fee record is listed only when both hold: its
fee record status is NOT 'I' (inactive), and its end date is either zero (no end date) or
today or later (not expired).

Source: SXM517.RPG lines 184-192 (GSTS IFEQ 'A': SXESTS IFEQ 'I' -> skip; SXENDT IFNE
*ZERO AND IFLT SDATE -> skip).

---

### BR-008: Inactive Filter -- Only Inactive or Expired Fee Records

**Rule:** With the status filter 'I', a fee record is listed when its fee record status
IS 'I' (inactive) -- regardless of dates; otherwise (status not 'I') it is listed only
when it carries a non-zero end date that is earlier than today (i.e. expired through
date alone). Fee records with no end date and no inactive status are never listed under
'I'.

Source: SXM517.RPG lines 197-209 (GSTS IFEQ 'I': SXESTS IFEQ 'I' -> include; else SXENDT
IFEQ *ZERO ORGT SDATE -> skip).

---

### BR-009: Blank Filter -- No Status Filtering

**Rule:** With a blank status filter, every fee record from the positioning point is
listed -- no status or date filtering is applied.

Source: SXM517.RPG lines 180-209 (the whole filter block is inside GSTS IFNE *BLANK).

---

### BR-010: The Fee Total Is the Sum of Four Fee Components

**Rule:** For each listed fee record the displayed total (TOTFEE) is computed from four
component amounts on the fee record: SXEEXM + SXEFAC + SXEMIS + SXEEXR. The business
meaning of each component beyond its field name is Unable to determine from source code
(the SGMEXF file definition is not staged).

Source: SXM517.RPG lines 227-229 (SXEEXM ADD SXEFAC -> TOTAMT; SXEMIS ADD TOTAMT;
SXEEXR ADD TOTAMT).

---

### BR-011: GST Treatment Depends on the Fee Record's GST Flag

**Rule:** Each fee record carries a GST flag (SXEGST) with three documented treatments:

- **'N' or blank:** the fee EXCLUDES GST. The displayed total is the component sum PLUS
  the GST amount (component sum x GST rate, truncated to 2 decimals).
- **'Y':** the fee ALREADY INCLUDES GST. The displayed total is the component sum as-is.
- **'A':** the fee carries NO GST (external-body collection on behalf of the body --
  e.g. ABRSM examinations collected for SSO, added in the 14/11/2012 modification). The
  displayed total is the component sum as-is, with no GST added.

**Business Impact:** The column header on screen reads "(w.- GST)" -- the fee shown for
'N'/blank records is the GST-inclusive amount the customer would pay; 'Y' and 'A'
records show the stored amount unchanged.

Source: SXM517.RPG lines 231-246 (SXEGST IFEQ 'N' OREQ ' ': TOTAMT MULT GST -> XXXGST
(15,5H); Z-ADD XXXGST -> WXXGST (7,2H); WXXGST ADD TOTAMT -> TOTFEE; SXEGST IFEQ 'Y':
Z-ADD TOTAMT -> TOTFEE; SXEGST IFEQ 'A': Z-ADD TOTAMT -> TOTFEE) and header comments
lines 20-27 (SGMEXF added SXEGST/SXESTS to reflect incl/not-incl GST; 2012: no-GST
collection e.g. ABRSM for SSO).

---

### BR-012: Fee Dates Are Shown as Day/Month/Year

**Rule:** The fee record's effective start date (SXEEDT) and end date (SXENDT) are
stored year-month-day and converted to day/month/year for display by the shared date
utility DAT507. They appear in the "Date" columns of the subfile.

Source: SXM517.RPG lines 211-225 (Z-ADD 0 then CALL 'DAT507' YMD -> DMY for SXEEDT ->
FEESDT and SXENDT -> ENDDTE).

---

### BR-013: The Listing Reads to End of File -- No Page Cap in the Load Loop

**Rule:** The load loop positions at the grade code and reads the grade master forward
to the END OF FILE, writing every qualifying fee record it finds. The 14-row page-size
DO loop that the source template contains is COMMENTED OUT in the staged source, so the
whole qualifying set is loaded in one pass; the on-screen subfile still displays 14 rows
per page (SFLPAG 14) and the Roll-Up key remains declared.

Source: SXM517.RPG line 164 (`*****      1         DO   SCRNSZ` -- commented out), lines
166-264 (READER / READE loops run to end of file), DSPF SFLSIZ(0015) SFLPAG(0014).

---

### BR-014: Cmd01 Exits; There Is No Selection Function

**Rule:** The screen has no Sel column and no Accept key -- this is a pure enquiry. Cmd01
(Return) ends the program. The mainline reads the loaded subfile rows (READC) but
processes nothing: there is no selection, no detail view, and no return value.

Source: SXM517.RPG lines 92-96 (KA -> END), 126-135 (N51 gate; SETOF 99; READC SCRN2
99; GOTO START -- no row processing); DSPF: CF01 only, no SEL field in SCRN2.

---

### BR-015: Change Detection Reloads; Roll-Up Reloads Plus Loads Again

**Rule:** Changing any field and pressing Enter reloads the listing from the current
starting point (change indicator 02 -> NEWOPT). The Roll-Up key runs NEWOPT and then
LDSFLE -- it re-positions at the current grade code and loads again (because LDSFLE reads
to end of file anyway, the extra load continues from the same position; the practical
effect is a full reload).

Source: SXM517.RPG lines 109-121 (02 DO -> NEWOPT; 03 DO -> NEWOPT + LDSFLE); DSPF
CHANGE(02), ROLLUP(03) gated on N55.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Fee Enquiry] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM517: fetch GST rate from OPTIONS, INVDAT, GETGST]
    D --> E[Status filter defaults to A, NEWOPT positions at grade code or beginning]
    E --> F[Load fee rows to end of file with status and date filters, GST-adjusted totals]
    F --> G[SCRN1/SCRN2: fee listing opens]
    G --> H{User action}
    H -- Cmd01 Return --> I[Program ends]
    H -- Edit grade code or status, Enter --> J{Status is A, I, or blank?}
    J -- no --> K[Error: key in A, I or Blank only, highlight, redisplay] --> G
    J -- yes --> L[NEWOPT: resolve grade number, reposition, reload listing] --> G
    H -- Roll-Up --> M[NEWOPT plus LDSFLE reload] --> G
    H -- Enter, no changes --> N[Read subfile rows, process nothing, redisplay] --> G
```

Narrative:

1. The user selects the module from the menu. SXM517CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. SXM517 fetches the GST rate once (OPTIONS company value, INVDAT current date/century,
   GETGST rate), defaults the status filter to 'A', and loads the first (and effectively
   only) listing pass.
3. The user reviews the fee records, changes the grade code or status filter, or pages
   with Roll-Up; each action reloads the listing.
4. Cmd01 exits. There is no selection or detail function.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Exam Grade Status (every Enter) | Must be 'A', 'I', or blank | "Please key in A=Active, I-Inactive or Blank only !", field highlighted (indicator 22) |
| V-003 | SCRN1 | Exam Grade Code | NOT validated -- a non-existent code silently positions at the next code; the resolved number field is zeroed | None (no message) |

---

## 7. Data Entities

### Examination Grade Master (SGMGRDL1)

**Purpose:** Register of examination grades; the listing's positioning and grade source.
Read-only. Fields provable from this module's source: grade code (SXMGNM, 8 chars), grade
description (SXMGDS), grade number (SXMGNU, numeric). The complete physical layout is
Unable to determine from source code (the file source is not staged).

### Examination Fee Records (SGMEXF)

**Purpose:** The central data store: examination fee records, keyed/positioned by grade
number (SXMGNU) and read sequentially per grade. Fields provable from this module's
source: grade number (WXMGNU chain field), fee record status (SXESTS), fee start date
(SXEEDT, YMD), fee end date (SXENDT, YMD), GST flag (SXEGST: 'Y' inclusive, 'N'/blank
exclusive, 'A' no GST), and fee components SXEEXM, SXEFAC, SXEMIS, SXEEXR. The complete
physical layout is Unable to determine from source code (the file source is not staged).

### Options (OPTIONS)

**Purpose:** System options file. Read-only; chained at key 7503 for the company alpha
value (CTLQAL) used as the GST context. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf.

### Invoice Date Control (INVDAT)

**Purpose:** Date control file. Read-only; chained by relative record number 1 (no key defined in the program) for the current date (DATCUR)
and century (DATCEN) used as GST-rate lookup context. Staged copy at
01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only (staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM517CL | Controller (SGM580 gate + launch) | This module |
| SXM517 | Main screen program | This module |
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1) | Available (SCSRC) |
| DAT508 | Screen date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| GETGST | GST rate retrieval | Available (staged in _SUBPROGRAMS\GETGST.rpg; README lists it as SCSRC not found -- the staged copy is the evidence used here) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMGRDL1 | Read (chain + SETLL/READ sequential) | Grade master; definition not staged |
| SGMEXF | Read (SETLL/READE per grade) | Fee records; definition not staged |
| OPTIONS | Read (chain key 7503) | Company alpha value for GST |
| INVDAT | Read (chain RRN 1) | Current date/century for GST |
| MENUCTL | Read | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM517CL with program type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM517CL; requires a source change to modify |
| Internal user number | Passed to the program (PARM INNBR) but never used -- no per-user filtering |
| Per-school authority | None -- the whole fee table is visible to any authorised user |
| Write authority | None -- the module only reads |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 1 element, 60 characters).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please key in A=Active, I-Inactive or Blank only !" | Exam Grade Status holds a value other than A, I, or blank | Error line (SCRN3 row 22, col 9, red) |

> **Note:** This is the only message in the table and the only validation in the module.
> The grade code field is declared CHECK(ER) on the DSPF but no RPG validation code
> targets it.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Fee file definition not staged | SGMEXF and SGMGRDL1 are not in staging. The meanings of the fee components (SXEEXM, SXEFAC, SXEMIS, SXEEXR) and the full record layouts cannot be documented. | BR-010 |
| No page cap in the load loop | The 14-row DO loop is commented out; LDSFLE reads the grade master to end of file in one pass. On a large fee table this makes the screen slow and loads far more rows than the display shows. | BR-013 |
| Grade code is not validated | A mistyped code silently repositions the listing; the user may look at the wrong grade's fees without realising. | BR-006 |
| User number unused | The module receives the internal user number but applies no filtering; all authorised users see the same data. | BR-002 |
| GST rate context depends on OPTIONS/INVDAT | If OPTIONS key 7503 is missing, GETGST is called with a blank company value; if INVDAT record 1 is missing, the date/century parameters stay zero. GETGST's behaviour in those cases is not visible from this module. | BR-003 |
| Dead template code | The mainline reads the subfile rows but processes nothing (no selection exists); GRDNUM, STRDTE, and SCRNSZ are set but never used meaningfully. | BR-014 |
| GETGST availability note | The sub-program README lists GETGST as "SCSRC (not found)"; a staged copy exists at 01_SOURCE_FILE\_SUBPROGRAMS\GETGST.rpg and is used as the availability evidence. | BR-003 |

---

## 12. Considerations for Modernisation

1. **Restore the page cap.** Re-enable the DO SCRNSZ loop (or equivalent) so the listing
   loads one page per pass instead of the whole file.
2. **Validate the grade code.** Chain SGMGRDL1 and raise a message when the entered code
   does not exist, instead of silently repositioning.
3. **Recover the SGMEXF/SGMGRDL1 definitions** from the live system; the component field
   meanings (SXEEXM, SXEFAC, SXEMIS, SXEEXR) should be documented before migration.
4. **Remove the dead code** (unused GRDNUM/STRDTE/SCRNSZ, the read-but-unprocessed
   subfile scan) when re-implementing.
5. **Make the GST treatment explicit on screen.** Show the GST flag or a GST column so
   users can see whether a fee is inclusive, exclusive, or no-GST without reading the
   amount.
6. **Replace shared date/GST utilities** (DAT508, DAT507, GETGST) with native IBM i
   handling or a documented service.

---

*End of SXM517 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517FM.DSPF*
*Business rules traced to local staged source: SXM517.RPG, SXM517CL.CLP, SXM517FM.DSPF, plus staged references OPTIONS.pf, INVDAT.pf, MENUCTL.pf, DAT508.rpg, GETGST.rpg*
*Document standard: Business View v2 | December 2026*