# Complete Functional Specification -- Upload IDEAL GIRO Batch From Bank

**Program:** SPM910 / SPM910CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Upload IDEAL GIRO Batch From Bank function uploads the bank GIRO IBG return file (received via IDEAL) from the IFS into the IBM i database, processes the data, and archives the source file. The function loops to allow multiple uploads per session.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM910CL] --> B[Display selection screen via SPM910]
    B --> C{User action}
    C -->|Cancel CANCOD=KA| Z[End]
    C -->|Confirm| D[Get source path from MENU16 option 8277]
    D --> E[Build filename: path plus date plus .TXT]
    E --> F[CPYFRMIMPF: copy IFS file to SIBGRT table]
    F --> G{Upload successful}
    G -->|No - CPF0001| H[Set error message and end]
    G -->|Yes| I[Call SPM909 to process SIBGRT data]
    I --> J[Get backup path from MENU16 option 8275]
    J --> K[CPY: backup file to archive path]
    K --> B
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM910CL | CLP | Entry point; IFS copy, processing, backup, loop |
| SPM910 | RPG | Selection screen for batch number, submission date, value date |
| MENU16 (8277) | RPG | Retrieves source IFS file path |
| MENU16 (8275) | RPG | Retrieves backup IFS path |
| CPYFRMIMPF | CL command | Copies IFS stream file to SIBGRT database table |
| SPM909 | RPG | Processes uploaded GIRO return data |
| SIBGRT | Physical file | Receives GIRO return file data |

---

## 4. Parameters and Variables

| Variable | Type | Description |
|---|---|---|
| BTCH# | Decimal 5,3 | GIRO batch number |
| SDATE | Decimal 8,0 | Submission date (used in filename) |
| VDATE | Decimal 8,0 | Value date |
| CANCOD | Character 2 | Cancel code (KA = exit) |
| XDOCM | Character 50 | Constructed source file path |
| DOCFR | Character 90 | Full source file path for backup |
| DOCTO | Character 90 | Full backup destination path |
| ERR | Character 60 | Error/status message |
| FLG | Character 1 | Success flag (Y/N) |

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. CPYFRMIMPF Parameters

| Parameter | Value |
|---|---|
| FROMSTMF | Constructed path: base + YYYYMMDD + .TXT |
| TOFILE | SIBGRT |
| RCDDLM | *CRLF |
| STRDLM | *NONE |
| RMVBLANK | *NONE |
| FLDDLM | *TAB |

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| CPF2817 | Monitored silently |
| CPF0001 | Error message set, loop exits |
| User cancels (CANCOD = KA) | Program ends immediately |
