# Exam Candidate Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Candidate Master Maintenance module (S469, SXM522CL / SXM522) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is the entry point for maintaining non-student ("non-student exam candidate")
records. From the single search screen the user can locate a candidate record (by typing
the Candidate Reference#, by the candidate search screen, by the payer search, or by
rolling through existing records) and hand it to the candidate maintenance detail
program (SXM521) for viewing and changes, or -- for users with head-office (store 150)
access -- start a new candidate record. The actual field-level maintenance of a
candidate record happens inside SXM521, whose source is not staged.

**DDS screen reference:** SCRN1 (the only screen of this program) -- confirmed from
local read of 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\SXM522FM.DSPF.
Screen title: "Non-Student Exam Candidate Maintenance" (SXM522).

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

The Exam Candidate Master Maintenance module (screen title "Non-Student Exam Candidate
Maintenance") maintains exam candidate records for people who are not school students.
Each candidate record is identified by a Candidate Reference# and carries a candidate
type and a name built from first / last / other name parts.

The user can:

- on the search screen (SCRN1), type a Candidate Reference# and press Cmd07 (Accept):
  the candidate type is resolved and the record must exist; the candidate maintenance
  detail program (SXM521) is then called with the reference number;
- press Cmd02 to open the Candidate search screen (SXM524), which returns a candidate
  reference number and name parts; when one is returned the detail program is called;
- press Cmd03 to open the Payer search (SPM512, payment-related person search), which
  returns a student/person number; the name is concatenated and the detail program is
  called with that number as the candidate reference;
- use the Roll up / Roll down keys to step to the first / last candidate record in file
  order (wrapping at the ends) and show its name;
- press Cmd09 (Add Record) -- only when the signed-on user has access authority for
  store 150 -- to open the detail program in add mode;
- press Cmd01 to return / exit.

The Candidate Type field is displayed but not enterable: the program sets it (initial
value '0'); the screen shows its description from the field-description table.

| Property | Value |
|---|---|
| Module Name | Exam Candidate Master Maintenance (S469) |
| Primary Program | SXM522 |
| Controller | SXM522CL |
| Screen File | SXM522FM (SCRN1 only) |
| Primary Database File | SXMCAN -- Exam Candidate records (read-only in this program) |
| Related Files | TBLFLD (Field Description table), SCHUALL1 (school access list, active), SCHUAL (commented out since 03/2007), MENUCTL (System Control) |
| Detail Program | SXM521 (not staged) -- performs the actual candidate record maintenance |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Candidate Master Maintenance |
| 3 | Select the option; the system runs SXM522CL |
| 4 | SXM522CL checks the School User registration via SGM580 (minimum level 1, program 'SXM522') and resolves the user number |
| 5 | If authorised, SXM522 is called with the user number and the search screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM522-User-Stories.md.

- **US-001:** Secure access to Exam Candidate Master Maintenance
- **US-002:** Locate a candidate record (search screens, roll keys)
- **US-003:** Add a new candidate record (head-office users)
- **US-004:** Open a candidate for maintenance via the detail program

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM522' and minimum level 1. If the check fails, the program ends
silently. When it passes, SXM522 is called with the resolved user number, which is
passed on to the detail program and used as the acting user.

Source: SXM522CL.CLP lines 13, 20-29 (RTVUSRPRF, CALL SGM580 'SCH' MINLVL=1,
PRGNM='SXM522', IF &CANCOD *NE 'OK' GOTO END, CALL SXM522 PARM(&INNBR)).

### BR-002: Add Capability Is Gated by Head-Office (Store 150) Access

**Rule:** At startup the program scans the signed-on user's school-access records
(file SCHUALL1, keyed by user number). If any of the user's authorised store numbers
equals 150, the add capability is enabled (an internal flag and indicator are set); the
Add Record function key is only active under that indicator, and the program re-checks
the indicator when Cmd09 is pressed. Users without store-150 access cannot start a new
candidate record from this module.

Source: SXM522.RPG lines 64-80 (SETLL/READE SCHUALL1 by INNUMB; STRNUM = 150 ->
SETON 14, ALLOWA='Y'), lines 176-182 (Cmd09 processed only when ALLOWA='Y' and
indicator 14: ADDFLG='A'); SXM522FM.DSPF line 18 (CF09 declared under indicator 14),
lines 63-65 (Add Record prompt). Header note lines 13-15 (09 Feb 2011 change: "Allow
user with Authorisation of store=150 to create candidate record").

### BR-003: Candidate Search (Cmd02)

**Rule:** Cmd02 opens the candidate search screen (SXM524), which returns a candidate
reference number plus surname / first / other name parts. When a reference number is
returned, the candidate maintenance detail program (SXM521) is called with it; when
nothing is returned, the search screen is simply re-displayed. (The existence check of
the returned record happens inside SXM521, whose source is not staged.)

Source: SXM522.RPG lines 109-122 (CALL SXM524 par STUDN/SURNAM/FIRSTN/OTHERN;
STUDN <> 0 -> GOTO TAG02; else GOTO START).

### BR-004: Payer Search (Cmd03)

**Rule:** Cmd03 sets the candidate type to its initial value '0' and opens the payer
search (SPM512), which returns a person/student number and name parts. When a number is
returned, the shared name utility (SST508) concatenates the name parts into the 40-char
display name and the detail program is called; when nothing is returned, the search
screen is re-displayed.

Source: SXM522.RPG lines 126-144 (TYPE='0'; CALL SPM512; STUDN=0 -> GOTO START; else
CALL SST508 concatenation -> SNAME; GOTO TAG02).

### BR-005: Global Member Search Removed

**Rule:** The former Cmd04 "Search Global Member" function (which called the membership
search ECM611) was commented out of the source by the September 2009 change "Remove
Search Members". The key is no longer processed; no member number is passed to the
detail program from this path.

Source: SXM522.RPG lines 147-171 (commented-out KD block, marker "06099C"); header
lines 22-23 ("060919 TAYLH Remove Search Mmembers").

### BR-006: Roll-Key Browsing of Candidate Records

**Rule:** The Roll up / Roll down keys step through the candidate file in record order:
Roll up loads the first record (wrapping to the first when at the start), Roll down
loads the last record (wrapping to the last when at the end). The candidate reference
number is shown and the display name is concatenated from the record's name parts by
SST508.

Source: SXM522.RPG lines 186-196 (Roll up: Z-ADD0 STUDN, SETLL + READ SXMCAN), lines
198-207 (Roll down: READP with *HIVAL + SETGT), lines 309-316 (RTRPAY: SST508 with
SXCFNA/SXCLNA/SXCONA); SXM522FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)).

