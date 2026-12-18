# SXM674 -- Exam Payment-ExamCde(Af ResultUpd)
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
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
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Exam Payment-ExamCde (After Result Update) module (S488) generates exam fee collection
records by exam code after exam results have been updated. The interactive program
(SXM674 on screen SXM674FM, titled "Exam Fee Collection By Exam Code") collects and
validates a request for one exam period (year/month) and school scope (YMS / satellite /
both); the controller (SXM674CL) submits batch job SXM675JQ, which mints a private work
member of the WRKPAY work file, runs SXM675 to build collection rows from the exam
payment, exam schedule, exam application, and payment master records, then runs two report
programs (SXM676 and SXM677 -- NOT staged) over two keyed views of the same member before
cleaning up.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM674CL.CLP | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ | Controller: auth, job submission |
| SXM674.RPG | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ | Interactive request screen program |
| SXM674FM.DSPF | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ | Request screen (SCRN1) |
| SXM675JQ.CLP | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ | Batch job CLP: work member, OPNQRYF filters, report calls, cleanup |
| SXM675.RPG | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ | Collection generator: writes WRKPAY rows |
| SXM676 / SXM677 | NOT STAGED | Report programs over WRKPAY views (content not determinable) |

### 1.2 Scope

In scope: the request screen and validation, the controller's submission pattern, the
batch generator logic (SXM675), and the work-member lifecycle. Out of scope (not staged):
SXM676/SXM677 report content, and all master/work file definitions.

---

## 2. Program Overview

### 2.1 SXM674CL (Controller, CLP)

Identical pattern to the sibling SXM690CL/SXM672CL controllers (diff-verified; only program
names differ): RTVUSRPRF -> SGM580 (type 'SCH', MINLVL=1, PRGNM 'SXM674'); on failure end
silently. Calls SXM674 (year/month, option, run-at date, run-at time, command key). If the
key returns 'KA', ends. Otherwise reads system control 8228 via MENU16 for the job queue
and submits batch job SXM675JQ (scheduled with SCDDATE/SCDTIME when both run-at values are
non-zero, otherwise immediate), then calls MSGJOBQ 'SXM675JQ'.

### 2.2 SXM674 (Interactive RPG)

- Header: "PROGRAM NAME : SPM674" (source typo; member is SXM674), written 04/01/2016 by
  TAYLH, "Print Sch Exam Collection By Exam/ReceiptSch".
- Files: SXM674FM (WORKSTN, output), MENUCTL (input). No database reads at all.
- Screen loop: formats SCRN1; Cmd01 sets command key 'KA' and ends; period/option/run-at
  validation as per sections 6 and 10; success with Cmd07 sets command key 'KG' and ends.

### 2.3 SXM674FM (Display File)

Same layout as the sibling modules (diff-verified): record SCRN1, 24x80, title "Exam Fee
Collection By Exam Code" at row 2, program id 'SXM674' at row 1. Fields: system date,
Exam Period (6Y 0, "(yyyymm)"), Print For (1A) with description echo and three choices,
Run at Date (8Y 0, "(dd/mm/yyyy)"), Run at Time (6Y 0, "(hh:mm:ss)"), red error line row
20. CF01/CF07/CF02; footer "Cmd 01 = Return" / "Cmd 07 = Accept Print".

### 2.4 SXM675JQ (Batch Job CLP)

- Parameters: year/month (char 6) and option.
- MBRGET mints a unique member name; ADDMBR adds it to WRKPAY; OVRDBF redirects WRKPAY to
  that member (share *YES).
- Builds an OPNQRYF selection over SXMEPR per option -- every variant requires
  SXPESC > 0, SXPPER = period, and SXPSTS <> 'V':
  - Option 1: SXPFID = 0 (facility id passed to SXM675 = 0)
  - Option 2: SXPFID >= 100 (facility id passed = 100)
  - Option 3: any facility (facility id passed = 999)
- Calls SXM675 with (period numeric, facility id). Removes the SXMEPR override.
- Opens WRKPAY twice with OPNQRYF: view WRKPAY1 keyed (KPAIYM, KTRNUM, KPAQTY, KPAINM) ->
  calls SXM676(period); view WRKPAY2 keyed (KPAIYM, KPARAT, KPAQTY, KTRNUM, KPAINM) ->
  calls SXM677(period). Closes each view after its call.
- ZAPMBR deletes the private WRKPAY member; END label removes all overrides (DLTOVR *ALL).

### 2.5 SXM675 (Collection Generator, RPG)

- Header: created 09/10/2015 by TAYLH, "Exam Fee Summary & Details" (original Yamaha
  requirement; the module reuses it for collection-by-exam-code generation).
- Files: MENUCTL, SPMPYHL3 (keyed), SPMPYD (keyed), SXMEAP (keyed), SXMSDH (keyed),
  SXMSDDL2 (keyed), SGMGRD (keyed), SXMEPR (input), WRKPAY (output, keyed, added).
- Parameters: report period (numeric) and facility selector (0 / 100 / 999).
- Main loop: reads the filtered SXMEPR; keeps only records whose facility matches the
  selector (0 -> SXPFID = 0; 100 -> SXPFID >= 100; 999 -> any). On a change of schedule
  batch (SXPEBH) or grade code (SXPGRC) it chains SXMSDH on the batch number and, on a
  hit, runs subroutine PDET21.
