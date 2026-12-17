/*===================================================================*/
/*  Program     : SPM887CL                                          */
/*  Created By  : TeeCH                                              */
/*  Created Date: 10/10/05                                           */
/*  Modified    :                                                    */
/*                                                                   */
/*===================================================================*/
             PGM
             DCL        VAR(&IDATE) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&IDATEC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2) VALUE(' ')

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

 /* Call screen to input eDDA Creatuin Date  */

             CALL       PGM(SPM887) PARM(&IDATE &CANCOD)


 END:        ENDPGM
