# User Stories — STC702 Teacher Payroll NonPayout By Classes

**Program:** STC702  
**Menu S No:** 395  
**Module Title:** Teacher Payroll NonPayout By Classes  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to view the classes for which a teacher has not yet been paid for the current payroll period, and select any missing classes for payroll processing, so that no classes are missed in the teacher's payroll.

---

## User Stories

### US-702-001 — Access Control

**As a** School Payroll Administrator,  
**I want** school-level authority enforced before the class list is displayed,  
**So that** only authorised users can view and update teacher payroll class records.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without displaying any screen.

---

### US-702-002 — Determine Payroll Year/Month

**As a** School Payroll Administrator,  
**I want** the system to automatically determine the correct payroll year/month based on the current date and the payroll processing date,  
**So that** I am always working with the correct payroll period.

**Acceptance Criteria:**
- AC1: If the payroll processing date (PDAY) is not configured in SGMTRD for the current month, a pop-up window (SCRN4) is shown directing me to contact Education Department; I can only exit.
- AC2: If today's date is on or after PDAY, the payroll Yr/Mth is set to the next month.
- AC3: If today's date is before PDAY, the payroll Yr/Mth is the current month.

---

### US-702-003 — Select Teacher and View Non-Paid Classes

**As a** School Payroll Administrator,  
**I want** to enter or search for a teacher number and see all their unpaid classes,  
**So that** I can identify which classes need to be added to the payroll.

**Acceptance Criteria:**
- AC1: Entering an invalid teacher number triggers "Please enter valid teacher number." and returns to the screen.
- AC2: I can press Cmd 02 (F2) to search for a teacher via STC501.
- AC3: The teacher name is displayed next to the teacher number.
- AC4: The subfile shows all active classes (from SGMCLJL2) for the teacher with class number, school, course name, start date, day, start/end time, and class size information.
- AC5: Classes that already have a payroll control record in STCCLP for the current payroll period are pre-selected with 'X'.
- AC6: Changing the teacher number refreshes the subfile.

---

### US-702-004 — Drill Down to Class Details

**As a** School Payroll Administrator,  
**I want** to select a class with 'L' or 'S' to view class details or student lists,  
**So that** I can verify the class information before adding it to payroll.

**Acceptance Criteria:**
- AC1: Entering 'L' against a class row calls SGM601 with the class number for class detail view.
- AC2: Entering 'S' against a class row calls SST605 with the class number for class student listing.

---

### US-702-005 — Add Classes to Payroll Processing

**As a** School Payroll Administrator,  
**I want** to select classes with 'X' and press Cmd 07 to record them in the payroll control file,  
**So that** those classes are included in the teacher's payroll for the current period.

**Acceptance Criteria:**
- AC1: Pressing Cmd 07 processes all 'X' selections.
- AC2: If a payroll control record already exists for the class (STCCLP by PYYMM+class+teacher), it is updated with the current timestamp and user.
- AC3: If no record exists, a new STCCLP record is written with the payroll period, class number, teacher number, school, course name, schedule details, and create timestamp.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC702CL\nMBRGET + ADDMBR WRKREG] --> B{SGM580 Check}
    B -- Fail --> Z[Exit + ZAPMBR]
    B -- Pass --> C[Get PDAY from SGMTRD]
    C -- Not Found --> D[SCRN4 Pop-up\nNo processing date]
    D -- F1 --> Z
    C -- Found --> E[Determine PYYMM\nDay vs PDAY]
    E --> F[SCRN1+SCRN2 Teacher\nPayroll NonPayout screen]
    F -- F1 Return --> Z
    F -- F2 Search --> G[STC501 Teacher Search]
    G --> F
    F -- Change 02 --> H[Reload subfile SGMCLJL2]
    H --> F
    F -- Select L --> I[SGM601 Class Detail]
    F -- Select S --> J[SST605 Class Students]
    I --> F
    J --> F
    F -- Select X + F7 --> K[Write/Update STCCLP\npayroll control records]
    K --> F
    Z -->|After| L[ZAPMBR WRKREG cleanup]
```
