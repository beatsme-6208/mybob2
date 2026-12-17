             PGM        PARM(&FILE &PFILE &MEMBER)
             DCL        &FILE   *CHAR 8
             DCL        &PFILE  *CHAR 8
             DCL        &MEMBER *CHAR 8
             DCL        &CTR    *DEC (2 0) VALUE(0)

/*  TRY AND ADD THE MEMBER, IF IT ALREADY EXISTS, THEN BYPASS    */
/*  STEP.  IF IT CANNOT ADD BECAUSE THE FILE IS IN USE OR BUSY   */
/*  THEN TRY AGAIN, BUT ONLY TRY 8  TIMES, NOTE THAT THE TIME-   */
/*  OUT PERIOD IS 30 SECONDS                                     */

                        /* CPF7306  NOT ADDED     */
                        /* CPF9815  NOT FOUND     */
                        /* CPF9899  ERROR ON CMD  */

AGN:         ADDLFM     FILE(&FILE) MBR(&MEMBER) DTAMBRS((&PFILE +
                          (&MEMBER)))
             MONMSG     CPF7306 EXEC(DO)
                CHKOBJ     OBJ(&FILE) OBJTYPE(*FILE) MBR(&MEMBER)
                MONMSG     (CPF9815 CPF9899) EXEC(GOTO TRYAGN)
                ENDDO
             GOTO       END

TRYAGN:      CHGVAR     &CTR (&CTR + 1)
             IF        (&CTR *LT 7) THEN(GOTO AGN)

/*  MAKE ONE LAST TRY, BUT DO NOT MONITOR ANY MESSAGES, IF IT    */
/*  IS UNSUCCESSFUL, MAKE THE OPERATOR RESPOND                   */

             ADDLFM     FILE(&FILE) MBR(&MEMBER) DTAMBRS((&PFILE +
                          (&MEMBER)))

END:         ENDPGM
