/*===================================================================*/
/*  Program     :  SPM088CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  14/09/2011                                        */
/*                                                                   */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&FCHQ#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&LCHQ#) TYPE(*DEC) LEN(6 0)

/*                                                                   */
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKPAY' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKPAYL1' 'WRKPAY' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKOPN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKOPNL2' 'WRKOPN' &MBR1)
             OVRDBF     FILE(WRKPAY) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKPAYL1) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKOPN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKOPNL2) MBR(&MBR1) SHARE(*YES)
/*                                                                   */
             CALL       PGM(SPM091) PARM(&FCHQ# &LCHQ#)
             OPNQRYF    FILE((WRKOPN)) KEYFLD((AINOTE) (AIPONO))  +
                          OPNID(WRKOPN1)
             CALL       PGM(SPM088) PARM(&KEY1 &FCHQ# &LCHQ#)
             CLOF       OPNID(WRKOPN1)
/*                                                                   */
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             GOTO CMDLBL(END)
             ENDDO
/*                                                                   */
             OVRPRTF    FILE(SPM089IP) DEVTYPE(*AFPDS) PAGESIZE(100) +
                          OVRFLW(80) FORMTYPE(OCBC) HOLD(*YES) +
                          SAVE(*YES)
             OVRPRTF    FILE(SPM089I2) DEVTYPE(*AFPDS) PAGESIZE(100) +
                          OVRFLW(80) FORMTYPE(OCBC) HOLD(*YES) +
                          SAVE(*YES)

             CALL       PGM(SPM089) PARM(&FCHQ# &LCHQ#)

/* Clear work file  */
/*                                                                   */
 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKOPNL2' &MBR1)
             CALL       ZAPMBR ('WRKOPN' &MBR1)
             CALL       ZAPMBR ('WRKPAYL1' &MBR1)
             CALL       ZAPMBR ('WRKPAY' &MBR1)
             ENDPGM
