# User Stories -- GIRO Schedule Date Table

**Program:** SPM500 / SPM500CL
**Module:** School Payment Management

---

## US-01: Maintain GIRO Schedule Dates for a School

**As a** school accounts officer,
**I want to** add, change, or delete GIRO deduction schedule dates for my school,
**So that** the system knows on which dates to submit GIRO deductions to the bank.

### Acceptance Criteria
- The system checks my authorisation before displaying the maintenance screen.
- I can view the existing GIRO schedule dates for my school.
- I can add new schedule dates, change existing ones, or delete obsolete entries.
- Changes take effect immediately within my school's scope.

---

## US-02: Restrict Maintenance to Authorised Users

**As a** system administrator,
**I want to** ensure only authorised school payment users can maintain GIRO schedule dates,
**So that** the GIRO submission schedule is not changed without proper authority.

### Acceptance Criteria
- Unauthorised users cannot access the GIRO schedule date maintenance function.
- The system terminates immediately if authorisation fails.
