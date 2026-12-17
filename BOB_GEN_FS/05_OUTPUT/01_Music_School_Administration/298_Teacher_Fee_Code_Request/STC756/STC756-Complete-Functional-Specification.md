# Teacher Fee Code Request -- Complete Functional Specification

**Program:** STC756 / STC756CL  
**Menu Option:** Teacher Fee Code Request  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Fee Code Request is the first stage of the teacher fee code lifecycle. It allows authorised school administration staff to initiate fee code requests for teachers, which are subsequently confirmed (STC760) and maintained (STC535) through separate functions.

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC756CL) validates the user's authority through SGM580 before passing control to the RPG program STC756.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC756`

If authorisation fails, the program ends immediately.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) returned by SGM580 are passed to STC756 as the institution number context.

### 2.4 Main Program (STC756)

STC756 receives the institution number (INNBR) and displays the fee code request screen. The user may add new requests, amend or delete pending requests.

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC756CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC756 called with INNBR |
| 5 | Fee code request screen displayed |
| 6 | User adds or manages pending requests |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. Fee code requests are linked to a valid teacher master record (STC500).
4. A request created here must be confirmed through STC760 before it takes effect.
5. Requests that have been confirmed cannot be amended or deleted through this function.
6. All changes take effect immediately upon user confirmation.

---

## 6. Fee Code Lifecycle

| Stage | Program | Function |
|---|---|---|
| 1 | STC756 | Request raised (this function) |
| 2 | STC760 | Request confirmed |
| 3 | STC535 | Fee code maintained |

---

## 7. Dependencies

| Object | Type | Description |
|---|---|---|
| STC756CL | CLP | Wrapper -- handles authorisation and calls STC756 |
| STC756 | RPG | Main program -- screen I/O and file maintenance |
| SGM580 | RPG | Authorisation service |
| STC500 | RPG | Teacher master (parent record) |
| STC760 | RPG | Fee Code Confirmation (next stage) |

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| Attempt to amend confirmed request | Blocked; error displayed |

---

*Generated from source: BIBASSRC/SCSRC/STC756CL*
