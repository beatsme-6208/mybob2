# KSC502 -- Kiosk Course Schedule Upload
## Complete Functional Specification and Logical Design Document

**Version:** 1.0
**Generated:** December 2026
**Project:** Yamaha Music (Asia) AS/400 Reverse Engineering
**Document Standard:** Functional Specification v2.1
**Source Library:** BIBASSRC

---

## Diagram Files

The following diagrams are saved separately in the `diagrams\` folder. Each section below contains a placeholder showing exactly where each diagram appears.

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams\fig1_process_flow.jpg` | 5. Process Flow | KSC502 main upload process flow |
| Figure 2 | `diagrams\fig2_component_graph.jpg` | 19. Component Dependency Diagram | Component dependency graph |
| Figure 3 | `diagrams\fig3_call_hierarchy.jpg` | 18. Program Call Hierarchy | Program call hierarchy |
| Figure 4 | `diagrams\fig4_erd.jpg` | 11. Database Analysis | Entity relationship diagram |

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
9. Validation Rules
10. Business Objects
11. Database Analysis
12. Data Flow
13. User Interface Analysis
14. Reports
15. External Interfaces
16. Error Handling
17. Security
18. Program Call Hierarchy
19. Component Dependency Diagram
20. Logical Architecture
21. Diagram Index
22. Technical Observations

Appendix A -- Dependency Inventory
Appendix B -- Source Code Listing
Appendix C -- Prompt Version History
Appendix D -- Program Call Matrix

---

## Section 1: Executive Summary

### 1.1 Purpose

KSC502 (Upload Schedule To KIOSK Class Schedule) is an end-of-day (EOD) batch program that rebuilds the KIOSK-facing class schedule data from the master class schedule source. It performs a full truncate-and-rebuild every run: all existing KIOSK header (KSCKSH) and detail (KSCKSD) records are deleted, then rebuilt from active, in-date class schedule load records (KSCKLDL2).

The program applies business logic including fee calculation, age range computation, GST rate lookup, registration fee and deposit calculation, and class status inactivation. It is a non-interactive batch program -- there is no display file and no user prompts.

### 1.2 Source Files Analyzed

| File | Type | Lines | Library | Notes |
|---|---|---|---|---|
| KSC502CL.clp | CL | 9 | BIBASSRC/SCSRC | Controller: OVRDBF INVDAT->NEXTDATE, CALL KSC502 |
| KSC502.rpg | RPG OPM | 556 | BIBASSRC/SCSRC | Main batch upload program; 4 subroutines |
| KSCKLD.pf | DDS PF | 33 | BIBASSRC/SCSRC | KIOSK Class Schedule source (input) |
| KSCKLDL2.lf | DDS LF | 17 | BIBASSRC/SCSRC | Logical on KSCKLD; active-only filter |
| KSCKSH.pf | DDS PF | 12 | BIBASSRC/SCSRC | KIOSK Class Schedule Header (output target) |
| KSCKSD.pf | DDS PF | 37 | BIBASSRC/SCSRC | KIOSK Class Schedule Details (output target) |
| SGMCCA.pf | DDS PF | 13 | BIBASSRC/SCSRC | Course Unit Additional Info (age range) |
| SGMCCT.pf | DDS PF | 25 | BIBASSRC/SCSRC | Course Master File |
| SGMCCTL1.lf | DDS LF | 4 | BIBASSRC/SCSRC | Logical on SGMCCT keyed by course short name |
| SGMFTM.pf | DDS PF | 15 | BIBASSRC/SCSRC | School Fee Term Table |
| SGMCUF.pf | DDS PF | 23 | BIBASSRC/SCSRC | Course Unit Fee |
| SGMCLS.pf | DDS PF | 28 | BIBASSRC/SCSRC | Class Master |
| SPM576.rpg | RPG OPM | -- | BIBASSRC/SCSRC | Last Billing Month computation sub-program |
| SPM744.rpg | RPG OPM | -- | BIBASSRC/SCSRC | General charge/deposit lookup sub-program |

### 1.3 Scope

This document covers the KSC502 module only. External utility programs (DAT508, DAT507, DATGET, DATCHG, DAT512, DATE06, GETGST) and the INVDAT/NEXTDATE file override are documented as external interfaces. MENUCTL and MENUPRF are read for user context only.

---

## Section 2: Program Overview

### 2.1 KSC502CL -- Controller

| Attribute | Value |
|---|---|
| Program Name | KSC502CL |
| Program Type | CL |
| Library | BIBASSRC/SCSRC |
| Lines | 9 |
| Purpose | Override INVDAT database file to NEXTDATE (redirects the date source), then call KSC502 |
| Entry Parameters | None (invoked from job scheduler or menu) |
| Files Accessed | None directly |
| External Calls | KSC502 |

### 2.2 KSC502 -- Main Batch Upload Program

| Attribute | Value |
|---|---|
| Program Name | KSC502 |
| Program Type | OPM RPG (RPG/400) |
| Library | BIBASSRC/SCSRC |
| Created | 10/01/2019 (confirmed from H-spec header) |
| Last Modified | 29/11/2024 (modification stamp 291124 TAYLH) |
| Author | Janice Tay (confirmed from header comments) |
| Lines | 556 |
| Purpose | Full rebuild of KIOSK class schedule data: truncate KSCKSH+KSCKSD, inactivate expired/depleted/inactive class load records, then upload all in-date active records with fees, GST, reg fee, deposit, and age range calculations |
| Subroutines | 4 (UPDCLD, GETFEE, CRTCSH, CMPBFD) |
| Entry Parameters | None |
| Files Accessed | 11 files (MENUCTL, MENUPRF, OPTIONS, SGMCCA, SGMCCTL1, KSCKLDL2, SGMFTM, SGMCUF, SGMCLS, KSCKSH, KSCKSD) |
| External Calls | DAT508, DAT507, DATGET, DATCHG, DAT512, DATE06, GETGST, SPM576, SPM744 |

### 2.3 Modification History

| Date | Author | Change |
|---|---|---|
| 10/01/2019 | Janice Tay | Initial creation |
| 07/06/2022 | TAYLH | If class not found or inactive, end schedule |
| 10/11/2023 | TAYLH | Recalculate birth date from and to for upload |
| 28/03/2024 | TAYLH | Amend program logic for read error |
| 29/11/2024 | TAYLH | If course age range to >= 13, set date-of-birth range = 0 |

---

## Section 3: Functional Specification

### 3.1 Mainline -- Program Initialisation

