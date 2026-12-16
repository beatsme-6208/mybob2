# Special Refund Authorisation
## Business Rules Wiki
### Yamaha Music (Asia) -- Music School Administration

**Document Version:** 1.0
**Standard:** Business View v2
**Generated:** December 2026
**Module:** Special Refund Authorisation (SPM008CL)

---

## Section 1: System Overview

The **Special Refund Authorisation** module allows high-authority school staff to bypass the standard refund restriction system for a single, pre-configured student. It is used when a student holds an outstanding Accounts Payable (AP) balance that cannot be processed through normal channels. An operator with the required authority level can enter the student number, confirm that an active AP balance exists, and hand the record to the AP Refund Authorisation subfile for processing.

| Program | Type | Purpose |
|---|---|---|
| SPM008CL | CL Controller | Verifies operator authority level; launches the main program |
| SPM008 | Interactive RPG | Accepts student number; validates against student master and AP ledger; enforces authorisation config |
| SPM008FM | Display File | Green screen: 'Special Refund Authorisation' (SCRN1) |
| SPM033 | Interactive RPG | Displays subfile of active AP records for the student; routes selected record to authorisation processing |

---

## Section 2: How to Access

This module is accessed from a school administration menu option. The CL controller (SPM008CL) is called by the menu, which first verifies that the operator holds the required access level before the main screen appears.

| Menu | Option | Called Program |
|---|---|---|
| School Administration Menu | Special Refund Authorisation | SPM008CL |

**Note:** The menu reference number is not defined in the available source code. Confirm the exact menu option number with the school administration team.

---

## Section 3: User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Access Special Refund Authorisation | P0 | BR-001, BR-009 |
| US-002 | Search for a Student | P1 | BR-004 |
| US-003 | Validate Student Eligibility for Refund Override | P0 | BR-004, BR-005, BR-006 |
| US-004 | Confirm Higher Authorisation for Named Student | P0 | BR-002, BR-003, BR-007, BR-009 |
| US-005 | View Class Enquiry for a Student | P2 | -- |
| US-006 | Review Active AP Records in Subfile | P0 | BR-008 |
| US-007 | Select an AP Record for Authorisation | P0 | BR-008 |
| US-008 | Exit the Module | P0 | -- |

---

## Section 4: Business Rules

### BR-001: Minimum Authority Level Required

**Rule:** Only operators holding at least authority level 1 may access this module.

**Detail:** The CL controller calls the central authority-checking program before the main screen is displayed. If the operator does not hold the required level, the session is terminated and the main screen is never shown.

**Business Impact:**
- Pass: The main screen (green-screen title: 'Special Refund Authorisation') is displayed.
- Fail: The session is terminated silently before the screen appears. The operator is returned to the menu.

**Related Stories:** US-001

---

### BR-002: Authorised Student Set in System Configuration

**Rule:** The student number eligible for special refund override is held in the system configuration table (OPTIONS), not hard-coded into the program.

**Detail:** When the module starts, it reads a specific key from the system options table. The value stored against that key is the student number currently approved for override. This value is set by an administrator before the module is used for a particular student.

**Business Impact:**
- Pass: The authorised student number is loaded and used for validation later in the session.
- Fail: If the key is absent, the authorised student number defaults to zero (see BR-003).

**Related Stories:** US-004

---

### BR-003: Feature Disabled When No Authorised Student Configured

**Rule:** If no authorised student number is configured in the system options, the special refund authorisation feature is effectively disabled for all students.

**Detail:** When the system options key is absent, the module sets the authorised student number to zero. Because no real student has the number zero, every student entered will fail the authorisation check at step 4 of the validation sequence, and no special refund authorisation can be completed.

**Business Impact:**
- Pass: Authorised student number is loaded; feature operates normally.
- Fail: Every student entered will receive the message "Please get HIGHER Authorisation approve for the student !" -- no refund authorisations can be completed until an administrator restores the configuration.

**Related Stories:** US-001, US-004

---

