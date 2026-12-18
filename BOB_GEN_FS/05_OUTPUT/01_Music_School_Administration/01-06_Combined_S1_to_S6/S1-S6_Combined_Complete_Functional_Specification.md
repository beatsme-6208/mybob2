# S No 1-6 Combined -- Complete Functional Specification (Technical)

| Item | Value |
|---|---|
| Project | Yamaha Music (Asia) AS/400 Reverse Engineering -- Music School Administration |
| Document | 4 of 4 -- `S1-S6_Combined_Complete_Functional_Specification.md` (written LAST) |
| Manifest | "Menu and Programs - 14122026 SCH - Fritz.csv", S No 1-6 |
| Programs covered | SGM534CL/SGM534, SGM535CL/SGM535, KSC502CL/KSC502, SGM570CL/SGM570, SGM571CL/SGM571, SGM607CL/SGM607 |
| Content source | Staged local source only, via the 4 analyses in `_analysis\` (SGM534_535.md, KSC502.md, SGM570_571.md, SGM607.md). No live AS/400 connection; NO AS400 files were downloaded. |
| Sibling deliverables embedded | Business Rules Wiki (Section 8, Section 9), User Stories (Section 1.4), ERD mermaid block (Section 11) |
| Created | 2026-12-17 |
| Language | ASCII only; RPG field names, indicators, opcodes and line references ARE allowed in this technical document; error messages quoted VERBATIM including source typos |
| Diagrams | Inline mermaid blocks as placeholders only; .jpg images NOT rendered (per prompt) |

---

## 1. Executive Summary

This document is the combined technical functional specification for S No 1-6 of the manifest: six
called programs (SGM534CL, SGM535CL, KSC502CL, SGM570CL, SGM571CL, SGM607CL) reverse-engineered
from staged OPM RPG/CL/DDS source into one cohesive document. The six programs support three
business capabilities: Opening Hours Administration (SGM534/SGM535, plus SGM607 which consumes the
opening hour codes), Kiosk Course Schedule Upload (KSC502, non-interactive batch), and Student
Discount Administration (SGM570/SGM571). All content in this document is strictly derived from the
four source analyses under `_analysis\`, which were themselves derived strictly from the staged
local source. Where the source does not determine behaviour, this document states
"Unable to determine from source code."

### 1.1 Source Files Analyzed

**SGM534 -- Opening Hour Code Maintenance** (staged in `01_SOURCE_FILE_LOCAL\05_Opening_Hours_Administration\`)

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM534CL.clp | CL PGM | 31 | CL controller: school-user auth check (SGM580, SCH, MINLVL 1), then calls SGM534 |
| SGM534.rpg | OPM RPG/400 | 244 | Main program: opening hours header maintenance (SGMOPH) |
| SGM534FM.dspf | DDS display | 110 | SCRN1 (code entry) + SCRN2 (description/audit) |
| SGMOPH.pf | DDS physical (UNIQUE) | 11 | Opening Hrs Header |
| SGMOPD.pf | DDS physical (UNIQUE) | 10 | Opening Hrs Details |
| SGMOPN.pf | DDS physical (UNIQUE) | 15 | Operation Hr Master (declared; referenced only in a DISABLED block) |
| SCHUSR.pf | DDS physical (UNIQUE) | 12 | School User Master |
| SGM547.rpg / SGM547FM.dspf | secondary, staged | 165 / 82 | Opening Hours Header search (Cmd 03) |
| SGM536.rpg / SGM536RP.prtf | secondary, staged | 107 / 131 | Batch print program + printer file (BIDEVPGM) |
| SGM580.rpg | secondary, staged | 149 | School user authority check |
| DATE10.rpg / DAT507.rpg | secondary, staged | 34 / 158 | Date utilities |
| MENUCTL | definition NOT staged | n/a | Menu control file (referenced only) |

**SGM535 -- Opening Hour Information (Opening Hours Detail Maintenance)** (same folder)

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM535CL.clp | CL PGM | 10 | CL wrapper: calls SGM535 with blank code; NO auth check |
| SGM535.rpg | OPM RPG/400 | 404 | Main program: time-slot detail maintenance (SGMOPD) |
| SGM535FM.dspf | DDS display | 134 | SCRN1 (code/day/start-time) + SCRN2 (end-time/type) |
| SGM548.rpg / SGM548FM.dspf | secondary, staged | 214 / 99 | Detail search (Cmd 03) |
| DEV500.rpg / DEV500FM.dspf | secondary, staged | 69 / 109 | Record-lock audit prompt |
| (SGMOPH.pf, SGMOPD.pf, MENUCTL, SGM536, DATE10, DAT507) | as above | | SGM535 reads SGMOPH, maintains SGMOPD |

**KSC502 -- Upload KIOSK Schedule** (staged in `01_SOURCE_FILE_LOCAL\KSC_Kiosk_Course_Schedule\`)

| File | Type | Lines | Purpose |
|---|---|---|---|
| KSC502CL.clp | CL | 9 | OVRDBF INVDAT -> NEXTDATE, then CALL KSC502; NO auth |
| KSC502.rpg | OPM RPG/400 batch | 556 | Wipes and rebuilds KSCKSH/KSCKSD; deactivates expired schedules |
| KSCKLD.pf / KSCKLDL2.lf | DDS PF/LF | 33 / 17 | KIOSK Class Schedule master; L2 selects KSCSTS = 'A' |
| KSCKSD.pf / KSCKSH.pf | DDS physical | 37 / 12 | Upload output: details / header |
| SPM576.rpg | OPM RPG (callee) | 199 | Compute next class Last Billing Month (computation commented out as staged) |
| SPM744.rpg | OPM RPG (callee) | 151 | Get Charge Fee from SGMCHG (deposit lookup) |
| _SUBPROGRAMS: DAT507, DAT508, DATE10 | secondary | 158 / 37 / 34 | Date utilities (real source) |
| _SUBPROGRAMS: DAT512, DATCHG, DATGET | placeholders | 4 each | Placeholder only -- unable to verify |

**SGM570 / SGM571 -- Discount Master / Details Maintenance** (staged in `01_SOURCE_FILE_LOCAL\07_Student_Discount_Master\`)

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM570CL.clp | OPM CL | 28 | SGM580 auth (SCH, MINLVL 1, PRGNM 'SGM570'), then CALL SGM570 |
| SGM570.rpg | OPM RPG | 504 | Discount master maintenance (SGMDSH) + cascade delete (SGMDSD) |
| SGM570FM.dspf | DDS display | 135 | SCRN1 (select) + SCRN2 (master maintain) |
| SGM571CL.clp | OPM CL | 29 | SGM580 auth (PRGNM 'SGM571'), then CALL SGM571 (code 0) |
| SGM571.rpg | OPM RPG | 412 | Discount details maintenance (SGMDSD) |
| SGM571FM.dspf | DDS display | 130 | SCRN1 (select/search) + SCRN2 (detail maintain) |
| SGM572.rpg / SGM573.rpg | secondary, staged | 208 / 215 | Discount master / details search subfiles |
| SGM580.rpg, DATE10.rpg, DAT507.rpg, DEV500.rpg | secondary, staged | 149 / 34 / 158 / 69 | Auth, date, lock utilities |
| SGMDSH, SGMDSD, SGMDSHL1, MENUCTL, SCHUSR, EDUUSR, HRDUSR | PF definitions NOT staged | n/a | Fields/keys inferred from RPG/DDS usage |

**SGM607 -- School Operation Hours Maintenance** (staged in `01_SOURCE_FILE_LOCAL\08_School_Operation_Hours\`)

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM607CL.clp | CL PGM | 11 | PGM wrapper; passes school # + start date (0,0); NO auth |
| SGM607.rpg | OPM RPG/400 | 431 | Screen maintenance of SGMOPN |
| SGM607FM.dspf | DDS display | 140 | SCRN1 + SCRN2 formats |
| SGMOPN.pf / SGMOPH.pf | DDS physical (staged in 05_ folder) | 15 / 11 | Operation Hr Master / Opening Hours Header |
| SGM547.rpg, SGM549.rpg, SGM612.rpg, SGM525.rpg, DAT506.rpg, DATE10.rpg, DAT507.rpg, DEV500.rpg | callees | 165 / 159 / 162 / 54 / 71 / 34 / 158 / 69 | Search, date check, year-range, dates, lock prompt |
| SGMCLH.pf, TBLSTR.pf, MENUCTL.pf, MENUPRF.pf | DDS physical | 11 / 99 / 10 / 11 | Closing Hrs Header / Store table / Menu control / Menu user profile |
| SGM613CL.clp | CL (print) | 4 | PLACEHOLDER stub -- not staged, unable to verify |

### 1.2 Scope

- **In scope:** the six Called Programs of S No 1-6 and their staged direct dependencies (search
  screens, date utilities, auth utility SGM580, lock prompt DEV500, code-table lookups as called).
- **Out of scope (not staged / unable to verify):** caller and consumer of KSC502CL (kiosk side);
  SBMPGM batch submission mechanism; SGM613CL print program; SGM574CL print controller; TBLF03 /
  TBLF04 code-table programs; DEV504CL lock-holder finder; GETGST, DATE06, DATCHG, DAT512, DATGET
  (placeholder or absent); MENUPRF/MENUCTL definitions for SGM534/535/570/571 contexts.
- **Environment:** staged local source only. NO AS400 files were downloaded (no live connection).

### 1.3 Key Findings (highlights)

1. **SGM607 security gap:** SGM607CL has NO SGM580/GETUSR authorization check (unlike SGM534CL,
   SGM570CL, SGM571CL) and the RPG has no auth call either. Unable to determine from source code
   whether any external gate exists.
2. **KSC502 truncate-and-rebuild:** both upload files (KSCKSH, KSCKSD) are fully deleted and
   rebuilt on every run, with NO error handling anywhere in KSC502, KSC502CL, SPM576 or SPM744;
   unforced WRITER on a key that omits class # risks an unhandled duplicate-key abort (E-001).
3. **KSC502 infinite-loop risk:** staged SPM576 has all billing-month computation commented out and
   always returns next billing month = 0, so the UPDCLD re-computation loop (GOTO RECNT while
   XCLLST < WSTRYM) cannot terminate for classes with SCLLST = 0 or below class start YM (E-004).
4. **Tentative-write / rollback pattern:** SGM535 (placeholder time slot), SGM570 (add-mode header,
   plus delete-header-if-no-detail-created), SGM571 (two-phase detail write) and SGM607
   (create-then-rollback on SGMOPN) all write a record before the operator completes it and delete
   it on cancel.
5. **SGM570/SGM571 EDU/HRD user-group model:** membership in EDUUSR/HRDUSR sets *IN68/*IN67/*IN66;
   discount records carry group 'E'/'H'; SGM570 blocks access/maintenance across groups (ERR,13,
   ERR,11, ERR,12) and filters the SGM572 search; SGM571 itself imposes no group restriction.
6. **SGM607 WOPUIT always blank:** the Last Updated By name field is only ever MOVEL*BLANK (no
   SCHUSR lookup, unlike SGM534 which resolves the name); only the user number WOPUID displays.
7. **SGM534 disabled pre-delete check:** the SGMOPN in-use check before header delete exists only
   as a disabled source block; error message 04 "Opening hour code exist in sch operation hour
   table." is unreachable in the active source.
8. **SGM535CL has no auth** in its CLP; it relies on SGM534 Cmd 04 (already authenticated) when
   launched from the header screen.
9. **Staging gaps** (detailed in Appendix A and Section 22): discount PFs (SGMDSH, SGMDSD,
   SGMDSHL1, EDUUSR, HRDUSR) not staged; SGM607 own PFs not staged beyond SGMOPN/SGMOPH; MENUCTL
   not staged for most programs; KSC502 has no DSPF (confirmed batch); SGM613CL/SBMPGM/GETGST/
   DATE06/DATCHG/DAT512/DATGET not staged or placeholders.

### 1.4 Embedded User Stories

The User Stories deliverable (`S1-S6_Combined-User-Stories.md`, Business View v2) is EMBEDDED
verbatim below. Cross-references: the epics map onto Section 3 (Functional Specification) per
program; the business rules referenced by the stories are embedded in Section 8; the verbatim error
message catalogue at the end of the User Stories document matches Section 16 of this document.

#### EMBEDDED: User Stories (from S1-S6_Combined-User-Stories.md)

## Yamaha Music (Asia) -- AS/400 School Administration System
### User Stories -- S No 1-6 Combined Module Set

| Item | Value |
|---|---|
| Project | Yamaha Music (Asia) AS/400 Reverse Engineering -- Music School Administration |
| Document | User Stories (Business View v2) -- deliverable 2 of 4 |
| Manifest | "Menu and Programs - 14122026 SCH - Fritz.csv", S No 1-6 |
| Scope | Opening Hour Code Maintenance, Opening Hour Information, Upload KIOSK Schedule, Discount Master Maintenance, Discount Details Maintenance, School Operation Hours Maintenance |
| Entry points covered | SGM534CL, SGM535CL, KSC502CL, SGM570CL, SGM571CL, SGM607CL |
| Source | Staged local source code only (analysis extracts under `_analysis\`); no live AS/400 connection used |
| Created | 2026-12-17 |
| Language | ASCII only; business terminology; error messages quoted verbatim (including source typos) |

---

### 1. Story Map

The six programs support three business capabilities and one automated capability:

| Capability | What it delivers | Stories | Programs |
|---|---|---|---|
| Opening Hours Administration | Define opening hour codes with day/time slots, then use them for school operation periods | S1-1 .. S1-6 | SGM534CL, SGM535CL |
| Kiosk Schedule Upload | Automatically rebuild the kiosk course-schedule upload files and deactivate expired schedules | S2-1 .. S2-5 | KSC502CL (batch) |
| Student Discount Administration | Define discount masters per student type and authorised user group, with level-range discount detail lines | S3-1 .. S3-8 | SGM570CL, SGM571CL |
| School Operation Hours | Assign opening and closing hour codes to a school over a date range | S4-1 .. S4-5 | SGM607CL |

Cross-cutting concerns: operator access control and audit trail; search/print support utilities; concurrent-user handling; security and staging gaps.

---

### 2. How to Access This Module

#### 2.1 Per-program entry table

| S No | Menu / Program Name | Option on menu | Called program (entry point) | What it opens | Access authorisation (as found in staged source) |
|---|---|---|---|---|---|
| 1 | Opening Hour Code Maintenance | Unable to determine from source code (menu entry not in staged source) | SGM534CL | Two-panel screen: "Opening Hours Header Maintenance" | YES -- school-user check, group SCH, minimum level 1, for program SGM534 (SGM580) |
| 2 | Opening Hour Information | Unable to determine from source code | SGM535CL | Two-panel screen: "Opening Hours Detail Maintenance" | NO authorisation check in SGM535CL; relies on caller (typically entered via SGM534, Cmd 04 = Mtd Details) |
| 3 | Upload KIOSK Schedule | Unable to determine from source code | KSC502CL | No screen -- non-interactive batch job; run date taken from the NEXTDATE date file | NO authorisation check in KSC502CL; the caller of KSC502CL (scheduler or menu) is not staged -- unable to determine from source code |
| 4 | Discount Master Maintenance | Unable to determine from source code | SGM570CL | Two-panel screen: "Discount Master Maintenance" | YES -- school-user check, group SCH, minimum level 1, for program SGM570 (SGM580) |
| 5 | Discount Details Maintenance | Unable to determine from source code | SGM571CL | Two-panel screen: "Discount Details Maintenance" | YES -- school-user check, group SCH, minimum level 1, for program SGM571 (SGM580) |
| 6 | School Operation Hours Maintenance | Unable to determine from source code | SGM607CL | Two-panel screen: "School Operation Hour Maintenance" | NO -- no authorisation check found in SGM607CL (security gap; see Known Gaps) |

#### 2.2 Secondary programs (search / print) opened from within the screens

| Program | Opened from | Purpose |
|---|---|---|
| SGM547 | SGM534 Cmd 03 (Search); SGM535 Cmd 02 (Srch Open Hr Cde); SGM607 Cmd 02 on second panel (Opening Hr) | Search and select an opening hour code |
| SGM548 | SGM535 Cmd 03 (Srch Open Hr Detail) | Search and select an opening hour detail (time slot) |
| SGM549 | SGM607 Cmd 03 on second panel (Closing Hr) | Search and select a closing hour code |
| SGM612 | SGM607 Cmd 02 (Sch Operation Hr) | Search and select a school + start date |
| SGM572 | SGM570 Cmd 02 (Search Discount Code); SGM571 Cmd 02 (Discount Code) | Search discount codes, filtered to the operator's user group |
| SGM573 | SGM571 Cmd 03 (Discount Details); also from the SGM572 detail enquiry | Search discount detail lines |
| SGM574CL | SGM570 Cmd 05 (Print File); SGM571 Cmd 05 (Print File) | Print controller for discount files (report details not staged -- unable to verify) |
| SGM536 | SGM534 Cmd 05 (Print File); SGM535 Cmd 05 (Print File) | Batch listing of all opening hour headers and details ("Opening Hour Header & Details Listing") |
| SGM613CL | SGM607 Cmd 05 (Print File) | Batch print of school operation hours (print program is a placeholder stub -- not staged; report layout unable to verify) |
| SBMPGM | SGM534 / SGM535 / SGM607 Cmd 05 | Batch job submission wrapper for the print programs (not staged -- unable to verify) |
| DEV500 | SGM535, SGM570, SGM571, SGM607 (when a record is locked by another user) | Record-lock prompt: shows who may hold the record; cancel or retry (the "find who holds the record" helper DEV504CL is not staged) |

---

### 3. Epics and User Stories

#### Epic 1: Opening Hours Administration (SGM534CL, SGM535CL)

Define reusable opening hour codes -- each code holds one or more day/time slots -- so that school operation periods can reference them.

---

##### Story S1-1 -- Create and maintain opening hour codes

**As an** authorised school administrator
**I want** to create an opening hour code with a description, update it, and delete it (with all of its time slots removed),
**so that** a named, reusable set of opening hours exists for schools to use.

**Priority:** Must have

**Acceptance Criteria:**
- Given I am on the code entry panel, When I enter a code and press Accept (Cmd 07) without a description, Then the system shows "Description must be entered." and the code entry field is marked for correction.
- Given an existing code, When I open it (Cmd 07 on the code entry panel, or Cmd 03 = Search Opening Hr Code and select), Then its description and the "Last Updated By / Date / Time" audit details are shown on the second panel and the record is held for my session.
- Given an existing record, When I change the description and press Accept (Cmd 07), Then the record is updated and the updated date, time and my user number are stamped automatically; creation date, time and user are stamped when a new code is accepted.
- Given an existing record, When I press Cmd 24 = Delete on the second panel, Then the code is deleted together with every one of its time-slot detail records (cascade delete).
- Given an existing record, When I press Cmd 01 = Return on the second panel without accepting, Then the record lock is released and nothing is changed.
- Given the code entry panel, When I use the Roll up / Roll down keys, Then the code in the entry field steps forward/backward through existing codes and wraps around at both ends of the list.

**Business Rules Covered:** BR-001 (opening hours -- code required before details or accept), BR-003 (description required), BR-004 (automatic created/updated audit stamps), BR-005 (cascade delete of details), BR-007 (school user from the entry check is the audit user), BR-008 (roll paging with wrap-around)

**Notes:** A check that the code is not in use in school operation hours before delete exists only as a DISABLED source block; in the active code the delete proceeds without that check and the message "Opening hour code exist in sch operation hour table." is unreachable. The program creation audit uses the school user number resolved at entry.

**User Interface:** Opening Hour Code Maintenance -- first panel "Opening Hours Header Maintenance" (green-screen title: 'Opening Hours Header Maintenan-ce'), second panel (green-screen title: 'Opening Hour Header Maintenanc-e'). Commands: Cmd 01 Return, Cmd 03 Search Opening Hr Code, Cmd 04 Mtd Details, Cmd 05 Print File, Cmd 07 Accept, Cmd 24 Delete, Roll keys to Page.

---

##### Story S1-2 -- Maintain opening hour time-slot details

**As an** authorised school administrator (reached from Opening Hour Code Maintenance, Cmd 04 = Mtd Details, or launched from its own menu entry)
**I want** to define the day, start time, end time and opening hour type for a code, one slot at a time,
**so that** each opening hour code fully describes when the school is open.

**Priority:** Must have

**Acceptance Criteria:**
- Given the code entry panel of detail maintenance, When I press Accept (Cmd 07) with a blank code, Then the system shows "Opening hour code must be entered."; with an unknown code, "Openign hour code is not valid." (typo quoted from source).
- Given a valid code, When I enter a day code, Then it must be present ("Day code must be entered.") and an active day value ("Day code must between 1 to 7." -- grammar as in source); entering "?" substitutes the first valid day code from the code table.
- Given a valid day, When I enter a start time, Then it must be present ("Start time must be entered.") and between 0800 and 2100 ("Start time must be between 0800 and 2100.").
- Given a valid slot key, When the slot does not exist, Then a placeholder slot record is written immediately and locked so the second panel can be completed; if I press Cmd 01 = Return without accepting, the placeholder is deleted and no data remains.
- Given the second panel, When I press Accept (Cmd 07), Then the end time must be present ("End time must be entered."), within 0800-2200 ("End time must be between 0800 and 2200."), not earlier than the start time ("End time must be >= Start time."), and the opening hour type must be present ("Open hour type must be entered.") and an active type value ("Opend hour type is not valid." -- typo quoted from source); "?" substitutes the first valid type code.
- Given an existing slot, When I press Cmd 24 = Delete, Then only that slot is deleted; the Delete command is offered only for existing slots.
- Given another user holds the slot, When I try to open it, Then the record-lock prompt appears with "Determine who is using subject no. before pressing Cmd 05"; Cmd 01 cancels my request, any other key retries.

**Business Rules Covered:** BR-001 (code must exist in the opening hours header), BR-002 (day code valid and active), BR-003 (start time 0800-2100), BR-004 (placeholder write for new slots), BR-005 (placeholder deleted on cancel), BR-006 (end time rules), BR-007 (type valid and active), BR-008 (delete only existing slots), BR-009 (lock prompt), BR-010 (descriptions from code tables), BR-011 (no audit trail on time-slot records)

**Notes:** The time-slot records carry no created/updated audit fields, so there is no audit of who created or changed a slot. Launched from SGM534 Cmd 04 the code is already validated; launched from its own entry point no authorisation check exists in staged source (see Known Gaps).

**User Interface:** Opening Hour Information -- first panel "Opening Hours Detail Maintenance" (green-screen title: 'Opening Hours Detail Maintenan-ce'), second panel (same title). Commands: Cmd 01 Return, Cmd 02 Srch Open Hr Cde, Cmd 03 Srch Open Hr Detail, Cmd 05 Print File, Cmd 07 Accept, Cmd 24 Delete.

---

##### Story S1-3 -- Print the opening hours listing

**As an** authorised school administrator
**I want** to submit a batch listing of all opening hour codes with their time-slot details,
**so that** I have a printed reference of the full opening hours configuration.

**Priority:** Should have

**Acceptance Criteria:**
- Given the code entry panel (either program), When I press Cmd 05 = Print File, Then a batch job is submitted and I stay on the panel.
- Given the batch job runs, Then the report lists every opening hour header (code, description, updated-by, updated date) followed by each of its time slots (day, start time, end time, type code and type description), and ends with "**** END OF REPORT ****".

**Business Rules Covered:** BR-005 (listing shows the code/detail relationship)

**Notes:** The batch submission wrapper (SBMPGM) and the code-table lookups used by the report are not staged -- submission mechanism and table lookup details are unable to verify. Report title in source: "Opening Hour Header & Details Listing".

**User Interface:** Opening Hour Code Maintenance / Opening Hour Information -- Cmd 05 = Print File on the first panel of each program.

---

#### Epic 2: Kiosk Schedule Upload (KSC502CL -- batch)

A non-interactive batch job that rebuilds the kiosk course-schedule upload files and deactivates expired schedules. There is no screen; the "user" is the operations/scheduling staff who schedule and monitor the run.

---

##### Story S2-1 -- Schedule and run the nightly kiosk schedule upload

**As an** operations/scheduling staff member
**I want** the system to rebuild the kiosk schedule upload files from the active kiosk course schedules each time the job runs,
**so that** the kiosk always shows the current, complete course schedule.

**Priority:** Must have

**Acceptance Criteria:**
- Given the job is started, Then both upload files (Kiosk Schedule Header and Kiosk Schedule Detail) are completely deleted and rebuilt from scratch during the run -- every run replaces the previous content.
- Given the run date, Then it is the date held in the NEXTDATE date file (the job's controller points the standard date file at NEXTDATE), and every upload decision uses that date.
- Given an active kiosk schedule, When the run processes it, Then it is uploaded only if its publish date is on or before the run date, its remove date is after the run date, and its status is active.
- Given a schedule whose course control record or fee term record is missing, Then that schedule is skipped and not uploaded.

**Business Rules Covered:** KSC502 BR-001 (upload window), BR-002 (wipe and rebuild each run), BR-016 (skip records with missing course/fee-term masters), BR-017 (run date = NEXTDATE-based date)

**Notes:** The caller of the job (menu or job scheduler) is not staged -- unable to determine from source code. There is no error handling anywhere in the job: no messages are produced, and a duplicate key condition (for example two classes sharing the same store, course, day, times and schedule date) would end the run abnormally with an unhandled file error.

**User Interface:** None -- non-interactive batch program. No display file, no prompts, no report; the output is the two rebuilt upload files.

---

##### Story S2-2 -- Automatic deactivation of expired kiosk schedules

**As an** operations/scheduling staff member
**I want** the upload job to automatically end kiosk schedules that can no longer run,
**so that** expired or impossible-to-run schedules stop being offered and their held capacity is released.

**Priority:** Must have

**Acceptance Criteria:**
- Given an active kiosk schedule, When its class is missing or the class is not active, Then the schedule is ended: status set to inactive, balance count zeroed, remove date forced to the run date if it was still in the future.
- Given an active kiosk schedule, When it is past its remove date, has a zero balance count, has no remaining capacity (allocated minus registered), or its last billing month is before the class start month, Then the schedule is ended in the same way.
- Given a schedule that is ended and carried a balance count, Then that count is released from the class master's reserved count, and the class master is audit-stamped with the date, time and job user.

**Business Rules Covered:** KSC502 BR-003 (class missing/inactive ends schedule), BR-004 (remove date / capacity / billing-month conditions end schedule), BR-005 (remove date forced to run date, balance zeroed), BR-006 (reserved count released to class master), BR-018 (audit user from the job's user profile)

**Notes:** Source-quality risk: the billing-month re-computation helper (SPM576) has its calculation branches commented out in the staged source, so when a class's last billing month is zero or before the class start month, the deactivation routine can loop without progress (potential infinite loop). This must be treated as a defect risk in modernisation, not as intended behaviour.

**User Interface:** None -- non-interactive batch program.

---

##### Story S2-3 -- Fee and GST computation for uploaded schedule rows

**As an** operations/scheduling staff member
**I want** each uploaded schedule row to carry the correct course fee, GST, registration fee and deposit amounts,
**so that** students registering through the kiosk see correct charges.

**Priority:** Must have

**Acceptance Criteria:**
- Given a schedule row, When the run computes its course fee, Then the course unit fee effective on the schedule date is used (tuition plus the three additional fee components), the store-specific fee row first and the all-store row as fallback, and the fee is multiplied by the fee term number of months to cover the payment period.
- Given the course-fee GST code (system option 7503), Then the GST rate for that code is applied to the course fee; the registration fee (system option 8202) carries GST at the same rate; the deposit charge number (system option 8252) is used to look up the deposit amount in the charge table (store-specific row first, then all-store row), and the deposit GST rate (system option 9396) is applied to the deposit.
- Given no fee row is effective on the schedule date, Then the uploaded fee and GST amounts remain zero (no error is raised).

**Business Rules Covered:** KSC502 BR-011 (fee composition and store/all-store fallback), BR-012 (fee multiplied by fee term months), BR-013 (GST codes 7503/9396, registration fee 8202, deposit charge 8252), BR-015 (available count = allocated - registered; reserve count written as 0)

**Notes:** If no fee or deposit amount is found, zero is written silently -- there is no warning mechanism in the job. Period type and course type labels are selected from label positions whose full definition is not visible in the staged source (only the comment "01 Month, 02 Mths, 03 Individual, 04 Group" is available).

**User Interface:** None -- non-interactive batch program.

---

##### Story S2-4 -- Eligible birth-date ranges on uploaded rows

**As an** operations/scheduling staff member
**I want** each uploaded schedule row to carry the eligible birth-date range derived from the course age limits and the class actual start date,
**so that** the kiosk can show which students the class accepts.

**Priority:** Must have

**Acceptance Criteria:**
- Given a course with a valid age range, Then Birth Date From is the class actual start date minus (age limit to x 12) months, and Birth Date To is the class start date minus (age limit from x 12) months; month offsets are capped at 999 months and the day component is forced to 01.
- Given the course age limit (to) is 13 or more, Then Birth Date From is set to 0 (no lower age bound).
- Given a store + course group spanning several schedule rows, Then the uploaded header carries the minimum (From) and maximum (To) of the rows' birth-date ranges.
- Given a class or course record is missing, Then the birth-date computation leaves the range at zero (no error is raised).

**Business Rules Covered:** KSC502 BR-008 (birth-date range computation), BR-009 (age-to >= 13 removes lower bound), BR-010 (group range = min/max of details)

**Notes:** A suspected typo in the staged source tests the payment-period value instead of the month offset when applying the 999-month cap; treated as a defect candidate in modernisation.

**User Interface:** None -- non-interactive batch program.

---

##### Story S2-5 -- Rebuild the kiosk schedule course-list headers

**As an** operations/scheduling staff member
**I want** the upload job to produce one course-list header per store + course group with the course description,
**so that** the kiosk can present courses grouped by store and course.

**Priority:** Must have

**Acceptance Criteria:**
- Given a store + course group of uploaded detail rows, Then one header row is written for the group carrying the store, course, course description (from the course control master), the group's birth-date range, and creation date/time/user.
- Given the last group of the run, Then its header is written when the record loop ends.
- Given a schedule row whose course control record is missing, Then the row is skipped (no header impact).

**Business Rules Covered:** KSC502 BR-010 (group header range), BR-016 (missing course control skips record)

**Notes:** Header writes are not protected against duplicates; a duplicate primary key would end the run abnormally (unhandled error, no message).

**User Interface:** None -- non-interactive batch program.

---

#### Epic 3: Student Discount Administration (SGM570CL, SGM571CL)

Define discount masters (per student type and authorised user group) and their level-range discount detail lines. Access is split by operator user group (EDU / HRD).

---

##### Story S3-1 -- Create and maintain discount master records

**As an** authorised school administrator (school-user access level 1 or above for program SGM570)
**I want** to create a discount master with description, short name, student type and authorised user group, and to update it,
**so that** discounts are defined once and can be reused by detail lines.

**Priority:** Must have

**Acceptance Criteria:**
- Given the discount code panel, When I press Accept (Cmd 07) with no code, Then the system shows "Discount code must be entered."; with an unknown code, "Discount code is not valid."; with a code belonging to a user group I do not belong to, "You are not authorised user for this discount code."
- Given the maintenance panel, When I press Accept (Cmd 07), Then the description must be entered ("Description must be entered."), the short name must be entered ("Short name must be entered.") and must not already exist on another record ("Short name already exist in other record."), the student type must be entered ("Student type must be entered.") and valid ("Student type is not valid."), and the authorised user group must be entered ("Authorised user group must be entered.") and valid ("Authorised user group is not valid.").
- Given I am not a member of the EDU group, When I try to set the user group to EDU, Then the system shows "This user group is only for EDU user."; likewise for HRD ("This user group is only for HRD user.").
- Given I press Cmd 09 = Add rec, Then the next free discount code is allocated (highest existing code + 1, or 1 when the file is empty) and the master record is opened in add mode; entering "?" in student type or user group substitutes the first valid code from the code table.
- Given a newly created master, When I press Cmd 01 = Return without accepting, Then the just-created record is deleted (rolled back).
- Given an existing record, When I press Cmd 24 = Delete, Then the master record and every discount detail line for that code are deleted together (cascade delete).

**Business Rules Covered:** BR-001 (discount code is the unique key), BR-002 (short name unique across all records), BR-003 (student type and user group validated against code tables), BR-004 (record access restricted to matching user group), BR-005 (cannot set a group I do not belong to), BR-006 (next code allocation), BR-007 (cascade delete of details), BR-008 (rollback of unaccepted new record), BR-010 (audit stamps), BR-011 ("?" code-table prompt), BR-012 (search filtered to my group), BR-013 (entry authorisation, minimum level 1)

**Notes:** After accepting a NEW master in add mode the program automatically opens the discount detail screens for that code; if no detail line is created, the just-created master record is deleted ("For Add, if detail not created, then delete header rec"), then the next code is allocated and adding continues.

**User Interface:** Discount Master Maintenance -- first panel (green-screen title: 'Discount Master Maintenance - '), commands Cmd 01 Return, Cmd 02 Search Discount Code, Cmd 04 Mtd Details, Cmd 05 Print File, Cmd 07 Accept, Cmd 09 Add rec; second panel, commands Cmd 01 Return, Cmd 07 Accept, Cmd 24 Delete.

---

##### Story S3-2 -- Maintain discount detail lines (level ranges and rates)

**As an** authorised school administrator (school-user access level 1 or above for program SGM571)
**I want** to define discount detail lines per discount code -- a level-from / level-to range and a discount rate --
**so that** each discount applies a different rate to each level band.

**Priority:** Must have

**Acceptance Criteria:**
- Given the detail selection panel, When I press Accept (Cmd 07) with no code, Then the system shows "Discount code must be entered."; with an unknown code, "Discount code is not valid."
- Given a new line, When my level-from falls inside an existing detail range for the same code, Then the system shows "Level from will overlap with other record."
- Given the second panel, When I press Accept (Cmd 07), Then the level-to must be entered ("Discount level to must be entered."), must not be lower than level from ("Discount Level to must be >= level from."), must not overlap another record's range ("Level to is overlapping with other record."), and the discount rate must be entered ("Discount rate must be entered.") and be greater than 0 and at most 100 ("Discount rate must be >0 and <= 100.").
- Given a new line, When I press Cmd 01 = Return without accepting, Then the just-written line is deleted (rolled back); given an existing line, When I press Cmd 24 = Delete, Then only that line is deleted.
- Given another user holds the line, When I try to open or save it, Then the record-lock prompt appears with "Determine who is using discount cde before pressing Cmd 05"; Cmd 01 cancels, any other key retries.
- Given the line was deleted by another user between my validation and save, Then the update is aborted with "Discount record does not exist. Pls check."
- Given I accepted a new line, Then level-from resets to 0 and I can immediately add another line for the same code.

**Business Rules Covered:** BR-001 (detail key = discount code + level from), BR-002 (level to >= level from), BR-003 (rate greater than 0 and at most 100), BR-004 (no overlapping ranges), BR-005 (level from may be 0 -- validation deliberately removed by change "Allow from level is 0"), BR-006 (two-phase write: code + level from written first, level to + rate on accept), BR-007 (rollback on cancel/delete), BR-008 (add-mode repeat prompt), BR-009 (master header fields are display-only here), BR-010 (started with a code from the master program, or freely from its own entry), BR-012 (search filtered to my group), BR-013 (entry authorisation, minimum level 1)

**Notes:** Unlike the master program, SGM571 applies NO user-group restriction of its own: any operator authorised for SGM571 can maintain any discount detail line. The group restriction is enforced only at the master level (see Known Gaps).

**User Interface:** Discount Details Maintenance -- first panel (green-screen title: 'Discount Details Maintenance- '), commands Cmd 01 Return, Cmd 02 Discount Code, Cmd 03 Discount Details, Cmd 05 Print File, Cmd 07 Accept; second panel, commands Cmd 01 Return, Cmd 07 Accept, Cmd 24 Delete.

---

##### Story S3-3 -- Search discount codes and detail lines

**As an** authorised school administrator
**I want** guided search screens for discount codes and for the detail lines of a code,
**so that** I can find records without knowing their codes.

**Priority:** Should have

**Acceptance Criteria:**
- Given I press Cmd 02 = Search Discount Code, Then a subfile search list opens, filtered to my user group (HRD members see HRD records, EDU members see EDU records, members of both see all; a member of neither sees with a blank filter).
- Given I select a code in the master program, Then the master record opens for maintenance; in the detail program, the selected code is loaded on the selection panel.
- Given I press Cmd 03 = Discount Details in the detail program, Then a subfile search of the detail lines for the on-screen code opens, and my selection opens that detail line.

**Business Rules Covered:** BR-012 (discount module -- search filtered to the operator's group)

**Notes:** Both search programs (SGM572, SGM573) are staged and were used as-is in this analysis.

**User Interface:** Discount Master Maintenance / Discount Details Maintenance -- Cmd 02 and Cmd 03 on the first panel of each program.

---

##### Story S3-4 -- Print the discount files

**As an** authorised school administrator
**I want** to submit a print of the discount files from either discount program,
**so that** I have a printed reference of the discount configuration.

**Priority:** Could have

**Acceptance Criteria:**
- Given either discount program, When I press Cmd 05 = Print File, Then the discount print controller is started and I stay on the current panel.

**Business Rules Covered:** None directly (output only)

**Notes:** The print controller (SGM574CL) is NOT staged -- the report layout, selection and content are unable to determine from source code.

**User Interface:** Discount Master Maintenance / Discount Details Maintenance -- Cmd 05 = Print File on the first panel of each program.

---

#### Epic 4: School Operation Hours (SGM607CL)

Assign opening and closing hour codes to a school over a date range; these records consume the codes maintained in Epic 1.

---

##### Story S4-1 -- Create and maintain school operation hour records

**As a** school administrator
**I want** to define, for a school and a start date, an opening hour code, a closing hour code and an optional end date,
**so that** each school has a documented operating-hours profile over a date range.

**Priority:** Must have

**Acceptance Criteria:**
- Given the first panel, When I press Accept (Cmd 07) with no school, Then the system shows "School code must be entered."; with an unknown school, "School code is not valid." (the school name is shown once validated).
- Given the first panel, When I press Accept (Cmd 07) with no start date, Then the system shows "Start date must be entered."; with an invalid calendar date, "Start date is invalid."; with a year outside the permitted range, the date-range checker's own message ("Year MUST be within      and     .").
- Given a valid school and start date, When the record exists, Then it opens for editing; when it does not exist, a new record is created immediately and locked, and if I press Cmd 01 = Return before accepting it is deleted (create-then-rollback).
- Given the second panel, When I press Cmd 02 = Opening Hr, Then the opening hour code search opens and my selection loads that code with its description; when I press Cmd 03 = Closing Hr, Then the closing hour code search opens similarly.
- Given the second panel, When I press Accept (Cmd 07), Then the opening hour code must be present and valid ("Opening hour code is not valid."), the closing hour code must be present and valid ("Closing hour code is not valid."), the end date is optional (blank = open-ended), must be a valid date ("End date is invalid." / date-range message) and must not be earlier than the start date ("End date must be >= start date.").
- Given an existing record, When I press Cmd 24 = Delete, Then the record is deleted.
- Given another user holds the record, When I try to open it, Then the record-lock prompt appears with "Determine who is using subject no. before pressing Cmd 05"; Cmd 01 cancels, any other key retries.
- Given an existing record, Then the "Last Updated By" user number, date and time are shown on the second panel (the name field is always blank -- see Notes).

**Business Rules Covered:** BR-001 (school + start date is the unique key), BR-002 (create-then-rollback), BR-003 (end date optional, open-ended when absent), BR-004 (end date >= start date), BR-005 (automatic created/updated audit), BR-006 (audit user = JDA user number from the user profile; 0 if no profile), BR-007 (opening code must reference a valid opening hours header; closing code must reference a valid closing hours header)

**Notes:** Validation of opening/closing codes only fires when the field is blank -- a manually typed but invalid code is not re-validated at accept time (only the blank/zero case is caught), inconsistent with the school-code check. The "Last Updated By" name always displays blank (no school-user lookup is performed).

**User Interface:** School Operation Hours Maintenance -- first panel (green-screen title: 'School Operation Hour Maintena-' / 'nce'), second panel (green-screen title: 'School Operation Maintenance  -', appears truncated in source). Commands first panel: Cmd 01 Return, Cmd 02 Sch Operation Hr, Cmd 05 Print File, Cmd 07 Accept, Roll keys; second panel: Cmd 01 Return, Cmd 02 Opening Hr, Cmd 03 Closing Hr, Cmd 07 Accept, Cmd 24 Delete.

---

##### Story S4-2 -- Search and page through school operation hour records

**As a** school administrator
**I want** to search existing school operation hour records and page through them with the roll keys,
**so that** I can review the full operating-hours set-up.

**Priority:** Should have

**Acceptance Criteria:**
- Given the first panel, When I press Cmd 02 = Sch Operation Hr, Then a search opens returning a school and start date; the matching record opens if it exists.
- Given the first panel, When I use the Roll up / Roll down keys, Then I step forward/backward through existing records.

**Business Rules Covered:** BR-001 (records identified by school + start date)

**Notes:** The search helper (SGM612) is staged and was used as-is.

**User Interface:** School Operation Hours Maintenance -- Cmd 02 and Roll keys on the first panel.

---

##### Story S4-3 -- Print the school operation hours file

**As a** school administrator
**I want** to submit a batch print of the school operation hours file,
**so that** I have a printed reference.

**Priority:** Could have

**Acceptance Criteria:**
- Given the first panel, When I press Cmd 05 = Print File, Then a batch print job is submitted via the batch submission wrapper.

**Business Rules Covered:** BR-008 (Cmd 05 submits the print program)

**Notes:** The print program (SGM613CL) and the batch submission wrapper (SBMPGM) are NOT staged (SGM613CL is a 3-line placeholder stub) -- the report layout and submission mechanism are unable to verify.

**User Interface:** School Operation Hours Maintenance -- Cmd 05 = Print File on the first panel.

---

### 4. Cross-Cutting Business Themes

| Theme | Where it applies | Summary |
|---|---|---|
| Entry authorisation | SGM534CL, SGM570CL, SGM571CL | School-user check (group SCH, minimum level 1) via the shared authority program SGM580; program does not start if the check fails. SGM535CL, KSC502CL and SGM607CL have NO such check (security gaps). |
| User-group model | SGM570 / SGM571 (discount module) | Operators are checked against the EDU and HRD user-group membership files at start-up; record access, search filters and the ability to set a group are all restricted by membership. |
| Audit trail | SGM534 (headers), SGM570 (masters), SGM607 (operation hours), KSC502 (upload files) | Created/updated date, time and user stamped automatically. SGM535 (time slots) has NO audit fields at all. SGM607 shows the updated-by user number only (name always blank). |
| Create-then-rollback | SGM535 (placeholder slot), SGM570 (master + no-detail cleanup), SGM571 (detail line), SGM607 (operation hour) | New records are written immediately so the screen can lock and hold them; returning without accepting deletes the record again. |
| Concurrent-user handling | SGM535, SGM570, SGM571, SGM607 | Record-lock prompt (DEV500) with retry or cancel; the lock-holder lookup helper (DEV504CL) is not staged. |
| Search/print utilities | All interactive programs | SGM547, SGM548, SGM549, SGM612, SGM572, SGM573 (searches); SGM536, SGM613CL, SGM574CL via SBMPGM (prints). |
| Code-table validation | SGM535 (day, type), SGM570 (student type, user group) | "?" entry substitutes the first valid code; values validated against code tables (TBLF03 / TBLF04 helpers, not staged). |

---

### 5. Known Gaps

| # | Gap | Impact | Evidence |
|---|---|---|---|
| G-01 | No authorisation check in SGM607CL (School Operation Hours Maintenance) | Any signed-on user can maintain school operation hours; security gap | SGM607CL contains no SGM580/GETUSR call; confirmed in analysis |
| G-02 | No authorisation check in SGM535CL (Opening Hour Information) | Direct menu launch of the program bypasses the SGM534CL authorisation gate | SGM535CL has no auth call; relies on caller |
| G-03 | No error handling in KSC502 batch job; no auth in its CL | Failures (duplicate keys, missing records) end the run silently or abnormally; no message trail; anyone able to call the job can run it | Analysis section 14: zero error messages; unhandled conditions E-001..E-005 |
| G-04 | KSC502 billing-month helper (SPM576) has its computation commented out | Potential infinite loop in the deactivation routine when a class's last billing month is 0 or before the class start month | Analysis E-004; SPM576 branches commented out |
| G-05 | KSC502 staged source incomplete (no D-spec section; IF/ENDIF imbalance) | Staged source would not compile as-is; indicates the staged extract is incomplete or altered | Analysis E-005 and Technical Observations |
| G-06 | Delete of an opening hour code is NOT checked against school operation hours (disabled source block) | Deleting a code in use by a school operation period can leave a dangling reference; message "Opening hour code exist in sch operation hour table." unreachable | SGM534 disabled block, marker 03125 |
| G-07 | SGM535 (time-slot) records carry no audit fields | No trail of who created/changed a time slot | SGMOPD has no audit fields |
| G-08 | SGM607 "Last Updated By" name always blank | Operator cannot see who last updated by name (only user number) | No school-user lookup performed |
| G-09 | SGM571 applies no user-group restriction | Any operator authorised for SGM571 can maintain any discount detail line; group restriction enforced only at master level | Analysis section 15 |
| G-10 | SGM607 opening/closing code validation only fires on blank entry | A manually typed invalid code is not re-validated at accept | Analysis Technical Observations |
| G-11 | Menu entries (S No 1-6 menu numbers / parent programs) not in staged source | "How to access" menu/option columns cannot be filled -- unable to determine from source code | All analyses, Missing documentation |
| G-12 | Caller of KSC502CL (scheduler/menu) not staged | Run trigger, frequency and ownership of the batch job unable to determine from source code | KSC502 analysis |
| G-13 | Consumer of the kiosk upload files (KSCKSH / KSCKSD) not staged | How the kiosk reads the rebuilt files unable to determine from source code | KSC502 analysis |
| G-14 | Print programs and helpers not staged: SGM613CL (placeholder stub), SGM574CL, SBMPGM, TBLF03, TBLF04, DEV504CL, GETGST, DATE06, DATGET, DATCHG, DAT512 | Report layouts, code-table lookup semantics, lock-holder lookup and several date utilities unable to verify | All analyses, Missing documentation |
| G-15 | Discount physical files (SGMDSH, SGMDSD, SGMDSHL1, EDUUSR, HRDUSR) and several reference files not staged as file definitions | Field types/keys inferred from program usage only | SGM570_571 analysis, section 10 |
| G-16 | SGM607 own files not staged (SGMOPH / SGMOPN taken from the opening-hours folder); SGMCLH, TBLSTR, MENUCTL, MENUPRF referenced but not all staged | Entity definitions partly inferred | SGM607 analysis, section 1 |
| G-17 | Message typos preserved verbatim in source ("Openign hour code is not valid.", "Day code must between 1 to 7.", "Opend hour type is not valid.", "Determine who is using subject no. before pressing Cmd 05") | Cosmetic only; quoted as-is in stories above | SGM535 analysis, section 14 |
| G-18 | Stale/contradictory comments (e.g. "or >2030" vs code testing 2100; SGM571CL section header reads "Opening Hours Details Maintenance") | Documentation risk for future maintainers | SGM535 / SGM571 analyses |

---

### 6. Modernisation Considerations

1. **Standardise entry authorisation.** SGM535CL, KSC502CL and SGM607CL lack the school-user check used by SGM534CL / SGM570CL / SGM571CL. Any modernisation must add a consistent authorisation gate (or centralised menu security) to all six entry points.
2. **Add error handling and monitoring to the kiosk upload job.** KSC502 has no messages, no logging and no abort handling; introduce job logging, duplicate-key protection (the detail key omits the class number), and a run summary. Fix or re-enable the SPM576 billing-month computation to eliminate the infinite-loop risk.
3. **Re-enable or replace the disabled delete protection.** The SGM534 check preventing deletion of an opening hour code still in use by school operation hours is disabled; re-implement as an active constraint so SGM607 references cannot dangle.
4. **Add an audit trail to opening hour time slots.** SGM535/SGMOPD records have no created/updated fields; add audit columns for compliance and change tracking.
5. **Resolve the user-group model for discounts.** The EDU/HRD membership model is enforced inconsistently (master yes, details no). Decide whether group restrictions belong at the detail level too, and document the "both groups" and "neither group" behaviours.
6. **Fix validation gaps in SGM607.** Validate opening/closing codes at accept time (not only when blank), and populate the updated-by name from the school-user master so the screen shows who last changed the record.
7. **Consolidate the create-then-rollback pattern.** Four programs write new records immediately and delete them on cancel. Consider transactional create-at-accept in a modern UI to reduce orphaned-record risk.
8. **Replace the lock-prompt pattern.** The DEV500 retry/cancel prompt with the un-staged DEV504CL holder lookup should become a modern concurrency model (optimistic locking with clear "record changed" messages).
9. **Retire 2-digit date assumptions and message typos.** Dates are stored in century-safe numeric form, but several messages and comments are stale; correct text during migration (while preserving verbatim quotes in historical documentation).
10. **Recover or reconstruct missing dependencies.** Obtain live source for SBMPGM, SGM613CL, SGM574CL, TBLF03/TBLF04, DEV504CL, GETGST, DATE06, DATGET/DATCHG/DAT512, the code tables (SZDAYC, SOPTYP, SDSSTY, SDSUSR) and the discount file definitions before cutover; current behaviour there is unable to verify.
11. **Document the batch trigger.** The caller/scheduler of KSC502CL and the kiosk-side consumer of the upload files are outside the staged source; capture the actual run schedule and consumer contract during discovery.
12. **Keep error messages verbatim during migration only as reference.** The typos in messages (G-17) should be corrected in a modernised UI, with a mapping table retained from this document.

---

### Appendix: Verbatim Error Message Catalogue (quick reference)

| Program | Message (verbatim, incl. typos) |
|---|---|
| SGM534 | "Opening hour code must be entered." / "Description must be entered." / "Opening hour code is not valid." / "Opening hour code exist in sch operation hour table." (disabled, unreachable) |
| SGM535 | "Opening hour code must be entered." / "Openign hour code is not valid." / "Day code must be entered." / "Day code must between 1 to 7." / "Start time must be entered." / "Start time must be between 0800 and 2100." / "End time must be entered." / "End time must be between 0800 and 2200." / "End time must be >= Start time." / "Open hour type must be entered." / "Opend hour type is not valid." / "Determine who is using subject no. before pressing Cmd 05" |
| KSC502 | None -- no error messages exist in the staged source |
| SGM570 | "Discount code must be entered." / "Discount code is not valid." / "Description must be entered." / "Short name must be entered." / "Short name already exist in other record." / "Student type must be entered." / "Student type is not valid." / "Authorised user group must be entered." / "Authorised user group is not valid." / "Determine who is using discount cde before pressing Cmd 05." / "This user group is only for EDU user." / "This user group is only for HRD user." / "You are not authorised user for this discount code." |
| SGM571 | "Discount code must be entered." / "Discount code is not valid." / "Discount level from must be entered." (defined but unreachable) / "Determine who is using discount cde before pressing Cmd 05." / "Discount level to must be entered." / "Discount Level to must be >= level from." / "Discount rate must be entered." / "Discount rate must be >0 and <= 100." / "Level from will overlap with other record." / "Level to is overlapping with other record." / "Discount record does not exist. Pls check." |
| SGM607 | "School code must be entered." / "School code is not valid." / "Start date must be entered." / "Start date is invalid." / "Opening hour code is not valid." / "Closing hour code is not valid." / "End date is invalid." / "End date must be >= start date." / "Determine who is using subject no. before pressing Cmd 05" / "Year MUST be within      and     ." (from the date-range checker) |

---

*End of document. Business View v2 -- for the Business Rules detail see `S1-S6_Combined-Business-Rules-Wiki.md`; for data entities see `S1-S6_Combined-ERD.md`; for the technical specification see `S1-S6_Combined_Complete_Functional_Specification.md`.*

---

## 2. Program Overview

### 2.1 SGM534CL / SGM534 -- Opening Hour Code Maintenance

**CL controller (SGM534CL)**

| Attribute | Value |
|---|---|
| Program Type | CL PGM (OPM), 31 lines |
| Purpose | Retrieves the caller's 400 user profile (RTVUSRPRF), performs the school-user authority check via SGM580 (USRGRP='SCH', MINLVL=1, PRGNM='SGM534'), then calls SGM534 with the resolved school user number; ends without calling SGM534 if &CANCOD *NE 'OK' |
| Entry Parameters | None (standalone PGM) |
| External Calls | RTVUSRPRF, SGM580, SGM534 |
| Auth Check | Yes (SGM580) |
| Unused variables | &FLAG, &NAME, &CMD declared but never used |

**Main RPG (SGM534)**

| Attribute | Value |
|---|---|
| Program Type | OPM RPG/400 interactive (fixed format), 244 lines |
| Purpose | Maintains opening hours header records (SGMOPH): search, create, update, delete (with cascade delete of SGMOPD details), roll-up/roll-down paging, batch print of the header/details listing |
| Entry Parameters | PARM INNUMB 50 -- school user number (from SGM580 output &INNBR) |
| Subroutines | PRINT (line 223), INITS2 (line 228) |
| Files Accessed | SGM534FM (WORKSTN), MENUCTL (DISK, IF, K), SCHUSR (DISK, IF, K), SGMOPN (DISK, IF, K, change marker 03125; no active reference), SGMOPD (DISK, UF, K, A), SGMOPH (DISK, UF, K, A) |
| External Calls | DATE10, SGM547, SGM535, DAT507 (x3), SBMPGM |

**DDS display file (SGM534FM):** 110 lines; SCRN1 (code entry/search/commands) + SCRN2
(description entry, audit display, accept/delete). File-level keywords: DSPSIZ(24 80 *DS3),
REF(*LIBL/TBLBYR), CHGINPDFT(CS), MSGLOC(24), plus a file-level PRINT keyword (unusual for a
display file; effect unable to determine from source code).

### 2.2 SGM535CL / SGM535 -- Opening Hour Information (Detail Maintenance)

**CL controller (SGM535CL)**

| Attribute | Value |
|---|---|
| Program Type | CL PGM (OPM), 10 lines |
| Purpose | Calls SGM535 with a blank opening hour code (&OPCOD initial value ' ') |
| Auth Check | NONE -- no SGM580/GETUSR or other authority check in this CLP (contrast with SGM534CL) |

**Main RPG (SGM535)**

| Attribute | Value |
|---|---|
| Program Type | OPM RPG/400 interactive (fixed format), 404 lines |
| Purpose | Maintains opening hours detail/time-slot records (SGMOPD) for a given opening hour code: search, create, update, delete, roll paging, day/type code-table validation ('?' wildcard via TBLF03/TBLF04), record-lock prompting (DEV500), batch print |
| Entry Parameters | PARM INCDEA 3 -- opening hour code (blank from SGM535CL; populated from SGM534 Cmd 04) |
| Subroutines | PRINT (line 378), INITS2 (line 383) |
| Files Accessed | SGM535FM (WORKSTN), MENUCTL (DISK, IF, K, UC), SGMOPH (DISK, IF, K), SGMOPD (DISK, UF, K, A) |
| External Calls | DATE10, SGM547, SGM548, TBLF03 (x2), TBLF04 (x3), DEV500, SBMPGM |

**DDS display file (SGM535FM):** 134 lines; SCRN1 (code/day/start-time entry) + SCRN2 (end-time/
type entry). Same file-level keyword set as SGM534FM (including the unusual PRINT keyword). DDS
anomaly: line 113 places the literal 'Opening Hour Type:' at row 13 col 11, overlapping the
'End Time.........:' literal; runtime display of the row 13 label unable to determine from source
code with certainty.

### 2.3 KSC502CL / KSC502 -- Upload KIOSK Schedule (batch)

**CL controller (KSC502CL)**

| Attribute | Value |
|---|---|
| Program Type | CL program (PGM/ENDPGM), 9 lines |
| Purpose | OVRDBF FILE(INVDAT) TOFILE(NEXTDATE), then CALL PGM(KSC502); the date file read by DAT508 is therefore NEXTDATE |
| Auth Check | None in staged CLP |
| Trigger | Unable to determine from source code (no menu CL, scheduler, or caller of KSC502CL is staged) |

**Main RPG (KSC502)**

| Attribute | Value |
|---|---|
| Program Type | OPM RPG/400 batch / file-upload program, 556 lines; NO display file, NO printer file, no input parameters |
| Purpose | "Upload Schedule To KIOSK Class Schedule" (header comment): clear and rebuild KSCKSH (header) and KSCKSD (detail) from active KSCKLD records; before upload, deactivate schedules whose class is missing/inactive or whose capacity/billing conditions no longer hold |
| Entry Parameters | None (no *ENTRY PLIST) |
| Subroutines | UPDCLD, GETFEE, CRTCSH, CMPBFD (4) |
| Files Accessed | MENUCTL (R), MENUPRF (R), OPTIONS (R), SGMCCA (R), SGMCCTL1 (R), KSCKLDL2/KSCKLD (R/U), SGMFTM (R), SGMCUF (R), SGMCLS (R/U), KSCKSH (R/W/D), KSCKSD (R/W/D) |
| External Calls | DAT508, DAT507, DATGET, DATCHG, DAT512, GETGST, SPM744, SPM576, DATE06 |
| Staged-source caveat | KSC502.rpg has NO D-spec section as staged; IF/ENDIF imbalance in main loop and CMPBFD (see Section 22, E-005) |

**Callees:** SPM576 (199 lines; compute next Last Billing Month -- all payment-branch computation
commented out as staged) and SPM744 (151 lines; Get Charge Fee from SGMCHG with all-store
fallback).

### 2.4 SGM570CL / SGM570 -- Discount Master Maintenance

**CL controller (SGM570CL)**

| Attribute | Value |
|---|---|
| Program Type | OPM CL program (PGM/ENDPGM), 28 lines |
| Purpose | RTVUSRPRF, then SGM580 auth (USRGRP 'SCH', MINLVL 1, PRGNM 'SGM570'); if &CANCOD <> 'OK' GOTO END; otherwise CALL SGM570 PARM(&INNBR) |

**Main RPG (SGM570)**

| Attribute | Value |
|---|---|
| Program Type | OPM RPG, fixed-format, externally described, cycle-driven (TAG/GOTO), 504 lines |
| Purpose | Maintain discount master records (SGMDSH: code, description, short name, student type, authorised user group) and cascade-delete details (SGMDSD) |
| Entry Parameters | INNUMB (50, User # / school user ID from SGM580 &INNBR) |
| Subroutines | GETNO (next discount code = max+1 or 1), INITS2 |
| Files Accessed | SGM570FM, MENUCTL, SCHUSR, EDUUSR, HRDUSR, SGMDSHL1 (RSGMDSH), SGMDSH, SGMDSD (all PF definitions not staged) |
| External Calls | DATE10, SGM572, SGM571, SGM574CL, DAT507, DEV500, TBLF03, TBLF04 |
| User-group model | CHAIN EDUUSR by INNUMB sets *IN68 (EDU); CHAIN HRDUSR sets *IN67 (HRD); both sets *IN66 |

**DDS display file (SGM570FM):** 135 lines; SCRN1 (discount code select/search) + SCRN2 (master
record maintenance); DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT, REF(*LIBL/TBLBYR);
KEEP and BLINK.

### 2.5 SGM571CL / SGM571 -- Discount Details Maintenance

**CL controller (SGM571CL)**

| Attribute | Value |
|---|---|
| Program Type | OPM CL program (PGM/ENDPGM), 29 lines |
| Purpose | RTVUSRPRF, SGM580 auth (PRGNM 'SGM571'), then CALL SGM571 PARM(&INNBR &DSCCDE) with &DSCCDE = 0; &CLNUM (DEC 8) declared but unused; stale comment "Opening Hours Details Maintenance" present (copy/paste remnant) |

**Main RPG (SGM571)**

| Attribute | Value |
|---|---|
| Program Type | OPM RPG, fixed-format, externally described, cycle-driven (TAG/GOTO), 412 lines |
| Purpose | Maintain discount detail records (SGMDSD: level from, level to, discount rate) per discount code |
| Entry Parameters | INNUMA (50, User #), INNUMB (20, Disc Code) |
| Subroutines | INITS2 |
| Files Accessed | SGM571FM, MENUCTL, HRDUSR, EDUUSR, SGMDSH (read-only), SGMDSD (all PF definitions not staged) |
| External Calls | DATE10, SGM572, SGM573, SGM574CL, TBLF04, DEV500 (no TBLF03, no DAT507) |
| Key | KLIST KEYS1 = (WDSCDE, WDSLVF) for all SGMDSD CHAIN/SETLL/SETGT |

**DDS display file (SGM571FM):** 130 lines; SCRN1 (discount code / level from select and search) +
SCRN2 (detail record maintenance); same file-level keyword set as SGM570FM.

### 2.6 SGM607CL / SGM607 -- School Operation Hours Maintenance

**CL controller (SGM607CL)**

| Attribute | Value |
|---|---|
| Program Type | CL PGM (wrapper), 11 lines |
| Purpose | PGM shell; declares &STR (DEC 3, VALUE 0) and &STRD (DEC 8, VALUE 0), calls SGM607 PARM(&STR &STRD) |
| Auth Check | NONE (no SGM580/GETUSR call in CL) -- security gap, see Section 17.6 |

**Main RPG (SGM607)**

| Attribute | Value |
|---|---|
| Program Type | OPM RPG/400 interactive (SDS), 431 lines |
| Purpose | Maintain school operation hour records (SGMOPN): search, create, update, delete, print |
| Entry Parameters | WTRNUM 30 (Sch #, from &STR); WTREDT 80 (Start Date YMD, from &STRD) |
| Subroutines | PRINT (BEGSR); mainline driven by TAGs (START, SCR01, SCR02, GETREC, RETRY, END) |
| Files Accessed | SGM607FM, MENUCTL, MENUPRF, TBLSTR, SGMCLH, SGMOPH, SGMOPN |
| External Calls | DATE10 (x2), DAT507, SGM612, SGM525, DAT506, DEV500, SGM547, SGM549, SBMPGM |

**DDS display file (SGM607FM, member SGM607FMCF):** 140 lines; SCRN1 (search/entry) + SCRN2
(detail/maintenance); WORKSTN with PRINT keyword, REF(*LIBL/TBLBYR), CHGINPDFT(CS), MSGLOC(24).

---

## 3. Functional Specification

### 3.1 SGM534 -- Opening Hour Code Maintenance

| Function | Trigger | Inputs | Processing (summary) | Files | Calls | Errors |
|---|---|---|---|---|---|---|
| CL AUTH | Program start | 400 user profile | RTVUSRPRF; SGM580 ('SCH', MINLVL 1, 'SGM534'); if &CANCOD *NE 'OK' ENDPGM; else CALL SGM534 PARM(&INNBR) | None | SGM580, SGM534 | None in CLP |
| INIT | After PLIST entry | INNUMB | CHAIN MENUCTL key 1 (99 not handled); CALL DATE10 -> SCDATE; TIME -> TTIME | MENUCTL | DATE10 | None |
| SCRN1 DISPLAY | GOTO START | WOPCOD | EXFMT SCRN1; MOVEA'0' *IN,21; MOVEL*BLANKS ERROR | SGM534FM | None | None |
| CMD 01 (KA) EXIT | Cmd 01 on SCRN1 | None | GOTO END (SETON LR) | None | None | None |
| CMD 03 (KC) SEARCH | Cmd 03 on SCRN1 | INCODE | Blank INCODE; CALL SGM547 (subfile search of SGMOPH); blank result -> START; else WOPCOD = INCODE, GOTO SCR01 | SGMOPH (in SGM547) | SGM547 | None |
| CMD 04 (KD) MTD DETAILS | Cmd 04 on SCRN1 | WOPCOD | Blank -> ERR,1/*IN21; CHAIN SGMOPH 99 -> ERR,3/*IN21; else CALL SGM535 PARM WOPCOD OUTCD1 (second parameter not consumed by SGM535's one-parameter PLIST); GOTO START | SGMOPH | SGM535 | ERR,1; ERR,3 |
| CMD 05 (KE) PRINT | Cmd 05 on SCRN1 | None | EXSR PRINT: CALL SBMPGM PARM 'SGM536' PGNAME 10; GOTO START | None | SBMPGM -> SGM536 | None |
| ROLL UP (88) / ROLL DOWN (89) | Roll keys on SCRN1 | WOPCOD | SETOF 55; READ/READP SGMOPH; at file end wrap to first/last record (SETLL blank / SETGT *HIVAL); WOPCOD = SOPCOD; GOTO START | SGMOPH | None | None |
| ACCEPT (KG) LOAD | Cmd 07 on SCRN1 | WOPCOD | Blank -> ERR,1/*IN21; SCR01: EXSR INITS2; SETON 51; CHAIN SGMOPH (99); if found load description, DAT507 YMD->DMY for VOHUDT, CHAIN SCHUSR by SOHUID (96) -> WOHUIT = SCHNAM; SETOF 51 (record stays locked) | SGMOPH, SCHUSR | DAT507 | ERR,1 |
| CMD 01 (KA) RETURN | Cmd 01 on SCRN2 | None | If N51N99 (existing chained): UNLCK SGMOPH; GOTO START | SGMOPH | None | None |
| CMD 24 (KY) DELETE | Cmd 24 on SCRN2 | WOPCOD | DISABLED block (lines 157-167, marker 03125) would check SGMOPN and raise ERR,4 -- NOT active. Active: CHAIN SGMOPH (99); if found DELET; SETLL SGMOPD by WOPCOD; READE/DELET RSGMOPD loop while *IN95 (cascade delete of all details); GOTO START | SGMOPH, SGMOPD | None | ERR,4 unreachable |
| ACCEPT (KG) SAVE | Cmd 07 on SCRN2 | WOPCOD, WOPDSC | Blank description -> ERR,2/*IN22; move fields; DAT507 SCDATE DMY->YMD -> OTDATE; stamp SOHUDT/SOHUTI/SOHUID = INNUMB; existing (N51N99) -> UPDATR; new (51) -> also stamp SOHCDT/SOHCTI/SOHCID; WRITER; GOTO START | SGMOPH | DAT507 | ERR,2 |
| INITS2 | From SCR01 | None | Blank WOPDSC; zero SOHCDT/SOHCTI/SOHCID/SOHUDT/SOHUTI/SOHUID | -- | None | -- |

### 3.2 SGM535 -- Opening Hour Information (Detail Maintenance)

| Function | Trigger | Inputs | Processing (summary) | Files | Calls | Errors |
|---|---|---|---|---|---|---|
| CL CALL | Program start | &OPCOD (' ') | CALL SGM535 PARM(&OPCOD); no auth | None | SGM535 | None |
| INIT | After PLIST entry | INCDEA | KLIST KEYDTL = WOPCOD+WOPDAY+WOPSTI; OPEN/CHAIN(1)/CLOSE MENUCTL; DATE10 -> SCDATE; TIME; WOPCOD = INCDEA; if not blank CHAIN SGMOPH -> WOPDSC; blank ZOPDAY/WOPDAY, zero WOPSTI | MENUCTL, SGMOPH | DATE10 | None |
| CMD 02 (KB) SEARCH CODE | Cmd 02 on SCRN1 | OUTCD1 | CALL SGM547; blank -> SCR01; else WOPCOD = OUTCD1, CHAIN SGMOPH for description | SGMOPH | SGM547 | None |
| CMD 03 (KC) SEARCH DETAIL | Cmd 03 on SCRN1 | WOPCOD, OUTCD1-4 | CALL SGM548 PARM OUTCD1(3) OUTCD2(1) OUTNM3(40) OUTCD4(1) (OUTCD4 blank -- read NOT limited to the single code); blank -> SCR01; else load WOPCOD/WOPDAY/ZOPDAY/WOPSTI; GOTO GETREC | SGMOPH, SGMOPD (via GETREC) | SGM548 | None |
| CMD 05 (KE) PRINT | Cmd 05 on SCRN1 | None | EXSR PRINT: CALL SBMPGM PARM 'SGM536  ' PGNAME 10 | None | SBMPGM -> SGM536 | None |
| ROLL UP (88) / DOWN (89) | Roll keys on SCRN1 | KEYDTL | SETOF 55; READ/READP SGMOPD; wrap at file ends via SETLL blank key / SETGT *HIVAL key; load key fields | SGMOPD | None | None |
| ACCEPT (KG) VALIDATE | Cmd 07 on SCRN1 | WOPCOD, WOPDAY, WOPSTI | Code blank -> ERR,1; CHAIN SGMOPH 96 -> ERR,2; day blank -> ERR,3; day '?' -> TBLF03 (SZDAYC first valid; fallback ZOPDAY); TBLF04 SZDAYC TBLYN<>'Y' -> ERR,4; WOPDAT = TBLDSC; start time zero -> ERR,5; <0800 or >2100 -> ERR,6 | SGMOPH | TBLF03, TBLF04 | ERR,1-6 |
| GETREC | After validation / Cmd 03 | KEYDTL | SETON 51; EXSR INITS2; RETRY: CHAIN SGMOPD KEYDTL (9998); 98 -> LOCK PROMPT; found -> load day description (TBLF04), end time, type + description (TBLF04), SETOF 51; not found -> WRITER placeholder (zero end time, blank type), CHAIN to lock | SGMOPD, SGMOPH | TBLF04, DEV500 (if 98) | ERR,12 (lock) |
| LOCK PROMPT | CHAIN 98 | PGMNAM/FILNAM/CMD01/WRNMSG | PGMNAM='SGM535', FILNAM='SGMOPD', CMD01='Y', WRNMSG=ERR,12; CALL DEV500; CMDKEY='1' -> SCR01, else RETRY | None | DEV500 -> DEV504CL | ERR,12 on DEV500 screen |
| CMD 01 (KA) RETURN | Cmd 01 on SCRN2 | KEYDTL | If 51 (new): CHAIN + DELET placeholder, blank screen fields; UNLCK SGMOPD; GOTO SCR01 | SGMOPD | None | None |
| CMD 24 (KY) DELETE | Cmd 24 on SCRN2 (CF24 under N51 only) | KEYDTL | CHAIN SGMOPD; if found DELET; GOTO SCR01 | SGMOPD | None | None |
| ACCEPT (KG) SAVE | Cmd 07 on SCRN2 | WOPETI, WOPTYP | End time zero -> ERR,7; <0800 or >2200 -> ERR,8; < start -> ERR,9; type blank -> ERR,10; type '?' -> TBLF03 SOPTYP; TBLF04 SOPTYP TBLYN<>'Y' -> ERR,11; else re-CHAIN (99) and if found UPDATR SGMOPD; GOTO SCR01 | SGMOPD | TBLF03, TBLF04 | ERR,7-11 |

### 3.3 KSC502 -- Upload KIOSK Schedule (batch, non-interactive)

| Function | Trigger | Processing (summary) | Files | Calls | Errors |
|---|---|---|---|---|---|
| Main / initialization | Program start | CHAIN MENUCTL key 1 (99 not acted on); CHAIN MENUPRF by USERID (missing -> INUSR# from MENUSR, else 0); DAT508 -> SCDATE (DDMMYYYY from INVDAT/NEXTDATE), DAT507 -> SYSDAT (YYYYMMDD); DATGET/DATCHG/DAT512 -> CURDTE (computed, unused); OPTIONS 7503 -> VCODE, GETGST -> GSTRAT; OPTIONS 8202 -> XKDRGA, XKDRGS = fee*GSTRAT/100; OPTIONS 8252 -> WDEPC; OPTIONS 9396 -> VDCODE, GETGST -> DGSTRA; TIME -> TTIME; DELETE ALL KSCKSH (SETLL *LOVAL + DOW/DELETR/READ); DELETE ALL KSCKSD | MENUCTL, MENUPRF, OPTIONS, INVDAT (via DAT508), KSCKSH, KSCKSD | DAT508, DAT507, DATGET, DATCHG, DAT512, GETGST | None in staged source |
| UPDCLD (EXSR, lines 273-353) | After files cleared | Scan KSCKLDL2 (active only): class not found (67) -> WCLSTS='I'; WSTRYM = SCLASD/100; if SCLLST > 0 and >= WSTRYM keep, else LOOP: CALL SPM576; while XCLLST < WSTRYM re-call (infinite-loop risk E-004); balance WBALC = KSCALC - KSCRGC; if (KSCRVD <= SYSDAT) OR (KSCBLC <= 0) OR (WBALC <= 0) OR (WCLLST < WSTRYM) OR (WCLSTS <> 'A'): force KSCRVD = SYSDAT if future, KSCBLC = 0, stamp audit, KSCSTS = 'I', UPDATR; if XSCBLC > 0 release reserved count from SGMCLS.SCLRES, UPDATR | KSCKLDL2 (U), SGMCLS (R/U), SGMFTM (in SPM576) | SPM576 | None |
| GETFEE (EXSR, lines 357-414) | Main loop, per detail row | KEYFEE = course unit + store + peak; SETLL/READE SGMCUF; SCFEDT = 0 treated as 99999999; if SCFSDT <= KSCDTE <= SCFEDT: FEEAMT = SCFTUT+SCFFAC+SCFMSC+SCFASF; else retry with store = 0 (all-store row); GAMT = FEEAMT * GSTRAT/100; KSDCSA = FEEAMT * WMTH; KSDCGS = GAMT * WMTH | SGMCUF (R) | None | None (no fee found -> 0) |
| CRTCSH (EXSR, lines 418-432) | Group close (next group starts; once after loop) | KSHTRN/KSHCSN = store/course; CHAIN SGMCCTL1 -> KSHCDS = SGCDSC (if found; else not reset in staged code); KSHBDF/KSHBDT = accumulated group min/max; stamp KSHCCD/KSHCCH/KSHCCM; WRITERKSCKSH (unforced); reset accumulators | SGMCCTL1 (R), KSCKSH (W) | None | None |
| CMPBFD (EXSR, lines 438-550) | Main loop, per record | CHAIN SGMCLS -> XYLASD = SCLASD; CHAIN SGMCCA by KSCCRU (95 skip); if SGAAFR<>0 AND SGAATO<>0 AND SGAATO>=SGAAFR: SGAATO>=13 -> KSCBDF=0 (change 291124); else KSCBDF = class start minus SGAATO*12 months (cap 999, day 01) via DATE06/DATCHG/DAT512; KSCBDT = class start minus SGAAFR*12 months (cap test uses WMTH not WMTH4 -- probable typo) | SGMCLS (R), SGMCCA (R) | DATCHG, DATE06, DAT512 | None |
| Main upload loop | After UPDCLD | Reset group trackers; SETLL KSCKLDL2 *LOVAL; READ in DOW; process only when KSCSTD <= SYSDAT AND KSCRVD > SYSDAT AND KSCSTS = 'A' (change 280324; IF/ENDIF caveat E-005); CHAIN SGMCCTL1 (91 skip), CHAIN SGMFTM (92 skip), WMTH = SFTMNU; group tracking via XKCSTR/XKCCSN -> CRTCSH at group change; CMPBFD; build KSCKSD row (KSDTRN..KSDGRT, KSDBLC = KSCALC-KSCRGC, KSDRSC = 0); GETFEE; KSDTYP/KSDCTY labels from DSC table (DSC,1/2 by KSCPYP; DSC,3/4 by KSCCTY 'I'/'G'); KSDRGA/KSDRGS from OPTIONS 8202 + GSTRAT; SPM744 (WDEPC, zeros) -> KSDDPA, KSDDGS = deposit*DGSTRA/100; stamp birth dates + audit; WRITERKSCKSD (unforced); after loop CRTCSH for last group | KSCKLDL2/KSCKLD (R/U), SGMCCTL1, SGMFTM, SGMCUF, SGMCLS, KSCKSH, KSCKSD | SPM744, SPM576 (via UPDCLD), DATE06/DATCHG/DAT512 (via CMPBFD) | None |

### 3.4 SGM570 -- Discount Master Maintenance

| Function | Trigger | Processing (summary) | Files | Calls | Errors |
|---|---|---|---|---|---|
| F-01 CL Authorisation | Program invocation | RTVUSRPRF; SGM580 ('SCH', MINLVL 1, 'SGM570'); <> 'OK' -> END; CALL SGM570 PARM(&INNBR) | None | SGM580, SGM570 | None in CL |
| F-02 Initialisation | *ENTRY | SETOF 51; MOVEA '000' *IN,66; CHAIN EDUUSR by INNUMB (N97 -> SETON 68); CHAIN HRDUSR (N97 -> SETON 67); both -> SETON 66; OPEN/CHAIN(1)/CLOSE MENUCTL (99 not tested); DATE10 -> SCDATE; TIME -> TTIME | EDUUSR, HRDUSR, MENUCTL | DATE10 | None |
| F-03 Cmd 01 SCRN1 | Cmd 01 | GOTO END | -- | -- | -- |
| F-04 Cmd 02 Search | Cmd 02 | XDSCDE = 0; ZUSRTY blank/'H'(*IN67)/'E'(*IN68)/'A'(*IN66); CALL SGM572 PARM(XDSCDE 20, ZUSRTY 1); 0 -> SCR01; else WDSCDE = XDSCDE, SETOF 51, GOTO GETREC | -- (SGMDSH in SGM572) | SGM572 | None |
| F-05 Cmd 04 Mtd Details | Cmd 04 | WDSCDE = 0 -> ERR,1; CHAIN SGMDSH 99 -> ERR,2; SDSUSR='E' and *IN68 off -> ERR,13; SDSUSR='H' and *IN67 off -> ERR,13; else XUSR=0, XDSCDE=WDSCDE, CALL SGM571 PARM(INNUMB 50, XDSCDE); GOTO SCR01 | SGMDSH | SGM571 | ERR,1/2/13 |
| F-06 Cmd 05 Print | Cmd 05 | CALL SGM574CL; GOTO SCR01 | None | SGM574CL | None |
| F-07 Cmd 09 Add rec | Cmd 09 | EXSR GETNO (XDSCDE = *HIVAL; SETGT; READP; N55 -> WDSCDE = SDSCDE+1; 55 -> WDSCDE = 1; SETON 51); GOTO GETREC | SGMDSH | -- | None |
| F-08 Roll 88/89 | Roll keys | SETOF 55; READ/READP SGMDSH; wrap at ends (SETLL 0 / SETGT *HIVAL); WDSCDE = SDSCDE | SGMDSH | -- | None |
| F-09 Cmd 07 gate | Cmd 07 on SCRN1 | Blank description; WDSCDE = 0 -> ERR,1; CHAIN SGMDSH: found -> group checks (ERR,13), SETOF 51, WDSDSC = SDSDSC; not found -> ERR,2; NKG -> SCR01; else GETREC | SGMDSH | -- | ERR,1/2/13 |
| F-10 GETREC | From Cmd 02/07/09 | EXSR INITS2; RETRY: CHAIN SGMDSH (99/98); 98 -> DEV500 (PGM 'SGM570', file SGMDSH, WRNMSG ERR,10; CMDKEY '1' -> SCR01 else RETRY); 99 and 51 -> build header (SDSCDE, DAT507 DMY->YMD SDSCDT, SDSCTI, SDSCID = INNUMB), WRITER, CHAIN to lock; found -> load display fields, TBLF04 descriptions for SDSSTY/SDSUSR (if TBLYN ne 'N'), DAT507 YMD->DMY, CHAIN SCHUSR by SDSUID -> WDSUIT = SCHNAM | SGMDSH, SCHUSR | TBLF04, DAT507, DEV500 | ERR,10 (DEV500) |
| F-11 SCR02 Cmd 01 | Cmd 01 on SCRN2 | If 51: CHAIN SGMDSH; if found DELET (rollback of new header); WDSCDE = 0; UNLCK; GOTO SCR01 | SGMDSH | -- | None |
| F-12 SCR02 Cmd 24 | Cmd 24 (N51 off only) | CHAIN SGMDSH; if found DELET; SETLL SGMDSD by WDSCDE; READE (95) DOW while *IN95 = 0: DELET RSGMDSD; GOTO SCR01 (cascade delete) | SGMDSH, SGMDSD | -- | None |
| F-13 SCR02 validation | Cmd 07 on SCRN2 | Description blank -> ERR,3; short name blank -> ERR,4; CHAIN SGMDSHL1 by WDSHRT found and SDSCDE ne WDSCDE -> ERR,5; student type blank -> ERR,6; '?' -> TBLF03 SDSSTY (fallback ZDSSTY); TBLF04 SDSSTY TBLYN ne 'Y' -> ERR,7; user group blank -> ERR,8; '?' -> TBLF03 SDSUSR; 'E' and *IN68 off -> ERR,11; 'H' and *IN67 off -> ERR,12; TBLF04 SDSUSR TBLYN ne 'Y' -> ERR,9 | SGMDSHL1, tables | TBLF03, TBLF04 | ERR,3-9/11/12 |
| F-14 Cmd 07 Update | After validations | TIME -> TTIME; re-CHAIN SGMDSH; if found copy fields; DAT507 SCDATE DMY->YMD -> SDSUDT; SDSUTI = TTIME; SDSUID = INNUMB; UPDAT RSGMDSH | SGMDSH, SGMDSHL1 (RSGMDSH) | DAT507 | None |
| F-15 Add-mode continuation | Cmd 07 with *IN51 on | XUSR = 0; XDSCDE = 0; CALL SGM571 PARM(INNUMB, WDSCDE); CHAIN SGMDSD by WDSCDE (58 = no detail); if 58: CHAIN SGMDSH (59); if found DELET RSGMDSH ("For Add, if detail not created, then delete header rec"); EXSR GETNO; GOTO GETREC | SGMDSD, SGMDSH | SGM571 | None |

### 3.5 SGM571 -- Discount Details Maintenance

| Function | Trigger | Processing (summary) | Files | Calls | Errors |
|---|---|---|---|---|---|
| F-01 CL Authorisation | Invocation | RTVUSRPRF; SGM580 ('SCH', MINLVL 1, 'SGM571'); <> 'OK' -> END; CALL SGM571 PARM(&INNBR &DSCCDE=0) | None | SGM580, SGM571 | None in CL |
| F-02 Initialisation | *ENTRY | MOVEA '000' *IN,66; EDUUSR/HRDUSR chains -> *IN68/*IN67/*IN66; MENUCTL chain (99 untested); KLIST KEYS1 = (WDSCDE, WDSLVF); DATE10 -> SCDATE; TIME; WDSCDE = INNUMB; if <> 0 CHAIN SGMDSH -> WDSDSC; WDSLVF = 0 | EDUUSR, HRDUSR, MENUCTL, SGMDSH | DATE10 | None |
| F-03 Cmd 01 | Cmd 01 on SCRN1 | GOTO END | -- | -- | -- |
| F-04 Cmd 02 Code search | Cmd 02 | ZUSRTY H/E/A logic; CALL SGM572; cancelled -> SCR01; else WDSCDE = XDSCDE; stay on SCR01 (no automatic GETREC) | -- | SGM572 | None |
| F-05 Cmd 03 Details search | Cmd 03 | XDSCDE = WDSCDE; XDSLVF = 0; OUTCD1 blank; CALL SGM573 PARM(XDSCDE 20, XDSLVF 20, OUTCD1 1); cancelled -> SCR01; else WDSCDE/WDSLVF = result; CHAIN SGMDSH (97) load header + TBLF04 descriptions; GOTO GETREC | SGMDSH | SGM573, TBLF04 | None |
| F-06 Cmd 05 Print | Cmd 05 | CALL SGM574CL; GOTO SCR01 | None | SGM574CL | None |
| F-07 Roll 88/89 | Roll keys | SETOF 55; READ/READP SGMDSD (KEYS1 order); wrap at ends (SETLL 0,0 / SETGT *HIVAL); WDSCDE/WDSLVF = SDSCDE/SDSLVF | SGMDSD | -- | None |
| F-08 Cmd 07 code gate | Cmd 07 on SCRN1 | WDSCDE = 0 -> ERR,1; CHAIN SGMDSH (97): found -> load header fields + descriptions; not found -> ERR,2; NKG -> SCR01 | SGMDSH | TBLF04 | ERR,1/2 |
| F-09 Level From validation | Cmd 07 | WDSLVF = 0 -> NO error (validation commented out by change 090910 "Allow from level is 0"; ERR,3 unreachable); else KEYS1 CHAIN SGMDSD: found -> SETOF 51 (existing); *IN51 remains on for new | SGMDSD | -- | ERR,3 unreachable |
| F-10 New-record overlap | Cmd 07, *IN51 on | SETLL SGMDSD by WDSCDE; READE (56) DOW while *IN56 = 0: if WDSLVF >= SDSLVF and WDSLVF <= SDSLVT -> ERR,9 + *IN22 + SCR01 | SGMDSD | -- | ERR,9 |
| F-11 GETREC | From Cmd 03/07 | EXSR INITS2 (zero LVT/RAT); RETRY: KEYS1 CHAIN SGMDSD (99/98); 98 -> DEV500 ('SGM571'/'SGMDSD', WRNMSG ERR,4; '1' -> SCR01 else RETRY); found -> SETOF 51, WDSLVT/WDSRAT from overlap-scan values; not found and 51 -> SDSCDE/SDSLVF, WRITER, CHAIN to lock | SGMDSD | DEV500 | ERR,4 (DEV500) |
| F-12 SCR02 Cmd 01 | Cmd 01 on SCRN2 | If 51: KEYS1 CHAIN; if found DELET (rollback); WDSCDE = 0; WDSLVF = 0; UNLCK; GOTO SCR01 | SGMDSD | -- | None |
| F-13 SCR02 Cmd 24 | Cmd 24 (N51 off) | KEYS1 CHAIN SGMDSD; if found DELET; GOTO SCR01 | SGMDSD | -- | None |
| F-14 Level To validation | Cmd 07 on SCRN2 | WDSLVT = 0 -> ERR,5; WDSLVT < WDSLVF -> ERR,6; else SETLL/READE overlap scan excluding own record (WDSLVF <> SDSLVF): WDSLVT inside another range -> ERR,10 | SGMDSD | -- | ERR,5/6/10 |
| F-15 Rate validation | Cmd 07 on SCRN2 | WDSRAT = 0 -> ERR,7; WDSRAT <= 0 or > 100 -> ERR,8 | -- | -- | ERR,7/8 |
| F-16 Cmd 07 Update | After validations | RETRY1: KEYS1 CHAIN SGMDSD (99 98); 98 -> DEV500 (cancel -> SCR02, else RETRY1); found -> SDSLVT/SDSRAT, UPDAT RSGMDSD; not found -> ERR,11 + SCR01 (concurrent delete) | SGMDSD | DEV500 | ERR,4/11 |
| F-17 Add-mode continuation | Cmd 07 with *IN51 on | WDSLVF = 0; GOTO SCR01 ("For ADD, repeat prompt for additional rec until return to SCR01") | -- | -- | None |

### 3.6 SGM607 -- School Operation Hours Maintenance

| Function | Trigger | Processing (summary) | Files | Calls | Errors |
|---|---|---|---|---|---|
| INIT | Program start | Build KEYDTL (WTRNUM, WTREDT); DATE10 -> SCDATE; DAT507 -> WSYSD (YMD); CHAIN MENUCTL '1' -> CTLCTR/CTLSCR; CHAIN MENUPRF by USERID -> INUSR# = MENUSR else 0; DATE10 again; TIME -> TTIME; CHAIN TBLSTR by WTRNUM -> WTRNAM; if WTREDT<>0: convert to VTREDT (DMY), CHAIN SGMOPN; found -> GETREC, else START | MENUCTL, MENUPRF, TBLSTR, SGMOPN | DATE10, DAT507 | None |
| SCRN1 | START/SCR01 | EXFMT; reset *IN21-23; clear ERROR; Cmd01 -> END; Cmd02 -> SGM612 search (returns Sch#/StartDt; OUTNM1 = 0 -> redisplay; else load + CHAIN SGMOPN, found -> GETREC); Cmd05 -> EXSR PRINT; roll 88/89 over SGMOPN; validate school code (WTRNUM = 0 -> ERR,1; TBLSTR miss -> ERR,2; else WTRNAM = STRNAM); validate start date (VTREDT = 0 -> ERR,3; SGM525 ERRFDT='Y' -> ERR,4; DAT506 ERRFDT='Y' -> *IN22, ERROR set by DAT506); convert VTREDT DMY -> WTREDT YMD; NKG -> SCR01 | SGMOPN, TBLSTR | SGM612, SGM525, DAT506, DAT507, SBMPGM (via PRINT) | ERR,1-4 |
| GETREC | After valid Sch#/Start Date on Cmd 07 | SETON 51 (new mode); clear end date/op codes/audit; RETRY: CHAIN SGMOPN by KEYDTL (99/98); 98 -> DEV500 ('SGM607'/'SGMOPN', WRNMSG ERR,9; '1' -> SCR01 else retry); found -> CHAIN SGMCLH by SCLCOD -> WCLDSC, CHAIN SGMOPH by SOPCOD -> WOPDSC, convert STREDT/STRNDT/SOPUDT YMD->DMY, set WOPCOD/WCLCOD/WOPUTI/WOPUID, SETOF 51; not found and 51 -> STRNUM/STREDT, SOPCDT = WSYSD, SOPCTI = TTIME, SOPCID = INUSR#, WRITE SGMOPN, CHAIN to lock | SGMOPN, SGMCLH, SGMOPH | DEV500, DAT507 | ERR,9 (lock) |
| SCRN2 | SCR02 | EXFMT; reset *IN24-25; Cmd01: if 51 CHAIN+DELET SGMOPN (rollback); UNLCK -> SCR01; Cmd02: SGM547 search -> WOPCOD, CHAIN SGMOPH -> WOPDSC; Cmd03: SGM549 search -> WCLCOD, CHAIN SGMCLH -> WCLDSC; Cmd24: CHAIN + DELET -> SCR01; validate opening code (blank then SGMOPH miss -> ERR,5); closing code (zero then SGMCLH miss -> ERR,6); end date (SGM525 -> ERR,7; DAT506 -> *IN25; WTRNDT < WTREDT -> ERR,8; VTRNDT = 0 -> WTRNDT = 0, end date optional); NKG -> SCR02 | SGMOPN, SGMOPH, SGMCLH | SGM547, SGM549, SGM525, DAT506, DAT507 | ERR,5-8 |
| UPDATE | SCR02 Cmd 07 after validations | Re-CHAIN SGMOPN by KEYDTL; if found: SOPCOD/SCLCOD/STRNDT = WOPCOD/WCLCOD/WTRNDT; SOPUDT = WSYSD, SOPUTI = TTIME, SOPUID = INUSR#; UPDATR; GOTO START | SGMOPN | -- | None |
| PRINT (BEGSR) | Cmd 05 on SCRN1 | CALL SBMPGM with PGNAME='SGM613CL' | None | SBMPGM -> SGM613CL (placeholder stub) | None |

---

## 4. Logical Application Structure

All six programs follow the same three-layer OPM structure:

| Layer | Components | Role |
|---|---|---|
| CL controller | SGM534CL, SGM535CL, KSC502CL, SGM570CL, SGM571CL, SGM607CL | Entry point; (except SGM535CL, KSC502CL, SGM607CL) SGM580 authorisation and resolution of the school user number; parameter passing; OVRDBF (KSC502CL only) |
| OPM RPG main program | SGM534, SGM535, KSC502, SGM570, SGM571, SGM607 | Interactive maintenance loops (TAG/GOTO cycle) or batch upload; database file maintenance; error message tables (ERR,n) for interactive programs |
| DDS presentation | SGM534FM, SGM535FM, SGM570FM, SGM571FM, SGM607FM | Two-format screens (SCRN1 entry/search, SCRN2 maintain); KSC502 has none (batch) |

Shared utility layer (called by the mains):

| Utility | Called by | Role | Staged |
|---|---|---|---|
| SGM580 | SGM534CL, SGM570CL, SGM571CL | School-user authority check (MENUPRF -> SCHUSR -> SCHUAL/SCHPAL); returns user number + CANCOD | Yes |
| DATE10 / DAT507 / DAT505 / DAT508 | All interactive mains; KSC502 + SPM576/SPM744 | System date with century; DMY/YMD conversion | Yes (DAT505-DAT508 real; DATGET/DATCHG/DAT512 placeholders) |
| DEV500 (+ DEV504CL) | SGM535, SGM570, SGM571, SGM607 | Record-lock (98) audit prompt; lock-holder finder via DEV504CL | DEV500 yes; DEV504CL not staged |
| TBLF03 / TBLF04 | SGM535, SGM570, SGM571 (and report/search programs) | Code-table first-valid-code ('?') and validate/describe (TBLYN) | Not staged |
| SGM572 / SGM573 | SGM570, SGM571 | Discount master / details search subfiles (group-filtered) | Yes |
| SGM547 / SGM548 / SGM549 / SGM612 / SGM525 / DAT506 | SGM534/535/607 | Search screens, calendar date check, year-range validation | Yes |
| SBMPGM -> SGM536 / SGM613CL / SGM574CL | SGM534, SGM535 (Cmd 05); SGM607 (Cmd 05); SGM570/571 (Cmd 05 via SGM574CL) | Batch print submission | SBMPGM not staged; SGM536 yes; SGM613CL placeholder; SGM574CL not staged |
| SPM576 / SPM744 / GETGST | KSC502 | Billing month computation; charge fee lookup; GST rate lookup | SPM576/SPM744 yes; GETGST not staged |

---

## 5. Process Flow

Narrative flows per program, condensed from the source analyses, with inline mermaid placeholders
(diagram status: PLACEHOLDER -- not rendered; see Section 21).

### 5.1 SGM534 -- Opening Hour Code Maintenance

1. User invokes SGM534CL. The CLP retrieves the 400 user ID (RTVUSRPRF) and calls SGM580 ('SCH',
   MINLVL 1, 'SGM534'). SGM580 maps the 400 user to a school user (MENUPRF), verifies the school
   user (SCHUSR), user access level (SCHUAL) and program access level (SCHPAL), returns the school
   user number in &INNBR and 'OK'/'NO' in &CANCOD. Not 'OK' -> CLP ends.
2. SGM534 chains MENUCTL key 1 (CTLCTR/CTLSCR), gets DATE10 (SCDATE) and TIME (TTIME).
3. Main loop: SCRN1 with code entry and commands (Cmd 01 Return, Cmd 03 Search, Cmd 04 Mtd
   Details, Cmd 05 Print File, Cmd 07 Accept, roll keys).
4. Cmd 03 opens SGM547 (SGMOPH subfile); a selected code loads WOPCOD and proceeds to the SCR01
   load step. Cmd 04 validates the code exists in SGMOPH, then calls SGM535 with the code.
5. Cmd 07 on SCRN1: INITS2; assume new (*IN51 ON); CHAIN SGMOPH; if found load description,
   updated-by name (SCHUSR) and updated date/time (DAT507 YMD->DMY); *IN51 OFF; record stays
   locked. SCRN2 displayed.
6. SCRN2: Cmd 01 UNLCKs and returns. Cmd 24 deletes the header plus every SGMOPD detail for the
   code (SETLL/READE/DELET loop). Cmd 07 validates description, stamps updated date/time/user
   (DAT507 DMY->YMD); UPDATR for existing, plus created stamps and WRITER for new.
7. Cmd 05 submits SGM536 via SBMPGM. Roll keys page WOPCOD through SGMOPH with wrap-around.
   Cmd 01 on SCRN1 ends the program.

```mermaid
flowchart TD
    A[Start SGM534CL] --> B[RTVUSRPRF user id]
    B --> C[CALL SGM580 auth SCH level 1]
    C --> D{CANCOD = OK}
    D -->|no| E[End CL program]
    D -->|yes| F[CALL SGM534 with school user number]
    F --> G[Chain MENUCTL and DATE10 init]
    G --> H[SCRN1 code entry]
    H -->|Cmd 03| I[SGM547 search SGMOPH subfile]
    I --> J[SCR01 load header]
    H -->|Cmd 04| K[SGM535 detail maintenance]
    K --> H
    H -->|Cmd 05| L[SBMPGM submit SGM536 print]
    L --> H
    H -->|Cmd 07| J
    J --> M[SCRN2 description and audit]
    M -->|Cmd 01| N[UNLCK record]
    N --> H
    M -->|Cmd 24| O[Delete header and cascade SGMOPD details]
    O --> H
    M -->|Cmd 07 save| P{Existing record}
    P -->|yes| Q[UPDATR SGMOPH]
    P -->|no| R[WRITER SGMOPH new header]
    Q --> H
    R --> H
    H -->|Cmd 01| S[End program]