| Field | Description |
|---|---|
| Function Name | Mainline Initialisation |
| Trigger | Program entry via CALL from KSC502CL |
| Inputs | INVDAT (overridden to NEXTDATE by KSC502CL) |
| Processing | Open MENUCTL, chain key=1 for screen header; chain MENUPRF by USERID for user number. Call DAT508 to get current date as DDMMYYYY. Call DAT507 to convert date to YYYYMMDD (SYSDAT). Call DATGET for 6-digit system date then DATCHG to convert to YMD then DAT512 to build full CURDTE (8-digit). Read GST code from OPTIONS key 7503; call GETGST for standard GST rate. Read registration fee from OPTIONS key 8202. Calculate GST amount on registration fee. Read deposit amount from OPTIONS key 8252. Read deposit GST code from OPTIONS key 9396; call GETGST for deposit GST rate. |
| Outputs | SYSDAT, CURDTE, GSTRAT, XKDRGA, XKDRGS, WDEPC, DGSTRA populated |
| Files Used | MENUCTL (read), MENUPRF (read), OPTIONS (chain x4) |
| Programs Called | DAT508, DAT507, DATGET, DATCHG, DAT512, GETGST (x2) |

### 3.2 Mainline -- Clear KIOSK Output Files

| Field | Description |
|---|---|
| Function Name | Truncate KSCKSH and KSCKSD |
| Trigger | Runs after initialisation before any upload |
| Inputs | KSCKSH, KSCKSD |
| Processing | SETLL *LOVAL on KSCKSH; loop READ+DELETR until EOF (indicator 92). Same loop for KSCKSD. This achieves a full truncate of both KIOSK output files every run. |
| Outputs | KSCKSH and KSCKSD fully emptied |
| Files Used | KSCKSH (read+delete), KSCKSD (read+delete) |

### 3.3 Mainline -- UPDCLD Subroutine Call

| Field | Description |
|---|---|
| Function Name | Trigger UPDCLD |
| Trigger | After file truncation, before upload loop |
| Processing | EXSR UPDCLD to inactivate expired/depleted/inactive class load records |
| Outputs | KSCKLDL2 records with status 'I'; SGMCLS reserve count updated |

### 3.4 Mainline -- Upload Loop

| Field | Description |
|---|---|
| Function Name | Main Upload Loop |
| Trigger | After UPDCLD completes |
| Inputs | KSCKLDL2 (all active records) |
| Processing | SETLL *LOVAL on KSCKLDL2. For each active record (KSCSTS='A'): check record validity (KSCSTD <= SYSDAT < KSCRVD); look up course in SGMCCTL1 by KSCCSN; skip if not found (GOTO NXTCLD). Look up fee term months (SGMFTM by SGCFTM). Detect store/course group change (KSCSTR or KSCCSN change): if new group and not first, call CRTCSH to write header first. Call CMPBFD to compute age range birth dates. Track widest age range across the group (keep minimum KSCBDF, maximum KSCBDT). Build KSCKSD detail record with all fee/GST/reg/deposit fields. Call SPM744 to get deposit amount. Write KSCKSD detail record. After loop ends, call CRTCSH for last group. |
| Outputs | KSCKSD records written |
| Files Used | KSCKLDL2 (read), SGMCCTL1 (chain), SGMFTM (chain), SGMCCA (chain via CMPBFD), SGMCLS (chain via CMPBFD), KSCKSH (write via CRTCSH), KSCKSD (write) |
| Programs Called | SPM744, CRTCSH (subroutine), CMPBFD (subroutine), GETFEE (subroutine) |

### 3.5 UPDCLD Subroutine -- Update Class Load Status

| Field | Description |
|---|---|
| Function Name | UPDCLD |
| Trigger | Called from mainline before upload loop |
| Inputs | KSCKLDL2 (active records), SGMCLS |
| Processing | For each active (KSCSTS='A') load record: chain SGMCLS by KSCCLS. Determine class status (WCLSTS). Get last billing month (SCLLST) or compute it via SPM576 loop. Check inactivation conditions: expired remove date (KSCRVD <= SYSDAT), zero balance (KSCBLC <= 0), zero adjusted balance (WBALC <= 0), last billing month behind start YYYYMM (WCLLST < WSTRYM), or class not active (WCLSTS != 'A'). If any condition met: set KSCRVD to SYSDAT, zero KSCBLC, set KSCSTS='I', UPDATR KSCKLDL2 (which is UF -- update file). Also update SGMCLS reserve count (SCLRES -= XSCBLC) if previous balance > 0. |
| Outputs | KSCKLDL2 records set to status 'I'; SGMCLS.SCLRES decremented |
| Files Used | KSCKLDL2 (update), SGMCLS (chain+update) |
| Programs Called | SPM576 |

### 3.6 GETFEE Subroutine -- Compute Course Fee

| Field | Description |
|---|---|
| Function Name | GETFEE |
| Trigger | Called from main upload loop for each detail record |
| Inputs | KSCCRU (course unit number), KSCSTR (store), KSCPEK (peak flag), KSCDTE (schedule date), WMTH (number of months), GSTRAT |
| Processing | Build KEYFEE from KSCCRU + KSCSTR + KSCPEK. SETLL+READE SGMCUF for store-specific fee within KSCDTE date range. If fee found, sum SCFTUT+SCFFAC+SCFMSC+SCFASF into FEEAMT and GOTO ENDFEE. If not found (FEEAMT=0): retry with KSCSTR=0 (all-store fallback). At ENDFEE: compute GST component (GAMT = FEEAMT * GSTRAT/100). Multiply both by WMTH (number of billing months) to get KSDCSA and KSDCGS. |
| Outputs | KSDCSA (course fee ex-GST), KSDCGS (course fee GST) |
| Files Used | SGMCUF (read keyed range) |

### 3.7 CRTCSH Subroutine -- Create KIOSK Schedule Header

| Field | Description |
|---|---|
| Function Name | CRTCSH |
| Trigger | Called when store/course group changes or at end of upload loop |
| Inputs | XKCSTR (store), XKCCSN (course code), XKCBDF/XKCBDT (widest age range), SGCDSC (course description from SGMCCTL1), SYSDAT, TTIME, INUSR# |
| Processing | Chain SGMCCTL1 by XKCCSN to get course description. Write KSCKSH header record with store, course code, description, birth date range, creation audit. Reset XKCBDF/XKCBDT to zero for next group. |
| Outputs | KSCKSH record written |
| Files Used | SGMCCTL1 (chain), KSCKSH (write) |

### 3.8 CMPBFD Subroutine -- Compute Birth Date Range

