# Student Movement Adjustment
## User Stories

**Module:** Student Movement Adjustment
**Primary Program:** SST638CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Processes adjustment of student movement records |

---

## User Stories

### US-001: Authenticate and Select a Student Movement Record
**As a** School Administrator, **I want to** log in securely and select a student movement record for adjustment, **so that** only authorised staff can process adjustments.
- AC: SGM580 must return 'OK' with SCH group, min level 1; program terminates if not.
- AC: The main screen (SST638) displays relevant movement records for selection.
- AC: Session-specific work file (WRKSST) is created before the interactive screen is shown.

### US-002: Process a Student Movement Adjustment
**As a** School Administrator, **I want to** adjust a student movement record, **so that** fees, attendance, and payment records are corrected for the adjusted movement.
- AC: Cmd 07 in SST638 triggers backend processing.
- AC: Payments made by credit card cannot be adjusted.
- AC: Adjustment is calculated on a lesson-by-lesson basis with date cutoff rules.
- AC: Backward movement is only permitted if system option 8258 allows it.
- AC: Backend processing is performed by SST995 (changed from *ST608 on 19/06/2021).

### US-003: Confirm Adjustment and Submit Background Job
**As a** School Administrator, **I want to** confirm the adjustment and have an audit trail generated in the background, **so that** the movement adjustment is fully reconciled and recorded.
- AC: After SST995 completes successfully, SPM522JQ is submitted to the job queue configured in MENU16 option 9325.
- AC: All session work files are cleared (ZAPMBR) after job submission.
- AC: The process returns to the selection screen (START) for the next transaction.
- AC: If SST995 returns failure (KEY2='NK'), the background job is not submitted and processing ends.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
