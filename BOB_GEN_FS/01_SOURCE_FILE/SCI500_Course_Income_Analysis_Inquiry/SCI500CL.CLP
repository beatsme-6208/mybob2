     /**************************************************************/
     /* PROGRAM NAME: SCI500CL                                     */
     /* WRITTEN ON  : 27 November 2001                             */
     /* PROGRAMMER  : LIM SWEE ANN                                 */
     /* NOTES       : This CL calls SOE072 to check for users      */
     /*                 access limit.                              */
     /*             : It also decides which data level/program it  */
     /*                 can access.                                */
     /**************************************************************/
     /*  Date    Name     Description                              */
     /*  210314  TAYLH    Recompile due to add field to SCHDET     */
     /**************************************************************/
             PGM
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1) VALUE('A')
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&USRSLS) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&USR400) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOB) TYPE(*CHAR) LEN(10)
             DCL        &CMDKEY *CHAR 1
             DCL        &MULTI  *CHAR 1
             DCL        &VALUSR *CHAR 1
             DCL        VAR(&MBRINQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBRINQ01) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0001')
             DCL        VAR(&MBRINQ02) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0002')
             DCL        VAR(&MBRINQ03) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0003')
             DCL        VAR(&MBRINQ04) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0004')
             DCL        VAR(&MBRINQ05) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0005')
             DCL        VAR(&MBRINQ06) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0006')
             DCL        VAR(&MBRINQ07) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0007')
             DCL        VAR(&MBRINQ08) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0008')
             DCL        VAR(&MBRINQ09) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0009')
             DCL        VAR(&MBRINQ10) TYPE(*CHAR) LEN(8) +
                          VALUE('SCIA0010')
             DCL        VAR(&ISFIX) TYPE(*CHAR) LEN(1) VALUE('N')


             RTVJOBA    USER(&USR400)
             RTVJOBA    JOB(&JOB)
             CHGMSGQ    MSGQ(&JOB) DLVRY(*BREAK)


             CALL       PGM(SCI500) PARM(&USR400 &USRSLS &MULTI +
                          &CMDKEY)
             IF         COND(&CMDKEY = '1') THEN(GOTO CMDLBL(END))

             OVRDBF     FILE(SCHDET) SHARE(*YES)

  /* have exclusive use of the workfile member */
             /*   Allocate first member as *EXCLRD           */

             ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ01)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT2))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ01)
             GOTO START

  NEXT2:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ02)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT3))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ02)
             GOTO START

  NEXT3:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ03)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT4))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ03)
             GOTO START

  NEXT4:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ04)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT5))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ04)
             GOTO START

  NEXT5:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ05)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT6))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ05)
             GOTO START

  NEXT6:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ06)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT7))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ06)
             GOTO START

  NEXT7:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ07)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT8))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ07)
             GOTO START

  NEXT8:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ08)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT9))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ08)
             GOTO START

  NEXT9:     ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ09)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NEXT10))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ09)
             GOTO START

  NEXT10:    ALCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ10)) WAIT(0)
             MONMSG     MSGID(CPF1002) EXEC(GOTO CMDLBL(NXTMBR))
             CHGVAR     VAR(&ISFIX) VALUE('Y')
             CHGVAR     VAR(&MBRINQ) VALUE(&MBRINQ10)
             GOTO START

 NXTMBR:     CALL       PGM(MBRGET) PARM(&MBRINQ)
             CALL       PGM(ALCMBR) PARM('SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQ) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL1' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL1) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL2' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL2) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL3' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL3) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL4' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL4) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL5' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL5) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL6' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL6) MBR(&MBRINQ)
             CALL       PGM(ADDLFMBR) PARM('SCIINQL7' 'SCIINQ' &MBRINQ)
             OVRDBF     FILE(SCIINQL7) MBR(&MBRINQ)
             CHGVAR     VAR(&ISFIX) VALUE('N')


  /* workfile to allow ranking */
 START:      OVRDBF     FILE(SCIINQ) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL1) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL2) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL3) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL4) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL5) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL6) MBR(&MBRINQ)
             OVRDBF     FILE(SCIINQL7) MBR(&MBRINQ)


 /* Control of which program to call will be done in RPG program +
    SCI501.                                                      */
             CALL       PGM(SCI501) PARM(&USRSLS)

             DLTOVR     FILE(*ALL)
             IF         COND(&ISFIX *EQ 'Y') THEN(DO)
             CLRPFM     FILE(SCIINQ) MBR(&MBRINQ)
             DLCOBJ     OBJ((SCIINQ *FILE *EXCLRD &MBRINQ))
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ZAPMBR) PARM('SCIINQL1' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQL2' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQL3' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQL4' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQL5' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQL6' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQL7' &MBRINQ)
             CALL       PGM(ZAPMBR) PARM('SCIINQ' &MBRINQ)
             ENDDO
END:         ENDPGM
