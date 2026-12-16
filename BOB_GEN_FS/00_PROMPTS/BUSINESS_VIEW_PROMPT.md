# Business View Document Generation Prompt

> **Purpose:** Standard prompt for generating business-facing documentation for IBM i modules.
> **Applies to:** User Stories (v2) and Business Rules Wiki (v2) documents.
> **Created:** December 2026 -- Session 14 (SGM537 baseline)
> **Project:** Yamaha Music (Asia) AS/400 Reverse Engineering

---

## Prompt

Generate business-view documentation for IBM i module [MODULE_NAME] ([CL_PROGRAM]).
Source library: BIBASSRC. Menu reference: Menu and Programs - 14122026 SCH.xlsx.

---

## Naming Convention

- Use the **menu name** (from the calling menu e.g. YMACA1) as the module name throughout all documents.
- In User Interface sections, add a remark: `(green-screen title: '[DDS screen title]')`
- Do NOT use RPG field names, indicator names (`*INxx`), opcodes, or source line numbers in any business-view document.

---

## Documents to Generate

For each module, produce all three:

| # | File | Description |
|---|---|---|
| 1 | `[MODULE]_User_Stories_v2.docx` | User Stories (Business View) |
| 2 | `[MODULE]-Business-Rules-Wiki-v2.md` | Business Rules Wiki (Markdown) |
| 3 | `[MODULE]_Business_Rules_Wiki_v2.docx` | Business Rules Wiki (DOCX) |

---

## User Stories Document Structure

- **Cover page:** module menu name, "User Stories (Business View)", Yamaha Music (Asia), version, date
- **Metadata table:** Module, Menu, Business Area, Primary Users, Document Version, Generated
- **Story Map Overview:** epic summary table (Epic | Stories | Theme)
- **"How to Access This Module" section:**
  - One paragraph naming the calling menu (e.g. YMACA1) and the menu option number
  - Small table: Menu | Option | Called Program (source: Menu and Programs - 14122026 SCH.xlsx)
- **4-6 Epics** grouping related stories:
  - Epic 1: Access and Security
  - Epic 2: Finding and Browsing Records
  - Epic 3: Maintaining [entity] Data
  - Epic 4: Reporting
- **Each story contains:**
  - Story ID and business title (H2 heading)
  - As a [role] / I want to / so that (plain English, 3 lines)
  - Priority: P0/P1/P2 | Confidence: High/Medium
  - Acceptance Criteria (bullet list, Given/Then format, plain English only)
  - Business Rules Covered (brief reference, e.g. BR-001, BR-002)
  - Notes for Business Owners (dependencies, risks, caveats) if applicable
  - User Interface: screen name using menu name + `(green-screen title: '...')` remark,
    mode (Key Entry / Detail / Print Prompt), fields visible, action keys available
- **Known Gaps and Business Risks table:** Area of Risk | What Business Needs to Know | Affected Story
- **Considerations for Modernisation:** numbered bullet list

---

## Business Rules Wiki Document Structure

Apply to both the `.md` and `.docx` versions.

| Section | Title | Content |
|---|---|---|
| 1 | System Overview | Purpose paragraph + programs table (Program, Type, Purpose) |
| 2 | How to Access | Paragraph + Menu, Option, Called Program table (source Excel) |
| 3 | User Stories | Summary table (Story, Title, Priority, Business Rules) |
| 4 | Business Rules | One H2 per rule -- plain English description + Pass/Fail business impact |
| 5 | Process Flow | Numbered bullet walkthrough (no Mermaid in business-view DOCX) |
| 6 | Validation Rules | Table: Rule, Field or Condition, What Happens if it Fails |
| 7 | Security and Authorization | Table: Action, Required Access, Notes + risk note |
| 8 | Data Entities | Table: Field, Description, Rule (business names -- no RPG field names) |
| 9 | Error Messages | Table: Message (verbatim from source), When Shown |
| 10 | External Interfaces | Table: Program or File, Purpose, Availability |
| 11 | Known Gaps and Business Risks | Table: Area, What Business Needs to Know, Affected Story |
| 12 | Considerations for Modernisation | Numbered bullet list |

---

## Language Rules

Apply to ALL sections in ALL documents:

- No RPG field names (e.g. SGBNUM, SGBBSD) -- use business names ("Course Base Number", "Description")
- No indicator references (`*IN40`, `*IN60`, `*IN99`)
- No opcode references (`CHAIN`, `DELET`, `UPDATR`, `EXCPT`)
- No source line numbers (e.g. "lines 390-399")
- No technical program internals (`CANCOD`, `TAG02`, `EXCPT ADDREC`)
- Error messages: quote verbatim from source but describe the trigger in business terms
- Screen names: use menu name + mode label; always add green-screen title remark in UI sections
- Passwords or plain-text security risks: always flag explicitly in Known Gaps

---

## Priority Scale

| Code | Label | Applies to |
|---|---|---|
| P0 | Must Have | Core CRUD operations, security check, save/cancel |
| P1 | Should Have | Navigation, search, delete |
| P2 | Nice to Have | Reporting, printing |

---

## Validation Checklist

Before marking any document complete:

- [ ] `office_read mode:validate` on every DOCX -- confirm **OpenXML PASSED**
- [ ] `office_read mode:outline` -- confirm all sections and tables are present
- [ ] No RPG technical terms visible in any paragraph (spot-check with `office_read mode:text`)
- [ ] Screen names use menu name + green-screen title remark
- [ ] "How to Access" section present with YMACA1 (or equivalent) table
- [ ] Known Gaps table covers: delete risk, dependency checks, missing utilities, date utilities, password storage

---

## Reference Example

The SGM537 (Course Base Maintenance) documents are the baseline for this standard:

| File | Location |
|---|---|
| `SGM537_User_Stories_v2.docx` | `05_OUTPUT\01_Music_School_Administration\03_Course_Base_Administration\` |
| `SGM537-Business-Rules-Wiki-v2.md` | `05_OUTPUT\01_Music_School_Administration\03_Course_Base_Administration\` |
| `SGM537_Business_Rules_Wiki_v2.docx` | `05_OUTPUT\01_Music_School_Administration\03_Course_Base_Administration\` |

---

*End of BUSINESS_VIEW_PROMPT.md*
*Source session: Session 14 -- December 2026*
