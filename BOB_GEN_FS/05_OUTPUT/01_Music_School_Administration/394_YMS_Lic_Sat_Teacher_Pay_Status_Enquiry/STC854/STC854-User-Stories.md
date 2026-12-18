# User Stories — STC854 YMS/Lic/Sat Teacher Pay Status Enquiry

**Program:** STC854  
**Menu S No:** 394  
**Module Title:** YMS/Lic/Sat Teacher Pay Status Enquiry  
**Last Updated:** 2026-12-17

---

## Epic

As a **HRD Payroll Administrator**, I need to review the pending and approved teacher commission amounts for all Licensee and Satellite schools for a given payroll month before confirming the merge, so that I can verify payroll completeness and correctness.

---

## User Stories

### US-854-001 — Access and Identity

**As an** HRD Payroll Administrator,  
**I want** school-level authority checked and my user identity resolved at startup,  
**So that** only authorised users can view the payroll status.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority is enforced (using program name 'STC849').
- AC2: My internal user number is resolved from MENUPRF at startup.

---

### US-854-002 — View Payment Year/Month Payroll Status

**As an** HRD Payroll Administrator,  
**I want** to see the payroll status for all Licensee and Satellite schools for the current payment year/month,  
**So that** I can confirm the payroll amounts before initiating the merge.

**Acceptance Criteria:**
- AC1: If the Payment Yr/Mth (WYYMM) is not provided, the current system Yr/Mth is used.
- AC2: The subfile shows each Licensee/Satellite with its pending approval amount and approved amount.
- AC3: Rows with both amounts = 0 are not displayed.
- AC4: Roll keys are available to page through results.

---

### US-854-003 — Already Merged Warning

**As an** HRD Payroll Administrator,  
**I want** to be warned if the payroll for the selected month has already been merged,  
**So that** I do not proceed with a duplicate merge.

**Acceptance Criteria:**
- AC1: If STCLPR has a completed (status 'C') record for the Yr/Mth with type 'C'/'M' and item 'M', the system shows an error message.
- AC2: When already merged, Cmd 07 (Accept) is disabled; the user can only return.

---

### US-854-004 — Drill Down to Licensee/Satellite Details

**As an** HRD Payroll Administrator,  
**I want** to select a row with 'I' to view the details for a specific Licensee or Satellite school,  
**So that** I can inspect the individual payroll records.

**Acceptance Criteria:**
- AC1: Entering 'I' on a Licensee row (YFLLID ≠ 0) calls SFC801 with Yr/Mth and Licensee ID.
- AC2: Entering 'I' on a Satellite row (YFLLID = 0) calls STC852 with Yr/Mth and school number.

---

### US-854-005 — Accept or Cancel

**As an** HRD Payroll Administrator,  
**I want** to press Cmd 07 (Accept) to confirm that I have reviewed the payroll status and am ready to proceed,  
**Or** press Cmd 01 (Return) to cancel and abort the merge process.

**Acceptance Criteria:**
- AC1: Cmd 07 is only available when records are displayed and payroll is not already merged; sets WSTS = 'OK'.
- AC2: Cmd 01 sets WSTS = 'KA'; the calling CL aborts the merge process.

---

## Screen Flow

```mermaid
flowchart TD
    A[STC854CL: SGM580 Check] --> B[STC854 RPG startup\nMENUPRF + STCLPR merged check]
    B -- Already Merged --> C[SCRN1+SCRN2 Subfile\nCmd 07 disabled]
    B -- Not Merged --> D[Load subfile\nLicensee + Satellite amounts]
    D --> E[SCRN1+SCRN2 Subfile\nPayment Yr/Mth + data]
    C -- F1 Return --> Z[WSTS=KA Exit]
    E -- F1 Return --> Z
    E -- Select I Licensee --> F[SFC801 Details]
    E -- Select I Satellite --> G[STC852 Details]
    F --> E
    G --> E
    E -- F7 Accept --> H[WSTS=OK\nReturn to STC687CL]
```
