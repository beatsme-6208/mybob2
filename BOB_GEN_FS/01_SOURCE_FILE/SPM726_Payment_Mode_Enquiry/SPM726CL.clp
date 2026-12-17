/*===================================================================*/
             PGM

             DCL        VAR(&STUD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TYPE)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REF#)  TYPE(*CHAR) LEN(16)

/*===================================================================*/
/* Call Payment Mode Enquiry Program                            */
/*===================================================================*/

             CALL       PGM(SPM726) PARM(&STUD# &TYPE &REF#)

 END:        ENDPGM
