# Discount Master Maintenance
## Business Rules Wiki

**System:** Yamaha Music (Asia) Pte Ltd -- JDA AS/400
**Module:** Discount Master Maintenance
**Primary Controller:** SGM570CL
**Menu Reference:** Menu and Programs - 14122026 SCH (S No 5, option on school administration menu)
**Document Version:** 2.0 (Business View)
**Generated:** December 2026

---

## 1. System Overview

The Discount Master Maintenance module allows authorised school administration staff to manage student discount records. Each discount record identifies a named discount type, the category of students it applies to, and which user group is authorised to maintain it. Companion discount band records define the numeric ranges and percentage rates for each discount type.

The module enforces strict access controls: some discounts are restricted to Education (EDU) staff, some to Human Resources (HRD) staff, and others are available to all authorised users.

| Program | Type | Purpose |
|---|---|---|
| SGM570CL | CL Controller | Authenticates the user and launches the maintenance screen |
| SGM570 | Interactive Program | Provides the maintenance screens for creating, editing, and deleting discount records |
| SGM571 | Interactive Program | Maintains the discount band detail records (level ranges and rates) |
| SGM572 | Search Popup | Provides a filtered search list of available discount codes |
| SGM574CL | Print Controller | Submits a batch print job for the discount master listing |

---

## 2. How to Access

This module is accessed from the School Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| School Administration Menu | 5 | SGM570CL |

Upon launch, the system automatically verifies the user's authorisation. If the user does not have the required School Administration access, the system terminates immediately without displaying any screen.

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Authenticate and access the module | P0 | BR-001 |
| US-002 | Browse and search discount codes | P1 | BR-002, BR-003, BR-004 |
| US-003 | Create a new discount master record | P0 | BR-005, BR-006, BR-007, BR-008, BR-009, BR-010 |
| US-004 | Edit an existing discount master record | P0 | BR-004, BR-006, BR-007, BR-008, BR-009 |
| US-005 | Delete a discount master record | P1 | BR-011 |
| US-006 | Maintain discount band details | P0 | BR-012 |
| US-007 | Print the discount master listing | P2 | BR-013 |

---

## 4. Business Rules

### BR-001: Authorisation Required Before Access

**Rule:** Only users with School Administration access at the required minimum privilege level may enter this module.

**Detail:** When the module is launched, the system checks the current user's profile against the authorised school user register. If the user is not authorised, the system exits silently -- no screen is shown.

**Business Impact:**
- Pass: The maintenance screen is displayed and the user may proceed.
- Fail: The module terminates immediately with no message shown. The user must contact their system administrator.

**Related Stories:** US-001

---

### BR-002: User Type Determines Visible Discount Codes

**Rule:** At login, the system identifies whether the user is an Education (EDU) user, a Human Resources (HRD) user, both, or neither.

**Detail:** This classification controls which discount codes appear in the search list and which codes the user is permitted to open for editing. EDU users see EDU-restricted codes; HRD users see HRD-restricted codes; users in both groups see all codes.

**Business Impact:**
- Pass: The user sees only the discount codes they are authorised to work with.
- Fail: Not applicable -- the user type is determined automatically and cannot be overridden.

**Related Stories:** US-002

---

### BR-003: Discount Code Search is Filtered by User Type

**Rule:** When the user invokes the discount code search (Cmd 02), the search results are filtered to show only the codes the user is authorised to see.

**Detail:** The search program receives the user type indicator. EDU users see only Education-type discount codes; HRD users see only HRD-type codes; users belonging to both groups see all codes. This prevents users from selecting discount codes outside their authorised scope.

**Business Impact:**
- Pass: The search list shows only relevant, authorised discount codes.
- Fail: Not applicable -- filtering is automatic.

**Related Stories:** US-002

---

### BR-004: Discount Code Must Exist Before Proceeding

**Rule:** When the user enters a discount code and presses Accept, the code must exist in the discount master register.

**Detail:** If the entered code does not match any existing discount record, the system displays an error and does not proceed.

**Business Impact:**
- Pass: The system retrieves and displays the matching discount record.
- Fail: Error message shown: 'Discount code is not valid.' The user must enter a valid code or use the search function.

**Related Stories:** US-002, US-004

---

### BR-005: Description is Mandatory

**Rule:** Every discount record must have a description.

**Business Impact:**
- Pass: The description is saved with the record.
- Fail: Error message shown: 'Description must be entered.' The user must provide a description before saving.

**Related Stories:** US-003, US-004

---

### BR-006: Short Name Must Be Unique