- PDET21: SETLL/READE SXMSDDL2 on (batch, grade code). For each detail with status 'C':
  chain SXMEAP on the application number; if found with status 'C': chain SPMPYHL3 on the
  payment reference (SXPREC) -- if a payment header row exists, skip (already paid);
  otherwise require payment status '3' and CDO = 0, then SETLL/READE SPMPYD on
  (payment term, payment number) for the first detail of type 'E' whose detail number
  equals the schedule detail's grade (SXDGRD). Collected amount = detail amount - refund
  amount; collected GST = detail GST - refund GST. Chain SGMGRD on the detail grade to get
  the grade number for the period key (chain miss -> 0). Map all fields and WRITE the
  WRKPAY row, then LEAVE to the next detail.
- All chain misses and status failures silently skip the candidate; no counters or logs.

### 2.6 SXM676 / SXM677 (Report Programs) -- NOT STAGED

Called by SXM675JQ over the two WRKPAY views. Neither program is in the source mirror;
their report content, layout, and totals are Unable to determine from source code. Only
the view key orders are provable (section 2.4).

---

## 3. Functional Specification

### 3.1 Request Screen (SCRN1)

The user enters: Exam Period (yyyymm, mandatory), Print For (1/2/3, mandatory), and
optionally Run at Date/Time. Cmd01 returns without action; Cmd07 accepts.

### 3.2 Validation and Return

Every Enter re-validates period, option, and run-at values; failures display the mapped
message and redisplay. Success with Cmd07 returns command key 'KG'; Cmd01 returns 'KA'.

### 3.3 Job Submission

On 'KG' the controller reads the job queue (control 8228), submits SXM675JQ (scheduled or
immediate), and calls MSGJOBQ 'SXM675JQ'.

### 3.4 Batch Generation

SXM675JQ mints a private WRKPAY member, filters SXMEPR (period, scope, SXPESC > 0,
SXPSTS <> 'V'), calls SXM675 to write one collection row per qualifying candidate
(confirmed schedule detail + confirmed application + not-already-paid + payment status
'3'/CDO 0 + type-'E' fee detail net of refunds).

### 3.5 Batch Reporting and Cleanup

SXM675JQ then calls SXM676 over view 1 and SXM677 over view 2 (content not determinable),
deletes the private member (ZAPMBR), and removes all overrides at the end label.

---

## 4. Logical Application Structure