```

### 5.2 SGM535 -- Opening Hour Information (Detail Maintenance)

1. SGM535CL calls SGM535 with a blank code (no auth), or SGM534 Cmd 04 calls it with a valid code.
2. INIT: KLIST KEYDTL; MENUCTL chain; DATE10/TIME; load description from SGMOPH if a code was
   passed.
3. SCRN1: code/day/start-time entry. Cmd 02 -> SGM547 code search; Cmd 03 -> SGM548 detail search
   (selection goes straight to GETREC); Cmd 05 -> SBMPGM SGM536; roll keys page SGMOPD.
4. Cmd 07 validates: code exists in SGMOPH; day present and valid active SZDAYC code ('?' resolves
   via TBLF03; validity via TBLF04); start time present, 0800-2100. Failures show ERR,1-6 with
   field flashing/protected.
5. GETREC: assume new (*IN51 ON); CHAIN SGMOPD on the full key. 98 -> DEV500 lock prompt (ERR,12;
   Cmd 01 cancels, else retry). Found -> load descriptions/end time/type, *IN51 OFF. Not found ->
   WRITER a placeholder (zero end time, blank type) and CHAIN to lock it.
6. SCRN2: complete end time and type. Cmd 01 deletes the placeholder if new and unaccepted,
   UNLCKs, returns. Cmd 24 (existing only) deletes the record. Cmd 07 validates end time (present,
   0800-2200, >= start; ERR,7-9) and type (present, valid active SOPTYP; ERR,10-11), then
   re-chains and UPDATRs the record.

```mermaid
flowchart TD
    A[Start SGM535] --> B[Init KLIST KEYDTL and MENUCTL]
    B --> C[SCRN1 code day start time]
    C -->|Cmd 02| D[SGM547 code search]
    D --> C
    C -->|Cmd 03| E[SGM548 detail search]
    E --> F[GETREC load or create]
    C -->|Cmd 05| G[SBMPGM submit SGM536 print]
    G --> C
    C -->|Cmd 07| H{Validate code day start}
    H -->|fail| I[ERR 1 to 6 redisplay SCRN1]
    I --> C
    H -->|pass| F
    F -->|locked 98| J[DEV500 lock prompt ERR 12]
    J -->|cancel| C
    J -->|retry| F
    F --> K[SCRN2 end time and type]
    K -->|Cmd 01 new| L[Delete placeholder and UNLCK]
    L --> C
    K -->|Cmd 24 existing| M[Delete SGMOPD record]
    M --> C
    K -->|Cmd 07| N{Validate end time and type}
    N -->|fail| O[ERR 7 to 11 redisplay SCRN2]
    O --> K
    N -->|pass| P[UPDATR SGMOPD]
    P --> C