| Field | Description |
|---|---|
| Function Name | CMPBFD |
| Trigger | Called from main upload loop for each detail record |
| Inputs | KSCCLS (class number), KSCCRU (course unit number), SCLASD (from SGMCLS), SGAAFR/SGAATO (from SGMCCA) |
| Processing | Chain SGMCLS by KSCCLS to get actual start date SCLASD. Chain SGMCCA by KSCCRU to get age range (SGAAFR, SGAATO). Convert actual start date to MDY via DATCHG. For birth date FROM (age limit TO): if SGAATO >= 13, set KSCBDF=0 (Nov 2024 amendment); else multiply SGAATO*12 (months), call DATE06 to subtract from start date, convert result to YYYYMMDD via DATCHG+DAT512, add 1 day. For birth date TO (age limit FROM): multiply SGAAFR*12 months, call DATE06, convert to YYYYMMDD via DATCHG+DAT512. |
| Outputs | KSCBDF (birth date from, YYYYMMDD), KSCBDT (birth date to, YYYYMMDD) |
| Files Used | SGMCLS (chain), SGMCCA (chain) |
| Programs Called | DATCHG, DATE06, DAT512 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Environment Setup | Override date file, establish user context, retrieve system configuration | INVDAT/NEXTDATE, OPTIONS | SYSDAT, GSTRAT, fees, deposit rates | KSC502CL, MENUCTL, MENUPRF, OPTIONS, DAT508, DAT507, DATGET, DATCHG, DAT512, GETGST |
| File Truncation | Clear all KIOSK output files for full rebuild | KSCKSH, KSCKSD | Empty KSCKSH, KSCKSD | None |
| Class Load Maintenance | Inactivate expired, depleted, and inactive schedule records before upload | KSCKLDL2, SGMCLS | Updated KSCKLDL2 (status I), updated SGMCLS reserve | SPM576 |
| Fee Calculation | Look up store-specific or all-store course fee for the scheduling period | SGMCUF, GSTRAT, WMTH | KSDCSA, KSDCGS | SGMCUF |
| Age Range Computation | Convert age-band limits to birth date range (YYYYMMDD) for KIOSK filter | SGMCLS, SGMCCA | KSCBDF, KSCBDT | DATCHG, DATE06, DAT512 |
| Group Detection | Detect when store or course code changes to trigger header write | KSCSTR, KSCCSN tracking fields | CRTCSH trigger | None |
| Header Creation | Write one KSCKSH record per store+course combination with widest age range | SGMCCTL1, age range, audit | KSCKSH record | SGMCCTL1 |
| Detail Record Creation | Build and write one KSCKSD detail per active load record with all computed fields | All above outputs, SPM744 | KSCKSD record | SPM744 |

---

## Section 5: Process Flow

![Figure 1 -- KSC502 Kiosk Course Schedule Upload Process Flow](diagrams/fig1_process_flow.jpg)

### 5.1 Numbered Process Flow

1. KSC502CL overrides the INVDAT file to point to NEXTDATE (the scheduled processing date), then calls KSC502.
2. KSC502 opens MENUCTL and chains key=1 to get the screen header. Chains MENUPRF by the job's user ID to get the user number.
3. DAT508 is called to retrieve the current date from INVDAT (after override) in DDMMYYYY format.
4. DAT507 converts the date from DMY to YMD (YYYYMMDD) format; this becomes SYSDAT -- the system processing date used for all date comparisons throughout the run.
5. DATGET, DATCHG, and DAT512 build a second copy of the full current date (CURDTE) for age calculations.
6. OPTIONS is chained four times to retrieve: GST code (key 7503), registration fee amount (key 8202), deposit amount (key 8252), deposit GST code (key 9396). GETGST is called twice to get the GST rates for each code.
7. All existing records in KSCKSH (KIOSK schedule header) and KSCKSD (KIOSK schedule detail) are deleted in full-table sequential loops. This achieves a complete rebuild every run.
8. UPDCLD subroutine runs. For each active KSCKLDL2 record: the class is looked up in SGMCLS. If the class is not found, inactive, expired, fully consumed, or if the last billing month is behind the schedule start month, the load record is set to status 'I' (inactive), the remove date is set to today, and the class reserve count in SGMCLS is decremented. SPM576 is called to compute or verify the last billing month.
9. The main upload loop begins: SETLL *LOVAL on KSCKLDL2 (active records only, filtered by KSCSTS='A' at the LF level).
10. For each active load record where KSCSTD <= SYSDAT < KSCRVD and KSCSTS='A': the course is looked up in SGMCCTL1 by KSCCSN. If not found, the record is skipped.
11. The fee term months (WMTH) are retrieved from SGMFTM by the course's fee term code.
12. If the store number or course code has changed from the previous record, a new KSCKSH header record is written (via CRTCSH) for the previous group before resetting to the new group.
13. CMPBFD computes the birth date range (KSCBDF and KSCBDT) from the class actual start date and the course unit age range. For age-to >= 13, birth date FROM is set to 0 (Nov 2024 rule).
14. The widest birth date range across all detail records in the current group is tracked (minimum KSCBDF, maximum KSCBDT).
15. A KSCKSD detail record is built: store, course code, course unit, day, start/end time, payment period, type, schedule date, class number, allocated/registered/balance counts, GST rate, fees (via GETFEE), registration fee, deposit (via SPM744), birth dates, audit fields.
16. GETFEE looks up the course fee from SGMCUF: first for the specific store, then for all-store (STRNUM=0) as fallback. The fee components (tuition, facility, misc, assessment) are summed and multiplied by WMTH.
17. SPM744 is called to get the general deposit amount.
18. The completed KSCKSD record is written.
19. The loop repeats for the next active record.
20. After all records are processed, CRTCSH is called once more to write the header for the final group.
21. LR is set and the program ends.

---

## Section 6: Decision Logic

### 6.1 Load Record Validity (Upload Eligibility)

| Condition | Action |
|---|---|
| KSCSTD > SYSDAT | Record not yet published -- skip (GOTO NXTCLD) |
| KSCRVD <= SYSDAT | Record past remove date -- skip |
| KSCSTS != 'A' | Record not active (filtered at LF level) -- never reaches main loop |
| KSCCSN not found in SGMCCTL1 | Course not recognised -- skip (GOTO NXTCLD indicator 91) |
| SGCFTM not found in SGMFTM | Fee term not found -- skip (GOTO NXTCLD indicator 92) |

### 6.2 Class Load Inactivation (UPDCLD)

| Condition | Action |
|---|---|
| SGMCLS record not found (indicator 67 on) | WCLSTS = 'I' (treat as inactive) |
| WCLSTS != 'A' | Trigger inactivation |
| KSCRVD <= SYSDAT | Trigger inactivation; set KSCRVD = SYSDAT |
| KSCBLC <= 0 | Trigger inactivation |
| WBALC (KSCALC - KSCRGC) <= 0 | Trigger inactivation |
| WCLLST < WSTRYM | Last billing month behind start YYYYMM -- trigger inactivation |

