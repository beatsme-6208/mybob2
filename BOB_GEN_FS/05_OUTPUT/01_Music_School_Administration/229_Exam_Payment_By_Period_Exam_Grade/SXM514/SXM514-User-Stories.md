# User Stories -- Exam Payment By Period/Exam Grade

**Program:** SXM514 (Controller: SXM514CL)
**Menu Entry:** S No 229 -- Exam Payment By Period/Exam Grade

---

## US-001 -- Generate Exam Payment Report By Period/Grade

**As a** school exam administrator,
**I want to** generate an exam payment report for a date range and exam number,
**So that** I can verify payments for a specific exam period and grade.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter SNO (school), FRDAT1/TODAT1 (date range), EXAMNO (exam number)
- Submitted to SXM515 immediately (no schedule option)
- Confirmed via MSGJOBQ
