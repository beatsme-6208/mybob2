/*===================================================================*/
             PGM

             DCL        VAR(&CLASS)   TYPE(*DEC) LEN(8 0)
             DCL        VAR(&MTDFLG) TYPE(*CHAR) LEN(1) VALUE('M')

/*===================================================================*/
/* Call Student Class Enquiry Program                            */
/*===================================================================*/

             CALL       PGM(SGM601) PARM(&CLASS &MTDFLG)

 END:        ENDPGM
