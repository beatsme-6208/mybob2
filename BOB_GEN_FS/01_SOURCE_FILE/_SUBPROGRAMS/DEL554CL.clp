    * SOURCE PLACEHOLDER -- Read live from IBM i (BIBASSRC/MMSRC/DEL554CL)
     * DEL554CL: Calls DEL554 and DEL513JQ (MMSRC)
              PGM        PARM(&TXN#)
              DCL        VAR(&USENUM) TYPE(*DEC) LEN(6 0) VALUE(0)
              DCL        VAR(&TXN#) TYPE(*DEC) LEN(8 0)
              CALL       PGM(DEL554) PARM(&TXN# &USENUM)
              IF         COND(&USENUM *NE 0) THEN(DO)
              CALL       PGM(DEL513JQ) PARM(&USENUM)
              ENDDO
              ENDPGM
