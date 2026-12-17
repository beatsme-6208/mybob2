# Business Rules Wiki: Student Registration

**Module:** Student Registration
**Primary Program:** SST600CL (CL orchestrator); SST601 (class search screen); SST602 (registration screen)
**Display Files:** SST601FM, SST602FM
**Menu Option S No:** 69

---

## 1. Module Overview

The Student Registration module orchestrates the two-step class registration process: the user first searches for and selects a class (SST601), then completes registration (SST602). After successful registration, the CL optionally prints a confirmation slip (SST738CL), a registration card (SST739CL), and handles referral tracking (SST513). An enrolment data extract job (SEN501JQ) is submitted on every successful registration.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST600-001 | Access requires SCH group membership at minimum level 1, enforced by SGM580 | SST600CL source |
| BR-SST600-002 | CL passes PRGNM='SST601' to SGM580 | SST600CL source |

---

## 3. Work File Isolation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST600-003 | MBRGET generates a unique member name before each registration cycle | SST600CL source |
| BR-SST600-004 | ADDMBR adds the generated member to WRKSST; OVRDBF overrides WRKSST to use it | SST600CL source |
| BR-SST600-005 | On cancel from SST601 (KEY1 = 'KA'), DLTOVR and ZAPMBR clean up WRKSST | SST600CL source |
| BR-SST600-006 | On cancel from SST602 (KEY2 = 'KA'), WRKSST is cleaned up and the CL returns to SCREEN1 (class search) | SST600CL source |

---

## 4. Class Search (SST601)

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST600-007 | SST601 receives class number, year/month, group unit number, and day as parameters | SST600CL source |
| BR-SST600-008 | These values are passed to SST602 after successful class selection | SST600CL source |

---

## 5. Class Registration (SST602)

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST600-009 | SST602 receives class number, user number, store number, student number, start date, confirmation flag, card flag, and referral flag | SST600CL source |
| BR-SST600-010 | The confirmation flag (CONF) controls whether a confirmation slip is printed | SST600CL source |
| BR-SST600-011 | The card flag (CARD) controls whether a registration card is printed | SST600CL source |
| BR-SST600-012 | The referral flag (RFRFLG) controls whether referral tracking is triggered | SST600CL source |

---

## 6. Post-Registration Processing

| Rule ID | Rule | Source |
|---|---|---|
| BR-SST600-013 | After successful registration, an enrolment data extract batch job (SEN501JQ) is submitted using job queue retrieved from MENU16 option 9325 | SST600CL source |
| BR-SST600-014 | If CONF = 'Y', SST738CL is called with student number, class number, and start date to print a confirmation slip | SST600CL source |
| BR-SST600-015 | If CARD = 'Y', SST739CL is called with the same parameters to print a registration card | SST600CL source |
| BR-SST600-016 | If RFRFLG = 'Y', SST513 is called with user number, student number, class number, and start date for referral tracking | SST600CL source |
| BR-SST600-017 | After post-registration processing, the CL loops back to SCREEN1 (class search) for the next registration | SST600CL source |
