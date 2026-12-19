/*********************************************************************/
/*  Modified On  :  14/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             /* CL TO DO THE MATCHING PROCESS */
             PGM

             DCL        VAR(&WSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&NUMBER) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             RTVJOBA    JOB(&WSID)
             CHGVAR     VAR(&NUMBER) VALUE(00001)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(OKAY01) PARM(&NUMBER 'CAN APTMTCH BE +
                          RUN.................' 'N')
   /*******  CALL       PGM(APT004)   *********/
             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(APT001) +
                          PARM('N' &VENTYP &WSID))
             ELSE       CMD(CALL PGM(APT001) PARM('N' &VENTYP &FWSID))

 END:        ENDPGM
