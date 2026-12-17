# Complete Functional Specification -- Bank Address Detail Maintenance

**Program:** BNK528 / BNK528CL
**Module:** Finance / Banking
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Bank Address Detail Maintenance function enables authorised bank users to maintain bank address records. It uses a custom banking authorisation model (BNK500) rather than the standard school user check.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes BNK528CL with FLAG param] --> B[Retrieve user and job via RTVJOBA]
    B --> C[BNK500 bank user authorisation check]
    C --> D{CMD = 7}
    D -->|No| Z[End - access denied]
    D -->|Yes| E[Launch interactive maintenance via BNK528 with FLAG]
    E --> Z2[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| BNK528CL | CLP | Entry point; banking auth and maintenance launch |
| BNK500 | RPG | Custom bank user authorisation (CMD='7' = authorised) |
| BNK528 | RPG | Interactive bank address detail maintenance |

---

## 4. Parameters

| Variable | Description |
|---|---|
| FLAG | Caller context: A = AFD, E = Education |
| CMD | Set by BNK500; must be '7' for access |
| USR400 | User profile retrieved via RTVJOBA |
| LVL / SCHCD / RPTTYP | Supporting auth variables |

---

## 5. Authorisation

- Uses BNK500 (custom banking auth), not SGM580.
- Only CMD='7' from BNK500 allows access.
- Source file: BIBASSRC/FASRC (Finance source file).