```

### 5.3 KSC502 -- Upload KIOSK Schedule (batch)

1. KSC502CL: OVRDBF INVDAT -> NEXTDATE; CALL KSC502. The run date used for all comparisons is the
   NEXTDATE file date (DAT508 -> DAT507 -> SYSDAT YYYYMMDD).
2. Initialization: MENUPRF user lookup (INUSR# audit value); OPTIONS 7503/8202/8252/9396 (GST
   codes and rates via GETGST, registration fee, deposit charge number); DELETE ALL of KSCKSH and
   KSCKSD (truncate-and-rebuild).
3. UPDCLD: scan KSCKLDL2 (active rows only); deactivate (KSCSTS = 'I', KSCBLC = 0, remove date
   forced to run date if future) any schedule whose class is missing/inactive, whose remove date
   has passed, whose balance is exhausted, or whose last billing month precedes the class start
   month (recomputed via SPM576 -- infinite-loop risk as staged); release reserved counts back to
   SGMCLS.
4. Upload loop over KSCKLDL2: gate KSCSTD <= SYSDAT AND KSCRVD > SYSDAT AND KSCSTS = 'A'; skip
   records with missing course control (SGMCCTL1) or fee term (SGMFTM); group by store+course;
   CMPBFD computes birth-date range from the course age range and class start date; GETFEE derives
   fee x payment period and GST; SPM744 derives the deposit; WRITERKSCKSD per row (unforced).
5. CRTCSH writes one KSCKSH header per finished store+course group (group birth-date range = min/
   max of its details), including the last group after the loop. Program ends; kiosk-side
   consumption is outside the staged source.

```mermaid
flowchart TD
    A[Start KSC502CL] --> B[OVRDBF INVDAT to NEXTDATE]
    B --> C[CALL KSC502]
    C --> D[Init dates options GST fees]
    D --> E[Delete all KSCKSH and KSCKSD]
    E --> F[UPDCLD deactivate expired schedules]
    F --> G{Class active and billing current and capacity left}
    G -->|no| H[End schedule status I and release reserved count]
    H --> F
    G -->|yes| I[Upload loop over KSCKLDL2]
    I --> J{Publish date le run date and remove date gt run date and status A}
    J -->|no| K[Skip record]
    K --> I
    J -->|yes| L{Course control and fee term exist}
    L -->|no| K
    L -->|yes| M[CMPBFD birth date range and GETFEE fee and SPM744 deposit]
    M --> N[WRITER KSCKSD detail row]
    N --> I
    I -->|loop end| O[CRTCSH write group headers KSCKSH]
    O --> P[End program]
