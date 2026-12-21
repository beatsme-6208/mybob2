# Individual Student Cert Printing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Individual
Student Cert Printing module (menu S669: controller program SST741CL,
interactive program SST741) from the point of view of the people who use it.
The stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners and testers can review them without
knowing anything about the underlying system.

Each story uses the standard form: As a [role] I want to [do something] so that
[I gain a business outcome]. Acceptance criteria state what must be true for the
story to be considered complete, and reference the rule numbers used in the
Business Rules Wiki for this module.

---

## Metadata

| Field | Value |
|---|---|
| Module | Individual Student Cert Printing (S669) |
| Primary program | SST741 |
| Controller | SST741CL |
| Screen | SST741FM |
| Class search helper | SST604 (Student Class Enquiry) |
| Certificate print programs | SST709 (types A and G), SST848CL (type F) -- both Not found |
| Batch job | None: printing is started inside the administrator's own session |
| Menu | Music School Administration |
| Document standard | v2 Business View |
| Version | 2.0 |

---

## Roles used in these stories

| Role | Who that is in practice |
|---|---|
| School Administrator | Front-office or academic staff who raise certificate printing requests for students who have finished a class |
| Supervisor / Centre Manager | Reviews what will be printed before it is committed, and holds the higher user level needed by the function |
| Music School Administration menu owner | The security setup that decides which user levels may use the function |
| Student | The person the certificate is about; does not use the module |
| Auditor / back office | Uses the certificate request records later to see what was printed, when and by whom |

---

## Theme A -- Getting to the screen

### US-01 Open the certificate printing function as an authorised user

As a School Administrator I want to open Individual Student Cert Printing from
the Music School Administration menu so that I can register a certificate for a
student who has finished a class.

Acceptance criteria:

- Given I am signed in with a user level that the menu requires for this
  function, when I select the menu option, then the certificate screen is shown
  with today's date and the clock time and with the certificate type hint
  "'A','G' or 'F'" already displayed beside the type field.
- Given the screen is shown, when I look at the entry fields, then certificate
  type, printing year/month, course unit code and student number are all empty
  and waiting for me.
- The screen title and system name come from the menu control record, so the
  module is labelled the same way as the rest of the system.
- (BR-01, BR-04)

### US-02 Be kept out if I am not authorised

As the owner of the menu security I want only authorised school users to reach
this screen so that certificates cannot be raised by staff who are not allowed
to issue them.

Acceptance criteria:

- Given my user level is below the level the menu control record requires for
  this function, when I select the option, then the module ends without ever
  showing the certificate screen.
- Given the security check does not return "OK" for any reason (wrong user
  group, locked profile, level too low), when the module starts, then it stops
  immediately and no certificate data is read or written.
- The security check is done once at entry; I am not interrupted again between
  one certificate and the next.
- (BR-01, BR-02, BR-03)

### US-03 Leave the screen at any time

As a School Administrator I want to leave the module with one key press so that
I am not trapped on the screen when I have finished or made a mistake.

Acceptance criteria:

- Given the screen is displayed at any point, when I press "Cmd 01 = Return",
  then the module ends and I am back at the menu, whatever half-finished entry
  is on the screen.
- Nothing is written when I leave with "Cmd 01".
- (BR-33 in the sense that only Cmd 06 and Cmd 07 ever write data)

---

## Theme B -- Finding the student's class

### US-04 Have the system find the class for me

As a School Administrator I want to type only the student number and press
"Cmd 02 = Srch Student Class" so that the system tells me which class to
certificate instead of me hunting through paperwork.

Acceptance criteria:

- Given the student number is filled in, when I press Cmd 02, then the system
  returns the student's most recent class and shows the class number, the
  student's name, the class's own course unit and the class start date in
  day/month/year form.
- Given a previous search filled the class number and start date, when I search
  for a different student number, then those old values are cleared first, so I
  can never certificate yesterday's class by accident.
- Given the search succeeds, then the screen simply redisplays: no certificate
  is created by a search.
- Given the student number is empty, when I press Cmd 02, then I am told
  "Student Number must not be blank !" and the student number field is put back
  in front of me.
- (BR-05, BR-06, BR-07, BR-10)

