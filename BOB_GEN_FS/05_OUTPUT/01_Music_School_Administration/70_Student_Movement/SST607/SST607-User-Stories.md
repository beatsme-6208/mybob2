# User Stories: Student Movement

**Module:** Student Movement
**Primary Program:** SST607 (CL: SST607CL)
**Menu Option S No:** 70

---

## US-SST607-001: Process a Student Class Movement

**As a** School user,
**I want to** select a student, choose a movement type, and confirm the movement,
**So that** the student's class enrolment status is updated (transfer, termination, etc.).

**Acceptance Criteria:**
- The movement screen (SST607) allows entry of student, class, and movement details.
- Pressing Cmd KG confirms the movement and triggers SST608 (the movement engine).
- The movement is recorded and audit files are updated.

---

## US-SST607-002: Cancel a Movement

**As a** School user,
**I want to** press Cmd 01 to cancel the movement before confirming,
**So that** no changes are made if I entered incorrect details.

**Acceptance Criteria:**
- Pressing Cmd 01 (KA) exits without processing the movement.
- All Phase 1 work files (WRKSST, WRKDBA, WRKCEF) are cleaned up.

---

## US-SST607-003: Print Movement Confirmation Slip

**As a** School user,
**I want to** optionally print a movement confirmation slip after a successful movement,
**So that** the student or parent has written confirmation of the change.

**Acceptance Criteria:**
- If the confirmation flag is 'Y', SST744 is called to print a confirmation slip.
- The slip uses WRKDBA data and is printed before the work files are cleaned up.

---

## US-SST607-004: Automatic Batch Processing After Movement

**As a** system rule,
**I want to** automatically submit school audit and enrolment extract jobs after each successful movement,
**So that** downstream reports and GL audit records are kept current.

**Acceptance Criteria:**
- SPM522JQ (school audit batch) is submitted using job queue from MENU16 option 9325.
- SEN501JQ (enrolment extract) is submitted using the same job queue.
- Both jobs are submitted after every confirmed movement.

---

## US-SST607-005: Handle Course Exit Fee

**As a** system rule,
**I want to** present course exit fee information if a student is quitting a class,
**So that** any applicable exit fees are identified and processed before the movement is finalised.

**Acceptance Criteria:**
- WRKCEF (Course Exit Fee work file) is prepared before the movement screen is called.
- WRKCEFL1 (logical view on WRKCEF) is also created.
- These files persist across the movement session until the user exits entirely.

---

## US-SST607-006: Process Multiple Movements Sequentially

**As a** School user,
**I want to** be returned to the movement screen after each completed movement,
**So that** I can process multiple student movements in a single session.

**Acceptance Criteria:**
- After each movement, Phase 2 work files are cleaned up and the CL returns to START for the next movement.
- WRKCEF persists across movements until the user presses Cmd 01 to exit.

---

## US-SST607-007: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can process student movements,
**So that** enrolment changes are protected from unauthorised modifications.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
