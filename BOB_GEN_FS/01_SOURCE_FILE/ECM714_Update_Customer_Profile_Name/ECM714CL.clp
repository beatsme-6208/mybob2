/*********************************************************************/
/** Program Name : ECM714CL                                         **/
/** Created On   : 11/06/2019                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Update Customer Profile Name Only CLP            **/
/*********************************************************************/
/** Modified On  : 20/12/2021                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to cater new eshop                               **/
/*********************************************************************/
             PGM

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&ECMYN) TYPE(*CHAR) LEN(80)
             DCL        VAR(&WCMYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

             /**********************************************/
             /** to check whether e-commerce is activated **/
             /**********************************************/
             CHGVAR     VAR(&CTLQS) VALUE(0185)
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&ECMYN) VALUE(&CTLQAL)

             /************************************/
             /** to add wrkmcm & wrkmcd members **/
             /************************************/
             IF         COND(&ECMYN *EQ 'Y') THEN(DO)
             CALL       PGM(MBRGET) PARM(&MBR)
/**          CALL       PGM(ADDMBR) PARM('WRKWCM' &MBR) +
             OVRDBF     FILE(WRKWCM) MBR(&MBR)          +
             CALL       PGM(ADDMBR) PARM('WRKWCD' &MBR) +
             OVRDBF     FILE(WRKWCD) MBR(&MBR)          **/
             CALL       PGM(ADDMBR) PARM('WRKMCM' &MBR)
             OVRDBF     FILE(WRKMCM) MBR(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKMCD' &MBR)
             OVRDBF     FILE(WRKMCD) MBR(&MBR)
             ENDDO      /** &ecmyn *eq 'y' **/

             /******************************************/
             /** to update customer profile name only **/
             /******************************************/
             CALL       PGM(ECM714) PARM(&ECMYN &WCMYN)

             /********************************************************/
             /** to write changes to mqm for citizenship 1/2/3 only **/
             /********************************************************/
             IF         COND(&WCMYN *EQ 'Y') THEN(DO)

             CALL       PGM(ECM684)

/***         CALL       PGM(MQM610) +
             CALL       PGM(MQM611) ***/
             CALL       PGM(MQM810)
             CALL       PGM(MQM811)
             ENDDO      /** &wcmyn *eq 'y' **/

             /***************************************/
             /** to delete wrkmcm & wrkmcd members **/
             /***************************************/
             IF         COND(&ECMYN *EQ 'Y') THEN(DO)
/***         CALL       PGM(ZAPMBR) PARM('WRKWCM  ' &MBR) +
             CALL       PGM(ZAPMBR) PARM('WRKWCD  ' &MBR) ***/
             CALL       PGM(ZAPMBR) PARM('WRKMCM  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKMCD  ' &MBR)
             ENDDO      /** &ecmyn *eq 'y' **/

             ENDPGM
