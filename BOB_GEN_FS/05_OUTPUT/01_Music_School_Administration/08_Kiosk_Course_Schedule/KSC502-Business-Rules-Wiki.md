# Kiosk Course Schedule Upload
## Business Rules Wiki

**Module:** Kiosk Course Schedule Upload
**Primary Program:** KSC502CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## Section 1: System Overview

This module performs a nightly end-of-day (EOD) rebuild of the KIOSK-facing course schedule data. It clears all existing KIOSK schedule records and rebuilds them from the master class schedule, applying business rules for eligibility, fee calculation, age filtering, and class status management.

The module runs as a background (batch) job -- there are no user screens. It is typically triggered by the job scheduler or by an operator after the day's class data has been updated.

| Program | Type | Purpose |
|---|---|---|
| KSC502CL | CL Controller | Overrides the processing date source, then launches the upload program |
| KSC502 | RPG OPM Program | Full rebuild: clear KIOSK tables, inactivate expired records, upload current schedule with fees and age ranges |
| SPM576 | RPG OPM Program | Sub-program: computes the last and next billing month for a class |
| SPM744 | RPG OPM Program | Sub-program: retrieves the general deposit amount for a store |

---

## Section 2: How to Access

This module is invoked from the job scheduler or the Music School Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (YMACA1 or equivalent) | Kiosk Course Schedule Upload | KSC502CL |

The program does not perform its own login check. It is intended to run as a scheduled batch job. Access is controlled by the job profile and job scheduler configuration.

---

## Section 3: User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Run the KIOSK Schedule Rebuild | P0 | BR-001, BR-019 |
| US-002 | Inactivate Expired or Depleted Class Slots | P0 | BR-004, BR-005, BR-006 |
| US-003 | Upload Active In-Date Schedule Records | P0 | BR-002, BR-003 |
| US-004 | Calculate Course Fee for KIOSK Display | P0 | BR-007, BR-008, BR-009, BR-010 |
| US-005 | Calculate Registration Fee and Deposit for KIOSK Display | P0 | BR-011, BR-012, BR-013 |
| US-006 | Compute Age Range for Course Eligibility Filter | P1 | BR-015, BR-016, BR-017, BR-018 |
| US-007 | Group Schedule Records by Store and Course | P0 | BR-014 |
| US-008 | Apply Nov 2024 Age Rule for Teens and Adults | P1 | BR-017 |

---

## Section 4: Business Rules

---

### BR-001: Full Rebuild on Every Run

**Rule:** Every time this program runs, all existing KIOSK schedule data is completely deleted before new data is uploaded.

**Detail:** The program does not perform an incremental update. It deletes every record in the KIOSK schedule header and detail tables, then rebuilds them from scratch. This ensures the KIOSK always shows only the current, valid schedule.

**Business Impact:**
- Pass: The KIOSK shows a fully up-to-date schedule after each run.
- Fail: If the program fails partway through (e.g. system error after clearing but before rebuilding), the KIOSK will show no schedule data until the next successful run.

**Related Stories:** US-001

---

### BR-002: Only Active Records Are Uploaded

**Rule:** Only class schedule records with a status of Active are considered for the KIOSK upload.

**Detail:** The source data is filtered at the database level to include only active records. Records set to inactive (whether manually or by the inactivation process in this program) are automatically excluded from the upload.

**Business Impact:**
- Pass: Inactive, cancelled, or expired slots do not appear on the KIOSK.
- Fail: If a record's status is incorrectly set to Active, it may appear on the KIOSK even if the class is no longer running.

**Related Stories:** US-003

---

### BR-003: Only Records Within the Publish Window Are Uploaded

**Rule:** A schedule record is only uploaded if the current processing date falls on or after its publish date and strictly before its remove date.

**Detail:** The publish date marks when the record should first appear on the KIOSK. The remove date marks when it should stop appearing. Records outside this window are skipped.

**Business Impact:**
- Pass: The KIOSK shows only currently relevant schedule slots.
- Fail: If dates are set incorrectly, slots may appear too early, too late, or not at all.

