# Print Certificate Collection List
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints and behaviour of
the Print Certificate Collection List module (S510, controller SXM559CL,
program SXM559, display file SXM559FM, report program SXM560, report file
SXM560RP) in plain business language. It is intended for business
stakeholders, system analysts, testers and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked
"Unable to determine from source code" indicate areas where the staged source
does not provide sufficient evidence.

This module lets school staff produce the certificate collection listing for
an examination period: after exam results have been updated, the listing shows
every candidate who has a result, with certificate number, name, teacher and
a signature column, so the school can manage the physical collection of
certificates.

---

## Module Metadata

| Field | Value |
|---|---|
| Module | Print Certificate Collection List (S510) |
| Primary Program | SXM559 |
| Controller | SXM559CL |
| Display File | SXM559FM (single screen) |
| Report Program | SXM560 |
| Report File | SXM560RP ("Examination Certificate Collection-Listing", SCS 132 form, signature column) |
| Business Area | Music School Administration -- Examination |
| Primary Users | School / examination administration staff |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Store, Cmd 03 Srch Exam Code, Cmd 07 Accept |

---

## 1. Access and Authorisation

| ID | Rule | Evidence |
|---|---|---|
| AU-1 | Before the screen is displayed, the controller SXM559CL retrieves the user profile (RTVUSRPRF) and calls the central authorisation program SGM580 with the school environment code 'SCH', the user, the menu authority level, the program name 'SXM559', the school number and the special level. | SXM559CL |
| AU-2 | If the cancel code returned by SGM580 is anything other than 'OK', the controller ends the program immediately and the user is returned to the calling menu. | SXM559CL (IF &CANCOD *NE 'OK' -- END) |
| AU-3 | The program name passed to SGM580 is the module's own name 'SXM559', so authorisation is maintained per program. | SXM559CL (PRGNM) |

SGM580 is an available shared utility (confirmed present in the system).

---

## 2. Screen Entry and Searches

| ID | Rule | Evidence |
|---|---|---|
| SC-1 | The screen asks "To Print Listing For:" with three fields: School / Store, Examination Period (YYYYMM) and Examination Code. | SXM559FM |
| SC-2 | Command 02 (Srch Store) calls the store search program SGM526. | SXM559.RPG |
| SC-3 | Command 03 (Srch Exam Code) calls the exam search program SXM505. | SXM559.RPG |
| SC-4 | Command 07 (Accept) validates and submits the report job. | SXM559FM |

---

## 3. Input Validation

The screen applies a validation matrix of errors 1 to 9 on Cmd 07. The
specific rules evidenced in the staged source are:

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | School / Store is required. |
| V-2 | ERR2 | The school / store must exist in the store master. |
| V-3 | ERR3 / ERR4 | The examination period (YYYYMM) is required and must be a valid period per SGM525. (The precise split of the two codes follows the display-file messages.) |
| V-4 | ERR5 | The exam application file (SXMEAPL2) must contain records for the school + period; if no records exist at all, the listing cannot be produced (ERR5). |
| V-5 | ERR7 | At least one record must have the result-updated status: records are scanned and if none carries status 'C', the screen reports that the results are not being updated yet (ERR7). Only if the scan finds a 'C' status does the accept proceed. |
| V-6 | ERR1-9 | The remaining codes in the 1 to 9 matrix (including the exam code checks) are as displayed on the screen; individual meanings beyond the evidenced codes are not preserved in the staged RPG text. |

Validation messages are displayed on the screen next to the affected field.

---

## 4. Report Production (SXM560 + SXM560RP)

| ID | Rule | Evidence |
|---|---|---|
| RP-1 | On successful validation the controller submits the report program SXM560 as a batch job to the report output queue resolved via MENU16 (query 8228). | SXM559CL |
| RP-2 | SXM560 sets the start position in SXMEAPL2 (SETLL) for the school + period + exam and processes each application record. | SXM560.RPG |
| RP-3 | Grade match rule: for each application, the exam grade is chained to the grade master (SGMGRD); if the grade does not match the exam, the record is skipped. | SXM560.RPG |
| RP-4 | Result gate: only records with status 'C' (result updated) AND a non-blank result (SXEORS) are included in the listing. | SXM560.RPG |
| RP-5 | Certificate number rule: the certificate number printed on the listing is the period year (YY) followed by the application number (APP#). | SXM560.RPG |
| RP-6 | Name rule: the candidate name is taken from the student master (SSTMST) with student status (SST508) when the candidate is an enrolled student; otherwise from the candidate file (SXMCAN). | SXM560.RPG |
| RP-7 | Teacher rule: the teacher name is taken from the external teacher file (SXMTCH) when the application teacher type (SXETTY) is '0', otherwise from the YMS teacher master (STCMST). | SXM560.RPG |
| RP-8 | The report is the "Examination Certificate Collection-Listing" (SXM560RP, SCS 132 form) and carries a signature column for the collection process. The result column is no longer printed: the result calculation and the related call were removed (see Section 6). | SXM560RP.PRTF / SXM560.RPG |

---

## 5. Technical Observations

- The authorisation pattern (RTVUSRPRF + SGM580 with environment 'SCH') is
  the standard pattern used across the S500 series CLP controllers.
- The design is screen validation + submitted batch report job; the screen
  program prints nothing itself.
- The listing is intentionally a "collection" document: certificate number,
  name, teacher and signature -- not a results document.

---

## 6. Modification History

- Change code 08032C: the school authorisation chain (SCHUAL) and the SGM527
  call in SXM559.RPG are commented out (lines 148-160 of the staged source);
  the error-3 check remains in the source. Because the chain that would load
  the indicator is inactive, the runtime effect of the orphaned error-3 check
  cannot be determined from source code; flagged for review (same pattern as
  S508 / SXM623).
- Change code 281223 (headers 15111C / 28123C): the result (SXEORS)
  calculation and the call to SXE695 were removed from SXM560.RPG ("Remove
  'Result' from listing"). Consequently the result value is always blank in
  the report program and the earlier 15111C printing block for the result
  never fires. Recorded per the modification policy; the commented block is
  not active logic.
- No further change-log entries beyond the staged source headers were recorded
  in this documentation pass.