### US-05 Have the course unit offered for me

As a School Administrator I want the course unit code of the class filled in for
me so that I do not have to remember which code belongs to which class.

Acceptance criteria:

- Given a class was found, when the screen redisplays, then the course unit code
  field already contains the short code of that class's course unit and the
  internal course unit number is shown next to it.
- Given the class exists but its course unit cannot be found on the course unit
  master, then no false code is offered: the field is not filled with a value
  that does not exist.
- (BR-09)

### US-06 Be told when the class reference is broken

As a School Administrator I want to know when the class the system found is not
a valid class so that I stop and fix the data rather than printing a wrong
certificate.

Acceptance criteria:

- Given the search returns a class number that is not on the class master, when
  the search completes, then I see "Class number is not valid." and both the
  student number and class number fields have the cursor put back on them.
- KNOWN GAP: given the student has no class at all, then the system does not say
  so; it continues into the normal checks and I get a later, less helpful
  message. Business owners should decide whether a clear "no class found"
  message is required in a replacement system.
- (BR-08, BR-11)

---

## Theme C -- Saying what certificate is wanted

### US-07 Choose a certificate type and see what it means

As a School Administrator I want to enter a certificate type and immediately see
its printed description so that I know I have chosen the right kind of
certificate.

Acceptance criteria:

- Given I type A, G or F, when the entry is processed, then the description held
  in the school's certificate type table appears beside the field.
- Given I type a letter that is not A, G or F, then I see "Certificate Type must
  be 'A','G' or 'F'." and the cursor is put back on the field.
- Given I leave the type empty, then I see "Certificate Type not valid !".
- Given the letter I typed is A, G or F but is not held in the certificate type
  table, then the description is cleared and I see "Certificate Type not valid
  !": a type must be maintained in the table, not merely be one of the three
  letters.
- (BR-12, BR-13, BR-14, BR-15)

### US-08 Say which completion month is being certified

As a School Administrator I want to state the printing year and month so that
the certificate records the month the student actually finished.

Acceptance criteria:

- Given I leave it empty, then I see "Printing Year / Month must not be blank !".
- Given I type something that cannot be a month, then I see "Year/Month must be
  in YYYYMM format.".
- Given I type a month outside the year range the school has configured, then
  the shared year-range message is shown and the cursor is put back on the field.
- (BR-17, BR-18, BR-19)

### US-09 Certificate the course unit that belongs to the certificate type

As a School Administrator I want the system to refuse a course unit that does
not belong to the certificate type I chose so that a grade certificate is never
printed as a graduation certificate.

Acceptance criteria:

- Given the course unit code is empty, then I see "Course Unit must not be
  blank !".
- Given the code is not a course unit short code in the course unit master, then
  I see "Course Unit not exist, please check !" and the cursor is put back on the field.
- Given the course unit exists but belongs to a different certificate type, then
  I see "Course Unit Code not exist for Certificate Type !" and the cursor is put back on
  the field.
- Given the course unit passes, then its internal number is carried through to
  the certificate detail record.
- (BR-21, BR-22, BR-23, BR-24, BR-25)

### US-10 Enter one certificate after another

As a School Administrator I want the screen to clear itself after each accepted
certificate so that I can process a list of students quickly.

Acceptance criteria:

- Given an entry has been accepted and the print program has been started, when
  the screen redisplays, then certificate type, description, printing month,
  course unit code and number, student number and name, class number, start date
  and count are all cleared.
- Given I want to work on the same student again, then I must search for the
  class again: nothing is remembered from the previous certificate.
- (BR-36)

---

## Theme D -- Guard rails that stop a wrong certificate

### US-11 Be forced to work from the real class record

As a Supervisor I want a certificate to be raisable only from a class the system
can actually find for that student so that made-up combinations cannot be
printed.

Acceptance criteria:

- Given the class start date has not been filled in by a search, when I try to
  accept, then I see "Student Class Start Date must not be Blank !" and the
  certificate type, printing month, student number and class number fields all
  have the cursor put back on them. In other words, I must use the search.
- Given a student number is given, it must exist on the student master,
  otherwise "Student Record not exist, please check !".
- Given a class number is present with no student number, then "Student# and
  Class# must not be blank !" and the cursor is put back on both fields.
