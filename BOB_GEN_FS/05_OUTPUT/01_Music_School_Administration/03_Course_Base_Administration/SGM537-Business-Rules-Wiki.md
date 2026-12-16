# SGM537 -- Course Base Administration
## Business Rules Wiki

> **Module:** Course Base Administration (SGM537CL / SGM537)
> **Area:** Music School Administration -- Area 1
> **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Library:** BIBASSRC/SCSRC
> **Generated:** December 2026
> **Prompt:** RPG-Reverse-Engineering-Prompt.md v2.0

---

## Table of Contents

1. [[#1-system-overview|1. System Overview]]
2. [[#2-user-stories|2. User Stories]]
3. [[#3-business-rules|3. Business Rules]]
4. [[#4-process-flows|4. Process Flows]]
5. [[#5-validation-rules|5. Validation Rules]]
6. [[#6-data-entities|6. Data Entities]]
7. [[#7-external-interfaces|7. External Interfaces]]
8. [[#8-security-and-authorization|8. Security and Authorization]]
9. [[#9-error-messages|9. Error Messages]]
10. [[#10-outstanding-questions|10. Outstanding Questions]]
11. [[#11-user-story-map|11. User Story Map]]

---

## 1. System Overview

**Purpose:**
The SGM537 module provides interactive maintenance of the SGMBSE Course Base Master File for the Yamaha Music (Asia) school administration system. It allows school administrators to create, view, update, and delete course classification records organised in a four-level hierarchy: Base, Sub-Base, Category, and Sub-Category. The module enforces strict top-down referential integrity (each level must exist before a child level can be assigned), validates Finance Major Account assignments against the General Ledger, manages course base status codes via a shared reference table, and maintains a full audit trail of creation and update events.

**Programs Analyzed:**

| Program | Type | Lines | Purpose |
|---|---|---|---|
| SGM537CL | CL | 31 | Controller -- authenticates the school user and launches SGM537 |
| SGM537 | RPG OPM | 504 | Main maintenance -- hierarchy validation, SCRN1/SCRN2 display, CRUD on SGMBSE |
| SGM537FM | DDS DSPF | 165 | Display file -- SCRN1 (key entry + detail edit), SCRN2 (print prompt) |
| SGM538 | RPG OPM | 69 | Sub-program -- retrieves SGMBSE descriptions for all four hierarchy levels |
| SGM539CL | CLP | 15 | Controller -- launches SGM539 (Course Base search subfile) |
| SGM539 | RPG OPM | 278 | Course Base Classification search subfile |
| SGM540 | RPG OPM | 91 | Print Course Base Master report (batch) |
| SGM542 | RPG OPM | 510 | Course Base Multiple Selection subfile |
| SGM580 | RPG | 149 | School User authentication sub-program |

**Architecture Diagram:**

```mermaid
flowchart TD
  CL[SGM537CL]-->AUTH[SGM580 Auth]
  AUTH-->|OK|MAIN[SGM537 Main]
  MAIN-->SCRN1[SCRN1 Key Entry]
  SCRN1-->|Cmd03|SEARCH[SGM539 Search]
  SCRN1-->|Cmd05|PRINT[PRINT subroutine]
  PRINT-->|batch|SGM540[SGM540 Report]
  PRINT-->|select|SGM542[SGM542 Multi-select]
  SCRN1-->|Enter|VALIDATE[Hierarchy Validation]
  VALIDATE-->SCRN1D[SCRN1 Detail Edit]
  SCRN1D-->|Cmd07|SAVE[UPDATR SGMBSE]
  SCRN1D-->|Cmd24|DELETE[DELET SGMBSE]
  MAIN-->SGM538[SGM538 Get Descriptions]
```

---

## 2. User Stories

### US-001: Authenticate as a School User

**User Story:**
As a **school administrator**,
I want to **log in using my school user credentials**,
So that **only authorised staff can access and modify course base records**.

**Source:** `SGM537CL`, lines 20-23

**Acceptance Criteria:**
1. The system retrieves the IBM i user profile automatically -- the user does not type a username.
2. The system validates the profile against the School User master (SCHUSR) via SGM580 with minimum access level 1.
3. If validation fails (CANCOD is not 'OK'), the program exits immediately without displaying any screens.
4. On success, the system passes the school user's internal number to SGM537 for audit trail recording.

**Example Scenarios:**

| Scenario | Given | When | Then |
|---|---|---|---|
| Authorised user | Valid school user profile, access level >= 1 | User launches SGM537CL | SGM537 main screen is displayed |
| Unauthorised user | IBM i profile not registered as school user | User launches SGM537CL | Program exits silently, no screen shown |
| Insufficient level | School user registered but access level < 1 | User launches SGM537CL | Program exits, CANCOD is not OK |

**Priority:** High
**Related Business Rules:** [[#br-001|BR-001]], [[#br-002|BR-002]]

---

### US-002: Navigate the Four-Level Course Base Hierarchy

**User Story:**
As a **school administrator**,
I want to **enter or navigate to a specific course base record using its four-level key**,
So that **I can view and maintain the correct classification record**.

**Source:** `SGM537`, lines 30-45, 115-128

**Acceptance Criteria:**
1. The main screen (SCRN1) accepts four numeric fields: Base Number, Sub-Base Number, Category Number, and Sub-Category Number.
2. The user may enter any combination of non-zero levels -- levels not entered default to zero.
3. Roll Up / Roll Down keys navigate through SGMBSE records sequentially.
4. Cmd03 invokes the SGM539 search subfile to look up and select a course base code by description.
5. The system automatically resolves all four hierarchy level descriptions from SGMBSE after any navigation.

**Example Scenarios:**

| Scenario | Given | When | Then |
|---|---|---|---|
| Direct entry | User types Base=1, Sub-Base=0, Cat=0, Sub-Cat=0 | Presses Enter | SCRN1 reloads with Base description in NAME1 |
| Search lookup | User presses Cmd03 | Selects record from SGM539 subfile | Selected keys are loaded into SCRN1 fields |
| Roll Up | Current record displayed | User presses Roll Up | Next SGMBSE record in key sequence is displayed |
| Roll Down | Current record displayed | User presses Roll Down | Previous SGMBSE record in key sequence is displayed |

**Priority:** High
**Related Business Rules:** [[#br-003|BR-003]], [[#br-004|BR-004]]

---

### US-003: Create a New Course Base Record

**User Story:**
As a **school administrator**,
I want to **create a new course base classification entry**,
So that **new course types can be assigned to the correct classification in the school curriculum**.

**Source:** `SGM537`, lines 217-240

**Acceptance Criteria:**
1. If the entered key combination does not exist in SGMBSE, the system creates a skeleton record immediately.
2. The creation audit trail (Created Date, Created Time, Created By user number) is recorded automatically.
3. The system then redisplays SCRN1 in detail-edit mode so the user can enter description, short name, status, and finance major account.
4. The user must press Cmd07 to confirm and permanently save the record.
5. If the user presses Cmd01 (cancel) after a skeleton record was created, the skeleton is deleted.

**Example Scenarios:**

| Scenario | Given | When | Then |
|---|---|---|---|
| New record | Key combination does not exist in SGMBSE | User presses Enter on SCRN1 | Skeleton record created, SCRN1 redisplayed in edit mode |
| Cancel new record | Skeleton record created (*IN60=1) | User presses Cmd01 | Skeleton record is deleted, returns to key-entry SCRN1 |
| Save new record | Edit fields completed | User presses Cmd07 | SGMBSE record updated with all fields, audit trail written |

**Priority:** High
**Related Business Rules:** [[#br-005|BR-005]], [[#br-006|BR-006]], [[#br-010|BR-010]]

---

### US-004: Edit an Existing Course Base Record

**User Story:**
As a **school administrator**,
I want to **update the description, status, and finance major account of an existing course base record**,
So that **the classification data remains accurate and up to date**.

**Source:** `SGM537`, lines 241-438

**Acceptance Criteria:**
1. If the key exists in SGMBSE, SCRN1 is displayed in detail-edit mode showing all current field values.
2. The user can modify: Course Base Description (40 chars), Short Name (8 chars), Status code (1 char), Finance Major Account number.
3. Status code '?' invokes the TBLF03 popup to select from valid status values.
4. Cmd04 invokes GL0083 to search and select a Finance Major Account.
5. Finance Major Account (if non-zero) must exist in GLMAJR -- if not found, an error is displayed and the save is blocked.
6. Finance Major Account cannot be blank when Sub-Base, Category, and Sub-Category are all zero (i.e. a top-level Base record must have a Finance Major Account).
7. Pressing Cmd07 saves changes via update and records the update audit trail (Updated Date, Updated Time, Updated By).

**Example Scenarios:**

| Scenario | Given | When | Then |
|---|---|---|---|
| Valid update | All fields valid, finance account exists | Cmd07 pressed | SGMBSE updated, update audit trail recorded, returns to SCRN1 |
| Invalid finance account | Finance account number typed that does not exist in GLMAJR | Cmd07 pressed | ERR MSG 5 displayed, save blocked |
| Missing finance account on base level | Base-level record (sub-base=cat=sub-cat=0) with blank finance account | Cmd07 pressed | ERR MSG 6 displayed, save blocked |
| Status popup | User enters '?' in status field | Enter pressed | TBLF03 popup opens showing valid SGBSTS values from TBLFLD |

**Priority:** High
**Related Business Rules:** [[#br-007|BR-007]], [[#br-008|BR-008]], [[#br-009|BR-009]]

---

### US-005: Delete a Course Base Record

**User Story:**
As a **school administrator**,
I want to **delete a course base record that is no longer in use**,
So that **the classification hierarchy remains clean and free of obsolete entries**.

**Source:** `SGM537`, lines 335-341

**Acceptance Criteria:**
1. With a record displayed in edit mode, the user presses Cmd24 to delete.
2. The system deletes the SGMBSE record immediately.
3. No pre-delete dependency check is performed within SGM537 itself -- cascading impact (e.g. courses referencing this base) is not validated at this level.

**Example Scenarios:**

| Scenario | Given | When | Then |
|---|---|---|---|
| Delete existing record | Record displayed in SCRN1 edit mode | User presses Cmd24 | SGMBSE record deleted, returns to SCRN1 key-entry mode |

> **Note:** The absence of a dependency check before deletion is flagged as an outstanding question -- see [[#10-outstanding-questions|Section 10]].

**Priority:** High
**Related Business Rules:** [[#br-011|BR-011]]

---

### US-006: Print the Course Base Master Report

**User Story:**
As a **school administrator**,
I want to **print or export the full Course Base Master listing**,
So that **management can review the complete classification hierarchy**.

**Source:** `SGM537`, lines 453-470 (PRINT subroutine)

**Acceptance Criteria:**
1. User presses Cmd05 from SCRN1 to invoke the print prompt screen (SCRN2).
2. SCRN2 offers two options: press Cmd05 to submit SGM540 (batch print) or press Cmd01 to cancel.
3. If the user presses Cmd05 on SCRN2, SGM540 is submitted as a batch job via SBMPGM, and MSGJOBQ is called to notify the user via the job queue.
4. Alternatively, the user may press a different key to invoke SGM542 (Multi-Selection subfile) for selective output.
5. Pressing Cmd01 on SCRN2 returns to SCRN1 without submitting.

**Example Scenarios:**

| Scenario | Given | When | Then |
|---|---|---|---|
| Batch print | User on SCRN1 | Cmd05, then Cmd05 on SCRN2 | SGM540 submitted as batch job, job queue notification sent |
| Multi-select | User on SCRN1 | Cmd05, then key other than Cmd05 on SCRN2 | SGM542 multi-selection subfile opened |
| Cancel print | User on SCRN2 | Cmd01 | Returns to SCRN1, no job submitted |

**Priority:** Medium
**Related Business Rules:** [[#br-012|BR-012]]

---

## 3. Business Rules

### BR-001: School User Authentication Required

**Description:**
Before any course base maintenance can be performed, the system verifies that the IBM i user profile is registered as a valid school user in the school user master file, with an access level of at least 1.

**Source:** `SGM537CL`, lines 20-23

**Validation Logic:**
- IBM i user profile is retrieved automatically from the job context.
- SGM580 is called with system area code 'SCH', the retrieved user profile, and minimum level 1.
- SGM580 returns a CANCOD result. Only 'OK' allows the program to continue.

**Business Impact:**
- If passes: School user's internal number is passed to SGM537 for audit trail recording.
- If fails: The program exits without displaying any maintenance screens. No error message is shown to the user.

**Related User Stories:** [[#us-001|US-001]]

---

### BR-002: Access Level Minimum of 1 Required

**Description:**
Only school users with a registered access level of 1 or above may access the Course Base maintenance function.

**Source:** `SGM537CL`, line 21 (MINLVL parameter = 1)

**Validation Logic:**
- The minimum level is hardcoded as 1 in the CL program (&MINLVL VALUE(1)).
- SGM580 compares the user's registered access level against this minimum.

**Business Impact:**
- If passes: User proceeds to SGM537 with their internal user number.
- If fails: CANCOD is not 'OK', program exits at the END label.

**Related User Stories:** [[#us-001|US-001]]

---

### BR-003: Hierarchical Parent-Before-Child Rule

**Description:**
A child-level classification record can only be referenced if its parent level already exists. The four-level hierarchy (Base, Sub-Base, Category, Sub-Category) must be populated from the top down. You cannot have a Sub-Base without a Base, a Category without a Sub-Base, or a Sub-Category without a Category.

**Source:** `SGM537`, lines 129-210

**Validation Logic:**
- If Sub-Category is non-zero: Base, Sub-Base, and Category must all be non-zero AND each must exist as a record in SGMBSE.
- If Category is non-zero: Base and Sub-Base must both be non-zero AND must exist in SGMBSE.
- If Sub-Base is non-zero: Base must be non-zero AND must exist in SGMBSE.
- Each parent level is validated by looking it up in SGMBSE before the child level is accepted.

**Business Impact:**
- If passes: Hierarchy is valid -- the system proceeds to look up or create the full record.
- If fails: ERR MSG 1, 2, or 3 is displayed (Base invalid, Sub-Base invalid, Category invalid) and processing returns to SCRN1.

**Related User Stories:** [[#us-002|US-002]], [[#us-003|US-003]]
**Related Rules:** [[#br-004|BR-004]]

---

### BR-004: Hierarchy Depth Determination from Input

**Description:**
The system automatically determines the depth of the hierarchy entry from the combination of fields entered. The depth controls which fields are displayed on screen and which parent-level descriptions are shown.

**Source:** `SGM537`, lines 212-215, 307-310 (indicator-driven display via *IN31-*IN34)

**Validation Logic:**
- Sub-Category non-zero and all parents exist: depth 4 (*IN34 set) -- all four level descriptions shown.
- Category non-zero and parents exist: depth 3 (*IN33 set) -- three level descriptions shown.
- Sub-Base non-zero and Base exists: depth 2 (*IN32 set) -- two level descriptions shown.
- Base non-zero only: depth 1 (*IN31 set) -- one level description shown.

**Business Impact:**
- If passes: SCRN1 displays the correct number of hierarchy level descriptions (NAME1 to NAME4).
- If fails: Processing returns to SCRN1 without reaching the detail edit stage.

**Related User Stories:** [[#us-002|US-002]]
**Related Rules:** [[#br-003|BR-003]]

---

### BR-005: Automatic Skeleton Record Creation for New Keys

**Description:**
When a valid key combination is entered that does not yet exist in SGMBSE, the system immediately creates a skeleton record with the key fields and creation audit trail. This allows the subsequent save path to operate uniformly as an update for both new and existing records.

**Source:** `SGM537`, lines 225-240 (EXCPT ADDREC)

**Validation Logic:**
- After hierarchy validation passes, the full 4-part key is used to look up SGMBSE.
- If the record is not found (*IN99=1), a skeleton record is written with: key fields, Created Date, Created Time, Created By user number.
- *IN60 is set to indicate a newly created skeleton record.

**Business Impact:**
- If passes (new record created): SCRN1 redisplays in edit mode. User can fill in description and other fields.
- Cancel path (*IN60=1 + Cmd01): The skeleton record is deleted to prevent orphaned incomplete records.

**Related User Stories:** [[#us-003|US-003]]
**Related Rules:** [[#br-010|BR-010]]

---

### BR-006: Description is Not Explicitly Validated as Mandatory at SCRN1 Level

**Description:**
The Course Base Description field (SGBBSD) on SCRN1 is used to auto-populate the Short Name if the Short Name is left blank, but the description itself is not separately validated as mandatory by SGM537. If the description is blank and the user presses Cmd07, the save proceeds.

**Source:** `SGM537`, lines 343-346

**Validation Logic:**
- If SGBSNM (Short Name) is blank AND SGBBSD (Description) is non-blank: Short Name is auto-populated from Description.
- No explicit blank-check validation on Description is present in SGM537.

**Business Impact:**
- If Short Name is blank and Description is non-blank: Short Name is set equal to Description (truncated to 8 chars).
- If both are blank: Record is saved with blank description and short name (no blocking error).

> **Note:** This may be a data quality gap -- see [[#10-outstanding-questions|Section 10]].

**Related User Stories:** [[#us-003|US-003]], [[#us-004|US-004]]

---

### BR-007: Finance Major Account Validation Against GL

**Description:**
If a Finance Major Account number is entered, it must exist in the GLMAJR (General Ledger Major Accounts) reference table. If the account number does not exist, the save is blocked and an error is displayed.

**Source:** `SGM537`, lines 390-399

**Validation Logic:**
- If the Finance Major Account field (FINCOD/SGBMAJ) is non-zero, the system looks it up in GLMAJR.
- If not found: ERR MSG 5 is displayed, *IN24 is set, and processing returns to SCRN1 detail mode (TAG02).
- If found: the account name (GLMNAM) is retrieved and displayed alongside the account number.

**Business Impact:**
- If passes: Finance account name is displayed for confirmation. Record can be saved.
- If fails: "Finance Major Account not valid, please check!" is displayed. User must correct or clear the field.

**Related User Stories:** [[#us-004|US-004]]
**Related Rules:** [[#br-008|BR-008]]

---

### BR-008: Finance Major Account Mandatory for Top-Level Base Records

**Description:**
When the entry is a top-level Base record (Sub-Base, Category, and Sub-Category are all zero), the Finance Major Account field cannot be left blank or zero. A top-level Base must always be associated with a Finance Major Account.

**Source:** `SGM537`, lines 402-411

**Validation Logic:**
- Condition: Sub-Base = 0 AND Category = 0 AND Sub-Category = 0 (i.e. top-level Base only).
- If Finance Major Account is also zero/blank under this condition: ERR MSG 6 is displayed and save is blocked.

**Business Impact:**
- If passes: Save proceeds normally.
- If fails: "Finance Major Account cannot be blank!" is displayed. User must supply a valid account number before saving.

**Related User Stories:** [[#us-004|US-004]]
**Related Rules:** [[#br-007|BR-007]]

---

### BR-009: Status Code Must Be Valid in TBLFLD Reference Table

**Description:**
The Course Base Status code (SGBSTS) must correspond to a valid entry in the TBLFLD shared reference table under the field name 'SGBSTS'. The TBLF04 validation program is called to verify the entered status code.

**Source:** `SGM537`, lines 376-380

**Validation Logic:**
- TBLF04 is called with field name 'SGBSTS' and the entered status value.
- TBLF04 returns the description (TBLDSC) for the value if valid.
- If the status is '?' or blank, the TBLF03 popup is first invoked to allow the user to select a valid value interactively.

**Business Impact:**
- If passes: Status description (BASDSC) is displayed alongside the status code on screen.
- If fails: Status description is blank; the system behaviour for an invalid code not in TBLFLD depends on TBLF04 internals (source not available in BIBASSRC).

**Related User Stories:** [[#us-004|US-004]]

---

### BR-010: Cancelling a New Record Deletes the Skeleton

**Description:**
If a skeleton record was created for a new key combination (indicated by *IN60=1) and the user then presses Cmd01 (Cancel) on SCRN1, the system deletes the skeleton record before returning to key-entry mode. This ensures no incomplete records are left in SGMBSE.

**Source:** `SGM537`, lines 328-333

**Validation Logic:**
- *IN60 = 1 indicates a skeleton record was created in this session.
- If Cmd01 is pressed and *IN60 = 1: SGMBSE record is deleted.
- If Cmd01 is pressed and *IN60 = 0 (existing record): no deletion, simply return to SCRN1.

**Business Impact:**
- If *IN60 = 1 (new record) + Cmd01: Skeleton deleted. SGMBSE is clean.
- If *IN60 = 0 (existing record) + Cmd01: Record remains unchanged.

**Related User Stories:** [[#us-003|US-003]]
**Related Rules:** [[#br-005|BR-005]]

---

### BR-011: Delete Does Not Check Child Record Dependencies

**Description:**
Pressing Cmd24 on a displayed Course Base record immediately deletes the SGMBSE record. No pre-delete check is performed to verify whether child records (Sub-Base, Category, Sub-Category entries under this Base) exist in SGMBSE or whether other modules reference this record.

**Source:** `SGM537`, lines 335-341

**Validation Logic:**
- Cmd24 sets *IN40=01 (return to key mode), restores *IN31-34 from SAV4, and executes DELET on SGMBSE.
- No CHAIN or READ to check child records before deletion.

**Business Impact:**
- If record is deleted: SGMBSE record is permanently removed.
- Risk: Child records referencing this Base/Sub-Base may become orphaned with no parent record. This is a data integrity risk not enforced at the database level.

> **Warning:** This is flagged as a Critical data integrity risk -- see [[#10-outstanding-questions|Section 10]].

**Related User Stories:** [[#us-005|US-005]]

---

### BR-012: Report Submission Requires Batch Job Infrastructure

**Description:**
The Course Base Master report (SGM540) is not run interactively. It is submitted as a background batch job via the SBMPGM utility. After submission, the job queue notification program MSGJOBQ is called to inform the user that the job has been submitted.

**Source:** `SGM537`, lines 458-464 (PRINT subroutine)

**Validation Logic:**
- User must press Cmd05 on SCRN2 (not Cmd01) to trigger batch submission.
- SBMPGM is called with program name 'SGM540'.
- MSGJOBQ is called immediately after to send a notification.

**Business Impact:**
- If Cmd05: SGM540 submitted to batch, user receives job queue notification.
- If Cmd01 or any other key: Returns to SCRN1 without submitting.

**Related User Stories:** [[#us-006|US-006]]

---

## 4. Process Flows

### Process: Course Base Record Maintenance

**Trigger:** School administrator launches SGM537CL from the AS/400 menu.

**Preconditions:**
- The user must be signed on to the AS/400 with a registered school user profile.
- Access level must be at least 1 in SCHUSR.

**Flow:**

```mermaid
flowchart TD
  A[Launch SGM537CL]-->B[SGM580 Authenticate]
  B-->|CANCOD not OK|C[Exit Program]
  B-->|CANCOD=OK|D[SGM537 Init - Load MENUCTL, DATE10]
  D-->E[Display SCRN1 Key Entry mode]
  E-->F{User Action}
  F-->|Cmd01|G[Exit LR]
  F-->|Cmd03|H[SGM539 Search]-->E
  F-->|Cmd05|I[SCRN2 Print Prompt]-->E
  F-->|RollUp|J[Read Next SGMBSE]-->E
  F-->|RollDown|K[Read Prev SGMBSE]-->E
  F-->|Enter|L[Hierarchy Validation]
  L-->|Invalid parent|M[ERR MSG 1-3]-->E
  L-->|Valid|N{Record Exists in SGMBSE}
  N-->|No|O[Create Skeleton Record]-->P
  N-->|Yes|P[Display SCRN1 Edit Mode]
  P-->Q{User Action SCRN1 Edit}
  Q-->|Cmd01 new rec|R[Delete Skeleton]-->E
  Q-->|Cmd01 exist rec|E
  Q-->|Cmd24|S[Delete SGMBSE]-->E
  Q-->|Cmd04|T[GL0083 Finance Search]-->P
  Q-->|Status=?|U[TBLF03 Popup]-->P
  Q-->|Cmd07|V[Validate Finance + Status]
  V-->|Invalid|W[ERR MSG 5 or 6]-->P
  V-->|Valid|X[UPDATR SGMBSE]-->E
```

**Steps:**
1. SGM537CL retrieves IBM i user profile and calls SGM580 for authentication.
2. On success, SGM537 is called with the school user's internal number.
3. Screen control data is loaded from MENUCTL and system date from DATE10.
4. SCRN1 is displayed in key-entry mode (all key fields unprotected).
5. User enters any combination of Base/Sub-Base/Category/Sub-Category numbers, or uses Roll Up/Down or Cmd03 to navigate.
6. On Enter: hierarchical validation runs top-down through SGMBSE.
7. If validation fails: error message displayed, return to SCRN1.
8. If validation passes: SGMBSE is looked up. If not found, a skeleton record is created.
9. SCRN1 is redisplayed in detail-edit mode with all fields visible.
10. User edits description, status (with optional popup), finance account (with optional GL search).
11. Cmd07 triggers Finance Major Account validation and status code validation, then saves via UPDATR.
12. Cmd24 deletes the record immediately.
13. Cmd01 cancels (deletes skeleton if new).

**Postconditions:** SGMBSE is updated, created, or deleted. Audit trail is written.

---

## 5. Validation Rules

| ID | Field / Condition | Rule | Error Action | Source |
|---|---|---|---|---|
| V-001 | Base Number (BSENUM) | Must be non-zero to proceed past basic validation | ERR MSG 1 displayed, return to SCRN1 | SGM537:129-132 |
| V-002 | Sub-Base Number (SBSNUM) non-zero | Base Number must be non-zero AND Base record must exist in SGMBSE | ERR MSG 1 displayed | SGM537:197-205 |
| V-003 | Category Number (CATNUM) non-zero | Base and Sub-Base must be non-zero AND both must exist in SGMBSE | ERR MSG 1 or 2 displayed | SGM537:171-193 |
| V-004 | Sub-Category Number (SCTNUM) non-zero | Base, Sub-Base, and Category must all be non-zero AND all must exist | ERR MSG 1, 2, or 3 displayed | SGM537:136-166 |
| V-005 | Finance Major Account (FINCOD) non-zero | Account must exist in GLMAJR | ERR MSG 5 displayed, *IN24 set | SGM537:390-399 |
| V-006 | Finance Major Account when Base-level only | Cannot be zero/blank when Sub-Base=Cat=Sub-Cat=0 | ERR MSG 6 displayed, *IN24 set | SGM537:402-411 |
| V-007 | Status Code (BSESTS) | Must correspond to a valid TBLNAM='SGBSTS' entry in TBLFLD | No blocking error from SGM537 -- validated by TBLF04 | SGM537:376-380 |
| V-008 | Short Name (SGBSNM) | If blank, auto-populated from SGBBSD (Description, 8 chars) | No error -- silent default | SGM537:343-346 |
| V-009 | Description (SGBBSD) | No mandatory validation in SGM537 -- blank description is accepted | No error | SGM537:343 |

---

## 6. Data Entities

### Entity: Course Base Classification (SGMBSE)

**Business Definition:**
The Course Base Master File holds the four-level classification hierarchy used to categorise all courses at Yamaha school branches. Each record represents a node in the hierarchy: a Base, a Sub-Base under a Base, a Category under a Sub-Base, or a Sub-Category under a Category.

**Attributes:**

| Attribute | Type | Length | Description | Validation |
|---|---|---|---|---|
| SGBNUM | Packed Decimal | 3,0 | Course Base Number | PK level 1 -- must be non-zero |
| SGBSBS | Packed Decimal | 3,0 | Sub-Base Number | PK level 2 -- zero if not applicable |
| SGBCAT | Packed Decimal | 3,0 | Category Number | PK level 3 -- zero if not applicable |
| SGBSCT | Packed Decimal | 3,0 | Sub-Category Number | PK level 4 -- zero if not applicable |
| SGBBSD | Character | 40 | Course Base Description | No mandatory check in SGM537 |
| SGBSNM | Character | 8 | Short Name | Defaults from SGBBSD if blank |
| SGBSTS | Character | 1 | Status Code | Must exist in TBLFLD where TBLNAM='SGBSTS' |
| SGBMAJ | Packed Decimal | 4,0 | Finance Major Account | Must exist in GLMAJR if non-zero; mandatory for Base-level |
| SGBCDT | Packed Decimal | 8,0 | Created Date | Set at record creation |
| SGBCTI | Packed Decimal | 6,0 | Created Time | Set at record creation |
| SGBCID | Packed Decimal | 5,0 | Created By (user number) | References SCHUSR.SCHNUM |
| SGBUDT | Packed Decimal | 8,0 | Updated Date | Updated on every save |
| SGBUTI | Packed Decimal | 6,0 | Updated Time | Updated on every save |
| SGBUID | Packed Decimal | 5,0 | Updated By (user number) | References SCHUSR.SCHNUM |

**Related Files:**
- `SGMBSE` - Course Base Master (this entity)
- `WRKBSE` - Work file used by SGM542 for multi-selection staging
- `TBLFLD` - Shared reference table for status code lookup
- `GLMAJR` - GL Major Accounts for finance account validation
- `SCHUSR` - School User Master for audit trail name resolution

---

### Entity: School User (SCHUSR)

**Business Definition:**
The School User Master stores the internal profiles of school staff who are authorised to use the school administration system. Each user has a numeric user number, a display name, and a plain-text password.

**Attributes:**

| Attribute | Type | Length | Description |
|---|---|---|---|
| SCHNUM | Packed Decimal | 5,0 | User Number (PK) |
| SCHNAM | Character | 30 | User Name (displayed in audit trail) |
| SCHPAS | Character | 12 | Password -- stored as plain text (security risk) |

**Used By Processes:**
- Authentication (via SGM580)
- Audit trail display on SCRN1 (Created By name, Updated By name)

---

## 7. External Interfaces

### Program Calls

| Called Program | Caller | Purpose | Key Parameters |
|---|---|---|---|
| SGM580 | SGM537CL | School user authentication | System area 'SCH', IBM i user profile, minimum level 1, returns CANCOD and user number |
| DATE10 | SGM537 | Retrieve current system date with century | Returns SCDATE (8-char date string) |
| DAT507 | SGM537 | Date format conversion YMD to DMY and reverse | Input date, input format, output format, returns converted date |
| SGM539 | SGM537 | Course Base Classification search subfile | Returns selected Base/Sub-Base/Category/Sub-Category numbers + short name |
| SGM538 | SGM537 (GETDSC subroutine) | Retrieve descriptions for all four hierarchy levels | Input 4-part key, returns DSC01-DSC04 (40A each, '--' if not found) |
| TBLF03 | SGM537 | Table field popup -- display valid status code choices | TBLNAM='SGBSTS', returns selected TBLVAL |
| TBLF04 | SGM537 | Table field validation -- validate a status code | TBLNAM, TBLVAL, returns TBLDSC and TBLYN flag |
| GL0083 | SGM537 | Finance Major Account search popup | Returns selected FINCOD (4,0) |
| SBMPGM | SGM537 (PRINT subroutine) | Submit SGM540 as a batch job | Program name 'SGM540' |
| MSGJOBQ | SGM537 (PRINT subroutine) | Send job queue notification after batch submission | Program name passed |
| SGM542 | SGM537 (PRINT subroutine) | Course Base Multiple Selection subfile | No parameters documented in source |

### File Interfaces

| File | Library | Access | Purpose | Key Fields |
|---|---|---|---|---|
| SGMBSE | BIBASSRC/SCSRC | Read / Write / Update / Delete | Course Base Master -- central entity | SGBNUM + SGBSBS + SGBCAT + SGBSCT (4-part composite) |
| SCHUSR | BIBASSRC/SCSRC | Read | Resolve user numbers to display names for audit trail | SCHNUM |
| TBLFLD | BIBASSRC/MMSRC | Read | Look up and validate status codes (SGBSTS) | TBLNAM + TBLVAL |
| GLMAJR | BIBASSRC/FASRC | Read | Validate and display Finance Major Account names | GLMAC1 |
| MENUCTL | BIBASSRC/CTLSRC | Read | Load screen header control data at startup | Key 1 (structure unknown) |

---

## 8. Security and Authorization

{{info:title=Security Model}}
The Course Base Administration module uses a two-layer security model: IBM i job-level sign-on plus School User profile validation.
{{/info}}

| Function | Required Role | Mechanism | Source |
|---|---|---|---|
| Access Course Base maintenance | School User, access level >= 1 | SGM580 called from SGM537CL with MINLVL=1 | SGM537CL:21 |
| Create / Update / Delete records | Same as access -- no secondary elevation required | No separate approval or supervisor check in SGM537 | SGM537:all |
| Submit batch report (SGM540) | Same as access | No additional check before SBMPGM call | SGM537:459 |

> **Note:** There is no supervisor-level or manager-level override check within SGM537. Any user with access level >= 1 can create, update, and delete any Course Base record, including base-level records with Finance Major Account assignments. This is a security design observation, not a defect, but should be noted for modernisation planning.

---

## 9. Error Messages

{{warning:title=SGM537 Error Messages}}
All six error messages are defined in the compile-time MSG array embedded in SGM537.RPG source (lines 499-504). Messages are displayed in the ERROR field on SCRN1 or SCRN2.
{{/warning}}

| MSG Index | Message Text (verbatim from source) | Trigger Condition | Screen |
|---|---|---|---|
| MSG,1 | "Course Base number is invalid !" | Base Number zero or not found in SGMBSE | SCRN1 |
| MSG,2 | "Sub-Base number is invalid !" | Sub-Base Number not found in SGMBSE | SCRN1 |
| MSG,3 | "Category number is invalid !" | Category Number not found in SGMBSE | SCRN1 |
| MSG,4 | "Sub-Category number is invalid !" | Sub-Category Number (not used in extracted source, defined in array) | SCRN1 |
| MSG,5 | "Finance Major Account not valid, please check !" | Finance account number not found in GLMAJR | SCRN1 edit |
| MSG,6 | "Finance Major Account cannot be blank !" | Base-level record with no Finance account | SCRN1 edit |

---

## 10. Outstanding Questions

{{danger:title=Unknown or Unclear Items}}

| # | Item | Status | Detail |
|---|---|---|---|
| OQ-001 | TBLF03 / TBLF04 internals | Missing source | TBLF03 and TBLF04 source not available in BIBASSRC/SCSRC or BIBASSRC/MMSRC at time of analysis. Exact blocking behaviour for invalid status codes cannot be confirmed. |
| OQ-002 | DATE10 parameter contract | Missing source | DATE10 is called without full parameter documentation. Assumed to return an 8-character date string with century. Cannot verify edge cases (year-end, century rollover). |
| OQ-003 | DAT507 parameter contract | Missing source | DAT507 called with YMD/DMY format flags. Source not available in BIBASSRC. |
| OQ-004 | GL0083 search popup | Missing source | GL0083 is called for Finance Major Account search but source not available. Return parameter is FINCOD (4,0). |
| OQ-005 | SBMPGM / MSGJOBQ | Missing source | Batch submission and job queue notification utilities not available. Cannot verify error handling if batch submission fails. |
| OQ-006 | Delete without dependency check | Data integrity risk | BR-011: Deleting a Base record does not check whether child Sub-Base, Category, or Sub-Category records exist under it. This could leave unreachable orphaned records in SGMBSE. Requires business owner validation. |
| OQ-007 | Description field not mandatory | Data quality gap | SGM537 does not enforce a non-blank Course Base Description. Records with blank descriptions may cause display or reporting issues downstream. |
| OQ-008 | MENUCTL structure unknown | Missing source | SGM537 CHAINs MENUCTL at startup but MENUCTL source is not available in BIBASSRC/CTLSRC. The key structure and fields read are unknown. |
| OQ-009 | SCHPAS plain-text password | Security risk | SCHUSR.SCHPAS is a 12A character field storing passwords as plain text. This is a Critical security concern for any modernisation or cloud migration. |
| OQ-010 | SGM542 parameters | Unclear | SGM542 is called with no parameters in the PRINT subroutine (line 467). It is unclear how SGM542 receives context (which records to offer for selection). |

{{/danger}}

---

## 11. User Story Map

| Role | Story ID | Story | Priority | Status |
|---|---|---|---|---|
| School Administrator | US-001 | Authenticate as a school user | High | Verified from source |
| School Administrator | US-002 | Navigate the four-level hierarchy | High | Verified from source |
| School Administrator | US-003 | Create a new course base record | High | Verified from source |
| School Administrator | US-004 | Edit an existing course base record | High | Verified from source |
| School Administrator | US-005 | Delete a course base record | High | Verified -- no dependency check (OQ-006) |
| School Administrator | US-006 | Print the Course Base Master report | Medium | Verified from source -- batch only |

**Legend:**
- Priority: High = core CRUD function | Medium = supporting function | Low = informational
- Status: Verified from source = traceable to specific lines | Note = caveat applies

---

*End of SGM537 Business Rules Wiki*
*Source: BIBASSRC/SCSRC -- retrieved live from AS/400 (IBM i Developer mode)*
*All statements traceable to SGM537CL.CLP (31L), SGM537.RPG (504L), SGM537FM.DDS (165L), SGM538.RPG (69L)*
