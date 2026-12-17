/*===================================================================*/
             PGM
             DCL        VAR(&XMEM#) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&CRTFLG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XCS#) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&MOD) TYPE(*CHAR) LEN(3)

/*===================================================================*/
/*   Call program                                                    */
/*===================================================================*/
             CALL       PGM(ECM611) PARM(&XMEM# &CRTFLG &XCS# &MOD)

 END:        ENDPGM
