# S No 1-6 Combined -- Business Rules Wiki

**Project:** Yamaha Music (Asia) AS/400 Reverse Engineering -- Music School Administration
**Scope:** S No 1-6 of the manifest (Menu and Programs - 14122026 SCH - Fritz.csv), combined into one document set.
**Programs covered:**

| S No | Program | Menu Name | Business View |
|---|---|---|---|
| 1 | SGM534CL / SGM534 | Opening Hour Code Maintenance | Interactive green-screen maintenance of opening hours header records |
| 2 | SGM535CL / SGM535 | Opening Hour Information | Interactive green-screen maintenance of opening hours detail (time slot) records |
| 3 | KSC502CL / KSC502 | Upload KIOSK Schedule | Non-interactive batch upload that rebuilds the KIOSK class schedule files |
| 4 | SGM570CL / SGM570 | Discount Master Maintenance | Interactive green-screen maintenance of discount master records |
| 5 | SGM571CL / SGM571 | Discount Details Maintenance | Interactive green-screen maintenance of discount detail (level range / rate) records |
| 6 | SGM607CL / SGM607 | School Operation Hours Maintenance | Interactive green-screen maintenance of school operation hour records |

**Content basis:** staged local source only (BOB_GEN_FS\01_SOURCE_FILE_LOCAL\). No AS/400 files were downloaded -- there is no live connection. All statements are grounded in the four source-grounded analysis extracts under `_analysis\`. Where the source does not allow a determination, the document says so.

**Language note (Business View v2):** business names only. No RPG field names, no indicators, no opcodes, no line numbers. Error messages are quoted VERBATIM (including original typos and grammar) but their triggers are described in business terms.

---

## 1. System Overview

This combined area of the Yamaha Music (Asia) JDA school administration system manages four business themes across six programs:

1. **Opening Hours** -- A reusable library of opening hours. An **Opening Hour Code** identifies a set of opening hours; its **Opening Hours Header** record carries the code and description; **Opening Hours Detail** records carry individual time slots (day, start time, end time, opening hour type). The header and detail are maintained interactively (SGM534 / SGM535).
2. **School Operation Hours** -- Each school (store) has **School Operation Hour** records that bind a date range (start date, optional end date) to one Opening Hour Code and one Closing Hour Code. Maintained interactively (SGM607). The Closing Hour Header is a reference file; no closing-hours maintenance program is in this scope.
3. **KIOSK Course Schedule Upload** -- A non-interactive batch program (KSC502) that deactivates expired or ineligible KIOSK course schedules and then wipes and rebuilds two KIOSK upload files (a course-list header and a class-slot detail) from the KIOSK schedule master. No screens are involved.
4. **Student Discounts** -- A **Discount Master** record defines a discount (description, short name, student type, authorised user group). **Discount Details** records give non-overlapping level ranges with a discount rate per level (SGM570 / SGM571). Access is controlled by a two-group model: Education (EDU) users and Human Resource Development (HRD) users, each restricted to discount records carrying their own group.

Cross-cutting patterns visible in the source:

- **Authorisation gate at CL entry.** Four of the six entry controllers (Opening Hour Code Maintenance, Discount Master Maintenance, Discount Details Maintenance) call the shared school-user authority check (SGM580, user group 'SCH', minimum access level 1) before starting the interactive program. Three programs have NO authorisation check in their staged entry controller: Opening Hour Information (SGM535CL), Upload KIOSK Schedule (KSC502CL), and School Operation Hours Maintenance (SGM607CL). See Section 9 and Section 11.
- **Tentative-write (create-then-rollback) pattern.** When a user starts a new record, the program writes a placeholder record immediately so the record can be locked, then completes it on the second screen. If the user backs out without accepting, the placeholder is deleted. This pattern appears in Opening Hours Detail, Discount Master, Discount Details, and School Operation Hours.
- **Record locking with a lock prompt.** Interactive maintenance locks records while editing; if another user holds the record, a shared lock prompt (DEV500) offers cancel or retry, and can identify the lock holder.
- **Audit stamping.** Most master files carry created/updated date-time-user stamps filled automatically from the system date/time and the resolved user number. Notable exception: Opening Hours Detail carries NO audit fields at all.
- **Code tables.** Day codes, opening hour types, student types and user groups are validated against code tables via shared lookup utilities; a '?' entry on some screens resolves to the first valid table value.

---

## 2. How to Access

All interactive programs are invoked from the JDA control-centre menu (menu control provides the system name and screen name shown in the screen banner). The manifest menu names are used here; the green-screen titles are quoted from the screens themselves.

| Menu Name (S No) | Entry Program | Green-Screen Title | Access Notes |
|---|---|---|---|
| Opening Hour Code Maintenance (1) | SGM534CL | 'Opening Hours Header Maintenance' | Requires school-user authorisation at entry (group 'SCH', minimum access level 1). Cmd 04 opens Opening Hour Information for the entered code. |
| Opening Hour Information (2) | SGM535CL | 'Opening Hours Detail Maintenance' | NO authorisation check in its own entry program (see Section 9). Also reached from Opening Hour Code Maintenance (Cmd 04), where the user is already authenticated. |
| Upload KIOSK Schedule (3) | KSC502CL | none -- no screen | Non-interactive batch upload. The caller of the batch controller is not staged; how it is scheduled or triggered is "Unable to determine from source code." |
| Discount Master Maintenance (4) | SGM570CL | 'Discount Master Maintenance - ' | Requires school-user authorisation at entry. Cmd 04 opens Discount Details Maintenance for the entered code. |
| Discount Details Maintenance (5) | SGM571CL | 'Discount Details Maintenance- ' | Requires school-user authorisation at entry. Also reached from Discount Master Maintenance (Cmd 04 and after adding a new master record). |
| School Operation Hours Maintenance (6) | SGM607CL | 'School Operation Hour Maintenance' (detail screen: 'School Operation Maintenance  -') | NO authorisation check in its own entry program (see Section 9). |

Common command keys on the interactive screens:

- Cmd 01 = Return (exit from the first screen; cancel/back out from the second screen).
- Cmd 02 / Cmd 03 = Search screens (opening hour code search, detail search, discount code search, discount details search, school operation hour search, opening/closing hour search -- varies by program).
- Cmd 04 = Mtd Details (from the first screen of Opening Hour Code Maintenance and Discount Master Maintenance).
- Cmd 05 = Print File (submits a batch print job).
- Cmd 07 = Accept (validate and save / load the record).
- Cmd 09 = Add rec (Discount Master Maintenance only).
- Cmd 24 = Delete (second screens only; shown only for existing records).
- Roll up / Roll down keys = page forward/backward through records with wrap-around at both ends.

---

## 3. User Stories (summary)

Full user stories are delivered in the companion document `S1-S6_Combined-User-Stories.md`. Summary epics:

1. **Epic: Manage the opening hours library** (SGM534, SGM535). As a school administrator, I want to define opening hour codes with descriptions and the day/time slots that belong to them, so that schools can be assigned consistent opening hours.
2. **Epic: Publish class schedules to the KIOSK** (KSC502). As an operations user, I want the KIOSK class schedule files refreshed automatically so that the KIOSK shows only current, published, capacity-available classes.
3. **Epic: Maintain student discounts by user group** (SGM570, SGM571). As an EDU or HRD user, I want to define discounts with level-based rates and keep each group's discounts separate, so that discounting is controlled per business function.
4. **Epic: Assign operation hours to schools over time** (SGM607). As a school administrator, I want to bind a school to opening and closing hour codes for a date range, so that each school's published operating hours change safely over time.

---

## 4. Business Rules

Rules are numbered BR-### restarting at each program; the program label is part of the heading. Each rule states the plain-English rule and its Pass/Fail impact.

### SGM534 -- Opening Hour Code Maintenance

## BR-001 [SGM534] -- Opening Hour Code is required

An Opening Hour Code must be entered before its details can be maintained (Mtd Details command) and before a header record can be accepted (Accept on the code-entry screen).
- **Pass:** processing continues to the requested function.
- **Fail:** the message "Opening hour code must be entered." is shown, the code field becomes required and protected, and the code-entry screen is redisplayed.

## BR-002 [SGM534] -- Code must already exist for detail maintenance

The Opening Hour Code used for Mtd Details must already exist in the opening hours header.
- **Pass:** Opening Hour Information (Opening Hours Detail Maintenance) is launched for that code.
- **Fail:** the message "Opening hour code is not valid." is shown and the code-entry screen is redisplayed.

## BR-003 [SGM534] -- Description is required to accept a header

A Description must be entered before a header record can be accepted.
- **Pass:** the header is saved (new record created, or existing record updated).
- **Fail:** the message "Description must be entered." is shown, the description field becomes required and protected, and the header screen is redisplayed.

## BR-004 [SGM534] -- Automatic audit stamping

Every update stamps the updated date (system date), updated time and updated-by (the school user resolved at entry). Every create additionally stamps the created date, time and user.
- **Pass:** the record carries a full creation/update audit trail.
- **Fail:** not applicable -- stamping is unconditional and cannot fail.

## BR-005 [SGM534] -- Deleting a header cascades to all its details

Deleting an Opening Hour Header also deletes every Opening Hours Detail (time slot) record carrying that code.
- **Pass:** header and all its time slots are removed together.
- **Fail:** not applicable -- the cascade is unconditional. **Business risk:** there is NO check that the code is still in use by any school's operation hours (see BR-006); deleting an in-use code orphans the reference in School Operation Hours.

## BR-006 [SGM534] -- Pre-delete usage check is DISABLED

The program header documents a check that "the school operation hour table" does not reference the code before delete. The check exists in the source only as a DISABLED block; in the active source the delete proceeds without it, and the associated message is unreachable.
- **Pass/Fail:** no pass/fail path exists in the active program. This is a deliberate (or at least inactive) safeguard and is recorded as a known risk in Section 11.

## BR-007 [SGM534] -- Audit user is the school user resolved at entry

The school user number resolved by the entry authority check is used as created-by / updated-by for all header writes.
- **Pass:** audit values identify the operator.
- **Fail:** the program never starts unless the authority check returns OK, so this cannot occur.

## BR-008 [SGM534] -- Roll keys page through codes with wrap-around

The roll up / roll down keys move forward/backward through existing opening hour codes, wrapping from the last code to the first and from the first to the last.
- **Pass:** the next/previous code loads on the code-entry screen.
- **Fail:** not applicable.

### SGM535 -- Opening Hour Information (Opening Hours Detail Maintenance)

## BR-001 [SGM535] -- Opening Hour Code is required and must exist

The opening hour code is required and must exist in the opening hours header before a detail (time slot) can be maintained.
- **Pass:** the header description is loaded and slot entry proceeds.
- **Fail:** "Opening hour code must be entered." (blank) or "Openign hour code is not valid." (does not exist -- typo is in the source) is shown; the code field becomes required and protected.

## BR-002 [SGM535] -- Day code is required and must be valid and active

A Day Code is required; it must be a valid AND active value in the day-code table. A '?' entry resolves to the first valid day code.
- **Pass:** the day description is displayed from the table.
- **Fail:** "Day code must be entered." (blank) or "Day code must between 1 to 7." (not valid/active -- grammar is in the source) is shown.

## BR-003 [SGM535] -- Start time is required and bounded

Start time is required and must be between 0800 and 2100 (both endpoints accepted).
- **Pass:** slot entry proceeds.
- **Fail:** "Start time must be entered." or "Start time must be between 0800 and 2100." is shown.

## BR-004 [SGM535] -- New time slots are written immediately as placeholders

When the combination of code + day + start time does not exist, a placeholder detail record (zero end time, blank type) is written immediately and locked, so the second screen can be completed. Uniqueness of the combination is enforced by the database key.
- **Pass:** the placeholder is locked and the end-time/type screen is shown.
- **Fail:** if the record is held by another user, the lock prompt is shown (see BR-009).

## BR-005 [SGM535] -- Backing out deletes the placeholder

Returning from the end-time/type screen without accepting a newly created record deletes the placeholder record.
- **Pass:** no incomplete time slot remains in the data.
- **Fail:** not applicable.

## BR-006 [SGM535] -- End time is required, bounded and must not precede the start time

End time is required, must be between 0800 and 2200, and must be greater than or equal to the start time.
- **Pass:** the time slot is saved.
- **Fail:** "End time must be entered.", "End time must be between 0800 and 2200." or "End time must be >= Start time." is shown.

## BR-007 [SGM535] -- Opening Hour Type is required and must be valid and active

The opening hour type is required and must be a valid AND active code in the type table; a '?' entry resolves to the first valid type code.
- **Pass:** the type description is displayed from the table.
- **Fail:** "Open hour type must be entered." or "Opend hour type is not valid." (typo is in the source) is shown.

## BR-008 [SGM535] -- Delete is available only for existing records, on the second screen

A detail record can only be deleted from the end-time/type screen, and the Delete command is offered only when an existing record is present.
- **Pass:** the existing time slot is deleted.
- **Fail:** for a new (not yet accepted) record the Delete command is not offered; backing out deletes the placeholder instead (BR-005).

## BR-009 [SGM535] -- Record-in-use prompt on lock conflict

If the target time slot is locked by another user, the shared lock prompt is shown with the message "Determine who is using subject no. before pressing Cmd 05" (the "subject no." wording is in the source). Cmd 01 on the prompt cancels; any other result retries the lock.
- **Pass (retry):** the lock may be acquired and the screen proceeds.
- **Fail (cancel):** the user returns to the code/day/start-time screen.

## BR-010 [SGM535] -- Descriptions always come from the code tables

Day and type descriptions shown on screen are always resolved from the code tables when the code is active.
- **Pass:** accurate descriptions are displayed.
- **Fail:** not applicable.

## BR-011 [SGM535] -- No audit trail on time slots

The opening hours detail file carries no created/updated audit fields and the program writes none. There is no record of who created or changed a time slot.
- **Pass/Fail:** always applies -- this is a data-governance limitation (Section 11).

### KSC502 -- Upload KIOSK Schedule (batch)

## BR-001 [KSC502] -- Upload window gate

Only KIOSK schedule records with a publish date on or before the run date, a remove date after the run date, and status 'A' (active) are uploaded.
- **Pass:** the record is processed into the upload files.
- **Fail:** the record is silently skipped -- the batch program has no error handling and produces no messages.

## BR-002 [KSC502] -- Full rebuild on every run

Both KIOSK upload files (schedule header and schedule detail) are cleared completely and rebuilt from scratch on every run.
- **Pass:** the upload files exactly mirror the current eligible master data.
- **Fail:** if the run aborts mid-way (an unhandled record error), the upload files are left partially rebuilt -- there is no rollback or restart guard. This is a business risk (Section 11).

## BR-003 [KSC502] -- Schedule ends when its class is missing or inactive

An active KIOSK schedule is ended (status set to inactive) when its class cannot be found, or the class is not active.
- **Pass:** schedule stays active and is eligible for upload.
- **Fail (condition met):** schedule is ended, audit fields stamped.

## BR-004 [KSC502] -- Schedule also ends on expiry or exhausted capacity

An active schedule is also ended when it is past its remove date, its balance count is zero, its computed balance (allocated minus registered) is zero, or its last billing month is before the class start year-month.
- **Pass:** schedule remains active.
- **Fail (condition met):** schedule is ended; the record's remove date is forced to the run date if it was still in the future, and its balance count is zeroed.

## BR-005 [KSC502] -- Reserved capacity is released when a schedule ends

When a schedule is ended and it carried a balance count, that count is released from the class's reserved count in the class master, and the class master is audit-stamped.
- **Pass:** capacity returns to the class pool for other schedules.
- **Fail:** not applicable.

## BR-006 [KSC502] -- Last billing month resolution

The last billing month is taken from the class master when it is greater than zero and not earlier than the class start year-month; otherwise it is re-computed iteratively until it reaches the class start year-month.
- **Pass:** the re-computed month satisfies the class start month and the schedule remains eligible.
- **Fail:** **infinite-loop risk** -- in the staged source the re-computation utility has its billing calculation commented out and always returns zero, so for classes with no valid last billing month the loop cannot terminate. Recorded as a critical technical/business risk (Section 11).

## BR-007 [KSC502] -- Eligible birth-date range is derived from the course age range

Birth Date From = class actual start date minus (upper age limit x 12) months; Birth Date To = class start minus (lower age limit x 12) months; month offsets are capped at 999 months; the day component is forced to the 1st. If the course upper age limit is 13 or more, Birth Date From is set to 0 (no lower age bound).
- **Pass:** the uploaded detail carries a usable age range for the KIOSK.
- **Fail:** if the course age range is zero or inverted, both birth dates remain 0 (no range) and the record is still uploaded with empty ranges.

## BR-008 [KSC502] -- Group header birth-date range is the extremes of its details

The header birth-date range for a store + course group is the minimum (From) and maximum (To) of the detail rows' birth-date ranges.
- **Pass:** one course-list header per store+course group carries the widest eligibility window.
- **Fail:** not applicable.

## BR-009 [KSC502] -- Course fee composition and store fallback

Course fee = tuition fee plus three additional fee components from the course unit fee row whose effective period contains the schedule date. A store-specific fee row is tried first; if none matches, the all-store row is used. A blank end date is treated as open-ended.
- **Pass:** the fee reflects the store's price list effective on the schedule date.
- **Fail:** if no fee row matches at all, the fee and its GST are written as zero -- silently, with no warning.

## BR-010 [KSC502] -- Fees scale by the fee term payment period

Course fee (with and without GST) is multiplied by the fee term number of months, so the uploaded amounts cover the whole payment period.
- **Pass:** KIOSK displays period totals.
- **Fail:** not applicable.

## BR-011 [KSC502] -- GST and statutory amounts come from system options

GST on course fee uses the rate for the system-option GST code 7503; GST on deposit uses the rate for option 9396; the registration fee comes from option 8202 (with the option-7503 GST rate); the deposit amount is the charge-table amount for the charge number in option 8252.
- **Pass:** fees and deposits are tax-consistent with the system options.
- **Fail:** a missing/zero option value flows through as zero amounts with no error.

## BR-012 [KSC502] -- Period and course type labels

Period Type shows the "Month" label when the payment period is 1, otherwise the second period label; Course Type shows the individual label for individual classes and the group label for group classes.
- **Pass:** human-readable labels are uploaded.
- **Fail:** the label layout itself is only partially visible in the staged source; exact label text is "Unable to determine from source code."

## BR-013 [KSC502] -- Available count derivation

The uploaded available count = allocated count minus registered count; the reserve count on the uploaded detail is always written as zero.
- **Pass:** KIOSK sees current availability.
- **Fail:** not applicable.

## BR-014 [KSC502] -- Missing masters cause silent skips

Records whose course control master or fee term master is missing are skipped, not uploaded.
- **Pass:** only fully-maintained classes reach the KIOSK.
- **Fail (condition met):** silent skip, no message (batch program has no error handling at all).

## BR-015 [KSC502] -- Run date is the NEXTDATE file date

The run's "current date" is taken from the NEXTDATE file (the standard date file is overridden to NEXTDATE by the batch controller), not necessarily the calendar date.
- **Pass:** uploads are evaluated against the business date.
- **Fail:** not applicable.

## BR-016 [KSC502] -- Audit user is the job user profile

Created/updated by is the job user id; when the user has no menu user profile, a value derived from the user-id mapping is used instead.
- **Pass:** batch activity is attributable.
- **Fail:** not applicable.

### SGM570 -- Discount Master Maintenance

## BR-001 [SGM570] -- Discount Code is the unique key

The Discount Code uniquely identifies the discount master record; all maintenance is keyed on it.
- **Pass:** record located and loaded.
- **Fail:** a non-existent or missing code produces "Discount code must be entered." (blank) or "Discount code is not valid." (not found).

## BR-002 [SGM570] -- Short Name is unique across all records

The Short Name must be unique across ALL master records.
- **Pass:** the record saves.
- **Fail:** "Short name must be entered." (blank) or "Short name already exist in other record." (already used by another record).

## BR-003 [SGM570] -- Student Type and Authorised User Group must be valid table codes

Student type and authorised user group must be valid values in their code tables.
- **Pass:** descriptions display from the tables.
- **Fail:** "Student type must be entered." / "Student type is not valid." / "Authorised user group must be entered." / "Authorised user group is not valid."

## BR-004 [SGM570] -- Record access is restricted by authorised user group

A master record whose authorised user group is 'E' (Education) can only be viewed/maintained by an EDU user; 'H' (HRD) only by an HRD user. The check applies both when opening details (Cmd 04) and at the Accept gate.
- **Pass:** the record loads for maintenance.
- **Fail:** "You are not authorised user for this discount code." is shown and the select screen is redisplayed.

## BR-005 [SGM570] -- An operator may not assign a group they do not belong to

An operator who is not in the EDU group cannot set 'E' as the authorised user group, and one not in the HRD group cannot set 'H'.
- **Pass:** the record saves with the chosen group.
- **Fail:** "This user group is only for EDU user." or "This user group is only for HRD user."

## BR-006 [SGM570] -- New Discount Codes are allocated as highest existing code + 1

A new discount code is the highest existing code + 1, or 1 if the file is empty.
- **Pass:** the next code is allocated and the add screen opens.
- **Fail:** not applicable.

## BR-007 [SGM570] -- Deleting a master cascades to all details

Deleting a master record also deletes every detail record with the same discount code.
- **Pass:** master and all its level-range details are removed together.
- **Fail:** not applicable -- the cascade is unconditional.

## BR-008 [SGM570] -- New master record rolls back on cancel

A new header record written at record-load time is deleted (rolled back) if the user returns from the maintenance screen without accepting.
- **Pass:** no empty master records accumulate.
- **Fail:** not applicable.

## BR-009 [SGM570] -- An added master without details is removed

In add mode, after the discount-details screen is invoked for the new code, if no detail record was created the just-created header record is deleted. A discount master cannot exist without at least one detail.
- **Pass:** the master remains only when the operator committed at least one detail.
- **Fail (no detail created):** the header is silently removed and the operator is returned to add mode for the next code.

## BR-010 [SGM570] -- Automatic audit stamping

Created date/time/user are stamped at write; last-updated date/time/user are stamped at update. The screen shows the last-updated user's name resolved from the school user master.
- **Pass:** full audit trail; friendly "Last Updated By" display.
- **Fail:** not applicable.

## BR-011 [SGM570] -- '?' resolves to the first valid code

Entering '?' in the student type or user group field substitutes the first valid code from the code table; if the table is empty the previous value is retained.
- **Pass:** a valid code is auto-filled.
- **Fail:** not applicable.

## BR-012 [SGM570] -- Search is filtered to the operator's group

The discount code search is filtered to the operator's group: an HRD user searches 'H' records, an EDU user searches 'E' records, a user in both searches all; a user in neither group searches with no type filter.
- **Pass:** the search list contains only the operator's group (or all, for dual-group users).
- **Fail:** non-matching records are not listed.

## BR-013 [SGM570] -- Entry requires school-user authorisation

Access requires the shared school-user authority check (group 'SCH', minimum access level 1) at entry; if the check does not return OK the program never starts.
- **Pass:** SGM570 starts with the resolved school user number.
- **Fail:** the program ends immediately (the authority utility displays its own messages).

### SGM571 -- Discount Details Maintenance

## BR-001 [SGM571] -- Detail key is Discount Code + Level From

The detail record key is the combination of discount code and level from; all lookups and navigation use this two-part key.
- **Pass:** the exact level band is located.
- **Fail:** a missing/blank discount code produces "Discount code must be entered." or "Discount code is not valid."

## BR-002 [SGM571] -- Level To must be at least Level From

Level To must be entered and must be greater than or equal to Level From.
- **Pass:** the level band is accepted.
- **Fail:** "Discount level to must be entered." or "Discount Level to must be >= level from."

## BR-003 [SGM571] -- Discount Rate is bounded to 0 < rate <= 100

The discount rate must be entered and must be greater than 0 and less than or equal to 100.
- **Pass:** the rate is accepted.
- **Fail:** "Discount rate must be entered." or "Discount rate must be >0 and <= 100."

## BR-004 [SGM571] -- Level ranges must not overlap

Level ranges for the same discount code must not overlap: a new Level From may not fall inside an existing (Level From, Level To) range for the same code, and an updated Level To may not intersect another record's range (the record being updated is excluded from its own comparison).
- **Pass:** the band saves cleanly.
- **Fail:** "Level from will overlap with other record." (new record) or "Level to is overlapping with other record." (update).

## BR-005 [SGM571] -- Level From may be 0

Level From may be 0 -- the original "Level From must be entered" validation was deliberately removed by a dated change ("Allow from level is 0"). The message "Discount level from must be entered." remains defined in the source but is unreachable.
- **Pass:** a level-0 band (entry band) can be created.
- **Fail:** not applicable.

## BR-006 [SGM571] -- Two-phase write for new details

A new detail record is written immediately with only code + level from (placeholder, locked), then Level To and Rate are completed and written on acceptance -- the same tentative-write pattern used across this system.
- **Pass:** the operator can complete the band under a lock.
- **Fail:** if another user holds the record, the lock prompt applies (BR-007 below is cancel; lock prompt message: "Determine who is using discount cde before pressing Cmd 05.").

## BR-007 [SGM571] -- Rollback of unaccepted new details

A new detail record written at load time is deleted when the user returns or deletes on the maintenance screen without accepting.
- **Pass:** no incomplete bands remain.
- **Fail:** not applicable.

## BR-008 [SGM571] -- Add mode repeats for further details

After accepting a detail in add mode, Level From is reset to 0 and the operator returns to the select screen to add another detail line for the same code.
- **Pass:** continuous detail entry for one discount.
- **Fail:** not applicable.

## BR-009 [SGM571] -- Master information is display-only here

Header information (description, short name, student type and description, user group and description) is read from the discount master and shown, but cannot be changed in this program.
- **Pass:** the operator sees the master context while editing bands.
- **Fail:** not applicable.

## BR-010 [SGM571] -- Start code is 0 when launched directly

When started from its own menu entry the discount code parameter is 0 (free selection mode); when called from Discount Master Maintenance the code is passed in and pre-loaded.
- **Pass:** correct context in both entry paths.
- **Fail:** not applicable.

## BR-011 [SGM571] -- Search is filtered to the operator's group

The discount code search is filtered by operator group (HRD 'H', EDU 'E', both 'A', neither: no filter), the same model as Discount Master Maintenance.
- **Pass:** the search list matches the operator's group.
- **Fail:** non-matching records are not listed.

## BR-012 [SGM571] -- Entry requires school-user authorisation

Access requires the shared school-user authority check (group 'SCH', minimum access level 1) at entry; if the check does not return OK the program never starts.
- **Pass:** SGM571 starts.
- **Fail:** the program ends immediately.

## BR-013 [SGM571] -- Concurrent deletion aborts the update

If the detail record no longer exists at update time (deleted by another user between validation and update), the update is aborted.
- **Pass:** the update writes to a record that still exists.
- **Fail:** "Discount record does not exist. Pls check." is shown and the operator returns to the select screen.

**Note:** SGM571 itself imposes NO user-group restriction -- any authorised operator can maintain any discount detail once they can reach the record. The group restriction is enforced only at the Discount Master level (Section 11).

### SGM607 -- School Operation Hours Maintenance

## BR-001 [SGM607] -- School + Start Date is the unique key

A school operation hour record is uniquely identified by School number + Operation Hour Start Date.
- **Pass:** the record is found or created for that school/date combination.
- **Fail:** a missing school code or start date produces "School code must be entered." / "Start date must be entered."

## BR-002 [SGM607] -- Create-then-rollback for new records

A new school operation hour record is written immediately when first entered (so it can be locked), and is DELETED if the user returns before accepting.
- **Pass:** the operator completes the record under a lock.
- **Fail (user backs out):** the placeholder record is removed; nothing incomplete remains.

## BR-003 [SGM607] -- End Date is optional

End Date is optional; if absent the operation hour is open-ended.
- **Pass:** an open-ended operation period is stored.
- **Fail:** not applicable.

## BR-004 [SGM607] -- End Date must not precede Start Date

When entered, End Date must be greater than or equal to the Start Date.
- **Pass:** the period is accepted.
- **Fail:** "End date must be >= start date."

## BR-005 [SGM607] -- Automatic audit stamping

Created date/time/user are stamped at create; updated date/time/user at update.
- **Pass:** full audit trail on the record.
- **Fail:** not applicable.

## BR-006 [SGM607] -- Audit user is the JDA user number from the user profile

Created/updated by is the JDA user number from the user's menu user profile; if the user has no profile the value is 0.
- **Pass:** batch of activity attributable.
- **Fail:** with no profile the audit "by" value is 0 -- activity is NOT attributable (a limitation; see Section 11). The "Last Updated By" NAME on the screen is always blank because no user-name lookup is performed.

## BR-007 [SGM607] -- Opening and Closing Hour Codes must reference valid headers

The Opening Hour Code must reference a valid opening hours header record; the Closing Hour Code must reference a valid closing hours header record.
- **Pass:** descriptions display and the record saves.
- **Fail:** "Opening hour code is not valid." or "Closing hour code is not valid." **Caveat from source:** only a blank/zero code is caught; a manually typed but invalid non-blank code is NOT re-validated at accept time (see Section 11).

## BR-008 [SGM607] -- Print via batch submission

Cmd 05 prints the file by submitting the print program as a batch job.
- **Pass:** a spool report is produced.
- **Fail:** the print program is only a placeholder stub in the staged source -- the report layout is "Unable to determine from source code."

---

## 5. Process Flow

Numbered business-level flows per program (no diagrams in this business view).

### 5.1 Opening Hour Code Maintenance (SGM534)

1. User opens Opening Hour Code Maintenance from the menu. The system identifies the user, runs the school-user authority check, and stops if the user is not authorised.
2. The code-entry screen (green-screen title: 'Opening Hours Header Maintenance') is displayed with the system banner, date and time.
3. The user may: search for an existing code (search screen opens; a selected code loads), page through codes with the roll keys, maintain details for the entered code (opens Opening Hour Information if the code exists), submit the batch print of the header/details listing, or accept to open the header screen.
4. On the header screen the user sees the code, description, and (for existing records) the last-updated by name, date and time. The record is locked while open.
5. Accepting requires a description; the record is saved with automatic audit stamps. Returning releases the lock. Cmd 24 deletes the header and every time slot under it.
6. Cmd 01 on the code-entry screen exits.

### 5.2 Opening Hour Information / Detail Maintenance (SGM535)

1. User opens Opening Hour Information directly (no code pre-set), or arrives here from Opening Hour Code Maintenance with a validated code.
2. The code/day/start-time screen (green-screen title: 'Opening Hours Detail Maintenance') is displayed. The user may search for a code, search for an existing detail slot, page through slots, print, or accept.
3. Accepting validates: code exists; day code valid and active ('?' auto-resolves); start time between 0800 and 2100.
4. If the code+day+start-time slot does not exist, a placeholder is written and locked; if it is locked by another user, the lock prompt offers cancel or retry.
5. The end-time/type screen is displayed. Accepting validates: end time between 0800 and 2200 and at least the start time; type valid and active ('?' auto-resolves). On success the slot is saved.
6. Returning without accepting deletes any placeholder. Cmd 24 deletes an existing slot (offered only for existing records).

### 5.3 Upload KIOSK Schedule (KSC502) -- batch, non-interactive

1. The batch controller sets the run-date source to the NEXTDATE file and calls the upload program. No user interaction occurs; no screen or report is produced.
2. Initialization: the run date is established; the job user is resolved for audit stamping; GST rates, the registration fee and the deposit charge number are read from the system options.
3. Both KIOSK upload files (schedule header, schedule detail) are completely emptied.
4. Deactivation pass: every active KIOSK schedule is checked -- class exists and is active, not past its remove date, capacity remains, and the last billing month is not before the class start month. Records failing any test are ended, forced remove dates adjusted, balances zeroed, and any held reserved capacity released back to the class.
5. Upload pass: each active schedule within the publish/remove window is processed. The course and fee term must exist (otherwise the record is silently skipped). The eligible birth-date range is computed from the course age range and class start date; the course fee is looked up (store row, then all-store row), scaled by the fee term months, with GST from system options; registration fee and deposit amounts are attached; and a detail row is written.
6. Whenever the store+course group changes, the previous group's course-list header is written with the widest (min/max) birth-date range; the last group's header is written after the loop.
7. The program ends. The KIOSK-side consumption of the two upload files is outside the staged source.

### 5.4 Discount Master Maintenance (SGM570)

1. User opens Discount Master Maintenance from the menu; the school-user authority check runs first.
2. At startup the system determines whether the operator belongs to the EDU group, the HRD group, or both.
3. On the select screen the user may search discount codes (the list is filtered to the operator's group), page through master records, maintain details for the entered code (group-checked), print, or add a new record (next code allocated automatically).
4. Accepting a code validates existence and group authorisation ("You are not authorised user for this discount code." if the group does not match), then loads or creates the record (new records are written immediately and locked; a lock conflict shows the lock prompt).
5. On the maintenance screen the user maintains description, short name (unique), student type and authorised user group ('?' auto-resolves). Accepting validates all fields, stamps the audit, and saves.
6. In add mode, after accepting the master the discount-details screen opens; if no detail was created the new master is deleted again, a new code is allocated, and the operator returns to add mode.
7. Returning without accepting rolls back a new master. Cmd 24 deletes an existing master and cascades to all its details.

### 5.5 Discount Details Maintenance (SGM571)

1. User opens Discount Details Maintenance from the menu (code 0, free selection), or arrives from Discount Master Maintenance with a code.
2. On the select screen the user enters or searches the discount code (group-filtered search) and the level from, then accepts: the code must exist; for a new record the level from must not fall inside an existing range.
3. The record is loaded or created (placeholder write + lock; lock prompt on conflict).
4. On the maintenance screen the user completes level to and discount rate. Accepting validates: level to entered and at least level from; no overlap with another band; rate greater than 0 and at most 100.
5. In add mode the level from resets to 0 and the operator returns to the select screen for the next band.
6. Returning without accepting rolls back the new record. Cmd 24 deletes an existing record. If the record vanished before the update, an error is shown.

### 5.6 School Operation Hours Maintenance (SGM607)

1. User opens School Operation Hours Maintenance from the menu (no authority check -- see Section 9). The school number and start date parameters default to zero.
2. On the entry screen the user enters the school number (validated against the school master) and start date (calendar and year-range checks), or searches existing school operation hours, pages through records, or prints.
3. Accepting loads the record for that school + start date, or creates it immediately (locked; lock prompt on conflict).
4. On the detail screen the user sets the opening hour code (search or direct entry), the closing hour code, and the optional end date. Accepting validates the codes against their headers and the end date (calendar, year range, at least the start date), stamps the audit, and saves.
5. Returning without accepting deletes a newly created record. Cmd 24 deletes an existing record. Cmd 01 on the entry screen exits.

---

## 6. Validation Rules

### 6.1 SGM534 -- Opening Hour Code Maintenance

| # | Validation | Action if Fails |
|---|---|---|
| 1 | Opening hour code entered | "Opening hour code must be entered."; code field required/protected |
| 2 | Opening hour code exists (for Mtd Details) | "Opening hour code is not valid." |
| 3 | Description entered to accept a header | "Description must be entered." |
| 4 | (DISABLED) Code not in use in school operation hours | Would show "Opening hour code exist in sch operation hour table." -- unreachable in active source |

### 6.2 SGM535 -- Opening Hour Information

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

### 6.3 KSC502 -- Upload KIOSK Schedule (batch; no messages -- all failures are silent)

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

### 6.4 SGM570 -- Discount Master Maintenance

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

### 6.5 SGM571 -- Discount Details Maintenance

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

### 6.6 SGM607 -- School Operation Hours Maintenance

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

## 7. Data Entities

Business names only (physical table names are documented in the Functional Specification).

| Business Entity | Description | Used By |
|---|---|---|
| Opening Hour Code | 3-character code identifying a set of opening hours | SGM534, SGM535, SGM607 |
| Opening Hours Header | Code + description + creation/update audit for one opening hours set | SGM534 (maintains), SGM535, SGM607 |
| Opening Hours Detail (Time Slot) | One day + start + end + type slot under an opening hour code; no audit fields | SGM534 (cascade delete), SGM535 (maintains) |
| Opening Hour Type | Table of opening-hour type codes with descriptions and an active flag | SGM535, SGM536 print |
| Day Code | Table of day-of-week codes with descriptions and an active flag | SGM535, SGM536 print |
| Closing Hour Header | Code + description for a closing hours set (reference only in this scope) | SGM607 |
| School Operation Hour | A school's operating period: school + start date (key), optional end date, one opening hour code, one closing hour code, audit | SGM607 |
| School (Store) | School/store master providing the school name | SGM607 |
| School User | School user master (user number, name) used for audit and for the authority check | SGM534, SGM535 (via authority), SGM570 |
| Menu User Profile | Maps the system user id to the JDA user number used for audit | KSC502, SGM607 |
| Menu Control | System name / screen name shown in screen banners | all interactive programs, KSC502 |
| EDU User membership | Membership list of Education (EDU) group users | SGM570, SGM571 |
| HRD User membership | Membership list of HRD group users | SGM570, SGM571 |
| Discount Master | Discount definition: code (key), description, short name (unique), student type, authorised user group, audit | SGM570 (maintains), SGM571 (read-only) |
| Discount Detail | One level range (level from + level to) with a discount rate under a discount code; no audit fields | SGM571 (maintains), SGM570 (cascade delete) |
| Student Type | Table of student type codes with descriptions and active flag | SGM570, SGM571 |
| Authorised User Group | Table of user group codes ('E' EDU / 'H' HRD) with descriptions | SGM570, SGM571 |
| KIOSK Course Schedule | Published kiosk class slot: store, course, unit, publish/remove dates, day, times, capacity counts, status | KSC502 |
| Kiosk Schedule Header | One course-list row per store+course group with the widest birth-date range and course description (upload output) | KSC502 |
| Kiosk Schedule Detail | One uploaded class slot with fees, GST, registration fee, deposit, counts and birth-date range (upload output) | KSC502 |
| Class | Taught class: status, actual start date, last billing month, reserved count, fee term | KSC502 |
| Course | Course master with the student age range | KSC502 |
| Course Control | Course-level control with description and fee term | KSC502 |
| Fee Term | Billing term: number of months (payment period), billing indicator | KSC502 |
| Course Unit Fee | Fee effective-period table per course unit/store/peak: tuition + three additional components | KSC502 |
| Charge | Charge amount table used for the deposit lookup (store-specific, then all-store) | KSC502 |
| School Option | System option values: GST codes (7503, 9396), registration fee (8202), deposit charge number (8252) | KSC502 |
| Date File | The NEXTDATE business date used as the batch run date | KSC502 |

---

## 8. External Interfaces

Programs and systems interacted with (business purpose only):

| Program / System | Interacting With | Purpose | Staged? |
|---|---|---|---|
| Opening Hour Code Maintenance | Opening Hours Header search screen | Pick an existing code | yes |
| Opening Hour Code Maintenance | Opening Hour Information | Maintain time slots for the code (Cmd 04) | yes |
| Opening Hour Code Maintenance / Opening Hour Information | Batch print submission | Submit the "Opening Hour Header & Details Listing" batch report | batch submitter not staged - unable to verify |
| Opening Hours listing batch print | Code table lookups | Day/type descriptions in the report | not staged - unable to verify |
| Opening Hour Information | Opening hour code search, detail search screens | Pick code / pick slot | yes |
| Opening Hour Information | Code table lookups | Validate and describe day and type codes | not staged - unable to verify |
| Opening Hour Information | Record-lock prompt | Cancel/retry on a locked slot | yes (lock-holder finder not staged) |
| Upload KIOSK Schedule | Run-date file (NEXTDATE) | Establish the business run date | yes (date utilities partially staged / placeholders) |
| Upload KIOSK Schedule | GST rate lookup | Course fee and deposit GST rates | not staged - unable to verify |
| Upload KIOSK Schedule | Deposit charge lookup | Deposit amount from the charge table | yes |
| Upload KIOSK Schedule | Billing month computation | Re-compute last billing month | yes (calculation commented out in staged source) |
| Upload KIOSK Schedule | KIOSK (consumer of the two upload files) | Final consumption of the rebuilt files | not staged |
| Discount Master Maintenance | Discount code search, discount details search | Pick code / pick detail | yes |
| Discount Master Maintenance | Discount Details Maintenance | Maintain details (Cmd 04 and add-mode flow) | yes |
| Discount Master Maintenance | Print controller for discount files (Cmd 05) | Batch print | not staged - unable to verify |
| Discount Master Maintenance / Details | Code table lookups | Validate and describe student type and user group | not staged - unable to verify |
| Discount Master / Details | Record-lock prompt | Cancel/retry on a locked record | yes (lock-holder finder not staged) |
| School Operation Hours Maintenance | School operation hour search, opening hour search, closing hour search | Pick existing records / codes | yes |
| School Operation Hours Maintenance | Calendar date check, year range check | Date validation | yes |
| School Operation Hours Maintenance | Batch print submission | Submit the school operation hour print | submitter not staged; print program is a placeholder -- unable to verify |
| Shared | School-user authority check (SGM580) | Entry authorisation for SGM534, SGM570, SGM571 | yes |
| Shared | Date utilities (system date, format conversion) | Screen dates and audit stamps | yes (some transitive utilities are placeholders) |

---

## 9. Security and Authorization

| Program | Entry Authorisation | Record-Level Authorisation | Audit |
|---|---|---|---|
| Opening Hour Code Maintenance (SGM534) | YES -- school-user check, group 'SCH', minimum level 1; program ends if not OK | None beyond entry | Created/updated by = school user number; last-updated name displayed |
| Opening Hour Information (SGM535) | **NONE** -- no authority check in its own entry program. When reached from Opening Hour Code Maintenance the user is already authenticated; a direct menu launch has no gate in the staged source | None | **None** -- the time slot file has no audit fields; no trail of who created/changed a slot |
| Upload KIOSK Schedule (KSC502) | **NONE** -- no authorisation in the batch controller; how it is scheduled/triggered is not staged | n/a (batch) | Created/updated by = job user id (or derived value when no user profile exists) |
| Discount Master Maintenance (SGM570) | YES -- school-user check, group 'SCH', minimum level 1 | YES -- records restricted by authorised user group: 'E' records for EDU users, 'H' records for HRD users; search list filtered to the operator's group; an operator cannot assign a group they do not belong to | Created/updated by = school user number; last-updated name displayed |
| Discount Details Maintenance (SGM571) | YES -- school-user check, group 'SCH', minimum level 1 | **NONE at record level** -- any authorised operator can maintain any discount detail; the group restriction is enforced only at the master level | None on details (no audit fields on the detail file); master audit unchanged |
| School Operation Hours Maintenance (SGM607) | **NONE** -- no authority check in the entry controller or the program (unlike most modules; flagged as a security gap) | None | Created/updated by = JDA user number (0 when no user profile); the "Last Updated By" name display is always blank |

Concurrent-access control: the interactive maintenance programs lock records while editing and show a shared lock prompt (cancel or retry) on conflict, with the ability to identify the lock holder. The batch upload has no concurrency control beyond normal file behaviour.

---

## 10. Error Messages

Quoted VERBATIM (typos and grammar preserved). Triggers described in business terms.

### 10.1 SGM534 -- Opening Hour Code Maintenance (shown on the header screens)

| Message (verbatim) | When shown |
|---|---|
| "Opening hour code must be entered." | Accept or Mtd Details pressed with no opening hour code entered |
| "Description must be entered." | Accept on the header screen with no description entered |
| "Opening hour code is not valid." | Mtd Details pressed for a code that does not exist in the opening hours header |
| "Opening hour code exist in sch operation hour table." | Would be shown before deleting a code still used by school operation hours -- the check is DISABLED in the active source, so this message is unreachable |

### 10.2 SGM535 -- Opening Hour Information

| Message (verbatim) | When shown |
|---|---|
| "Opening hour code must be entered." | Accept with no opening hour code entered |
| "Openign hour code is not valid." | Accept with a code that does not exist in the opening hours header (typo "Openign" is in the source) |
| "Day code must be entered." | Accept with no day code entered |
| "Day code must between 1 to 7." | Day code is not a valid, active day (grammar is in the source; actual validation is against the day code table) |
| "Start time must be entered." | Accept with no start time entered |
| "Start time must be between 0800 and 2100." | Start time outside 0800-2100 |
| "End time must be entered." | Accept on the end-time screen with no end time entered |
| "End time must be between 0800 and 2200." | End time outside 0800-2200 |
| "End time must be >= Start time." | End time earlier than the start time |
| "Open hour type must be entered." | Accept with no opening hour type entered |
| "Opend hour type is not valid." | Type is not a valid, active type (typo "Opend" is in the source) |
| "Determine who is using subject no. before pressing Cmd 05" | The time slot is locked by another user; shown on the lock prompt (the "subject no." wording is in the source) |

### 10.3 KSC502 -- Upload KIOSK Schedule

**None.** The batch program contains no error messages and no error-handling code at all. Failures (skipped records, zero fees, record conflicts) occur silently; a duplicate-key write would abort the run through the operating system's normal file-error path.

### 10.4 SGM570 -- Discount Master Maintenance

| Message (verbatim) | When shown |
|---|---|
| "Discount code must be entered." | Mtd Details or Accept with no discount code entered |
| "Discount code is not valid." | Mtd Details or Accept for a code that does not exist |
| "Description must be entered." | Accept with no description entered |
| "Short name must be entered." | Accept with no short name entered |
| "Short name already exist in other record." | Short name already used by a different master record |
| "Student type must be entered." | Accept with no student type entered |
| "Student type is not valid." | Student type not a valid table value |
| "Authorised user group must be entered." | Accept with no user group entered |
| "Authorised user group is not valid." | User group not a valid table value |
| "This user group is only for EDU user." | Operator not in the EDU group tries to assign group 'E' |
| "This user group is only for HRD user." | Operator not in the HRD group tries to assign group 'H' |
| "You are not authorised user for this discount code." | Operator's group does not match the record's authorised user group |
| "Determine who is using discount cde before pressing Cmd 05." | Record locked by another user; shown on the lock prompt |

### 10.5 SGM571 -- Discount Details Maintenance

| Message (verbatim) | When shown |
|---|---|
| "Discount code must be entered." | Accept with no discount code entered |
| "Discount code is not valid." | Accept for a code that does not exist in the discount master |
| "Discount level from must be entered." | Defined in the source but UNREACHABLE -- the validation was deliberately removed ("Allow from level is 0") |
| "Determine who is using discount cde before pressing Cmd 05." | Record locked by another user; shown on the lock prompt |
| "Discount level to must be entered." | Accept with no level to entered |
| "Discount Level to must be >= level from." | Level to earlier than level from |
| "Level from will overlap with other record." | New level from falls inside an existing band for the same discount |
| "Level to is overlapping with other record." | New level to falls inside another band for the same discount |
| "Discount rate must be entered." | Accept with no discount rate entered |
| "Discount rate must be >0 and <= 100." | Rate not greater than 0 or above 100 |
| "Discount record does not exist. Pls check." | Record deleted by another user between validation and update |

### 10.6 SGM607 -- School Operation Hours Maintenance

| Message (verbatim) | When shown |
|---|---|
| "School code must be entered." | Accept with no school number entered |
| "School code is not valid." | School number not found in the school master |
| "Start date must be entered." | Accept with no start date entered |
| "Start date is invalid." | Start date fails the calendar date check |
| "Opening hour code is not valid." | Opening hour code blank and no valid header found (see Section 11 caveat: a typed-but-invalid code is not caught) |
| "Closing hour code is not valid." | Closing hour code zero and no valid header found (same caveat) |
| "End date is invalid." | End date fails the calendar date check |
| "End date must be >= start date." | End date earlier than start date |
| "Determine who is using subject no. before pressing Cmd 05" | Record locked by another user; shown on the lock prompt |
| "Year MUST be within      and     ." | Year outside the allowed range (message from the shared year-range utility, with the allowed range as literal spaces in the source layout) |

---

## 11. Known Gaps and Business Risks

### 11.1 Staging gaps (source completeness)

- **KSC502:** no display file (confirmed non-interactive); the staged main program has NO work-field definition section and shows conditional-block imbalance -- the staged file appears incomplete or altered. The caller of the batch controller and the KIOSK-side consumer of the two upload files are not staged. The label layout for period/course type text is only partially visible.
- **SGM570 / SGM571:** the discount physical files, the short-name search view, the EDU/HRD membership files, and the student-type / user-group code tables were not staged as file definitions; field types and keys are inferred from program usage. The print controller, code-table lookup utilities, and the lock-holder finder are not staged.
- **SGM607:** own print program is only a placeholder stub; the batch print submitter is not staged. The closing hours header, school master, menu control and user profile files were taken from other folders where available; some referenced definitions are incomplete.
- **Shared utilities** not staged or placeholder only (behaviour "Not staged / unable to verify"): batch print submitter, GST rate lookup, date retrieval/change/century utilities, month-offset date utility, lock-holder finder.

### 11.2 Security gaps

- **School Operation Hours Maintenance has NO authorisation check** -- neither in its entry controller nor in the program, unlike most modules. Any user who can reach the menu option can maintain school operation hours.
- **Opening Hour Information has NO authorisation check of its own** -- it relies on being reached from Opening Hour Code Maintenance; a direct launch bypasses the school-user gate.
- **Upload KIOSK Schedule has NO authorisation** in its batch controller, and how it is triggered is not staged.
- **Discount details have no record-level group check** -- once the master gate is passed, any authorised operator can edit any group's discount bands.
- Interactive programs can in principle be called directly, bypassing the CL entry authorisation (the authority check lives only in the entry controllers).

### 11.3 Data integrity risks

- **Opening Hours Header delete does not check usage** -- the check that the code is not referenced by any school operation hour is DISABLED in the active source; deleting an in-use code leaves School Operation Hours pointing at a non-existent header.
- **Opening Hours Detail has no audit trail** -- no created/updated by/date/time anywhere on time slots.
- **School Operation Hours "Last Updated By" name is always blank** (no user-name lookup), and audit "by" is 0 when the user has no profile -- weak attribution.
- **KSC502 wipe-and-rebuild with no error handling** -- a mid-run abort leaves the KIOSK upload files partially rebuilt; duplicate-key writes are unhandled; missing masters/fees/options silently produce skipped records or zero amounts.
- **Infinite-loop risk in KSC502 deactivation** -- the billing-month re-computation utility has its calculation commented out and always returns zero, so the retry loop cannot terminate for classes with no valid last billing month.
- **Tentative-write pattern everywhere** -- placeholder records are written to the live files before acceptance; a system failure between write and rollback could leave incomplete records in production data (opening hour slots, discount master/details, school operation hours).
- **SGM607 opening/closing code validation caveat** -- only blank/zero codes are caught; a manually typed but invalid code is not re-validated at accept time.
- **SGM534 source has a loop-structure imbalance** in the delete block (compiler behaviour on the staged source "Unable to determine from source code."; the functional intent -- delete header and all details -- is unambiguous).

### 11.4 Documentation gaps

- Menu entry points (which menu number launches each program), target libraries, and the exact trigger/schedule of the KIOSK upload are "Unable to determine from source code."
- The meaning of the Menu Control key value used by the programs is not determinable from source.
- Several error messages contain typos ("Openign", "Opend", "subject no." in opening-hours context, "discount cde") -- preserved verbatim above; do not "fix" them in downstream documents without noting the source.

---

## 12. Considerations for Modernisation

1. **Centralise authorisation.** Bring SGM535, SGM607 and the KSC502 batch controller under the same school-user authority check used by the other modules, and add record-level group checks for discount details. Today the security model is inconsistent across the six programs.
2. **Replace the tentative-write pattern.** Write new records only on acceptance (or use a staging/commit mechanism). Placeholder writes into live files create rollback risk and complicate any concurrent access or data migration.
3. **Add an audit trail to time slots and discount details.** Both files lack created/updated audit fields; adding them closes a governance gap and enables change tracking.
4. **Fix the KIOSK upload robustness.** Add error handling and logging (today it is silent), guard the wipe-and-rebuild with an all-or-nothing strategy or an atomic swap of the two upload files, add a termination guard to the billing-month loop, and handle duplicate-key conditions in the detail key (which omits the class number).
5. **Re-enable or remove the opening-hours delete usage check.** Either activate the in-use check (with its existing message) or document its removal; today the intent and the behaviour disagree.
6. **Re-validate referenced codes at save.** School operation hours should validate manually typed opening/closing codes, not just blank ones; a general referential-integrity or foreign-key review across these files is recommended.
7. **Consolidate the code-table lookup utilities.** Day, type, student-type and user-group validation all go through shared lookup programs that are not staged; a single documented reference-data service would simplify validation and description display.
8. **Clean up the message set.** Several messages contain typos and at least one references an unrelated concept ("subject no." in opening-hours lock prompts, "Cmd 05" in lock prompts triggered by record access). Fix wording (and the dead "Discount level from must be entered." message) as part of any UI refresh.
9. **Screen modernisation.** The two-screen per module pattern (entry screen + maintenance screen with Cmd keys) maps naturally to a web list/detail pattern; the roll-key paging, '?' auto-resolution and lock-prompt behaviours should be carried across explicitly.
10. **Document the batch trigger.** The KIOSK upload's scheduler, run window, and consumer contract should be documented before any change -- none of this is determinable from the staged source.

---

*End of Business Rules Wiki. Companion deliverables in this folder: User Stories, ERD, and the Complete Functional Specification (written last, embedding these business rules and the user stories). All content is derived from staged local source analyses only; no AS/400 files were downloaded.*
