/*===================================================================*/
/*  Program     :  SST938CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  27 Apr 2012                                       */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

 SCREEN1:    CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKLBL' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKLBLL1' 'WRKLBL' &MBR1)
             OVRDBF     FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKLBLL1) MBR(&MBR1) SHARE(*YES)

             CALL       PGM(SST938)

   /* Clear work file and return to main menu */
             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKLBLL1' &MBR1)
             CALL       ZAPMBR ('WRKLBL' &MBR1)

 END:        ENDPGM
