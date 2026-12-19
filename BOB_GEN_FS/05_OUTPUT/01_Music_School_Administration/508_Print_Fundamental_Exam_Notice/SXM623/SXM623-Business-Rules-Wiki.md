# Print Fundamental Exam Notice
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints and behaviour of the
Print Fundamental Exam Notice module (S508, controller SXM623CL, program
SXM623, display file SXM623FM, batch job SXM618JQ, batch program SXM618,
notice form SXM618IP) in plain business language. It is intended for business
stakeholders, system analysts, testers and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked
"Unable to determine from source code" indicate areas where the staged source
does not provide sufficient evidence.

This module lets examination staff enter the examination date, code, centre,
grade and reporting time for a Fundamental exam, validate them, stage the
eligible applications in a work file, and submit a batch job that prints one
exam notice per application.

---

## Module Metadata

| Field | Value |
|---|---|
| Module | Print Fundamental Exam Notice (S508) |
| Primary Program | SXM623 |
| Controller | SXM623CL |
| Display File | SXM623FM (single screen) |
| Batch Job | SXM618JQ (CL) |
| Batch Program | SXM618 |
| Notice Form | SXM618IP (print file, duplex) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination / school administration staff |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Exam Store, Cmd 04 Srch Exam, Cmd 05 Print Notice |

---

## 1. Access and Authorisation

| ID | Rule | Evidence |
|---|---|---|
| AU-1 | Before the screen is displayed, the controller SXM623CL retrieves the user profile (RTVUSRPRF) and calls the central authorisation program SGM580 with the school environment code 'SCH', the user, the menu authority level, the program name 'SXM623', the school number and the special level. | SXM623CL |
| AU-2 | If the cancel code returned by SGM580 is anything other than 'OK', the controller ends the program immediately and the user is returned to the calling menu. | SXM623CL (IF &CANCOD *NE 'OK' -- END) |
| AU-3 | The program name passed to SGM580 is the module's own name 'SXM623', so authorisation is maintained per program. | SXM623CL (PRGNM) |

SGM580 is an available shared utility (confirmed present in the system).

---

## 2. Screen Entry and Searches

| ID | Rule | Evidence |
|---|---|---|
| SC-1 | The screen has a single entry panel: Examination Date, Examination Code, Examination Centre (school/store), Examination Grade and Reporting Time (in minutes). | SXM623FM |
| SC-2 | Command 02 (Srch Exam Store) calls the store search program SGM526 so the user can look up the examination centre code. | SXM623.RPG |
| SC-3 | Command 04 (Srch Exam) calls the exam search program SXM505 so the user can look up valid examination codes. | SXM623.RPG |
| SC-4 | Command 05 (Print Notice) performs validation and starts the print process. | SXM623FM |

---

## 3. Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | Examination centre (school/store) is required. |
| V-2 | ERR2 | The examination centre must exist in the store master. Unknown centres are rejected. |
| V-3 | ERR3 | Examination date is required and must be in valid format. |
| V-4 | ERR4 | Examination date must be valid according to the date validity programs SGM525 / SST510. |
| V-5 | ERR7 | Examination code is required. |
| V-6 | ERR8 | The examination code must exist; the exam must be a Fundamental exam (base number 104). Exams of any other base are rejected (ERR29 is the base-number rejection; see V-10). |
| V-7 | ERR30 | The examination grade (GCODE) must be entered and must be found in the grade master (SGMGRDL1). |
| V-8 | ERR31 | The entered grade must match the exam -- the grade is chained against the grade master and the match is verified against the exam. |
| V-9 | ERR32 | A second grade/exam consistency check; the exact boundary between ERR30, ERR31 and ERR32 follows the display-file messages and the three chained checks in source. |
| V-10 | ERR29 | The exam base number must be 104 (Fundamental). Any other base number is rejected. The business meaning of base 104 beyond "Fundamental" is not defined in the staged source. |
| V-11 | ERR33 | Reporting time is required. |
| V-12 | ERR34 | Reporting time must be a whole number between 1 and 60 minutes. |

