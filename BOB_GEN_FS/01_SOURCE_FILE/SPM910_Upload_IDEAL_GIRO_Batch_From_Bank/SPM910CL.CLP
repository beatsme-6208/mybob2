/*===================================================================*/
/*  Program     : SPM910CL                                          */
/*  Created By  : TeeCH                                              */
/*  Created Date: 09/03/2006                                         */
/*  Modified    : Upload GIRO Return File From                       */
/*                /DATA/GIRO_YMS/DEV/RETURN (DEV)                    */
/*                /DATA/GIRO_YMS/YMS/RETURN (DEV)                    */
/*                                                                   */
/*===================================================================*/
             PGM
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&VDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&BTCH#) TYPE(*DEC) LEN(5 3)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2) VALUE(' ')

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&ERR) TYPE(*CHAR) LEN(60)
             DCL        VAR(&FLG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XDOCM) TYPE(*CHAR) LEN(50)
             DCL        VAR(&IDATEC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&DOC) TYPE(*CHAR) LEN(4) VALUE('.TXT')
             DCL        VAR(&DOCFR) TYPE(*CHAR) LEN(90)
             DCL        VAR(&DOCTO) TYPE(*CHAR) LEN(90)

 /* Call screen to input eDDA Creatuin Date  */

 SCREEN1:    CALL       PGM(SPM910) PARM(&BTCH# &SDATE &VDATE +
                          &CANCOD &ERR)

             IF         COND(&CANCOD *EQ 'KA') THEN(GOTO CMDLBL(END))
  /*--------------------------------------------------------------*/
  /*    Set up path to upload file from server to I-Series        */
  /*--------------------------------------------------------------*/
             CHGVAR     VAR(&CTLQS) VALUE(8277)

             CHGVAR     VAR(&IDATEC) VALUE(&SDATE)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&XDOCM) VALUE(&CTLQDS)
             CHGVAR     VAR(&XDOCM) VALUE(&XDOCM |< &IDATEC)
             CHGVAR     VAR(&XDOCM) VALUE(&XDOCM |< &DOC)

             CPYFRMIMPF FROMSTMF(&XDOCM) TOFILE(SIBGRT) +
                          RCDDLM(*CRLF) STRDLM(*NONE) +
                          RMVBLANK(*NONE) FLDDLM(*TAB)

             MONMSG     MSGID(CPF2817)
             MONMSG     MSGID(CPF0001) EXEC(DO)
             CHGVAR     VAR(&ERR) VALUE('Upload GIRO IBG Return File +
                          Not Found/Unsuccessful,Pls check !')
             CHGVAR     VAR(&FLG) VALUE('N')
             GOTO       CMDLBL(END)
             ENDDO

             CALL       PGM(SPM909)

             CHGVAR     VAR(&ERR) VALUE('Upload GIRO IBG Return File +
                          Successful !')
             CHGVAR     VAR(&FLG) VALUE('Y')
  /*--------------------------------------------------------------*/
  /*    Set up path to upload file from server to I-Series(BACKUP)*/
  /*--------------------------------------------------------------*/
             CHGVAR     VAR(&CTLQS) VALUE(8277)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&DOCFR) VALUE(&CTLQDS)

             CHGVAR     VAR(&CTLQS) VALUE(8275)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&DOCTO) VALUE(&CTLQDS)

             CHGVAR     VAR(&DOCFR) VALUE(&DOCFR |< &IDATEC)
             CHGVAR     VAR(&DOCFR) VALUE(&DOCFR |< &DOC)
             CHGVAR     VAR(&DOCTO) VALUE(&DOCTO |< &IDATEC)
             CHGVAR     VAR(&DOCTO) VALUE(&DOCTO |< &DOC)
             CPY        OBJ(&DOCFR) TOOBJ(&DOCTO) REPLACE(*YES)

             GOTO       CMDLBL(SCREEN1)

 END:        ENDPGM
