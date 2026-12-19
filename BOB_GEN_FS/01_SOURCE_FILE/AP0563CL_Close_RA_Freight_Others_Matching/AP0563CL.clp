/*********************************************************************/
/** Program Name : AP0563CL                                         **/
/** Created On   : 10/06/2016                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : AP Freight RA Matching - Force Close RA CLP      **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*******************************/
             /** to add work files members **/
             /*******************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDEP' &MBR)
             OVRDBF     FILE(WRKDEP) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(AP0563)

             /**********************/
             /** to delete member **/
             /**********************/
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDEP' &MBR)

 END:        ENDPGM
