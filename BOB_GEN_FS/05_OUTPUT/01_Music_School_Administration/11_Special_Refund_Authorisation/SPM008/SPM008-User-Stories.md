# Special Refund Authorisation
## User Stories (Business View)
### Yamaha Music (Asia) -- Music School Administration

**Document Version:** 1.0
**Standard:** Business View v2
**Generated:** December 2026
**Module:** Special Refund Authorisation (SPM008CL)

---

## Metadata

| Field | Value |
|---|---|
| Module | Special Refund Authorisation |
| Primary Program | SPM008CL |
| Business Area | School Finance / Student Accounts |
| Primary Users | School administrators with authority level 1 |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

This module is accessed from the school administration menu. The CL controller (SPM008CL) is invoked by the menu option; it validates the operator's authority level before the entry screen appears.

| Menu | Option | Called Program |
|---|---|---|
| School Administration Menu | Special Refund Authorisation | SPM008CL |

**Note:** The exact menu option number is not in the available source. Confirm with the school administration team.

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authority enforcement and feature configuration |
| Epic 2: Student Selection and Eligibility | US-002, US-003 | Student lookup and AP balance validation |
| Epic 3: Authorisation Confirmation | US-004, US-005 | Higher-authority confirmation and class reference |
| Epic 4: AP Record Review and Authorisation | US-006, US-007, US-008 | Subfile display, record selection, and exit |

---

## Epic 1: Access and Security

---

### US-001: Access Special Refund Authorisation

**As a** school administrator,
**I want to** open the Special Refund Authorisation screen,
**so that** I can process an override refund for a pre-approved student.

**Priority:** P0 | **Confidence:** High | **Status:** Partial (SPM034 called downstream -- source not found)

**Acceptance Criteria:**
- Given I am an operator with authority level 1 or higher
- When I select the Special Refund Authorisation option from the menu
- Then the system verifies my authority and displays the entry screen (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1)

- Given I am an operator with less than authority level 1
- When I select the option from the menu
- Then the authority check terminates my session before the screen appears and I am returned to the menu

- Given no authorised student is configured in the system options (see BR-003)
- When I successfully access the screen
- Then the screen appears normally but no student will pass the authorisation check until the configuration is restored by an administrator

**Business Rules Covered:** BR-001, BR-003, BR-009

**User Interface:**
Screen: (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1) -- mode: Student Number Entry
Fields visible: Store description (top of screen), current date, student number entry field, error message area
Action keys available: CF01 (Return), CF02 (Class Enquiry), CF03 (Search Student), CF07 (Accept)

**Notes for Business Owners:** The pre-authorisation configuration (which student is approved) must be set before accessing the module. See BR-002, BR-003, and BR-009.

---

## Epic 2: Student Selection and Eligibility

---

### US-002: Search for a Student

**As a** school administrator,
**I want to** use the student search popup to find a student by name or partial number,
**so that** I can populate the student number field without needing to know the exact number.

**Priority:** P1 | **Confidence:** High | **Status:** Partial (SST501 available but source not in this analysis scope)

**Acceptance Criteria:**
- Given I am on the entry screen (green-screen title: 'Special Refund Authorisation')
- When I press CF03 (Search Student)
- Then the student search popup is displayed

- Given I have selected a student from the search popup
- When the popup closes
- Then the student number field on the main screen is populated with the selected student number

- Given I press CF03 without entering anything in the search popup
- When the popup closes without selection
- Then the student number field remains unchanged

**Business Rules Covered:** BR-004

**User Interface:**
Screen: (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1) -- mode: Student Number Entry
Action keys available: CF03 (Search Student -- invokes SST501 popup)

---

### US-003: Validate Student Eligibility for Refund Override

**As a** school administrator,
**I want to** submit the student number for validation,
**so that** the system confirms the student is registered and holds an active AP balance before I proceed.

**Priority:** P0 | **Confidence:** High | **Status:** Confirmed

**Acceptance Criteria:**
- Given I have entered a student number and pressed CF07 (Accept) or Enter
- When the student number field is blank or zero
- Then the screen displays "Please enter a valid student number !" and I must try again (BR-004)

- Given I have entered a student number
- When the number is not found in the student master
- Then the screen displays "Student number does not exist." and I must correct the number (BR-005)

- Given the student exists in the student master
- When the system checks the AP ledger and finds no active AP record for this student
- Then the screen displays "Student does not have AP to be authorised for REFUND !" and I cannot proceed (BR-006)

