/*===================================================================*/
             PGM

             DCL        VAR(&OGUSNM)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&NGUSNM) TYPE(*CHAR) LEN(8) VALUE(' ')
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE(' ')

/*===================================================================*/
 START:
             CALL       PGM(SGM637) PARM(&OGUSNM &FLAG)
/*           CALL       PGM(SGM637) PARM(&OGUSNM &NGUSNM)    */
/*                                                                   */
 END:        ENDPGM
