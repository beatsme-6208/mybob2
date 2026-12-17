 /*********************************************************************/
 /** Program Name : BNK624CL                                         **/
 /** Created On   : 24/11/2020                                       **/
 /** Created By   : Chua Ee Shan                                     **/
 /** Description  : Change/Void Bank Cash Deposit Bag Serial No. CLP **/
 /*********************************************************************/
              PGM        PARM(&TYPE)

              DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)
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

              /**************************************************/
              /** change/void bank cash deposit bag serial no. **/
              /**************************************************/
              CALL       PGM(BNK624) PARM(&TYPE)

 END:         ENDPGM
