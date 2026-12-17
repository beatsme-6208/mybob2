# User Stories -- Re-Print GIRO Failure Letter and Create Deposit

**Program:** SPM851 / SPM851CL
**Module:** School Payment Management

---

## US-01: Re-Print a GIRO Failure Letter for a Student

**As a** school accounts officer,
**I want to** re-print the GIRO failure letter for a student's failed payment,
**So that** the student receives notification of the failed GIRO deduction.

### Acceptance Criteria
- System checks authorisation before displaying the selection screen.
- I can select the student, class, and schedule date.
- After selection, the GIRO failure letter is printed and a deposit record is created.

---

## US-02: Re-Print Multiple Letters in One Session

**As a** school accounts officer,
**I want to** process multiple GIRO failure letter re-prints without returning to the menu,
**So that** I can handle a batch of failures efficiently.

### Acceptance Criteria
- After each print, the system returns to the selection screen automatically.
- I can exit at any point by pressing the cancel key.