### 6.3 Fee Lookup (GETFEE)

| Condition | Action |
|---|---|
| Store-specific fee found in SGMCUF within date range | Use SCFTUT+SCFFAC+SCFMSC+SCFASF; GOTO ENDFEE |
| Store-specific fee not found (FEEAMT=0) | Retry with STRNUM=0 (all-store fallback) |
| All-store fee found within date range | Use same sum; GOTO ENDFEE |
| No fee found at all | FEEAMT remains 0; KSDCSA and KSDCGS will be 0 |

### 6.4 Age Range Computation (CMPBFD)

| Condition | Action |
|---|---|
| SGMCCA record not found | Birth dates remain 0 |
| SGAAFR = 0 or SGAATO = 0 | Outer condition fails; birth dates remain 0 |
| SGAATO >= 13 (Nov 2024 rule) | KSCBDF = 0 (no upper birth date filter for teens and adults) |
| SGAATO < 13 | Compute KSCBDF from age-to months subtracted from class start date |
| Always (when age range valid) | Compute KSCBDT from age-from months subtracted from class start date |

### 6.5 Group Detection and Header Creation

| Condition | Action |
|---|---|
| First record (XKCCSN = blank) | Initialise group tracking; no header written yet |
| KSCSTR changed OR KSCCSN changed | Write header for previous group (EXSR CRTCSH); update tracking fields |
| End of loop (XKCCSN != blank) | Write header for last group (EXSR CRTCSH after loop) |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| KSCKSH + KSCKSD loaded | Records exist from previous run | Program start | Truncation phase |
| KSCKSH + KSCKSD empty | All records deleted | Full-table delete loops | UPDCLD phase |
| KSCKLDL2 record active | KSCSTS='A' | Before UPDCLD | Eligibility evaluation |
| KSCKLDL2 record inactivated | KSCSTS='I' | UPDCLD inactivation conditions met | Excluded from upload loop (LF filter) |
| Upload loop running | Active records being processed | Main loop entry | Record-by-record processing |
| Group active | Same KSCSTR + KSCCSN | Consecutive records with same key | Accumulate details, track age range |
| Group boundary | KSCSTR or KSCCSN changed | First record of a new group | Write KSCKSH for previous group; reset tracking |
| Upload complete | LR set | End of loop | Program ends |

---

## Section 8: Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | The KIOSK schedule is fully rebuilt every run; all prior KIOSK data is deleted before new data is uploaded | KSC502.rpg truncation loops | 2019 |
| BR-002 | Only active class load records (KSCSTS='A') are considered for upload; the LF-level select filter enforces this | KSCKLDL2.lf COMP(EQ 'A') | 2019 |
| BR-003 | Only records within the publish window (KSCSTD <= SYSDAT < KSCRVD) are uploaded | KSC502.rpg upload loop validity check | 2019 |
| BR-004 | A load record is inactivated if the class is not found, the class is inactive, the remove date has passed, the balance count is zero, or the last billing month is behind the schedule start month | KSC502.rpg UPDCLD subroutine | 2019 |
| BR-005 | When a load record is inactivated, the class reserve count in the Class Master is decremented by the previous balance count | KSC502.rpg UPDCLD SGMCLS update | 2019 |
| BR-006 | The last billing month is computed or verified using SPM576; if the computed next billing month is behind the start month, SPM576 is called repeatedly until it catches up | KSC502.rpg UPDCLD RECNT loop | 2019 |
| BR-007 | Course fee is first looked up for the specific store; if not found, the all-store fee (STRNUM=0) is used as a fallback | KSC502.rpg GETFEE subroutine | 2019 |
| BR-008 | The course fee consists of four components: tuition fee, facility fee, miscellaneous fee, and assessment fee; all are summed | KSC502.rpg GETFEE SCFTUT+SCFFAC+SCFMSC+SCFASF | 2019 |
| BR-009 | Course fee and GST are multiplied by the number of billing months (WMTH from SGMFTM fee term) | KSC502.rpg GETFEE MULT WMTH | 2019 |
| BR-010 | Standard GST rate is retrieved from TBLVAT via GETGST using the GST code from OPTIONS key 7503 | KSC502.rpg mainline | 2019 |
| BR-011 | Deposit GST rate is retrieved separately using the deposit GST code from OPTIONS key 9396 | KSC502.rpg mainline | 2019 |
| BR-012 | Registration fee amount is retrieved from OPTIONS key 8202; GST on registration fee is calculated from the standard GST rate | KSC502.rpg mainline | 2019 |
| BR-013 | Deposit base amount is retrieved via SPM744; deposit GST is calculated from the deposit GST rate | KSC502.rpg mainline + detail loop | 2019 |
| BR-014 | One KSCKSH header record is written per unique store + course code combination, containing the widest birth date range across all detail records in that group | KSC502.rpg CRTCSH + age range tracking | 2019 |
| BR-015 | Birth date FROM is computed by subtracting (age-to * 12) months from the class actual start date, then adding 1 day | KSC502.rpg CMPBFD subroutine | 2019 |
| BR-016 | Birth date TO is computed by subtracting (age-from * 12) months from the class actual start date | KSC502.rpg CMPBFD subroutine | 2019 |
| BR-017 | If the course age range upper limit (age-to) is 13 or greater, the birth date FROM is set to 0 (no upper birth date filter applies) -- November 2024 amendment | KSC502.rpg CMPBFD, modification stamp 291124 | 2024 |
| BR-018 | Age range months are capped at 999 if the computed value exceeds 999 (83.25 years) | KSC502.rpg CMPBFD WMTH4 IFGT 999 | 2019 |
| BR-019 | The KIOSK processing date is sourced from INVDAT which is overridden by KSC502CL to point to NEXTDATE, allowing the schedule to be built for a future date | KSC502CL OVRDBF; KSC502.rpg DAT508 reads INVDAT | 2019 |
| BR-020 | The course code lookup uses SGMCCTL1 (a logical file keyed by short course name SGCSNM) so that the input KSCCSN (8-char short name) can resolve to the numeric course number SGCNUM | KSC502.rpg CHAIN SGMCCTL1 by KSCCSN | 2019 |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Publish date not reached | KSCSTD > SYSDAT | Skip record (GOTO NXTCLD) |
| Remove date has passed | KSCRVD <= SYSDAT | Skip record |
| Course code not found | KSCCSN not in SGMCCTL1 (indicator 91) | Skip record (GOTO NXTCLD) |
| Fee term not found | SGCFTM not found in SGMFTM (indicator 92) | Skip record (GOTO NXTCLD) |
| Age range not set | SGAAFR=0 or SGAATO=0 | Birth dates remain 0 (no age filter) |
| Age range > 83.25 years | Computed months > 999 | Cap at 999 months |
| UPDCLD: class not found | SGMCLS chain fails (indicator 67) | Mark load record as inactive |
| UPDCLD: class not active | SCLSTS != 'A' | Mark load record as inactive |
| UPDCLD: balance depleted | KSCBLC <= 0 or WBALC <= 0 | Mark load record as inactive |
| UPDCLD: billing month behind | WCLLST < WSTRYM | Mark load record as inactive |
| Fee not found for store | FEEAMT=0 after store-specific search | Retry with all-store (STRNUM=0) |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| KIOSK Class Schedule Load | Source data: active class slots published for KIOSK display | KSCSTR, KSCCSN, KSCCRU, KSCPEK, KSCPYP, KSCCTY, KSCDTE, KSCDAY, KSCSTM, KSCETM, KSCBDF, KSCBDT, KSCCLS, KSCALC, KSCRGC, KSCBLC, KSCSTS, KSCSTD, KSCRVD | KSCKLD, KSCKLDL2 | Input to upload; inactivated by UPDCLD |
| KIOSK Schedule Header | Output: one record per store+course group | KSHTRN, KSHCSN, KSHCDS, KSHBDF, KSHBDT | KSCKSH | Written by CRTCSH |
| KIOSK Schedule Detail | Output: one record per active time-slot | All KSD* fields including fee, GST, reg fee, deposit, birth dates | KSCKSD | Written by main loop |
| Course Master | Provides course number from short name | SGCNUM, SGCSNM, SGCFTM, SGCDSC | SGMCCT, SGMCCTL1 | Looked up during upload loop and CRTCSH |
| Fee Term Table | Provides number of billing months per term code | SFTCHC, SFTMNU | SGMFTM | Determines WMTH multiplier |
| Course Unit Fee | Provides fee components by store/unit/peak/date | SGUNUM, STRNUM, SCFPEK, SCFSDT, SCFEDT, SCFTUT, SCFFAC, SCFMSC, SCFASF | SGMCUF | GETFEE subroutine |
| Course Unit Additional Info | Provides age range (from/to) for birth date computation | SGANUM, SGAAFR, SGAATO | SGMCCA | CMPBFD subroutine |
| Class Master | Provides actual start date, last billing month, reserve count, class status | SCLNUM, SCLASD, SCLLST, SCTCHC, SCLRES, SCLSTS | SGMCLS | UPDCLD + CMPBFD |
| System Options | Provides GST codes, registration fee, deposit amount | OPTIONS key 7503/8202/8252/9396; fields CTLQAL, CTLQNV | OPTIONS | Mainline initialisation |