```
Menu
  -> SXM674CL (controller)
       -> SGM580        (School User auth, MINLVL=1, PRGNM='SXM674')
       -> SXM674        (request screen; returns KA/KG + run-at values)
       -> MENU16        (system control 8228 -> job queue)
       -> SBMJOB SXM675JQ (immediate or SCDDATE/SCDTIME)
            -> SXM675JQ  (MBRGET/ADDMBR/OVRDBF WRKPAY private member)
                 -> SXM675   (generate: SXMEPR -> SXMSDH/SXMSDDL2/SXMEAP/SPMPYHL3/SPMPYD/SGMGRD -> WRKPAY)
                 -> SXM676   (report over WRKPAY view 1 -- NOT STAGED)
                 -> SXM677   (report over WRKPAY view 2 -- NOT STAGED)
                 -> ZAPMBR   (delete private member)
       -> MSGJOBQ       (confirmation 'SXM675JQ')
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM674CL authenticates via SGM580; failure ends silently.
2. SXM674 opens SCRN1; the user enters period, scope, and optional run-at values.
3. Cmd01 exits with 'KA'; Cmd07 validates and exits with 'KG'.
4. The controller submits SXM675JQ and confirms via MSGJOBQ.
5. In batch: mint private WRKPAY member -> filter SXMEPR -> SXM675 generates collection
   rows -> SXM676/SXM677 print -> ZAPMBR cleanup -> DLTOVR *ALL.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

Interactive program (SXM674) -- identical decision table to the sibling modules:

| Decision | Condition | True | False |
|---|---|---|---|
| Auth gate | SGM580 CANCOD = 'OK' | Call SXM674 | End silently |
| Return vs submit | Command key = 'KA' | End (no submission) | Continue to submission |
| Period blank | YYMM = 0 | ERR,1; redisplay | Convert and validate |
| Period format | SGM525 returns 'Y' | ERR,6; redisplay | Continue |
| Period year | DAT506 returns 'Y' | Show DAT506 message; redisplay | Continue |
| Option blank / invalid | WOPT blank or not 1/2/3 | ERR,7 / ERR,8; redisplay | Set WDESC; continue |
| Run-at skip | Run-at date = 0 AND time = 0 | Skip to submit | Validate run-at |
| Run-at checks | Date/time invalid, past, or today-and-passed | ERR,2/3/4/5; redisplay | Continue to submit |

Batch generator (SXM675) decisions:

| Decision | Condition | Action |
|---|---|---|
| Facility match | Selector 0 -> SXPFID = 0; 100 -> SXPFID >= 100; 999 -> any | Process record; else skip |
| Batch/grade change | SXPEBH or SXPGRC differs from previous | Chain SXMSDH; on hit run PDET21 |
| Detail status | SXDSTS = 'C' | Process; else skip |
| Application | SXMEAP found AND SXESTS = 'C' | Process; else skip |
| Already paid | SPMPYHL3 found on payment reference | Skip candidate (no double collection) |
| Payment gate | SPTSTS = '3' AND SPHCDO = 0 | Proceed; else skip (indicator 15) |
| Fee detail | SPDTYP = 'E' AND SPDNUM = SXDGRD | Compute net amount/GST, write row, LEAVE |
| Grade chain | SGMGRD found | Period key = SXMNUM; miss -> 0 |

---

## 7. State Transitions

The interactive module is stateless between sessions (screen cycle only, as siblings). The
batch run has a work-member lifecycle:

| State | Trigger | Next State |
|---|---|---|
| No member | Job start | MBRGET/ADDMBR -> private member exists |
| Member exists, generating | SXM675 runs | Rows written; reports run |
| Reports done | SXM676/SXM677 return | ZAPMBR -> member deleted |
| Job end | END label | DLTOVR *ALL -> job ends |
| Abnormal end before ZAPMBR | Any job failure | Member may be orphaned (no handler) |

---

## 8. Business Rules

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

## 9. User Stories

### US-001 | Secure access to the exam fee collection generator

**As a** school administration user
**I want to** open the Exam Payment-ExamCde module only if I am a registered School User
with sufficient access level
**So that** fee collection data can only be generated by authorised staff.

**Acceptance Criteria:**

- [ ] SXM674CL retrieves the signed-on user profile and calls SGM580 with type 'SCH',
      minimum level 1, and program name 'SXM674'.
- [ ] If SGM580 returns a cancel code other than 'OK', the module ends silently and no
      screen is shown.
- [ ] If authorised, SXM674 is called and screen SCRN1 opens.

Source: SXM674CL.CLP (SGM580 gate pattern, &PRGNM VALUE('SXM674'), &MINLVL VALUE(1)).

### US-002 | Request fee collection generation for one exam period and school scope

**As a** school administration user
**I want to** generate exam fee collection records for a specific exam period, limited to
YMS schools, satellite schools, or both
**So that** exam fees are collected per exam code after results are updated.

**Acceptance Criteria:**

- [ ] The screen requires Exam Period in yyyymm format; a blank entry is rejected with
      "Exam Year/Month must not be blank."
- [ ] An invalid period is rejected with "Year/Month must be in YYYYMM format." or the
      year-range message from the date validation utility.
- [ ] 'Print For' must be 1 (Only YMS Schools), 2 (Only Satellite Schools), or 3 (Both);
      blank or other values are rejected with the corresponding message.
- [ ] On Cmd07 (Accept) the controller submits batch job SXM675JQ; the batch job selects
      exam payment records for the entered period with facility scope per the option,
      exam count greater than zero, and status not 'V' (void excluded).
- [ ] Cmd01 (Return) exits without submitting any job.

Source: SXM674.RPG lines 82-155; SXM674CL.CLP (submission block); SXM675JQ.CLP lines
16-43 (selection strings include "(SXPESC *GT 0)" and "(SXPSTS *NE \"V\")"); SXM675.RPG
lines 86-93 (in-program facility match).

### US-003 | Schedule the batch run for a future date and time

**As a** school administration user
**I want to** optionally schedule the batch run at a specific date and time
**So that** collection generation happens after the day's result updates complete.

**Acceptance Criteria:**

- [ ] Leaving both Run at Date and Run at Time blank submits the job immediately.
- [ ] A Run at Time without a Run at Date is rejected ("Invalid Run at Date entered.").
- [ ] A Run at Date before the current date is rejected ("Run at Date cannot be before
      Current Date."); a non-existent date is rejected with the same invalid-date message.
- [ ] A Run at Time of 0 with a date given is rejected ("Run at Time can only be 0 if the
      Run at Date is blank."); a time outside 00:00:00-23:59:59 is rejected ("Invalid Run
      at Time entered."); if the date is today the time must be later than the current
      system time.
- [ ] When both are filled, the SBMJOB carries SCDDATE/SCDTIME so the job is scheduled.

Source: SXM674.RPG lines 156-263; SXM674CL.CLP (SBMJOB with SCDDATE/SCDTIME branch).

### US-004 | Generate collection rows and receive the two collections reports

**As a** finance user
**I want to** have confirmed exam candidates' fees collected into a work file and printed
on two reports, without ever double-charging an already-paid candidate
**So that** exam fee collection by exam code is complete and accurate.

**Acceptance Criteria:**

- [ ] The batch job mints a private WRKPAY work member (MBRGET/ADDMBR) and overrides
      WRKPAY to it, so concurrent runs do not share rows.
- [ ] For each selected payment record the program chains the exam schedule batch header
      and reads its schedule details; only details with status 'C' are processed.
- [ ] Only schedule details whose exam application exists with status 'C' generate rows.
- [ ] A candidate whose payment header already exists on the payment reference is skipped
      (no double collection); otherwise the payment header must have status '3' and CDO = 0.
- [ ] The collected amount is the payment detail of type 'E' (exam) matching the schedule
      detail's grade, minus the refund amount; collected GST is the detail GST minus the
      refund GST; one WRKPAY row is written with student, exam, and centre context.
- [ ] Report programs SXM676 and SXM677 then run over two keyed views of the WRKPAY
      member (keys: period/student-number/centre/sub-batch and
      period/facility-id/centre/student-number/sub-batch). Their report content is Unable
      to determine from source code (programs not staged).
- [ ] After the reports, the private member is deleted (ZAPMBR) and all overrides removed
      (DLTOVR *ALL).

Source: SXM675JQ.CLP lines 12-14, 40-63; SXM675.RPG lines 86-167.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Payment-ExamCde(Af ResultUpd) (SXM674CL / SXM674 + batch chain SXM675JQ / SXM675 / SXM676 / SXM677)
> **Physical Files:** SXMEPR, SXMSDH, SXMSDDL2, SXMEAP, SPMPYHL3, SPMPYD, SGMGRD, WRKPAY, MENUCTL (none staged except MENUCTL usage)

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Payment Record | SXMEPR | Unable to determine from source code | Period + Facility Id (+ others per OPNQRYF usage) | Run driver: selects which periods/facilities generate collections |
| Exam Schedule Batch Header | SXMSDH | Unable to determine from source code | Schedule Batch Number (SXPEBH, chained) | Confirms the payment record's schedule batch exists |
| Exam Schedule Detail | SXMSDDL2 | Unable to determine from source code | Schedule Batch + Grade Code (SETLL/READE) | Supplies confirmed (status 'C') detail rows with application number and grade |
| Exam Application | SXMEAP | Unable to determine from source code | Application Number (SXDAP#, chained) | Confirms the candidate application (status 'C') |
| Payment Header | SPMPYHL3 | Unable to determine from source code | Payment Reference (SXPREC, chained) | Double-collection guard; supplies status '3' / CDO = 0 gate and student/term context |
| Payment Detail | SPMPYD | Unable to determine from source code | Payment Term + Number (SETLL/READE) | Source of the exam fee amount (type 'E'), refund, and GST |
| Exam Grade Master | SGMGRD | Unable to determine from source code | Grade (SXDGRD, chained) | Resolves the grade number used in the collection row's period key |
| Exam Fee Collection Work File | WRKPAY | Unable to determine from source code | Keyed; two report view key orders provable | The ONLY written file: collection rows per qualifying candidate |
| System Control | MENUCTL | Unable to determine from source code | Control number | Screen header text; control 8228 supplies the batch job queue |

### 9A.2 Entity Definitions

#### 9A.2.1 Exam Payment Record (SXMEPR)

**Purpose:** Drives the generation run. Read-only, via OPNQRYF overlay filtered by period,
facility scope, SXPESC > 0, and SXPSTS <> 'V'. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Exam Period | SXPPER | Numeric (6) | Year/month selection key |
| Facility Id | SXPFID | Numeric (3) | 0 = YMS, >= 100 = satellite (selection + row field KPARAT) |
| Centre Number | SXPSTR | Numeric | Copied to row field KPAQTY |
| Exam Count | SXPESC | Numeric | Selection requires > 0 |
| Status | SXPSTS | Character (1) | 'V' = void, excluded from selection |
| Schedule Batch | SXPEBH | Numeric | Chains the schedule batch header |
| Grade Code | SXPGRC | Character | Schedule detail key part |
| Sub-Batch | SXSBCH | Numeric | Copied to row field KPAINM |
| Payment Reference | SXPREC | Numeric | Chains the payment header (guard) |

#### 9A.2.2 Exam Schedule Batch Header (SXMSDH) / Schedule Detail (SXMSDDL2)

**Purpose:** Provide the confirmed schedule context. Detail status 'C' is processed; the
detail carries the application number and grade used downstream. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Detail Status | SXDSTS | Character (1) | 'C' = confirmed, only these processed |
| Application Number | SXDAP# | Numeric | Chains the exam application; row field KCLNUM |
| Detail Grade | SXDGRD | Numeric | Matches payment detail number; chains grade master; row field KPANUM |

#### 9A.2.3 Exam Application (SXMEAP)

**Purpose:** Confirms the candidate application (status 'C'). Not staged.

#### 9A.2.4 Payment Header (SPMPYHL3) / Payment Detail (SPMPYD)

**Purpose:** Guard + money source. Header chained on the payment reference: existing row =
skip; otherwise status '3' and CDO = 0 required. Detail: first type 'E' row whose number
equals the detail grade; collected amount = amount - refund; collected GST = GST - refund
GST. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Payment Status | SPTSTS | Character (1) | '3' required to proceed |
| CDO Field | SPHCDO | Numeric | 0 required to proceed |
| Student Type | STTYPE | Character | Row field KTTYPE |
| Student Number | STNUMB | Numeric | Row field KTNUMB |
| Student Term/Name Number | STNNUM | Numeric | Row field KTRNUM |
| Payment Term / Number | SPHTRM / SPHNUM | Numeric | Row fields KPATRM / KPAPNM |
| Payment Date | SPHDAT | Numeric | Row field KPACSD |
| Detail Type | SPDTYP | Character (1) | 'E' = exam fee detail |
| Detail Amount / Refund | SPDAMT / SPRFAM | Numeric | Collected amount = difference |
| Detail GST / Refund GST | SPDGST / SPRFGS | Numeric | Collected GST = difference |

(Field semantics are inferred from usage; layouts are Unable to determine from source code.)

#### 9A.2.5 Exam Grade Master (SGMGRD)

**Purpose:** Chains on the schedule detail's grade; the grade number (SXMNUM) becomes the
collection row's period key (KPAIYM); a chain miss stores 0. Not staged.

#### 9A.2.6 Exam Fee Collection Work File (WRKPAY)

**Purpose:** The only file written in this module. SXM675 writes one keyed row per
qualifying candidate into a private member; SXM676 and SXM677 (not staged) read it through
two OPNQRYF views. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Period Key | KPAIYM | Numeric | From the grade master's grade number (or 0) |
| Student Type | KTTYPE | Character | From the payment header |
| Student Number | KTNUMB | Numeric | From the payment header |
| Facility Id | KPARAT | Numeric | From the payment record |
| Payment Term / Number | KPATRM / KPAPNM | Numeric | From the payment header |
| Payment Date | KPACSD | Numeric | From the payment header |
| Sub-Batch | KPAINM | Numeric | From the payment record |
| Application Number | KCLNUM | Numeric | From the schedule detail |
| Grade Number | KPANUM | Numeric | From the schedule detail |
| Centre Number | KPAQTY | Numeric | From the payment record |
| Collected Amount | KPATUT | Numeric | Fee detail amount minus refund |
| Collected GST | KPAGST | Numeric | Detail GST minus refund GST |

Provable report view key orders: view 1 = (KPAIYM, KTRNUM, KPAQTY, KPAINM) for SXM676;
view 2 = (KPAIYM, KPARAT, KPAQTY, KTRNUM, KPAINM) for SXM677.

#### 9A.2.7 System Control (MENUCTL)

**Purpose:** Screen header text; control 8228 holds the batch job queue name (read by the
controller via MENU16). File definition not staged.

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Record | Exam Schedule Batch Header | SXMEPR -> SXMSDH | Many-to-one | Confirmed (usage) | Chain on the payment record's schedule batch number; miss skips the record. |
| R-002 | Exam Schedule Batch Header | Exam Schedule Detail | SXMSDH -> SXMSDDL2 | One-to-many | Confirmed (usage) | SETLL/READE by batch + grade code. |
| R-003 | Exam Schedule Detail | Exam Application | SXMSDDL2 -> SXMEAP | Many-to-one | Confirmed (usage) | Chain on the application number; status 'C' required. |
| R-004 | Exam Payment Record | Payment Header | SXMEPR -> SPMPYHL3 | Many-to-one | Confirmed (usage) | Chain on the payment reference; existence = skip (double-collection guard). |
| R-005 | Payment Header | Payment Detail | SPMPYHL3 -> SPMPYD | One-to-many | Confirmed (usage) | SETLL/READE by term + number; first type 'E' detail matching the grade is used. |
| R-006 | Exam Schedule Detail | Exam Grade Master | SXMSDDL2 -> SGMGRD | Many-to-one | Confirmed (usage) | Chain on the detail grade; grade number feeds the row's period key. |
| R-007 | Fee Collection Work File | (reports) | WRKPAY -> SXM676 / SXM677 | One-to-many views | Confirmed (key order only) | Two OPNQRYF views feed the two report programs; report content Unable to determine from source code. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Private work member | Every run mints a unique WRKPAY member (MBRGET/ADDMBR/OVRDBF) and deletes it at the end (ZAPMBR); DLTOVR *ALL runs at the job end label even on the failure path, but ZAPMBR is skipped if the job abends earlier -- orphan members possible. |
| Guard-before-write | Double collection is prevented by chaining the payment header on the payment reference before any write. |
| Status gates | Four status gates in sequence: record not 'V', detail 'C', application 'C', payment status '3' with CDO = 0. |
| Net-of-refund amounts | Collected amount and GST are stored net of refunds at generation time. |
| Only written file | WRKPAY is the sole database write in the module; all other access is read/chain. |

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_RECORD {
        numeric ExamPeriod "SXPPER"
        numeric FacilityId "SXPFID, 0=YMS 100+=satellite"
        numeric CentreNumber "SXPSTR"
        numeric ExamCount "SXPESC, selection requires gt 0"
        string Status "SXPSTS, V excluded"
        numeric ScheduleBatch "SXPEBH"
        string GradeCode "SXPGRC"
        numeric SubBatch "SXSBCH"
        numeric PaymentReference "SXPREC"
    }
    EXAM_SCHEDULE_BATCH_HEADER {
        numeric ScheduleBatch "key, chained on SXPEBH"
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBatch "part of key"
        string GradeCode "part of key"
        string DetailStatus "SXDSTS, C processed"
        numeric ApplicationNumber "SXDAP#"
        numeric DetailGrade "SXDGRD"
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber "key, chained on SXDAP#"
        string ApplicationStatus "SXESTS, C processed"
    }
    PAYMENT_HEADER {
        numeric PaymentReference "key, chained on SXPREC"
        string PaymentStatus "SPTSTS, 3 required"
        numeric CdoField "SPHCDO, 0 required"
        string StudentType "STTYPE"
        numeric StudentNumber "STNUMB"
        numeric StudentTermName "STNNUM"
        string PaymentTerm "SPHTRM"
        numeric PaymentNumber "SPHNUM"
        numeric PaymentDate "SPHDAT"
    }
    PAYMENT_DETAIL {
        string PaymentTerm "part of key"
        numeric PaymentNumber "part of key"
        string DetailType "SPDTYP, E = exam"
        numeric DetailNumber "SPDNUM, equals detail grade"
        numeric DetailAmount "SPDAMT, minus refund"
        numeric DetailGst "SPDGST, minus refund gst"
        numeric RefundAmount "SPRFAM"
        numeric RefundGst "SPRFGS"
    }
    EXAM_GRADE_MASTER {
        numeric Grade "key, chained on SXDGRD"
        numeric GradeNumber "SXMNUM, used in period key"
    }
    FEE_COLLECTION_ROW {
        numeric PeriodKey "KPAIYM, from grade number"
        string StudentType "KTTYPE"
        numeric StudentNumber "KTRNUM"
        numeric FacilityId "KPARAT"
        string PaymentTerm "KPATRM"
        numeric PaymentNumber "KPAPNM"
        numeric PaymentDate "KPACSD"
        numeric SubBatch "KPAINM"
        numeric ApplicationNumber "KCLNUM"
        numeric GradeNumber "KPANUM"
        numeric CentreNumber "KPAQTY"
        numeric CollectedAmount "KPATUT"
        numeric CollectedGst "KPAGST"
    }
    EXAM_PAYMENT_RECORD }o--|| EXAM_SCHEDULE_BATCH_HEADER : "batch number chains header"
    EXAM_SCHEDULE_BATCH_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "batch has details by grade code"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "application number confirms candidate"
    EXAM_PAYMENT_RECORD }o--|| PAYMENT_HEADER : "payment reference guards double collection"
    PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "term and number hold fee details"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_GRADE_MASTER : "detail grade resolves grade number"
    PAYMENT_HEADER ||--o| FEE_COLLECTION_ROW : "qualifying candidate writes one row"
    PAYMENT_DETAIL ||--o| FEE_COLLECTION_ROW : "exam fee detail supplies the amount"
```