### BR-004: Student Number Must Be Entered

**Rule:** The operator must enter a student number before submitting the form.

**Business Impact:**
- Pass: Validation proceeds to the next step.
- Fail: The screen displays "Please enter a valid student number !" and waits for the operator to try again.

**Related Stories:** US-002, US-003

---

### BR-005: Student Must Exist in Student Master

**Rule:** The entered student number must exist as a registered student in the student master records.

**Business Impact:**
- Pass: The student's name is retrieved and shown on screen. Validation proceeds.
- Fail: The screen displays "Student number does not exist." and the operator must re-enter.

**Related Stories:** US-003

---

### BR-006: Student Must Hold an Active AP Balance

**Rule:** The student must have at least one active Accounts Payable record before the special refund authorisation subfile can be opened.

**Detail:** The system checks the AP ledger for a record in active status for the student. If no such record exists, the student is not eligible for this process.

**Business Impact:**
- Pass: Validation proceeds to the authority check.
- Fail: The screen displays "Student does not have AP to be authorised for REFUND !" and the operator must try a different student or investigate the AP balance with the finance team.

**Related Stories:** US-003

---

### BR-007: Student Must Match the Pre-Authorised Student Number

**Rule:** The student number entered by the operator must exactly match the authorised student number held in the system configuration (see BR-002). Any other student number is blocked.

**Detail:** This ensures that only the student specifically approved by an administrator (via the system configuration update) can receive a special refund authorisation in any given session. If the operator needs to process a different student, an administrator must first update the system configuration.

**Business Impact:**
- Pass: All validations are satisfied. The AP Refund Authorisation subfile opens for the student.
- Fail: The screen displays "Please get HIGHER Authorisation approve for the student !" The operator cannot proceed and must escalate to an administrator to update the configuration.

**Related Stories:** US-004

---

### BR-008: Only Active, Unprocessed AP Records Are Displayed

**Rule:** The AP Refund Authorisation subfile shows only records with an active status that have not yet been reprocessed.

**Detail:** Records are filtered to those in 'active' status and with a reprocess flag of zero (not yet processed). This ensures the operator sees only records that are genuinely awaiting authorisation, not historical or already-processed entries.

**Business Impact:**
- Pass: Subfile loads with the eligible AP records for the student.
- Fail (no qualifying records): The subfile is empty. The student appears to have no actionable AP records despite passing the earlier active-status check. This edge case may require finance team investigation.

**Related Stories:** US-006, US-007

---

### BR-009: Single-Student Configuration Constraint

**Rule:** The system supports only one pre-authorised student number at a time. The configuration must be updated by an administrator before each use and should be reset afterwards.

**Detail:** Because the authorised student number is stored as a single value in the system options, only one student can be approved at any time. If the configuration is not reset after use, any subsequent operator with authority level 1 could inadvertently authorise refunds for the same student again.

**Business Impact:**
- Pass: Administrator has set the correct student number for the current session; the feature works as intended.
- Fail: Configuration is stale (wrong student, or still set to a previous student). The operator receives ERR,6 for the intended student and cannot proceed without administrative intervention.

**Related Stories:** US-001, US-004

---

### BR-010: Dead Error Messages -- Student Type Validation

**Rule:** Two error messages relating to "student type" are defined in the program but are never triggered by the visible logic.

**Detail:** Messages "Student type must be entered." and "Student type must be 1." are present in the program's error message list. No code path in the available source activates them. They may be remnants of an earlier version of the program.

**Business Impact:** No current business impact. These dead messages represent potential confusion if the program is ever modified -- a maintainer might assume student type validation exists when it does not.

**Related Stories:** -- (no current story)

---

## Section 5: Process Flow