---

## Section 11: Database Analysis

![Figure 4 -- KSC502 Entity Relationship Diagram](diagrams/fig4_erd.jpg)

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| MENUCTL | PF | Yes | No | No | No | Screen header; chained key=1 at startup |
| MENUPRF | PF | Yes | No | No | No | User profile; chained by USERID |
| OPTIONS | PF | Yes | No | No | No | System configuration; chained 4 times |
| KSCKLD (via KSCKLDL2) | PF/LF | Yes | No | Yes | No | Source schedule data; updated by UPDCLD (via UF file) |
| SGMCCTL1 | LF | Yes | No | No | No | Course lookup by short name |
| SGMFTM | PF | Yes | No | No | No | Fee term months lookup |
| SGMCUF | PF | Yes | No | No | No | Course unit fee lookup |
| SGMCCA | PF | Yes | No | No | No | Age range lookup |
| SGMCLS | PF | Yes | No | Yes | No | Class master; reserve count updated by UPDCLD |
| KSCKSH | PF | Yes | No | No | Yes+Write | Output header; full delete then rebuild |
| KSCKSD | PF | Yes | No | No | Yes+Write | Output detail; full delete then rebuild |
| TBLVAT | PF (via GETGST) | Yes | No | No | No | GST rate table |

### 11.1 KSCKLD Physical File -- Key Fields

| Field | Type | Length | Key | Description |
|---|---|---|---|---|
| KSCSTR | Packed | 3,0 | PK 1 | School/Store number |
| KSCSTD | Packed | 8,0 | PK 2 | KIOSK publish date (YYYYMMDD) |
| KSCRVD | Packed | 8,0 | PK 3 | KIOSK remove date (YYYYMMDD) |
| KSCCSN | Char | 8 | PK 4 | Course code (short name) |
| KSCCSU | Char | 8 | PK 5 | Course unit |
| KSCCRU | Packed | 6,0 | -- | Course unit number (FK to SGMCCA) |
| KSCPEK | Char | 1 | -- | Peak/Non-peak flag |
| KSCPYP | Packed | 2,0 | -- | Payment period |
| KSCCTY | Char | 1 | -- | Course type (I=Individual, G=Group) |
| KSCDTE | Packed | 8,0 | -- | Schedule date |
| KSCDAY | Char | 1 | -- | Day code |
| KSCSTM | Packed | 4,0 | -- | Start time (HHMM) |
| KSCETM | Packed | 4,0 | -- | End time (HHMM) |
| KSCBDF | Packed | 8,0 | -- | Birth date from |
| KSCBDT | Packed | 8,0 | -- | Birth date to |
| KSCCLS | Packed | 8,0 | -- | Class number (FK to SGMCLS) |
| KSCALC | Packed | 3,0 | -- | Allocated count |
| KSCRGC | Packed | 3,0 | -- | Registered count |
| KSCBLC | Packed | 3,0 | -- | Balance count |
| KSCSTS | Char | 1 | -- | Record status (A=Active, I=Inactive) |

### 11.2 KSCKSH Physical File -- Key Fields

| Field | Type | Length | Key | Description |
|---|---|---|---|---|
| KSHTRN | Packed | 3,0 | PK 1 | Store number |
| KSHCSN | Char | 8 | PK 2 | Course code |
| KSHBDF | Packed | 8,0 | PK 3 | Birth date from (widest in group) |
| KSHCDS | Char | 40 | -- | Course description |
| KSHBDT | Packed | 8,0 | -- | Birth date to (widest in group) |

### 11.3 KSCKSD Physical File -- Key Fields

