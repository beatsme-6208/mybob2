/* SST921CL - Student Product For IU Generation CL              */
             PGM
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CIUB#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)

             CALL       PGM(SST921) PARM(&INNBR &CIUB# &CMDKEY)

 END:        ENDPGM