1. The operator selects the Special Refund Authorisation option from the school administration menu.
2. The system verifies that the operator holds at least authority level 1. If not, the session terminates.
3. The special screen (green-screen title: 'Special Refund Authorisation') is displayed. The operator's store description and the current date are shown at the top.
4. The system reads the authorised student number from system configuration when the screen loads.
5. The operator types in a student number, or presses CF03 to use the student search popup.
6. The operator may press CF02 at any time to view the class enquiry for the entered student number.
7. The operator presses CF07 (Accept) or Enter to submit.
8. The system checks: student number is not blank (rule BR-004).
9. The system checks: student exists in the student master (rule BR-005).
10. The system checks: student has at least one active AP record in the AP ledger (rule BR-006).
11. The system checks: the entered student number matches the pre-authorised number from system configuration (rule BR-007).
12. If any check fails, an error message is shown on-screen and the operator must correct the entry.
13. If all checks pass, the AP Refund Authorisation subfile opens (green-screen: SPM033).
14. The subfile shows all active, unprocessed AP records for the student, enriched with school name, course unit name, AP balance, creation date, and authorisation text.
15. The operator enters 'X' next to the record they wish to authorise.
16. The authorisation processing program (SPM034) is called to complete the action. The exact outcome is handled by SPM034 (source not available for analysis).
17. The subfile refreshes after SPM034 returns.
18. The operator presses CF01 to exit when done. Control returns to the menu.

---

## Section 6: Validation Rules

| Rule | Condition | What Happens if it Fails |
|---|---|---|
| V-001 Student number present | Student number field is left blank (zero) | "Please enter a valid student number !" is shown; screen redisplays |
| V-002 Student exists | Entered student number is not in the student master | "Student number does not exist." is shown; screen redisplays |
| V-003 Active AP balance | No active AP record found in the AP ledger for this student | "Student does not have AP to be authorised for REFUND !" is shown; screen redisplays |
| V-004 Authorised student match | Entered student number does not match the pre-authorised number in system configuration | "Please get HIGHER Authorisation approve for the student !" is shown; operator must escalate to administrator |
| V-005 Authority level | Operator does not hold authority level 1 | Session terminated before screen appears; operator returned to menu |

---

## Section 7: Security and Authorisation

| Action | Required Access | Notes |
|---|---|---|
| Access the module | Authority level 1 (enforced by the central authority check) | CL controller enforces this before the screen loads |
| Enter a student number and validate | Authority level 1 | Same check; no additional level required for entry |
| Complete a special refund authorisation | Authority level 1 + correct student pre-configured | Both access level and configuration match are required |
| Update the authorised student in system configuration | Administrative write access to OPTIONS file | Outside the scope of this module; must be performed separately |

**Risk Note:** The authorised student number is stored as a plain numeric value in the system options. Any user with write access to the system options table can change which student is authorised without audit trail. This is a significant security and audit risk in a finance-adjacent process.

---

## Section 8: Data Entities

| Entity | Description | Rule |
|---|---|---|
| Student number | Unique identifier for a registered student | Must be non-zero; must exist in student master |
| Student name | Name of the registered student | Retrieved from student master after successful lookup; displayed on screen |
| Active AP record | A refund payable record in 'active' status that has not yet been reprocessed | Must exist for the student before the subfile can open |
| AP balance | The outstanding refund amount (gross AP amount minus applied amount) | Displayed in the subfile per AP record |
| Authorised student number | The student number currently configured for special override in system options | Set by administrator; must match the entered student number for authorisation to proceed |
| Course unit | The course associated with the AP record | Retrieved and displayed in the subfile for operator reference |
| School name | Short name of the school associated with the AP record | Retrieved and displayed in the subfile for operator reference |
| Authorisation text | Supporting narrative text attached to the AP record | Retrieved and displayed in the subfile when present |

---

## Section 9: Error Messages

| Message (verbatim from source) | When Shown |
|---|---|
| Please enter a valid student number ! | Student number field is blank or zero when the operator tries to submit |
| Student number does not exist. | Entered student number is not found in the student master |
| Student does not have AP to be authorised for REFUND ! | Student exists but has no active AP record in the AP ledger |
| Please get HIGHER Authorisation approve for the student ! | Entered student number does not match the pre-authorised student in system configuration |
| Student type must be entered. | Defined in program but never triggered by visible logic (see BR-010) |
| Student type must be 1. | Defined in program but never triggered by visible logic (see BR-010) |

