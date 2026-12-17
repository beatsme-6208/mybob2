/*===================================================================*/
/** Program Name : ECM615CL                                         **/
/** Created On   : 01/03/2010                                       **/
/** Created By   : Janice Tay                                       **/
/** Description  : Upd MKTCID Sts/ECMMBR from Host Mtd Prog  CLP    **/
/**-----------------------------------------------------------------**/
/** Date     Name     Description                                   **/
/** 050122   TAYLH    Chg file name for new eshop *RKWCD ->*RKMCD   **/
/**-----------------------------------------------------------------**/
/*********************************************************************/
             PGM        PARM(&MBRSHP &SRCETP &CUSTTP &MBRREF)

             /*********************************/
             /** to declare program variables **/
             /*********************************/
             DCL        VAR(&MBRSHP) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&SRCETP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CUSTTP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&MBRREF) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&ECMYN) TYPE(*CHAR) LEN(80)
             DCL        VAR(&WCDYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

             /*********************************************/
             /** to check whether e-commerce is activated **/
             /*********************************************/
             CHGVAR     VAR(&CTLQS) VALUE(0185)
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&ECMYN) VALUE(&CTLQAL)

             /***************************/
             /** to add *rkwcd member  **/
             /***************************/
             IF         COND(&ECMYN *EQ 'Y') THEN(DO)
             CALL       PGM(MBRGET) PARM(&MBR)
 /** 050122  CALL       PGM(ADDMBR) PARM('*RKWCD' &MBR)       ***/
 /** 050122  OVRDBF     FILE(*RKWCD) MBR(&MBR)                ***/
             CALL       PGM(ADDMBR) PARM('WRKMCD' &MBR)
             OVRDBF     FILE(WRKMCD) MBR(&MBR)
             ENDDO      /** &ecmyn *eq 'y' **/

             /********************************************************/
             /** to write/update mktcid/ecmmbr from host maint pgms **/
             /********************************************************/
             CALL       PGM(ECM615) PARM(&MBRSHP &SRCETP &CUSTTP +
                          &MBRREF &ECMYN &WCDYN)

             /********************************************************/
             /** to write changes to mqm for citizenship 1/2/3 only **/
             /********************************************************/
             IF         COND(&WCDYN *EQ 'Y') THEN(DO)

             CALL       PGM(ECM684)

 /** 050122  CALL       PGM(MQM611)                          ***/
             CALL       PGM(MQM811)
             ENDDO      /** &wcdyn *eq 'y' **/

             /*****************************/
             /** to delete *rkwcd member **/
             /*****************************/
             IF         COND(&ECMYN *EQ 'Y') THEN(DO)
 /** 050122  CALL       PGM(ZAPMBR) PARM('*RKWCD  ' &MBR)    **/
             CALL       PGM(ZAPMBR) PARM('WRKMCD  ' &MBR)
             ENDDO      /** &ecmyn *eq 'y' **/

             ENDPGM
