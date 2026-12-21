# Individual Student Cert Printing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Individual Student Cert Printing module
(menu S669: controller program SST741CL, interactive program SST741, screen
SST741FM) in plain business language. It is one of four module documents; the
others are the User Stories, the Entity Relationship Diagram and the Complete
Functional Specification.

The document answers one question for each rule: what does the system insist
on, allow, calculate or produce, in terms a business analyst, a school
administrator or a tester can check without reading the program.

Where the behaviour cannot be established from the available source, the text
says "Unable to determine from source code." rather than guessing.

---

## Metadata

| Field | Value |
|---|---|
| Module (S No) | S669 |
| Menu name | Individual Student Cert Printing |
| Controller program | SST741CL |
| Interactive program | SST741 |
| Display file (screen) | SST741FM |
| Class search helper | SST604 (Student Class Enquiry) |
| Certificate print program (types A and G) | SST709 -- source Not found |
| Certificate print program (type F) | SST848CL -- source Not found |
| Batch job submitted | None -- the certificate print program is called inside this job |
| Menu | Music School Administration |
| Source staged folder | 01_SOURCE_FILE\SST741CL_Individual_Student_Cert_Printing |
| Document standard | v2 Business View |
| Version | 2.0 |

---

## 1. What This Module Does

A student who finishes a class is entitled to a certificate. Before a
certificate can be produced, someone at the school must tell the system which
student, which class, which kind of certificate and for which completion month
this module registers that instruction.

The administrator:

1. opens the module from the Music School Administration menu;
2. types the student number and presses "Cmd 02" to have the system pick up the
   student's most recent class, its course unit and the class start date;
3. chooses the certificate type (A, G or F) and confirms the printed
   description that appears next to it;
4. types the printing year and month, and the course unit code being certified;
5. presses "Cmd 06" to print the certificate in the student's preferred name, or
   "Cmd 07" to print it in the student's NRIC (official) name.

The module then writes one certificate request (a header record plus one detail
line) into the certificate master and immediately starts the certificate
printing program for that request in the same job. The administrator can enter
the next student straight away: every accepted request is cleared off the
screen.

The module does not itself print anything and does not submit a batch job;
printing belongs to the certificate print program it calls.

---

## 2. Who Uses It and How They Get In

| Rule | Statement |
|---|---|
| BR-01 | Only a signed-in school user may open the module. The controller asks the school security program whether the signed-in user is allowed to use this function for the school user group, at the minimum user level the menu record carries for this program. |
| BR-02 | If the security check does not return "OK", the module stops immediately and the certificate screen is never shown. The user sees whatever message the security program displays; this module adds none of its own. |
| BR-03 | A user whose school user level is below the level required for this function therefore cannot reach the screen at all; there is no "read only" version of this module. |
| BR-04 | The signed-in user's internal school user number is passed into the module from the menu and is stored on the certificate request as "requested by". This is how the school can later see who raised a certificate printing request. |

The security check is done once, when the module starts. It is not repeated for
each certificate entered during the same session.

---

## 3. The Screen

### 3.1 Information shown

| Item on screen | What it is | Entered or filled in |
|---|---|---|
| System name / screen title | Taken from the menu control record | Fixed |
| System date, clock time | Today's date (with century) and the clock time when the module started | Fixed |
| Certificate Type | A, G or F | Entered by the user |
| Certificate Type description | The printed name of the certificate type | Filled in by the system from the certificate type table |
| Printing YYYYMM | The completion year and month being certified | Entered by the user |
| Course Unit Code | The short code of the course unit being certified | Entered by the user, or filled in by the class search |
| Course Unit number | The internal number of that course unit | Filled in by the system |
| Student Number | The student's number | Entered by the user |
| Student Name | The student's name as held on the student master | Filled in by the system |
| Class Number | The class being certified | Filled in by the class search |
| Course Unit of the class | The short code of the class's own course unit | Filled in by the system, shown in a highlighted colour |
| Student Start Date | The start date of that student's class | Filled in by the system |
| Error line | One red message line near the bottom of the screen | Set by the system |

### 3.2 Command keys