---

## Section 10: External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGM580 | Central authority level check | Available (BIBASSRC) |
| DAT508 | Retrieve current system date | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion | Available (BIBASSRC/CTLSRC) |
| SST501 | Student search popup (CF03) | Available (BIBASSRC/SCSRC) |
| SST604 | Class enquiry for a student (CF02) | Available (BIBASSRC/SCSRC) |
| SPM033 | AP Refund Authorisation subfile | Available (BIBASSRC/SCSRC) |
| SPM034 | AP authorisation processing (called by SPM033 on 'X' selection) | Not found in BIBASSRC -- external dependency |
| SPMRFA | Authorisation text reference file (used by SPM033) | Not found in BIBASSRC/SCSRC -- runtime object |
| OPTIONS | System configuration file (key 8290 = authorised student number) | Available (BIBASSRC) |
| SSTMSX | Student master lookup view | Available (BIBASSRC) |
| SPMRPHL1 | AP ledger view (active records filter) | Available (BIBASSRC) |
| TBLSTR | School short name reference | Available (BIBASSRC) |
| SGMCLS / SGMCCU | Course unit reference | Available (BIBASSRC) |

---

## Section 11: Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SPM034 source not available | The actual AP authorisation processing is performed by SPM034, which cannot be found in the source library. The exact fields updated and records written are unknown from the available source. | US-007 |
| SPMRFA not in source library | The authorisation text reference file is used to enrich the subfile display but its source is not available. If the file is empty or absent at runtime, authorisation text columns will be blank -- likely a silent gap, not an error. | US-006 |
| Single-student configuration limitation | Only one student can be authorised for override at a time. If multiple students require special refund authorisation simultaneously, they must be processed sequentially with an OPTIONS update between each one. | US-004 |
| No OPTIONS reset procedure | There is no visible mechanism in this module to reset the authorised student back to zero after use. If staff forget to do this, the previously authorised student number remains active indefinitely. | US-004 |
| Dead error messages (student type) | Messages for student type validation are defined but never triggered. Business owners should confirm whether student type validation was intentionally removed or is a dormant feature awaiting reactivation. | -- |
| No audit trail on OPTIONS update | Changing the authorised student number in OPTIONS leaves no trail within this application. External database change logging (journal-based) is the only way to detect unauthorised changes. | US-001 |
| Silent feature disable | If the OPTIONS key is absent, the feature silently fails for all students with ERR,6, giving no indication that configuration is missing rather than authority being insufficient. | US-004 |

---

## Section 12: Considerations for Modernisation

1. Replace the single-student OPTIONS configuration with a proper refund authorisation table, allowing multiple students to be pre-approved simultaneously with timestamps and approver IDs.
2. Add an audit log table that records every special refund authorisation action: who requested it, which student, which AP record, and what the outcome was.
3. Move the authorised student configuration into a dedicated administration screen rather than requiring direct OPTIONS file maintenance.
4. Implement a time-limited authorisation window -- the pre-approval should expire automatically after a configurable period (e.g., 24 hours) to reduce the risk of a forgotten configuration.
5. Replace the dead ERR,1 and ERR,2 messages with active validation if student type constraints are still a business requirement, or remove them from the error array.
6. Add a visible on-screen indicator when no authorised student is configured, so operators know immediately that the feature is not ready rather than receiving a cryptic ERR,6.
7. Source SPM034 from the runtime library to complete the full picture of the authorisation processing; add it to the dependency inventory once located.
8. Consider introducing approval workflow: an authorising manager approves the override via a separate screen before the operator completes it, rather than relying on the OPTIONS pre-configuration model.

---

*End of SPM008 Business Rules Wiki*
*Standard: Business View v2 -- no RPG field names, indicators, or opcodes*
*Generated: December 2026 -- Session 24*
