# School AP Re-application -- User Stories

**Module:** School AP Re-application Request
**Primary Program:** SPM630CL / SPM630
**Document Standard:** Business View v2

---

## Epic 1: Access and Identification

### US-001: Authorised School Login

**As a** school finance user,
**I want** the system to verify my access level before showing the re-application screen,
**So that** only authorised staff can apply advance payment credits.

**Acceptance Criteria:**

- **Given** I am logged in with a user profile that has minimum access level 1 for SPM630,
  **When** I launch the School AP Re-application program,
  **Then** the request screen is displayed (green-screen title: 'School AP Re-application',
  DDS record format: SCRN1).

- **Given** I do not have the required access level,
  **When** I attempt to launch the program,
  **Then** the session ends immediately and the screen is not shown.

---

### US-002: Identify the Student

**As a** school finance user,
**I want** to enter or search for a student number,
**So that** I can see the available AP balance for that student.

**Acceptance Criteria:**

- **Given** I press Cmd 06 (Srch Student),
  **When** the student search screen (SST501) returns a student number,
  **Then** the student name is displayed on the request screen next to the Student Number field.

- **Given** I type a student number directly and proceed,
  **When** the student exists in the system,
  **Then** the student name is displayed.

- **Given** I proceed without entering a student number,
  **When** I attempt any action,
  **Then** the message "Student Number must not be blank !" appears.

- **Given** I enter a student number that does not exist,
  **When** the system validates it,
  **Then** the message "Student Number is not exist, please check !" appears.

---

## Epic 2: AP Balance Review

### US-003: View Available Advance Payment Balance

**As a** school finance user,
**I want** to see the total AP credit available for re-application,
**So that** I know how much can be applied before choosing a target.

**Acceptance Criteria:**

- **Given** I have entered a valid student number,
  **When** the system scans the student's advance payment records,
  **Then** the Total Available AP field shows the net balance of all active, non-completed AP
  records where the authorised school matches.

- **Given** no qualifying AP records exist for the student,
  **When** I attempt to proceed,
  **Then** the message "This student does not have any AP amount for Re-Apply !" appears.

- **Given** an AP record exists but its authorised refund status is Completed,
  **When** the system processes that record,
  **Then** it is excluded from the available balance and the message
  "Authorised refund status shown 'Completed', pls check." is displayed.

- **Given** an AP record was authorised by a different school,
  **When** that school does not match the student's current class school,
  **Then** the message "School authorised to refund not same as class school." is displayed.

- **Given** I press Cmd 03 (Srch Student AP),
  **When** the AP search screen (SPM632) returns a selection,
  **Then** the student number and type are populated from the search result.

---

## Epic 3: Class Fee Application

### US-004: Apply AP to Course Class Fee

**As a** school finance user,
**I want** to re-apply an AP balance against a student's upcoming course class fee,
**So that** the outstanding fee is reduced by the advance payment.

**Acceptance Criteria:**

- **Given** I press Cmd 04 (Srch Stud Class),
  **When** the class search screen (SST604) returns a class number and start date,
  **Then** the Class Number, Student Start Date, and Course Name fields are populated on screen.

- **Given** a class number and start date are populated,
  **When** the system locates the class record,
  **Then** the course name and calculated monthly fee are displayed.

- **Given** the student start date is provided in DD/MM/YYYY format,
  **When** the date is not a valid calendar date,
  **Then** the message "Invalid Date entered." appears.

- **Given** a valid class and start date are entered,
  **When** the class record is not active (start date equals end date),
  **Then** the message "Student Class not Active, please check !" appears.

- **Given** the class record is active but the computed monthly fee is zero or negative,
  **When** I attempt to accept,
  **Then** the message "No PAYMENT required for CLASS selected !" appears.

- **Given** the student joined after the 15th of the billing month,
  **When** the fee is calculated,
  **Then** only half the monthly fee is applied for that month.

---

## Epic 4: Application Target and Acceptance

### US-005: Select Application Target and Validate

**As a** school finance user,
**I want** to mark exactly one of the three application targets (Class Fee, Deposit, or
RegFee/AdminFee/GIRO Surcharge) using X,
**So that** the system knows where to apply the AP credit.

**Acceptance Criteria:**

- **Given** I mark section 1 (Class Fee) with X,
  **When** a valid class number and start date are present,
  **Then** the AP is queued for application against the course class fee.

- **Given** I mark section 2 (Deposit) with X,
  **When** the student has no active outstanding deposit,
  **Then** the message "Student has no DEPOSIT to apply !" appears.

- **Given** I mark section 2 (Deposit) with X and the deposit amount exceeds the available AP,
  **When** I attempt to accept,
  **Then** the message "AP amt is insufficient for Deposit Payment, apply to others!" appears.

- **Given** I mark section 3 (RegFee/AdminFee/GIRO Surcharge) with X,
  **When** none of those fee types have an outstanding active balance,
  **Then** the message "Student has no RegFee/AdmFee/GIROSurcharge to apply !" appears.

- **Given** I mark more than one section,
  **When** I attempt to accept,
  **Then** the message "Please select only one from 1, 2, 3 for Application !" appears.

- **Given** I mark none of the sections,
  **When** I attempt to accept,
  **Then** the message "Please select only one from 1, 2, 3 for Application !" appears.

- **Given** I enter a class number and also mark section 2 or section 3,
  **When** I attempt to accept,
  **Then** the message "Please select only one from 1, 2, 3 for Application !" appears.

- **Given** a GIRO deduction for the student's class is in a Waiting status,
  **When** I attempt to accept,
  **Then** the message "GIRO payment is in PROGRESS, Re-application not allowed!" appears.

---

### US-006: Lock Student Record and Proceed to Confirmation

**As a** school finance user,
**I want** the system to lock the student record and open the confirmation screen,
**So that** no other user can change the student's data while I am confirming the re-application.

**Acceptance Criteria:**

- **Given** all validations pass and I press Cmd 07 (Accept),
  **When** the student master record is not locked by another user,
  **Then** the system acquires the lock and opens the confirmation screen (SPM631CL,
  green-screen title: 'School AP Re-application Confirmation').

- **Given** another user currently holds the student record lock,
  **When** I attempt to accept,
  **Then** the message "Please check who is accessing student record before proceed!" is displayed
  along with the name of the user holding the lock.

- **Given** I press Cmd 01 (Return) at any point,
  **When** the program exits,
  **Then** any lock held on the student record is released immediately.

- **Given** the confirmation screen returns after the user cancels (Cmd 01 on confirmation),
  **When** I am back on the request screen,
  **Then** all fields are cleared and the lock is released, ready for a new transaction.

---

## Appendix: Search Programs Called

| Cmd Key | Program Called | Purpose |
|---|---|---|
| Cmd 03 | SPM632 | Search student AP records |
| Cmd 04 | SST604 | Search student active classes |
| Cmd 05 | SPM938 | View student outstanding balances |
| Cmd 06 | SST501 | Search student by number |