| Key label | Business name | Effect |
|---|---|---|
| Cmd 01 | Return | Leaves the module |
| Cmd 02 | Srch Student Class | Looks up the student's most recent class and fills in class number, course unit and start date |
| Cmd 06 | Accept Print in Prefered Name | Accepts the entry and asks for the certificate to be printed in the student's preferred name |
| Cmd 07 | Accept Print in NRIC Name | Accepts the entry and asks for the certificate to be printed in the student's NRIC (official) name |

Note on error wording: when a rule below says the cursor is "put back" on a field,
the screen shows that field in reverse image and places the cursor in it (the
display file uses a reverse-image and a cursor-placement attribute together). It
is a prompt to correct, not a read lock: the administrator can still move
elsewhere on the screen.

Cmd 06 is shown in pink and Cmd 07 in red on the screen: they are the two keys
that actually raise a printing request. Cmd 02 only fills the screen; pressing
Cmd 02 never prints anything.

---

## 4. Business Rules

### 4.1 Choosing the class

| Rule | Statement |
|---|---|
| BR-05 | The student number is required before the class search can run. If it is empty, the message "Student Number must not be blank !" is shown and the cursor is placed back on the student number field. |
| BR-06 | The class search always returns the student's most recent class only: the system clears any class number and start date already on the screen before the search, so a previously selected class cannot survive a new search. |
| BR-07 | If the student has a class, the system also reads and displays the student's name, the class's own course unit short code and the class start date, and returns to the top of the screen. Nothing is written to the certificate master by a search. |
| BR-08 | A class returned by the search must exist on the class master. If it does not, the message "Class number is not valid." is shown and the cursor is placed back on the student number and class number fields. |
| BR-09 | The class's course unit is looked up on the course unit master using the internal course unit number held on the class. The course unit short code found there is offered as the default value of the "Course Unit Code" field, and its internal number is displayed alongside it. |
| BR-10 | The class start date is displayed in day/month/year form. The internal storage format of dates in this module is year/month/day; only the displayed form changes. |
| BR-11 | If the student has no class at all, the search does not report that fact. The class number stays zero and the program continues into the normal accept-time checks, so the administrator sees a later message (typically about the course unit, the student/class combination or the blank start date) rather than "no class found". See gap G1. |

### 4.2 Certificate type

| Rule | Statement |
|---|---|
| BR-12 | The certificate type is mandatory. An empty type produces "Certificate Type not valid !" and puts the cursor back on the type field. |
| BR-13 | Only three certificate types are accepted on this screen: A, G and F. Any other letter produces "Certificate Type must be 'A','G' or 'F'." and puts the cursor back on the type field. |
| BR-14 | The printed description next to the type is taken from the school's certificate type table (table SGUCTY). If the letter is not held in that table the description is cleared and "Certificate Type not valid !" is shown, so a type cannot be used just because it is A, G or F -- it must also exist in the table. |
| BR-15 | The description is re-read from the table every time an entry is accepted, so a change to the certificate type table is picked up at once. |
| BR-16 | The type also decides which certificate printing program is started after the request is recorded: A and G go to one certificate printer, F goes to a different one. See BR-45 and BR-46. |

### 4.3 Printing year and month

| Rule | Statement |
|---|---|
| BR-17 | The printing year/month is mandatory: "Printing Year / Month must not be blank !". |
| BR-18 | It must be a real month. The system builds the first day of that month and asks the shared date validator whether that date exists; an impossible month produces "Year/Month must be in YYYYMM format.". |
| BR-19 | It must fall inside the school's configured valid financial/operating year range, which is held in the system options file and read by the shared year-range utility. An out-of-range year puts the cursor back on the year/month field and shows the utility's own message ("Year MUST be within .... and ...."). |
| BR-20 | The year/month must equal the month the student actually finished the class. The system compares it with the completion month held on the student's class record and, if they differ, shows "Student Class CompletionDate is different from Print YYYYMM!". This stops a certificate being raised for the wrong completion month. |

### 4.4 Course unit