---

## 10. Validation Rules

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

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Generation request | Screen transaction | Captures period, scope, optional schedule; returns KA/KG |
| Batch job SXM675JQ | Submitted job | Generates collection rows and runs the two reports |
| Exam fee collection row | Work-file record | One row per qualifying candidate in the private WRKPAY member |
| Collections reports | Printed reports (SXM676/SXM677) | Content Unable to determine from source code (programs not staged) |

---

## 12. Database Analysis

### 12.1 SXMEPR (Exam Payment Record)

Read-only in batch via OPNQRYF overlay. Selection per option: facility filter (SXPFID = 0 /
>= 100 / any) AND SXPESC > 0 AND SXPPER = period AND SXPSTS <> 'V'. Fields used: SXPPER,
SXPFID, SXPSTR, SXPEBH, SXPGRC, SXSBCH, SXPREC, SXPESC, SXPSTS. Full layout: Unable to
determine from source code (file not staged).

> **Figure 4 -- ERD** (see section 9A.5 for the mermaid source)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 SXMSDH / SXMSDDL2 (Exam Schedule)

SXMSDH chained on the batch number; SXMSDDL2 read by (batch, grade code). Fields used:
SXDSTS ('C'), SXDAP#, SXDGRD. Not staged.

### 12.3 SXMEAP (Exam Application)