**Related Stories:** US-003

---

### BR-004: Class Slots Are Automatically Inactivated When No Longer Valid

**Rule:** Before uploading, the program reviews all active class schedule records and inactivates any that meet one or more of the following conditions: the class cannot be found in the class registry, the class is no longer active, the remove date has passed, the balance count (available seats) has reached zero, the adjusted available count is zero or below, or the last billing month is behind the schedule's start month.

**Business Impact:**
- Pass: Invalid or expired slots are cleaned up automatically before the KIOSK rebuild.
- Fail: If inactivation fails to trigger, the KIOSK may show sold-out or expired slots.

**Related Stories:** US-002

---

### BR-005: Inactivation Releases Reserved Seats in the Class Registry

**Rule:** When a class schedule record is inactivated, any seats that were previously reserved against the class are released back in the class registry.

**Detail:** The reserved seat count in the Class Master is decremented by the number of seats that were previously held by the now-inactive schedule record.

**Business Impact:**
- Pass: Seats reserved for the KIOSK are correctly released when the slot is deactivated.
- Fail: If this cleanup does not run correctly, the class may appear to have fewer available seats than it actually does.

**Related Stories:** US-002

---

### BR-006: Last Billing Month Is Computed Iteratively Until It Reaches the Schedule Start Month

**Rule:** The last billing month for a class is computed by calling the billing month calculation service repeatedly until the resulting next billing month is at or beyond the schedule's start month.

**Detail:** This ensures that the billing month is correctly aligned with the class start date before the inactivation decision is made.

**Business Impact:**
- Pass: The billing month comparison is accurate, preventing premature inactivation.
- Risk: If the billing calculation service never advances the billing month (e.g. due to a data error), the loop could run indefinitely. No loop guard currently exists.

**Related Stories:** US-002

---

### BR-007: Course Fee Is Looked Up for the Specific Store First; All-Store Fallback Applies

**Rule:** The course fee is first looked up for the specific store number. If no fee is found for that store, the system falls back to the all-store fee (store number = 0).

**Detail:** This allows different stores to have customised fee structures while still being covered by a default all-store rate if no store-specific rate exists.

**Business Impact:**
- Pass: The correct fee is displayed on the KIOSK for each store.
- Fail: If neither a store-specific nor an all-store fee exists for the applicable date range, the fee shown on the KIOSK will be zero.

**Related Stories:** US-004

---

### BR-008: Course Fee Comprises Four Components

**Rule:** The displayed course fee is the sum of four components: tuition fee, facility fee, miscellaneous fee, and assessment fee.

**Detail:** All four components are retrieved from the course unit fee table for the applicable date range and store, and summed to produce the total fee.

**Business Impact:**
- Pass: The KIOSK shows the correct total fee inclusive of all components.
- Fail: If any component is missing from the fee table, the KIOSK fee will be understated.

**Related Stories:** US-004

---

### BR-009: Course Fee Is Multiplied by the Number of Billing Months

**Rule:** The calculated course fee (and its GST component) are multiplied by the number of billing months defined in the fee term for the course.

**Detail:** The number of months is retrieved from the School Fee Term Table using the course's fee term code. This converts a per-month fee into a per-term fee for KIOSK display.

**Business Impact:**
- Pass: The KIOSK shows the total per-term fee the student will pay.
- Fail: If the fee term is not configured correctly, the displayed fee may be a single month's amount rather than the full term amount.

**Related Stories:** US-004

---

### BR-010: Standard GST Rate Is Retrieved from the System Options and GST Rate Table

**Rule:** The GST rate used for course fees is retrieved from the system options (option code 7503) and then looked up in the GST rate table using the retrieved code.

**Business Impact:**
- Pass: The correct GST rate is applied to course fees.
- Risk: If the GST code in the system options is invalid or not found in the GST rate table, the system does not raise an error -- it silently uses a GST rate of zero. This could result in incorrect fees being displayed on the KIOSK.

**Related Stories:** US-004

---