| Rule | Statement |
|---|---|
| BR-21 | The course unit code is mandatory: "Course Unit must not be blank !". |
| BR-22 | The code entered must exist as a course unit short code in the course unit master; otherwise "Course Unit not exist, please check !" and the cursor is placed back on the course unit field. |
| BR-23 | The course unit must belong to the same certificate type as the one entered. If the course unit's own certificate type is different, "Course Unit Code not exist for Certificate Type !" is shown and the cursor is placed back on the course unit field. In other words, the certificate type drives which course units may be certified. |
| BR-24 | When the course unit passes these checks, its internal course unit number is remembered for the certificate detail line. |
| BR-25 | A course unit that exists on the course unit master but cannot be found a second time during the description check produces "Course Unit selected does not exist !" and the cursor is placed back on the student number field. This is a second, defensive lookup of the same course unit. |

### 4.5 Student and class

| Rule | Statement |
|---|---|
| BR-26 | If a student number is present it must exist on the student master (extended) file; otherwise "Student Record not exist, please check !" and the cursor is placed back on the student number field. |
| BR-27 | A class number may not be present without a student number: that combination produces "Student# and Class# must not be blank !" and puts the cursor back on both fields. |
| BR-28 | The student class start date must have been filled in, which in practice means the administrator must press Cmd 02 before accepting. A blank start date produces "Student Class Start Date must not be Blank !" and puts the cursor back on the type, year/month, student number and class number fields. |
| BR-29 | The student's class must exist on the student class (movement) record, keyed by student number, class number and class start date. If that record is found, its end date is used as the completion date for the certificate. |
| BR-30 | A class whose end date is still blank/zero has not finished, and no certificate may be raised for it: "Student Class has not completed, printing of cert not allow!". This rule was added on 02 Nov 2010 specifically to stop certificates being printed for classes still running. |
| BR-31 | The class named on the screen must exist on the class master at accept time as well as at search time; it is checked again. |
| BR-32 | The course unit of the class must be the same course unit the administrator entered. A mismatch produces "Student Class and Course Code is not correct, please check!" and puts the cursor back on the student number, class number and course unit fields. |

### 4.6 Note on the order of checking

The rules above are enforced strictly in the order written: blank certificate
type is reported before a blank printing month, which is reported before a
blank course unit, which is reported before a missing student, and so on. Only
one message is shown at a time, and the first failure stops the acceptance.

### 4.7 Deciding to print

| Rule | Statement |
|---|---|
| BR-33 | Validation alone never prints. If every check passes but neither Cmd 06 nor Cmd 07 was pressed, the program simply returns to the top of the screen with the entry still displayed. This lets the administrator (or a supervisor over their shoulder) see a fully valid entry without committing a certificate request. |
| BR-34 | Pressing Cmd 06 records the request as a certificate to be printed in the student's preferred name; the certificate detail line carries the marker "P". |
| BR-35 | Pressing Cmd 07 records the request as a certificate to be printed in the student's NRIC (official) name; the certificate detail line carries the marker "X". |
| BR-36 | One accepted acceptance creates exactly one certificate request. The screen then clears the certificate type, printing month, course unit, student, class, start date and name fields and returns to the top, ready for the next student. |

### 4.8 What the certificate request contains

| Rule | Statement |
|---|---|
| BR-37 | The first accepted entry of a session opens a new certificate request header. The new certificate number is one higher than the highest number already on the certificate header file, or 1 if the file is empty. |
| BR-38 | The header records: the printing year/month, the certificate type, the status "A" (active / raised), the date the request was made, the completion date of the student's class, the time the request was made, and the school user number of the person who raised it. |
| BR-39 | The detail line records: the store the class belongs to, the class number, the student number, the internal course unit number, the course unit short code, the teacher to be shown on the certificate, the number of student class records counted for this student and class, and the preferred-name marker ("P", "X"). |

### 4.9 Working out the teacher to print