Chained on the application number; status SXESTS 'C' required. Not staged.

### 12.4 SPMPYHL3 / SPMPYD (Payment Master)

SPMPYHL3 chained on the payment reference (guard + status/CDO gate + student/term context).
SPMPYD read by (term, number); type-'E' detail matching the grade supplies the net amount
and GST. Not staged.

### 12.5 SGMGRD (Exam Grade Master)

Chained on the detail grade; SXMNUM feeds the row period key. Not staged.

### 12.6 WRKPAY (Exam Fee Collection Work File)

The only written file. Keyed output in SXM675; read by the two report views. Fields per
section 9A.2.6. Not staged.

### 12.7 MENUCTL (System Control)

Screen header text; control 8228 = job queue (via MENU16). File definition not staged.

---

## 13. Data Flow

1. User keystrokes -> SXM674 validation -> command key + run-at values -> SXM674CL.
2. SXM674CL -> MENU16 (control 8228) -> job queue -> SBMJOB(SXM675JQ, period char +
   option).
3. SXM675JQ -> MBRGET/ADDMBR/OVRDBF -> private WRKPAY member; OPNQRYF selection ->
   SXMEPR overlay -> SXM675(period, facility selector).
4. SXM675 -> SXMEPR read -> chains (SXMSDH, SXMSDDL2, SXMEAP, SPMPYHL3, SPMPYD, SGMGRD)
   -> WRKPAY row writes.
