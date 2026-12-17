             PGM       (&FILE &MEMBER)
             DCL        &FILE   *CHAR 8
             DCL        &MEMBER *CHAR 8
             DCL        &CTR    *DEC (2 0) VALUE(0)

AGN:         RMVM       FILE(&FILE) MBR(&MEMBER)
             MONMSG     CPF7310 EXEC(DO)
                CHKOBJ     OBJ(&FILE) OBJTYPE(*FILE) MBR(&MEMBER)
                MONMSG     CPF9815 EXEC(GOTO END)
                MONMSG     CPF9899
                GOTO       TRYAGN
                ENDDO

             GOTO       END

TRYAGN:      CHGVAR     &CTR (&CTR + 1)
             IF        (&CTR *LT 7) THEN(GOTO AGN)

/*  MAKE ONE LAST TRY, BUT DO NOT MONITOR ANY MESSAGES, IF IT    */
/*  IS UNSUCCESSFUL, MAKE THE OPERATOR RESPOND                   */

             RMVM       FILE(&FILE) MBR(&MEMBER)

END:         ENDPGM