Validation messages are displayed on the screen next to the affected field.
The exact wording of each message text is not preserved in the staged RPG and
is therefore not reproduced here.

---

## 4. Staging Applications in the Work File

| ID | Rule | Evidence |
|---|---|---|
| ST-1 | On successful validation, SXM623 stages the eligible applications: it reads the application records in file SXMEAPL4 keyed by school (STRNO) + period (YYMM) + grade (GRDNO) and, for each record whose application status SXESTS is 'S', writes the application number (WXEAP#) into the work file WRKEXM. | SXM623.RPG |
| ST-2 | The work file WRKEXM is the hand-off between the screen program and the batch job: the controller submits the job after the work file has been built. | SXM623.RPG (O spec on WRKEXM) |
| ST-3 | Applications whose status is not 'S' are not staged and therefore receive no notice from this run. | SXM623.RPG |

---

## 5. Batch Job (SXM618JQ) and Batch Program (SXM618)

| ID | Rule | Evidence |
|---|---|---|
| BJ-1 | After SXM623 finishes, the controller SXM623CL uses the member utility MBRGET / ADDMBR to make the WRKEXM work file available to the batch job, then submits the batch job SXM618JQ. | SXM623CL |
| BJ-2 | SXM618JQ sets the output queue via MENU16, overrides the print file to SXM618IP in duplex mode with SXM596A as the back-of-page overlay, calls SXM618 to produce the notices, waits 15 seconds (DLYJOB 15), and calls DEV583CL for the email report. | SXM618JQ |
| BJ-3 | SXM596A (the overlay form) is not staged: unable to determine from source code. DEV583CL (email report program) is not staged: unable to determine from source code. | -- |
| BJ-4 | When the job finishes, SXM618JQ cleans up the work file members (ZAPMBR). | SXM618JQ |
| BP-1 | SXM618 prints one notice per application from WRKEXM. For each application it checks that the candidate has a scheduled entry for the examination date: applications without a schedule record of detail status 'S' on the exam date (checked against SXMSDDL1 / SXMSDH) are skipped and no notice is produced. | SXM618.RPG |
| BP-2 | Address source rule: for enrolled students the name and address are taken from the student master (SSTMST) with student status (SST508), and the mailing address can come from the membership record (RTRMEM via MKTCIDL1 / ECMMBR); for non-students the name and address are taken from the candidate record (SXMCAN). | SXM618.RPG |
| BP-3 | The address is compressed (leading/blank removal via SHIFTL) before printing so the notice address block is tidy. | SXM618.RPG |
| BP-4 | The exam subjects on the notice are built from the subject files SXMESJL2 / SXMMSJ / SXMSTD. | SXM618.RPG |
| BP-5 | The candidate number on the notice is obtained via the GETALP lookup program. | SXM618.RPG |
| BP-6 | The state (region) on the notice is looked up via TBLF04 from the address. | SXM618.RPG |
| BP-7 | The notice form SXM618IP is a duplex print file; the per-application layout is as defined in the form (staged). | SXM618IP.PRTF |

---

## 6. Technical Observations

- **Commented-out school authorisation (change code 09032C):** in SXM623.RPG
  the chain to the school authorisation file (SCHUAL) and the call to SGM527
  are commented out (lines 131-143 of the staged source), but the error-27
  check on the OUTCDA indicator remains in the source. Because the chain that
  would load the indicator is inactive, the runtime effect of the error-27
  check cannot be determined from source code; this is flagged for review as
  a possible dead or orphaned control.
- The authorisation pattern (RTVUSRPRF + SGM580 with environment 'SCH') is
  the standard pattern used across the S500 series CLP controllers.
- The design is screen + work file + submitted batch job; the screen program
  never prints directly.

---

## Modification History

- Change code 09032C: commented-out SCHUAL chain and SGM527 call in
  SXM623.RPG (see Section 6).
- No further change-log entries beyond the staged source headers were recorded
  in this documentation pass.