5. SXM675JQ -> WRKPAY view 1 -> SXM676; WRKPAY view 2 -> SXM677; ZAPMBR; DLTOVR *ALL.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (SXM674FM)

Same layout as the sibling modules (diff-verified): program id 'SXM674' row 1; title
"Exam Fee Collection By Exam Code" row 2; system date row 1 col 70; time row 2 col 70;
Exam Period row 7 col 30 ("(yyyymm)"); Print For row 9 col 30 with description echo row 9
col 38 and three blue choice lines rows 11-13; Run at Date row 16 col 38
("(dd/mm/yyyy)"); Run at Time row 18 col 38 ("(hh:mm:ss)"); red error line row 20 col 11;
menu control fields rows 1/21; CF01/CF07/CF02 with footer "Cmd 01 = Return" / "Cmd 07 =
Accept Print".

---

## 15. Reports

### 15.1 Collections Reports (SXM676 and SXM677) -- NOT STAGED

Two report programs are called by SXM675JQ over two OPNQRYF views of the WRKPAY member:

| Report | View | Key order (provable) | Content |
|---|---|---|---|
| SXM676 | WRKPAY1 | KPAIYM, KTRNUM, KPAQTY, KPAINM | Unable to determine from source code |
| SXM677 | WRKPAY2 | KPAIYM, KPARAT, KPAQTY, KTRNUM, KPAINM | Unable to determine from source code |

