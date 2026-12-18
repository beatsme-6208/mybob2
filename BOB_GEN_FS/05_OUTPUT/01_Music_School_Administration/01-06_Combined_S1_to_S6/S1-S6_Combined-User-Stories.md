# Yamaha Music (Asia) -- AS/400 School Administration System
## User Stories -- S No 1-6 Combined Module Set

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

## 1. Story Map

The six programs support three business capabilities and one automated capability:

| Capability | What it delivers | Stories | Programs |
|---|---|---|---|
| Opening Hours Administration | Define opening hour codes with day/time slots, then use them for school operation periods | S1-1 .. S1-6 | SGM534CL, SGM535CL |
| Kiosk Schedule Upload | Automatically rebuild the kiosk course-schedule upload files and deactivate expired schedules | S2-1 .. S2-5 | KSC502CL (batch) |
| Student Discount Administration | Define discount masters per student type and authorised user group, with level-range discount detail lines | S3-1 .. S3-8 | SGM570CL, SGM571CL |
| School Operation Hours | Assign opening and closing hour codes to a school over a date range | S4-1 .. S4-5 | SGM607CL |

Cross-cutting concerns: operator access control and audit trail; search/print support utilities; concurrent-user handling; security and staging gaps.

---

## 2. How to Access This Module

### 2.1 Per-program entry table

| S No | Menu / Program Name | Option on menu | Called program (entry point) | What it opens | Access authorisation (as found in staged source) |
|---|---|---|---|---|---|
| 1 | Opening Hour Code Maintenance | Unable to determine from source code (menu entry not in staged source) | SGM534CL | Two-panel screen: "Opening Hours Header Maintenance" | YES -- school-user check, group SCH, minimum level 1, for program SGM534 (SGM580) |
| 2 | Opening Hour Information | Unable to determine from source code | SGM535CL | Two-panel screen: "Opening Hours Detail Maintenance" | NO authorisation check in SGM535CL; relies on caller (typically entered via SGM534, Cmd 04 = Mtd Details) |
| 3 | Upload KIOSK Schedule | Unable to determine from source code | KSC502CL | No screen -- non-interactive batch job; run date taken from the NEXTDATE date file | NO authorisation check in KSC502CL; the caller of KSC502CL (scheduler or menu) is not staged -- unable to determine from source code |
| 4 | Discount Master Maintenance | Unable to determine from source code | SGM570CL | Two-panel screen: "Discount Master Maintenance" | YES -- school-user check, group SCH, minimum level 1, for program SGM570 (SGM580) |
| 5 | Discount Details Maintenance | Unable to determine from source code | SGM571CL | Two-panel screen: "Discount Details Maintenance" | YES -- school-user check, group SCH, minimum level 1, for program SGM571 (SGM580) |
| 6 | School Operation Hours Maintenance | Unable to determine from source code | SGM607CL | Two-panel screen: "School Operation Hour Maintenance" | NO -- no authorisation check found in SGM607CL (security gap; see Known Gaps) |

### 2.2 Secondary programs (search / print) opened from within the screens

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

## 3. Epics and User Stories

### Epic 1: Opening Hours Administration (SGM534CL, SGM535CL)

Define reusable opening hour codes -- each code holds one or more day/time slots -- so that school operation periods can reference them.

---

#### Story S1-1 -- Create and maintain opening hour codes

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

#### Story S1-2 -- Maintain opening hour time-slot details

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

#### Story S1-3 -- Print the opening hours listing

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

### Epic 2: Kiosk Schedule Upload (KSC502CL -- batch)

A non-interactive batch job that rebuilds the kiosk course-schedule upload files and deactivates expired schedules. There is no screen; the "user" is the operations/scheduling staff who schedule and monitor the run.

---

#### Story S2-1 -- Schedule and run the nightly kiosk schedule upload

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

#### Story S2-2 -- Automatic deactivation of expired kiosk schedules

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

#### Story S2-3 -- Fee and GST computation for uploaded schedule rows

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

#### Story S2-4 -- Eligible birth-date ranges on uploaded rows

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

#### Story S2-5 -- Rebuild the kiosk schedule course-list headers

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

### Epic 3: Student Discount Administration (SGM570CL, SGM571CL)

Define discount masters (per student type and authorised user group) and their level-range discount detail lines. Access is split by operator user group (EDU / HRD).

---

#### Story S3-1 -- Create and maintain discount master records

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

#### Story S3-2 -- Maintain discount detail lines (level ranges and rates)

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

#### Story S3-3 -- Search discount codes and detail lines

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

#### Story S3-4 -- Print the discount files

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

### Epic 4: School Operation Hours (SGM607CL)

Assign opening and closing hour codes to a school over a date range; these records consume the codes maintained in Epic 1.

---

#### Story S4-1 -- Create and maintain school operation hour records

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

#### Story S4-2 -- Search and page through school operation hour records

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

#### Story S4-3 -- Print the school operation hours file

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

## 4. Cross-Cutting Business Themes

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

## 5. Known Gaps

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

## 6. Modernisation Considerations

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

## Appendix: Verbatim Error Message Catalogue (quick reference)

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