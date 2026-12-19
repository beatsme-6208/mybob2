/*----------------------------------------------------------*/
/* Modified On  : 6 July 95                                 */
/* Modified By  : Lee Lay Eng                               */
/* Modification : If Chq Update is in progress, the CLP     */
/*                won't be continued after calling AP0021   */
/*----------------------------------------------------------*/
/* Modified On  : 30 Aug 95                                 */
/* Modified By  : Lee Lay Eng                               */
/* Modification : Include an additional flag for duplicate  */
/*                cheque# in multi member Workfile - Cheque */
/*                (Position 4 of the record - as one of the */
/*                 control flags).                          */
/*-------------------------------------------------------------------*/
/* Modified On  : 28/12/2011                                         */
/* Modified By  : Chua Ee Shan                                       */
/* Modification : call AP0509 to check if school refund in progress, */
/*              : if yes, then cheque run cannot be continued        */
/*-------------------------------------------------------------------*/
/* Modified On  : 31/10/2014                                         */
/* Modified By  : Chua Ee Shan                                       */
/* Modification : call AP0510 to check if auto cheques printed,      */
/*              : if yes, then cannot re-run selection criteria      */
/*-------------------------------------------------------------------*/
             /* CHECKS - FIRST STEP */

             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &CHKMBR *CHAR 8
             DCL        VAR(&ARGDAT) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&ACTIVE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ACTION) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&OKFLAG) TYPE(*CHAR) LEN(1)

             CALL       PGM(AP0509) PARM(&ACTIVE)
             IF         COND(&ACTIVE *EQ 'Y') THEN(GOTO CMDLBL(END1))

             CALL       PGM(AP0510) PARM(&ACTION &OKFLAG)
             IF         COND(&OKFLAG *EQ 'N') THEN(GOTO CMDLBL(END1))

             CHGVAR     &CHKMBR 'CHEQUES'
             CALL       ADDMBR ('WORKFILE' &CHKMBR)
             OVRDBF     FILE(WORKFILE) MBR(&CHKMBR)

 STEP01:     CALL       AP0021 &CANCOD                 /* COMPANY */
             IF         (&CANCOD = 'CANCEL') GOTO END
             CALL       AP0039 'NNNN'           /* CONTROL FLAGS */

 STEP02:     CALL       AP0022 &CANCOD                 /* TYPES   */
             IF         (&CANCOD = 'CANCEL') GOTO END
             IF         (&CANCOD = 'BACKUP') GOTO STEP01

 STEP03:     CALL       AP0023 (&CANCOD &ARGDAT)       /* ARG. DATE */
             IF         (&CANCOD = 'CANCEL') GOTO END
             IF         (&CANCOD = 'BACKUP') GOTO STEP02

 STEP04:     CALL       AP0025 (&CANCOD &ARGDAT)      /* VENDOR SEL */
             IF         (&CANCOD = 'CANCEL') GOTO END
             IF         (&CANCOD = 'BACKUP') GOTO STEP03
             CALL       AP0039 'YNNN'           /* CONTROL FLAGS */

 END:        DLTOVR     FILE(WORKFILE)
 END1:
             ENDPGM
