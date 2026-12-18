# User Stories — STC574 Teacher Payroll Enquiry

**Program:** STC574  
**Menu S No:** 392  
**Module Title:** Teacher Payroll Enquiry  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to enquire on a specific teacher's payroll commission and adjustment records for a date range, so that I can verify payment details before or after disbursement.

---

## User Stories

### US-574-001 — Access Control

**As a** School Payroll Administrator,  
**I want** school-level authority enforced before the enquiry screen is shown,  
**So that** only authorised staff can view teacher payroll data.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without showing any screen.

---

### US-574-002 — Enter or Search Teacher Number

**As a** School Payroll Administrator,  
**I want** to enter or search for a teacher number,  
**So that** I can retrieve the specific teacher's payroll history.

**Acceptance Criteria:**
- AC1: If Teacher# is blank, the system shows "Teacher Number must not be blank." and returns.
- AC2: If Teacher# does not exist in STCMST, the system shows "Teacher Not exist, please check." and returns.
- AC3: I can press Cmd 03 (F3) to open the teacher search (STC501) and select a teacher.
- AC4: When a valid teacher is found, the teacher name is displayed next to the teacher number field.
- AC5: If a Teacher# is passed in as a parameter from the calling menu, the teacher name is pre-loaded at startup.

---

### US-574-003 — Enter Payroll Year/Month Date Range

**As a** School Payroll Administrator,  
**I want** to enter a From and To payroll year/month range,  
**So that** I see all payroll records for the teacher within that period.

**Acceptance Criteria:**
- AC1: From Payroll YYYYMM must not be blank; blank triggers "From Payroll YYYYMM must not be blank."
- AC2: From Payroll YYYYMM must be a valid calendar month; invalid format triggers "From Payroll YYYYMM must be in YYYYMM format."
- AC3: To Payroll YYYYMM must not be blank; blank triggers "To Payroll YYYYMM must not be blank."
- AC4: To Payroll YYYYMM must be a valid calendar month; invalid format triggers "To Payroll YYYYMM must be in YYYYMM format."
- AC5: To Payroll YYYYMM must not be earlier than From YYYYMM; violation triggers "To Payroll YYYYMM must not be earlier than From YYYYMM."

---

### US-574-004 — Authority Check on Payroll Records

**As a** School Payroll Administrator,  
**I want** the system to verify I am authorised to view the teacher's payroll records,  
**So that** I cannot access data for schools I am not permitted to see.

**Acceptance Criteria:**
- AC1: The system scans payroll records (STCLPRL3) for the teacher within the date range.
- AC2: If no payroll records are found, the system shows "There is no payroll rec for this teacher." and blocks the view.
- AC3: Per record, the user's authority for the record's school is verified via SGM527.
- AC4: If the user is not authorised for any of the teacher's school records, the system shows "You are not authorised to view this teacher payroll." and blocks the view.

---

### US-574-005 — View Payroll Details

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) and have the payroll details displayed on screen,  
**So that** I can review the teacher's commission and adjustment breakdown.

**Acceptance Criteria:**
- AC1: After all validations pass, pressing Cmd 07 calls STC575 with Teacher#, From YYYYMM, and To YYYYMM.
- AC2: After returning from STC575, the system returns to the enquiry screen for further queries.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC574CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Teacher Payroll\nComm/Adj Enquiry]
    C -- F1 Cancel --> Z
    C -- F3 Search Teacher --> D[STC501 Teacher Search]
    D --> C
    C -- F7 Accept --> E{Teacher# Validation}
    E -- Error --> C
    E -- OK --> F{FRYM / TOYM\nRange Validation}
    F -- Error --> C
    F -- OK --> G[Scan STCLPRL3\nDate range + authority]
    G -- No Records --> C
    G -- Not Authorised --> C
    G -- OK --> H[Call STC575\nPayroll Detail View]
    H --> C
```
