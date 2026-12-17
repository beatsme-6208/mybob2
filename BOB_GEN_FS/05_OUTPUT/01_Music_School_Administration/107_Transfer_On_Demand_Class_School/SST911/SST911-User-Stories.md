# SST911 — Transfer On Demand Class To Other School
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with school-level authority who manages On Demand class transfers |

---

### US-001: Transfer an On Demand Class Registration to a Different School

**As a** School Administrator,
**I want to** initiate the transfer of a student's On Demand class to another school,
**So that** the student can continue their course at a more convenient location.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with school authority at minimum level 1
- Multiple work files are allocated before the SST911 screen is displayed
- The SST911 screen shows the class details and allows entry of the target school
- The user can review STU#, CLASS#, CARD, and STRDT before confirming

---

### US-002: Confirm the Transfer and Submit for Batch Processing

**As a** School Administrator,
**I want to** confirm the class transfer,
**So that** the system processes the school transfer and updates the student's records.

**Acceptance Criteria:**
- Pressing KG on the SST911 screen confirms the transfer
- A batch job is submitted to MENU16 option 9325 for transfer processing
- Work files are cleaned up after submission
- The user receives confirmation

---

### US-003: Cancel the Transfer Without Changes

**As a** School Administrator,
**I want to** exit the transfer screen without committing changes,
**So that** no unintended class transfers occur.

**Acceptance Criteria:**
- Pressing KA on the SST911 screen cancels the operation
- Work files are cleaned up via ZAPMBR
- No batch job is submitted
- No transfer records are written
- The user is returned to the calling menu