| Field | Type | Length | Key | Description |
|---|---|---|---|---|
| KSDTRN | Packed | 3,0 | PK 1 | Store number |
| KSDCSN | Char | 8 | PK 2 | Course code |
| KSDDCD | Char | 1 | PK 3 | Day code |
| KSDSTH | Packed | 4,0 | PK 4 | Start time |
| KSDENH | Packed | 4,0 | PK 5 | End time |
| KSDSDT | Packed | 8,0 | PK 6 | Schedule date |
| KSDCSA | Packed | 7,2 | -- | Course fee ex-GST |
| KSDCGS | Packed | 7,2 | -- | Course fee GST |
| KSDRGA | Packed | 7,2 | -- | Registration fee ex-GST |
| KSDRGS | Packed | 7,2 | -- | Registration fee GST |
| KSDDPA | Packed | 7,2 | -- | Deposit ex-GST |
| KSDDGS | Packed | 7,2 | -- | Deposit GST |
| KSDBDF | Packed | 8,0 | -- | Birth date from |
| KSDBDT | Packed | 8,0 | -- | Birth date to |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | KSC502CL (OVRDBF) | INVDAT redirect | Processing date sourced from NEXTDATE |
| 2 | INVDAT (via DAT508) | SCDATE | Current date DDMMYYYY |
| 3 | DAT507 | SYSDAT | Date converted to YYYYMMDD for comparisons |
| 4 | DATGET+DATCHG+DAT512 | CURDTE | Full 8-digit date for age calculations |
| 5 | OPTIONS key 7503 | VCODE | Standard GST code |
| 6 | GETGST (VCODE) | GSTRAT | Standard GST rate percentage |
| 7 | OPTIONS key 8202 | XKDRGA | Registration fee (ex-GST) |
| 8 | XKDRGA * GSTRAT | XKDRGS | Registration fee GST amount |
| 9 | OPTIONS key 8252 | WDEPC | Deposit base amount |
| 10 | OPTIONS key 9396 | VDCODE | Deposit GST code |
| 11 | GETGST (VDCODE) | DGSTRA | Deposit GST rate |
| 12 | KSCKSH, KSCKSD | Delete all | Full truncation |
| 13 | KSCKLDL2 (active) -> SGMCLS | WCLSTS, WCLLST | Class status and billing month for inactivation check |
| 14 | UPDCLD inactivation | KSCKLDL2 | KSCSTS='I', KSCRVD=SYSDAT, KSCBLC=0 |
| 15 | UPDCLD | SGMCLS | SCLRES decremented by prior balance count |
| 16 | KSCKLDL2 (upload loop) | SGMCCTL1 | Course number and description from short name |
| 17 | SGMCCTL1.SGCFTM | SGMFTM | WMTH = number of billing months |
| 18 | SGMCLS.SCLASD + SGMCCA age range | CMPBFD | KSCBDF and KSCBDT (birth date range) |
| 19 | SGMCUF (GETFEE) | KSDCSA, KSDCGS | Course fee and GST multiplied by WMTH |
| 20 | SPM744 | KSDDPA | Deposit amount ex-GST |
| 21 | KSDDPA * DGSTRA | KSDDGS | Deposit GST |
| 22 | All computed fields | KSCKSD | Detail record written |
| 23 | SGMCCTL1 + age range | KSCKSH | Header record written per store+course group |

---

## Section 13: User Interface Analysis

This program has no display file and no interactive screen. It is a batch process invoked from the job scheduler or a menu option. There is no user interface to document.

**Batch invocation:** KSC502CL is called as a batch job. No display file exists in the program family. The system date override (OVRDBF INVDAT->NEXTDATE) is the only runtime configuration parameter.

---

## Section 14: Reports

No printer file is defined in KSC502 or KSC502CL. The program produces no printed output. Results are observable only through the rebuilt KSCKSH and KSCKSD database files.

---

## Section 15: External Interfaces

### 15.1 Program Calls

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| KSC502 | KSC502CL | Main batch upload program | None |
| DAT508 | KSC502 | Get INVDAT date as DDMMYYYY | SCDATE (8,0 out) |
| DAT507 | KSC502 | Convert date DMY->YMD | SCDATE in, 'DMY' in, 'YMD' out, SYSDAT out |
| DATGET | KSC502 | Get 6-digit system date | XDATE (6,0 out) |
| DATCHG | KSC502 (x3) | Convert date between formats | INDAT6, INFORM, OTFORM, OTDAT6, OTCENT |
| DAT512 | KSC502 (x3) | Build 8-digit YYYYMMDD from century+6-digit | INCENT, INDAT6, OTDAT8 out |
| GETGST | KSC502 (x2) | Get GST rate from TBLVAT | ICODE, ICENT, IDATE, IRATE out, IVALID out |
| SPM576 | KSC502 (UPDCLD) | Compute last/next billing month | ZCTCHC, ZCLASD, WCLLST in/out, XCLLST out |
| SPM744 | KSC502 (upload loop) | Get general deposit amount | ZHGNUM, ZTRNUM, ZBSENM, ZGCNUM, ZAMTA out |
| DATE06 | KSC502 (CMPBFD x2) | Subtract months from date | OTDAT6, WMDY6, DIFMON, DIFDAY, INFORM |

### 15.2 File Overrides

| Override | Set By | From File | To File | Purpose |
|---|---|---|---|---|
| INVDAT -> NEXTDATE | KSC502CL (OVRDBF) | INVDAT | NEXTDATE | Redirect the date source to the scheduled processing date |

### 15.3 Database Files

| File | Operation | Program | Purpose |
|---|---|---|---|
| MENUCTL | OPEN, CHAIN 1, CLOSE | KSC502 mainline | Screen header |
| MENUPRF | CHAIN (USERID) | KSC502 mainline | User number |
| OPTIONS | CHAIN (x4: 7503, 8202, 8252, 9396) | KSC502 mainline | Config values |
| KSCKLDL2 | SETLL, READ, UPDATR | KSC502 UPDCLD + main loop | Source schedule data |
| SGMCCTL1 | CHAIN (KSCCSN / XKCCSN) | KSC502 upload loop + CRTCSH | Course number and description |
| SGMFTM | CHAIN (SGCFTM) | KSC502 upload loop | Fee term months |
| SGMCUF | SETLL, READE (x2) | KSC502 GETFEE | Course unit fee |
| SGMCCA | CHAIN (KSCCRU) | KSC502 CMPBFD | Age range from/to |
| SGMCLS | CHAIN (KSCCLS x2) | KSC502 UPDCLD + CMPBFD | Class start date, billing month, status, reserve count |
| KSCKSH | SETLL, READ, DELETR, WRITER | KSC502 truncate + CRTCSH | Output header |
| KSCKSD | SETLL, READ, DELETR, WRITER | KSC502 truncate + main loop | Output detail |
| TBLVAT | SETGT, READPE (via GETGST) | KSC502 (via GETGST) | GST rates |

---

## Section 16: Error Handling

### 16.1 Error Indicators