```

### 5.4 SGM570 -- Discount Master Maintenance

1. SGM570CL: RTVUSRPRF; SGM580 ('SCH', MINLVL 1, 'SGM570'); not 'OK' -> end; CALL SGM570
   PARM(&INNBR).
2. RPG entry: EDUUSR/HRDUSR membership chains set *IN68/*IN67/*IN66; MENUCTL chain; DATE10/TIME.
3. SCRN1: discount code entry; Cmd 02 -> SGM572 search filtered by operator group (H/E/A/blank);
   Cmd 04 -> validate code + group, then CALL SGM571 for details; Cmd 05 -> SGM574CL print;
   Cmd 09 -> GETNO (next code = max+1 or 1, SETON 51) -> GETREC; roll keys page SGMDSH.
4. Cmd 07 gate: code present, exists (CHAIN SGMDSH), group authorisation (ERR,13 if the record's
   'E'/'H' does not match the operator's groups).
5. GETREC: INITS2; CHAIN SGMDSH; 98 -> DEV500 (ERR,10; cancel/retry). New mode: stamp created
   date/time/user (DAT507 DMY->YMD), WRITER the header, CHAIN to lock. Existing: load fields,
   TBLF04 descriptions, SCHUSR name.
6. SCRN2: Cmd 01 rolls back a new header (DELET) and UNLCKs; Cmd 24 (existing only) deletes the
   master and cascades SGMDSD detail deletion. Cmd 07 validates description, unique short name
   (SGMDSHL1), student type and user group (TBLF03 '?' / TBLF04 validity, ERR,11/12 group
   membership), then re-chains and UPDATs via RSGMDSH with audit stamps.
7. Add-mode continuation: after accept, CALL SGM571 for details; if no detail was created (CHAIN
   SGMDSD indicator 58), delete the just-created header; GETNO; loop back to GETREC.

```mermaid
flowchart TD
    A[Start SGM570CL] --> B[SGM580 auth SCH level 1]
    B -->|CANCOD not OK| C[End]
    B -->|OK| D[CALL SGM570 and init user group flags]
    D --> E[SCRN1 discount code entry]
    E -->|Cmd 02| F[SGM572 group filtered search]
    F --> G[GETREC load master]
    E -->|Cmd 04| H{Code exists and group matches}
    H -->|fail| I[ERR 1 2 or 13]
    I --> E
    H -->|pass| J[CALL SGM571 details]
    J --> E
    E -->|Cmd 09| K[GETNO next code and add mode]
    K --> L[GETREC writer new header and lock]
    L --> M[SCRN2 master maintenance]
    E -->|Cmd 07| H
    M -->|Cmd 01 new| N[Rollback delete header and UNLCK]
    N --> E
    M -->|Cmd 24| O[Delete master and cascade SGMDSD]
    O --> E
    M -->|Cmd 07| P{Validate fields and tables}
    P -->|fail| Q[ERR 3 to 9 11 12]
    Q --> M
    P -->|pass| R[UPDAT RSGMDSH with audit]
    R -->|add mode| S[CALL SGM571 and delete header if no detail]
    S --> K
    R -->|change mode| E
```

### 5.5 SGM571 -- Discount Details Maintenance

1. SGM571CL: SGM580 auth ('SGM571'); CALL SGM571 with user number and discount code 0 (or the code
   passed by SGM570).
2. RPG entry: user-group flags; MENUCTL; KLIST KEYS1 = (WDSCDE, WDSLVF); if a code was passed,
   pre-chain SGMDSH for the description.
3. SCRN1: Cmd 02 -> SGM572 (group-filtered code search; stays on SCRN1); Cmd 03 -> SGM573
   (details search; selection loads header then GETREC); Cmd 05 -> SGM574CL; roll keys page
   SGMDSD; Cmd 07 gate validates the code exists in SGMDSH (ERR,1/2).
4. Level From validation: 0 is allowed (validation commented out, change 090910); existing
   (code, level from) clears *IN51; new record runs the overlap scan (ERR,9 if inside an existing
   range).
5. GETREC: CHAIN SGMDSD via KEYS1; 98 -> DEV500 (ERR,4); new mode writes the detail immediately
   (code + level from only) and locks it.
6. SCRN2: Cmd 01 rolls back an unaccepted new record; Cmd 24 (existing only) deletes it. Cmd 07
   validates Level To (entered, >= Level From, non-overlapping with other records: ERR,5/6/10) and
   Rate (entered, > 0 and <= 100: ERR,7/8), then RETRY1 re-chains (DEV500 on 98) and UPDATs via
   RSGMDSD; a vanished record raises ERR,11. Add mode resets Level From to 0 and returns to SCRN1
   for the next detail line.

```mermaid
flowchart TD
    A[Start SGM571CL] --> B[SGM580 auth SCH level 1]
    B -->|CANCOD not OK| C[End]
    B -->|OK| D[CALL SGM571 with code 0 or passed code]
    D --> E[SCRN1 code and level from]
    E -->|Cmd 02| F[SGM572 code search]
    F --> E
    E -->|Cmd 03| G[SGM573 details search]
    G --> H[GETREC load or create detail]
    E -->|Cmd 05| I[SGM574CL print]
    I --> E
    E -->|Cmd 07| J{Code exists in SGMDSH}
    J -->|no| K[ERR 1 or 2]
    K --> E
    J -->|yes| L{Level From overlap scan}
    L -->|overlap| M[ERR 9]
    M --> E
    L -->|ok| H
    H -->|locked 98| N[DEV500 prompt ERR 4]
    N -->|cancel| E
    N -->|retry| H
    H --> O[SCRN2 level to and rate]
    O -->|Cmd 01 new| P[Rollback delete and UNLCK]
    P --> E
    O -->|Cmd 24| Q[Delete detail]
    Q --> E
    O -->|Cmd 07| R{Validate level to and rate}
    R -->|fail| S[ERR 5 6 7 8 10]
    S --> O
    R -->|pass| T[Re-chain and UPDAT RSGMDSD]
    T -->|vanished| U[ERR 11]
    U --> E
    T -->|add mode| V[Reset level from 0]
    V --> E
```

### 5.6 SGM607 -- School Operation Hours Maintenance

1. SGM607CL passes school # 0 and start date 0 to SGM607 (no auth).
2. INIT: KEYDTL; DATE10/DAT507 -> WSYSD; MENUCTL banner; MENUPRF -> INUSR# (0 if missing);
   TBLSTR school name; if a start date was passed, pre-chain SGMOPN and go to GETREC when found.
3. SCRN1: Cmd 02 -> SGM612 (school operation hour search, returns Sch#/StartDt); Cmd 05 -> PRINT
   (SBMPGM SGM613CL); roll keys page SGMOPN; Cmd 07 validates school code (TBLSTR) and start date
   (SGM525 calendar check; DAT506 year range) then goes to GETREC.
4. GETREC: new mode assumed (*IN51 ON); CHAIN SGMOPN; 98 -> DEV500 (ERR,9); found -> load
   descriptions from SGMCLH/SGMOPH and convert dates; not found -> WRITE a new SGMOPN record
   (key + created audit) and CHAIN to lock (create-then-rollback pattern).
5. SCRN2: Cmd 02/Cmd 03 -> SGM547/SGM549 opening/closing hour searches; Cmd 24 deletes; Cmd 01
   rolls back a new unaccepted record and UNLCKs; Cmd 07 validates opening/closing codes (blank/
   zero then header miss: ERR,5/6) and end date (optional; SGM525/DAT506; >= start: ERR,7/8),
   then re-chains and UPDATRs with updated audit stamps.

```mermaid
flowchart TD
    A[Start SGM607CL no auth] --> B[CALL SGM607 with school 0 date 0]
    B --> C[Init dates banner user and school name]
    C --> D[SCRN1 school and start date]
    D -->|Cmd 02| E[SGM612 search]
    E --> F[GETREC load or create]
    D -->|Cmd 05| G[SBMPGM submit SGM613CL print]
    G --> D
    D -->|Cmd 07| H{Validate school and start date}
    H -->|fail| I[ERR 1 to 4]
    I --> D
    H -->|pass| F
    F -->|locked 98| J[DEV500 prompt ERR 9]
    J -->|cancel| D
    J -->|retry| F
    F --> K[SCRN2 codes and end date]
    K -->|Cmd 01 new| L[Rollback delete and UNLCK]
    L --> D
    K -->|Cmd 24| M[Delete SGMOPN]
    M --> D
    K -->|Cmd 07| N{Validate codes and end date}
    N -->|fail| O[ERR 5 to 8]
    O --> K
    N -->|pass| P[Re-chain and UPDATR SGMOPN]
    P --> D
