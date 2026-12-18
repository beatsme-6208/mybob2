# User Stories — STC676 View/Print Individual Teacher Payroll

**Program:** STC676  
**Menu S No:** 420  
**Module Title:** View/Print Individual Teacher Payroll  
**Last Updated:** 2026-12-18 (copied+adapted from S393 set per rule 10.1; spot-checked against staged STC676CL.CLP and STC676.RPG)

---

## Epic

As a **School Payroll Administrator**, I need to view or print the full payroll details for an individual teacher over a date range, including both YMS class commission and Licensee/Satellite payroll records, so that I can review and verify the teacher's payroll history.

---

## User Stories

### US-676-001 — Access Control and Authority Setup

**As a** School Payroll Administrator,  
**I want** school-level authority checked and my franchise access level determined at startup,  
**So that** I only see payroll records for schools and licensees I am authorised for.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without showing any screen.
- AC2: School program access level (SCHPAL) for STC677 is checked at startup to set the franchise view authority flag.
- AC3: MKTSLP is checked; if the user has type 'C', the franchise view authority flag is set.

---

### US-676-002 — Enter or Search Teacher Number

**As a** School Payroll Administrator,  
**I want** to enter or search for a teacher number,  
**So that** I retrieve the specific teacher's payroll history.

**Acceptance Criteria:**
- AC1: Blank Teacher# triggers "Teacher Number must not be blank!" and returns.
- AC2: Non-existent Teacher# triggers "Teacher Not exist, please check!" and returns.
- AC3: Cmd 03 (F3) opens teacher search (STC501).
- AC4: Teacher name is displayed when Teacher# is validated.

---

### US-676-003 — Enter Payroll Year/Month Date Range

**As a** School Payroll Administrator,  
**I want** to enter a From and To payroll year/month range,  
**So that** I see the teacher's complete payroll history for that period.

**Acceptance Criteria:**
- AC1: Blank From YYYYMM triggers "Payroll YYYYMM From must not be blank!" and returns.
- AC2: Invalid From format triggers "From YYYYMM must be in YYYYMM format." and returns.
- AC3: Blank To YYYYMM triggers "Payroll YYYYMM To must not be blank!" and returns.
- AC4: Invalid To format triggers "To YYYYMM must be in YYYYMM format." and returns.
- AC5: To YYYYMM earlier than From YYYYMM triggers "Payroll YYYYMM To must not be earlier than YYYYMM From!" and returns.

---

### US-676-004 — Authority Check on Payroll Records

**As a** School Payroll Administrator,  
**I want** the system to verify I have authority to view the teacher's payroll data before showing it,  
**So that** I cannot access records for schools or licensees I am not permitted to see.

**Acceptance Criteria:**
- AC1: STCLPRL3 is scanned for YMS class commission records within the date range; per record SGM527 is called to verify school authority.
- AC2: If no YMS records are found, SFLPRDL7 is scanned for Licensee/Satellite payroll records (status 'P') within the range.
- AC3: For SFLPRDL7 records, the user's franchise access is checked via SFRUAL if broad authority is not set.
- AC4: If neither type of record is found → "There is no payroll rec for this teacher."
- AC5: If records exist but user has no authority → "You are not authorised to view this teacher payroll."

---

### US-676-005 — View Teacher Payroll Details

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) and see the teacher's payroll details,  
**So that** I can review and optionally print the full payroll breakdown.

**Acceptance Criteria:**
- AC1: After all validations pass, pressing Cmd 07 calls STC677 with Teacher#, From YYYYMM, and To YYYYMM.
- AC2: After returning from STC677, the prompt screen is redisplayed for further queries.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC676CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[Determine Franchise Access\nSCHPAL + MKTSLP]
    C --> D[SCRN1 Teacher Payroll\nEnquiry prompt]
    D -- F1 Cancel --> Z
    D -- F3 Search --> E[STC501 Teacher Search]
    E --> D
    D -- F7 Accept --> F{Teacher# Valid?\nFRYM/TOYM Valid?}
    F -- Error --> D
    F -- OK --> G[Scan STCLPRL3\nYMS records + SGM527]
    G -- Found+Authorised --> I[Call STC677\nPayroll Detail View]
    G -- Not Found --> H[Scan SFLPRDL7\nLicensee records]
    H -- Not Found --> D
    H -- Found+Authorised --> I
    H -- Not Authorised --> D
    G -- Not Authorised --> D
    I --> D
```
