/* Date    Name       Description                                    */
/*===================================================================*/
             PGM


             DCL        VAR(&MSGSRC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MSGTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&REFSRC) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SCH)    TYPE(*DEC) LEN(3 0)
/*           DCL        VAR(&MSGTXT) TYPE(*CHAR) LEN(160)            */
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(256)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(203)
/** 16/7/24  DCL        VAR(&*XT2H) TYPE(*CHAR) LEN(230) VALUE(' ')**/

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST571')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))

/*                                                                   */
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKLBL' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKLBLL1' 'WRKLBL' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKFIL' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKAUD' &MBR1)
             OVRDBF     FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKLBLL1) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKFIL) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKAUD) MBR(&MBR1)
/**SCR01:    CALL       PGM(SST571) PARM(&INNBR &STRNUM &MSGSRC +
                          &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 +
                          &*XT2H &CANCOD)                        ****/
 SCR01:      CALL       PGM(SST571) PARM(&INNBR &STRNUM &MSGSRC +
                          &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 +
                           &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
             CALL       PGM(SST951) PARM(&MSGSRC &MSGTYP &SCH &REFSRC +
                          &MSGTX1 &MSGTX2)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKLBLL1' &MBR1)
             CALL       ZAPMBR ('WRKLBL' &MBR1)
             CALL       ZAPMBR ('WRKFIL' &MBR1)
             CALL       ZAPMBR ('WRKAUD' &MBR1)

 ENDALL:     ENDPGM
