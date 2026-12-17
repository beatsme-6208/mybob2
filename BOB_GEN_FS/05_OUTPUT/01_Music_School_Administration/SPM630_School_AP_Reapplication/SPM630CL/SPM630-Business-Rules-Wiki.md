# School AP Re-application

## Business Rules Wiki -- Business View v2

**Module:** School AP Re-application Request
**Primary Program:** SPM630CL / SPM630
**Green-screen title:** `School AP Re-application` (DDS record format: SCRN1)
**Document Standard:** Business View v2

---

## 1. Purpose

This module allows an authorised school user to re-apply an existing Advance Payment (AP) credit
balance held against a student back to a new purpose -- either to a specific course class fee, to
a deposit obligation, or to a registration/administration/GIRO surcharge fee. The screen presents
the available AP balance and guides the user to select exactly one application target before
confirming the transaction.

---

## 2. Access Control

Access is controlled by the school authorisation system before the request screen is shown.

### BR-001: School-Level Access Required

**Rule:** The user must have a minimum access level of 1 for program SPM630 before the request
screen is displayed.

**Detail:** The school authentication service checks the user profile against the school access
table. If the user is not authorised, the session ends immediately without displaying the screen.

**Business Impact:**
- Pass: The request screen opens and the user may proceed.
- Fail: The session is terminated silently with no error message shown to the user.

**Related Stories:** US-001

---

## 3. Student Identification

### BR-002: Student Number Is Mandatory Before Any Action

**Rule:** A valid student number must be entered before searching for a class, viewing outstanding
balances, or proceeding to acceptance.

**Business Impact:**
- Pass: The selected action proceeds normally.
- Fail: "Student Number must not be blank !" is displayed and the cursor is positioned on the
  Student Number field.

**Related Stories:** US-002

### BR-003: Student Must Exist in the System

**Rule:** The student number entered must correspond to an active student record.

**Business Impact:**
- Pass: The student name is displayed on screen and processing continues.
- Fail: "Student Number is not exist, please check !" is displayed.

**Related Stories:** US-002

---

## 4. Available AP Balance

### BR-004: AP Balance Is Calculated from Active Advance Payment Records

**Rule:** The Total Available AP displayed is the sum of all advance payment records for the
student that have an active or waiting status and a non-zero remaining balance, filtered to records
where the authorised school matches.

**Detail:** Records with a status of Completed are excluded. Where a re-application was previously
authorised by a different school, the posting school is verified against the student class school
before the amount is included.

**Business Impact:**
- Pass: The Total Available AP field shows the correct available credit.
- Fail: "This student does not have any AP amount for Re-Apply !" is displayed if no qualifying AP
  records are found.

**Related Stories:** US-003

### BR-005: Authorised Refund Must Not Be Completed

**Rule:** If a re-application record exists and its authorised refund status shows Completed, it
cannot be re-applied again.

**Business Impact:**
- Pass: Record is included in the AP balance calculation.
- Fail: "Authorised refund status shown 'Completed', pls check." is displayed.

**Related Stories:** US-003

### BR-006: School Must Match for Cross-School Re-application

**Rule:** When an AP was authorised by a different school, the school number on the original
re-application must match the student's current class school number.

**Business Impact:**
- Pass: The AP amount is included in the available balance.
- Fail: "School authorised to refund not same as class school." is displayed.

**Related Stories:** US-003

---

## 5. Class Selection (Application to Course Fee)

### BR-007: Class Number and Student Start Date Are Required Together

**Rule:** If the user wishes to re-apply the AP to a course class fee, both a class number and a
student start date must be specified.

**Business Impact:**
- Pass: Fee calculation proceeds using the class and start date.
- Fail: "Please specify Student Start Date !" if only the class number is provided without a date.

**Related Stories:** US-004

### BR-008: Student Start Date Must Be a Valid Calendar Date

**Rule:** The student start date must be a real calendar date in DD/MM/YYYY format and must fall
within a valid year range.

**Business Impact:**
- Pass: The date is accepted and converted internally for fee lookup.
- Fail: "Invalid Date entered." is displayed.

**Related Stories:** US-004

### BR-009: Student Must Have an Active Class Record

**Rule:** The class record for the given student, class number, and start date must exist and be
active. A class where the start date equals the end date is not valid.

**Business Impact:**
- Pass: The class details and course name are displayed.
- Fail: "Student Class not Active, please check !" is displayed.

**Related Stories:** US-004

### BR-010: Class Must Have a Payable Fee

**Rule:** The monthly fee calculated for the selected class and billing month must be greater than
zero after any applicable discount is applied.

**Detail:** The fee is computed from the course unit fee table for the applicable effective date.
If the student joined after the 15th of the month, or the class ends before the 16th of the month,
only half the monthly fee applies. Any approved discount is deducted.

**Business Impact:**
- Pass: The calculated balance is displayed and the user may proceed to acceptance.
- Fail: "No PAYMENT required for CLASS selected !" is displayed.

**Related Stories:** US-004

---

## 6. Application Target Selection

The screen presents three mutually exclusive application targets. The user must select exactly one.

### BR-011: Exactly One Application Target Must Be Selected

**Rule:** The user must mark exactly one of the three application sections with an X before
accepting. Selecting more than one, or none, is not permitted.

**Business Impact:**
- Pass: The selected target is passed to the confirmation screen.
- Fail: "Please select only one from 1, 2, 3 for Application !" is displayed.

**Related Stories:** US-005

### BR-012: Deposit Application Requires Existing Deposit Record