| Rule | Statement |
|---|---|
| BR-40 | The teacher printed on the certificate is the teacher of the class subject that was running in the printing month. The system walks through the class's subject timetables and takes the first subject whose period covers the printing month -- from the subject start month up to but not including the subject end month. |
| BR-41 | A subject whose start date and end date are the same is ignored: it is treated as a non-teaching line. |
| BR-42 | A subject with no end date is treated as still running, so an open-ended subject covers the printing month. |
| BR-43 | If no subject timetable covers the printing month, the system falls back to the last scheduled subject of the class (the class subject file read in reverse date order) and uses that teacher. |
| BR-44 | If the class has no usable subject record at all, the teacher number on the certificate detail line is zero. The certificate still prints; how a zero teacher is presented on the certificate is decided by the certificate print program, which is Unable to determine from source code. |

### 4.10 Handing over to the print program

| Rule | Statement |
|---|---|
| BR-45 | Immediately after the certificate request is written, a certificate type A or G causes the certificate print program SST709 to be called with the new certificate number. |
| BR-46 | A certificate type F causes the certificate print program SST848CL to be called with the new certificate number instead. This split was introduced on 19 Sep 2009; an earlier call to SST708CL for the same purpose is commented out in the source. |
| BR-47 | The call is made inside the administrator's own job. This module submits no batch job, so the administrator waits while the certificate printing runs, and any problem with the printer or the print program appears in their session. |
| BR-48 | Nothing in this module checks whether the print program succeeded. Once the request record is written the module treats the job as done; re-printing, cancellation or correction of a certificate is not offered here. |

---

## 5. Order in which the rules are applied

| Step | Check | Message if it fails |
|---|---|---|
| 1 | Cmd 01 pressed | none -- module ends |
| 2 | Cmd 02 pressed: student number present | 02 |
| 3 | Cmd 02 pressed: returned class exists on the class master | 07 |
| 4 | Certificate type present | 08 |
| 5 | Certificate type is A, G or F | 17 |
| 6 | Certificate type exists in the certificate type table | 08 |
| 7 | Printing year/month present | 11 |
| 8 | Printing year/month is a real month | 04 |
| 9 | Printing year/month inside the configured year range | utility message |
| 10 | Course unit present | 09 |
| 11 | Course unit exists by short code | 01 |
| 12 | Course unit belongs to the certificate type | 10 |
| 13 | Course unit still resolvable at description time | 05 |
| 14 | Student number exists on the student master | 06 |
| 15 | Class number not present without a student number | 03 |
| 16 | Student class start date filled in | 15 |
| 17 | Student class record found and completed | 16 |
| 18 | Class course unit equals the entered course unit | 13 |
| 19 | Printing year/month equals the class completion month | 14 |
| 20 | Cmd 06 or Cmd 07 pressed | none -- screen simply redisplays |
| 21 | Write header, write detail, call the print program | -- |

---

## 6. Error and help messages

Messages are held inside the program as a message table. Code 18 is not an
error: it is the default help text shown against the certificate type field
when the module starts.

| Code | Text shown on screen | When |
|---|---|---|
| 01 | Course Unit not exist, please check ! | Course unit short code not on the course unit master |
| 02 | Student Number must not be blank ! | Cmd 02 pressed with no student number |
| 03 | Student# and Class# must not be blank ! | Class number present but student number blank |
| 04 | Year/Month must be in YYYYMM format. | Printing month is not a real date |
| 05 | Course Unit selected does not exist ! | Course unit fails the second (defensive) lookup |
| 06 | Student Record not exist, please check ! | Student number not on the student master |
| 07 | Class number is not valid. | Class returned by the search is not on the class master |
| 08 | Certificate Type not valid ! | Type blank, or not held in the certificate type table |
| 09 | Course Unit must not be blank ! | Course unit blank |
| 10 | Course Unit Code not exist for Certificate Type ! | Course unit belongs to another certificate type |
| 11 | Printing Year / Month must not be blank ! | Printing month blank |
| 12 | Student Class selected is not ended, please check ! | Defined in the message table but never used -- see gap G4 |
| 13 | Student Class and Course Code is not correct, please check! | Class course unit differs from the entered course unit |
| 14 | Student Class CompletionDate is different from Print YYYYMM! | Printing month differs from the class completion month |
| 15 | Student Class Start Date must not be Blank ! | Cmd 02 was not used, so no class start date |
| 16 | Student Class has not completed, printing of cert not allow! | Class end date is blank/zero |
| 17 | Certificate Type must be 'A','G' or 'F'. | Type is not A, G or F |
| 18 | 'A','G' or 'F' | Default hint text beside the certificate type field at start-up |

