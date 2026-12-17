# User Stories -- GIRO Deduction Dates Enquiry

**Program:** SPM791 (Controller: SPM791CL)  
**Menu Entry:** S No 203 -- GIRO Deduction Dates Enquiry

---

## Epic: GIRO Schedule Visibility

### US-001 -- View GIRO Deduction Dates

**As a** school administrator,  
**I want to** view the scheduled GIRO deduction dates for my school,  
**So that** I can communicate payment dates to students and parents.

**Acceptance Criteria:**
- I must be authenticated as a valid SCH-group user (level 1 or above) via SGM580
- If I am not authorised, the system exits without displaying data
- The screen shows all scheduled GIRO deduction dates for my school
- I can page through the list using Roll Up / Roll Down
- I can exit with F3

---

### US-002 -- Access Restriction

**As a** system administrator,  
**I want** only authorised school users to access GIRO deduction date information,  
**So that** GIRO scheduling data is protected from unauthorised access.

**Acceptance Criteria:**
- SGM580 must return CANCOD='OK' before data is displayed
- If CANCOD is not 'OK', program exits immediately
- School number (INNBR) from SGM580 restricts data to the user's school

---

## Notes

- Read-only enquiry; no data modification allowed
- Maintains consistency with SPM500 (GIRO Schedule Date Table maintenance)
