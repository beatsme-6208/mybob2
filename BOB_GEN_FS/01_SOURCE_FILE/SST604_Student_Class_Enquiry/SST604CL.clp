/*===================================================================*/
             PGM

             DCL        VAR(&STUDENT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLASS)   TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STARTDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&MTDFLG) TYPE(*CHAR) LEN(1) VALUE('M')

/*===================================================================*/
/* Call Student Class Enquiry Program                            */
/*===================================================================*/

             CALL       PGM(SST604) PARM(&STUDENT &CLASS &STARTDT +
                          &MTDFLG)

 END:        ENDPGM