### BR-007: Entry Validation on the Search Screen

**Rule:** On Cmd07 (Accept) the program validates: the Candidate Reference# must not be
blank ("Candidate Reference# cannot be blank !"); the candidate type must not be blank
(an internal error is raised -- the message table entry for this error has no text);
the candidate type is checked against the field-description table under table name
'STTYPE' (typing '?' would prompt for the first valid value via TBLF03 and validate via
TBLF04, but the type field is display-only on this screen); and the candidate record
must exist -- if it does not, "Candidate record not exist, please check !" is shown.

Source: SXM522.RPG lines 209-214 (STUDN=0 -> ERR,1), lines 216-221 (TYPE blank ->
ERR,2), lines 238-258 (TYPE='?' -> TBLF03/TBLF04 'STTYPE', TBLYN <> 'Y' -> ERR,2),
lines 260-275 (TYPCDE CHAIN TBLFLD -> TDESC), lines 277-285 (STUDN CHAIN SXMCAN: found
-> RTRPAY; not found -> ERR,3); error text lines 321-323.

### BR-008: Candidate Type Description Resolution

**Rule:** The Candidate Type description shown beside the type field is resolved by
chaining the Field Description table (TBLFLD) with table name 'STTYPE' and the type
value; when no description exists, the field is shown blank.

Source: SXM522.RPG lines 53-62 (TYPCDE KLIST 'STTYPE'+TYPE; CHAIN TBLFLD -> TDESC),
lines 260-268 (same lookup after validation).

### BR-009: Candidate Type Field Is Display-Only

**Rule:** On this screen the Candidate Type field is defined output-only: the program
sets it (initial value '0'; the payer search keeps it '0') and the user cannot key it.
The type is therefore fixed for records entered through this module unless the detail
program (SXM521) allows a change -- Unable to determine from source code (SXM521 is not
staged).

Source: SXM522FM.DSPF line 58 (TYPE 1A O 9 32 -- output only); SXM522.RPG lines 46,
127 (TYPE initialised / set to '0').