---

## 7. Business terms used

| Term | Meaning in this module |
|---|---|
| Certificate type | A, G or F. The kind of certificate to be issued; each course unit on the course unit master carries the certificate type it belongs to. |
| Printing year/month | The completion month being certified, written as YYYYMM. |
| Course unit code | The short, human-readable code of a course unit (for example a grade or syllabus code); the long internal number is not used for typing. |
| Student class | One student's enrolment in one class, identified by student number, class number and class start date. Its end date is the completion date. |
| Completion date | The end date held on the student's own class record -- the date that student stopped attending, not the class's scheduled end date. |
| Preferred name | The name a student prefers to be addressed by; held on the student master (extended) record. |
| NRIC name | The official identity-card name of the student. |
| Certificate request | The pair of records this module writes: one certificate header plus one certificate detail line, identified by a certificate number. |
| Teacher number | The teacher printed on the certificate, taken from the class subject timetable that covered the printing month. |
| School user number | The internal number of the signed-in school user, recorded on the certificate request. |

---

## 8. Data this module touches

| Business object | Read / write | Use |
|---|---|---|
| Menu control record | Read once at start-up | Screen titles, and the user level required for this function |
| Student class enquiry helper | Called | Finds the student's most recent class |
| Student master (extended) | Read | Student name for the screen and the preferred-name source |
| Class master | Read | Confirms the class exists; gives the class's course unit and store |
| Course unit master | Read | Confirms the course unit and its certificate type; gives the short code |
| Course unit master by short code | Read | Finds a course unit from the code the administrator typed |
| Student class (movement) record | Read | Proves the student was in the class, gives the completion date |
| Class subject timetable | Read | Finds the teacher for the printing month |
| Class subject timetable in date order (reversed) | Read | Fallback teacher |
| Store master | Read | Store validity check on the class's store number |
| Certificate header | Read for the last number, and written | One header per certificate request |
| Certificate detail | Written | One line per certificate |
| Certificate type table | Read (through the shared table utilities) | Certificate type description and validity |
| System options | Read (through the shared year-range utility) | Valid year range for the printing month |

No record is ever updated or deleted by this module: certificate requests are
only ever added.

---

## 9. Known gaps, anomalies and business risks

| Ref | Finding | Business consequence |
|---|---|---|
| G1 | A class search that finds no class for the student reports nothing; the program continues into the accept-time checks. | The administrator is told about a blank start date or a course unit problem instead of "this student has no class", which is confusing and invites repeated searching. |
| G2 | The certificate number is taken as "highest number on the file plus one" with no lock. | If two administrators press accept at the same moment they can be given the same certificate number, and one certificate request can be written against the other's number. |
| G3 | A store number is checked against the store master and, if the store is missing, the internal store value is set to zero -- but the store value actually written to the certificate detail line is taken from the class master, so the outcome of the check is not visible anywhere. | A certificate can be raised for a class whose store no longer exists; the detail line still carries the original store number. |
| G4 | Message 12 ("Student Class selected is not ended, please check !") exists in the message table but no rule ever raises it. | Its job was taken over by message 16 when the not-completed rule was added in November 2010; the text has simply been left behind. Reports or training material that quote message 12 are out of date. |
| G5 | The certificate type help feature that would browse the certificate type table (pressing "?" in the type field) is unreachable: the "must be A, G or F" test is applied first and rejects "?" before the browse can run. | The on-screen help for certificate types is dead; users must know the three letters or ask someone. |
| G6 | The printing-month year-range check is performed twice in a row with identical inputs and no change in between. | No wrong result, but it is a second call to a shared utility for nothing, and it obscures which check produced a message. |
| G7 | Printing happens in the administrator's own interactive job. | A slow or hung certificate print program blocks the administrator's session; there is no queue and no way to see the job separately. |
| G8 | The success of the certificate print program is never tested. | If printing fails, the certificate request still exists with status "A" and nothing tells the administrator. There is no re-print or cancel function in this module. |
| G9 | The source contains lines whose sequence-number area (columns 1-5) carries debug marks, and one line whose comment column carries the character "A"; one of the two paired "not Cmd 06 and not Cmd 07" lines carries no operation at all. | The staged text is not a clean compiler-ready listing. The business intent of the paired lines is clear from the 19 Sep 2009 change note, but the exact compile-time behaviour of that pair is Unable to determine from source code. |
| G10 | The print programs for both branches (SST709 for types A and G, SST848CL for type F) and the certificate master file definitions are not available. | What the certificate itself looks like, where it is spooled, how many copies are printed and whether the request status is ever updated afterwards is Unable to determine from source code. |

