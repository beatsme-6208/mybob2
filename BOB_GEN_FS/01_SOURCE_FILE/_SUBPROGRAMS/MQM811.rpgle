     H
      ****************************************************************
      *                                                              *
      * Program name: MQM811                                         *
      * CPY FROM MQM611                                              *
      * Description: Upload MKTCID to MGT                            *
      *                                                              *
      ****************************************************************
     FWRKMCD    IF   E           K DISK
     FWRKWCS    O    E             DISK
      *
     D*
     DProgramDs       SDS
     DUserID                 254    263
     D*
      **  Message buffer
     DBUFFER           S            402    DIM(1)
      *
      *
     DXMLVER           S             38    DIM(1) CTDATA
     DDOCTYP           S             61    DIM(1) CTDATA
     DDOCNAM1          S             22    DIM(1) CTDATA
     DXMLOPN1          S              1    DIM(1) CTDATA
     DXMLOPN2          S              2    DIM(1) CTDATA
     DXMLCLS           S              1    DIM(1) CTDATA
     DDOCARA           S              8    DIM(1) CTDATA
     DMSGID            S              5    DIM(1) CTDATA
     D*NRIC             S             11    DIM(1) CTDATA
     DXECM#            S              9    DIM(1) CTDATA
     DPROFILE          S             12    DIM(1) CTDATA
     DCUSTGP           S             14    DIM(1) CTDATA
     DREFNUM           S             12    DIM(1) CTDATA
     DEXPDAT           S             11    DIM(1) CTDATA
     DSEGSTS           S             14    DIM(1) CTDATA
      *
      **  Data Structure For Information
      *
     DINFODS           DS
     D   VER38                       38A
     D   TYP61                       61A
     D   XMLO1                        1A
     D   NAM1                        22A
     D   XMLC1                        1A
     D   XMLO2                        1A
     D   AREA1                        8A
     D   XMLC2                        1A
     D   XMLO3                        1A
     D   MSG1                         5A
     D   XMLC3                        1A
     D   MQID                        12A
     D   XMLO4                        2A
     D   MSG2                         5A
     D   XMLC4                        1A
     D   XMLO5                        1A
     D   ECM#1                        9A
     D   XMLC5                        1A
     D   ECMNO                        9A
     D   XMLO6                        2A
     D   ECM#2                        9A
     D   XMLC6                        1A
     D   XMLO7                        1A
     D   PROF1                       12A
     D   XMLC7                        1A
     D   PROF                         3A
     D   XMLO8                        2A
     D   PROF2                       12A
     D   XMLC8                        1A
     D   XMLO9                        1A
     D   CGP1                        14A
     D   XMLC9                        1A
     D   CGP                          2A   INZ('00')
     D   XMLO10                       2A
     D   CGP2                        14A
     D   XMLC10                       1A
     D   XMLO11                       1A
     D   REF#1                       12A
     D   XMLC11                       1A
     D   REF#                         9A   INZ('000000000')
     D   XMLO12                       2A
     D   REF#2                       12A
     D   XMLC12                       1A
     D   XMLO13                       1A
     D   EXP1                        11A
     D   XMLC13                       1A
     D   YMCEXP                       8A   INZ('00000000')
     D   XMLO14                       2A
     D   EXP2                        11A
     D   XMLC14                       1A
     D   XMLO15                       1A
     D   STS1                        14A
     D   XMLC15                       1A
     D   STS                          1A
     D   XMLO16                       2A
     D   STS2                        14A
     D   XMLC16                       1A
     D   XMLO17                       2A
     D   AREA2                        8A
     D   XMLC17                       1A
     D   XMLO18                       2A
     D   NAM2                        22A
     D   XMLC18                       1A
      *
     DCMPDATA          DS
     D   CMPSTRING                 4000A
      *
      **  Declare MQI structures needed
      * MQI named constants
     D/COPY CMQR
      * Object Descriptor
     D MQOD            DS
     D/COPY CMQODR
      * Message Descriptor
     D MQMD            DS
     D/COPY CMQMDR
      * Put message options
     D MQPMO           DS
     I/COPY CMQPMOR
      ****************************************************************
     C**
     C                   Z-ADD     0             SDMY
     C                   CALL      'DATE10'
     C                   PARM                    SDMY              8 0
     C**
     C                   Z-ADD     0             SYMD
     C                   CALL      'DAT507'
     C                   PARM      SDMY          INDATX            8 0
     C                   PARM      'DMY'         INFORX            3
     C                   PARM      'YMD'         OTFORM            3
     C                   PARM                    OTDATX            8 0
     C                   Z-ADD     OTDATX        SYMD              8 0
     C**
     C                   TIME                    INTIME            6 0
     C**
      ****************************************************************
      ** note, sample uses defaults where it can
      *
      * program parameters are: 48-character target queue name
      *                         48-character queue manager name
      *
      ** indicate that sample program has started
     C                   MOVEL     'start'       STATUS            5
      *
     C                   CALL      'ECMGQN'
     C                   PARM                    QNAME            48
     C                   PARM                    QMNAME           48
     C*
      ****************************************************************
      *                                                              *
      *    use parameter as the name of the target queue             *
      *                                                              *
      ****************************************************************
     C                   MOVEL     QNAME         ODON             48
      *
      ** say "target queue is ----"
      ****************************************************************
      *                                                              *
      *   Connect to the queue manager                               *
      *                                                              *
      ****************************************************************
     C                   Z-ADD     MQCONN        CID
     C                   CALL      'QMQM'
     C                   PARM                    CID               9 0
     C                   PARM                    QMNAME           48
     C                   PARM                    HCONN             9 0
     C                   PARM                    MQCODE            9 0
     C                   PARM                    CREASN            9 0
      *
      * report reason and stop if it failed
     C     MQCODE        IFEQ      CCFAIL
      **  "MQCONN ended with reason code ...."
     C                   MOVEL     'MQCONN'      CNAME             6
     C                   MOVE      CREASN        RCODE            10
      **  "unable to connect to MQM"
     C                   MOVE      MQCODE        CCODE
     C                   SETON                                        LR
     C                   RETURN
     C                   ENDIF
      ****************************************************************
      *                                                              *
      *   Open the target message queue for output (and fail if      *
      *   MQM is quiescing)                                          *
      *                                                              *
      *   Resulting queue handle is HOBJ                             *
      *                                                              *
      ****************************************************************
      * options are Output and Fail-if-quiescing
     C     OOOUT         ADD       OOFIQ         OPTS
      * call ...
     C                   Z-ADD     MQOPEN        CID
     C                   CALL      'QMQM'
     C                   PARM                    CID               9 0
     C                   PARM                    HCONN             9 0
     C                   PARM                    MQOD
     C                   PARM                    OPTS              9 0
     C                   PARM                    HOBJ              9 0
     C                   PARM                    OCODE             9 0
     C                   PARM                    REASON            9 0
      *
      * report reason, if any; stop if failed
     C     REASON        IFNE      RCNONE
      **  "MQOPEN ended with reason code ...."
     C                   MOVEL     'MQOPEN'      CNAME             6
     C                   MOVE      REASON        RCODE            10
     C                   ENDIF
      *
     C     OCODE         IFEQ      CCFAIL
      **  "unable to open queue for output"
     C                   ENDIF
      *
      **  initial loop condition is based on result of MQOPEN
     C                   MOVE      OCODE         CCODE
      **  set initial index to data
     C                   Z-ADD     1             I                 5 0
      *   length of each message buffer
     C                   Z-ADD     402           BUFLEN
     C****               Z-ADD     413           BUFLEN
      *
      *   Start loop to put messages . . .
     C     CCODE         IFNE      CCFAIL
      * read next line (from test data)
     C*
     C     *LOVAL        SETLL     WRKMCD
     C                   READ      WRKMCD                                 55
     C     *IN55         DOWEQ     '0'
     C*
     C                   CLEAR                   BUFFER
     C                   MOVEL     *BLANK        BUFFER
     C                   MOVEL     XMLVER(1)     VER38
     C                   MOVEL     DOCTYP(1)     TYP61
     C                   MOVEL     XMLOPN1(1)    XMLO1
     C                   MOVEL     DOCNAM1(1)    NAM1
     C                   MOVEL     XMLCLS(1)     XMLC1
     C                   MOVEL     XMLOPN1(1)    XMLO2
     C                   MOVEL     DOCARA(1)     AREA1
     C                   MOVEL     XMLCLS(1)     XMLC2
     C                   MOVEL     XMLOPN1(1)    XMLO3
     C                   MOVEL     MSGID(1)      MSG1
     C                   MOVEL     XMLCLS(1)     XMLC3
     C                   MOVEL     WCDQID        MQID
     C                   MOVEL     XMLOPN2(1)    XMLO4
     C                   MOVEL     MSGID(1)      MSG2
     C                   MOVEL     XMLCLS(1)     XMLC4
     C                   MOVEL     XMLOPN1(1)    XMLO5
     C                   MOVEL     XECM#(1)      ECM#1
     C                   MOVEL     XMLCLS(1)     XMLC5
     C                   MOVEL     WCDJM#        ECMNO
     C                   MOVEL     XMLOPN2(1)    XMLO6
     C                   MOVEL     XECM#(1)      ECM#2
     C                   MOVEL     XMLCLS(1)     XMLC6
     C                   MOVEL     XMLOPN1(1)    XMLO7
     C                   MOVEL     PROFILE(1)    PROF1
     C                   MOVEL     XMLCLS(1)     XMLC7
     C                   MOVEL     WCDTYP        PROF
     C                   MOVEL     XMLOPN2(1)    XMLO8
     C                   MOVEL     PROFILE(1)    PROF2
     C                   MOVEL     XMLCLS(1)     XMLC8
     C                   MOVEL     XMLOPN1(1)    XMLO9
     C                   MOVEL     CUSTGP(1)     CGP1
     C                   MOVEL     XMLCLS(1)     XMLC9
     C                   MOVE      WCDCGP        CGP
     C                   MOVEL     XMLOPN2(1)    XMLO10
     C                   MOVEL     CUSTGP(1)     CGP2
     C                   MOVEL     XMLCLS(1)     XMLC10
     C                   MOVEL     XMLOPN1(1)    XMLO11
     C                   MOVEL     REFNUM(1)     REF#1
     C                   MOVEL     XMLCLS(1)     XMLC11
     C*
     C     WCDREF        IFNE      *BLANK
     C                   MOVE      WCDREF        REF#
     C                   ELSE
     C                   MOVEL     '000000000'   REF#
     C                   ENDIF
     C*
     C                   MOVEL     XMLOPN2(1)    XMLO12
     C                   MOVEL     REFNUM(1)     REF#2
     C                   MOVEL     XMLCLS(1)     XMLC12
     C*
     C                   MOVEL     XMLOPN1(1)    XMLO13
     C                   MOVEL     EXPDAT(1)     EXP1
     C                   MOVEL     XMLCLS(1)     XMLC13
     C*
     C     WCDEXP        IFNE      *BLANK
     C                   MOVE      WCDEXP        YMCEXP
     C                   ELSE
     C                   MOVEL     '00000000'    YMCEXP
     C                   ENDIF
     C*
     C                   MOVEL     XMLOPN2(1)    XMLO14
     C                   MOVEL     EXPDAT(1)     EXP2
     C                   MOVEL     XMLCLS(1)     XMLC14
     C*
     C                   MOVEL     XMLOPN1(1)    XMLO15
     C                   MOVEL     SEGSTS(1)     STS1
     C                   MOVEL     XMLCLS(1)     XMLC15
     C                   MOVEL     WCDSTS        STS
     C                   MOVEL     XMLOPN2(1)    XMLO16
     C                   MOVEL     SEGSTS(1)     STS2
     C                   MOVEL     XMLCLS(1)     XMLC16
     C*
     C                   MOVEL     XMLOPN2(1)    XMLO17
     C                   MOVEL     DOCARA(1)     AREA2
     C                   MOVEL     XMLCLS(1)     XMLC17
     C                   MOVEL     XMLOPN2(1)    XMLO18
     C                   MOVEL     DOCNAM1(1)    NAM2
     C                   MOVEL     XMLCLS(1)     XMLC18
     C*
     C                   MOVEL     INFODS        BUFFER
     C*
     C                   MOVEL     *BLANK        CMPDATA
     C                   MOVEL     INFODS        CMPDATA
     C*
     C                   MOVEL     CMPDATA       WCSMSG
    C*
     C                   Z-ADD     INTIME        WCSTIM
     C                   Z-ADD     SYMD          WCSDAT
     C***                MOVEL     *BLANK        WCSUSR
     C                   MOVEL     UserID        WCSUSR
    C*
     C                   WRITE     RWRKWCS
      *
     C** . . . put each buffer to message queue
     C                   MOVEL     FMSTR         MDFMT
     C                   Z-ADD     MQPUT         CID
     C                   CALL      'QMQM'
     C                   PARM                    CID               9 0
     C                   PARM                    HCONN             9 0
     C                   PARM                    HOBJ              9 0
     C                   PARM                    MQMD
     C                   PARM                    MQPMO
     C                   PARM                    BUFLEN            9 0
     C                   PARM                    BUFFER
     C                   PARM                    CCODE             9 0
     C                   PARM                    REASON            9 0
      *
      ** report reason, if any; stop if failed
     C     REASON        IFNE      RCNONE
      **  "MQPUT ended with reason code ...."
     C                   MOVEL     'MQPUT '      CNAME
     C                   MOVE      REASON        RCODE
     C                   ENDIF
      *
     C                   READ      WRKMCD                                 55
     C                   ENDDO
      **  end DO-while loop; last record read
      *
     C                   ENDIF
      *
      ****************************************************************
      *                                                              *
      *   Close the target queue (if it was opened)                  *
      *                                                              *
      ****************************************************************
      * if (OCODE not CCFAIL) ...
     C     OCODE         IFNE      CCFAIL
      *  ... close the queue (no options)
     C                   Z-ADD     MQCLOS        CID
     C                   Z-ADD     CONONE        OPTS
     C                   CALL      'QMQM'
     C                   PARM                    CID               9 0
     C                   PARM                    HCONN             9 0
     C                   PARM                    HOBJ              9 0
     C                   PARM                    OPTS              9 0
     C                   PARM                    CCODE             9 0
     C                   PARM                    REASON            9 0
      *
      * report reason, if any
     C     REASON        IFNE      RCNONE
      **  "MQCLOS ended with reason code ...."
     C                   MOVEL     'MQCLOS'      CNAME
     C                   MOVE      REASON        RCODE
     C                   ENDIF
      *
      * end if (OCODE not CCFAIL)
     C                   ENDIF
      ****************************************************************
      *                                                              *
      *   Disconnect from the queue manager                          *
      *                                                              *
      ****************************************************************
     C                   Z-ADD     MQDISC        CID
     C                   CALL      'QMQM'
     C                   PARM                    CID               9 0
     C                   PARM                    HCONN             9 0
     C                   PARM                    MQCODE            9 0
     C                   PARM                    REASON            9 0
      *
      * report reason, if any, resulting from this call
     C     MQCODE        IFEQ      CCFAIL
      **  "MQDISC ended with reason code ...."
     C                   MOVEL     'MQDISC'      CNAME             6
     C                   MOVE      REASON        RCODE            10
     C                   ENDIF
      *
      ** "Sample AMQ2PUT4 end"
     C                   MOVEL     'end  '       STATUS            5
     C                   SETON                                        LR
      ****************************************************************
**CTDATA XMLVER
<?xml version="1.0" encoding="UTF-8"?>
**CTDATA DOCTYP
<!DOCTYPE Member_Segment_Profile SYSTEM "Member_Segment.dtd">
**CTDATA DOCNAM1
Member_Segment_Profile
**CTDATA XMLOPN1
<
**CTDATA XMLOPN2
</
**CTDATA XMLCLS
>
**CTDATA DOCARA
DataArea
**CTDATA MSGID
MQ_ID
**CTDATA XECM#
ECMMBR_No
**CTDATA PROFILE
Profile_Type
**CTDATA CUSTGP
Customer_Group
**CTDATA REFNUM
Reference_No
**CTDATA EXPDAT
Expiry_Date
**CTDATA SEGSTS
Segment_Status