- (BR-26, BR-27, BR-28, BR-29)

### US-12 Refuse certificates for classes that are still running

As a Supervisor I want the system to block a certificate when the student has
not finished the class so that certificates are never issued early.

Acceptance criteria:

- Given the student's class record has no end date, when I accept, then I see
  "Student Class has not completed, printing of cert not allow!" and the student
  number, class number and course unit fields have the cursor put back on them.
- Given the class has an end date, then that date is used as the completion date
  recorded on the certificate request.
- This control was introduced on 02 Nov 2010 specifically because certificates
  were being printed for classes that had not finished.
- (BR-29, BR-30)

### US-13 Refuse a class and course unit that do not match

As a Supervisor I want the course unit I certificate to be the course unit the
class actually belongs to so that the certificate describes what the student
really studied.

Acceptance criteria:

- Given the class's own course unit differs from the course unit code I entered,
  when I accept, then I see "Student Class and Course Code is not correct,
  please check!" and the student number, class number and course unit fields have the cursor put
  back on them.
- The class is checked again at accept time, not only when I searched, so class
  data changed between the search and the acceptance is still caught.
- (BR-31, BR-32)

### US-14 Refuse a certificate for the wrong completion month

As an Auditor I want the printing month to match the month the student actually
finished so that a certificate cannot be dated to suit convenience.

Acceptance criteria:

- Given the printing year/month differs from the completion month on the
  student's class record, when I accept, then I see "Student Class
  CompletionDate is different from Print YYYYMM!" and the printing month,
  student number and class number fields have the cursor put back on them.
- Given the two months are the same, then the acceptance continues.
- The completion month used is the student's own end date (change of 09 Sep
  2010), not the date the class was scheduled to finish -- so a student who
  finished early or late is certified for their own month.
- (BR-20)

### US-15 Check an entry before committing it

As a School Administrator I want a fully valid entry to stay uncommitted until I
press an accept key, so that a supervisor can confirm what is about to be
printed.

Acceptance criteria:

- Given every check passes but I have pressed neither "Cmd 06 = Accept Print in
  Prefered Name" nor "Cmd 07 = Accept Print in NRIC Name", then the screen is
  redisplayed exactly as it was and no certificate record is created.
- Given I then press an accept key, the entry is committed.
- (BR-33)

---

## Theme E -- Raising the printing request

### US-16 Print in the student's preferred name

As a School Administrator I want to raise a certificate in the name the student
prefers to be called so that the certificate is addressed the way the student
wants.

Acceptance criteria:

- Given the entry is valid, when I press "Cmd 06 = Accept Print in Prefered
  Name", then a certificate request is created whose detail line is marked as a
  preferred-name certificate.
- (BR-34, BR-37, BR-39)

### US-17 Print in the student's NRIC name

As a School Administrator I want to raise a certificate in the student's
official identity-card name so that formal certificates carry the legally
correct name.

Acceptance criteria:

- Given the entry is valid, when I press "Cmd 07 = Accept Print in NRIC Name",
  then a certificate request is created whose detail line is marked as an
  NRIC-name certificate.
- The two accept keys are the only way to create a certificate request; the
  marker decides which name the certificate program prints. How the certificate
  program obtains and lays out each name is Unable to determine from source
  code.
- (BR-35, BR-39)

### US-18 Have the certificate printing start straight away

As a School Administrator I want the certificate printing to begin as soon as I
commit the request so that I do not have to remember to run a second job.

Acceptance criteria:

- Given the certificate request is written, then the certificate print program
  for the chosen type is started immediately with the new certificate number:
  types A and G go to one print program, type F to another.
- No batch job is queued and no separate job number is shown to me: printing
  happens in my own session, and I wait for it.
- KNOWN GAP: if the print program fails, nothing in this module tells me and the
  request still stands; there is no re-print or cancel here.
- (BR-45, BR-46, BR-47, BR-48)

### US-19 Have the right teacher printed on the certificate

As a Supervisor I want the certificate to name the teacher who was actually
teaching that student in the completion month so that the certificate is
meaningful to the student and to external readers.

Acceptance criteria:

