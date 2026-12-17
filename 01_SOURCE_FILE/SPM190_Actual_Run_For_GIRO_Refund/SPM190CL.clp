/*===================================================================*/
/*  Program     :  SPM190CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  14/09/2020                                        */
/*                                                                   */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&KEY1)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&QPWQDT) TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&CPWQDT) TYPE(*CHAR) LEN(8)
             DCL        VAR(&BCH)    TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

/*                                                                   */
             CALL       PGM(SPM190) PARM(&KEY1 &QPWQDT)
/*                                                                   */
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             GOTO CMDLBL(END)
             ENDDO

             CHGVAR     VAR(&CPWQDT) VALUE(&QPWQDT)

             SBMJOB     CMD(CALL PGM(SPM190JQ) PARM(&CPWQDT))
/*                                                                   */
/*                                                                   */
 END:        ENDPGM