---

## 10. Rule traceability

The table below lets a reviewer confirm each rule against the staged source. It
is the only technical part of this document; everything above it is business
language.

| Rule | Source location (staged file, line) |
|---|---|
| BR-01 to BR-04 | SST741CL.CLP lines 12-27 (security call with program name SST741, user group SCH, minimum level 1, cancel code test), line 29 (call to SST741 with the user number) |
| BR-05 | SST741.RPG 110-115 |
| BR-06 | SST741.RPG 117-125 |
| BR-07 | SST741.RPG 127-155 |
| BR-08 | SST741.RPG 131-136 |
| BR-09 | SST741.RPG 138-143 |
| BR-10 | SST741.RPG 145-151 |
| BR-11 | SST741.RPG 127-157 (fall-through when the returned class number is zero) |
| BR-12 | SST741.RPG 161-165 |
| BR-13 | SST741.RPG 167-174 |
| BR-14, BR-15 | SST741.RPG 188-193, subroutine GETTYP 374-391 |
| BR-16 | SST741.RPG 340-350 |
| BR-17, BR-18 | SST741.RPG 197-225 |
| BR-19 | SST741.RPG 227-235 (and the redundant repeat at 241-249) |
| BR-20 | SST741.RPG 315-321 |
| BR-21, BR-22 | SST741.RPG 251-261 |
| BR-23, BR-24 | SST741.RPG 395-406 |
| BR-25 | SST741.RPG 407-412 |
| BR-26 | SST741.RPG 265-274 |
| BR-27 | SST741.RPG 276-282 |
| BR-28 | SST741.RPG 284-289 |
| BR-29, BR-30 | SST741.RPG 299-305 |
| BR-31, BR-32 | SST741.RPG 307-313 |
| BR-33 | SST741.RPG 334-336 |
| BR-34, BR-35 | SST741.RPG 501-502 |
| BR-36 | SST741.RPG 352-366 |
| BR-37, BR-38 | subroutine WRTREC, SST741.RPG 418-435 |
| BR-39 | SST741.RPG 492-503 |
| BR-45, BR-46 | SST741.RPG 340-350 |
| BR-40 to BR-44 | subroutine WRTREC, SST741.RPG 444-490, subroutine CONDTE 512-515 |
| BR-47, BR-48 | SST741.RPG 340-350 (direct CALL, no result test, no job submission anywhere in the module) |
| Message table | SST741.RPG 518-538 |

---

## 11. Change history of this module

Taken from the program header. It explains several of the rules above.

| Date | Author | Change | Rule affected |
|---|---|---|---|
| 22 Apr 2005 | TeeCH | Original program | Whole module |
| 25 Sep 2007 | -- | Retrieve by student number, class number and class start date | BR-06, BR-28, BR-29 |
| 26 Feb 2008 | -- | Recompile for a new field on the student master (extended) file | BR-26 |
| 09 Sep 2010 | -- | Completion date is now the student's actual end date, not the class's scheduled end date | BR-20 (an earlier line using the class's actual end date is still in the source, commented out) |
| 02 Nov 2010 | -- | Block printing when the class is not completed | BR-30, message 16 |
| 19 Sep 2009 (030919 / 090919 marks) | TAYLH | Allow printing by NRIC name or preferred name; add the name marker field to the certificate detail | BR-34, BR-35, BR-39, BR-40, BR-41 |

---

## 12. Version history of this document

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | First Business View v2 rewrite of module S669 from staged source |
