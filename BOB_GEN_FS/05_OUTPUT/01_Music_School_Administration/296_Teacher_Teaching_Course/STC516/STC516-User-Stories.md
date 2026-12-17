# Teacher Teaching Course -- User Stories

**Program:** STC516  
**Module:** School Administration (SCH)  

---

## Epic: Maintain Teacher Course Assignments

As a school administrator, I need to record which courses each teacher is authorised to teach so that scheduling and timetabling functions have accurate data.

---

### US-001: Assign a Course to a Teacher

**As a** school administrator  
**I want to** assign a course to a teacher  
**So that** the teacher can be scheduled to teach that course

**Acceptance Criteria:**
- I can open the Teacher Teaching Course screen
- I can select a teacher and assign one or more courses
- The system saves the assignment and confirms success

---

### US-002: Amend a Course Assignment

**As a** school administrator  
**I want to** amend an existing course assignment  
**So that** changes in a teacher's teaching responsibilities are reflected

**Acceptance Criteria:**
- I can select an existing assignment and modify the relevant details
- The system saves the update immediately upon confirmation

---

### US-003: Remove a Course Assignment

**As a** school administrator  
**I want to** remove a course assignment that is no longer valid  
**So that** a teacher is not incorrectly scheduled for courses they no longer teach

**Acceptance Criteria:**
- I can select a course assignment for removal
- The system confirms the removal and updates the record

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff can assign courses to teachers  
**So that** scheduling data is accurate and protected

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC516CL*
