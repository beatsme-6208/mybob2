# Kiosk Course Schedule Upload
## User Stories

**Module:** Kiosk Course Schedule Upload
**Primary Program:** KSC502CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## 1. Document Purpose

This document describes the user stories for the Kiosk Course Schedule Upload module. Because this module runs entirely as a batch job with no interactive screens, all user stories are written from the perspective of the **Operations Scheduler** or **System Administrator** who is responsible for triggering, monitoring, and maintaining the nightly rebuild process.

---

## 2. User Roles

| Role | Description |
|---|---|
| Operations Scheduler | The person or automated process that triggers the nightly KIOSK rebuild job |
| System Administrator | Responsible for configuring the NEXTDATE file, job scheduler, and system options |
| Data Administrator | Responsible for maintaining the system options (GST codes, fees, deposit amounts) |
| Course Administrator | Responsible for maintaining the class schedule records that feed this rebuild |

---

## 3. Epic Summary

| Epic | Title | Stories |
|---|---|---|
| EP-01 | Schedule Rebuild Execution | US-001 |
| EP-02 | Class Load Inactivation | US-002, US-003 |
| EP-03 | Fee and Financial Calculation | US-004, US-005 |
| EP-04 | Age Eligibility Filtering | US-006, US-008 |
| EP-05 | KIOSK Data Organisation | US-007 |

---

## 4. User Stories

---

### US-001: Run the KIOSK Schedule Rebuild

**Epic:** EP-01 Schedule Rebuild Execution
**Priority:** P0 (Critical)
**Business Rules:** BR-001, BR-019

**As an** Operations Scheduler,
**I want to** trigger the nightly KIOSK course schedule rebuild,
**So that** the KIOSK self-service terminal always shows the most current and accurate course schedule for the next business day.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | When the job is triggered, all existing KIOSK schedule header and detail records are completely deleted before any new records are written. |
| AC-02 | The rebuild uses the date from the NEXTDATE file (not the current system clock) as the processing date for all eligibility calculations. |
| AC-03 | The job completes without requiring any user interaction. |
| AC-04 | After a successful run, the KIOSK reflects the fully rebuilt schedule. |

**Notes:** If the job fails between the delete step and the upload step, the KIOSK will display no data until the next successful run. There is no rollback mechanism.

---

### US-002: Inactivate Expired or Depleted Class Slots

**Epic:** EP-02 Class Load Inactivation
**Priority:** P0 (Critical)
**Business Rules:** BR-004, BR-005, BR-006

**As an** Operations Scheduler,
**I want** the rebuild to automatically inactivate class schedule records that are no longer valid,
**So that** sold-out, expired, or inactive classes do not appear on the KIOSK.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | A schedule record is inactivated if the class cannot be found in the class registry. |
| AC-02 | A schedule record is inactivated if the class is marked as inactive in the class master. |
| AC-03 | A schedule record is inactivated if its remove date has passed as of the processing date. |
| AC-04 | A schedule record is inactivated if the available seat balance has reached zero. |
| AC-05 | A schedule record is inactivated if the last billing month has fallen behind the schedule's start month. |
| AC-06 | When a record is inactivated, any seats previously reserved against that class are released back in the class master. |

**Notes:** The billing month is computed by calling SPM576 iteratively. No loop guard currently exists -- a data error that prevents billing month advancement could cause the job to run indefinitely.

---

### US-003: Upload Only Active In-Date Schedule Records

**Epic:** EP-02 Class Load Inactivation
**Priority:** P0 (Critical)
**Business Rules:** BR-002, BR-003

**As an** Operations Scheduler,
**I want** only currently active and in-window schedule records to be uploaded to the KIOSK,
**So that** students browsing the KIOSK see only relevant and bookable courses.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | Only records with an Active status are considered for upload. |
| AC-02 | A record is only uploaded if the processing date is on or after its publish date. |
| AC-03 | A record is only uploaded if the processing date is strictly before its remove date. |
| AC-04 | Records outside the publish window are silently skipped (no error raised). |

---

### US-004: Calculate Course Fee for KIOSK Display

**Epic:** EP-03 Fee and Financial Calculation
**Priority:** P0 (Critical)
**Business Rules:** BR-007, BR-008, BR-009, BR-010

**As a** Course Administrator,
**I want** the KIOSK to display the correct total course fee for each class slot,
**So that** students can make an informed enrolment decision based on accurate pricing.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | The course fee is first looked up for the specific store; if not found, the all-store fee (store zero) is used as a fallback. |
| AC-02 | The displayed fee is the sum of four components: tuition, facility, miscellaneous, and assessment fee. |
| AC-03 | The total fee is multiplied by the number of billing months defined in the fee term for the course. |
| AC-04 | GST is calculated using the standard GST rate retrieved from the system options (option code 7503) and the GST rate table. |
| AC-05 | If no fee is found for the store or as an all-store fallback, the KIOSK fee is shown as zero. No error is raised. |
| AC-06 | If the GST code from system options is not found in the GST rate table, the GST rate defaults to zero. No error is raised. |