- Given the student exists and has at least one active AP record
- When all three eligibility checks pass
- Then the system proceeds to the authority confirmation check (see US-004)

**Business Rules Covered:** BR-004, BR-005, BR-006

**User Interface:**
Screen: (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1) -- mode: Student Number Entry and Validation
Fields visible: Student number entry field, student name (populated after successful lookup), error message area
Action keys available: CF07 (Accept)

---

## Epic 3: Authorisation Confirmation

---

### US-004: Confirm Higher Authorisation for Named Student

**As a** school administrator,
**I want to** confirm that the entered student is the one approved for special refund override in the current system configuration,
**so that** only the administrator-designated student can be processed.

**Priority:** P0 | **Confidence:** High | **Status:** Confirmed

**Acceptance Criteria:**
- Given the student has passed all eligibility checks (US-003)
- When the entered student number matches the pre-authorised number held in system configuration
- Then the AP Refund Authorisation subfile opens for that student (see US-006)

- Given the student has passed eligibility checks
- When the entered student number does NOT match the pre-authorised number in configuration
- Then the screen displays "Please get HIGHER Authorisation approve for the student !" and I must escalate to an administrator to update the configuration (BR-007)

- Given system configuration has not been set (or is set to zero)
- When any student number is entered
- Then the check always fails because no real student has number zero (BR-003)

**Business Rules Covered:** BR-002, BR-003, BR-007, BR-009

**User Interface:**
Screen: (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1) -- mode: Authorisation Confirmation
Error message area: shows "Please get HIGHER Authorisation approve for the student !" on failure

**Notes for Business Owners:** This is the core security gate of the module. Only one student at a time can be pre-approved. Administrators must update the system configuration before each use and are advised to reset it after use to prevent unintended carry-over authorisations.

---

### US-005: View Class Enquiry for a Student

**As a** school administrator,
**I want to** view the class enquiry for the entered student number without leaving the main screen,
**so that** I can verify the student's course enrolment details as a reference when processing their refund.

**Priority:** P2 | **Confidence:** High | **Status:** Partial (SST604 available but source not in this analysis scope)

**Acceptance Criteria:**
- Given I have entered a student number on the main screen
- When I press CF02 (Student Class Enquiry)
- Then the class enquiry program (SST604) is invoked for that student number

- Given CF02 is pressed without a student number
- When SST604 receives a zero/blank number
- Then the behaviour is determined by SST604 (source not in scope for this document)

- Given I have finished reviewing the class enquiry
- When I return from the class enquiry screen
- Then I am back on the main entry screen and my entered student number is preserved

**Business Rules Covered:** -- (reference only)

**User Interface:**
Screen: (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1) -- mode: Student Number Entry
Action keys available: CF02 (Student Class Enquiry)

---

## Epic 4: AP Record Review and Authorisation

---

### US-006: Review Active AP Records in Subfile

**As a** school administrator,
**I want to** see a list of the student's active Accounts Payable records,
**so that** I can identify which AP records are eligible and choose the one to authorise.

**Priority:** P0 | **Confidence:** High | **Status:** Partial (SPM034 downstream -- source not found)

**Acceptance Criteria:**
- Given all validations in US-003 and US-004 have passed
- When the AP Refund Authorisation subfile opens
- Then a list of the student's active, unprocessed AP records is displayed (BR-008)

- Given an AP record is in the subfile
- When I review its row
- Then I can see: school name, course unit name, AP balance (outstanding refund amount), AP record creation date, and authorisation text (if available)

- Given the student has no AP records that are both active AND unprocessed
- When the subfile loads
- Then the subfile is empty (even though the earlier step confirmed an active record existed -- this may indicate a data timing edge case requiring finance team investigation)

**Business Rules Covered:** BR-008

**User Interface:**
Screen: AP Refund Authorisation subfile (DDS record format: SCRN2 within SPM033FM) -- mode: Subfile Review
Fields visible per row: selection field, school short name, course unit name, AP balance, creation date, authorisation text
Page size: 12 records

---

### US-007: Select an AP Record for Authorisation

**As a** school administrator,
**I want to** select a specific AP record from the subfile by entering 'X',
**so that** the authorisation processing program is called for that record and the refund override is completed.

**Priority:** P0 | **Confidence:** Medium | **Status:** Blocked (SPM034 source not found in BIBASSRC)

