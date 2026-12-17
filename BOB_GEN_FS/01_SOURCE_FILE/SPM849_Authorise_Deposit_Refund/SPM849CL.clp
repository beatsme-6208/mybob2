/*===================================================================*/
/*  Date     Name     Description                                    */
/*===================================================================*/
             PGM

             DCL        &MBR1   *CHAR 8

/*  SET UP FILES FOR SCHOOL AUDIT UPDATE                       */

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKPAY' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKPAYL1' 'WRKPAY' &MBR1)
             OVRDBF     FILE(WRKPAY) MBR(&MBR1)
             OVRDBF     FILE(WRKPAYL1) MBR(&MBR1)

             CALL       PGM(SPM849)
             DLTOVR     FILE(WRKPAYL1)
             DLTOVR     FILE(WRKPAY)
             CALL       ZAPMBR ('WRKPAYL1' &MBR1)
             CALL       ZAPMBR ('WRKPAY' &MBR1)

 ENDALL:     ENDPGM