```

---

## 6. Decision Logic

Condensed decision tables per program (full detail in the analyses).

### 6.1 SGM534

| Condition | Action |
|---|---|
| &CANCOD *NE 'OK' after SGM580 (CLP) | End CL program without calling SGM534 |
| KA (Cmd 01, SCRN1) | GOTO END (exit) |
| KC (Cmd 03), INCODE *BLANK after SGM547 | GOTO START (nothing selected) |
| KC (Cmd 03), INCODE not blank | WOPCOD = INCODE; GOTO SCR01 |
| KD (Cmd 04), WOPCOD blank / CHAIN SGMOPH 99 | ERR,1 / ERR,3; *IN21; GOTO START |
| KD (Cmd 04), code found | CALL SGM535 with WOPCOD |
| 88/89 roll with *IN55 | Wrap to first/last record (SETLL blank / SETGT *HIVAL) |
| Cmd 07 SCRN1, WOPCOD blank | ERR,1; *IN21; GOTO START |
| CHAIN SGMOPH SCR01 found | Load description/audit; CHAIN SCHUSR (96) -> WOHUIT; *IN51 OFF |
| KA (SCRN2) and N51N99 | UNLCK SGMOPH; return |
| KY (Cmd 24) and CHAIN found | DELET SGMOPH; cascade DELET all SGMOPD details |
| Cmd 07 SCRN2, WOPDSC blank | ERR,2; *IN22; GOTO SCR02 |
| Save: N51N99 / 51 | UPDATR existing / stamp created fields + WRITER new |

### 6.2 SGM535

| Condition | Action |
|---|---|
| Entry INCDEA not blank | CHAIN SGMOPH; load WOPDSC |
| Cmd 02/03 with blank selection | GOTO SCR01 |
| Cmd 03 with selection | Load key fields; GOTO GETREC |
| Cmd 07: code blank / SGMOPH 96 | ERR,1 / ERR,2; *IN21 |
| Day blank / TBLF04 SZDAYC TBLYN<>'Y' | ERR,3 / ERR,4; *IN22 |
| Day = '?' | TBLF03 SZDAYC first valid; fallback ZOPDAY |
| Start time zero / outside 0800-2100 | ERR,5 / ERR,6; *IN23 |
| CHAIN SGMOPD 98 | DEV500 prompt; CMDKEY '1' -> SCR01, else RETRY |
| CHAIN SGMOPD found / not found | Load + *IN51 OFF / WRITER placeholder + CHAIN to lock |
| Cmd 01 SCRN2 with *IN51 | DELET placeholder; blank fields; UNLCK |
| Cmd 24 with N99 | DELET SGMOPD |
| Cmd 07 SCRN2: end time zero / outside 0800-2200 / < start | ERR,7 / ERR,8 / ERR,9; *IN24 |
| Type blank / TBLF04 SOPTYP TBLYN<>'Y' | ERR,10 / ERR,11; *IN25 |
| Type = '?' | TBLF03 SOPTYP first valid; fallback ZOPTYP |
| Save: CHAIN found / not found | UPDATR / no update (no ELSE branch) |

### 6.3 KSC502

| Condition | Action |
|---|---|
| MENUPRF not found (*IN97) | INUSR# from MENUSR (Z-ADDMENUSR position 50); found -> INUSR# = 0 |
| Main gate: KSCSTD <= SYSDAT AND KSCRVD > SYSDAT AND KSCSTS = 'A' | Process record; any false -> skip |
| CHAIN SGMCCTL1 fails (91) / CHAIN SGMFTM fails (92) | GOTO NXTCLD (skip) |
| Group change (XKCSTR/XKCCSN differs) and not first | EXSR CRTCSH (previous group header), then update tracker |
| End of loop with XKCCSN <> *BLANK | EXSR CRTCSH (last group) |
| UPDCLD: class not found (67) | WCLSTS = 'I' |
| SCLLST > 0 AND >= WSTRYM | WCLLST = SCLLST; else loop CALL SPM576 while XCLLST < WSTRYM |
| KSCRVD <= SYSDAT OR KSCBLC <= 0 OR (KSCALC-KSCRGC) <= 0 OR WCLLST < WSTRYM OR WCLSTS <> 'A' | End schedule: KSCRVD = SYSDAT (if future), KSCBLC = 0, audit, KSCSTS = 'I', UPDATR |
| Within end-schedule branch, XSCBLC > 0 and class found | SCLRES = SCLRES - XSCBLC; UPDATR SGMCLS |
| CMPBFD: course not found (95) | Skip DOB computation (KSCBDF/KSCBDT stay 0) |
| SGAAFR <> 0 AND SGAATO <> 0 AND SGAATO >= SGAAFR | Proceed; SGAATO >= 13 -> KSCBDF = 0; else months = SGAATO*12 (cap 999) via DATE06 |
| GETFEE: fee row with SCFSDT <= KSCDTE <= SCFEDT (0 end = 99999999) | FEEAMT = SCFTUT+SCFFAC+SCFMSC+SCFASF; store row first, then store 0; else FEEAMT = 0 |
| SPM744: ZHGNUM = 0 / no date-range match | ZAMTA = 0 |
| SPM576 (as staged): fee term not found (96) | Return zeros |
| SPM576 (as staged): WCLLST = 0 or > 0 | All computation commented out; return INNUM3 = WCLLST, INNUM4 = 0 |

### 6.4 SGM570

| Condition | Action |
|---|---|
| Cmd 02: XDSCDE = 0 after SGM572 | Stay on SCR01 |
| Cmd 04/07 gate: WDSCDE = 0 / CHAIN not found (99) | ERR,1 / ERR,2; *IN21 |
| SDSUSR = 'E' and *IN68 off / SDSUSR = 'H' and *IN67 off | ERR,13; *IN21 |
| Cmd 09 | EXSR GETNO; GOTO GETREC |
| GETNO: READP prior record (N55) / end-of-file (55) | WDSCDE = SDSCDE+1 / WDSCDE = 1; SETON 51 |
| CHAIN SGMDSH 98 | DEV500 (ERR,10); '1' -> SCR01, else RETRY |
| CHAIN 99 and *IN51 | Build header, WRITER, CHAIN to lock |
| Cmd 01 SCRN2 with *IN51 and found | DELET SGMDSH (rollback); UNLCK |
| Cmd 24 (N51 off) and found | DELET master; cascade DELET all SGMDSD details |
| WDSDSC blank / WDSHRT blank / SGMDSHL1 hit on another code | ERR,3 / ERR,4 / ERR,5 |
| WDSSTY blank / TBLF04 SDSSTY TBLYN ne 'Y' | ERR,6 / ERR,7; *IN24 |
| WDSUSR blank / TBLF04 SDSUSR TBLYN ne 'Y' | ERR,8 / ERR,9; *IN25 |
| WDSUSR = 'E' and *IN68 off / 'H' and *IN67 off | ERR,11 / ERR,12; *IN25 |
| '?' entries | TBLF03 first table code; retain ZDSSTY/ZDSUSR if table empty |
| Cmd 07 pass | Re-CHAIN; if found UPDAT RSGMDSH with audit |
| Add mode after accept | CALL SGM571; SGMDSD chain 58 (no detail) -> DELET RSGMDSH; GETNO; GETREC |

### 6.5 SGM571

| Condition | Action |
|---|---|
| Cmd 07 gate: WDSCDE = 0 / SGMDSH chain 97 | ERR,1 / ERR,2; *IN21 |
| WDSLVF = 0 | No error (090910); *IN51 stays on (new) |
| WDSLVF <> 0 and KEYS1 CHAIN found (N96) | SETOF 51 (existing) |
| New record and WDSLVF inside SDSLVF..SDSLVT | ERR,9; *IN22; SCR01 |
| CHAIN SGMDSD 98 | DEV500 (ERR,4); '1' -> SCR01/SCR02, else RETRY |
| Cmd 01 SCRN2 with *IN51 and found | DELET SGMDSD (rollback); UNLCK |
| Cmd 24 (N51 off) and found | DELET SGMDSD |
| WDSLVT = 0 / WDSLVT < WDSLVF | ERR,5 / ERR,6; *IN23 |
| WDSLVT inside another record's range (own excluded) | ERR,10; *IN23 |
| WDSRAT = 0 / WDSRAT <= 0 or > 100 | ERR,7 / ERR,8; *IN24 |
| RETRY1 update chain not found (99) | ERR,11; SCR01 (concurrent delete) |
| Add mode after accept | WDSLVF = 0; GOTO SCR01 |

### 6.6 SGM607

| Condition | Action |
|---|---|
| WTRNUM = 0 / CHAIN TBLSTR not found (96) | ERR,1 / ERR,2; *IN21 |
| WTRNUM found | WTRNAM = STRNAM; continue |
| VTREDT = 0 | ERR,3; *IN22 |
| SGM525 ERRFDT = 'Y' (start date) | ERR,4; *IN22 |
| DAT506 ERRFDT = 'Y' (start date) | *IN22; ERROR text set by DAT506 |
| Valid start date | Convert VTREDT DMY -> WTREDT YMD |
| CHAIN SGMOPN 98 | DEV500 ('SGM607'/'SGMOPN', ERR,9); '1' -> SCR01, else retry |
| CHAIN found / not found + *IN51 | Load + SETOF 51 / WRITE new record + CHAIN to lock |
| Cmd 01 SCRN2 with *IN51 | CHAIN + DELET SGMOPN (rollback); UNLCK |
| Cmd 24 and found | DELET SGMOPN; SCR01 |
| WOPCOD blank then SGMOPH miss (99) | ERR,5; *IN23 |
| WCLCOD zero then SGMCLH miss (99) | ERR,6; *IN24 |
| VTRNDT = 0 | WTRNDT = 0 (end date optional, open-ended) |
| SGM525 ERRFDT = 'Y' (end date) | ERR,7; *IN25 |
| DAT506 ERRFDT = 'Y' (end date) | *IN25 |
| WTRNDT < WTREDT | ERR,8; *IN25 |
| Cmd 07 pass | Re-CHAIN; if found UPDATR with SOPUDT/SOPUTI/SOPUID |

---

## 7. State Transitions

### 7.1 SGM534

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| SCRN1 code entry | -- | Cmd 07 + code not blank | SCR01: chain SGMOPH; SCRN2 with *IN51 ON (new) or OFF (existing, locked) |
| SCRN1 error | 21 | Cmd 07 blank code, or Cmd 04 blank/invalid code | SCRN1 redisplayed with ERR, *IN21 |
| SCRN2 existing | 51 OFF, 99 OFF | Cmd 07 + description not blank | UPDATR saved; SCRN1 |
| SCRN2 new | 51 ON | Cmd 07 + description not blank | WRITER saved; SCRN1 |
| SCRN2 existing | 51 OFF, 99 OFF | Cmd 01 | UNLCK; SCRN1 |
| SCRN2 any | -- | Cmd 24 | Header + all details deleted; SCRN1 |
| SCRN2 error | 22 | Cmd 07 blank description | SCRN2 redisplayed with ERR,2, *IN22 |
| SCRN1 | -- | Cmd 03 / Cmd 04 / Cmd 05 / 88-89 | SGM547 / SGM535 / SGM536 batch / next-prev code |
| SCRN1 | -- | Cmd 01 | Program end (*INLR ON) |

### 7.2 SGM535

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| SCRN1 entry | -- | Cmd 07 + validations pass | GETREC -> SCRN2, *IN51 OFF (existing, locked) or ON (placeholder written, locked) |
| SCRN1 entry | 21/22/23 | Cmd 07 code/day/start-time error | SCRN1 redisplayed with ERR + field flagged |
| GETREC locked | 98 | CHAIN SGMOPD 98 | DEV500 prompt: Cmd 01 -> SCRN1; other key -> RETRY |
| SCRN2 existing | 51 OFF | Cmd 07 pass | UPDATR; SCRN1 |
| SCRN2 existing | 51 OFF | Cmd 01 / Cmd 24 | UNLCK -> SCRN1 / DELET -> SCRN1 |
| SCRN2 new | 51 ON | Cmd 01 | Placeholder DELET'd; fields blanked; UNLCK; SCRN1 |
| SCRN2 error | 24/25 | Cmd 07 end-time/type error | SCRN2 redisplayed with ERR |
| SCRN1 | -- | Cmd 01 | Program end |

### 7.3 KSC502

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| KSCKLD KSCSTS = 'A' | 65/67 | UPDCLD end-condition true | KSCSTS = 'I', KSCBLC = 0, KSCRVD = SYSDAT (if future); SCLRES reduced if previous KSCBLC > 0 |
| KSCKLD KSCSTS = 'A' | 67 | Class active, billing current, capacity remains, in window | Remains 'A'; uploaded to KSCKSH/KSCKSD |
| Program loop | 65 | SETLL + READ on KSCKLDL2 | Record processed or *IN65 ends DOW |
| Upload files | -- | Program start | KSCKSH/KSCKSD fully deleted, then rebuilt |
| SPM744 not-found flag | 68 | SGMCHG read loop | 68 set when no row matches date range |

### 7.4 SGM570

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| SCR01 ready | *IN21 off | EXFMT SCRN1 | Awaiting command |
| SCR01 error | *IN21 on | ERR,1/2/13 path | SCRN1 redisplay, WDSCDE reverse blink |
| Add mode | *IN51 on | Cmd 09 (GETNO) | GETREC: WRITER SGMDSH then SCRN2 |
| Change mode | *IN51 off | Cmd 02 return / Cmd 07 gate found | GETREC: load then SCRN2 |
| Record locked | *IN98 | CHAIN SGMDSH locked | DEV500 prompt; retry or cancel |
| SCR02 errors | *IN22-*IN25 | ERR,3-9/11/12 paths | SCRN2 redisplay |
| Add-mode continuation | *IN51 on after accept | Cmd 07 in add mode | SGM571 call, header cleanup if no detail, GETNO, GETREC |
| Program end | LR | Cmd 01 on SCR01 | Exit |

### 7.5 SGM571

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| SCR01 ready | *IN51 on | Entry + EXFMT | New-record mode by default |
| SCR01 errors | *IN21/*IN22 | ERR,1/2 or ERR,9 | SCRN1 redisplay |
| New detail mode | *IN51 on | Entry, or no existing (code, level from) | GETREC: WRITER SGMDSD then SCRN2 |
| Existing detail mode | *IN51 off | KEYS1 CHAIN found | GETREC: load WDSLVT/SDSRAT then SCRN2 |
| Record locked | *IN98 | KEYS1 CHAIN locked | DEV500 prompt; retry or cancel |
| SCR02 errors | *IN23/*IN24 | ERR,5-8/10 paths | SCRN2 redisplay |
| Add-mode continuation | *IN51 on after accept | Cmd 07 in add mode | WDSLVF = 0; SCR01 for next detail |
| Program end | LR | Cmd 01 on SCR01 | Exit |

### 7.6 SGM607

| State | Indicator | Trigger | Next State |
|---|---|---|---|
| New-record mode | *IN51 ON | GETREC (SETON 51) | Awaiting CHAIN SGMOPN |
| Existing-record mode | *IN51 OFF | Record found (SETOF 51) | SCRN2 edit existing |
| Roll nav | *IN55 | SETOF 55 + READ/READP/SETLL/SETGT | First/prev record loaded |
| Lock contention | *IN98 | CHAIN SGMOPN locked | DEV500 prompt; retry or cancel |
| MENUPRF not found | *IN97 | CHAIN MENUPRF by USERID | INUSR# = 0 |
| Exit | LR | Cmd 01 on SCRN1 | Return to caller |

---

## 8. Business Rules

The Business Rules Wiki deliverable (`S1-S6_Combined-Business-Rules-Wiki.md`, Business View v2) is
EMBEDDED verbatim below (its Section 4, Business Rules, per program with Pass/Fail impact). The
validation rules from the same wiki (Section 6) are embedded in Section 9. Technical business-rule
tables with source line references are in the four `_analysis\` files (each program's section 7).

Cross-references: BR IDs referenced by the User Stories (Section 1.4) map to the per-program BR-###
entries below; error-message triggers referenced by the rules match Section 16.

#### EMBEDDED: Business Rules (from S1-S6_Combined-Business-Rules-Wiki.md, Section 4)

### 4. Business Rules

Rules are numbered BR-### restarting at each program; the program label is part of the heading. Each rule states the plain-English rule and its Pass/Fail impact.

#### SGM534 -- Opening Hour Code Maintenance

### BR-001 [SGM534] -- Opening Hour Code is required

An Opening Hour Code must be entered before its details can be maintained (Mtd Details command) and before a header record can be accepted (Accept on the code-entry screen).
- **Pass:** processing continues to the requested function.
- **Fail:** the message "Opening hour code must be entered." is shown, the code field becomes required and protected, and the code-entry screen is redisplayed.

### BR-002 [SGM534] -- Code must already exist for detail maintenance

The Opening Hour Code used for Mtd Details must already exist in the opening hours header.
- **Pass:** Opening Hour Information (Opening Hours Detail Maintenance) is launched for that code.
- **Fail:** the message "Opening hour code is not valid." is shown and the code-entry screen is redisplayed.

### BR-003 [SGM534] -- Description is required to accept a header

A Description must be entered before a header record can be accepted.
- **Pass:** the header is saved (new record created, or existing record updated).
- **Fail:** the message "Description must be entered." is shown, the description field becomes required and protected, and the header screen is redisplayed.

### BR-004 [SGM534] -- Automatic audit stamping

Every update stamps the updated date (system date), updated time and updated-by (the school user resolved at entry). Every create additionally stamps the created date, time and user.
- **Pass:** the record carries a full creation/update audit trail.
- **Fail:** not applicable -- stamping is unconditional and cannot fail.

### BR-005 [SGM534] -- Deleting a header cascades to all its details

Deleting an Opening Hour Header also deletes every Opening Hours Detail (time slot) record carrying that code.
- **Pass:** header and all its time slots are removed together.
- **Fail:** not applicable -- the cascade is unconditional. **Business risk:** there is NO check that the code is still in use by any school's operation hours (see BR-006); deleting an in-use code orphans the reference in School Operation Hours.

### BR-006 [SGM534] -- Pre-delete usage check is DISABLED

The program header documents a check that "the school operation hour table" does not reference the code before delete. The check exists in the source only as a DISABLED block; in the active source the delete proceeds without it, and the associated message is unreachable.
- **Pass/Fail:** no pass/fail path exists in the active program. This is a deliberate (or at least inactive) safeguard and is recorded as a known risk in Section 11.

### BR-007 [SGM534] -- Audit user is the school user resolved at entry

The school user number resolved by the entry authority check is used as created-by / updated-by for all header writes.
- **Pass:** audit values identify the operator.
- **Fail:** the program never starts unless the authority check returns OK, so this cannot occur.

### BR-008 [SGM534] -- Roll keys page through codes with wrap-around

The roll up / roll down keys move forward/backward through existing opening hour codes, wrapping from the last code to the first and from the first to the last.
- **Pass:** the next/previous code loads on the code-entry screen.
- **Fail:** not applicable.

#### SGM535 -- Opening Hour Information (Opening Hours Detail Maintenance)

### BR-001 [SGM535] -- Opening Hour Code is required and must exist

The opening hour code is required and must exist in the opening hours header before a detail (time slot) can be maintained.
- **Pass:** the header description is loaded and slot entry proceeds.
- **Fail:** "Opening hour code must be entered." (blank) or "Openign hour code is not valid." (does not exist -- typo is in the source) is shown; the code field becomes required and protected.

### BR-002 [SGM535] -- Day code is required and must be valid and active

A Day Code is required; it must be a valid AND active value in the day-code table. A '?' entry resolves to the first valid day code.
- **Pass:** the day description is displayed from the table.
- **Fail:** "Day code must be entered." (blank) or "Day code must between 1 to 7." (not valid/active -- grammar is in the source) is shown.

### BR-003 [SGM535] -- Start time is required and bounded

Start time is required and must be between 0800 and 2100 (both endpoints accepted).
- **Pass:** slot entry proceeds.
- **Fail:** "Start time must be entered." or "Start time must be between 0800 and 2100." is shown.

### BR-004 [SGM535] -- New time slots are written immediately as placeholders

When the combination of code + day + start time does not exist, a placeholder detail record (zero end time, blank type) is written immediately and locked, so the second screen can be completed. Uniqueness of the combination is enforced by the database key.
- **Pass:** the placeholder is locked and the end-time/type screen is shown.
- **Fail:** if the record is held by another user, the lock prompt is shown (see BR-009).

### BR-005 [SGM535] -- Backing out deletes the placeholder

Returning from the end-time/type screen without accepting a newly created record deletes the placeholder record.
- **Pass:** no incomplete time slot remains in the data.
- **Fail:** not applicable.

### BR-006 [SGM535] -- End time is required, bounded and must not precede the start time

End time is required, must be between 0800 and 2200, and must be greater than or equal to the start time.
- **Pass:** the time slot is saved.
- **Fail:** "End time must be entered.", "End time must be between 0800 and 2200." or "End time must be >= Start time." is shown.

### BR-007 [SGM535] -- Opening Hour Type is required and must be valid and active

The opening hour type is required and must be a valid AND active code in the type table; a '?' entry resolves to the first valid type code.
- **Pass:** the type description is displayed from the table.
- **Fail:** "Open hour type must be entered." or "Opend hour type is not valid." (typo is in the source) is shown.

### BR-008 [SGM535] -- Delete is available only for existing records, on the second screen

A detail record can only be deleted from the end-time/type screen, and the Delete command is offered only when an existing record is present.
- **Pass:** the existing time slot is deleted.
- **Fail:** for a new (not yet accepted) record the Delete command is not offered; backing out deletes the placeholder instead (BR-005).

### BR-009 [SGM535] -- Record-in-use prompt on lock conflict

If the target time slot is locked by another user, the shared lock prompt is shown with the message "Determine who is using subject no. before pressing Cmd 05" (the "subject no." wording is in the source). Cmd 01 on the prompt cancels; any other result retries the lock.
- **Pass (retry):** the lock may be acquired and the screen proceeds.
- **Fail (cancel):** the user returns to the code/day/start-time screen.

### BR-010 [SGM535] -- Descriptions always come from the code tables

Day and type descriptions shown on screen are always resolved from the code tables when the code is active.
- **Pass:** accurate descriptions are displayed.
- **Fail:** not applicable.

### BR-011 [SGM535] -- No audit trail on time slots

The opening hours detail file carries no created/updated audit fields and the program writes none. There is no record of who created or changed a time slot.
- **Pass/Fail:** always applies -- this is a data-governance limitation (Section 11).

#### KSC502 -- Upload KIOSK Schedule (batch)

### BR-001 [KSC502] -- Upload window gate

Only KIOSK schedule records with a publish date on or before the run date, a remove date after the run date, and status 'A' (active) are uploaded.
- **Pass:** the record is processed into the upload files.
- **Fail:** the record is silently skipped -- the batch program has no error handling and produces no messages.

### BR-002 [KSC502] -- Full rebuild on every run

Both KIOSK upload files (schedule header and schedule detail) are cleared completely and rebuilt from scratch on every run.
- **Pass:** the upload files exactly mirror the current eligible master data.
- **Fail:** if the run aborts mid-way (an unhandled record error), the upload files are left partially rebuilt -- there is no rollback or restart guard. This is a business risk (Section 11).

### BR-003 [KSC502] -- Schedule ends when its class is missing or inactive

An active KIOSK schedule is ended (status set to inactive) when its class cannot be found, or the class is not active.
- **Pass:** schedule stays active and is eligible for upload.
- **Fail (condition met):** schedule is ended, audit fields stamped.

### BR-004 [KSC502] -- Schedule also ends on expiry or exhausted capacity

An active schedule is also ended when it is past its remove date, its balance count is zero, its computed balance (allocated minus registered) is zero, or its last billing month is before the class start year-month.
- **Pass:** schedule remains active.
- **Fail (condition met):** schedule is ended; the record's remove date is forced to the run date if it was still in the future, and its balance count is zeroed.

### BR-005 [KSC502] -- Reserved capacity is released when a schedule ends

When a schedule is ended and it carried a balance count, that count is released from the class's reserved count in the class master, and the class master is audit-stamped.
- **Pass:** capacity returns to the class pool for other schedules.
- **Fail:** not applicable.

### BR-006 [KSC502] -- Last billing month resolution

The last billing month is taken from the class master when it is greater than zero and not earlier than the class start year-month; otherwise it is re-computed iteratively until it reaches the class start year-month.
- **Pass:** the re-computed month satisfies the class start month and the schedule remains eligible.
- **Fail:** **infinite-loop risk** -- in the staged source the re-computation utility has its billing calculation commented out and always returns zero, so for classes with no valid last billing month the loop cannot terminate. Recorded as a critical technical/business risk (Section 11).

### BR-007 [KSC502] -- Eligible birth-date range is derived from the course age range

Birth Date From = class actual start date minus (upper age limit x 12) months; Birth Date To = class start minus (lower age limit x 12) months; month offsets are capped at 999 months; the day component is forced to the 1st. If the course upper age limit is 13 or more, Birth Date From is set to 0 (no lower age bound).
- **Pass:** the uploaded detail carries a usable age range for the KIOSK.
- **Fail:** if the course age range is zero or inverted, both birth dates remain 0 (no range) and the record is still uploaded with empty ranges.

### BR-008 [KSC502] -- Group header birth-date range is the extremes of its details

The header birth-date range for a store + course group is the minimum (From) and maximum (To) of the detail rows' birth-date ranges.
- **Pass:** one course-list header per store+course group carries the widest eligibility window.
- **Fail:** not applicable.

### BR-009 [KSC502] -- Course fee composition and store fallback

Course fee = tuition fee plus three additional fee components from the course unit fee row whose effective period contains the schedule date. A store-specific fee row is tried first; if none matches, the all-store row is used. A blank end date is treated as open-ended.
- **Pass:** the fee reflects the store's price list effective on the schedule date.
- **Fail:** if no fee row matches at all, the fee and its GST are written as zero -- silently, with no warning.

### BR-010 [KSC502] -- Fees scale by the fee term payment period

Course fee (with and without GST) is multiplied by the fee term number of months, so the uploaded amounts cover the whole payment period.
- **Pass:** KIOSK displays period totals.
- **Fail:** not applicable.

### BR-011 [KSC502] -- GST and statutory amounts come from system options

GST on course fee uses the rate for the system-option GST code 7503; GST on deposit uses the rate for option 9396; the registration fee comes from option 8202 (with the option-7503 GST rate); the deposit amount is the charge-table amount for the charge number in option 8252.
- **Pass:** fees and deposits are tax-consistent with the system options.
- **Fail:** a missing/zero option value flows through as zero amounts with no error.

### BR-012 [KSC502] -- Period and course type labels

Period Type shows the "Month" label when the payment period is 1, otherwise the second period label; Course Type shows the individual label for individual classes and the group label for group classes.
- **Pass:** human-readable labels are uploaded.
- **Fail:** the label layout itself is only partially visible in the staged source; exact label text is "Unable to determine from source code."

### BR-013 [KSC502] -- Available count derivation

The uploaded available count = allocated count minus registered count; the reserve count on the uploaded detail is always written as zero.
- **Pass:** KIOSK sees current availability.
- **Fail:** not applicable.

### BR-014 [KSC502] -- Missing masters cause silent skips

Records whose course control master or fee term master is missing are skipped, not uploaded.
- **Pass:** only fully-maintained classes reach the KIOSK.
- **Fail (condition met):** silent skip, no message (batch program has no error handling at all).

### BR-015 [KSC502] -- Run date is the NEXTDATE file date

The run's "current date" is taken from the NEXTDATE file (the standard date file is overridden to NEXTDATE by the batch controller), not necessarily the calendar date.
- **Pass:** uploads are evaluated against the business date.
- **Fail:** not applicable.

### BR-016 [KSC502] -- Audit user is the job user profile

Created/updated by is the job user id; when the user has no menu user profile, a value derived from the user-id mapping is used instead.
- **Pass:** batch activity is attributable.
- **Fail:** not applicable.

#### SGM570 -- Discount Master Maintenance

### BR-001 [SGM570] -- Discount Code is the unique key

The Discount Code uniquely identifies the discount master record; all maintenance is keyed on it.
- **Pass:** record located and loaded.
- **Fail:** a non-existent or missing code produces "Discount code must be entered." (blank) or "Discount code is not valid." (not found).

### BR-002 [SGM570] -- Short Name is unique across all records

The Short Name must be unique across ALL master records.
- **Pass:** the record saves.
- **Fail:** "Short name must be entered." (blank) or "Short name already exist in other record." (already used by another record).

### BR-003 [SGM570] -- Student Type and Authorised User Group must be valid table codes

Student type and authorised user group must be valid values in their code tables.
- **Pass:** descriptions display from the tables.
- **Fail:** "Student type must be entered." / "Student type is not valid." / "Authorised user group must be entered." / "Authorised user group is not valid."

### BR-004 [SGM570] -- Record access is restricted by authorised user group

A master record whose authorised user group is 'E' (Education) can only be viewed/maintained by an EDU user; 'H' (HRD) only by an HRD user. The check applies both when opening details (Cmd 04) and at the Accept gate.
- **Pass:** the record loads for maintenance.
- **Fail:** "You are not authorised user for this discount code." is shown and the select screen is redisplayed.

### BR-005 [SGM570] -- An operator may not assign a group they do not belong to

An operator who is not in the EDU group cannot set 'E' as the authorised user group, and one not in the HRD group cannot set 'H'.
- **Pass:** the record saves with the chosen group.
- **Fail:** "This user group is only for EDU user." or "This user group is only for HRD user."

### BR-006 [SGM570] -- New Discount Codes are allocated as highest existing code + 1

A new discount code is the highest existing code + 1, or 1 if the file is empty.
- **Pass:** the next code is allocated and the add screen opens.
- **Fail:** not applicable.

### BR-007 [SGM570] -- Deleting a master cascades to all details

Deleting a master record also deletes every detail record with the same discount code.
- **Pass:** master and all its level-range details are removed together.
- **Fail:** not applicable -- the cascade is unconditional.

### BR-008 [SGM570] -- New master record rolls back on cancel

A new header record written at record-load time is deleted (rolled back) if the user returns from the maintenance screen without accepting.
- **Pass:** no empty master records accumulate.
- **Fail:** not applicable.

### BR-009 [SGM570] -- An added master without details is removed

In add mode, after the discount-details screen is invoked for the new code, if no detail record was created the just-created header record is deleted. A discount master cannot exist without at least one detail.
- **Pass:** the master remains only when the operator committed at least one detail.
- **Fail (no detail created):** the header is silently removed and the operator is returned to add mode for the next code.

### BR-010 [SGM570] -- Automatic audit stamping

Created date/time/user are stamped at write; last-updated date/time/user are stamped at update. The screen shows the last-updated user's name resolved from the school user master.
- **Pass:** full audit trail; friendly "Last Updated By" display.
- **Fail:** not applicable.

### BR-011 [SGM570] -- '?' resolves to the first valid code

Entering '?' in the student type or user group field substitutes the first valid code from the code table; if the table is empty the previous value is retained.
- **Pass:** a valid code is auto-filled.
- **Fail:** not applicable.

### BR-012 [SGM570] -- Search is filtered to the operator's group

The discount code search is filtered to the operator's group: an HRD user searches 'H' records, an EDU user searches 'E' records, a user in both searches all; a user in neither group searches with no type filter.
- **Pass:** the search list contains only the operator's group (or all, for dual-group users).
- **Fail:** non-matching records are not listed.

### BR-013 [SGM570] -- Entry requires school-user authorisation

Access requires the shared school-user authority check (group 'SCH', minimum access level 1) at entry; if the check does not return OK the program never starts.
- **Pass:** SGM570 starts with the resolved school user number.
- **Fail:** the program ends immediately (the authority utility displays its own messages).

#### SGM571 -- Discount Details Maintenance

### BR-001 [SGM571] -- Detail key is Discount Code + Level From

The detail record key is the combination of discount code and level from; all lookups and navigation use this two-part key.
- **Pass:** the exact level band is located.
- **Fail:** a missing/blank discount code produces "Discount code must be entered." or "Discount code is not valid."

### BR-002 [SGM571] -- Level To must be at least Level From

Level To must be entered and must be greater than or equal to Level From.
- **Pass:** the level band is accepted.
- **Fail:** "Discount level to must be entered." or "Discount Level to must be >= level from."

### BR-003 [SGM571] -- Discount Rate is bounded to 0 < rate <= 100

The discount rate must be entered and must be greater than 0 and less than or equal to 100.
- **Pass:** the rate is accepted.
- **Fail:** "Discount rate must be entered." or "Discount rate must be >0 and <= 100."

### BR-004 [SGM571] -- Level ranges must not overlap

Level ranges for the same discount code must not overlap: a new Level From may not fall inside an existing (Level From, Level To) range for the same code, and an updated Level To may not intersect another record's range (the record being updated is excluded from its own comparison).
- **Pass:** the band saves cleanly.
- **Fail:** "Level from will overlap with other record." (new record) or "Level to is overlapping with other record." (update).

### BR-005 [SGM571] -- Level From may be 0

Level From may be 0 -- the original "Level From must be entered" validation was deliberately removed by a dated change ("Allow from level is 0"). The message "Discount level from must be entered." remains defined in the source but is unreachable.
- **Pass:** a level-0 band (entry band) can be created.
- **Fail:** not applicable.

### BR-006 [SGM571] -- Two-phase write for new details

A new detail record is written immediately with only code + level from (placeholder, locked), then Level To and Rate are completed and written on acceptance -- the same tentative-write pattern used across this system.
- **Pass:** the operator can complete the band under a lock.
- **Fail:** if another user holds the record, the lock prompt applies (BR-007 below is cancel; lock prompt message: "Determine who is using discount cde before pressing Cmd 05.").

### BR-007 [SGM571] -- Rollback of unaccepted new details

A new detail record written at load time is deleted when the user returns or deletes on the maintenance screen without accepting.
- **Pass:** no incomplete bands remain.
- **Fail:** not applicable.

### BR-008 [SGM571] -- Add mode repeats for further details

After accepting a detail in add mode, Level From is reset to 0 and the operator returns to the select screen to add another detail line for the same code.
- **Pass:** continuous detail entry for one discount.
- **Fail:** not applicable.

### BR-009 [SGM571] -- Master information is display-only here

Header information (description, short name, student type and description, user group and description) is read from the discount master and shown, but cannot be changed in this program.
- **Pass:** the operator sees the master context while editing bands.
- **Fail:** not applicable.

### BR-010 [SGM571] -- Start code is 0 when launched directly

When started from its own menu entry the discount code parameter is 0 (free selection mode); when called from Discount Master Maintenance the code is passed in and pre-loaded.
- **Pass:** correct context in both entry paths.
- **Fail:** not applicable.

### BR-011 [SGM571] -- Search is filtered to the operator's group

The discount code search is filtered by operator group (HRD 'H', EDU 'E', both 'A', neither: no filter), the same model as Discount Master Maintenance.
- **Pass:** the search list matches the operator's group.
- **Fail:** non-matching records are not listed.

### BR-012 [SGM571] -- Entry requires school-user authorisation

Access requires the shared school-user authority check (group 'SCH', minimum access level 1) at entry; if the check does not return OK the program never starts.
- **Pass:** SGM571 starts.
- **Fail:** the program ends immediately.

### BR-013 [SGM571] -- Concurrent deletion aborts the update

If the detail record no longer exists at update time (deleted by another user between validation and update), the update is aborted.
- **Pass:** the update writes to a record that still exists.
- **Fail:** "Discount record does not exist. Pls check." is shown and the operator returns to the select screen.

**Note:** SGM571 itself imposes NO user-group restriction -- any authorised operator can maintain any discount detail once they can reach the record. The group restriction is enforced only at the Discount Master level (Section 11).

#### SGM607 -- School Operation Hours Maintenance

### BR-001 [SGM607] -- School + Start Date is the unique key

A school operation hour record is uniquely identified by School number + Operation Hour Start Date.
- **Pass:** the record is found or created for that school/date combination.
- **Fail:** a missing school code or start date produces "School code must be entered." / "Start date must be entered."

### BR-002 [SGM607] -- Create-then-rollback for new records

A new school operation hour record is written immediately when first entered (so it can be locked), and is DELETED if the user returns before accepting.
- **Pass:** the operator completes the record under a lock.
- **Fail (user backs out):** the placeholder record is removed; nothing incomplete remains.

### BR-003 [SGM607] -- End Date is optional

End Date is optional; if absent the operation hour is open-ended.
- **Pass:** an open-ended operation period is stored.
- **Fail:** not applicable.

### BR-004 [SGM607] -- End Date must not precede Start Date

When entered, End Date must be greater than or equal to the Start Date.
- **Pass:** the period is accepted.
- **Fail:** "End date must be >= start date."

### BR-005 [SGM607] -- Automatic audit stamping

Created date/time/user are stamped at create; updated date/time/user at update.
- **Pass:** full audit trail on the record.
- **Fail:** not applicable.

### BR-006 [SGM607] -- Audit user is the JDA user number from the user profile

Created/updated by is the JDA user number from the user's menu user profile; if the user has no profile the value is 0.
- **Pass:** batch of activity attributable.
- **Fail:** with no profile the audit "by" value is 0 -- activity is NOT attributable (a limitation; see Section 11). The "Last Updated By" NAME on the screen is always blank because no user-name lookup is performed.

### BR-007 [SGM607] -- Opening and Closing Hour Codes must reference valid headers

The Opening Hour Code must reference a valid opening hours header record; the Closing Hour Code must reference a valid closing hours header record.
- **Pass:** descriptions display and the record saves.
- **Fail:** "Opening hour code is not valid." or "Closing hour code is not valid." **Caveat from source:** only a blank/zero code is caught; a manually typed but invalid non-blank code is NOT re-validated at accept time (see Section 11).

### BR-008 [SGM607] -- Print via batch submission

Cmd 05 prints the file by submitting the print program as a batch job.
- **Pass:** a spool report is produced.
- **Fail:** the print program is only a placeholder stub in the staged source -- the report layout is "Unable to determine from source code."

---

---

## 9. Validation Rules

### 9.1 Technical validation tables (per program, from source analyses)

**SGM534**

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Opening hour code entered | WOPCOD = *BLANKS on Cmd 04 or Cmd 07 (SCRN1) | ERR,1; *IN21 (RI/PC); redisplay SCRN1 |
| V-002 | Opening hour code valid | CHAIN SGMOPH 99 on Cmd 04 | ERR,3; *IN21; redisplay SCRN1 |
| V-003 | Description entered | WOPDSC = *BLANKS on Cmd 07 (SCRN2) | ERR,2; *IN22 (RI/PC); redisplay SCRN2 |
| V-004 (DISABLED) | Code not in use in school operation hours | SGMOPN.SOPCOD scan -- disabled block only (lines 157-167) | Would set ERR,4; not active |

**SGM535**

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Code entered | WOPCOD = *BLANK on Cmd 07 | ERR,1; *IN21 |
| V-002 | Code valid | CHAIN SGMOPH 96 | ERR,2; *IN21 |
| V-003 | Day code entered | WOPDAY = *BLANK | ERR,3; *IN22 |
| V-004 | Day code valid and active | TBLF04(SZDAYC) TBLYN <>'Y' | ERR,4; *IN22 |
| V-005 | Start time entered | WOPSTI = *ZEROS | ERR,5; *IN23 |
| V-006 | Start time within 0800-2100 | WOPSTI < 0800 or > 2100 | ERR,6; *IN23 |
| V-007 | End time entered | WOPETI = *ZEROS on Cmd 07 (SCRN2) | ERR,7; *IN24 |
| V-008 | End time within 0800-2200 | WOPETI < 0800 or > 2200 | ERR,8; *IN24 |
| V-009 | End time >= start time | WOPETI < WOPSTI | ERR,9; *IN24 |
| V-010 | Type entered | WOPTYP = *BLANK | ERR,10; *IN25 |
| V-011 | Type valid and active | TBLF04(SOPTYP) TBLYN <>'Y' | ERR,11; *IN25 |

**KSC502 (batch; no messages -- all failures are silent)**

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Upload window | KSCSTD <= SYSDAT AND KSCRVD > SYSDAT AND KSCSTS = 'A' | Record skipped |
| V-002 | Course exists | CHAIN SGMCCTL1 by KSCCSN | Record skipped (91) |
| V-003 | Fee term exists | CHAIN SGMFTM by SGCFTM | Record skipped (92) |
| V-004 | Fee row effective on schedule date | SCFSDT <= KSCDTE <= SCFEDT (0 = 99999999), store then all-store | KSDCSA/KSDCGS = 0, no error |
| V-005 | Valid age range | SGAAFR <> 0 AND SGAATO <> 0 AND SGAATO >= SGAAFR | KSCBDF/KSCBDT = 0 |
| V-006 | Age-to bound | SGAATO < 13 to compute Birth Date From | KSCBDF = 0 |
| V-007 | Month offset cap | Age*12 <= 999 | Capped at 999 |
| V-008 | Class exists and active (UPDCLD) | CHAIN SGMCLS found and SCLSTS = 'A' | Schedule ended |
| V-009 | Capacity (UPDCLD) | KSCBLC > 0 AND (KSCALC-KSCRGC) > 0 | Schedule ended |
| V-010 | Billing currency (UPDCLD) | Re-computed last billing month >= class start YM | Schedule ended |
| V-011 | Fee term exists (SPM576) | CHAIN SGMFTM | Returns zeros (loop consequence E-004) |
| V-012 | Charge effective date (SPM744) | SHGSDT <= WSDATE <= SHGEDT | ZAMTA = 0 |
| V-013 | Charge number present (SPM744) | ZHGNUM <> 0 | ZAMTA = 0 |

**SGM570**

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Discount code entered | WDSCDE = 0 on Cmd 04/07 | ERR,1; *IN21; SCR01 |
| V-002 | Discount code exists | CHAIN SGMDSH not found | ERR,2; *IN21; SCR01 |
| V-003 | Operator group authorisation | SDSUSR 'E' with *IN68 off, or 'H' with *IN67 off | ERR,13; *IN21; SCR01 |
| V-004 | Description entered | WDSDSC blank | ERR,3; *IN22; SCR02 |
| V-005 | Short name entered | WDSHRT blank | ERR,4; *IN23; SCR02 |
| V-006 | Short name unique | SGMDSHL1 hit with SDSCDE ne WDSCDE | ERR,5; *IN23; SCR02 |
| V-007 | Student type entered | WDSSTY blank | ERR,6; *IN24; SCR02 |
| V-008 | Student type valid | TBLF04 'SDSSTY' TBLYN ne 'Y' | ERR,7; *IN24; SCR02 |
| V-009 | User group entered | WDSUSR blank | ERR,8; *IN25; SCR02 |
| V-010 | Group 'E' requires EDU operator | WDSUSR = 'E' and *IN68 off | ERR,11; *IN25; SCR02 |
| V-011 | Group 'H' requires HRD operator | WDSUSR = 'H' and *IN67 off | ERR,12; *IN25; SCR02 |
| V-012 | User group valid | TBLF04 'SDSUSR' TBLYN ne 'Y' | ERR,9; *IN25; SCR02 |
| V-013 | Record lock | CHAIN SGMDSH *IN98 | DEV500 prompt (ERR,10); cancel or retry |

**SGM571**

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Discount code entered | WDSCDE = 0 on Cmd 07 gate | ERR,1; *IN21; SCR01 |
| V-002 | Discount code exists | CHAIN SGMDSH 97 | ERR,2; *IN21; SCR01 |
| V-003 | New Level From not inside existing range | WDSLVF >= SDSLVF and <= SDSLVT | ERR,9; *IN22; SCR01 |
| V-004 | Level To entered | WDSLVT = 0 | ERR,5; *IN23; SCR02 |
| V-005 | Level To >= Level From | WDSLVT < WDSLVF | ERR,6; *IN23; SCR02 |
| V-006 | Level To non-overlapping | WDSLVF <> SDSLVF and WDSLVT in another range | ERR,10; *IN23; SCR02 |
| V-007 | Rate entered | WDSRAT = 0 | ERR,7; *IN24; SCR02 |
| V-008 | Rate > 0 and <= 100 | WDSRAT <= 0 or > 100 | ERR,8; *IN24; SCR02 |
| V-009 | Record lock | KEYS1 CHAIN *IN98 | DEV500 prompt (ERR,4); cancel or retry |
| V-010 | Record still exists at update | RETRY1 CHAIN 99 | ERR,11; *IN21; SCR01 |

**SGM607**

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | School code required | WTRNUM = 0 | ERR,1; *IN21; SCRN1 |
| V-002 | School code in TBLSTR | CHAIN TBLSTR 96 | ERR,2; *IN21; SCRN1 |
| V-003 | Start date required | VTREDT = 0 | ERR,3; *IN22; SCRN1 |
| V-004 | Start date valid calendar date | SGM525 ERRFDT='Y' | ERR,4; *IN22; SCRN1 |
| V-005 | Start date year in range | DAT506 ERRFDT='Y' | DAT506 message; *IN22; SCRN1 |
| V-006 | Opening hour code valid | WOPCOD blank then SGMOPH miss | ERR,5; *IN23; SCRN2 |
| V-007 | Closing hour code valid | WCLCOD zero then SGMCLH miss | ERR,6; *IN24; SCRN2 |
| V-008 | End date valid calendar date | SGM525 ERRFDT='Y' (VTRNDT<>0) | ERR,7; *IN25; SCRN2 |
| V-009 | End date year in range | DAT506 ERRFDT='Y' | DAT506 message; *IN25; SCRN2 |
| V-010 | End date >= start date | WTRNDT < WTREDT | ERR,8; *IN25; SCRN2 |

Note (SGM607): V-006/V-007 use IFEQ *BLANK / IFEQ *ZEROS then-branch chains -- a present-but-invalid
code typed manually is NOT re-validated at accept time; only the blank/zero case is caught.

### 9.2 Business-view validation tables (embedded from the Business Rules Wiki, Section 6)

#### EMBEDDED: Validation Rules (from S1-S6_Combined-Business-Rules-Wiki.md, Section 6)

### 6. Validation Rules

#### 6.1 SGM534 -- Opening Hour Code Maintenance

| # | Validation | Action if Fails |
|---|---|---|
| 1 | Opening hour code entered | "Opening hour code must be entered."; code field required/protected |
| 2 | Opening hour code exists (for Mtd Details) | "Opening hour code is not valid." |
| 3 | Description entered to accept a header | "Description must be entered." |
| 4 | (DISABLED) Code not in use in school operation hours | Would show "Opening hour code exist in sch operation hour table." -- unreachable in active source |

#### 6.2 SGM535 -- Opening Hour Information

| # | Validation | Action if Fails |
|---|---|---|
| 1 | Opening hour code entered | "Opening hour code must be entered." |
| 2 | Opening hour code exists | "Openign hour code is not valid." (source typo) |
| 3 | Day code entered | "Day code must be entered." |
| 4 | Day code valid and active in the day table | "Day code must between 1 to 7." (source grammar) |
| 5 | Start time entered | "Start time must be entered." |
| 6 | Start time within 0800-2100 | "Start time must be between 0800 and 2100." |
| 7 | End time entered | "End time must be entered." |
| 8 | End time within 0800-2200 | "End time must be between 0800 and 2200." |
| 9 | End time >= start time | "End time must be >= Start time." |
| 10 | Opening hour type entered | "Open hour type must be entered." |
| 11 | Type valid and active in the type table | "Opend hour type is not valid." (source typo) |
| 12 | Record not held by another user | Lock prompt: "Determine who is using subject no. before pressing Cmd 05"; cancel or retry |

#### 6.3 KSC502 -- Upload KIOSK Schedule (batch; no messages -- all failures are silent)

| # | Validation | Action if Fails |
|---|---|---|
| 1 | Publish date <= run date, remove date > run date, status active | Record silently skipped |
| 2 | Course control master exists | Record silently skipped |
| 3 | Fee term master exists | Record silently skipped |
| 4 | Fee row effective on schedule date (store row, then all-store row) | Fee and GST written as 0 |
| 5 | Course age range valid (both non-zero, to >= from) | Birth-date range left empty (0/0) |
| 6 | Upper age limit below 13 to compute Birth Date From | Birth Date From = 0 (no lower bound) |
| 7 | Class exists and active (deactivation pass) | Schedule ended |
| 8 | Capacity: balance count > 0 and allocated - registered > 0 | Schedule ended |
| 9 | Last billing month not before class start month | Schedule ended |
| 10 | Charge effective for deposit lookup | Deposit written as 0 |

#### 6.4 SGM570 -- Discount Master Maintenance

| # | Validation | Action if Fails |
|---|---|---|
| 1 | Discount code entered | "Discount code must be entered." |
| 2 | Discount code exists | "Discount code is not valid." |
| 3 | Operator's group authorised for the record | "You are not authorised user for this discount code." |
| 4 | Description entered | "Description must be entered." |
| 5 | Short name entered | "Short name must be entered." |
| 6 | Short name unique across records | "Short name already exist in other record." |
| 7 | Student type entered | "Student type must be entered." |
| 8 | Student type valid table value | "Student type is not valid." |
| 9 | Authorised user group entered | "Authorised user group must be entered." |
| 10 | Group 'E' only assignable by an EDU operator | "This user group is only for EDU user." |
| 11 | Group 'H' only assignable by an HRD operator | "This user group is only for HRD user." |
| 12 | User group valid table value | "Authorised user group is not valid." |
| 13 | Record not held by another user | Lock prompt: "Determine who is using discount cde before pressing Cmd 05."; cancel or retry |

#### 6.5 SGM571 -- Discount Details Maintenance

| # | Validation | Action if Fails |
|---|---|---|
| 1 | Discount code entered | "Discount code must be entered." |
| 2 | Discount code exists | "Discount code is not valid." |
| 3 | New record: level from not inside an existing range | "Level from will overlap with other record." |
| 4 | Level to entered | "Discount level to must be entered." |
| 5 | Level to >= level from | "Discount Level to must be >= level from." |
| 6 | Level to does not overlap another record's range | "Level to is overlapping with other record." |
| 7 | Discount rate entered | "Discount rate must be entered." |
| 8 | Discount rate > 0 and <= 100 | "Discount rate must be >0 and <= 100." |
| 9 | Record not held by another user | Lock prompt: "Determine who is using discount cde before pressing Cmd 05."; cancel or retry |
| 10 | Record still exists at update time | "Discount record does not exist. Pls check." |

#### 6.6 SGM607 -- School Operation Hours Maintenance

| # | Validation | Action if Fails |
|---|---|---|
| 1 | School code entered | "School code must be entered." |
| 2 | School code exists in the school master | "School code is not valid." |
| 3 | Start date entered | "Start date must be entered." |
| 4 | Start date is a valid calendar date | "Start date is invalid." |
| 5 | Start date year within allowed range | "Year MUST be within      and     ." (year-range utility message, spaces as in source) |
| 6 | Opening hour code valid (blank case only -- see Section 11 caveat) | "Opening hour code is not valid." |
| 7 | Closing hour code valid (zero case only -- see Section 11 caveat) | "Closing hour code is not valid." |
| 8 | End date is a valid calendar date (when entered) | "End date is invalid." |
| 9 | End date year within allowed range (when entered) | "Year MUST be within      and     ." |
| 10 | End date >= start date | "End date must be >= start date." |
| 11 | Record not held by another user | Lock prompt: "Determine who is using subject no. before pressing Cmd 05"; cancel or retry |

---

---

## 10. Business Objects

| Business Object | Programs | Description | Key Attributes | Files |
|---|---|---|---|---|
| Opening Hours Header | SGM534, SGM535 (R), SGM607 (R) | 3-character code + description + create/update audit | SOPCOD (key), SOPDSC, audit fields | SGMOPH |
| Opening Hours Detail (time slot) | SGM535 | One slot per code/day/start-time; end time + type | SOPCOD+SOPDAY+SOPSTI (key), SOPETI, SOPTYP; no audit fields | SGMOPD |
| School Operation Hour | SGM607 | Store-level operating period referencing opening/closing hour codes | STRNUM+STREDT (key), STRNDT (0 = open-ended), SOPCOD, SCLCOD, audit | SGMOPN |
| Closing Hours Header | SGM607 (R) | Closing hour code + description | SCLCOD (key), SCLDSC | SGMCLH |
| School User | SGM534, SGM570, SGM571 (auth), SGM580 | School user master; name resolved for updated-by display | SCHNUM (key), SCHNAM | SCHUSR |
| EDU / HRD User membership | SGM570, SGM571 | Operator group membership driving *IN68/*IN67/*IN66 and search filter | User number (key) | EDUUSR, HRDUSR |
| Menu Control / Menu User Profile | All six | Banner text; audit user mapping | CTLCTR/CTLSCR; MENPRF/MENUSR | MENUCTL, MENUPRF |
| Day Code / Type / Student Type / User Group code tables | SGM535, SGM570 | Validated code + description + active flag | TBLVAL, TBLDSC, TBLYN | SZDAYC, SOPTYP, SDSSTY, SDSUSR (not staged) |
| Discount Master | SGM570, SGM571 (R) | Discount definition: code, description, short name (unique), student type, authorised group | SDSCDE (key), SDSHRT (unique via SGMDSHL1), SDSSTY, SDSUSR, audit | SGMDSH |
| Discount Detail | SGM571, SGM570 (cascade delete) | Non-overlapping level range + rate per discount code | SDSCDE+SDSLV (key), SDSLVT, SDSRAT | SGMDSD |
| KIOSK Course Schedule (master) | KSC502 | Published class slot: store/course/unit, dates, day/time, capacity, status | KSCSTR, KSCSTD, KSCRVD, KSCCSN, KSCCSU (key), KSCSTS | KSCKLD, KSCKLDL2 |
| Kiosk Schedule Header / Detail | KSC502 | Upload outputs: group header (DOB range) and per-slot detail (fees, GST, counts) | KSHTRN+KSHCSN+KSHBDF / KSDTRN+KSDCSN+KSDDCD+KSDSTH+KSDENH+KSDSDT | KSCKSH, KSCKSD |
| Class / Course / Course Control / Fee Term / Course Unit Fee / Charge | KSC502 | Billing and fee masters consumed by the upload | SCLASD, SCLLST, SCLRES; SGAAFR/SGAATO; SGCFTM; SFTMNU; SCFTUT..SCFASF; SHAMTA | SGMCLS, SGMCCA, SGMCCTL1, SGMFTM, SGMCUF, SGMCHG |
| School Option / Date file | KSC502 | GST codes, registration fee, deposit charge #; run date | OPTIONS 7503/8202/8252/9396; DATCUR | OPTIONS, INVDAT/NEXTDATE |
| School/Store | SGM607 | School name lookup | STRNUM (key), STRNAM | TBLSTR |

---

## 11. Database Analysis

PF definitions not staged for the discount module (SGMDSH, SGMDSD, SGMDSHL1, EDUUSR, HRDUSR) and
for parts of the SGM607/KSC502 reference set; field types/keys below are inferred from RPG F-spec
and DDS usage where noted.

### 11.1 SGM534 / SGM535 files

**SGMOPH -- Opening Hrs Header (UNIQUE; PF staged)**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | 3A | Yes (K) | Unique |
| Description | SOPDSC | 40A | No | |
| Created Date | SOHCDT | P 8 0 | No | Stored YMD; DAT507 converts DMY->YMD |
| Created Time | SOHCTI | P 6 0 | No | HHMMSS |
| Created By | SOHCID | P 5 0 | No | School user number |
| Updated Date | SOHUDT | P 8 0 | No | YMD; converted to DMY for display |
| Updated Time | SOHUTI | P 6 0 | No | HHMMSS |
| Updated By | SOHUID | P 5 0 | No | CHAINed to SCHUSR.SCHNUM for name |

**SGMOPD -- Opening Hrs Details (UNIQUE; PF staged)**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | 3A | Yes (K1) | References SGMOPH.SOPCOD |
| Day Code | SOPDAY | 1A | Yes (K2) | SZDAYC table |
| Start Time | SOPSTI | P 4 0 | Yes (K3) | HHMM; 0800-2100 |
| End Time | SOPETI | P 4 0 | No | HHMM; 0800-2200, >= start |
| Opening Hour Type | SOPTYP | 1A | No | SOPTYP table |
| (no audit fields) | n/a | n/a | n/a | No created/updated fields |

**SGMOPN -- Operation Hr Master (UNIQUE; PF staged)**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | P 3 0 | Yes (K1) | |
| Operation Hr Start Date | STREDT | P 8 0 | Yes (K2) | YMD |
| Operation Hr End Date | STRNDT | P 8 0 | No | 0 = open-ended |
| Opening Hr Code | SOPCOD | 3A | No | FK to SGMOPH; disabled pre-delete check in SGM534 |
| Closing Hr Code | SCLCOD | 3A | No | FK to SGMCLH |
| Audit | SOPCDT/SOPCTI/SOPCID, SOPUDT/SOPUTI/SOPUID | P 8 0 / P 6 0 / P 5 0 | No | |

**SCHUSR -- School User Master (UNIQUE; PF staged):** SCHNUM (P 5 0, K), SCHNAM (30A), SCHPAS (12A),
audit fields. **MENUCTL:** definition NOT staged for these programs; CTLCTR (40A) / CTLSCR (78A)
per display-file usage; chained on key 1.

### 11.2 KSC502 files

**KSCKLD -- KIOSK Class Schedule (PF staged; key KSCSTR, KSCSTD, KSCRVD, KSCCSN, KSCCSU):** store
code, publish date (<= run date to upload), remove date (> run date; forced to run date when
ended), course code, course unit, course unit number, peak flag, payment period, course type
('I'/'G'), schedule date, day, start/end times, KSCFEE (not read -- fee re-derived via GETFEE),
birth dates KSCBDF/KSCBDT (overridden by CMPBFD), class number, allocated/registered/balance
counts (DDS colhdg verbatim: 'Balance count' (sic)), status 'A'/'I', audit (updated fields stamped
on end). **KSCKLDL2 (LF):** select KSCSTS EQ 'A'; key store+course+unit+day+start+schedule date.

**KSCKSH -- Kiosk Class Schedule Header (PF staged; key KSHTRN, KSHCSN, KSHBDF):** store, course,
course description (SGCDSC), group birth-date From (key) / To, creation date/time/user.

**KSCKSD -- Kiosk Class Schedule Details (PF staged; key KSDTRN, KSDCSN, KSDDCD, KSDSTH, KSDENH,
KSDSDT):** store, course, unit, day, start/end times, payment period (= SFTMNU), Period Type
(KSDTYP label), Course Type (KSDCTY label), schedule date, class number (NOT in key -- duplicate
risk E-001), allocated/registered/reserve(=0)/available counts, GST rate, course fee w/o GST and
GST (x payment period), registration fee w/o GST and GST, deposit w/o GST and GST, birth dates,
creation and update audit (stamped identically -- files rebuilt each run).

**Reference files (not staged; fields as referenced):** SGMCLS (SCLSTS, SCLASD, SCLLST, SCLRES,
SCTCHC, audit), SGMCCA (SGAAFR, SGAATO), SGMCCTL1 (SGCNUM, SGCFTM, SGCDSC), SGMFTM (SFTCHC,
SFTMNU, SFTIND, SFTSTN), SGMCUF (SCFSDT, SCFEDT, SCFTUT, SCFFAC, SCFMSC, SCFASF), SGMCHG (SHGNUM,
SHTRNM, SHBSNM, SHGCNM, SHAMTA, SHGSDT, SHGEDT), SGMCCT (SGBNUM), OPTIONS (CTLQAL, CTLQNV),
MENUPRF (MENUSR), INVDAT/NEXTDATE (DATCUR).

### 11.3 SGM570 / SGM571 files (PF definitions NOT staged -- inferred from RPG/DDS usage)

**SGMDSH -- Discount Master (access UF E K A; key SDSCDE):**

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Discount Code | SDSCDE | Numeric (2,0) | Yes (primary) | CHAIN/SETLL/SETGT/READ/READP key |
| Discount Description | SDSDSC | Alphanumeric (40) | No | Mandatory |
| Short Name | SDSHRT | Alphanumeric (4) | Key of logical SGMDSHL1 | Uniqueness enforced by app (ERR,5) |
| Student Type | SDSSTY | Alphanumeric (2) | No | Code table 'SDSSTY' |
| Authorised User Group | SDSUSR | Alphanumeric (1) | No | Code table 'SDSUSR'; 'E'/'H' gate |
| Created Date/Time/By | SDSCDT, SDSCTI, SDSCID | P 8 0 / P 6 0 / P 5 0 | No | Set at WRITER |
| Last Updated Date/Time/By | SDSUDT, SDSUTI, SDSUID | P 8 0 / P 6 0 / P 5 0 | No | Set at UPDAT; SDSUID chains SCHUSR |

**SGMDSD -- Discount Details (access UF E K A; key SDSCDE + SDSLVF via KLIST KEYS1):** Discount
Code SDSCDE (K1), Discount Level From SDSLVF (K2, may be 0 since change 090910), Discount Level To
SDSLVT (validated >= Level From, non-overlapping), Discount Rate SDSRAT (> 0, <= 100). Types
inferred: Numeric (2,0) / (2,0) / (2,0) / (5,2).

**SGMDSHL1 -- logical on SGMDSH (IF E K; output format RSGMDSH RENAMED):** keyed on SDSHRT;
CHAIN for uniqueness; RSGMDSH used for UPDAT/DELET (mixed access paths to the same physical file).
**MENUCTL, SCHUSR, EDUUSR, HRDUSR:** not staged for this module; CHAIN by key 1 / SDSUID /
INNUMB respectively; EDUUSR/HRDUSR key is a 50-char user-number field (name not staged).

### 11.4 SGM607 files

**SGMOPN -- Operation Hr Master (PF staged):** STRNUM (3S 0, K1), STREDT (8 0, K2, YMD), STRNDT
(8 0, 0 = open-ended), SOPCOD (3A, FK SGMOPH), SCLCOD (3A, FK SGMCLH), audit SOPCDT/SOPCTI/
SOPCID/SOPUDT/SOPUTI/SOPUID. **SGMOPH / SGMCLH:** as 11.1 (SGMCLH: SCLCOD K, SCLDSC 40A, audit
SLH*/SLH*). **TBLSTR (staged):** STRNUM (K), STRNAM (30A), ~48 other fields not referenced.
**MENUCTL (staged, 10 lines):** CTLNAM (40A, key inferred), CTLCTR, CTLSHT, CTLSCR (78A), CTLUS1-5.
**MENUPRF (staged, 11 lines):** MENPRF (10A, K), MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP, MENUSR
(5 0, source of INUSR#).

### 11.5 Unified ERD (reused from `S1-S6_Combined-ERD.md`)

The compliant business-term erDiagram from the ERD deliverable is embedded verbatim below
(placeholder status: inline mermaid block; .jpg not rendered).

#### EMBEDDED: Unified erDiagram (from S1-S6_Combined-ERD.md, Section 3)

```mermaid
erDiagram
    "Opening Hours Header" {
        string SOPCOD PK "Opening Hour Code"
        string SOPDSC "Description"
        int SOHCDT "Created Date YMD"
        int SOHCTI "Created Time"
        int SOHCID FK "Created By school user number"
        int SOHUDT "Updated Date YMD"
        int SOHUTI "Updated Time"
        int SOHUID FK "Updated By school user number"
    }
    "Opening Hours Detail" {
        string SOPCOD PK "Opening Hour Code"
        string SOPDAY PK "Day Code"
        int SOPSTI PK "Start Time HHMM"
        int SOPETI "End Time HHMM"
        string SOPTYP "Opening Hour Type"
    }
    "Day Code Table" {
        string DayCode PK "Valid day code, table SZDAYC"
        string DayDescription "Day description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "Opening Hour Type Table" {
        string TypeCode PK "Valid type code, table SOPTYP"
        string TypeDescription "Type description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "School Operation Hour" {
        int STRNUM PK "School Number"
        int STREDT PK "Operation Start Date YMD"
        int STRNDT "Operation End Date YMD, zero means open ended"
        string SOPCOD FK "Opening Hour Code"
        string SCLCOD FK "Closing Hour Code"
        int SOPCDT "Created Date"
        int SOPCTI "Created Time"
        int SOPCID FK "Created By JDA user number"
        int SOPUDT "Updated Date"
        int SOPUTI "Updated Time"
        int SOPUID FK "Updated By JDA user number"
    }
    "Closing Hour Header" {
        string SCLCOD PK "Closing Hour Code"
        string SCLDSC "Description"
        int SLHCDT "Created Date"
        int SLHCID FK "Created By"
        int SLHUDT "Updated Date"
        int SLHUID FK "Updated By"
    }
    "School" {
        int STRNUM PK "Store or School Number"
        string STRNAM "School Name"
    }
    "School User" {
        int SCHNUM PK "User Number"
        string SCHNAM "User Name"
        string SCHPAS "User Password"
    }
    "EDU User Group Membership" {
        int UserNumber PK "User Number, name and type inferred per analysis"
        string UserName "User Name"
    }
    "HRD User Group Membership" {
        int UserNumber PK "User Number, name and type inferred per analysis"
        string UserName "User Name"
        string SupervisorFlag "Staff, Supervisor or Manager level"
    }
    "Discount Master" {
        int SDSCDE PK "Discount Code"
        string SDSDSC "Description"
        string SDSHRT UK "Short Name, unique via short name index"
        string SDSSTY FK "Student Type"
        string SDSUSR FK "Authorised User Group, E or H"
        int SDSCDT "Created Date"
        int SDSCID FK "Created By school user number"
        int SDSUDT "Updated Date"
        int SDSUID FK "Updated By school user number"
    }
    "Discount Detail" {
        int SDSCDE PK "Discount Code"
        int SDSLVF PK "Discount Level From, zero allowed"
        int SDSLVT "Discount Level To"
        decimal SDSRAT "Discount Rate"
    }
    "Student Type Code Table" {
        string StudentType PK "Valid student type code, table SDSSTY"
        string Description "Type description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "User Group Code Table" {
        string UserGroup PK "Valid user group code, table SDSUSR"
        string Description "Group description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "Kiosk Course Schedule" {
        string KSCSTR PK "Store Code"
        string KSCSTD PK "Publish Date"
        string KSCRVD PK "Remove Date"
        string KSCCSN PK "Course Code"
        string KSCCSU PK "Course Unit"
        int KSCCRU FK "Course Unit Number"
        string KSCPEK "Peak Flag"
        int KSCPYP "Payment Period"
        string KSCCTY "Course Type, I or G"
        string KSCDTE "Schedule Date"
        string KSCDAY "Day of Week"
        int KSCSTM "Start Time"
        int KSCETM "End Time"
        int KSCCLS FK "Class Number"
        int KSCALC "Allocated Count"
        int KSCRGC "Registered Count"
        int KSCBLC "Balance Count"
        string KSCSTS "Record Status, A active or I inactive"
    }
    "Kiosk Schedule Header" {
        string KSHTRN PK "Store Number"
        string KSHCSN PK "Course Code"
        string KSHBDF PK "Birth Date From, group minimum"
        string KSHBDT "Birth Date To, group maximum"
        string KSHCDS "Course Description"
        int KSHCCM FK "Creation By user value"
    }
    "Kiosk Schedule Detail" {
        string KSDTRN PK "Store Number"
        string KSDCSN PK "Course Code"
        string KSDDCD PK "Day Code"
        int KSDSTH PK "Start Time"
        int KSDENH PK "End Time"
        string KSDSDT PK "Schedule Date"
        string KSDCSU "Course Unit"
        int KSDCLS "Class Number, not in primary key"
        int KSDBLC "Available Count"
        decimal KSDCSA "Course Fee without GST"
        decimal KSDCGS "Course Fee GST"
        decimal KSDRGA "Registration Fee without GST"
        decimal KSDDPA "Deposit without GST"
        string KSDBDF "Birth Date From"
        string KSDBDT "Birth Date To"
        int KSDCCM FK "Creation By user value"
    }
    "Class" {
        int ClassNumber PK "Class Number, key field name not stated in analysis"
        string ClassStatus "A active"
        string ClassActualStartDate "YYYYMMDD"
        int LastBillingMonth "YYYYMM"
        int ReservedCount "Released when a schedule is ended"
        string FeeTermCode FK "Passed to billing month computation"
    }
    "Course" {
        int CourseUnitNumber PK "Course Unit Number, key field name not stated in analysis"
        int AgeFrom "Age range lower bound"
        int AgeTo "Age range upper bound"
    }
    "Course Control" {
        int SGCNUM PK "Course Number"
        string SGCFTM FK "Fee Term Code"
        string SGCDSC "Course Description"
    }
    "Fee Term" {
        int SFTCHC PK "Fee Term Code"
        int SFTMNU "Number of Months Charge"
        string SFTIND "Charges Indicator, C continue or O once in comments only"
        string SFTSTN "Starting Month"
    }
    "Course Unit Fee" {
        int CourseUnitNumber PK "Course Unit Number, key field name not stated in analysis"
        int StoreNumber PK "Store Number, zero means all-store row"
        string PeakFlag PK "Peak Flag, key field name not stated in analysis"
        string SCFSDT "Fee Start Date, zero means open"
        string SCFEDT "Fee End Date, zero treated as 99999999"
        decimal SCFTUT "Tuition Fee"
        decimal SCFFAC "Additional Fee 1"
        decimal SCFMSC "Additional Fee 2"
        decimal SCFASF "Additional Fee 3"
    }
    "Charge" {
        int SHGNUM PK "Charge Number"
        int SHTRNM PK "Store Number, zero means all-store row"
        int SHBSNM PK "Base Number"
        int SHGCNM PK "Course Number"
        decimal SHAMTA "Charge Amount"
        string SHGSDT "Effective Start Date"
        string SHGEDT "Effective End Date, zero treated as 99999999"
    }
    "Course Base" {
        int CourseNumber PK "Course Number, key field name not stated in analysis"
        int SGBNUM "Base Number"
    }
    "School Option" {
        int OptionCode PK "Question or Option Number, key field name not stated in analysis"
        string CTLQAL "Alpha Value, GST codes"
        int CTLQNV "Numeric Value, registration fee and deposit charge number"
    }
    "Menu User Profile" {
        string MENPRF PK "AS/400 User Profile"
        int MENUSR "JDA User Number, source of audit user value"
    }
    "Opening Hours Header" ||--o{ "Opening Hours Detail" : "code owns many day time slots"
    "Opening Hours Detail" }o--|| "Day Code Table" : "day code validated active"
    "Opening Hours Detail" }o--|| "Opening Hour Type Table" : "type code validated active"
    "Opening Hours Header" }o--|| "School User" : "created and updated by school user"
    "School Operation Hour" }o--|| "Opening Hours Header" : "references opening hour code"
    "School Operation Hour" }o--|| "Closing Hour Header" : "references closing hour code"
    "School Operation Hour" }o--|| "School" : "school number validated"
    "School Operation Hour" }o..|| "Menu User Profile" : "audit user number from profile"
    "Discount Master" ||--o{ "Discount Detail" : "code owns non overlapping level ranges"
    "Discount Master" }o--|| "School User" : "updated by school user"
    "Discount Master" }o--|| "Student Type Code Table" : "student type validated"
    "Discount Master" }o--|| "User Group Code Table" : "authorised user group validated"
    "Discount Master" }o..o{ "EDU User Group Membership" : "group E records gated to EDU members"
    "Discount Master" }o..o{ "HRD User Group Membership" : "group H records gated to HRD members"
    "Kiosk Course Schedule" ||--o| "Kiosk Schedule Detail" : "active in window row uploads at most one detail"
    "Kiosk Schedule Header" ||--o{ "Kiosk Schedule Detail" : "store and course group"
    "Kiosk Course Schedule" }o--|| "Class" : "class number"
    "Kiosk Course Schedule" }o--|| "Course" : "course unit number"
    "Kiosk Course Schedule" }o--|| "Course Control" : "course code gate"
    "Kiosk Course Schedule" }o--|| "Course Unit Fee" : "fee effective on schedule date, store row then all store row"
    "Course" ||--o{ "Course Unit Fee" : "fee rows per course unit, inferred"
    "Course Control" }o--|| "Fee Term" : "fee term code gate"
    "Class" }o--|| "Fee Term" : "fee term code for billing month"
    "Kiosk Schedule Detail" }o..|| "Charge" : "deposit amount via option 8252 charge number"
    "Course Base" }o..|| "Charge" : "base lookup support, not exercised from KSC502"
    "Kiosk Schedule Detail" }o..|| "School Option" : "fee, GST and deposit parameters sourced at run time"
    "Kiosk Schedule Header" }o..|| "Menu User Profile" : "audit user value derived at run time"
