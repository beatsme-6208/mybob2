# User Stories — STC557 Teacher Payroll Listing

**Program:** STC557  
**Menu S No:** 386  
**Module Title:** Teacher Payroll Listing  
**Last Updated:** 2026-12-17

---

## Epic

As an **School Payroll Administrator**, I need to print the Teacher Payroll Listing for a selected payroll year/month and school, so that payroll records can be verified, distributed, and filed.

---

## User Stories

### US-557-001 — Access Control

**As a** School Payroll Administrator,  
**I want** the system to verify my school-level authority before showing me the print prompt,  
**So that** only authorised staff can generate the payroll listing.

**Acceptance Criteria:**
- AC1: SGM580 authority check is performed by the CL controller before the screen is displayed; failure exits without showing any screen.
- AC2: Upon successful entry, my default school is pre-loaded from my user profile.

---

### US-557-002 — Enter Payroll Year/Month

**As a** School Payroll Administrator,  
**I want** to enter the payroll year/month for which I want to print the listing,  
**So that** the correct payroll period's data is printed.

**Acceptance Criteria:**
- AC1: If I leave the field blank, the system shows "Printing Year / Month must not be blank!" and returns to the screen.
- AC2: If I enter an invalid date format, the system shows "Year/Month must be in YYYYMM format." and returns.
- AC3: If I enter a future month, the system shows "Commission YYYYMM not allow for future month!" and returns.
- AC4: If the HR merge process for the entered Yr/Mth is not yet complete, the system shows "HR Payroll process not complete yet. Not allow to print." and blocks printing.

---

### US-557-003 — Select School / Store

**As a** School Payroll Administrator,  
**I want** to choose whether to print for all authorised schools or a specific school,  
**So that** I receive the appropriate scope of the payroll listing.

**Acceptance Criteria:**
- AC1: Leaving School/Store blank prints for all authorised schools; the school text shows "All Authorised Schools."
- AC2: I can press Cmd 02 (F2) to open the school search and select an authorised school.
- AC3: If I type a school number that does not exist in the system, the system shows "School/Store not exist, please check!"
- AC4: If I type a school number for which I am not authorised, the system shows "You are not authorised to access this school."
- AC5: When a valid school is selected, the school name is displayed next to the number.

---

### US-557-004 — Optional PDF E-mail Feature

**As a** School Payroll Administrator with a registered e-mail address,  
**I want** the option to receive the payroll listing as a PDF e-mail attachment,  
**So that** I can receive the report electronically without collecting a printed copy.

**Acceptance Criteria:**
- AC1: The "Additional Feature" field is shown and enterable only when my user profile has a registered e-mail address.
- AC2: If I do not have a registered e-mail address, the field is protected and I cannot enter a value.
- AC3: If I activate the feature, I must enter 'X'; any other non-blank character triggers "Please select by 'X' only."
- AC4: Leaving the field blank means no PDF e-mail; the standard print route is used.

---

### US-557-005 — Submit Print Job to Batch

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) to submit the print job to the batch queue,  
**So that** the payroll listing is generated without occupying my terminal.

**Acceptance Criteria:**
- AC1: After all validations pass, pressing Cmd 07 submits the appropriate batch job.
- AC2: If School/Store is blank, the system submits **STC541JQ** (all schools) to the job queue from option 8228.
- AC3: If a specific school is selected, the system submits **STC617JQ** (single school) with the school number to the job queue.
- AC4: MSGJOBQ is called after submission to display the job queue confirmation.
- AC5: The system returns to the calling menu after the message is acknowledged.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC557CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[Load Default School\nfrom SCHUALL1]
    C --> D[Check e-mail via SGM670\nSet indicator 18]
    D --> E[SCRN1 Teacher Payroll\nListing Printing screen]
    E -- F1 Cancel --> Z
    E -- F2 School Search --> F[SGM526 School Search]
    F --> E
    E -- F7 Accept --> G{Payroll YYYYMM\nValidation}
    G -- Error --> E
    G -- OK --> H{STCLPR HR Merge\nComplete?}
    H -- Not Complete --> E
    H -- Complete --> I{School/Store\nValidation}
    I -- Error --> E
    I -- OK: Blank School --> J[Submit STC541JQ\nAll Schools Batch]
    I -- OK: Specific School --> K[Submit STC617JQ\nSingle School Batch]
    J --> L[MSGJOBQ Confirmation]
    K --> L
    L --> Z
```
