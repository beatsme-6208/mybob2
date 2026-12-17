# User Stories -- Re-Print CHQ/GIRO Refund Form

**Program:** SPM564 / SPM564CL
**Module:** School Payment Management

---

## US-01: Search for a Refund Transaction to Re-Print

**As a** school accounts officer,
**I want to** search for a previously issued cheque or GIRO refund by reference number,
**So that** I can locate the correct refund record before re-printing the form.

### Acceptance Criteria
- I can enter a refund reference number on the search screen.
- The system retrieves and displays the matching refund record.
- If no match is found or I cancel the search, the function exits without printing.

---

## US-02: Review Refund Details Before Printing

**As a** school accounts officer,
**I want to** review the refund details before confirming the re-print,
**So that** I can verify I have the correct refund record before sending it to the printer.

### Acceptance Criteria
- After locating a refund, the system displays the refund details on screen.
- I can exit without printing if the details are not correct.

---

## US-03: Select Printer for the Refund Form

**As a** school accounts officer,
**I want to** choose which printer to use for the refund form,
**So that** the form is printed to the correct printer in my school.

### Acceptance Criteria
- The system displays a printer selection dialog.
- I can select a specific printer or use the default.
- Two copies of the refund form are always printed.

---

## US-04: Re-Print Multiple Refund Forms in One Session

**As a** school accounts officer,
**I want to** re-print multiple refund forms without returning to the main menu each time,
**So that** I can process a batch of re-print requests efficiently.

### Acceptance Criteria
- After each successful print, the system automatically returns to the search screen.
- I can search for and print another refund form immediately.
- I can exit at any point by cancelling at the search screen.

---

## US-05: Restrict Access to Authorised Users

**As a** system administrator,
**I want to** ensure only authorised school payment users can re-print refund forms,
**So that** refund documentation is protected from unauthorised access.

### Acceptance Criteria
- The system checks user authorisation before displaying any screens.
- Unauthorised users cannot access the function.
