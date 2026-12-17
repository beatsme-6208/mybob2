# User Stories: Student Registration

**Module:** Student Registration
**Primary Program:** SST600CL (CL orchestrator); SST601 (class search); SST602 (registration)
**Menu Option S No:** 69

---

## US-SST600-001: Search for a Class to Register

**As a** School user,
**I want to** search for and select a class using the class search screen,
**So that** I can find the correct class for the student I am registering.

**Acceptance Criteria:**
- The class search screen (SST601) is displayed after authentication.
- Selecting a class passes the class number, year/month, group unit number, and day to the registration screen.

---

## US-SST600-002: Complete Student Registration

**As a** School user,
**I want to** enter the student details and confirm registration on the registration screen,
**So that** the student is enrolled in the selected class.

**Acceptance Criteria:**
- SST602 displays the registration form with class details pre-filled.
- Entering student details and pressing Accept saves the registration.
- Student number, class number, and start date are recorded.

---

## US-SST600-003: Print Confirmation Slip

**As a** School user,
**I want to** optionally print a registration confirmation slip after a successful registration,
**So that** the student or parent receives written confirmation of enrolment.

**Acceptance Criteria:**
- If the confirmation flag is set to 'Y', SST738CL is called to print a confirmation slip.
- The slip includes student number, class number, and start date.

---

## US-SST600-004: Print Registration Card

**As a** School user,
**I want to** optionally print a registration card after a successful registration,
**So that** the student has a physical registration card.

**Acceptance Criteria:**
- If the card flag is set to 'Y', SST739CL is called to print a registration card.

---

## US-SST600-005: Handle Student Referral

**As a** School user,
**I want to** trigger referral processing if the registering student was referred by another student,
**So that** referral payment entitlements are correctly tracked.

**Acceptance Criteria:**
- If the referral flag is 'Y', SST513 is called with user number, student number, class number, and start date.

---

## US-SST600-006: Submit Enrolment Extract

**As a** system rule,
**I want to** automatically submit an enrolment data extract job after every successful registration,
**So that** downstream enrolment reporting is kept up to date.

**Acceptance Criteria:**
- SEN501JQ is submitted via SBMJOB using the job queue from MENU16 option 9325 on every successful registration.

---

## US-SST600-007: Register Multiple Students Sequentially

**As a** School user,
**I want to** be returned to the class search screen after each registration,
**So that** I can process multiple registrations in a single session.

**Acceptance Criteria:**
- After completing registration and post-processing, the CL returns to the class search screen (SCREEN1).
- The session continues until the user presses Cmd 01 on the class search screen.

---

## US-SST600-008: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can register students,
**So that** enrolment records are protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