No printer files are staged for these programs; the generated WRKPAY data (the module's
durable output) is documented in section 9A.2.6.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM674CL | SGM580 | School User auth (SCH, MINLVL=1, PRGNM='SXM674') | Available (SCSRC) |
| SXM674CL | SXM674 | Request screen | Available (staged, same folder) |
| SXM674CL | MENU16 | System control 8228 -> job queue | Available (CTLSRC) |
| SXM674CL | SXM675JQ (via SBMJOB) | Batch generation job | Available (staged, same folder) |
| SXM674CL | MSGJOBQ | Submission confirmation | Available (CTLSRC) |
| SXM674 | DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE | Date utilities | Available (CTLSRC) |
| SXM674 | SGM525 | Date format validation | Not found |
| SXM675JQ | MBRGET / ADDMBR / ZAPMBR | Private WRKPAY member lifecycle | Not found (per batch rules; local copies in _SUBPROGRAMS, library attribution unconfirmed) |
| SXM675JQ | SXM675 | Collection generator | Available (staged, same folder) |
| SXM675JQ | SXM676 | Report over WRKPAY view 1 | Not found |
| SXM675JQ | SXM677 | Report over WRKPAY view 2 | Not found |
| SXM675 | DAT507, DAT508 | Date conversion (INIT) | Available (CTLSRC) |

### 16.2 Display Files

| File | Records | Used by |
|---|---|---|
| SXM674FM | SCRN1 | SXM674 (EXFMT) |

---

## 17. Error Handling

- Interactive validation errors display on the SCRN1 error line; the screen redisplays.
- Auth failure ends the controller silently.
- Batch: no monitor/block boundaries; chain misses and status failures skip silently.
  SXM675JQ has no error handler: an abnormal end before ZAPMBR can orphan the private
  WRKPAY member (DLTOVR *ALL still runs at the END label).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 with MINLVL=1 and PRGNM='SXM674' from SXM674CL |
| Access level | Hardcoded 1 in SXM674CL |
| Write authority | WRKPAY private member only -- no master-file writes |
| Batch | No further authorisation inside SXM675JQ/SXM675/SXM676/SXM677 |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM674CL controller]
    CLP --> AUTH[SGM580 auth gate]
    CLP --> RPG[SXM674 interactive screen program]
    RPG --> DATEUTILS[DATGET DATCHG DAT505 DAT506 DAT507 DAT508 IDATE SGM525]
    CLP --> M16[MENU16 control 8228]
    CLP --> JOB[SBMJOB SXM675JQ]
    JOB --> JQCLP[SXM675JQ batch CLP]
    JQCLP --> MBRU[MBRGET ADDMBR ZAPMBR member utilities]
    JQCLP --> GEN[SXM675 collection generator]
    GEN --> FILES[(SXMEPR SXMSDH SXMSDDL2 SXMEAP SPMPYHL3 SPMPYD SGMGRD WRKPAY)]
    JQCLP --> R676[SXM676 report view 1 NOT STAGED]
    JQCLP --> R677[SXM677 report view 2 NOT STAGED]
    CLP --> MSG[MSGJOBQ confirmation]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM674CL | Controller |
| 1 | SXM674 | Interactive screen |
| 1 | SXM675JQ | Batch job entry |
| 2 | SXM675 | Collection generator |
| 2 | SXM676 / SXM677 | Reports (not staged) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM674CL] --> RPG[SXM674]
    CLP --> M16[MENU16]
    CLP --> MSGJOBQ[MSGJOBQ]
    CLP --> SGM580[SGM580]
    RPG --> DSPF[SXM674FM SCRN1]
    RPG --> MENUCTL[MENUCTL]
    RPG --> DAT[Date utilities]
    JQCLP[SXM675JQ] --> MBRU[MBRGET ADDMBR ZAPMBR]
    JQCLP --> GEN[SXM675]
    GEN --> SXMEPR[(SXMEPR)]
    GEN --> SXMSDH[(SXMSDH)]
    GEN --> SXMSDDL2[(SXMSDDL2)]
    GEN --> SXMEAP[(SXMEAP)]
    GEN --> SPMPYHL3[(SPMPYHL3)]
    GEN --> SPMPYD[(SPMPYD)]
    GEN --> SGMGRD[(SGMGRD)]
    GEN --> WRKPAY[(WRKPAY)]
    JQCLP --> R676[SXM676 NOT STAGED]
    JQCLP --> R677[SXM677 NOT STAGED]
    R676 -.reads view.-> WRKPAY
    R677 -.reads view.-> WRKPAY