**Rule:** Each discount code must have a short name, and that short name must not already be used by any other discount code.

**Detail:** The short name is a 4-character abbreviation used for quick reference. The system checks whether the entered short name already exists on a different discount record. If it does, the save is blocked.

**Business Impact:**
- Pass: The short name is accepted and saved.
- Fail: Error message shown: 'Short name already exist in other record.' The user must choose a different short name.

**Related Stories:** US-003, US-004

---

### BR-007: Student Type Must Be a Valid Reference Value

**Rule:** The Student Type field must contain a value from the approved student type reference list.

**Detail:** The user may enter a known value directly or type '?' to open an interactive selection list. After entry, the system validates the value against the system reference table.

**Business Impact:**
- Pass: The student type is accepted and its full description is shown on screen.
- Fail: Error message shown: 'Student type is not valid.' The user must select or enter a valid student type.

**Related Stories:** US-003, US-004

---

### BR-008: Authorised User Group Must Be a Valid Reference Value

**Rule:** The Authorised User Group field must contain a value from the approved user group reference list.

**Detail:** The user may enter a value directly or type '?' to open an interactive selection list. After entry, the system validates the value.

**Business Impact:**
- Pass: The user group is accepted and its description is shown on screen.
- Fail: Error message shown: 'Authorised user group is not valid.' The user must select or enter a valid group.

**Related Stories:** US-003, US-004

---

### BR-009: User Group Must Match the Maintainer's Own Access Type

**Rule:** A user may only assign a discount code to a user group they themselves belong to.

**Detail:** An EDU user may not set the Authorised User Group to 'HRD-only', and an HRD user may not set it to 'EDU-only'. This prevents one user group from locking out another.

**Business Impact:**
- Pass: The user group assignment is accepted.
- Fail: Error message shown: 'This user group is only for EDU user.' or 'This user group is only for HRD user.' as appropriate. The user must choose a user group within their own authorisation.

**Related Stories:** US-003, US-004

---

### BR-010: New Record is Provisional Until Discount Bands Are Added

**Rule:** When a new discount record is created, it is saved immediately as a provisional record. If the user exits without adding at least one discount band, the provisional record is automatically deleted.

**Detail:** This prevents discount codes from existing in the system without any associated discount rates. The system enforces this by calling the discount band maintenance screen automatically after the header is accepted.

**Business Impact:**
- Pass: The header record and at least one band are saved; the discount code is active in the system.
- Fail (user exits without adding bands): The header record is silently removed. No incomplete discount codes are left in the system.

**Related Stories:** US-003

---

### BR-011: Deleting a Discount Code Removes All Associated Bands

**Rule:** When a discount record is deleted, all associated discount band records (level ranges and rates) are also automatically deleted.

**Detail:** The system performs a cascade delete -- the header is removed and then all band records for that code are deleted one by one.

**Business Impact:**
- Pass: The discount code and all its bands are removed from the system.
- Fail: Not applicable -- the cascade is performed automatically; partial deletion cannot occur through normal use.

**Related Stories:** US-005

---

### BR-012: Discount Band Details Are Maintained via a Separate Screen

**Rule:** Discount band details (level ranges and percentage rates) are maintained through a dedicated detail maintenance screen, accessed from the main maintenance screen (Cmd 04).

**Detail:** Before the detail screen can be accessed, the discount code must exist and the user must be authorised to maintain it. The detail screen enforces its own band-overlap and rate-range validation rules.

**Business Impact:**
- Pass: The user accesses the detail screen and may add, edit, or delete band records.
- Fail: If the user is not authorised for that discount code, error message shown: 'You are not authorised user for this discount code.'

**Related Stories:** US-006

---

### BR-013: Discount Listing is Printed as a Background Job

**Rule:** Pressing Cmd 05 on the main screen submits a background print job for the discount master listing. The interactive screen is immediately available again -- the user does not wait for the report.

**Business Impact:**
- Pass: Print job is submitted; report is produced in the background.
- Fail: If the job queue or printer is unavailable, the job may fail in the background. No on-screen confirmation of job submission status is provided.

**Related Stories:** US-007

---

## 5. Process Flow

1. The user selects the Discount Master Maintenance option from the School Administration menu.
2. The system verifies the user's authorisation. If not authorised, the session ends silently.
3. The Discount Master Maintenance screen (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN1) is displayed, showing the current date and the system name.
4. The user may:
   - Enter a discount code and press **Cmd 07 (Accept)** to open that record for editing.
   - Press **Cmd 02 (Search)** to browse available discount codes filtered by their user type.
   - Press **Cmd 09 (Add)** to create a new discount code (the system auto-assigns the next available code number).
   - Press **Cmd 05 (Print)** to submit a background print of the discount master listing.
   - Use the **Roll Up / Roll Down** keys to browse through existing discount codes.
