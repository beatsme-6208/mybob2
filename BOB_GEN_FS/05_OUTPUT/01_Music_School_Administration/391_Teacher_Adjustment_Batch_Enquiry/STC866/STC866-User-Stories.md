# User Stories — STC866 Teacher Adjustment Batch Enquiry

**Program:** STC866  
**Menu S No:** 391  
**Module Title:** Teacher Adjustment Batch Enquiry  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to enquire on teacher adjustment batches (Class Relief, Adjustment, Examiner, Incentive types) with filtering by Yr/Mth, Status, and School, so that I can track the status of batches and drill down to their details.

---

## User Stories

### US-866-001 — Identify User and Pre-Load Defaults

**As a** School Payroll Administrator,  
**I want** the system to identify my school and pre-load relevant default values when I open the enquiry,  
**So that** I see the most relevant batch data without having to enter all filters manually.

**Acceptance Criteria:**
- AC1: My user identity is resolved from the system profile via MENUPRF.
- AC2: My default school is pre-loaded from SCHUALL1.
- AC3: The Adj Yr/Mth is pre-filled with the most recent payroll month found for my default school in STCPRHL1; if none found, it defaults to the current system Yr/Mth.
- AC4: Status defaults to blank (all statuses).

---

### US-866-002 — Filter by Adjustment Year/Month

**As a** School Payroll Administrator,  
**I want** to optionally filter the batch list by adjustment year/month,  
**So that** I only see batches for the period I am interested in.

**Acceptance Criteria:**
- AC1: Leaving Adj YYYYMM blank shows all months.
- AC2: Entering a Yr/Mth must be a valid calendar date; invalid format triggers "Year/Month must be in YYYYMM format." and returns to the screen.
- AC3: Changing the Yr/Mth and pressing Change (indicator 02) refreshes the subfile.

---

### US-866-003 — Filter by Batch Status

**As a** School Payroll Administrator,  
**I want** to optionally filter the batch list by batch status,  
**So that** I can focus on batches in a specific state (e.g., approved, pending).

**Acceptance Criteria:**
- AC1: Blank status shows batches of all statuses.
- AC2: Entering '?' in the Status field opens a status lookup (TBLF03 for STPSTS table).
- AC3: Entered status must be a valid code in the STPSTS reference table; invalid codes trigger "Adjustment status not valid, please check."

---

### US-866-004 — Filter by School

**As a** School Payroll Administrator,  
**I want** to optionally filter the batch list by school number,  
**So that** I can see batches for a specific school.

**Acceptance Criteria:**
- AC1: Blank school shows batches across all schools the user is authorised for.
- AC2: Entered school must exist in TBLSTR; non-existent numbers trigger "Invalid school code."
- AC3: User must be authorised for the entered school via SGM527; unauthorised schools trigger an access error.

---

### US-866-005 — View Batch List in Subfile

**As a** School Payroll Administrator,  
**I want** to see a paginated list of adjustment batches matching my filters,  
**So that** I can review batch numbers, amounts, statuses, and dates at a glance.

**Acceptance Criteria:**
- AC1: The subfile displays up to 13 records per page.
- AC2: Each row shows: batch number, school, school name, adjustment Yr/Mth, batch type (ClsRelf / Adjment / Examiner / Inctive), status, total amount, created/approved by, and create date.
- AC3: Roll keys are available to page through results.
- AC4: Only records for schools the user is authorised for are shown.

---

### US-866-006 — Drill Down to Batch Details

**As a** School Payroll Administrator,  
**I want** to select a batch with 'I' to view its details,  
**So that** I can review the individual adjustment records within that batch.

**Acceptance Criteria:**
- AC1: Entering 'I' against a batch record calls **STC739** with the batch number and my user internal number.
- AC2: After returning from STC739, the selection field is cleared and the subfile is refreshed.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC866\nNo CL controller] --> B[Resolve user MENUPRF\nLoad default school SCHUALL1]
    B --> C[Pre-fill Yr/Mth from STCPRHL1\nor current Yr/Mth]
    C --> D[SCRN1 Filter Header\n+ SCRN3 Footer\n+ SCRN2 Subfile]
    D -- F1 End --> Z[Exit]
    D -- Change 02 --> E{Validate filters\nAsts, PYYMM, WTRNUM}
    E -- Error --> D
    E -- OK --> F[NEWOPT: Reload subfile\nfrom top]
    F --> D
    D -- Roll Up 03 --> G[LDSFLE: Load next page\nfrom STCPRH]
    G --> D
    D -- Select I --> H[STC739 Batch Detail View]
    H --> D
```