### BR-011: Deposit GST Rate Is Retrieved Separately from the Standard GST Rate

**Rule:** The GST rate applied to the deposit amount uses a separate GST code retrieved from system options (option code 9396). This may differ from the standard course fee GST rate.

**Business Impact:**
- Pass: The correct GST is applied to the deposit amount independently of the course fee GST.
- Risk: Same silent-zero risk as BR-010 applies if the deposit GST code is invalid.

**Related Stories:** US-005

---

### BR-012: Registration Fee Is Retrieved from System Options

**Rule:** The registration fee amount (excluding GST) is retrieved from the system options (option code 8202). GST on the registration fee is computed using the standard GST rate.

**Business Impact:**
- Pass: The KIOSK shows the correct registration fee inclusive of GST.
- Fail: If the option record is not found, the registration fee will be zero.

**Related Stories:** US-005

---

### BR-013: Deposit Amount Is Determined by the Store-Level Deposit Lookup

**Rule:** The deposit amount for each schedule detail record is retrieved from the deposit lookup service (SPM744) using the store's deposit account number. The deposit GST is then calculated from the deposit GST rate.

**Business Impact:**
- Pass: Each store's KIOSK records show the correct deposit amount.
- Fail: If SPM744 cannot find the deposit amount, the deposit shown on the KIOSK will be zero.

**Related Stories:** US-005

---

### BR-014: One KIOSK Header Record Is Written per Store-and-Course Combination

**Rule:** For each unique combination of store number and course code, one KIOSK schedule header record is written. This header contains the course description and the widest birth date range across all detail records in that group.

**Detail:** The program detects when the store or course changes from one input record to the next, then writes the header for the previous group before starting the new one. The header records aggregate the minimum birth date FROM and maximum birth date TO across all detail rows in the group.

**Business Impact:**
- Pass: The KIOSK header correctly represents the age eligibility window for the entire course at that store.
- Risk: The group detection relies on the input data being sorted by store and course code. If records arrive in a different order, the grouping and header writing may be incorrect.

**Related Stories:** US-007

---

### BR-015: Birth Date FROM Is Computed by Subtracting Age-Limit-To from the Class Start Date

**Rule:** The earliest birth date that qualifies for a course slot (birth date FROM) is computed by subtracting (age-limit-to x 12) months from the class actual start date, then adding one day.

**Detail:** This converts the upper age limit of the course into a birth date cut-off: anyone born before this date would be older than the maximum age and would be ineligible. The one-day adjustment accounts for the boundary condition.

**Business Impact:**
- Pass: The KIOSK correctly filters out students who are too old for the course.
- Fail: If the age range data is missing or zero, no birth date filter is applied (the birth date FROM defaults to zero, meaning no restriction).

**Related Stories:** US-006

---

### BR-016: Birth Date TO Is Computed by Subtracting Age-Limit-From from the Class Start Date

**Rule:** The latest birth date that qualifies for a course slot (birth date TO) is computed by subtracting (age-limit-from x 12) months from the class actual start date.

**Detail:** This converts the lower age limit of the course into a birth date cut-off: anyone born after this date would be younger than the minimum age and would be ineligible.

**Business Impact:**
- Pass: The KIOSK correctly filters out students who are too young for the course.
- Fail: If the age-from is zero, the birth date TO will be close to the class start date, potentially excluding most students.

**Related Stories:** US-006

---

### BR-017: Courses for Ages 13 and Above Set Birth Date FROM to Zero

**Rule:** If a course's upper age limit (age-to) is 13 years or more, the birth date FROM field is set to zero instead of being computed.

**Detail:** This rule was introduced in November 2024. Setting birth date FROM to zero means there is no upper age cap -- students of any age above the minimum are eligible, which is the appropriate behaviour for teen and adult courses.

**Business Impact:**
- Pass: Teen and adult courses on the KIOSK do not incorrectly exclude older students.
- Fail (before this rule): The KIOSK would have shown a maximum age restriction for teen/adult courses, potentially turning away eligible students.

**Related Stories:** US-008

