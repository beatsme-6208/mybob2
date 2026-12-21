# Studio Receipt In Advance Listing -- User Stories

**Module:** S647 -- Studio Receipt In Advance Listing
**Primary Program:** SPM108CL / SPM108
**Document Standard:** Business View v2

---

## Epic 1: Access and Authorisation

### US-001: Open the Listing Selection Screen

**As a** studio finance user,
**I want** to open the Studio Receipt In Advance Listing selection screen from
the menu,
**So that** I can prepare the receipt in advance listing for my schools.

**Acceptance Criteria:**

- **Given** I am logged in and I select the menu option for Studio Receipt In
  Advance Listing,
  **When** the screen opens,
  **Then** I see the school entry (with the hint "(Blank = all authorised
  schools)"), the Report Date As At pre-filled with today's date
  (DD/MM/YYYY), the two report options, the optional Run at Date / Run at Time
  fields, and the command-key legend (Cmd 01 = Return, Cmd 02 = Multi School,
  Cmd 07 = Accept Selections).

- **Given** I launch the module,
  **When** the program starts,
  **Then** no program-level authorisation check (SGM580/GETUSR) is performed;
  access is controlled by menu authority only.

---

### US-002: Check My Authorisation for the School I Enter

**As a** studio finance user,
**I want** the system to check that I am authorised for the school I enter,
**So that** I cannot prepare a listing for a school I have no access to.

**Acceptance Criteria:**

- **Given** I enter a valid school number that I am authorised for,
  **When** the screen validates the entry,
  **Then** the school name is displayed next to the school number.

- **Given** I enter a valid school number that I am not authorised for,
  **When** the screen validates the entry,
  **Then** the message "You are not authorised to access this school." appears
  and the school field is highlighted.

- **Given** I enter a school number that does not exist,
  **When** the screen validates the entry,
  **Then** the message "School selected does not exist." appears and the school
  field is highlighted.

- **Given** I leave the school number blank or use multi-school selection,
  **When** the screen validates,
  **Then** no per-school authorisation check is performed.

---

## Epic 2: School Scope Selection

### US-003: Select a Single School

**As a** studio finance user,
**I want** to enter one school number,
**So that** the listing covers that school only.

**Acceptance Criteria:**

- **Given** I enter a school number that exists and I am authorised for,
  **When** the screen validates,
  **Then** the school name appears beside the number and I may proceed.

- **Given** I enter an unknown school number,
  **When** I proceed,
  **Then** "School selected does not exist." appears and I stay on the screen.

- **Given** I accept the selection with a single school entered,
  **When** the control program prepares the batch job,
  **Then** that school number is recorded in a temporary work-file member that
  the report job consumes.

---

### US-004: Select Multiple Schools

**As a** studio finance user,
**I want** to pick several schools at once,
**So that** one listing run covers all of them.

**Acceptance Criteria:**

- **Given** I press Cmd 02 (Multi School),
  **When** the multi-school selection screen (SST632) returns with one or more
  schools selected,
  **Then** the school number field is blanked and locked against entry and its
  label shows "Multi-selected".

- **Given** I press Cmd 02 and select nothing,
  **When** I return to this screen,
  **Then** the school field is editable again and its label shows
  "(Blank = all authorised schools)".

- **Given** the school field shows "Multi-selected",
  **When** I proceed,
  **Then** the single-school existence and authorisation checks are skipped.

---

### US-005: Leave the School Blank for All Schools

**As a** studio finance user,
**I want** to leave the school field blank,
**So that** the listing covers all authorised schools.

**Acceptance Criteria:**

- **Given** I leave the school number blank,
  **When** I accept the selection,
  **Then** no school row is written to the work-file and the batch job
  receives an "all/multi" flag.

- **Given** the batch job runs with the "all/multi" flag and an empty work-file
  member,
  **When** the report program (SPM109JQ) builds the school list,
  **Then** the listing is expected to cover all authorised schools. The exact
  resolution cannot be determined from this module's source (SPM109JQ not
  staged).

---

## Epic 3: Report Parameters

### US-006: Set the Report Date As At

**As a** studio finance user,
**I want** to choose the "as at" date of the listing,
**So that** the report reflects the position at a specific date.

**Acceptance Criteria:**

- **Given** the screen opens,
  **When** I view the Report Date As At field,
  **Then** it is pre-filled with the current system date in DD/MM/YYYY format.

- **Given** I blank the Report Date As At field,
  **When** I proceed,
  **Then** the message "Report date as at must not be blank !" appears and the
  date field is highlighted.

- **Given** I enter a date that is not a valid calendar date,
  **When** I proceed,
  **Then** the message "Report date as at must be in YYYYMM format." appears
  (the stored message text does not match the actual DD/MM/YYYY format
  checked).

