# SPM173 User Stories
## Download School Cash Refund Detail

**Program:** SPM173CL / SPM173  
**Module S No:** S166  

---

## Epic: Cash Refund Data Export

### US-001: Download Cash Refund Detail to File
**As a** school manager,  
**I want to** export school cash refund records to a downloadable file,  
**So that** I can perform reconciliation or analysis in a spreadsheet.

**Acceptance Criteria:**
- School and date range parameters restrict the extract
- Output file is created in IFS or spool
- All cash refund fields included in the export

---

### US-002: Exit Without Downloading
**As a** school manager, **I want to** exit without generating the extract.

**Acceptance Criteria:** F3 or F12 exits without creating output.

---

## Source Download Status

None. All source files already staged locally.
