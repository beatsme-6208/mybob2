/*===================================================================*/
/*  Program     :  SST983CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  26 Oct 2017                                       */
/*                                                                   */
/* Date    Name       Description                                    */
/* 041224  TAYLH      Amend logic                                    */
/*===================================================================*/
             PGM

             DCL        VAR(&MSGSRC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MSGTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&REFSRC) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SCH)    TYPE(*DEC) LEN(3 0)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(256)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(203)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST983')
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
             CALL       PGM(ADDMBR) PARM('WRKFIL' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKLBLL1' 'WRKLBL' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKPAY' &MBR1)
             OVRDBF     FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKLBLL1) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKFIL) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKPAY) MBR(&MBR1) SHARE(*YES)
 SCR01:      CALL       PGM(SST983) PARM(&INNBR &STRNUM &MSGSRC +
                          &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2  +
                          &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
             CALL       PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH &REFSRC +
                          &MSGTX1 &MSGTX2)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKLBLL1' &MBR1)
             CALL       ZAPMBR ('WRKLBL' &MBR1)
             CALL       ZAPMBR ('WRKFIL' &MBR1)
             CALL       ZAPMBR ('WRKPAY' &MBR1)

 ENDALL:     ENDPGM