---

### BR-018: Age Range in Months Is Capped at 999 Months

**Rule:** When converting an age limit to a number of months, the result is capped at 999 months (approximately 83 years) if the computed value exceeds this limit.

**Detail:** This prevents arithmetic overflow in the month subtraction calculation for extreme age values.

**Business Impact:**
- Pass: The birth date computation remains valid for all age ranges in use.
- Risk: Courses with age limits beyond 83 years will have the same birth date FROM/TO as a course with an 83-year limit. This is unlikely to occur in practice.

**Related Stories:** US-006

---

### BR-019: The Processing Date Is Controlled by a File Override

**Rule:** The date used by this program as "today" is not the actual system clock date. It comes from a file called INVDAT which is overridden by the controller to point to a file called NEXTDATE.

**Detail:** This design allows the program to be run to build a schedule for tomorrow's date (or any scheduled future date) rather than always using the current system date. The processing date controls which records fall within the publish window and which classes are considered expired.

**Business Impact:**
- Pass: The KIOSK can be pre-built for the next business day without waiting for midnight.
- Risk: If the NEXTDATE file contains an incorrect date, all eligibility calculations, age computations, and inactivation decisions will be based on the wrong date. No validation of the NEXTDATE value is performed within the program.

**Related Stories:** US-001

---

## Section 5: Process Flow

The following describes the complete batch run from invocation to completion.

1. The job scheduler (or operator) triggers KSC502CL.
2. KSC502CL overrides the processing date source (INVDAT -> NEXTDATE) to control which date the program uses as "today". KSC502 is then called.
3. KSC502 reads the user context (screen header, user number) and retrieves system configuration from the options table: GST codes, registration fee, deposit amount, and deposit GST code. GST rates are looked up from the GST rate table.
4. All existing KIOSK schedule header records and all KIOSK schedule detail records are deleted. The tables are now empty.
5. The class load inactivation phase runs (UPDCLD). Every active class schedule record is reviewed. If the class is not found, the class is inactive, the record has passed its remove date, the balance count is zero, or the billing month has fallen behind the schedule start, the record is set to inactive and the class's reserved seat count is decremented.
6. The main upload loop begins. Only active records within the publish window are processed.
7. For each eligible record: the course is looked up to get its number and description. If the course is not recognised, the record is skipped. The number of billing months is retrieved from the fee term table.
8. If the store number or course code changes from the previous record, a KIOSK header record is written for the previous store-course group.
9. The age range is computed from the course unit's age limits and the class actual start date. For teen/adult courses (age-to >= 13), no upper birth date filter is applied.
10. The course fee is looked up (store-specific first, then all-store fallback), multiplied by the number of billing months, and GST is calculated.
11. The deposit amount is retrieved from the deposit lookup service. Deposit GST is calculated.
12. A complete KIOSK detail record is written with all fee, GST, age, and audit information.
13. After all records are processed, the final KIOSK header record is written for the last store-course group.
14. The program ends. The KIOSK now reflects the fully rebuilt schedule.

---

## Section 6: Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Publish date reached | Schedule publish date vs processing date | Record skipped; not uploaded to KIOSK |
| Remove date not passed | Schedule remove date vs processing date | Record skipped |
| Course recognised | Course short code vs course master | Record skipped |
| Fee term found | Course fee term code vs fee term table | Record skipped |
| Class active | Class status in class registry | Load record inactivated; not uploaded |
| Balance available | Available seat count > 0 | Load record inactivated |
| Billing month current | Last billing month vs schedule start month | Load record inactivated |
| Age range valid | Age-from and age-to both non-zero | Birth dates default to zero (no age filter) |
| Course fee exists | Store-specific or all-store fee for applicable date | KIOSK fee shown as zero (no error raised) |
| GST code valid | GST codes from system options must exist in GST table | GST rate defaults to zero; no error raised |
| Deposit found | Deposit lookup service returns an amount | Deposit shown as zero on KIOSK |

---