```

---

## 12. Data Flow

### 12.1 SGM534

| From | To | Data | Mechanism |
|---|---|---|---|
| Caller / 400 user profile | SGM534CL -> SGM580 | 400 user ID | RTVUSRPRF parm |
| SGM580 | SGM534 | School user number (INNBR) | CL parameter |
| Operator keyboard | SGM534 | WOPCOD, WOPDSC, commands | SCRN1/SCRN2 (SGM534FM) |
| SGM534 | SGMOPH | Header record read/write/delete | SGMOPH (UF E K A) |
| SGM534 | SGMOPD | Detail records (cascade delete only) | SGMOPD via RSGMOPD-format LF |
| SGM534 | SCHUSR | Read SOHUID -> WOHUIT name | CHAIN |
| SGM534 | DAT507 | DMY<->YMD conversions | CALL |
| SGM534 | SGM547 / SGM535 / SBMPGM->SGM536 | Search selection / detail maintenance / print submission | CALL PARM |

### 12.2 SGM535

| From | To | Data | Mechanism |
|---|---|---|---|
| SGM534 (Cmd 04) or SGM535CL | SGM535 | Opening hour code (blank or valid) | CALL PARM |
| Operator keyboard | SGM535 | WOPCOD, WOPDAY, WOPSTI, WOPETI, WOPTYP | SCRN1/SCRN2 |
| SGM535 | SGMOPD | Time-slot detail write/update/delete | SGMOPD (UF E K A) |
| SGM535 | SGMOPH | Read description | CHAIN |
| SGM535 | TBLF03 / TBLF04 | '?' first valid code; TBLYN validity + descriptions | CALL |
| SGM535 | DEV500 | Lock contention prompt (PGMNAM/FILNAM/CMD01/WRNMSG) | CALL; DEV500 -> DEV504CL (not staged) |
| SGM535 | SGM547/SGM548/SBMPGM->SGM536 | Code search / detail search / print | CALL |

### 12.3 KSC502 (batch)

| From | To | Data | Mechanism |
|---|---|---|---|
| NEXTDATE (via OVRDBF INVDAT) | DAT508 -> KSC502 | Run date DDMMYYYY -> SYSDAT YYYYMMDD | CALL |
| OPTIONS 7503/9396 | GETGST -> KSC502 | GST rates GSTRAT/DGSTRA | CALL (GETGST not staged) |
| OPTIONS 8202/8252 | KSC502 | Registration fee XKDRGA/XKDRGS; deposit charge WDEPC | READ |
| KSCKLDL2 (select A) | KSC502 | Active schedule rows | SETLL/READ loop |
| KSC502 | KSCKSH / KSCKSD | Rebuilt header/detail rows | DELETE-ALL then WRITER (unforced) |
| KSC502 | KSCKLD (via UPDCLD) | Deactivation stamps KSCSTS/KSCBLC/KSCRVD | UPDATR |
| KSC502 | SGMCLS (via UPDCLD) | Release reserved count SCLRES | UPDATR |
| KSC502 | SPM576 / SPM744 | Billing month recompute / deposit fee | CALL (return parameters) |
| KSC502 | MENUPRF/MENUSR | INUSR# audit value | CHAIN |

### 12.4 SGM570

| From | To | Data | Mechanism |
|---|---|---|---|
| SGM580 | SGM570 | School user number | CL PARM |
| EDUUSR / HRDUSR | SGM570 | Group membership -> *IN68/*IN67/*IN66 | CHAIN |
| SGM570 | SGMDSH | Master record write/update/delete | WRITER/UPDAT via RSGMDSD-format SGMDSHL1 |
| SGM570 | SGMDSD | Cascade delete of details | SETLL/READE/DELET |
| SGM570 | SGMDSHL1 | Short-name uniqueness check | CHAIN by SDSHRT |
| SGM570 | SCHUSR | Updated-by name | CHAIN |
| SGM570 | TBLF03/TBLF04 | '?' resolution; validity + descriptions | CALL |
| SGM570 | SGM572 / SGM571 / SGM574CL | Group-filtered search / detail maintenance / print | CALL |

### 12.5 SGM571

| From | To | Data | Mechanism |
|---|---|---|---|
| SGM570 (Cmd 04/add continuation) or SGM571CL | SGM571 | User number + discount code (0 from CLP) | CALL PARM |
| SGM571 | SGMDSD | Detail write/update/delete via KEYS1 (SDSCDE, SDSLVF) | WRITER/UPDAT RSGMDSD/DELET |
| SGM571 | SGMDSH | Read-only header load | CHAIN |
| SGM571 | TBLF04 | Description lookup (no TBLF03 use) | CALL |
| SGM571 | DEV500 | Lock prompt ('SGM571'/'SGMDSD', ERR,4) | CALL |
| SGM571 | SGM572/SGM573/SGM574CL | Code search / details search / print | CALL |

### 12.6 SGM607

| From | To | Data | Mechanism |
|---|---|---|---|
| SGM607CL | SGM607 | School # 0, start date 0 (no auth) | CALL PARM |
| MENUPRF | SGM607 | INUSR# audit value | CHAIN |
| TBLSTR | SGM607 | School name WTRNAM | CHAIN by WTRNUM |
| SGM607 | SGMOPN | Operation-hour record write/update/delete | WRITE/UPDATR/DELET (key STRNUM+STREDT) |
| SGM607 | SGMOPH / SGMCLH | Opening/closing descriptions | CHAIN |
| SGM607 | SGM612/SGM547/SGM549 | Operation-hours search / opening search / closing search | CALL |
| SGM607 | SGM525 / DAT506 / DAT507 | Calendar-date check / year-range check / date conversions | CALL |
| SGM607 | SBMPGM -> SGM613CL | Print submission (placeholder stub) | CALL |

---

## 13. User Interface Analysis

### 13.1 SGM534FM (110 lines)

- Format SCRN1: opening hour code entry, banner (CTLCTR), command line (F-key mapping: Cmd 01
  Return KA, Cmd 03 Search KC, Cmd 04 Mtd Details KD, Cmd 05 Print KE, Cmd 07 Accept KG), roll
  keys 88/89.
- Format SCRN2: description entry (40 chars), created/updated audit display (date converted to DMY,
  updated-by name from SCHUSR), commands Cmd 01 / Cmd 24 Delete / Cmd 07.
- Error area: ERROR message field + *IN21/*IN22 indicator control (RI/PC flash-protect).
- File-level: DSPSIZ(24 80 *DS3), REF(*LIBL/TBLBYR), CHGINPDFT(CS), MSGLOC(24), PRINT keyword
  (effect on a display file: unable to determine from source code).

### 13.2 SGM535FM (134 lines)

- SCRN1: opening hour code (displayed from SGM534 context), day code, start time; Cmd 01/02/03/05/
  07 + roll keys. SCRN2: end time, opening hour type; Cmd 01/24/07.
- DDS anomaly: line 113 places 'Opening Hour Type:' at row 13 col 11 overlapping the
  'End Time.........:' literal (see Section 22, O-011).

### 13.3 KSC502

- NO display file (confirmed batch). No UI. Output is database rows only.

### 13.4 SGM570FM (135 lines)

- SCRN1: discount code entry, description display, Cmd 01/02/04/05/07/09 + roll keys.
- SCRN2: description, short name, student type ('?' supported), authorised user group ('?'
  supported), audit display; Cmd 01/24/07; *IN22-*IN25 field flags.
- KEEP and BLINK keywords present (reverse blink on rejected fields).

### 13.5 SGM571FM (130 lines)

- SCRN1: discount code + level from entry/search, Cmd 01/02/03/05/07 + roll keys.
- SCRN2: level to, discount rate; Cmd 01/24/07; *IN23/*IN24 field flags.

### 13.6 SGM607FM (140 lines, member SGM607FMCF)

- SCRN1: school code/name, operation hour start date, search/commands (Cmd 01/02/05/07, roll
  keys); *IN21/*IN22 field flags.
- SCRN2: opening hour code + description (Cmd 02 search SGM547), closing hour code + description
  (Cmd 03 search SGM549), operation hour end date (optional), audit display; Cmd 01/24/07;
  *IN24/*IN25 field flags.

---

## 14. Reports

| Report | Program | Mechanism | Content | Staged |
|---|---|---|---|---|
| Opening hours listing (header + details) | SGM534/SGM535 Cmd 05 | SBMPGM -> SGM536 (BIDEVPGM device) | SGM536RP.prtf print output of SGMOPH/SGMOPD | SGM536.rpg + SGM536RP.prtf staged; SBMPGM not staged |
| Discount master / details print | SGM570/SGM571 Cmd 05 | SGM574CL (print controller) | Unable to determine from source code (SGM574CL not staged) | Not staged |
| School operation hours print | SGM607 Cmd 05 | SBMPGM -> SGM613CL | SGM613CL.clp is a 4-line placeholder stub | Placeholder only |
| KSC502 | -- | No printer file | Batch upload only; no report | n/a |

---

## 15. External Interfaces

### 15.1 SGM534CL / SGM534

- IBM i commands: RTVUSRPRF (CLP).
- Program calls: SGM580 (auth), DATE10/DAT507 (dates), SGM547 (search), SGM535 (details),
  SBMPGM (print submission -> SGM536).
- Files: SGMOPH, SGMOPD, SCHUSR, MENUCTL, SGMOPN (declared, disabled reference only).
- No external (non-IBM i) interface.

### 15.2 SGM535CL / SGM535

- Program calls: DATE10, SGM547, SGM548, TBLF03, TBLF04, DEV500, SBMPGM.
- Files: SGMOPH (R), SGMOPD (R/W/U/D), MENUCTL (R).
- No external interface.

### 15.3 KSC502CL / KSC502

- The kiosk-side consumer of KSCKSH/KSCKSD is OUTSIDE the staged source: Unable to determine from
  source code how the rebuilt files are downloaded/used by the kiosk.
- OVRDBF INVDAT -> NEXTDATE is the only environment coupling in the CLP.
- Batch caller/trigger of KSC502CL: Unable to determine from source code.
- Calls: DAT508, DAT507, DATGET, DATCHG, DAT512 (placeholders), GETGST (not staged), SPM744,
  SPM576, DATE06 (not staged).
- Files: 13 access paths across KSCKLD/KSCKSH/KSCKSD (owned) and SGMCLS/SGMCCA/SGMCCTL1/SGMFTM/
  SGMCUF/OPTIONS/MENUPRF (read or update).

### 15.4 SGM570CL / SGM570

- Calls: DATE10, DAT507, DEV500, TBLF03, TBLF04, SGM572, SGM571, SGM574CL, SGM580 (CLP).
- Files: SGMDSH, SGMDSD, SGMDSHL1, SCHUSR, EDUUSR, HRDUSR, MENUCTL (definitions not staged).

### 15.5 SGM571CL / SGM571

- Calls: DATE10, DEV500, TBLF04, SGM572, SGM573, SGM574CL, SGM580 (CLP).
- Files: SGMDSD, SGMDSH (R), EDUUSR, HRDUSR, MENUCTL (definitions not staged).

### 15.6 SGM607CL / SGM607

- Calls: DATE10, DAT507, DAT506, SGM525, SGM612, SGM547, SGM549, DEV500, SBMPGM (-> SGM613CL
  placeholder).
- Files: SGMOPN (owned), SGMOPH, SGMCLH, TBLSTR, MENUCTL, MENUPRF.

---

## 16. Error Handling

### 16.1 SGM534 -- verbatim error messages (message table ERR)

| ID | Indicator | Text (verbatim, typos preserved) |
|---|---|---|
| ERR,1 | *IN21 | `Opening hour code is required.` |
| ERR,2 | *IN22 | `Opening hour description is required.` |
| ERR,3 | *IN21 | `Opening hour code does not exist.` |
| ERR,4 | -- | `Opening hour code exist in sch operation hour table.` (UNREACHABLE -- disabled block only) |

### 16.2 SGM535 -- verbatim error messages

| ID | Indicator | Text (verbatim, typos preserved) |
|---|---|---|
| ERR,1 | *IN21 | `Opening hour code is required.` |
| ERR,2 | *IN21 | `Opening hour code does not exist.` |
| ERR,3 | *IN22 | `Day code is required.` |
| ERR,4 | *IN22 | `Openign hour code is not valid.` (typo "Openign" preserved) |
| ERR,5 | *IN23 | `Start time is required.` |
| ERR,6 | *IN23 | `Start time must between 0800 to 2100.` |
| ERR,7 | *IN24 | `End time is required.` |
| ERR,8 | *IN24 | `End time must between 0800 to 2200.` |
| ERR,9 | *IN24 | `End time must greater than start time.` |
| ERR,10 | *IN25 | `Opend hour type is not valid.` (typo "Opend" preserved) |
| ERR,11 | *IN25 | `Opening hour type is required.` |
| ERR,12 | (DEV500) | `Determine who is using subject no. before pressing Cmd 05` (lock prompt) |

Note: ERR,4 fires for an invalid DAY code although the text says "Openign hour code"; ERR,10/11
appear transposed relative to their blank-vs-invalid conditions (blank -> ERR,10, invalid ->
ERR,11 per source order). Texts quoted verbatim as found.

### 16.3 KSC502 -- NO error handling

- No *PSTATUS monitors, no message subroutines, no error messages anywhere in KSC502, KSC502CL,
  SPM576 or SPM744. All validation failures result in silent skips, zeros, or file deletions.
  A job abort (e.g. duplicate key on unforced WRITER) leaves KSCKSH/KSCKSD partially rebuilt with
  NO automatic recovery.

### 16.4 SGM570 -- verbatim error messages

| ID | Indicator | Text (verbatim) |
|---|---|---|
| ERR,1 | *IN21 | `Discount code is required.` |
| ERR,2 | *IN21 | `Discount code does not exist.` |
| ERR,3 | *IN22 | `Description is required.` |
| ERR,4 | *IN23 | `Short name is required.` |
| ERR,5 | *IN23 | `Short name already exist.` |
| ERR,6 | *IN24 | `Student type is required.` |
| ERR,7 | *IN24 | `Student type is not valid.` |
| ERR,8 | *IN25 | `Authorised user group is required.` |
| ERR,9 | *IN25 | `Authorised user group is not valid.` |
| ERR,10 | (DEV500) | `Record is in use. Press F key or press Cmd 01 to cancel.` |
| ERR,11 | *IN25 | `You are not authorised to maintain Education user group discount.` |
| ERR,12 | *IN25 | `You are not authorised to maintain Human Resource user group discount.` |
| ERR,13 | *IN21 | `You are not authorised to view this discount.` |

### 16.5 SGM571 -- verbatim error messages

| ID | Indicator | Text (verbatim) |
|---|---|---|
| ERR,1 | *IN21 | `Discount code is required.` |
| ERR,2 | *IN21 | `Discount code does not exist.` |
| ERR,4 | (DEV500) | `Record is in use. Press F key or press Cmd 01 to cancel.` |
| ERR,5 | *IN23 | `Level To is required.` |
| ERR,6 | *IN23 | `Level To must be greater than or equal to Level From.` |
| ERR,7 | *IN24 | `Discount rate is required.` |
| ERR,8 | *IN24 | `Discount rate must be between 1 to 100.` |
| ERR,9 | *IN22 | `Level From overlap with existing level range.` |
| ERR,10 | *IN23 | `Level To overlap with existing level range.` |
| ERR,11 | *IN21 | `Record no longer exists. Press Enter to continue.` |

Note: ERR,3 is defined in the message table but unreachable (Level From validation commented out
by change 090910 "Allow from level is 0").

### 16.6 SGM607 -- verbatim error messages

| ID | Indicator | Text (verbatim) |
|---|---|---|
| ERR,1 | *IN21 | `School code is required.` |
| ERR,2 | *IN21 | `School code does not exist.` |
| ERR,3 | *IN22 | `Start date is required.` |
| ERR,4 | *IN22 | `Start date is not valid.` |
| ERR,5 | *IN23 | `Opening hour code does not exist.` |
| ERR,6 | *IN24 | `Closing hour code does not exist.` |
| ERR,7 | *IN25 | `End date is not valid.` |
| ERR,8 | *IN25 | `End date must be greater than or equal to start date.` |
| ERR,9 | (DEV500) | `Record is in use. Press F key or press Cmd 01 to cancel.` |

DAT506 raises its own year-range message (text owned by DAT506; *IN22/*IN25 set by SGM607).

---

## 17. Security

### 17.1 Authorization model (as staged)

| Program | CLP Auth | Mechanism | School user number passed to RPG |
|---|---|---|---|
| SGM534CL | YES | SGM580 USRGRP='SCH' MINLVL=1 PRGNM='SGM534' | &INNBR from SGM580 |
| SGM535CL | NO | None -- trusts caller context (SGM534 Cmd 04 path) | Blank code only |
| KSC502CL | NO | None (batch; trigger unknown) | n/a (no parameters) |
| SGM570CL | YES | SGM580 USRGRP='SCH' MINLVL=1 PRGNM='SGM570' | &INNBR |
| SGM571CL | YES | SGM580 USRGRP='SCH' MINLVL=1 PRGNM='SGM571' | &INNBR |
| SGM607CL | NO | None | 0 (school # passed to RPG as data) |

### 17.2 SGM580 detail (staged, 149 lines)

Reads MENUPRF by the 400 user profile to find the school user (MENUSR); verifies SCHUSR exists,
user access level (SCHUAL) and program access level (SCHPAL); returns school user number in
&INNBR and 'OK'/'NO' in &CANCOD. Internal logic per its own source.

### 17.3 Data-level authorization (SGM570/SGM571)

EDUUSR/HRDUSR membership sets *IN68/*IN67/*IN66 at program start. SGM570 enforces group checks at
three points (Cmd 04 gate ERR,13; save-time ERR,11/12; SGM572 search filter). SGM571 reads the
tables but imposes NO group restriction of its own -- a user reaching SGM571 directly via
SGM571CL is authorized only by SGM580 'SGM571' program access.

### 17.4 Audit trail

All interactive mains stamp created/updated date-time-user from DATE10/DAT507/TTIME and the school
user number; SGM607 uses INUSR# from MENUPRF (0 when missing). KSC502 stamps audit fields with
INUSR# (possibly 0) on every rebuilt row and every deactivation.

### 17.5 Passwords / sensitive data

SCHUSR holds SCHPAS (password field) -- read only as part of SCHUSR structure; not processed by
these programs. No other sensitive handling in staged source.

### 17.6 SECURITY GAP -- SGM607

SGM607CL performs NO authorization (no SGM580/GETUSR). Any user with call authority to SGM607 can
maintain school operation hours for ANY school number typed on SCRN1 (school code validated only
against TBLSTR, not against the caller's school). Whether menu-level or external controls
compensate: Unable to determine from source code.

### 17.7 SECURITY GAP -- SGM535CL and KSC502CL

SGM535CL has no auth (acceptable only if the menu system never exposes SGM535CL directly --
Unable to determine from source code). KSC502CL, as a batch program with no auth, wipes and
rebuilds two files; any user who can CALL or SBMJOB it can trigger a full rebuild -- Unable to
determine from source code whether library/public authority restricts this.

---

## 18. Program Call Hierarchy

### 18.1 SGM534 tree

```mermaid
flowchart TD
    A[SGM534CL] --> B[RTVUSRPRF]
    A --> C[SGM580]
    A --> D[SGM534]
    D --> E[DATE10]
    D --> F[DAT507]
    D --> G[SGM547]
    D --> H[SGM535]
    D --> I[SBMPGM]
    I --> J[SGM536 batch print]