**Rule:** If the user selects section 2 (Application to Deposit), the student must have an
outstanding deposit invoice with active status.

**Business Impact:**
- Pass: The deposit amount is displayed and the user may proceed.
- Fail: "Student has no DEPOSIT to apply !" is displayed.

**Related Stories:** US-005

### BR-013: Deposit Amount Must Be Fully Covered by AP Balance

**Rule:** If applying to a deposit, the deposit amount must not exceed the available AP balance.
Full payment is required -- partial deposit application is not permitted.

**Business Impact:**
- Pass: The application proceeds to the confirmation screen.
- Fail: "AP amt is insufficient for Deposit Payment, apply to others!" is displayed.

**Related Stories:** US-005

### BR-014: RegFee/AdminFee/GIRO Surcharge Application Requires Outstanding Balance

**Rule:** If the user selects section 3 (Application to Registration Fee, Admin Fee, or GIRO
Surcharge), at least one of those fee types must have an outstanding active balance for the student.

**Business Impact:**
- Pass: The application proceeds to the confirmation screen.
- Fail: "Student has no RegFee/AdmFee/GIROSurcharge to apply !" is displayed.

**Related Stories:** US-005

### BR-015: Class and Deposit Cannot Be Selected Simultaneously

**Rule:** If a class number and start date are entered, the user cannot also mark the Deposit
(section 2) or Other Fees (section 3) selection. Only one application channel is permitted per
transaction.

**Business Impact:**
- Pass: The single selection proceeds.
- Fail: "Please select only one from 1, 2, 3 for Application !" is displayed.

**Related Stories:** US-005

---

## 7. GIRO Payment Check

### BR-016: Re-application Is Blocked If GIRO Payment Is In Progress

**Rule:** If a GIRO deduction for the student's class is currently in a Waiting status (not yet
processed by the bank), no AP re-application is permitted.

**Detail:** This prevents double-payment situations where the GIRO deduction and the AP
re-application would both reduce the outstanding balance for the same billing period.

**Business Impact:**
- Pass: No active GIRO waiting -- the transaction continues.
- Fail: "GIRO payment is in PROGRESS, Re-application not allowed!" is displayed.

**Related Stories:** US-005

---

## 8. Record Locking

### BR-017: Student Record Must Not Be Locked by Another User

**Rule:** Before the transaction is accepted, the system checks whether the student master record
is already locked by another active session.

**Detail:** If another user is editing the same student, the program displays a lock warning and
identifies the user holding the lock by name. The current user may retry or cancel.

**Business Impact:**
- Pass: The lock is acquired and processing continues to the confirmation screen (SPM631CL).
- Fail: "Please check who is accessing student record before proceed!" is displayed, along with
  the name of the user currently holding the lock.

**Related Stories:** US-006

---

## 9. Confirmation

### BR-018: Acceptance Passes All Details to Confirmation Screen

**Rule:** When the user presses Cmd 07 (Accept) and all validations pass, the system calls the
confirmation program (SPM631CL) passing the student number, class details, AP balance, discount
rate, deposit information, and application target selection.

**Detail:** The request screen is cleared and re-displayed after the confirmation returns, ready
for the next transaction. No data is committed on the request screen itself -- commitment occurs
in the confirmation program.

**Business Impact:**
- Pass: The confirmation screen (green-screen title: 'School AP Re-application Confirmation',
  DDS record format: SPM631FM) is displayed with pre-populated values.
- Fail: If the confirmation returns a cancel response (Cmd 01), the user is returned to the
  request screen with all fields cleared.

**Related Stories:** US-006

---

## 10. Command Keys

| Command Key | Label on Screen | Action |
|---|---|---|
| Cmd 01 | Return | Cancel and exit; releases any record lock held |
| Cmd 03 | Srch Student AP | Search for student AP records (calls SPM632) |
| Cmd 04 | Srch Stud Class | Search for active student classes (calls SST604) |
| Cmd 05 | View Outstding | View student outstanding balances (calls SPM938) |
| Cmd 06 | Srch Student | Search for student by number (calls SST501) |
| Cmd 07 | Accept | Validate and proceed to confirmation (calls SPM631CL) |
| Roll Up / Roll Down | (scroll) | Not used for navigation in this screen |

---

## 11. Data Entities

| Business Entity | Description | Usage |
|---|---|---|
| Student Master | Core student identity and name | Validated on entry; name displayed |
| Advance Payment Record | AP credits available for re-application | Read to calculate available AP balance |
| Student Class Record | Active enrolment for the student | Read to verify class is active |
| Course Unit Fee | Fee schedule for the class by effective date | Read to compute monthly fee due |
| School Authorisation | User access level per program per school | Read at startup for access check |
| Student Lock | Concurrent access lock on the student record | Written on accept; deleted on cancel or exit |
| Deposit Invoice | Outstanding deposit obligation for the student | Read to validate deposit application target |
| GIRO Outstanding Detail | Pending GIRO deductions in Waiting status | Read to enforce GIRO-in-progress block |
| System Control Options | Sequence counter for lock record generation | Updated on lock write |

---

## 12. Known Gaps and Limitations

| Item | Description |
|---|---|
| Partial deposit application | The screen requires full payment for deposit re-application; partial amounts are not supported |
| GIRO blocking scope | Only Waiting-status GIRO records trigger the block; Submitted or Processed records do not |
| Modification history | 6 rounds of enhancements between 2001 and 2015; oldest logic (2001-2004) not covered by inline comments |
