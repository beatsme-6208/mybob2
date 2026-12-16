/*===================================================================*/
             PGM
             DCL        VAR(&XGBNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&XGBSBS) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&XGBCAT) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&XGBSCT) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&XGBDSC) TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*   Call program                                                    */
/*===================================================================*/
             CALL       PGM(SGM539) PARM(&XGBNUM &XGBSBS &XGBCAT +
                          &XGBSCT &XGBDSC)

 END:        ENDPGM