### BR-010: Detail Maintenance Delegated to SXM521

**Rule:** Cmd07 (Accept) does not itself read or write any candidate record. It calls
the candidate maintenance detail program SXM521 with the user number, candidate
reference number, candidate type, add flag, and a global-member parameter; SXM521 then
performs the actual record display/maintenance. SXM521's source is not staged, so its
internal behaviour is Unable to determine from source code. After the detail program
returns, the add flag is cleared and the search screen is re-displayed.

Source: SXM522.RPG lines 289-302 (TAG02: CALL SXM521 par INNUMB/STUDN/
TYPE/ADDFLG/XMEM#; STUDN=0 -> clear SNAME; ADDFLG cleared; GOTO START).

### BR-011: Name Concatenation

**Rule:** Display names are always built by the shared utility SST508 from the record's
name parts (first / last / other), never stored as a single name field by this program.

Source: SXM522.RPG lines 309-316 (RTRPAY: CALL SST508 par SXCFNA/SXCLNA/SXCONA ->
SNAME), lines 138-143 (payer-search path).

### BR-012: Screen Date and Time Display

**Rule:** The system date shown at the top of the screen (with century) is retrieved at
startup by DATE10; a DAT507 conversion also computes an internal current-date value
(YYYYMMDD) used by the program.

Source: SXM522.RPG lines 85-97 (CALL DATE10 par SCDATE; TIME TTIME; CALL DAT507
DMY->YMD -> CURYMD); SXM522FM.DSPF lines 33-41 (Date/Time display fields).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Master Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM522}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Scan user school access list for store 150, set add capability]
    D --> E[SXM522 called, SCRN1 opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit module]
    F -- Cmd02 candidate search --> H[SXM524 pick or cancel]
    H -- reference returned --> I[Call SXM521 detail program with reference]
    H -- nothing returned --> E
    F -- Cmd03 payer search --> J[SPM512 pick, SST508 name build]
    J -- number returned --> I
    J -- nothing returned --> E
    F -- Roll up or down --> K[Step to first or last candidate record, show name] --> E
    F -- Cmd09 Add, store 150 users only --> L[Set add flag, call SXM521 in add mode] --> E
    F -- Cmd07 Accept with reference --> M{Reference not blank and candidate record exists?}
    M -- no --> N[Show error message, stay on SCRN1] --> E
    M -- yes --> I
    I --> O[Detail program returns, clear add flag] --> E
