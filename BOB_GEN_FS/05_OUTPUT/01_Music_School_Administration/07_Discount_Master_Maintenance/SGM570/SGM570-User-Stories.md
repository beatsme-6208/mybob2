# Discount Master Maintenance
## User Stories

**System:** Yamaha Music (Asia) Pte Ltd -- JDA AS/400
**Module:** Discount Master Maintenance
**Primary Controller:** SGM570CL
**Menu Reference:** Menu and Programs - 14122026 SCH (S No 5, school administration menu)
**Document Version:** 2.0 (Business View)
**Generated:** December 2026

---

## Metadata

| Attribute | Value |
|---|---|
| Module | Discount Master Maintenance |
| Menu | School Administration Menu |
| Business Area | School Administration / Student Discounts |
| Primary Users | School Administration Staff, EDU Staff, HRD Staff |
| Document Version | 2.0 |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authenticate and control user entry |
| Epic 2: Finding and Browsing Records | US-002 | Search and navigate discount codes |
| Epic 3: Maintaining Discount Data | US-003, US-004, US-005, US-006 | Create, edit, and delete discount records and bands |
| Epic 4: Reporting | US-007 | Print the discount master listing |

---

## How to Access This Module

This module is launched from the School Administration menu. The menu option calls the program SGM570CL, which authenticates the user before displaying any screen.

| Menu | Option | Called Program |
|---|---|---|
| School Administration Menu | 5 | SGM570CL |

---

## Epic 1: Access and Security

---

### US-001: Authenticate and Access the Module

**As a** school administration user,
**I want to** be verified before entering the discount maintenance function,
**so that** only authorised users can view and change discount records.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am an authorised school administration user, when I select this module from the menu, then the system verifies my credentials and displays the Discount Master Maintenance screen (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1).
- Given I am not an authorised user, when I attempt to open this module, then the system exits immediately without displaying any screen and without showing an error message.
- Given I am authorised, when my user type is Education (EDU), then only EDU-eligible discount codes are visible and accessible to me.
- Given I am authorised, when my user type is Human Resources (HRD), then only HRD-eligible discount codes are visible and accessible to me.
- Given I am authorised, when my user type is both EDU and HRD, then all discount codes are visible and accessible to me.

**Business Rules Covered:** BR-001, BR-002

**Notes for Business Owners:**
- If a user reports being unable to access this module, the most likely cause is that their user profile has not been granted School Administration access. Contact the system administrator to verify the user group assignment.
- The user type classification (EDU / HRD / both) is determined automatically from system tables and cannot be overridden from within this module.

**User Interface:**
- Screen: Discount Master Maintenance (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1)
- Mode: Key Entry
- Fields visible: Discount Code (input), Description (display only), system name, date, time
- Action keys available: Cmd 01 (Return), Cmd 02 (Search), Cmd 04 (Mtd Details), Cmd 05 (Print), Cmd 07 (Accept), Cmd 09 (Add), Roll Up, Roll Down

---

## Epic 2: Finding and Browsing Records

---

### US-002: Browse and Search Discount Codes

**As a** school administration user,
**I want to** browse and search for discount codes that I am authorised to work with,
**so that** I can quickly locate the correct discount record without having to know the code number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on the main screen, when I press **Cmd 02 (Search)**, then a search list appears showing only the discount codes I am authorised to view based on my user type.
- Given the search list is displayed, when I select a code, then the main screen is updated with that discount code and its description.
- Given I am on the main screen, when I press **Roll Up**, then the next discount code in the register is displayed.
- Given I am on the main screen, when I press **Roll Down**, then the previous discount code in the register is displayed.
- Given I enter a discount code that does not exist and press **Cmd 07 (Accept)**, then an error message 'Discount code is not valid.' is shown and the main screen is redisplayed.
- Given I do not enter any discount code and press **Cmd 07 (Accept)**, then an error message 'Discount code must be entered.' is shown.

**Business Rules Covered:** BR-002, BR-003, BR-004

**User Interface:**
- Screen: Discount Master Maintenance (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1)
- Mode: Key Entry / Browse
- Fields visible: Discount Code (input), Description (auto-populated from selected code)
- Action keys available: Cmd 02 (Search), Roll Up, Roll Down, Cmd 07 (Accept)

