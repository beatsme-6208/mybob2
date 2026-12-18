# User Stories — STC817 Class Relief Pay Req Approve Enquiry

**Program:** STC817  
**Menu S No:** 396  
**Module Title:** Class Relief Pay Req Approve Enquiry  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator or EDU approver**, I need to view all class relief payment requests that require special approval (where the relief teacher's rate exceeds the teacher-on-leave's rate, or where a fixed-pay/commission teacher combination applies), so that I can track outstanding approvals and drill down to review each case.

---

## User Stories

### US-817-001 — User Identity and Configuration

**As a** School Payroll Administrator,  
**I want** the system to identify my user account and load the approval window configuration at startup,  
**So that** only relevant relief records (within the configured backward and forward date window) are shown.

**Acceptance Criteria:**
- AC1: My internal user number is resolved from MENUPRF at startup.
- AC2: OPTIONS key 8310 is loaded to determine the backward window (number of days). If not found, the program exits immediately.
- AC3: The earliest eligible leave application date is calculated as today minus WBDAY days.
- AC4: The latest eligible relief date is calculated from SGMTRD for the current payroll month.

---

### US-817-002 — View Relief Records Requiring Approval

**As a** School Payroll Administrator,  
**I want** to see all class relief records that require special approval from EDU,  
**So that** I can monitor outstanding approval requests.

**Acceptance Criteria:**
- AC1: The subfile shows relief records (STCRELL4, status = 'C') that fall within the configured date window.
- AC2: Only records where relief is paid (SCRPAY = 'Y') are shown.
- AC3: Per-record school authority is checked via SGM527; records for unauthorised schools are not shown.
- AC4: Records requiring approval (indicator 14 = set) are shown — this applies when: relief teacher rate > teacher-on-leave rate, OR teacher-on-leave is fixed-pay and relief is commission-pay (June 2017 rule).
- AC5: Records already approved (approval timestamp newer than the STCCLP create timestamp) are excluded.
- AC6: Up to 12 records are displayed per page; roll keys are available.

---

### US-817-003 — Filter by School

**As a** School Payroll Administrator,  
**I want** to filter the relief list by a specific school or view all authorised schools,  
**So that** I can focus on a particular school's approval requests.

**Acceptance Criteria:**
- AC1: Blank school shows records for all schools the user is authorised for.
- AC2: Cmd 02 (F2) opens school search (TBL009).
- AC3: Changing the school value triggers an automatic reload of the subfile.

---

### US-817-004 — Drill Down to Relief Record Details

**As a** School Payroll Administrator,  
**I want** to select a record with 'I' to view the full class relief application details,  
**So that** I can review the case before or after approval.

**Acceptance Criteria:**
- AC1: Entering 'I' against a row calls STC732 with the user's internal number, application number (YCAPP#), and sequence number (YCASQ#).
- AC2: After returning from STC732, the selection field is cleared and the display continues.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC817\nNo CL controller] --> B[Resolve user MENUPRF\nLoad OPTIONS key 8310]
    B -- Not Found --> Z[Exit]
    B -- Found --> C[Calculate BCKDMY + WLYMD8\ndate windows]
    C --> D[SCRN1+SCRN2+SCRN3\nRelief approval enquiry]
    D -- F1 --> Z
    D -- F2 School Search --> E[TBL009]
    E --> D
    D -- Change 02 --> F[Reload subfile STCRELL4\nwith new school filter]
    F --> D
    D -- Select I --> G[STC732 Relief Detail]
    G --> D
```
