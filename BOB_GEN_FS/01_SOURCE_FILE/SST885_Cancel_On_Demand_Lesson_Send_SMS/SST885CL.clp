/*===================================================================*/
/*  Program     :  SST885CL                                          */
/*                 This is program is to cancel on demand lesson and */
/*                 send sms                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  20 Jan 2010                                       */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&WMTNUM) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

             CALL       PGM(SST887) PARM(&WMTNUM &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO END)

 SCREEN1:    CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSSN' &MBR1)
             OVRDBF     FILE(WRKSSN) MBR(&MBR1)

             CALL       PGM(SST885) PARM(&WMTNUM &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(DO)
   /* Clear work file and return to main menu */
             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSSN' &MBR1)
             GOTO CMDLBL(END)
             ENDDO

             IF         COND(&WMTNUM *EQ 12) THEN(DO)
             CALL       PGM(SST884CL) PARM(&WMTNUM &MBR1)
             ENDDO

             IF         COND(&WMTNUM *EQ 13) THEN(DO)
             CALL       PGM(SST886CL) PARM(&WMTNUM &MBR1)
             ENDDO

   /* Clear work file and return to main menu */
             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSSN' &MBR1)
             GOTO CMDLBL(SCREEN1)
 END:        ENDPGM
