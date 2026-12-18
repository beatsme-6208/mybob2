# User Stories — STC828 Teacher Payroll Details By Teacher

**Program:** STC828  
**Menu S No:** 387  
**Module Title:** Teacher Payroll Details By Teacher  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to view and print the complete payroll details for a specific teacher for a given payroll month, so that I can verify the teacher's commission, adjustments, and franchise payments before or after disbursement.

---

## User Stories

### US-828-001 — Access Control

**As a** School Payroll Administrator,  
**I want** the system to enforce school-level authority before I can access the module,  
**So that** only authorised users can view teacher payroll details.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without displaying any screen.
- AC2: Per-school access is verified via SGM527 for the teacher's base school.

---

### US-828-002 — Enter Payroll Year/Month

**As a** School Payroll Administrator,  
**I want** to enter the payroll year/month for which I want to view details,  
**So that** I see the correct period's payroll information.

**Acceptance Criteria:**
- AC1: If Payroll Yr/Mth is blank, the system shows "Payroll Yr/Mth must not be blank." and returns to the screen.
- AC2: If the format is invalid, the system shows "Payroll Yr/Mth must be in YYYYMM format." and returns.
- AC3: If the month is in the future (> current Yr/Mth), the system shows "Payroll Yr/Mth > Current Yr/Mth." and returns.
- AC4: If the payroll processing date has not yet been reached (SGMTRD processing date > today), the system shows "Payroll Yr/Mth not process yet. Not allow to print." and returns.

---

### US-828-003 — Enter or Search Teacher Number

**As a** School Payroll Administrator,  
**I want** to enter or search for a teacher number,  
**So that** I can retrieve the specific teacher's payroll details.

**Acceptance Criteria:**
- AC1: If Teacher# is blank (zero), the system shows "Teacher# must not be blank." and returns.
- AC2: If Teacher# does not exist in the Teacher Master, the system shows "Teacher does not exist, please check." and returns.
- AC3: I can press Cmd 02 (F2) to open the teacher search (STC501) and select a teacher number.
- AC4: When a valid teacher is found, the teacher's name is displayed next to the teacher number.

---

### US-828-004 — Payment Existence Check

**As a** School Payroll Administrator,  
**I want** the system to confirm that payment records exist before generating the report,  
**So that** I am warned if the teacher has no payroll data for the selected month.

**Acceptance Criteria:**
- AC1: If commission, franchise commission, and adjustment amounts are all zero, the system shows "No payment rec for the payroll yr/month." and blocks report generation.
- AC2: The system scans both YMS records (STCLPRL3) and Franchise records (SFLPRDL7) to calculate totals.

---

### US-828-005 — Generate Teacher Payroll Detail Reports

**As a** School Payroll Administrator,  
**I want** the system to automatically call the relevant report programs for the teacher's payment types,  
**So that** I receive a complete view of all payroll components without having to navigate to each sub-report manually.

**Acceptance Criteria:**
- AC1: If the teacher has commission amounts, the commission detail reports (STC679JQ and STC680JQ) are generated.
- AC2: If the teacher has adjustment amounts, the adjustment type classifier (STC821) determines which adjustment reports to generate.
- AC3: Each non-zero adjustment type triggers its own report program (STC799CL, STC819CL, STC820CL, SXM689CL, STC903, STC890C2, SST223, SXM717) based on the type flags returned.
- AC4: If the teacher has Franchise payroll amounts, the Franchise detail report (SFC704CL) is generated.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC828CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Teacher Payroll\nDetails prompt screen]
    C -- F1 Cancel --> Z
    C -- F2 Teacher Search --> D[STC501 Teacher Search]
    D --> C
    C -- F7 Accept --> E{Payroll Yr/Mth\nValidation}
    E -- Error --> C
    E -- OK --> F{Teacher#\nValidation}
    F -- Error --> C
    F -- OK --> G[Accumulate YMS Amounts\nSTCLPRL3 scan]
    G --> H[Accumulate Franchise Amounts\nSFLPRDL7 scan]
    H --> I{Any payment\namounts found?}
    I -- None --> C
    I -- Found --> J{COMAMT > 0?}
    J -- Yes --> K[STC679JQ + STC680JQ\nCommission Reports]
    J --> L{ADJAMT > 0?}
    L -- Yes --> M[STC821 Classify Types\nCall type programs]
    L --> N{FRCAMT > 0?}
    N -- Yes --> O[SFC704CL\nFranchise Report]
    K --> L
    M --> N
    O --> Z
```
