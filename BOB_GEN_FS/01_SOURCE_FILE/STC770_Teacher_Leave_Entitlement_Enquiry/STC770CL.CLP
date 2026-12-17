/*===================================================================*/
/* Date     Name       Description                                   */
/* 140916   TAYLH      Add Start YM                                  */
/*===================================================================*/
             PGM

             DCL        VAR(&TCHR#) TYPE(*DEC) LEN(5 0) VALUE(99999)
             DCL        VAR(&LTYPE) TYPE(*CHAR) LEN(2) VALUE('MC')
             DCL        VAR(&WESYM) TYPE(*DEC) LEN(6 0)

/*===================================================================*/
/* Call Enquiry Program                                              */
/*===================================================================*/

             CALL       PGM(STC770) PARM(&TCHR# &WESYM &LTYPE)

 END:        ENDPGM
