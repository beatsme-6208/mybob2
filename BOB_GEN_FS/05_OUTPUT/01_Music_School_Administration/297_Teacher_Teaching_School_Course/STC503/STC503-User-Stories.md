# Teacher Teaching School Course -- User Stories

**Program:** STC503  
**Module:** School Administration (SCH)  

---

## Epic: Maintain School-Specific Teacher Course Assignments

As a school administrator, I need to record which teachers are assigned to which courses at which school locations so that the correct teacher delivers the correct course at each school.

---

### US-001: Assign a Teacher to a School-Specific Course

**As a** school administrator  
**I want to** assign a teacher to a course at a specific school  
**So that** the teacher is scheduled for that course at that location

**Acceptance Criteria:**
- I can open the Teacher Teaching School Course screen
- I can select a teacher, a school, and a course and create the assignment
- The system saves the assignment and confirms success

---

### US-002: Amend a School-Course Assignment

**As a** school administrator  
**I want to** amend an existing school-course assignment  
**So that** changes in school-specific teaching arrangements are recorded

**Acceptance Criteria:**
- I can select an existing assignment and modify the relevant details
- The system saves the update immediately upon confirmation

---

### US-003: Remove a School-Course Assignment

**As a** school administrator  
**I want to** remove a school-course assignment that is no longer valid  
**So that** the teacher is not incorrectly scheduled at that school

**Acceptance Criteria:**
- I can select an assignment for removal
- The system confirms the removal and updates the record

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff can manage school-course assignments  
**So that** school-specific scheduling data is protected

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC503CL*