- Given the class has subject timetables, then the teacher taken is the one on
  the first subject whose period covers the printing month (from the subject
  start month up to but not including the subject end month).
- Given a subject's start and end dates are the same, then that subject is
  ignored.
- Given a subject has no end date, then it counts as still running and can be
  selected.
- Given no subject covers the printing month, then the teacher of the class's
  last scheduled subject is used instead.
- Given the class has no usable subject at all, then the teacher number is
  recorded as zero.
- (BR-40, BR-41, BR-42, BR-43, BR-44)

### US-20 Leave an audit trail of who raised what

As an Auditor I want every certificate request to record when it was raised and
by whom so that a disputed certificate can be traced.

Acceptance criteria:

- Given a certificate request is created, then its header records the printing
  year/month, the certificate type, the status "active", the date and time of
  the request, the completion date of the student's class and the school user
  number of the person who raised it.
- Given a certificate request is created, then its detail line records the
  store, the class, the student, the course unit number and short code, the
  teacher, the number of class records counted for that student and class, and
  the preferred-name marker.
- Given the certificate header file is empty, then the first certificate number
  issued is 1; otherwise it is one higher than the highest number already on the
  file.
- (BR-04, BR-37, BR-38, BR-39)

---

## Non-functional expectations

These are not stories a user would ask for, but they are properties of the
current module that a replacement must consciously keep or change.

| Ref | Expectation as it works today | Note for the business |
|---|---|---|
| N1 | Printing runs in the administrator's session; there is no queue and no job number. | A replacement should consider a queue so a hung printer does not freeze the front office. |
| N2 | Certificate numbers are taken as the highest number plus one with no lock. | Two administrators working at the same moment can be given the same number. |
| N3 | Requests are only ever added; this module never updates, cancels or deletes one. | Cancellation, if it exists, belongs elsewhere; Unable to determine from source code. |
| N4 | Only one message is shown at a time and the cursor is put back on the relevant field. | Good practice today, but a user with several errors on one entry has to make several passes. |
| N5 | A store validity check is performed on the class's store but its outcome is not used in what is written. | The check costs time without protecting the data. |
| N6 | The certificate type browse help (typing "?" in the type field) can never run. | Users must know that only A, G and F exist. |
| N7 | Message 12 in the message table is never raised. | Retired text; should not be quoted in training material. |

---

## Out of scope for this module

| Item | Handled by |
|---|---|
| Laying out and printing the certificate itself | SST709 (types A, G) and SST848CL (type F) -- source Not found |
| Deciding that a class is complete / changing class end dates | Student enrolment and movement maintenance modules |
| Maintaining certificate types and their descriptions | The certificate type table (SGUCTY), maintained elsewhere |
| Maintaining course units and which certificate type they belong to | Course unit maintenance modules |
| Re-printing, voiding or correcting an already-raised certificate | Unable to determine from source code |
| Bulk or end-of-month certificate runs for many students at once | Unable to determine from source code; this module raises one certificate per accepted entry |

---

## Traceability

| Story | Business rules |
|---|---|
| US-01 | BR-01, BR-04 |
| US-02 | BR-01, BR-02, BR-03 |
| US-03 | BR-33 |
| US-04 | BR-05, BR-06, BR-07, BR-10 |
| US-05 | BR-09 |
| US-06 | BR-08, BR-11 |
| US-07 | BR-12, BR-13, BR-14, BR-15 |
| US-08 | BR-17, BR-18, BR-19 |
| US-09 | BR-21, BR-22, BR-23, BR-24, BR-25 |
| US-10 | BR-36 |
| US-11 | BR-26, BR-27, BR-28, BR-29 |
| US-12 | BR-29, BR-30 |
| US-13 | BR-31, BR-32 |
| US-14 | BR-20 |
| US-15 | BR-33 |
| US-16 | BR-34, BR-37, BR-39 |
| US-17 | BR-35, BR-39 |
| US-18 | BR-45, BR-46, BR-47, BR-48 |
| US-19 | BR-40, BR-41, BR-42, BR-43, BR-44 |
| US-20 | BR-04, BR-37, BR-38, BR-39 |

---

## Version history of this document

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | First Business View v2 user story set for module S669, derived from staged source |