**Acceptance Criteria:**
- Given the AP Refund Authorisation subfile is displayed with active records
- When I enter 'X' in the selection field next to a record
- Then the authorisation processing program (SPM034) is called with the store number, student number, student type, and AP record number

- Given SPM034 completes
- When control returns to the subfile
- Then the subfile is refreshed to reflect the updated AP record status

- Given SPM034 is not available at runtime
- When I attempt to select a record
- Then the behaviour is unknown -- SPM034 source is not available for analysis and its exact outcome cannot be confirmed

**Business Rules Covered:** BR-008

**User Interface:**
Screen: AP Refund Authorisation subfile (DDS record format: SCRN2 within SPM033FM) -- mode: Record Selection
Action: Enter 'X' in the selection field (SEL) next to the target AP record

**Notes for Business Owners:** The final authorisation step depends on SPM034, which cannot be located in the source library. The business impact of this step (what database records are updated, what notifications are sent) requires confirmation from the technical team.

---

### US-008: Exit the Module

**As a** school administrator,
**I want to** exit the Special Refund Authorisation screen and return to the menu,
**so that** I can conclude the session cleanly without leaving the screen open.

**Priority:** P0 | **Confidence:** High | **Status:** Confirmed

**Acceptance Criteria:**
- Given I am on the main entry screen (green-screen title: 'Special Refund Authorisation')
- When I press CF01 (Return)
- Then the program ends and control returns to the school administration menu

- Given I am on the AP Refund Authorisation subfile screen
- When I press CF01 (Return) on the subfile
- Then control returns to the main entry screen (SPM008)

- Given I am on the main entry screen after returning from the subfile
- When I press CF01 again
- Then control returns to the menu

**Business Rules Covered:** -- (navigation only)

**User Interface:**
Screen: (green-screen title: 'Special Refund Authorisation', DDS record format: SCRN1)
Action keys available: CF01 (Return / Exit)

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SPM034 source not available | The final step of AP authorisation is performed by SPM034, which is not in the source library. Its exact processing (which records are updated, what is written) cannot be documented from available source. | US-007 |
| SPMRFA not in source library | The authorisation text reference file enriches the subfile display but its source is not available. If the file is absent or empty at runtime, authorisation text will be blank in the subfile. | US-006 |
| Single-student configuration | Only one student at a time can be pre-approved for override. Multiple simultaneous requests require sequential processing with OPTIONS updates between each. | US-004 |
| No automatic reset of OPTIONS | No visible reset mechanism exists in this module. Administrators must manually reset the authorised student number after use to prevent unintended carry-over. | US-001, US-004 |
| Silent feature disable | If the OPTIONS key is absent, the system gives ERR,6 for all students with no indication that the configuration is missing. Operators may misread this as an authority problem rather than a configuration issue. | US-001, US-004 |
| Dead error messages | Two error messages (student type related) are defined in the program but never shown by any current code path. Business owners should confirm if student type validation was removed intentionally. | -- |
| No audit trail on authorisation | Within this application, there is no log of who performed a special refund authorisation, for which student, or on which date. External journal-based change tracking is the only audit mechanism. | US-007 |

---

## Considerations for Modernisation

1. Replace the single-student OPTIONS configuration with a proper authorisation request table supporting multiple concurrent pre-approvals, each with a timestamp and approving manager ID.
2. Introduce a dual-approval workflow: one manager configures the override, a second independent manager confirms it before the operator can proceed.
3. Add a visible configuration status indicator on the main screen so operators know immediately whether the feature is active and which student is configured.
4. Implement automatic time-expiry on authorisations -- the pre-approval should expire after a configurable window (e.g., 1 business day) to prevent forgotten configurations.
5. Build an authorisation audit log recording every special refund authorisation: operator ID, student number, AP record reference, timestamp, and outcome.
6. Replace the compile-time error message array with an IBM i Message File (MSGF) to support translation, versioning, and centralised message management.
7. Obtain or recreate the SPM034 source to complete the full audit trail of what happens when an AP record is selected and authorised.
8. Add a supervisor confirmation step (a second screen requiring a supervisor to enter their own credentials) rather than relying on the OPTIONS file as the authority gate.

---

*End of SPM008 User Stories*
*Standard: Business View v2 -- no RPG field names, indicators, or opcodes*
*Generated: December 2026 -- Session 24*