5. When a valid code is accepted (or a new code is auto-assigned), the detail entry screen (green-screen title: 'Discount Master Maintenance', DDS record format: SCRN2) is displayed.
6. The user enters or modifies the description, short name, student type, and authorised user group. The '?' entry may be used in the Student Type and User Group fields to browse available values.
7. The system validates all fields on **Cmd 07 (Accept)**. Any validation failure returns to the same screen with an error message and highlighted field.
8. On successful save, for new records the system automatically opens the discount band detail screen to capture at least one discount rate band.
9. If no band is added, the new header record is automatically removed. The user may try again.
10. Pressing **Cmd 01 (Return)** at any point returns to the previous screen. For new records not yet saved, any provisional data is discarded.
11. **Cmd 24 (Delete)** is available on the detail screen for existing records. It removes both the header and all associated band records.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| V-001 | Discount code is zero on main screen | 'Discount code must be entered.' |
| V-002 | Discount code not found in system | 'Discount code is not valid.' |
| V-003 | Description is blank | 'Description must be entered.' |
| V-004 | Short name is blank | 'Short name must be entered.' |
| V-005 | Short name already used by another code | 'Short name already exist in other record.' |
| V-006 | Student type is blank | 'Student type must be entered.' |
| V-007 | Student type is not in the approved reference list | 'Student type is not valid.' |
| V-008 | Authorised user group is blank | 'Authorised user group must be entered.' |
| V-009 | Authorised user group is not in the approved reference list | 'Authorised user group is not valid.' |
| V-010 | User group set to EDU-only but user is not an EDU user | 'This user group is only for EDU user.' |
| V-011 | User group set to HRD-only but user is not an HRD user | 'This user group is only for HRD user.' |
| V-012 | Attempting to access discount bands for a code the user is not authorised to maintain | 'You are not authorised user for this discount code.' |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module at all | School Administration user group, minimum privilege level 1 | Enforced before any screen is shown; failure terminates silently |
| View EDU-restricted discount codes | EDU user type | Codes with EDU-only designation are not shown in search results for non-EDU users |
| View HRD-restricted discount codes | HRD user type | Codes with HRD-only designation are not shown in search results for non-HRD users |
| Maintain detail bands for EDU discount | EDU user type | Blocked with error if user is not EDU type |
| Maintain detail bands for HRD discount | HRD user type | Blocked with error if user is not HRD type |
| Delete a discount code | Same as maintain access | Cascade delete also removes all band records |

**Risk Note:** Concurrent access by multiple users to the same discount record is managed by a record lock mechanism. If the record is in use, the second user is informed and offered a wait-and-retry option.

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Discount Code | A 2-digit number that uniquely identifies a discount type | Auto-assigned by system on Add; must exist in register for all other operations |
| Description | Full name of the discount (up to 40 characters) | Mandatory; cannot be blank |
| Short Name | 4-character abbreviation for the discount | Mandatory; must be unique across all discount codes |
| Student Type | Category of students this discount applies to | Mandatory; must match a value from the approved Student Type reference list |
| Authorised User Group | Identifies which staff group may use this discount | Mandatory; must match a value from the approved User Group reference list; restricted by the maintainer's own access type |
| Last Updated By | The staff member who last modified the record | System-populated; not entered by the user; shown on the detail screen for existing records |
| Last Updated Date and Time | When the record was last modified | System-populated from system date and time at save |
| Discount Code (bands) | The parent discount code that bands belong to | Links each band record to the discount header |
| Level From | The lower boundary of the discount's applicable level range | Maintained in the band detail screen; value of 0 is permitted |
| Level To | The upper boundary of the discount's applicable level range | Must be greater than or equal to Level From; ranges may not overlap with other bands for the same code |
| Discount Rate | The percentage discount applied within the level range | Must be greater than 0 and no more than 100 |

---

## 9. Error Messages

All messages below are quoted verbatim from the source code.

