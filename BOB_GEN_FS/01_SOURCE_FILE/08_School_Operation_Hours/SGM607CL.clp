/*===================================================================*/
             PGM
             DCL        VAR(&STR)  TYPE(*DEC) LEN(3) VALUE(0)
             DCL        VAR(&STRD) TYPE(*DEC) LEN(8) VALUE(0)

/*===================================================================*/
/*  School Opening Hours Maintenance                                 */
/*===================================================================*/

             CALL       PGM(SGM607) PARM(&STR &STRD)
 END:        ENDPGM