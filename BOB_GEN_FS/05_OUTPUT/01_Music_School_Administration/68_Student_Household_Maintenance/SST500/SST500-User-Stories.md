# User Stories: Student/Household Maintenance

**Module:** Student/Household Maintenance
**Primary Program:** SST500 (CL: SST500CL)
**Menu Option S No:** 68

---

## US-SST500-001: Create a New Student Record

**As a** School user,
**I want to** create a new student master record by entering personal and household details across multiple pages,
**So that** the student is registered in the system and can be enrolled in classes.

**Acceptance Criteria:**
- A new student record is created in SSTMST with the entered name, date of birth, gender, and address.
- The student is assigned a unique student number.
- Last Created By and Last Updated By audit fields are automatically recorded.

---

## US-SST500-002: Update an Existing Student Record

**As a** School user,
**I want to** retrieve an existing student record and update their personal details,
**So that** the student master remains accurate.

**Acceptance Criteria:**
- Entering a student number retrieves the existing record.
- Modified fields are saved and audit fields are updated.
- Staff members cannot maintain their own student master record.

---

## US-SST500-003: Maintain Household Linkage

**As a** School user,
**I want to** link or update the student's household association on page 3,
**So that** household billing and membership linkage is correctly maintained.

**Acceptance Criteria:**
- Page 3 shows the household linkage fields.
- Direct access to page 3 is allowed for new record addition.
- Changes to household association are saved on Accept.

---

## US-SST500-004: Maintain LMS Email

**As a** School user,
**I want to** maintain the student's LMS email address on page 5,
**So that** the student can receive LMS course access notifications.

**Acceptance Criteria:**
- Page 5 shows the LMS email field (added Feb 2025).
- The LMS email field is updated on Accept.

---

## US-SST500-005: Maintain Safra/External Membership

**As a** School user,
**I want to** maintain the student's Safra or external membership details on page 6,
**So that** applicable membership discounts and benefits are correctly applied.

**Acceptance Criteria:**
- Page 6 shows external membership fields including Home Team.
- Changes are saved on Accept.

---

## US-SST500-006: Membership Lock and Inactive Status

**As a** system rule,
**I want to** prevent maintenance of student records where the linked member status is Inactive or Joined-then-left,
**So that** inactive memberships are not inadvertently re-activated.

**Acceptance Criteria:**
- If ECMMBR status is 'I' or 'J', the system displays an error and does not allow view or maintenance.

---

## US-SST500-007: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain student records,
**So that** student master data is protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
