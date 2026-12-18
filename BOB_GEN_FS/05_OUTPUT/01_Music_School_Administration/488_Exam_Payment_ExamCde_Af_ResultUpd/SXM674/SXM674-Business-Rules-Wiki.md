# Exam Payment-ExamCde(Af ResultUpd)
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Payment-ExamCde (After Result Update) module (S488, SXM674CL / SXM674) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module generates exam fee collection records by exam code after exam results have been
updated. The interactive screen only collects and validates a print/generate request for
one exam period (year/month) and school scope (YMS / satellite / both); the controller
submits batch job SXM675JQ, which: (1) mints a private work member of the WRKPAY work
file, (2) runs program SXM675 to build collection rows in that member from the exam
payment, exam schedule, exam application, and payment master records, and (3) runs two
report programs (SXM676 and SXM677 -- NOT staged) over two keyed views of the same work
member before cleaning up.

**DDS screen references:** SCRN1 (request screen) -- confirmed from local read of
01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\SXM674FM.DSPF (title "Exam Fee
Collection By Exam Code").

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

The module produces exam fee collection data by exam code, to be run after exam results
are updated. The interactive screen collects:

- **Exam Period** (yyyymm) -- the month of exam records to include (mandatory);
- **Print For** -- scope: 1 = only YMS schools, 2 = only satellite schools, 3 = both YMS
  and satellite schools (mandatory);
- **Run at Date** (dd/mm/yyyy) and **Run at Time** (hh:mm:ss) -- optional scheduling.

On Cmd07 (Accept Print) the controller submits batch job SXM675JQ. The batch job:

1. Mints a unique work-member name (MBRGET) and adds it to the WRKPAY work file
   (ADDMBR), then overrides WRKPAY to that member.
2. Opens the exam payment file (SXMEPR) with OPNQRYF restricted to the chosen period,
   facility scope, records with a positive exam count (SXPESC > 0), and records whose
   status is not 'V' (void).
3. Calls SXM675, which traces each payment record through the exam schedule batch header,
   schedule detail (confirmed status only), and exam application (confirmed status only),
   checks the payment master to avoid double collection, and writes one collection row per
   qualifying exam-fee detail into the private WRKPAY member.
4. Calls report programs SXM676 and SXM677 over two keyed OPNQRYF views of the WRKPAY
   member (neither program is staged -- their report content is Unable to determine from
   source code).
5. Cleans up: deletes the private WRKPAY member (ZAPMBR) and removes all file overrides.

| Property | Value |
|---|---|
| Module Name | Exam Payment-ExamCde(Af ResultUpd) (S488) |
| Primary Program | SXM674 |
| Controller | SXM674CL |
| Screen File | SXM674FM (SCRN1) |
| Batch Chain | SXM675JQ (job CLP) -> SXM675 (generate) -> SXM676 / SXM677 (reports, NOT staged) |
| Primary Database Files | SXMEPR (exam payment), SXMSDH / SXMSDDL2 (exam schedule), SXMEAP (exam application), SPMPYHL3 / SPMPYD (payment master), SGMGRD (exam grade), WRKPAY (work file) |
| Related Files | MENUCTL (System Control) |
| Business Area | Music School Administration -- Examination (Fee collection by exam code) |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Payment-ExamCde(Af ResultUpd) |
| 3 | Select the option; the system runs SXM674CL |
| 4 | SXM674CL checks the School User registration via SGM580 (minimum level 1, program name 'SXM674') |
| 5 | If authorised, SXM674 is called (year/month 0, option blank, run-at values 0) and the request screen opens |
| 6 | Enter the Exam Period, Print For scope, and optional Run at Date/Time, then press Cmd07 (Accept) |
| 7 | The controller submits batch job SXM675JQ and shows the job-queue confirmation message (MSGJOBQ 'SXM675JQ') |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM674-User-Stories.md.

- **US-001:** Secure access to the exam fee collection generator
- **US-002:** Request generation for one exam period and school scope
- **US-003:** Schedule the batch run for a future date and time
- **US-004:** Receive generated collection rows and two printed collections reports

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this module.
The controller retrieves the IBM i user profile and calls SGM580 with the program name
'SXM674' and minimum level 1 before launching SXM674. If the check fails, the program ends
silently.

Source: SXM674CL.CLP (&PRGNM VALUE('SXM674'), &MINLVL VALUE(1), RTVUSRPRF, CALL SGM580
PARM('SCH' &ASUSR &MINLVL ... &PRGNM ...), IF &CANCOD *NE 'OK' GOTO END) -- identical
controller pattern to the sibling SXM690CL/SXM672CL (diff-verified).

### BR-002: Exam Period Is Mandatory and Must Be a Valid Year/Month

**Rule:** The Exam Period (yyyymm) must not be blank ("Exam Year/Month must not be
blank."). The program converts it to a first-of-month date and validates the date format
via SGM525 (failure: "Year/Month must be in YYYYMM format.") and the year range via
DAT506 (failure: the error message returned by DAT506 is displayed).

Source: SXM674.RPG lines 90-130 (YYMM IFEQ *ZERO -> ERR,1; DAT507 YMD->DMY; SGM525 ->
ERR,6; DAT506 -> ERROR), O-spec message table lines 276-289.

### BR-003: Print For Scope Must Be 1, 2, or 3

**Rule:** The 'Print For' option must be 1 (Only YMS Schools), 2 (Only Satellite Schools),
or 3 (Both YMS & Satellite Schools). Blank is rejected ("'Print For' must not be blank.")
and any other value is rejected ("'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both.").
The chosen description is echoed back on screen.

Source: SXM674.RPG lines 132-155 (WOPT validations, ERR,7/ERR,8, WDESC from DSC table),
O-spec message table lines 276-289.

### BR-004: The Batch Selection Excludes Void Records and Records Without Exam Count

**Rule:** The batch job selects exam payment records restricted to the chosen exam period
and facility scope (option 1: facility id = 0; option 2: facility id >= 100; option 3:
both), and in every case requires the exam count field (SXPESC) to be greater than zero
and the record status (SXPSTS) NOT equal to 'V' -- void records never enter the generation
run. SXM675 repeats the facility match in-program (facility 0 only for option 1, >= 100
only for option 2, any for option 3).

Source: SXM675JQ.CLP lines 16-43 (selection strings "(SXPESC *GT 0) ... (SXPSTS *NE
\"V\")"); SXM675.RPG lines 86-93 (WFID vs SXPFID checks).

### BR-005: Run-at Date and Time Are Optional but Strictly Validated

**Rule:** If both Run at Date and Run at Time are zero the job is submitted immediately
and run-at validation is skipped. Otherwise: a zero Run at Date with a non-zero Run at
Time is rejected ("Invalid Run at Date entered."); the date is validated for existence
(IDATE) and year range (DAT506); a Run at Date before the current date is rejected
("Run at Date cannot be before Current Date."); a zero Run at Time is rejected ("Run at
Time can only be 0 if the Run at Date is blank."); a Run at Time outside 00:00:00-23:59:59
(or with minutes/seconds over 59) is rejected ("Invalid Run at Time entered."); and if the
Run at Date is today, the Run at Time must be later than the current system time (same
error message).

Source: SXM674.RPG lines 156-263 (XXRUND/XRUNTM both zero -> SKIP; ERR,2/3/4/5 checks;
DAT505, IDATE, DAT506, DATCHG comparisons; TIME QTIME comparison), O-spec message table
lines 281-286.

### BR-006: Cmd01 Returns, Cmd07 Submits the Batch Job

**Rule:** Cmd01 (Return) sets the command key to 'KA' and ends the program without
submitting anything. Cmd07 (Accept) sets the command key to 'KG' and ends the program; the
controller then submits the batch job only when the key is not 'KA'.

Source: SXM674.RPG lines 82-88 (KA DO -> XCMDKY='KA', GOTO END), lines 266-272 (NKG ->
XCMDKY='KG', END); SXM674CL.CLP (IF &KEY1 *EQ 'KA' GOTO END before submission).

### BR-007: The Batch Job Runs Against a Private WRKPAY Work Member

**Rule:** Before generating, SXM675JQ mints a unique member name (MBRGET), adds it to the
WRKPAY physical file (ADDMBR), and overrides WRKPAY to that member, so concurrent runs
never share work rows. After the reports run, the private member is deleted (ZAPMBR) and
all file overrides are removed (DLTOVR *ALL at the job end label). If the job fails
abnormally before the ZAPMBR line, an orphan member can be left behind -- there is no
error handler in the staged CLP.

Source: SXM675JQ.CLP lines 12-14 (MBRGET, ADDMBR 'WRKPAY' &MBR1, OVRDBF FILE(WRKPAY)
MBR(&MBR1)), lines 60-63 (ZAPMBR 'WRKPAY' &MBR1; END: DLTOVR FILE(*ALL)).

### BR-008: Only Confirmed Schedule Details and Confirmed Exam Applications Generate Rows

**Rule:** For each selected payment record the program chains the exam schedule batch
header (SXMSDH) on the batch number; on a hit it reads the schedule details (SXMSDDL2) for
that batch + grade code. Only schedule details with status 'C' are processed, and only
when their exam application (SXMEAP, chained on the application number) exists and has
status 'C'. All other combinations are silently skipped.

Source: SXM675.RPG lines 94-105 (XBCH/XGRD change -> CHAINSXMSDH -> PDET21), lines
114-121 (KSDD2 SETLL/READE SXMSDDL2; SXDSTS IFEQ 'C'; SXDAP# CHAINSXMEAP; SXESTS IFEQ
'C').

### BR-009: Already-Paid Candidates Are Skipped; Payment Header Must Be in Status 3

**Rule:** For a qualifying application the program looks up the payment header (SPMPYHL3)
on the record's payment reference: if a payment header row already exists, the candidate is
skipped (no double collection). Otherwise collection proceeds only when the payment header
status is '3' and its CDO field equals 0.

Source: SXM675.RPG lines 124-131 (SXPREC CHAIN SPMPYHL3; 85 found -> GOTO NXTSDD; SPTSTS
IFEQ '3'; SPHCDO ANDEQ0 -> SETON 15, WPAID=0).

### BR-010: The Collected Amount Is the Exam Fee Detail Net of Refund and GST

**Rule:** The program reads the payment details (SPMPYD) for the payment header (term +
number) and takes the first detail of type 'E' (exam) whose detail number equals the
schedule detail's grade number. The collected amount is the detail amount minus the refund
amount, and the collected GST is the detail GST minus the refund GST. Both are written to
the WRKPAY row. (Field semantics -- SPDAMT/SPRFAM/SPDGST/SPRFGS -- are inferred from the
subtraction logic; the file layouts are not staged.)

Source: SXM675.RPG lines 132-161 (KPYD SETLL/READE SPMPYD; SPDTYP IFEQ 'E'; SPDNUM
ANDEQSXGRDN; WPAID = SPDAMT - SPRFAM; WPGST = SPDGST - SPRFGS).

### BR-011: One WRKPAY Row per Qualifying Candidate, with Student and Exam Context

**Rule:** Each qualifying candidate produces one WRKPAY row carrying: payment period
(yyyy-mm from the grade-number context -- SXMNUM when the grade chains, else 0), student
number/type/term/number, payment date, exam sub-batch, application number, grade number,
facility id, centre number (from the payment record's SXPSTR), collected amount, and
collected GST. The grade number for the period key is taken from the exam grade master
(SGMGRD) chained on the schedule detail's grade; a chain miss stores 0.

Source: SXM675.RPG lines 135-157 (SXDSGRD CHAIN SGMGRD -> KPAIYM = SXMNUM else 0; field
mapping KTNUMB=STNUMB, KTTYPE=STTYPE, KTRNUM=STNNUM, KPARAT=SXPFID, KPATRM=SPHTRM,
KPAPNM=SPHNUM, KPACSD=SPHDAT, KPAINM=SXSBCH, KCLNUM=SXDAP#, KPANUM=SXDGRD,
KPAQTY=SXPSTR, KPATUT=WPAID, KPAGST=WPGST; WRITERWRKPAY).

### BR-012: Two Reports Run over Keyed Views of the Work File

**Rule:** After generation, SXM675JQ opens the WRKPAY member twice with OPNQRYF: view 1
keyed on (period, student number, centre, sub-batch) for report program SXM676, and view 2
keyed on (period, facility id, centre, student number, sub-batch) for report program
SXM677. Neither SXM676 nor SXM677 is staged; their report content and layout are Unable
to determine from source code. Only the key order of each view is provable.

Source: SXM675JQ.CLP lines 48-58 (OPNQRYF WRKPAY OPNID(WRKPAY1) KEYFLD KPAIYM KTRNUM
KPAQTY KPAINM -> CALL SXM676; OPNID(WRKPAY2) KEYFLD KPAIYM KPARAT KPAQTY KTRNUM KPAINM
-> CALL SXM677).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Payment-ExamCde Af ResultUpd] --> B{SGM580 School User check, minimum level 1, program SXM674}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM674 called, SCRN1 request screen opens]
    D --> E{User action}
    E -- Cmd01 Return --> F[Set command key KA, exit without submitting]
    E -- Enter or Cmd07 --> G{Exam Period valid yyyymm?}
    G -- no --> H[Error line shown, redisplay screen] --> E
    G -- yes --> I{Print For is 1, 2 or 3?}
    I -- no --> H
    I -- yes --> J{Run at Date and Time both blank?}
    J -- yes --> K[Skip run-at validation]
    J -- no --> L{Run at date and time valid, not before now?}
    L -- no --> H
    L -- yes --> K
    K --> M[Cmd07 sets command key KG, exit to controller]
    M --> N[Controller reads job queue from system control 8228 via MENU16]
    N --> O[SBMJOB SXM675JQ scheduled or immediate]
    O --> P[MSGJOBQ confirmation for SXM675JQ]
    O -.batch.-> Q[SXM675JQ mints private WRKPAY member and filters SXMEPR by period, scope, exam count gt 0, status not V]
    Q --> R[SXM675 traces schedule and application records, skips paid candidates, writes collection rows to WRKPAY]
    R --> S[SXM676 and SXM677 print reports over two keyed views of WRKPAY, not staged]
    S --> T[Cleanup: ZAPMBR private member, DLTOVR all]
```

Narrative:

1. SXM674CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SXM674 shows the request screen (SCRN1). The user enters the Exam Period, the Print
   For scope, and optionally a Run at Date/Time.
3. On Cmd07 the program validates everything, sets the command key to 'KG', and returns;
   Cmd01 returns with 'KA' and the controller does nothing further.
4. The controller resolves the target job queue (system control 8228) and submits batch
   job SXM675JQ (scheduled if a run-at date/time was given), then calls MSGJOBQ to confirm.
5. In batch, SXM675JQ mints a private WRKPAY member, filters SXMEPR, calls SXM675 to
   generate collection rows, calls SXM676 and SXM677 to print the two reports, then
   deletes the private member and removes all overrides.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM674' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Exam Period (Enter) | Not blank; valid yyyymm date format; valid year range | "Exam Year/Month must not be blank." / "Year/Month must be in YYYYMM format." / DAT506 message |
| V-003 | SCRN1 | Print For (Enter) | Not blank; must be 1, 2, or 3 | "'Print For' must not be blank." / "'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both." |
| V-004 | SCRN1 | Run at Date (Enter) | Valid date (IDATE); valid year (DAT506); not before current date | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-005 | SCRN1 | Run at Time (Enter) | Not 0 when a date is given; within 00:00:00-23:59:59 with seconds/minutes <= 59; if date is today, later than current time | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

Batch-stage data filters (not screen validation): SXPESC > 0, SXPSTS <> 'V', schedule
detail status 'C', exam application status 'C', existing payment header = skip, payment
header status '3' with CDO = 0.

---

## 7. Data Entities

### Exam Payment Record (SXMEPR)

**Purpose:** Drives the run. Fields confirmed from usage: Exam Period (SXPPER), Facility
Id (SXPFID), Centre Number (SXPSTR), Exam Code (SXPEXC), Exam Count (SXPESC), Status
(SXPSTS; 'V' = void), Schedule Batch (SXPEBH), Grade Code (SXPGRC), Sub-Batch (SXSBCH),
Payment Reference (SXPREC). Complete layout: Unable to determine from source code.

### Exam Schedule Batch Header (SXMSDH) and Schedule Detail (SXMSDDL2)

**Purpose:** Provide the confirmed schedule context per payment record. Detail status
(SXDSTS; 'C' processed), application number (SXDAP#), detail grade (SXDGRD). Not staged.

### Exam Application (SXMEAP)

**Purpose:** Confirms the candidate application (status SXESTS; 'C' processed) for the
schedule detail's application number. Not staged.

### Payment Master (SPMPYHL3 header, SPMPYD detail)

**Purpose:** Double-collection guard (header chained on payment reference) and the source
of the collected amount: detail type 'E' amount minus refund, GST minus refund GST. Not
staged.

### Exam Grade Master (SGMGRD)

**Purpose:** Resolves the schedule detail's grade to the grade number stored in the
collection row's period key (SXMNUM); chain miss stores 0. Not staged (used as keyed
input in SXM675).

### Exam Fee Collection Work File (WRKPAY)

**Purpose:** The only database file WRITTEN in this module (by SXM675, into a private
member). Keyed work file; fields confirmed from the write mapping (section BR-011) and
the two report view key lists. Not staged.

### System Control (MENUCTL / MENU16 control 8228)

**Purpose:** Screen header text; control 8228 supplies the batch job queue name.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by SXM674CL | Available (SCSRC) |
| MENU16 | System control lookup (control 8228 -> job queue) | Available (CTLSRC) |
| MSGJOBQ | Confirmation message for submitted job SXM675JQ | Available (CTLSRC) |
| SXM675JQ | Batch job CLP: work member, OPNQRYF filters, calls SXM675/SXM676/SXM677 | Available (staged in the same folder) |
| SXM675 | Collection generator: writes WRKPAY rows | Available (staged in the same folder) |
| SXM676 | Report over WRKPAY view 1 | Not found |
| SXM677 | Report over WRKPAY view 2 | Not found |
| MBRGET / ADDMBR / ZAPMBR | Private work-member utilities | Not found (per batch rules; local copies in _SUBPROGRAMS, library attribution unconfirmed) |
| DATGET / DATCHG / DAT505 / DAT506 / DAT507 / DAT508 / IDATE | Date utilities | Available (CTLSRC) |
| SGM525 | Date format validation | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMEPR | Read (batch; OPNQRYF-filtered) | Not staged |
| SXMSDH | Read (chain) | Not staged |
| SXMSDDL2 | Read (SETLL/READE) | Not staged |
| SXMEAP | Read (chain) | Not staged |
| SPMPYHL3 | Read (chain, double-collection guard) | Not staged |
| SPMPYD | Read (SETLL/READE) | Not staged |
| SGMGRD | Read (chain, grade number) | Not staged |
| WRKPAY | Write (private member; only written file) + read by SXM676/SXM677 views | Not staged |
| MENUCTL | Read | Staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM674' from SXM674CL |
| Access level | Hardcoded as 1 in SXM674CL; changing it requires a source change |
| Write authority | WRKPAY private member only -- no master-file writes |
| Batch execution | No further authorisation inside SXM675JQ/SXM675/SXM676/SXM677 |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 10 elements, 60 characters each);
eight are defined in the staged source (identical message table to the sibling modules).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Exam Year/Month must not be blank." | Exam Period left blank |
| ERR,2 | "Invalid Run at Date entered." | Run at Time given but Run at Date blank, or IDATE says the date does not exist |
| ERR,3 | "Run at Date cannot be before Current Date." | Run at Date earlier than today |
| ERR,4 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Date given, Run at Time = 0 |
| ERR,5 | "Invalid Run at Time entered." | Time outside range, minutes/seconds > 59, or today's run time already passed |
| ERR,6 | "Year/Month must be in YYYYMM format." | SGM525 rejects the converted period date |
| ERR,7 | "'Print For' must not be blank." | Print For left blank |
| ERR,8 | "'Print For' must be '1'-YMS, '2'-Satellite,'3'-Both." | Print For not 1/2/3 |

DAT506 may also return its own year-range error message, which is displayed verbatim.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report programs not staged | SXM676 and SXM677 are absent from the mirror; the two printed reports' content, layout, and totals are Unable to determine from source code (only their WRKPAY view key orders are provable). | BR-012 |
| All master file definitions missing | SXMEPR, SXMSDH, SXMSDDL2, SXMEAP, SPMPYHL3, SPMPYD, SGMGRD, WRKPAY are not staged; field meanings (e.g. SPTSTS '3', SPHCDO, SXPESC, SXPSTS 'V') are inferred from usage. | BR-004, BR-008, BR-009, BR-010 |
| Double-collection guard relies on one chain | The guard chains SPMPYHL3 on the payment reference field (SXPREC); if that field's semantics differ, the guard could miss or over-skip. | BR-009 |
| Orphan work members on failure | No error handler in SXM675JQ: an abnormal end before ZAPMBR leaves a private WRKPAY member behind. | BR-007 |
| SGM525 not staged | The date-format validator is not in the source mirror. | BR-002 |
| Source header typo | SXM674.RPG header says "PROGRAM NAME : SPM674"; the member is SXM674. SXM675.RPG header says "Exam Fee Summary & Details" (its original requirement). | -- |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions and the two report programs** (SXM676, SXM677)
   before migration; half of this module's output is currently undocumented.
2. **Replace the private-member work-file pattern** with a transactional collection table
   keyed by run id, with proper cleanup on failure.
3. **Make the double-collection guard explicit** (e.g. a collected-flag on the payment
   record) instead of inferring it from the payment master chain.
4. **Add batch failure notification** back to the requester.
5. **Replace shared date utilities** with platform-native date handling.
6. **Document the status codes** ('V' void, 'C' confirmed, payment status '3', CDO = 0)
   with the business before re-implementation.

---

*End of SXM674 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\SXM674FM.DSPF*
*Business rules traced to local staged source: SXM674.RPG, SXM674CL.CLP, SXM675.RPG, SXM675JQ.CLP*
*Document standard: Business View v2 | December 2026*