---

## Epic 3: Maintaining Discount Data

---

### US-003: Create a New Discount Master Record

**As a** school administration user,
**I want to** create a new discount master record,
**so that** a new discount type can be made available for student registrations.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I press **Cmd 09 (Add)** on the main screen, then the system automatically assigns the next available discount code number and opens the detail entry screen (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2).
- Given the detail entry screen is displayed, when I enter a description, short name, student type, and authorised user group and press **Cmd 07 (Accept)**, then the system validates all fields.
- Given all fields are valid, then the discount header record is saved and the system automatically opens the discount band detail screen for me to add at least one discount rate band.
- Given I save the header but then exit the band detail screen without adding any band, then the system automatically deletes the new header record and no incomplete discount code remains in the system.
- Given I enter a short name that is already used by another discount code, then an error message 'Short name already exist in other record.' is shown and I cannot save.
- Given I set the Authorised User Group to EDU-only but I am not an EDU user, then an error message 'This user group is only for EDU user.' is shown.
- Given I set the Authorised User Group to HRD-only but I am not an HRD user, then an error message 'This user group is only for HRD user.' is shown.
- Given I enter '?' in the Student Type field, then a selection list of valid student types is displayed for me to choose from.
- Given I enter '?' in the Authorised User Group field, then a selection list of valid user groups is displayed for me to choose from.
- Given I press **Cmd 01 (Return)** before saving, then no record is created.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010

**Notes for Business Owners:**
- The discount code number is assigned by the system; users cannot choose the code number for new records.
- A new discount code is only fully active after at least one discount band (level range and rate) has been added. If a user creates a header but exits without adding bands, no record is left in the system.
- If the system terminates abnormally (such as a power failure) during the creation of a new record before the bands are saved, a provisional header record may remain. A data quality check is recommended periodically.

**User Interface:**
- Screen: Discount Master Maintenance (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2)
- Mode: Detail Entry
- Fields visible: Discount Code (display only), Description (input), Short Name (input), Student Type (input, '?' for browse), Authorised User Group (input, '?' for browse), Student Type description (auto-filled), User Group description (auto-filled)
- Action keys available: Cmd 01 (Return), Cmd 07 (Accept)

---

### US-004: Edit an Existing Discount Master Record

**As a** school administration user,
**I want to** edit an existing discount record's description, short name, student type, or user group,
**so that** I can keep the discount information accurate and up to date.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter a valid discount code on the main screen and press **Cmd 07 (Accept)**, then the detail entry screen is displayed with the existing values pre-filled.
- Given the existing record is displayed, when I modify any field and press **Cmd 07 (Accept)**, then the same validation rules apply as for a new record.
- Given all fields are valid, then the record is updated and I am returned to the main screen.
- Given another user has the same record locked, then I see a dialog informing me the record is in use and offering me the option to wait and retry, or return to the main screen.
- Given the record was last updated, then the 'Last Updated By' and 'Last Updated Date' fields show the user and date of the most recent change.

**Business Rules Covered:** BR-004, BR-006, BR-007, BR-008, BR-009

**Notes for Business Owners:**
- The discount code itself cannot be changed once created. Only the description, short name, student type, and user group can be modified.

**User Interface:**
- Screen: Discount Master Maintenance (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2)
- Mode: Detail Entry
- Fields visible: All SCRN2 fields; Last Updated By and Last Updated Date visible (not shown for new records)
- Action keys available: Cmd 01 (Return), Cmd 07 (Accept), Cmd 24 (Delete -- existing records only)

---

### US-005: Delete a Discount Master Record

**As a** school administration user,
**I want to** delete a discount code that is no longer needed,
**so that** obsolete discounts are removed from the system.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am viewing an existing discount record on the detail entry screen and press **Cmd 24 (Delete)**, then the system deletes the discount header record and all associated discount band records for that code.
- Given the deletion is complete, then I am returned to the main screen.
- Given I am creating a new record (not yet saved), then the **Cmd 24 (Delete)** key is not available.

**Business Rules Covered:** BR-011

**Notes for Business Owners:**
- Deletion permanently removes the discount code and all its band records. This action cannot be undone. Ensure no active student enrolments reference this discount code before deleting.
- The delete function is only available for existing records; it is hidden when adding a new record.