| Indicator | Trigger | Handling |
|---|---|---|
| IN91 | CHAIN SGMCCTL1 not found (upload loop) | GOTO NXTCLD -- record skipped |
| IN92 | CHAIN SGMFTM not found, or EOF on KSCKSH/KSCKSD truncate | GOTO NXTCLD for fee term; loop exit for truncate |
| IN65 | EOF on KSCKLDL2 (UPDCLD and main loop) | Loop exit |
| IN67 | CHAIN SGMCLS not found (UPDCLD) | WCLSTS set to 'I'; triggers inactivation |
| IN95 | CHAIN SGMCCA not found (CMPBFD) | Birth dates remain 0 |
| IN97 | EOF on SGMCUF all-store fallback | FEEAMT remains 0 |

### 16.2 System Error Handling

No MONITOR blocks exist (OPM RPG -- no structured exception handling). The program does not validate the GETGST return validity flag (IVALID) in the mainline. If GETGST returns IVALID='N' (GST code not found), the program continues with IRATE=0, meaning no GST will be applied.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu/job authentication | Calling menu or job scheduler | No explicit authentication within KSC502CL or KSC502 |
| User number resolution | MENUPRF chain by USERID | The job's user ID is resolved to a numeric user number (INUSR#) used in audit fields |
| File-level authority | IBM i object authority | Access to KSCKSH, KSCKSD, KSCKLDL2 must be granted to the batch job profile |

**Security note:** Any user or job profile that can call KSC502CL will execute a full rebuild of the KIOSK schedule data, including deletion of all existing KIOSK records and potentially inactivating class load records. No role check is performed within the program.

---

## Section 18: Program Call Hierarchy

![Figure 3 -- KSC502 Program Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Job scheduler / menu | Operator | KSC502CL |
| 1 | KSC502CL | Job scheduler | KSC502 |
| 2 | KSC502 | KSC502CL | DAT508, DAT507, DATGET, DATCHG, DAT512, GETGST, SPM576, SPM744, DATE06 |
| 3 | DAT508 | KSC502 mainline | DATCHG, DAT505 |
| 3 | GETGST | KSC502 mainline (x2) | TBLVAT (file read) |
| 3 | SPM576 | KSC502 UPDCLD | Unable to determine from source code |
| 3 | SPM744 | KSC502 upload loop | Unable to determine from source code |
| 3 | DATE06 | KSC502 CMPBFD (x2) | Unable to determine from source code |

---

## Section 19: Component Dependency Diagram

![Figure 2 -- KSC502 Component Dependency Diagram](diagrams/fig2_component_graph.jpg)

### 19.1 Textual Dependency Map

| Component | Depends On |
|---|---|
| KSC502CL (CL Controller) | KSC502, INVDAT (overridden to NEXTDATE) |
| KSC502 (RPG Main) | MENUCTL, MENUPRF, OPTIONS, KSCKLDL2, SGMCCTL1, SGMFTM, SGMCUF, SGMCCA, SGMCLS, KSCKSH, KSCKSD |
| KSC502 (Utilities) | DAT508, DAT507, DATGET, DATCHG, DAT512, DATE06, GETGST, SPM576, SPM744 |
| DAT508 | INVDAT (overridden), DATCHG, DAT505 |
| GETGST | TBLVAT |
| KSCKLDL2 | KSCKLD (base PF) |
| SGMCCTL1 | SGMCCT (base PF) |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Orchestration Layer | KSC502CL | File override and program invocation |
| Batch Processing Layer | KSC502 (main RPG) | Full rebuild orchestration; 4 internal subroutines |
| Validation Layer | Upload loop eligibility checks, UPDCLD inactivation rules | In-line conditional logic within KSC502 |
| Fee Calculation Layer | GETFEE subroutine, GETGST | Fee lookup, GST computation, billing month multiplication |
| Age Range Layer | CMPBFD subroutine, DATCHG, DATE06, DAT512 | Birth date range computation from age bands |
| Data Access Layer | KSCKLDL2 (input), SGMCCTL1, SGMFTM, SGMCUF, SGMCCA, SGMCLS | Direct file I/O via OPM RPG F-spec operations |
| Output Layer | KSCKSH, KSCKSD | KIOSK-facing rebuilt tables |
| Configuration Layer | OPTIONS, MENUCTL, MENUPRF, INVDAT/NEXTDATE | Date context, user context, system settings |
| Utility Layer | DAT508, DAT507, DATGET, DATCHG, DAT512, DATE06, GETGST, SPM576, SPM744 | Date utilities, GST utility, billing utilities |

---

## Section 21: Diagram Index

| Figure | Description | File |
|---|---|---|
| fig1_process_flow.jpg | Full upload process flow: init, truncate, UPDCLD, upload loop, group detection, CRTCSH | diagrams\fig1_process_flow.jpg |
| fig2_component_graph.jpg | Component dependency graph: CLP, RPG, PFs, LFs, utilities | diagrams\fig2_component_graph.jpg |
| fig3_call_hierarchy.jpg | KSC502CL -> KSC502 -> all callee programs | diagrams\fig3_call_hierarchy.jpg |
| fig4_erd.jpg | ERD: KSCKLD/KSCKSH/KSCKSD/SGMCCT/SGMFTM/SGMCUF/SGMCCA/SGMCLS relationships | diagrams\fig4_erd.jpg |

---

## Section 22: Technical Observations

### 22.1 Code Complexity

| Metric | Value | Assessment |
|---|---|---|
| Total source lines | 556 (RPG) + 9 (CL) | High complexity for a batch program |
| Subroutines | 4 (UPDCLD, GETFEE, CRTCSH, CMPBFD) | Moderate modularity |
| External program calls | 9 distinct utility programs | High external coupling |
| File operations | 12 files; DELETE+WRITE on 2 output files | High risk -- destructive full-rebuild pattern |
| Modification history entries | 4 (2019-2024) | Active maintenance history |
| Date utility calls | 8 (DAT508, DAT507, DATGET, DATCHG x3, DAT512 x3, DATE06 x2) | Very high date dependency |

### 22.2 Notable Patterns

- **Full truncate-and-rebuild pattern:** The entire KSCKSH and KSCKSD tables are deleted and rebuilt every run. This is a high-risk pattern: if the program fails mid-run, the KIOSK will show no schedule data until the next successful run.
- **Store-course group detection:** The program relies on KSCKLDL2 being read in a specific key order (KSCSTR, KSCCSN, ...) to detect group boundaries. If the logical file order changes or records are inserted out of order, group boundary detection will fail silently.
- **Age range Nov 2024 amendment (BR-017):** The SGAATO >= 13 condition for setting KSCBDF=0 was added in November 2024. The surrounding code uses sequence modification stamps (29114 = 29/11/2024), which is a standard OPM RPG modification tracking pattern.
- **GETGST validity not checked:** The IVALID return parameter from GETGST is received but never tested in the mainline. If the GST code is invalid, IRATE=0 and no GST is charged -- silently.
- **SPM576 loop for billing month:** The RECNT loop in UPDCLD calls SPM576 repeatedly until XCLLST >= WSTRYM. This is a potential infinite loop if SPM576 never advances the billing month. No loop guard counter exists.

### 22.3 Hard-coded Values

| Value | Location | Purpose |
|---|---|---|
| 7503 | OPTIONS CHAIN key | Standard GST code option key |
| 8202 | OPTIONS CHAIN key | Registration fee option key |
| 8252 | OPTIONS CHAIN key | Deposit option key |
| 9396 | OPTIONS CHAIN key | Deposit GST code option key |
| 999 | CMPBFD WMTH4 cap | Maximum months cap (83.25 years) |
| 100 | GETFEE GST division | Percentage divisor |
| 1 | CMPBFD QDD + 1 | Add 1 day adjustment to birth date FROM |
| 13 | CMPBFD SGAATO threshold | Age-to >= 13 triggers KSCBDF=0 rule |

### 22.4 Missing Dependencies (High Migration Risk)

| Program | Library | Risk |
|---|---|---|
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC); critical for date initialisation |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC); critical for date conversion |
| DATGET | BIBASSRC/CTLSRC | Available (CTLSRC); required for 6-digit date |
| DATCHG | BIBASSRC/CTLSRC | Available (CTLSRC); used 3 times |
| DAT512 | BIBASSRC/CTLSRC | Available (CTLSRC); used 3 times |
| DATE06 | BIBASSRC/CTLSRC | Available (CTLSRC); used in CMPBFD |
| GETGST | BIBASSRC/MMSRC | Available (MMSRC); GST rate lookup |
| INVDAT/NEXTDATE | IBM i runtime objects | Source not in BIBASSRC -- confirmed Not found |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| KSCKLD | PF | Available | BIBASSRC/SCSRC; base file for KSCKLDL2 |
| KSCKLDL2 | LF | Available | BIBASSRC/SCSRC; active-only filter on KSCKLD |
| KSCKSH | PF | Available | BIBASSRC/SCSRC; KIOSK header output |
| KSCKSD | PF | Available | BIBASSRC/SCSRC; KIOSK detail output |
| SGMCCA | PF | Available | BIBASSRC/SCSRC; age range |
| SGMCCT | PF | Available | BIBASSRC/SCSRC; course master (base for SGMCCTL1) |
| SGMCCTL1 | LF | Available | BIBASSRC/SCSRC; keyed by course short name |
| SGMFTM | PF | Available | BIBASSRC/SCSRC; fee term table |
| SGMCUF | PF | Available | BIBASSRC/SCSRC; course unit fee |
| SGMCLS | PF | Available | BIBASSRC/SCSRC; class master |
| MENUCTL | PF | Available (CTLSRC) | Screen header |
| MENUPRF | PF | Available (_SUBPROGRAMS) | User profile |
| OPTIONS | PF | Available (_SUBPROGRAMS) | System options |
| TBLVAT | PF | Available (_SUBPROGRAMS) | GST rate table (used by GETGST) |
| INVDAT | PF | Not found | Runtime file; source not in BIBASSRC |
| NEXTDATE | PF | Not found | Runtime file; source not in BIBASSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| KSC502CL | CLP | Available | BIBASSRC/SCSRC |
| KSC502 | RPG OPM | Available | BIBASSRC/SCSRC |
| SPM576 | RPG OPM | Available | BIBASSRC/SCSRC (staged) |
| SPM744 | RPG OPM | Available | BIBASSRC/SCSRC (staged) |
| DAT508 | RPG OPM | Available (CTLSRC) | Date utility |
| DAT507 | RPG OPM | Available (CTLSRC) | Date conversion |
| DATGET | CLP | Available (CTLSRC) | 6-digit date |
| DATCHG | RPG OPM | Available (CTLSRC) | Date format change |
| DAT512 | RPG OPM | Available (CTLSRC) | 8-digit date builder |
| DATE06 | RPG OPM | Available (CTLSRC) | Month subtraction |
| DAT505 | RPG OPM | Available (CTLSRC) | Called by DAT508 internally |
| GETGST | RPG OPM | Available (MMSRC) | GST rate lookup |

