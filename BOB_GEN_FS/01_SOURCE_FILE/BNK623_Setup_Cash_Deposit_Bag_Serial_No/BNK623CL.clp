 /*********************************************************************/
 /** Program Name : BNK623CL                                         **/
 /** Created On   : 26/11/2020                                       **/
 /** Created By   : Chua Ee Shan                                     **/
 /** Description  : Setup Bank Cash Deposit Bag Serial No. CLP       **/
 /*********************************************************************/
              PGM

              DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE('S')
              DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
              DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
              DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
              DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')
              DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

              /********************************/
              /** retrieve user access level **/
              /********************************/
              RTVUSRPRF  RTNUSRPRF(&USER)
              CALL       PGM(GETUSR) PARM('CSH' &USER &LVL &INNBR +
                           &LEVEL &TITLE &CANCOD)
              IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))

              /********************************************/
              /** setup bank cash deposit bag serial no. **/
              /********************************************/
              CALL       PGM(BNK623)

 END:         ENDPGM