## Section 7: Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Run the schedule rebuild | Job scheduler authority or menu access | No internal authentication; controlled by job profile |
| Delete all KIOSK records | Object-level authority to KSCKSH and KSCKSD | Any caller of KSC502CL will trigger full deletion |
| Inactivate class load records | Object-level authority to KSCKLD | UPDCLD updates the source schedule file |
| Update class reserve counts | Object-level authority to SGMCLS | UPDCLD decrements the reserved seat count |

**Security Risk:** Any user or job that can invoke KSC502CL will immediately delete all KIOSK schedule data and begin a rebuild. There is no confirmation step and no dry-run mode. Accidental invocation during business hours could disrupt KIOSK-facing systems.

---

## Section 8: Data Entities

| Field | Description | Rule |
|---|---|---|
| Processing Date | The date the program treats as "today"; sourced from the NEXTDATE file via a file override | Must be a valid business date; not validated within the program |
| Store Number | Identifies which school or store the schedule record belongs to | Used for grouping headers and looking up store-specific fees |
| Course Code | 8-character short name identifying the course | Must exist in the course master; records with unrecognised codes are skipped |
| Course Unit Number | Numeric identifier for the course unit | Used for fee and age range lookups |
| Publish Date | Date from which the schedule record should appear on the KIOSK | Record only uploaded if processing date is on or after this date |
| Remove Date | Date from which the schedule record should no longer appear | Record only uploaded if processing date is strictly before this date |
| Class Number | Numeric identifier for the class | Used to look up class status, start date, and reserve count |
| Course Fee | Sum of tuition, facility, miscellaneous, and assessment fee components | Store-specific first; falls back to all-store if not found |
| Registration Fee | Fixed amount retrieved from system options | Same for all schedule records in a run |
| Deposit Amount | Retrieved from the deposit lookup service for the store | May vary by store |
| GST Rate | Standard GST rate from the GST rate table | Same for all course fee calculations in a run |
| Deposit GST Rate | Deposit-specific GST rate from the GST rate table | May differ from the standard GST rate |
| Age From | Minimum age (in years) for course eligibility | Used to compute the birth date TO cut-off |
| Age To | Maximum age (in years) for course eligibility | Used to compute the birth date FROM cut-off; if >= 13, birth date FROM is set to zero |
| Birth Date From | Computed lower birth date bound (YYYYMMDD); students born before this date are too old | Derived from class actual start date minus age-to in months |
| Birth Date To | Computed upper birth date bound (YYYYMMDD); students born after this date are too young | Derived from class actual start date minus age-from in months |

---

## Section 9: Error Messages

This program is a batch job and displays no error messages to users. No compile-time error message array is defined in the source code. Processing errors are handled silently:

| Situation | Behaviour |
|---|---|
| Course code not found in course master | Record silently skipped |
| Fee term not found | Record silently skipped |
| Class not found in class registry | Load record inactivated |
| Course fee not found (no store or all-store match) | KIOSK fee shown as zero |
| GST code invalid or not in GST table | GST rate defaults to zero; no error raised |
| Deposit not found | Deposit shown as zero |
| NEXTDATE file contains wrong date | All calculations based on wrong date; no detection or alert |

---