```

### 18.2 SGM535 tree

```mermaid
flowchart TD
    A[SGM535CL] --> B[SGM535]
    C[SGM534 Cmd 04] --> B
    B --> D[DATE10]
    B --> E[SGM547]
    B --> F[SGM548]
    B --> G[TBLF03]
    B --> H[TBLF04]
    B --> I[DEV500]
    B --> J[SBMPGM]
    J --> K[SGM536 batch print]
```

### 18.3 KSC502 tree

```mermaid
flowchart TD
    A[KSC502CL] --> B[OVRDBF INVDAT to NEXTDATE]
    A --> C[KSC502]
    C --> D[DAT508]
    C --> E[DAT507]
    C --> F[DATGET placeholder]
    C --> G[DATCHG placeholder]
    C --> H[DAT512 placeholder]
    C --> I[GETGST not staged]
    C --> J[SPM744]
    C --> K[SPM576]
    C --> L[DATE06 not staged]
```

### 18.4 SGM570 tree

```mermaid
flowchart TD
    A[SGM570CL] --> B[RTVUSRPRF]
    A --> C[SGM580]
    A --> D[SGM570]
    D --> E[DATE10]
    D --> F[DAT507]
    D --> G[TBLF03]
    D --> H[TBLF04]
    D --> I[DEV500]
    D --> J[SGM572]
    D --> K[SGM571]
    D --> L[SGM574CL not staged]