---

### US-005: Calculate Registration Fee and Deposit for KIOSK Display

**Epic:** EP-03 Fee and Financial Calculation
**Priority:** P0 (Critical)
**Business Rules:** BR-011, BR-012, BR-013

**As a** Course Administrator,
**I want** the KIOSK to show the correct registration fee and deposit amount for each slot,
**So that** students know the full upfront cost before they enrol.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | The registration fee is retrieved from the system options (option code 8202); GST is applied using the standard GST rate. |
| AC-02 | The deposit GST rate is retrieved separately from system options (option code 9396) and may differ from the standard GST rate. |
| AC-03 | The deposit amount is retrieved from the deposit lookup service (SPM744) using the store's deposit account number. |
| AC-04 | If the registration fee option record is not found, the registration fee is shown as zero. |
| AC-05 | If the deposit lookup returns nothing, the deposit is shown as zero. |

---

### US-006: Compute Age Range for Course Eligibility Filter

**Epic:** EP-04 Age Eligibility Filtering
**Priority:** P1 (High)
**Business Rules:** BR-015, BR-016, BR-018

**As a** Student browsing the KIOSK,
**I want** to see only courses that are appropriate for my age,
**So that** I do not attempt to book a class I am not eligible to attend.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | The latest eligible birth date (birth date TO) is computed by subtracting the course minimum age (in months) from the class actual start date. |
| AC-02 | The earliest eligible birth date (birth date FROM) is computed by subtracting the course maximum age (in months) from the class actual start date, plus one day. |
| AC-03 | Age limits in months are capped at 999 months to prevent arithmetic overflow. |
| AC-04 | If age-from and age-to are both zero, no age filter is applied (birth dates default to zero). |

---

### US-007: Group Schedule Records by Store and Course

**Epic:** EP-05 KIOSK Data Organisation
**Priority:** P0 (Critical)
**Business Rules:** BR-014

**As a** Student browsing the KIOSK,
**I want** course schedule information to be organised by school location and course,
**So that** I can quickly find available time slots for the course I want at my preferred school.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | One KIOSK header record is written per unique combination of store number and course code. |
| AC-02 | The header record contains the course description and the widest birth date range across all detail records in that group. |
| AC-03 | The grouping is based on input records being read in store + course code order. |

**Notes:** If input records arrive in a different order, grouping may be incorrect. The input logical file must be maintained in store + course code sequence.

---

### US-008: Apply Age Rule for Teens and Adults (Nov 2024)

**Epic:** EP-04 Age Eligibility Filtering
**Priority:** P1 (High)
**Business Rules:** BR-017

**As a** Course Administrator,
**I want** teen and adult courses to have no upper age restriction on the KIOSK,
**So that** eligible students of any age above the course minimum are not incorrectly excluded.

**Acceptance Criteria:**

| # | Criterion |
|---|---|
| AC-01 | If a course's upper age limit (age-to) is 13 years or more, the birth date FROM field is set to zero (no upper age cap). |
| AC-02 | This rule applies regardless of what the age-to computation would otherwise produce. |

**Notes:** The 13-year threshold is hard-coded in source. Any change requires a source code amendment and recompile.

---

## 5. Story Map

| Journey Step | EP-01 Rebuild | EP-02 Inactivation | EP-03 Fees | EP-04 Age | EP-05 Data |
|---|---|---|---|---|---|
| Trigger job | US-001 | | | | |
| Clean expired slots | | US-002 | | | |
| Filter for upload | | US-003 | | | |
| Compute fees | | | US-004, US-005 | | |
| Compute age ranges | | | | US-006, US-008 | |
| Write to KIOSK | | | | | US-007 |

---

## 6. Known Gaps and Risks

| Gap | Affected Story | Business Risk |
|---|---|---|
| Full-delete rebuild with no rollback | US-001 | KIOSK shows no data if job fails mid-run |
| Silent zero for missing GST or fees | US-004, US-005 | Incorrect fees displayed; no alert raised |
| Processing date not validated | US-001 | Wrong date in NEXTDATE causes all calculations to be incorrect |
| Billing month loop has no guard | US-002 | Bad data could cause infinite loop |
| Age 13 threshold hard-coded | US-008 | Threshold change requires source code change and recompile |
| No internal authentication | US-001 | Accidental invocation deletes all KIOSK data immediately |

---

## 7. AS/400 Files Downloaded This Session

**None.** All source files for KSC502CL were already staged locally in `01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\` prior to this session.
