# User Stories -- Exam Payment By School/Period/Grade

**Program:** SXM683 (Controller: SXM683CL)
**Menu Entry:** S No 228 -- Exam Payment By Sch/Period/Grade

---

## US-001 -- Generate Exam Payment Report By School/Period/Grade

**As a** school exam administrator,
**I want to** generate an exam payment listing by school, exam period, and grade,
**So that** I can verify exam fee collections by school and grade level.

**Acceptance Criteria:**
- Accessible from menu without authentication
- Enter REP1/REP2 (type), REPFR/REPTO (date range), EXMYM (exam year-month)
- Multi-school via MTRNUM; multi-exam-code via MEXMCD (added Jun 2016)
- Submitted to SXM684JQ; confirmed via MSGJOBQ
- Both WRKDLC and WRKDPT managed; cleaned up on exit
