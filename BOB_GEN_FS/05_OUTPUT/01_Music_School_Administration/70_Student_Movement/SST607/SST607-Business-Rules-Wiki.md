# Business Rules Wiki: Student Movement

**Module:** Student Movement
**Primary Program:** SST607 (interactive movement screen)
**CL Controller:** SST607CL
**Display File:** SST607FM
**Movement Engine:** SST608 (called after Cmd KG)
**Menu Option S No:** 70
**Key Modifications:**
- 30/04/2009 (TAYLH) — Add work file WRKCEF to handle outstanding/AP refundable on student quit
- 03/06/2009 (TAYLH) — Add WRKDBTL7 for school transfer deposit
- 30/06/2009 (TAYLH) — Add WRKPAYL1 for deposit-to-AP; zap WRKDBT/WRKDBTL7 at end
- 08/06/2011 (TAYLH) — Recompile due to new field in WRKDBT

---

## 1. Module Overview

The Student Movement module processes student class transfers, terminations, and other movement types. The CL authenticates the user via SGM580, prepares a large set of user-specific work file members, calls the interactive movement screen (SST607), and on confirmation (Cmd KG) calls the movement engine (SST608). After processing, the CL submits batch audit and enrolment jobs, optionally prints a confirmation slip, then loops back for another movement.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST607-001 | Access requires SCH group membership at minimum level 1, enforced by SGM580 | SST607CL source |
| BR-SST607-002 | CL passes PRGNM='SST607' to SGM580 | SST607CL source |

---

## 3. Work File Isolation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST607-003 | MBRGET generates a unique member name before each movement cycle | SST607CL source |
| BR-SST607-004 | Phase 1 work files (created before SST607 is called): WRKSST and WRKDBA | SST607CL source |
| BR-SST607-005 | WRKCEF (Course Exit Fee) and WRKCEFL1 (logical view) are created once using member MBR2, which persists across the movement loop | SST607CL source |
| BR-SST607-006 | Phase 2 work files (created after Cmd KG, before SST608): WRKMPY, WRKMPYL1, WRKPAY, WRKPAYL1, WRKSCH, WRKDBT, WRKDBTL7 | SST607CL source |
| BR-SST607-007 | On cancel from SST607 (KEY1 = 'KA'), all Phase 1 work files and WRKCEF are cleaned up via DLTOVR and ZAPMBR | SST607CL source |
| BR-SST607-008 | After SST608 returns, all Phase 2 work files are cleaned up and the CL loops to START for the next movement | SST607CL source |

---

## 4. Interactive Movement Screen (SST607)

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST607-009 | SST607 receives user number, store number, movement target, class flag, sequence number, confirmation flag, and key1 | SST607CL source |
| BR-SST607-010 | Cmd KA exits the movement without processing | SST607CL source |
| BR-SST607-011 | Cmd KG triggers the movement engine (SST608) | SST607CL source |

---

## 5. Movement Engine (SST608)

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST607-012 | SST608 receives user number, movement target, class flag, sequence number, and key2 | SST607CL source |
| BR-SST607-013 | If SST608 returns KEY2 = 'NK' (Not Okay), the CL jumps to ENDALL without further processing | SST607CL source |

---

## 6. Post-Movement Processing

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST607-014 | After successful movement, all file overrides are deleted (DLTOVR *ALL) | SST607CL source |
| BR-SST607-015 | The school audit batch job (SPM522JQ) is submitted using job queue from MENU16 option 9325 | SST607CL source |
| BR-SST607-016 | The enrolment extract batch job (SEN501JQ) is submitted using the same job queue | SST607CL source |
| BR-SST607-017 | If CONF = 'Y', SST744 is called (using WRKDBA with override) to print a movement confirmation slip | SST607CL source |
| BR-SST607-018 | WRKDBA override is deleted after SST744 print | SST607CL source |
| BR-SST607-019 | After cleanup, Phase 2 work file members are removed via ZAPMBR for WRKDBA, WRKMPYL1, WRKMPY, WRKPAYL1, WRKPAY, WRKDBTL7, WRKDBT | SST607CL source |
| BR-SST607-020 | After cleanup, the CL returns to START for the next movement (loop) | SST607CL source |