- **Given** I enter a date outside the permitted year range,
  **When** I proceed,
  **Then** the year-range utility's error message appears.

---

### US-007: Choose the Report Variants

**As a** studio finance user,
**I want** to mark which report variant(s) to produce,
**So that** I get a details listing, a summary listing, or both.

**Acceptance Criteria:**

- **Given** I mark option 1 (Details by School) and/or option 2 (Summary By
  School, Item Month) with X,
  **When** I proceed,
  **Then** the marked variant(s) are passed to the batch job.

- **Given** I mark neither option,
  **When** I proceed,
  **Then** the message "At least one report must be selected." appears and both
  report fields are highlighted.

- **Given** I mark both options,
  **When** I accept,
  **Then** both variants are queued in the batch job.

---

### US-008: Schedule the Run for Later

**As a** studio finance user,
**I want** to specify a Run at Date and Run at Time,
**So that** the report runs later instead of immediately.

**Acceptance Criteria:**

- **Given** I leave both Run at Date and Run at Time blank,
  **When** I accept,
  **Then** the job is submitted to run as soon as possible.

- **Given** I enter a Run at Time but leave the Run at Date blank,
  **When** I proceed,
  **Then** the message "Invalid Run at Date entered." appears and the Run at
  Date field is highlighted (stored message pairing -- see US-009 note).

- **Given** I enter a Run at Date but leave the Run at Time blank,
  **When** I proceed,
  **Then** the message "Run at Time can only be 0 if the Run at Date is blank."
  appears and the Run at Time field is highlighted.

- **Given** I enter a Run at Date that is not a valid calendar date or is
  outside the permitted year range,
  **When** I proceed,
  **Then** "Invalid Run at Date entered." or the year-range utility's error
  message appears.

- **Given** I enter a Run at Date earlier than today,
  **When** I proceed,
  **Then** "Run at Date cannot be before Current Date." appears.

- **Given** I enter a Run at Time that is not between 00:00:00 and 23:59:59, or
  the Run at Date is today and the time is not later than the current system
  time,
  **When** I proceed,
  **Then** "Invalid Run at Time entered." appears.

---

## Epic 4: Submission and Exit

### US-009: Accept and Submit the Report

**As a** studio finance user,
**I want** to confirm my selections and hand them to the system,
**So that** the report is produced without further action from me.

**Acceptance Criteria:**

- **Given** all validations pass and I press Cmd 07 (Accept Selections),
  **When** the control program runs,
  **Then** a batch job named SDO_RAS running the report program SPM109JQ is
  submitted, passing the as-at date, the two report flags, the all/multi flag
  and the work-file member name.

- **Given** the job is submitted,
  **When** the control program displays the result,
  **Then** the job status message for SDO_RAS is shown to me.

- **Given** a Run at Date and Time were entered,
  **When** the job is submitted,
  **Then** it is scheduled at that date and time on the job queue taken from
  control option 8228.

- **Given** no Run at Date/Time were entered,
  **When** the job is submitted,
  **Then** it runs immediately on the same job queue.

---

### US-010: Cancel and Leave

**As a** studio finance user,
**I want** to leave the screen without submitting,
**So that** no unwanted report run is queued.

**Acceptance Criteria:**

- **Given** I press Cmd 01 (Return) at any point,
  **When** the control program runs,
  **Then** the temporary work-file member is deleted, all file overrides are
  cleared, and no batch job is submitted.

- **Given** I cancel,
  **When** the screen closes,
  **Then** I return to the calling menu with no trace of the abandoned
  selection.

---

## Appendix: Programs Called by This Module

| Caller | Program | Purpose |
|---|---|---|
| SPM108CL | MBRGET / ADDMBR / ZAPMBR | Create and delete the temporary WRKDLC member |
| SPM108CL | MENU16 | Look up control option 8228 (job queue name) |
| SPM108CL | SPM109JQ | Batch report program (job SDO_RAS) |
| SPM108CL | MSGJOBQ | Display job submission status |
| SPM108 | SST632 | Multi-school selection screen (Cmd 02) |
| SPM108 | SGM527 | User-to-school authorisation check |
| SPM108 | SGM525 | Calendar date format check |
| SPM108 | DAT507 | DMY to YMD date conversion |
| SPM108 | DAT506 | Year range validation |
| SPM108 | DAT505 | Split date into date part and century |
| SPM108 | IDATE | Calendar date validation |
| SPM108 | DATCHG | Date format conversion |
| SPM108 | DATE10 | Screen date with century |
| SPM108 | DATGET | Current system date |
