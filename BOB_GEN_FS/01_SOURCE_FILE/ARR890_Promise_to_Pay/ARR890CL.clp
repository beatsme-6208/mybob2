             PGM

             DCL        &USER#  *DEC (5 0)
             DCL        &USER   *CHAR 30
             DCL        &LVL   *CHAR 1    VALUE('A')
             DCL        &CMD   *CHAR 1
             DCL        &VAL   *CHAR 1
             DCL        &INV  *DEC  8
             DCL        &CUST  *DEC  9
             DCL        &CMDKEY  *CHAR  2

 /*  User I.D.              */

             CALL      ARR015 (&LVL &USER &USER# &CMD &VAL)
 /*                         */

             IF         COND(&CMD *EQ '1') THEN(GOTO CMDLBL(END))

 AGAIN:      IF         COND(&CMD *NE '1') THEN(DO)
             CALL       (ARR891) (&INV &CUST &CMDKEY)
             ENDDO

             IF         COND(&CMDKEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       (ARR890) (&USER# &CUST &INV)

             GOTO CMDLBL(AGAIN)

 END:        ENDPGM