**User Interface:**
- Screen: Discount Master Maintenance (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2)
- Mode: Detail Entry (existing records only)
- Action keys available: Cmd 24 (Delete) -- visible only for existing records

---

### US-006: Maintain Discount Band Details

**As a** school administration user,
**I want to** manage the discount rate bands (level ranges and percentage rates) for a discount code,
**so that** the correct discount percentage is applied for different levels of enrolment.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am viewing a valid discount code on the main screen and press **Cmd 04 (Mtd Details)**, then the system verifies I am authorised to maintain that code and opens the band detail screen.
- Given the discount code is restricted to EDU users only and I am not an EDU user, then an error message 'You are not authorised user for this discount code.' is shown and the band screen is not opened.
- Given I am on the band detail screen, then I can add, edit, and delete discount bands (level-from / level-to / rate%).
- Given I enter a discount rate of 0 or more than 100, then an error is shown and the band is not saved.
- Given two bands for the same discount code have overlapping level ranges, then an error is shown and the overlapping band cannot be saved.
- Given a discount band with Level From set to 0, then this is accepted (this was confirmed as a valid business requirement).

**Business Rules Covered:** BR-012

**Notes for Business Owners:**
- Level ranges must not overlap between bands of the same discount code. If a new band's level range covers any part of an existing band's range, it will be rejected.
- Level From = 0 is a permitted value, confirmed by a business rule change in September 2010. Any system migration must preserve this.

**User Interface:**
- Screen: Discount band detail maintenance (accessed via Cmd 04 from the main screen)
- Mode: Detail Entry
- Fields visible: Discount code, level from, level to, discount rate
- Action keys: Available on the band detail screen (Cmd 01 Return, Cmd 07 Accept, Cmd 24 Delete for existing bands, Roll Up/Down)

---

## Epic 4: Reporting

---

### US-007: Print the Discount Master Listing

**As a** school administration user,
**I want to** print a listing of all discount master records,
**so that** I have a physical or printed reference of the current discount register.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on the main screen and press **Cmd 05 (Print)**, then a print job is submitted to the background and the main screen is immediately available again (I do not wait for the print to complete).
- Given the print job is submitted, then the discount master listing is printed to the designated printer.

**Business Rules Covered:** BR-013

**Notes for Business Owners:**
- There is no on-screen confirmation that the print job was submitted successfully. Users should check the job queue or the output queue to confirm the job was accepted.
- If the designated printer or job queue is unavailable, the job may fail in the background without any notification to the user.

**User Interface:**
- Screen: Discount Master Maintenance (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1)
- Mode: Key Entry
- Action keys: Cmd 05 (Print)

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Background print confirmation | No on-screen confirmation when print is submitted. Users must check the job queue manually. | US-007 |
| Orphan provisional records | Abnormal system termination during record creation may leave incomplete header records with no band details. Periodic data quality check recommended. | US-003 |
| Concurrent access delays | A record locked by one user will delay access for others. Users who leave records locked unintentionally can block colleagues. | US-003, US-004 |
| Delete is permanent | Cascade delete cannot be undone. All band records are removed with the header. | US-005 |
| Level From = 0 is permitted | The minimum level from value is 0 (not 1). This is an intentional business rule. Any system rewrite must preserve this. | US-006 |
| No change history | The system records only the most recent update (user and date). It does not retain a history of previous values. This may be a compliance concern. | US-003, US-004 |

---

## Considerations for Modernisation

1. Replace the three-table user classification approach (school user, EDU, HRD) with a single role-based access system.
2. Replace the tentative-write pattern with in-memory validation before writing to the database; this eliminates the orphan record risk.
3. Replace the '?' field entry for reference code selection with a standard search-and-select control.
4. Enforce the discount header-to-band relationship using database foreign key constraints rather than application logic only.
5. Store dates using native SQL DATE types rather than 8-digit packed numeric fields.
6. Replace the background print function with a downloadable PDF or spreadsheet report.
7. Correct typographic errors in system messages (e.g. 'cde' should be 'code').
8. Introduce a full audit log recording all create, modify, and delete events with before-and-after values.