| Message | When Shown |
|---|---|
| 'Discount code must be entered.' | User attempts to Accept on the main screen without entering a discount code |
| 'Discount code is not valid.' | The entered discount code does not exist in the system |
| 'Description must be entered.' | Description field is blank when saving |
| 'Short name must be entered.' | Short name field is blank when saving |
| 'Short name already exist in other record.' | The entered short name is already used by a different discount code |
| 'Student type must be entered.' | Student Type field is blank when saving |
| 'Student type is not valid.' | The entered student type is not in the approved reference list |
| 'Authorised user group must be entered.' | User Group field is blank when saving |
| 'Authorised user group is not valid.' | The entered user group is not in the approved reference list |
| 'Determine who is using discount cde before pressing Cmd 05.' | Shown when the record lock dialog prompts the user about a locked record |
| 'This user group is only for EDU user.' | Attempting to assign an EDU-only user group while not an EDU user |
| 'This user group is only for HRD user.' | Attempting to assign an HRD-only user group while not an HRD user |
| 'You are not authorised user for this discount code.' | Attempting to access discount bands for a code owned by a different user group |

*Note: 'Determine who is using discount cde before pressing Cmd 05.' contains a typographic abbreviation ('cde' for 'code'). This is preserved verbatim from source.*

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGM580 (auth program) | Verifies the user has School Administration access | Available (shared utility) |
| SGM572 (search popup) | Provides a filtered search list of discount codes | Available |
| SGM571 (band maintenance) | Provides the screen for maintaining discount rate bands | Available |
| SGM574CL (print controller) | Submits a background print job for the discount listing | Available |
| DATE10 (date utility) | Retrieves the current system date | Available (shared utility) |
| DAT507 (date converter) | Converts dates between display format and storage format | Available (shared utility) |
| DEV500 (record lock dialog) | Informs the user when a record is locked and offers retry | Available (shared utility) |
| TBLF03 (interactive table selection) | Opens a popup for selecting student type or user group values | Available (shared utility) |
| TBLF04 (table value validation) | Validates student type and user group values and returns descriptions | Available (shared utility) |
| Student Type reference list | Provides valid values for the Student Type field | Maintained via the system table file (partition SDSSTY) |
| User Group reference list | Provides valid values for the Authorised User Group field | Maintained via the system table file (partition SDSUSR) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Background print confirmation | When Cmd 05 is pressed to print, there is no on-screen confirmation that the job was successfully submitted. Users must check the job queue or printer output to confirm. | US-007 |
| Orphan provisional records | If the system session terminates abnormally (e.g. power failure) while a new discount record is being created, the provisional header record may remain in the system without any band details. A periodic data quality check is recommended. | US-003 |
| Concurrent access | Only one user can edit a discount record at a time. If a second user attempts to access a locked record, they will see a wait-and-retry dialog. This may cause delays if a user leaves a record locked without completing their work. | US-003, US-004 |
| Short name uniqueness across codes | The short name uniqueness check is enforced at save time. If a short name is claimed by another user during the same session (concurrent add), a conflict may occur. | US-003 |
| Delete cannot be undone | The cascade delete (Cmd 24) removes the discount header and all band records permanently. There is no undo, no recycle bin, and no archive. | US-005 |
| Level From = 0 is permitted | A discount band with Level From = 0 is explicitly allowed. This was a deliberate business rule change made in September 2010. Any migration or rewrite must preserve this behaviour. | US-006 |

---

## 12. Considerations for Modernisation

1. **Consolidate user type tables:** The current design uses three separate tables (school user, EDU user, HRD user) to determine access type. A single user profile table with a role or type column would be simpler and easier to maintain.

2. **Replace the tentative-write pattern:** Creating a header record immediately and deleting it on cancel is error-prone. Modern systems should validate all required fields in memory before writing to the database, reducing the risk of orphan records.

3. **Replace '?' field lookup with a dropdown or search field:** The '?' entry for student type and user group selection is not intuitive for new users. A modern interface would present a dropdown or search-and-select control.

4. **Add explicit referential integrity:** The relationship between discount header records and their band records is enforced only by application logic (cascade delete, orphan check). A modern database design would use foreign key constraints to enforce this relationship at the database level.

5. **Replace packed date fields with native date types:** Dates are stored as 8-digit packed numbers (YYYYMMDD format). A SQL DATE data type would be simpler to query and report on.

6. **Replace background print with a report download option:** Modern users expect to download a PDF or spreadsheet rather than wait for a physical printer. The SGM574 print program could be replaced with a downloadable report.

7. **Improve error messages:** Some messages contain typographic errors (e.g. 'cde' instead of 'code'). These should be corrected during any rewrite to improve user experience.

8. **Audit trail:** The module records who last updated a record but does not maintain a full change history. A modern implementation should log all create, modify, and delete events with the original values for compliance purposes.