## Section 10: External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| KIOSK Class Schedule source (KSCKLD / KSCKLDL2) | Input: active class schedule records to upload | Available -- BIBASSRC/SCSRC |
| KIOSK Schedule Header (KSCKSH) | Output: one header per store-and-course group | Available -- BIBASSRC/SCSRC |
| KIOSK Schedule Detail (KSCKSD) | Output: one detail per active time-slot | Available -- BIBASSRC/SCSRC |
| Course Master (SGMCCT / SGMCCTL1) | Maps course short names to course numbers and descriptions | Available -- BIBASSRC/SCSRC |
| Fee Term Table (SGMFTM) | Provides number of billing months per fee term code | Available -- BIBASSRC/SCSRC |
| Course Unit Fee (SGMCUF) | Provides fee components by store, course unit, and date range | Available -- BIBASSRC/SCSRC |
| Course Unit Additional Info (SGMCCA) | Provides age-from and age-to limits for each course unit | Available -- BIBASSRC/SCSRC |
| Class Master (SGMCLS) | Provides class status, actual start date, last billing month, reserve count | Available -- BIBASSRC/SCSRC |
| System Options (OPTIONS) | Provides GST codes, registration fee, deposit amount | Available -- _SUBPROGRAMS |
| GST Rate Table (TBLVAT via GETGST) | Provides current GST rate by code and date | Available -- BIBASSRC/MMSRC (via GETGST) |
| Processing Date Source (INVDAT overridden to NEXTDATE) | Provides the date used as "today" for all calculations | Not found in BIBASSRC -- runtime objects only |
| Last Billing Month Utility (SPM576) | Computes the last and next billing month for a class | Available -- BIBASSRC/SCSRC |
| Deposit Lookup (SPM744) | Retrieves the deposit amount for a store | Available -- BIBASSRC/SCSRC |
| Date Utilities (DAT508, DAT507, DATGET, DATCHG, DAT512, DATE06) | Date retrieval, format conversion, month arithmetic | Available -- BIBASSRC/CTLSRC |

---

## Section 11: Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Full-delete rebuild risk | If the program fails between the delete phase and the upload phase, the KIOSK will show no schedule data until the next successful run. There is no rollback or partial-restore mechanism. | US-001 |
| Silent GST zero risk | If the GST codes configured in the system options are invalid or missing from the GST rate table, the program silently uses a zero GST rate. The KIOSK will show fees without GST. No alert or error is raised. | US-004, US-005 |
| Silent fee zero risk | If no course fee is found for the store or as an all-store fallback, the KIOSK will show a zero course fee. No error is raised. | US-004 |
| Processing date not validated | The NEXTDATE file is used as the processing date without any validation. If it contains an incorrect or future date, all eligibility, inactivation, and age calculations will be wrong. | US-001 |
| Group ordering assumption | The header grouping logic relies on the KIOSK load records being read in store + course code order. If the data is not in this order (e.g. due to a logical file order change), headers will be written incorrectly and groups may be split. | US-007 |
| Billing month loop has no guard | The loop that iterates SPM576 to advance the billing month has no maximum iteration counter. A data error that prevents the month from advancing could cause the program to loop indefinitely. | US-002 |
| Nov 2024 age rule is a code change | The rule that sets birth date FROM to zero for age-to >= 13 is embedded in the source code. Any change to the age threshold (e.g. changing 13 to 12 or 14) requires a source code change and recompile. | US-008 |
| No internal authentication | Any job profile or user that can run KSC502CL will immediately delete all KIOSK data. Access must be strictly controlled at the job scheduler and menu level. | US-001 |

---

## Section 12: Considerations for Modernisation

1. Replace the full-delete-and-rebuild pattern with an incremental update strategy (insert new, update changed, delete removed) to eliminate the KIOSK data gap risk during batch runs.
2. Add error logging or a job log message when a GST code is not found, when a course fee is zero, or when the NEXTDATE file contains a suspicious date value.
3. Implement a loop guard counter in the billing month iteration (UPDCLD) to prevent infinite loops on bad data.
4. Convert the processing date source to an explicit parameter rather than a file override (OVRDBF), making the date configuration explicit and auditable.
5. Replace the OPM RPG program model with ILE RPG free-format for improved maintainability and structured exception handling.
6. Convert direct file I/O to embedded SQL to simplify the multi-file fee and age lookup logic, reduce indicator dependency, and improve query flexibility.
7. Externalise the OPTIONS key constants (7503, 8202, 8252, 9396) into named configuration values rather than hard-coded numeric keys.
8. Add a confirmation or dry-run mode that shows what would be uploaded without actually modifying the KIOSK tables.
9. The Nov 2024 age-13 threshold (BR-017) should be configurable from the OPTIONS file rather than hard-coded in source.
10. The SPM744 and SPM576 sub-programs are shared dependencies across many modules. Modernisation teams should plan for a consistent migration strategy for these shared services.