### A.3 Summary

| Category | Total | Available | Not Found |
|---|---|---|---|
| Database Files | 16 | 14 | 2 (INVDAT, NEXTDATE) |
| Programs | 12 | 12 | 0 |
| Display Files | 0 | 0 | 0 |
| Printer Files | 0 | 0 | 0 |
| **Total** | **28** | **26** | **2** |

---

## Appendix B: Source Code Listing

### B.1 File Index

| Section | File | Lines | Type |
|---|---|---|---|
| B.1 | KSC502CL.clp | 9 | CL Controller |
| B.2 | KSC502.rpg | 556 | OPM RPG Main |
| B.3 | KSCKLD.pf | 33 | DDS Physical File |
| B.4 | KSCKLDL2.lf | 17 | DDS Logical File |
| B.5 | KSCKSH.pf | 12 | DDS Physical File |
| B.6 | KSCKSD.pf | 37 | DDS Physical File |

Source available in staged folder: `01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\`

---

## Appendix C: Prompt Version History

| Version | Date | Changes |
|---|---|---|
| 1.0 | December 2026 | Initial 22-section functional specification generated from staged source files; all source facts confirmed from live BIBASSRC/SCSRC members |

---

## Appendix D: Program Call Matrix

### D.1 KSC502CL (1 called program)

| # | Called Program |
|---|---|
| 1 | KSC502 |

### D.2 KSC502 (9 called programs)

| # | Called Program | Purpose |
|---|---|---|
| 1 | DAT508 | Get INVDAT processing date as DDMMYYYY |
| 2 | DAT507 | Convert date DMY to YMD |
| 3 | DATGET | Get 6-digit system date |
| 4 | DATCHG | Convert date between formats (called 3 times) |
| 5 | DAT512 | Build 8-digit YYYYMMDD (called 3 times) |
| 6 | GETGST | Get GST rate (called twice -- standard and deposit) |
| 7 | SPM576 | Compute last/next billing month (UPDCLD loop) |
| 8 | SPM744 | Get general charge/deposit amount |
| 9 | DATE06 | Subtract months from date (CMPBFD, called twice) |

### D.3 Summary Statistics

| Caller | Called Count |
|---|---|
| KSC502CL | 1 |
| KSC502 | 9 (some called multiple times) |
| **Total unique** | **10** |

### D.4 Unique Called Programs

DAT508, DAT507, DATGET, DATCHG, DAT512, GETGST, SPM576, SPM744, DATE06
