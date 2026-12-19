/*********************************************************************/
/** Program Name : ARR512CL                                         **/
/** Created On   : 26/02/2010                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : CONREF Details Maintenance CLP                   **/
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

             /**************************/
             /** to add wrkmcm member **/
             /**************************/
             IF         COND(&ECMYN *EQ 'Y') THEN(DO)
             CALL       PGM(MBRGET) PARM(&MBR)
/**          CALL       PGM(ADDMBR) PARM('WRKWCM' &MBR) +
             OVRDBF     FILE(WRKWCM) MBR(&MBR)          **/
             CALL       PGM(ADDMBR) PARM('WRKMCM' &MBR)
             OVRDBF     FILE(WRKMCM) MBR(&MBR)
             ENDDO      /** &ecmyn *eq 'y' **/

             /********************************/
             /** to maintain conref details **/
             /********************************/
             CALL       PGM(ARR512) PARM(&ECMYN &WCMYN)

             /*****************************/
             /** to write changes to mqm **/
             /*****************************/
/**          IF         COND(&WCMYN *EQ 'Y') THEN(CALL PGM(MQM610)) **/
             IF         COND(&WCMYN *EQ 'Y') THEN(CALL PGM(MQM810))

             /*****************************/
             /** to delete wrkmcm member **/
             /*****************************/
/**          IF         COND(&ECMYN *EQ 'Y') THEN(CALL PGM(ZAPMBR) +
                          PARM('WRKWCM  ' &MBR)) **/
             IF         COND(&ECMYN *EQ 'Y') THEN(CALL PGM(ZAPMBR) +
                          PARM('WRKMCM  ' &MBR))

             ENDPGM
