# Teacher Master File Maintenance -- User Stories

**Program:** STC500  
**Module:** School Administration (SCH)  

---

## Epic: Maintain Teacher Master Records

As a school administrator, I need to manage the master records of all teachers so that the school has an accurate and up-to-date register of its teaching staff.

---

### US-001: Add a New Teacher Record

**As a** school administrator  
**I want to** add a new teacher to the master file  
**So that** the teacher can be assigned courses, qualifications, and fee codes

**Acceptance Criteria:**
- I can open the Teacher Master File Maintenance screen from the menu
- I can enter the required details for a new teacher
- The system confirms the record has been saved
- The new teacher is immediately visible in the teacher list

---

### US-002: View an Existing Teacher Record

**As a** school administrator  
**I want to** view the details of an existing teacher  
**So that** I can verify or reference their information

**Acceptance Criteria:**
- I can search for or browse to a teacher record
- All fields of the teacher master record are displayed clearly
- No changes are made to the record when I view it

---

### US-003: Amend a Teacher Record

**As a** school administrator  
**I want to** amend the details of an existing teacher record  
**So that** the teacher's information remains current and accurate

**Acceptance Criteria:**
- I can select a teacher record for amendment
- I can modify one or more fields
- The system saves the changes upon my confirmation
- The updated information is immediately reflected in the system

---

### US-004: Delete a Teacher Record

**As a** school administrator  
**I want to** delete a teacher record that is no longer required  
**So that** the teacher list remains clean and relevant

**Acceptance Criteria:**
- I can select a teacher record for deletion
- If the teacher has active course assignments, qualifications, or fee codes, the system blocks the deletion and displays an appropriate message
- If the teacher has no active links, the system deletes the record upon my confirmation
- The deleted record no longer appears in the teacher list

---

### US-005: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff access the teacher maintenance function  
**So that** teacher data is protected from unauthorised changes

**Acceptance Criteria:**
- A user without School Administration module access cannot open this screen
- A user with access below Level 1 cannot open this screen
- Unauthorised attempts result in the user being returned to the menu without seeing any data

---

*Generated from source: BIBASSRC/SCSRC/STC500CL*