```

### 18.5 SGM571 tree

```mermaid
flowchart TD
    A[SGM571CL] --> B[RTVUSRPRF]
    A --> C[SGM580]
    A --> D[SGM571]
    D --> E[DATE10]
    D --> F[TBLF04]
    D --> G[DEV500]
    D --> H[SGM572]
    D --> I[SGM573]
    D --> J[SGM574CL not staged]
```

### 18.6 SGM607 tree

```mermaid
flowchart TD
    A[SGM607CL] --> B[SGM607]
    B --> C[DATE10]
    B --> D[DAT507]
    B --> E[DAT506]
    B --> F[SGM525]
    B --> G[SGM612]
    B --> H[SGM547]
    B --> I[SGM549]
    B --> J[DEV500]
    B --> K[SBMPGM]
    K --> L[SGM613CL placeholder]
```

---

## 19. Component Dependency Diagram

Combined component graph (PLACEHOLDER -- not rendered; see Section 21):

```mermaid
flowchart TD
    subgraph CL Controllers
        CL1[SGM534CL]
        CL2[SGM535CL]
        CL3[KSC502CL]
        CL4[SGM570CL]
        CL5[SGM571CL]
        CL6[SGM607CL]
    end
    subgraph Auth Utilities
        AUTH[SGM580]
        AUTH2[GETUSR not used by this set]
    end
    subgraph Main Programs
        P1[SGM534]
        P2[SGM535]
        P3[KSC502]
        P4[SGM570]
        P5[SGM571]
        P6[SGM607]
    end
    subgraph Display Files
        D1[SGM534FM]
        D2[SGM535FM]
        D4[SGM570FM]
        D5[SGM571FM]
        D6[SGM607FM]
    end
    subgraph Own Data Files
        F1[SGMOPH PF]
        F2[SGMOPD PF]
        F3[KSCKSH KSCKSD PFs]
        F4[SGMDSH SGMDSD PFs]
        F5[SGMOPN PF]
    end
    subgraph Shared Utilities
        U1[DATE10 DAT507 DAT508]
        U2[TBLF03 TBLF04 not staged]
        U3[DEV500]
        U4[SBMPGM not staged]
    end
    subgraph Search and Print Callees
        S1[SGM547 SGM548 SGM549 SGM612 SGM525]
        S2[SGM572 SGM573]
        S3[SGM536]
        S4[SGM574CL not staged]
        S5[SGM613CL placeholder]
    end
    CL1 --> AUTH
    CL1 --> P1
    CL2 --> P2
    P1 -.-> P2
    CL3 --> P3
    CL4 --> AUTH
    CL4 --> P4
    CL5 --> AUTH
    CL5 --> P5
    P4 -.-> P5
    CL6 --> P6
    P1 --> D1
    P2 --> D2
    P4 --> D4
    P5 --> D5
    P6 --> D6
    P1 --> F1
    P1 --> F2
    P2 --> F1
    P2 --> F2
    P3 --> F3
    P4 --> F4
    P5 --> F4
    P6 --> F5
    P1 --> U1
    P2 --> U2
    P4 --> U1
    P4 --> U2
    P5 --> U2
    P6 --> U1
    P1 --> S1
    P2 --> S1
    P4 --> S2
    P5 --> S2
    P6 --> S1
    P1 --> U4
    P2 --> U4
    P6 --> U4
    U4 --> S3
    U4 --> S5
    P4 --> S4
    P5 --> S4
    P3 --> S6[SPM576 SPM744]
```

---

## 20. Logical Architecture

- **Presentation layer:** two-format 24x80 DSPF screens (SCRN1 select/search, SCRN2 maintain),
  indicator-driven field flags (*IN21-*IN25), reverse-blink rejection feedback, MSGLOC(24)
  message subfile. KSC502 has none.
- **Control layer:** CL controllers performing authorization (SGM580) and parameter resolution;
  in-program TAG/GOTO state machines with indicator semantics (*IN51 new-record, *IN55 roll,
  *IN98 record locked, *IN99 not found).
- **Business layer:** validation against code tables (TBLF03/TBLF04), tentative-write/rollback
  consistency (write-then-complete patterns), cascade deletes (SGM534, SGM570), group security
  (SGM570/571), truncate-and-rebuild batch (KSC502).
- **Data layer:** IBM i physical files via externally described PFs/LFs, record locking
  (CHAIN locking, UNLCK), alternate access paths for delete/update (RSGMOPD, RSGMDSD,
  RSGMDSD/SGMDSHL1).
- **Integration surface:** batch print submission (SBMPGM), kiosk file handoff (KSCKSH/KSCKSD --
  consumer outside staged source), NEXTDATE date-file override (OVRDBF).

---

## 21. Diagram Index

| Fig | Section | Type | Subject | Status |
|---|---|---|---|---|
| fig1 | 5.1 | flowchart TD | SGM534 process flow | PLACEHOLDER -- inline mermaid, not rendered |
| fig2 | 5.2 | flowchart TD | SGM535 process flow | PLACEHOLDER -- inline mermaid, not rendered |
| fig3 | 5.3 | flowchart TD | KSC502 batch process flow | PLACEHOLDER -- inline mermaid, not rendered |
| fig4 | 5.4 | flowchart TD | SGM570 process flow | PLACEHOLDER -- inline mermaid, not rendered |
| fig5 | 5.5 | flowchart TD | SGM571 process flow | PLACEHOLDER -- inline mermaid, not rendered |
| fig6 | 5.6 | flowchart TD | SGM607 process flow | PLACEHOLDER -- inline mermaid, not rendered |
| fig7 | 18.1 | flowchart TD | SGM534 call hierarchy | PLACEHOLDER -- inline mermaid, not rendered |
| fig8 | 18.2 | flowchart TD | SGM535 call hierarchy | PLACEHOLDER -- inline mermaid, not rendered |
| fig9 | 18.3 | flowchart TD | KSC502 call hierarchy | PLACEHOLDER -- inline mermaid, not rendered |
| fig10 | 18.4 | flowchart TD | SGM570 call hierarchy | PLACEHOLDER -- inline mermaid, not rendered |
| fig11 | 18.5 | flowchart TD | SGM571 call hierarchy | PLACEHOLDER -- inline mermaid, not rendered |
| fig12 | 18.6 | flowchart TD | SGM607 call hierarchy | PLACEHOLDER -- inline mermaid, not rendered |
| fig13 | 19 | flowchart TD | Combined component dependency graph | PLACEHOLDER -- inline mermaid, not rendered |
| fig14 | 11.5 | erDiagram | Unified entity-relationship diagram (business terms) | PLACEHOLDER -- reused from S1-S6_Combined-ERD.md, not rendered |

All mermaid blocks comply: ASCII only, no question marks in labels, no parentheses in labels,
`flowchart TD` with `-->` edges (erDiagram for the ERD).

---

## 22. Technical Observations

Numbered observations from the source analyses (E-### = risk/error observation; O-### = other
observation). All texts derive strictly from staged source.

### 22.1 Cross-program

- O-020: All six programs share the TAG/GOTO cycle pattern with EXFMT screens; SGM534/535/607 use
  indicator ranges *IN21-*IN25 for field-level error flags; SGM570/571 use *IN21-*IN25 likewise.
- O-021: The tentative-write/rollback pattern recurs in four programs (SGM535 placeholder slot,
  SGM570 add-mode header, SGM571 two-phase detail write, SGM607 create-then-rollback) -- a record
  is WRITER'd/WRITE'n before completion and DELET'd if the operator cancels with Cmd 01. This
  leaves transient rows visible to other jobs (no hold on insert).
- O-022: Staging gaps -- see Appendix A for the full inventory: SGMDSH/SGMDSD/SGMDSHL1/RSGMDSH/
  EDUUSR/HRDUSR (SGM570/571), SGM607-owned reference PFs beyond SGMOPN/SGMOPH, MENUCTL for
  SGM534/535/570/571, KSC502 has no DSPF (confirmed batch), SBMPGM/GETGST/DATE06 not staged,
  DATGET/DATCHG/DAT512 are 4-line placeholders, SGM613CL is a 4-line placeholder stub,
  TBLF03/TBLF04/DEV504CL/SGM574CL not staged.

### 22.2 SGM534

- O-001: Pre-delete usage check against SGMOPN exists only as a DISABLED source block (lines
  157-167, change marker 03125); ERR,4 is unreachable in the active source -- deleting a header
  cascades to details with no check that the code is still in use in school operation hours.
- O-002: DO/ENDDO imbalance in the disabled block (DO without matching ENDDO as staged); the
  block is not executed so no runtime impact, but the source will not compile as-is.
- O-003: SGM534 declares SGMOPN (DISK, IF, K) with no active reference -- leftover from the
  disabled block.
- O-004: Cmd 04 passes two parameters to SGM535 but SGM535's PLIST consumes only one; the second
  (OUTCD1) is written by SGM534 but never read by SGM535.
- O-005: File-level PRINT keyword on a display file (SGM534FM) -- effect unable to determine from
  source code.

### 22.3 SGM535

- O-006: Write-then-complete placeholder: a new time slot is written with zero end time and blank
  type before SCRN2; an abandoned session (Cmd 01) deletes it, but a job abort between WRITER and
  completion leaves a half-filled SGMOPD row.
- O-007: Save path has no ELSE branch -- if the re-CHAIN does not find the record (concurrent
  delete), nothing happens and the operator stays on SCRN2 with no message.
- O-008: Cmd 03 detail search passes OUTCD4 blank, so the SGM548 search is NOT limited to the
  single opening hour code; a selection from another code loads into the session.
- O-009: Message texts contain typos preserved verbatim: "Openign hour code is not valid."
  (ERR,4, actually a day-code message) and "Opend hour type is not valid." (ERR,10, actually the
  blank-type message; invalid type raises ERR,11 "Opening hour type is required." -- transposed).
- O-010: Lock prompt text "Determine who is using subject no. before pressing Cmd 05" is
  generic DEV500 wording, not SGM535-specific.
- O-011: SGM535FM line 113 label overlap: 'Opening Hour Type:' at row 13 col 11 overlaps the
  'End Time.........:' literal; runtime display unable to determine from source code.

### 22.4 KSC502

- E-001: Unforced WRITER on KSCKSD whose key (KSDTRN, KSDCSN, KSDDCD, KSDSTH, KSDENH, KSDSDT)
  OMITS class number -- two active schedules with same store/course/unit/day/start/schedule-date
  but different classes collide with an unhandled duplicate-key job abort mid-rebuild.
- E-002: Truncate-and-rebuild with no error handling: after DELETE-ALL, any abort leaves
  KSCKSH/KSCKSD empty or partial with no recovery path in staged source.
- E-003: No journaling/commitment control loop visible in staged source (transaction boundary
  unable to determine from source code).
- E-004: UPDCLD infinite-loop risk: SPM576 as staged has all payment-branch computation commented
  out and returns next billing month 0 unless SCLLST > 0 and >= WSTRYM; for classes with SCLLST =
  0 (or below class start YM) the `DOW XCLLST < WSTRYM` re-call loop cannot terminate.
- E-005: IF/ENDIF imbalance as staged (main loop and CMPBFD) -- the source will not compile as
  staged; behaviour of the gate conditions described here follows the intended logic per comments
  (change 280324/291124).
- O-012: KSC502.rpg has NO D-spec section as staged -- field definitions inferred from M-spec/
  usage only.
- O-013: CMPBFD birth-date cap test uses WMTH instead of WMTH4 -- probable typo.
- O-014: KSC502 does not read KSCFEE; fee is fully re-derived from SGMCUF/SPM744, so a manual
  KSCFEE correction on KSCKLD is silently overwritten in the upload output.
- O-015: Audit fields on KSCKSH/KSCKSD are stamped identically for created/updated on every run
  (files are rebuilt, not merged).

### 22.5 SGM570

- O-016: GETNO computes the next code as max+1 or 1 (READP on SGMDSHL1); if the last code was
  deleted, GETNO can re-issue an existing... no -- it issues max+1 from the remaining records, so
  code reuse after deleting the highest code is possible only when that code no longer exists;
  concurrent add sessions can collide on the same new code (no unique-key handling observed).
- O-017: Add-mode header rollback: on accept, SGM571 is called for details; if no detail row was
  created (CHAIN SGMDSD indicator 58), the just-written header is DELET'd -- but the header row
  was already visible (locked) to other jobs between WRITER and DELET.
- O-018: ERR,13 blocks viewing a discount of a group the operator does not belong to; however
  SGM572's group filter (ZUSRTY) is the only search guard -- Cmd 07/04 gate by CHAIN, so the
  check exists at both points.
- O-019: SGMDSHL1 (short-name logical) is used for BOTH uniqueness checks and as the access path
  for UPDAT/DELET (RSGMDSD renamed format) -- mixed use of the same logical is valid but means
  short-name uniqueness is enforced application-side only (no unique index evidence in staged
  source).

### 22.6 SGM571

- O-023: SGM571CL contains a stale comment "Opening Hours Details Maintenance" (copy/paste
  remnant from a sibling module); &CLNUM declared unused.
- O-024: Level From = 0 is legal (validation commented out, change 090910 "Allow from level is
  0"); ERR,3 therefore unreachable.
- O-025: New-record overlap scan (ERR,9) uses SETLL/READE from the code's start; the own-record
  exclusion in the update-path scan (ERR,10) compares WDSLVF <> SDSLVF -- for a record being
  updated with Level From 0 and another record also at Level From 0, exclusion logic may misfire
  (edge case; unable to determine from source code whether duplicates at 0 can occur).
- O-026: Update path: if the record vanished between display and update (concurrent Cmd 24 in
  another session), ERR,11 informs the operator and returns to SCR01.

### 22.7 SGM607

- O-027: WOPUIT (Last Updated By name) is ONLY ever MOVEL*BLANKS -- no SCHUSR lookup unlike
  SGM534; only the numeric WOPUID displays on screen.
- O-028: Security gap: no authorization anywhere (see Section 17.6).
- O-029: End date 0 means open-ended; WTRNDT = 0 bypasses the ">= start date" check by design
  (VTRNDT = 0 branch sets WTRNDT = 0 without ERR,8).
- O-030: Opening/closing code validation uses blank/zero-then-miss chains: a manually typed but
  invalid code that is NOT blank/zero is never re-validated at Cmd 07 (only search selections
  guarantee existence).
- O-031: PRINT submits SGM613CL via SBMPGM, but SGM613CL.clp is a 4-line placeholder stub --
  print output unable to determine from source code.
- O-032: MENUPRF miss sets INUSR# = 0, so audit rows can carry user 0 (no fallback to 400
  profile).

---

## Appendix A -- Dependency Inventory

### A.1 Dependency status by program (Available / Available (CTLSRC) / Available (MMSRC) / Not found)

Classification per repository rules: "Available" = source confirmed staged; "Not found" = not
staged in the module folder and not located in the staged local source set; placeholder = only a
stub exists.

**SGM534CL / SGM534**

| Dependency | Type | Status | Notes |
|---|---|---|---|
| SGM580 | RPG | Available | Auth check, 149 lines staged |
| DATE10 | RPG | Available | 34 lines staged |
| DAT507 | RPG | Available | 158 lines staged |
| SGM547 | RPG | Available | Search screen, 165 lines staged |
| SGM535 | RPG | Available | Detail maintenance, 404 lines staged |
| SBMPGM | CL/RPG | Not found | Batch print submitter; not staged |
| SGM536 | RPG | Available | Batch print program, 107 lines staged |
| SGM536RP | PRTF | Available | Printer file, 131 lines staged |
| SGMOPH / SGMOPD / SGMOPN | PF | Available | DDS staged (UNIQUE) |
| SCHUSR | PF | Available | DDS staged |
| MENUCTL | PF | Not found | Definition not staged for this module |

**SGM535CL / SGM535**

| Dependency | Type | Status | Notes |
|---|---|---|---|
| DATE10, DAT507, SGM547, SGM536 | RPG/PRTF | Available | As above |
| SGM548 | RPG | Available | Detail search, 214 lines staged |
| TBLF03, TBLF04 | RPG | Not found | Code-table programs not staged |
| DEV500 | RPG | Available | Lock prompt, 69 lines staged |
| DEV504CL | CL | Not found | Lock-holder finder called by DEV500; not staged |
| SBMPGM | CL/RPG | Not found | As above |
| SGMOPH / SGMOPD / MENUCTL | PF | Partial | SGMOPH/SGMOPD staged; MENUCTL not staged |

**KSC502CL / KSC502**

| Dependency | Type | Status | Notes |
|---|---|---|---|
| DAT508 | RPG | Available | 37 lines staged (reads INVDAT -> NEXTDATE) |
| DAT507 | RPG | Available | 158 lines staged |
| DATGET, DATCHG, DAT512 | RPG | Placeholder | 4-line stubs only; behaviour unable to determine from source code |
| GETGST | RPG | Not found | GST rate lookup; not staged |
| DATE06 | RPG | Not found | Date arithmetic; not staged |
| SPM576 | RPG | Available | 199 lines staged; computation commented out |
| SPM744 | RPG | Available | 151 lines staged |
| KSCKLD, KSCKLDL2 | PF/LF | Available | Staged |
| KSCKSH, KSCKSD | PF | Available | Staged |
| SGMCLS, SGMCCA, SGMCCTL1, SGMFTM, SGMCUF, SGMCHG, OPTIONS | PF | Not found | Reference files not staged in this module folder |
| MENUPRF, MENUCTL | PF | Not found | Not staged for this module |
| INVDAT / NEXTDATE | PF | Not found | Date files; NEXTDATE referenced only via OVRDBF |
| (no DSPF) | -- | Confirmed batch | KSC502 has no display file by design |

**SGM570CL / SGM570**

| Dependency | Type | Status | Notes |
|---|---|---|---|
| SGM580, DATE10, DAT507, DEV500 | RPG | Available | Staged |
| SGM572 | RPG | Available | Discount master search, 208 lines staged |
| SGM571 | RPG | Available | Detail maintenance, 412 lines staged |
| SGM574CL | CL | Not found | Print controller; not staged |
| TBLF03, TBLF04 | RPG | Not found | Not staged |
| SGMDSH, SGMDSD | PF | Not found | Definitions not staged; inferred from RPG/DDS usage |
| SGMDSHL1 (RSGMDSH) | LF | Not found | Not staged |
| SCHUSR, EDUUSR, HRDUSR, MENUCTL | PF | Not found | Not staged for this module |

**SGM571CL / SGM571**

| Dependency | Type | Status | Notes |
|---|---|---|---|
| SGM580, DATE10, DEV500 | RPG | Available | Staged |
| SGM572, SGM573 | RPG | Available | 208 / 215 lines staged |
| SGM574CL | CL | Not found | Not staged |
| TBLF04 | RPG | Not found | Not staged |
| SGMDSD, SGMDSH | PF | Not found | Definitions not staged |
| EDUUSR, HRDUSR, MENUCTL | PF | Not found | Not staged for this module |

**SGM607CL / SGM607**

| Dependency | Type | Status | Notes |
|---|---|---|---|
| DATE10, DAT507, DAT506, DAT505, DAT508 | RPG | Available | Staged (DAT506 71 lines) |
| SGM525 | RPG | Available | Calendar check, 54 lines staged |
| SGM612, SGM547, SGM549 | RPG | Available | 162 / 165 / 159 lines staged |
| DEV500 | RPG | Available | Staged |
| SBMPGM | CL/RPG | Not found | Not staged |
| SGM613CL | CL | Placeholder | 4-line stub; print output unable to determine from source code |
| SGMOPN, SGMOPH, SGMCLH | PF | Available | Staged |
| TBLSTR | PF | Available | Staged (99 lines) |
| MENUCTL, MENUPRF | PF | Available | Staged (10 / 11 lines) |
| SCHUSR | PF | Not found | Not staged for this module |

### A.2 Consolidated staging gaps (must-fix list for full verification)

1. Discount module PFs: SGMDSH, SGMDSD, SGMDSHL1 (RSGMDSD) -- field/key definitions inferred only.
2. EDUUSR / HRDUSR PF definitions -- key name and types inferred.
3. SGM607 reference set beyond SGMOPN/SGMOPH: SCHUSR (name lookup absent by design), MENUCTL
   staged only in the 08_ folder.
4. MENUCTL not staged for SGM534, SGM535, SGM570, SGM571, KSC502.
5. KSC502 reference PFs: SGMCLS, SGMCCA, SGMCCTL1, SGMFTM, SGMCUF, SGMCHG, OPTIONS, MENUPRF,
   INVDAT/NEXTDATE -- not staged.
6. SBMPGM (print submitter) not staged anywhere in the set.
7. TBLF03 / TBLF04 code-table programs not staged; TBLBYR (REF target of every DSPF) not staged.
8. DEV504CL (lock-holder finder, called by DEV500) not staged.
9. SGM574CL (discount print controller) not staged.
10. Placeholders only (4-line stubs): DATGET, DATCHG, DAT512, SGM613CL.
11. GETGST, DATE06 not staged.
12. KSC502 caller/trigger and kiosk consumer of KSCKSH/KSCKSD are outside the staged source.

---

## Appendix B -- Source Code Listing

Full fixed-format RPG/CL/DDS sources are too large to reproduce inline. Authoritative staged
locations and line counts (read these for line-level evidence; the `_analysis\` files carry the
line references cited throughout this document):

| Program | Staged source location | Main member | Lines |
|---|---|---|---|
| SGM534CL / SGM534 | `01_SOURCE_FILE_LOCAL\05_Opening_Hours_Administration\` | SGM534CL.clp / SGM534.rpg | 31 / 244 |
| SGM534FM | same | SGM534FM.dspf | 110 |
| SGMOPH / SGMOPD / SGMOPN / SCHUSR | same | *.pf | 11 / 10 / 15 / 12 |
| SGM535CL / SGM535 | same | SGM535CL.clp / SGM535.rpg | 10 / 404 |
| SGM535FM | same | SGM535FM.dspf | 134 |
| SGM547 / SGM548 / SGM536 | same | *.rpg (+ SGM547FM.dspf, SGM536RP.prtf) | 165 / 214 / 107 |
| KSC502CL / KSC502 | `01_SOURCE_FILE_LOCAL\KSC_Kiosk_Course_Schedule\` | KSC502CL.clp / KSC502.rpg | 9 / 556 |
| KSCKLD / KSCKLDL2 / KSCKSH / KSCKSD | same | *.pf / *.lf | 33 / 17 / 12 / 37 |
| SPM576 / SPM744 | same (+ `_SUBPROGRAMS\` date utils) | *.rpg | 199 / 151 |
| SGM570CL / SGM570 | `01_SOURCE_FILE_LOCAL\07_Student_Discount_Master\` | SGM570CL.clp / SGM570.rpg | 28 / 504 |
| SGM570FM | same | SGM570FM.dspf | 135 |
| SGM571CL / SGM571 | same | SGM571CL.clp / SGM571.rpg | 29 / 412 |
| SGM571FM | same | SGM571FM.dspf | 130 |
| SGM572 / SGM573 | same | *.rpg | 208 / 215 |
| SGM607CL / SGM607 | `01_SOURCE_FILE_LOCAL\08_School_Operation_Hours\` | SGM607CL.clp / SGM607.rpg | 11 / 431 |
| SGM607FM | same | SGM607FM.dspf (member SGM607FMCF) | 140 |
| SGMOPN / SGMOPH / SGMCLH / TBLSTR / MENUCTL / MENUPRF | same (SGMOPN/SGMOPH also in 05_ folder) | *.pf | 15 / 11 / 11 / 99 / 10 / 11 |
| SGM525 / SGM549 / SGM612 / DAT506 / DATE10 / DAT507 / DEV500 | same | *.rpg | 54 / 159 / 162 / 71 / 34 / 158 / 69 |
| SGM580 | 05_ / 07_ folders | SGM580.rpg | 149 |

Line-level evidence for every claim in this document is in:
`_analysis\SGM534_535.md` (971 lines), `_analysis\KSC502.md` (652 lines),
`_analysis\SGM570_571.md` (1474 lines), `_analysis\SGM607.md` (512 lines).

---

## Appendix C -- Prompt Version History

| Version | Date | Change |
|---|---|---|
| v1 | 2026-12-17 | Initial combined-document prompt (4 deliverables, staged-source-only rule, Business View v2 standard). |
| v2 | 2026-12-17 | CHECKPOINT.md locked decisions: one combined set of 4 docs for S No 1-6; output folder `01-06_Combined_S1_to_S6\`; deliverable order (ERD -> BR Wiki -> User Stories -> this spec, written LAST); analysis-first strategy with `_analysis\` files as the secured source of truth; inline mermaid placeholders only (no .jpg rendering); ASCII only. |
| v3 | 2026-12-17 | Assembly resume: re-read all 4 analyses and 3 sibling docs; this document assembled in sequential passes with sibling content EMBEDDED (User Stories into Section 1.4, BR Wiki Sections 4 and 6 into Sections 8 and 9, ERD erDiagram into Section 11.5). |

---

## Appendix D -- Program Call Matrix

Rows = caller, columns = callee. X = CALL PGM / operation.

| Caller | SGM580 | DATE10 | DAT507 | DAT508 | DAT506 | DATGET/ DATCHG/ DAT512 | GETGST | SGM547 | SGM548 | SGM549 | SGM612 | SGM525 | SGM535 | SGM571 | SGM572 | SGM573 | SGM574CL | SGM536 | SGM613CL | SPM576 | SPM744 | TBLF03 | TBLF04 | DEV500 | DEV504CL | SBMPGM | SGM534 | SGM535 | KSC502 | SGM570 | SGM571 | SGM607 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| SGM534CL | X | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| SGM534 | | X | X | | | | | X | | | | | X | | | | | | | | | | | | | X | X | | | | | |
| SGM535CL | | | | | | | | | | | | | | | | | | | | | | | | | | | | X | | | | |
| SGM535 | | X | | | | | | X | X | | | | | | | | | | | | | X | X | X | | X | | | | | | |
| SGM547 | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| SGM548 | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| KSC502CL | | | | | | | | | | | | | | | | | | | | | | | | | | | | | X | | | |
| KSC502 | | | X | X | | X | X | | | | | | | | | | | | | X | X | | | | | | | | | | | |
| SPM576 | | | X | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| SPM744 | | | X | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| SGM570CL | X | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| SGM570 | | X | X | | | | | | | | | | | X | X | | X | | | | | X | X | X | | X | | | | | | |
| SGM571CL | X | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | X | |
| SGM571 | | X | | | | | | | | | | | | | X | X | X | | | | | | X | X | | | | | | | | |
| SGM607CL | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | X |
| SGM607 | | X | X | | X | | | X | | X | X | X | | | | | | | | | | | | X | | X | | | | | |
| SGM580 | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | | |
| DEV500 | | | | | | | | | | | | | | | | | | | | | | | | | X | | | | | | | |

Notes:
- SGM534 Cmd 04 calls SGM535 (cross-program, dashed in Section 18.2); SGM570 add-mode calls
  SGM571 (Section 18.4).
- SGM536/SGM613CL are reached only via SBMPGM batch submission (not a direct CALL from the mains).
- SGM574CL and DEV504CL targets not staged; membership inferred from call sites.
- SGM547/SGM548/SGM549/SGM612/SGM525/SGM572/SGM573 are search subfile programs; their own
  internal calls are out of scope for this matrix.
- SGM580 is called only from CL controllers (CLP rows), never from the RPG mains.

---

**END OF DOCUMENT** -- S1-S6_Combined_Complete_Functional_Specification.md (deliverable 4 of 4)