# Business Rules Wiki -- Upload IDEAL GIRO Batch From Bank

**Program:** SPM910 / SPM910CL
**Module:** School Payment Management
**Menu Title:** Upload IDEAL GIRO Batch From Bank
**Written:** 09 Mar 2006

---

## Overview

This function uploads the GIRO IBG (Inter-Bank GIRO) return file received from the bank via the IDEAL system into the IBM i database. The user enters a batch number, submission date, and value date. The CLP copies the file from the IFS staging path into the SIBGRT database table, then processes it. After each successful upload, the original file is backed up. The process loops to allow multiple uploads in one session. No user authorisation check is performed.

---

## Business Rules

### BR-01: No Access Restriction
- This function does not perform a user authorisation check.
- Access is controlled by menu-level authority only.

### BR-02: File Upload from IFS
- The GIRO return file is located in a path retrieved from MENU16 option 8277.
- The file name is constructed by appending the submission date (YYYYMMDD) and the extension .TXT to the base path.
- The CLP copies the file from the IFS into the SIBGRT database table using CPYFRMIMPF with:
  - Record delimiter: CRLF
  - String delimiter: none
  - Blank removal: none
  - Field delimiter: TAB

### BR-03: Error Handling on Upload
- If the CPYFRMIMPF fails (message CPF0001), an error message is set ('Upload GIRO IBG Return File Not Found/Unsuccessful') and the loop exits.
- If the file is not found (CPF2817), the monitor message is set and processing continues.

### BR-04: Post-Upload Processing
- After a successful upload, program SPM909 is called to process the SIBGRT data.
- A success message is set ('Upload GIRO IBG Return File Successful').

### BR-05: Backup After Upload
- After processing, the uploaded file is copied from the source path to a backup path.
- The backup path base is retrieved from MENU16 option 8275.
- The backup file uses the same date-stamped filename.

### BR-06: Loop Behaviour
- After each successful upload and backup, the program returns to the selection screen (SCREEN1) to allow another file to be uploaded.
- The loop continues until the user cancels (CANCOD = 'KA').

### BR-07: MENU16 Option Codes Used
| Option | Purpose |
|---|---|
| 8277 | Source IFS path for GIRO return file |
| 8275 | Backup IFS path for processed files |

---

## Dependencies

| Component | Role |
|---|---|
| SPM910 | Selection screen for batch number and dates |
| MENU16 (option 8277) | Retrieves source IFS path |
| MENU16 (option 8275) | Retrieves backup IFS path |
| CPYFRMIMPF | Copies IFS file to SIBGRT database table |
| SPM909 | Processes the uploaded GIRO return data |
| SIBGRT | Database table receiving the GIRO return file data |
