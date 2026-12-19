/*********************************************************************/
/** Program Name : ARR753CL                                         **/
/** Created On   : 20/04/2005                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : CL to call A/R Foreign Currency Credit Note      **/
/*********************************************************************/
/** Modified On  : 16/10/2018                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to remove ARR015; validate user in ARR841        **/
/*********************************************************************/
             PGM

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&DATA) TYPE(*CHAR) LEN(1)
/***         DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1) +
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30) ***/
             DCL        VAR(&USRNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CRN#) TYPE(*DEC) LEN(8 0)
/***         DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(1) ***/
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
/***         DCL        VAR(&VALUSR) TYPE(*CHAR) LEN(1) ***/
             DCL        &OPTION *DEC (4 0) VALUE(1908)

/****  GET USER NUMBER AND PASSWORD  ****/
/***         CHGVAR     VAR(&LEVEL) VALUE(A)                  +
             CALL       PGM(ARR015) PARM(&LEVEL &NAME &USRNBR +
                          &CMDKEY &VALUSR)                    +
             IF         (&CMDKEY *NE '7') THEN(GOTO END)      +
             IF         (&VALUSR *NE 'Y') THEN(GOTO END)      ***/

/****  CALL CREDIT NOTE ENTRY  ****/
             CALL       PGM(ARR753) PARM(&USRNBR &CRN# &KEY1)

             IF         (&KEY1 *NE 'KI') THEN(GOTO END)

/****  SET UP FILES FOR INVENTORY UPDATE  ****/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('INVTRN' &MBR)
             OVRDBF     FILE(INVTRN) MBR(&MBR)

/****  CALL PROGRAM TO POST TO INVTRN  ****/
             CHGVAR     VAR(&DATA) VALUE(N)
             CALL       PGM(ARR757) PARM(&CRN# &DATA)
             DLTOVR     FILE(INVTRN)
             RCLRSC

/****  NO DATA WAS ACCEPTED  ****/
             IF         COND(&DATA *EQ 'N') THEN(DO)
             CALL       PGM(RLSMBR) PARM(INVTRN &MBR)
             GOTO       CMDLBL(END)
             ENDDO

/****  FINALLY SUBMIT THE INVENTORY UPDATE PROCESS  ****/
             IF         COND(&DATA *EQ 'Y') THEN(DO)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CRED_NOTE')
             CALL       PGM(SBM002) PARM('INV038CL' &MBR &OPTION)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             CALL       PGM(MSGJOBQ) PARM('CRED_NOTE')
             ENDDO

END:         ENDPGM