```

---

## 21. Logical Architecture

- Presentation layer: SXM674FM SCRN1 driven by SXM674 (OPM RPG, fixed-format).
- Control layer: SXM674CL (CLP) -- auth, parameter passing, job submission.
- Batch layer: SXM675JQ (member lifecycle + query overlays) + SXM675 (generator) +
  SXM676/SXM677 (reports, not staged).
- Data layer: SXMEPR/SXMSDH/SXMSDDL2/SXMEAP/SPMPYHL3/SPMPYD/SGMGRD (reads), WRKPAY (the
  only write), MENUCTL (control).
- The two layers communicate only through SBMJOB parameters (period char, option char).

---

## 22. Diagram Index

| Figure | File | Location in this doc |
|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | Sections 12.1 and 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- SXM674 is the standard single-screen validation loop (diff-identical to siblings).
- SXM675 is the complex member: a 6-file nested chain/read trace with four status gates
  and a field-mapping write, all skip-on-miss (no diagnostics).
- SXM675JQ mixes three responsibilities: member lifecycle, query overlays, and report
  orchestration.

### 23.2 Notable Patterns

- Private-member work-file pattern (MBRGET/ADDMBR/OVRDBF ... ZAPMBR/DLTOVR) shared with
  other batch families (e.g. SXM589CL).
- Double-collection guard by chained existence check rather than a collected flag.
- Net-of-refund storage: refunds are subtracted at generation time, not at report time.
- Facility selector convention 0 / 100 / 999 mirrors the sibling modules' 000 / 100+ / all.

### 23.3 Missing Documentation

- SXM676 and SXM677 (the two report programs) are not staged -- the module's printed
  output is undocumented.
- All nine data file definitions are not staged.
- SGM525 is not in the source mirror.
- Menu option number not confirmed from source code.

### 23.4 Commented-out / removed code

- SXM674.RPG line 76 and 264: START/SKIP tag lines carry column-7 markers as in the
  siblings (same treatment: tag structure taken as-is from source).
- SXM674.RPG header says "PROGRAM NAME : SPM674" -- source typo; member is SXM674.
- SXM675.RPG header requirement line says "Exam Fee Summary & Details" -- the program's
  original requirement; it is reused here for collection-by-exam-code generation.
- No column-7 '-' commented-out code blocks were found in the staged members.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SXMEPR | Exam payment records (run driver, read) | Not found |
| SXMSDH | Exam schedule batch header (read) | Not found |
| SXMSDDL2 | Exam schedule detail (read) | Not found |
| SXMEAP | Exam application (read) | Not found |
| SPMPYHL3 | Payment header (read, guard) | Not found |
| SPMPYD | Payment detail (read, amount source) | Not found |
| SGMGRD | Exam grade master (read) | Not found |
| WRKPAY | Collection work file (WRITE, private member) | Not found |
| MENUCTL | System control / screen text (read) | Available (staged in _SUBPROGRAMS usage) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SXM674CL | Controller | Available |
| SXM674 | Interactive screen program | Available |
| SXM675JQ | Batch job CLP | Available (staged in the same folder) |
| SXM675 | Collection generator | Available (staged in the same folder) |
| SXM676 | Report view 1 | Not found |
| SXM677 | Report view 2 | Not found |
| SGM580 | Auth gate | Available (SCSRC) |
| MENU16 | Control lookup | Available (CTLSRC) |
| MSGJOBQ | Job confirmation | Available (CTLSRC) |
| MBRGET / ADDMBR / ZAPMBR | Member utilities | Not found |
| DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE | Date utilities | Available (CTLSRC) |
| SGM525 | Date format validation | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM674FM | Available (staged) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none staged; SXM676/SXM677 printer files unknown) | Not found |

### A.5 Summary

9 database files (8 not staged; WRKPAY is the only write), 15+ programs (6 not found:
SXM676, SXM677, MBRGET, ADDMBR, ZAPMBR, SGM525), 1 display file, 0 staged printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM674CL.CLP | 75 | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ |
| SXM674.RPG | 289 | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ |
| SXM674FM.DSPF | 73 | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ |
| SXM675JQ.CLP | 63 | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ |
| SXM675.RPG | 171 | 01_SOURCE_FILE\SXM674_Exam_Payment_By_ExamCode_After_Result\ |

Full text in the staged source folder. SXM676/SXM677 are NOT staged.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md and S451_S500_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SXM674CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Auth (SCH, MINLVL=1, PRGNM='SXM674') | BIBASSRC/SCSRC (Available) |
| SXM674 | Request screen | This folder (Available) |
| MENU16 | Control 8228 -> job queue | CTLSRC (Available) |
| SXM675JQ (SBMJOB) | Batch generation job | This folder (Available) |
| MSGJOBQ | Confirmation | CTLSRC (Available) |

### SXM674.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATGET / DATCHG | System date retrieval/conversion | CTLSRC (Available) |
| DAT507 / DAT508 | Date format conversion | CTLSRC (Available) |
| SGM525 | Period date format validation | Not found |
| DAT506 / DAT505 / IDATE | Run-at date validation | CTLSRC (Available) |

### SXM675JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Mint unique member name | Not found |
| ADDMBR | Add WRKPAY member | Not found |
| SXM675 | Collection generator | This folder (Available) |
| SXM676 | Report over WRKPAY view 1 | Not found |
| SXM677 | Report over WRKPAY view 2 | Not found |
| ZAPMBR | Delete WRKPAY member | Not found |

### SXM675.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT507 / DAT508 | Date conversion (INIT) | CTLSRC (Available) |

---

*End of SXM674 Complete Functional Specification -- Business View v2.0*
*Traced to local staged source: SXM674CL.CLP, SXM674.RPG, SXM674FM.DSPF, SXM675JQ.CLP, SXM675.RPG*
*Document standard: Business View v2 | December 2026*