```

Narrative:

1. SXM522CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SXM522 scans the user's school-access records: store-150 access enables the Add
   Record key.
3. SCRN1 is the search screen: type a Candidate Reference# and press Cmd07 to open the
   detail program, or use Cmd02/Cmd03/roll keys to find a record, or Cmd09 (head-office
   users) to add one.
4. All actual record maintenance happens inside SXM521 (not staged); this program
   returns to its search screen afterwards.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM522' | Program ends silently, no screen shown |
| V-002 | Startup | School access list | User has a record with store number 150 | Add Record key inactive (no message) |
| V-003 | SCRN1 | Candidate Reference# | Not blank on Cmd07 | "Candidate Reference# cannot be blank !" |
| V-004 | SCRN1 | Candidate type | Not blank; valid value of table 'STTYPE' (field is display-only) | Internal error raised (message text empty in table) |
| V-005 | SCRN1 | Candidate record | Must exist in SXMCAN on Cmd07 | "Candidate record not exist, please check !" |
| V-006 | SCRN1 Cmd09 | Add authority | ALLOWA flag and indicator 14 both set | Key not processed (key inactive on the screen) |

---

## 7. Data Entities

### Exam Candidate (SXMCAN)

**Purpose:** The central data store for non-student exam candidates. This program only
reads it (for existence checks and roll-key browsing); the actual maintenance happens in
SXM521 (not staged). Fields confirmed from usage: Candidate Reference# (key), First /
Last / Other name parts. Complete layout: Unable to determine from source code (SXMCAN
file source is not staged).

### Field Description Table (TBLFLD)

**Purpose:** Generic table-name + value + description lookup. Read-only; used to
resolve the candidate type description under table 'STTYPE' and to validate type values
(TBLF03/TBLF04 prompt helpers). Not staged as a file; the TBLF03/TBLF04 utilities are
Available (MMSRC).

### School Access List (SCHUALL1)

**Purpose:** List of schools each user may access. Read-only at startup; scanned for a
record with store number 150 to decide whether the user may add candidate records. Not
staged; physical layout Unable to determine from source code.

### School User Access (SCHUAL)

**Purpose:** Underlying access file replaced by SCHUALL1 in the 03/2007 change (its
declaration and reads are commented out in the staged source). Not used.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read-only; staged in _SUBPROGRAMS.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM524 | Candidate search screen (Cmd02) | Not found (not staged) |
| SPM512 | Payer / payment-person search (Cmd03) | Available (staged: SPM_Cash_Refund_Enquiry) |
| SST508 | Name concatenation into 40-char display name | Available (staged in _SUBPROGRAMS) |
| SXM521 | Candidate maintenance detail program (Cmd07/Cmd09 target) | Not found (not staged) |
| ECM611 | Global member search (former Cmd04, commented out) | Available (staged in _SUBPROGRAMS) -- call removed from source |
| SGM580 | School User authentication gate (MINLVL=1), called by SXM522CL | Available (SCSRC, staged: SGM534_Opening_Hours_Administration) |
| TBLF03 | Business-table value prompt helper ('?' help) | Available (MMSRC) |
| TBLF04 | Business-table value/description validation | Available (MMSRC) |
| DATE10 | Current screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY->YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMCAN | Read (chain + sequential roll) | Primary entity; writes happen in SXM521 (not staged) |
| TBLFLD | Read (chain) | Candidate type description; not staged |
| SCHUALL1 | Read (set-based scan at startup) | Store-150 add gate; not staged |
| SCHUAL | Declared but commented out (03/2007) | Not used by the staged body |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM522' from SXM522CL |
| Access level | Hardcoded as 1 in SXM522CL; requires a source change to modify |
| Add gate | Only users whose school-access list contains store 150 get an active Add Record key (09 Feb 2011 change) |
| Write authority | This program writes nothing; SXMCAN is opened keyed-read only. All writes occur in SXM521 (not staged) |
| Audit trail | Stamping happens inside SXM521 -- Unable to determine from source code |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, elements referenced up to 3);
3 are assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Candidate Reference# cannot be blank !" | Reference blank on Cmd07 | SCRN1 (indicator 21) |
| ERR,2 | (no text -- table entry 02 is blank) | Candidate type blank or invalid (type is display-only on this screen) | SCRN1 (indicator 22) |
| ERR,3 | "Candidate record not exist, please check !" | Candidate record not found on Cmd07 | SCRN1 (indicator 21) |

> **Note:** ERR,2's message table entry contains no text, so a type-validation failure
> produces an empty error line. This is a latent defect, not an intended behaviour.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Detail program not staged | SXM521 performs all actual candidate maintenance; its rules cannot be documented from staging. | BR-010 |
| Candidate search not staged | SXM524 (Cmd02) behaviour is documented from its call interface only. | BR-003 |
| File definitions missing | SXMCAN, TBLFLD, SCHUALL1 sources are not staged; full layouts cannot be confirmed. | BR-006, BR-007 |
| Empty error message | The type-validation error (ERR,2) has no message text. | BR-007 |
| Type field display-only | Users cannot choose a candidate type on this screen; the program fixes it at '0'. | BR-009 |
| Member search removed | The 2009 change removed the global-member search path; member numbers are no longer passed. | BR-005 |
| Add gate is store-150 specific | Only users with store-150 access can add; other users see an inactive Add key with no explanation. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Recover SXM521 and SXM524** before migration -- without them the candidate data
   model and its maintenance rules are only half documented.
2. **Recover SXMCAN, TBLFLD, SCHUALL1 definitions** (or rebuild from the live system).
3. **Give the empty ERR,2 message real text** (or remove the dead type-validation path,
   since the type field is display-only).
4. **Explain the inactive Add key** -- today non-head-office users get no feedback about
   why Add Record does not work.
5. **Make the access level configurable** instead of hardcoding MINLVL=1 in the
   controller.
6. **Replace shared utilities** (DATE10, DAT507, SST508, TBLF03, TBLF04) with native
   platform services.

---

*End of SXM522 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\SXM522FM.DSPF*
*Business rules traced to local staged source: SXM522.RPG, SXM522CL.CLP*
*Document standard: Business View v2 | December 2026*