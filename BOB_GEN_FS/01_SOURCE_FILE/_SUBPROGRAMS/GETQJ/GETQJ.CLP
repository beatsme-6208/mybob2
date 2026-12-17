/* @#$* Copyright Statement ********* Do not remove *********/
/************************************************************/
/************************************************************/
/******                                                 *****/
/******  Copyright JDA Software Services Inc. All       *****/
/******  rights reserved. This program is protected     *****/
/******  by the copyright Act of 1976, as amended, as   *****/
/******  an unpublished work and the foregoing notice   *****/
/******  and legend shall not be deemed to constitute   *****/
/******  publication or an intent to publish thereunder.*****/
/******  This program is proprietary and confidential   *****/
/******  information of JDA Software Services Inc., and *****/
/******  may be disclosed and used only as authorized   *****/
/******  in the license Agreement controlling such      *****/
/******  disclosure and use.                            *****/
/******                                                 *****/
/************************************************************/
/************************************************************/
     FMENUWS  IF  E           K        DISK
     FMENUPRF IF  E           K        DISK
     FJOBQPGM IF  E           K        DISK
     I           SDS
     I                                      244 253 MENWS
     I                                      254 263 USERID
     I                                      264 273 JOBNUM
     C           *ENTRY    PLIST
     C                     PARM           MENQUE
     C                     PARM           MENJBD
     C                     PARM           MENJBQ
     C                     PARM           JBQPGM
     C*
     C           CHKOBJ    PLIST
     C                     PARM           OBJNAM 10
     C                     PARM           OBJTYP 11
     C                     PARM           RTNCDE  1
     C                     MOVE *BLANKS   MENQUE
     C                     MOVE *BLANKS   MENJBQ
     C                     MOVE *BLANKS   MENJBD
     C*
     C           JBQKEY    KLIST
     C                     KFLD           JBQLOC
     C                     KFLD           JBQPGM
     C*
     C           MENWS     CHAINMENUWS               99
     C   99                DO
     C                     CALL 'GETSMW'
     C                     PARM           SBMWST 10
     C           SBMWST    CHAINMENUWS               99
     C                     END
     C           USERID    CHAINMENUPRF              99
     C                     Z-ADDMENLOC    JBQLOC
     C*
     C           JBQKEY    CHAINJOBQPGM              99
     C   99                DO
     C                     Z-ADD999       JBQLOC
     C           JBQKEY    CHAINJOBQPGM              99
     C                     END
     C*
     C           MENPRQ    IFNE '*NONE'
     C           MENPRQ    ANDNE*BLANKS
     C                     MOVELMENPRQ    MENQUE
     C                     END
     C*
     C           JBQPRQ    IFNE '*NONE'
     C           JBQPRQ    ANDNE*BLANKS
     C                     MOVELJBQPRQ    MENQUE
     C                     END
     C*
     C           MENUJQ    IFNE '*NONE'
     C           MENUJQ    ANDNE*BLANKS
     C                     MOVELMENUJQ    MENJBQ
     C                     END
     C*
     C           JBQJBQ    IFNE '*NONE'
     C           JBQJBQ    ANDNE*BLANKS
     C                     MOVELJBQJBQ    MENJBQ
     C                     END
     C*
     C           JBQJBD    IFNE '*NONE'
     C           JBQJBD    ANDNE*BLANKS
     C                     MOVELJBQJBD    MENJBD
     C                     END
     C*
     C           MENQUE    IFEQ *BLANKS
     C                     MOVEL'QPRINT  'MENQUE
     C                     ELSE
     C*
     C                     MOVELMENQUE    OBJNAM
     C                     MOVEL'*OUTQ'   OBJTYP
     C                     CALL 'CHKOBJ'  CHKOBJ
     C*
     C           RTNCDE    IFEQ 'N'
     C                     MOVE *BLANKS   MENQUE
     C                     MOVEL'QPRINT  'MENQUE
     C                     END
     C*
     C                     END
     C*
     C*
     C           MENJBQ    IFEQ *BLANKS
     C                     MOVEL'QBATCH  'MENJBQ
     C                     ELSE
     C*
     C                     MOVELMENJBQ    OBJNAM
     C                     MOVEL'*JOBQ'   OBJTYP
     C                     CALL 'CHKOBJ'  CHKOBJ
     C*
     C           RTNCDE    IFEQ 'N'
     C                     MOVE *BLANKS   MENJBQ
     C                     MOVEL'QBATCH  'MENJBQ
     C                     END
     C*
     C                     END
     C*
     C           MENJBD    IFEQ *BLANKS
     C                     MOVEL'JDAJOBD' MENJBD
     C                     ELSE
     C*
     C           MENJBD    IFNE 'INTERACT'
     C                     MOVELMENJBD    OBJNAM
     C                     MOVEL'*JOBD'   OBJTYP
     C                     CALL 'CHKOBJ'  CHKOBJ
     C*
     C           RTNCDE    IFEQ 'N'
     C                     MOVE *BLANKS   MENJBD
     C                     MOVEL'JDAJOBD' MENJBD
     C                     END
     C                     END
     C*
     C                     END
     C*
     C                     MOVE 'E'       RTNCDE
     C                     CALL 'CHKOBJ'  CHKOBJ
     C*
     C                     SETON                     LR
