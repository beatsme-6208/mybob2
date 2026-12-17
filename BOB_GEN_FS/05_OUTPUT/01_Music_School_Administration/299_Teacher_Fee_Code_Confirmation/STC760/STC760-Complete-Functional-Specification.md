# Teacher Fee Code Confirmation -- Complete Functional Specification

**Program:** STC760 / STC760CL  
**Menu Option:** Teacher Fee Code Confirmation  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Fee Code Confirmation is the second stage of the teacher fee code lifecycle. It allows authorised school administration staff to approve pending fee code requests raised through STC756, advancing them to the maintenance stage (STC535).

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC760CL) validates the user's authority through SGM580 before passing control to the RPG program STC760.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC760`

If authorisation fails, the program ends immediately.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) returned by SGM580 are passed to STC760 as the institution number context.

### 2.4 Main Program (STC760)

STC760 receives the institution number (INNBR) and displays pending fee code requests for confirmation. The user confirms selected requests, changing their status to confirmed.

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC760CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC760 called with INNBR |
| 5 | Pending fee code requests displayed |
| 6 | User confirms selected requests |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. Only pending requests (created via STC756) may be confirmed through this function.
4. Confirmation changes the request status from pending to confirmed.
5. Confirmed requests are then available for maintenance through STC535.
6. All status changes take effect immediately upon user confirmation.

---

## 6. Fee Code Lifecycle

| Stage | Program | Function |
|---|---|---|
| 1 | STC756 | Request raised |
| 2 | STC760 | Request confirmed (this function) |
| 3 | STC535 | Fee code maintained |

---

## 7. Dependencies

| Object | Type | Description |
|---|---|---|
| STC760CL | CLP | Wrapper -- handles authorisation and calls STC760 |
| STC760 | RPG | Main program -- screen I/O and confirmation logic |
| SGM580 | RPG | Authorisation service |
| STC756 | RPG | Fee Code Request (previous stage) |
| STC535 | RPG | Fee Code Maintenance (next stage) |

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| No pending requests | Screen displays empty list; no action possible |

---

*Generated from source: BIBASSRC/SCSRC/STC760CL*
