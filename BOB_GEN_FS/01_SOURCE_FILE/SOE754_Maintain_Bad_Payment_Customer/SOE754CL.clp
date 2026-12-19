             PGM
             DCL        VAR(&USER) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&CUST) TYPE(*DEC) LEN(9 0)
             DCL        &LVL   *CHAR 1    VALUE('S')
             DCL        &NAME  *CHAR 30
             DCL        &CMD   *CHAR 1
             DCL        &VAL   *CHAR 1

             /*    GET USER NUMBER          */
             CALL      ARR015 (&LVL &NAME &USER &CMD &VAL)

             IF         (&CMD *NE '7')  THEN(GOTO END)
             IF         (&VAL *NE 'Y')  THEN(GOTO END)

             CALL       SOE754 (&USER &CUST)

 END:        ENDPGM
