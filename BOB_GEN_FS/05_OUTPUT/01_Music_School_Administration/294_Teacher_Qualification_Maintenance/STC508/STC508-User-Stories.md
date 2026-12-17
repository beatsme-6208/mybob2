# Teacher Qualification Maintenance -- User Stories

**Program:** STC508  
**Module:** School Administration (SCH)  

---

## Epic: Maintain Teacher Qualification Records

As a school administrator, I need to manage the qualifications held by each teacher so that the school has an accurate register of teacher credentials.

---

### US-001: Add a New Qualification Record

**As a** school administrator  
**I want to** record a new qualification for a teacher  
**So that** the teacher's credentials are accurately reflected in the system

**Acceptance Criteria:**
- I can open the Teacher Qualification Maintenance screen
- I can select a teacher and enter qualification details
- The system saves the qualification record and confirms success

---

### US-002: Amend an Existing Qualification Record

**As a** school administrator  
**I want to** update the details of a qualification record  
**So that** any changes to a teacher's credentials (e.g. renewal dates) are recorded

**Acceptance Criteria:**
- I can select an existing qualification record and modify its details
- The system saves the updated record immediately upon confirmation

---

### US-003: Delete a Qualification Record

**As a** school administrator  
**I want to** remove a qualification record that is no longer valid  
**So that** the teacher's credential list remains accurate

**Acceptance Criteria:**
- I can select a qualification record for deletion
- The system confirms the deletion and removes the record

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff access this function  
**So that** teacher qualification data is protected

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC508CL*
