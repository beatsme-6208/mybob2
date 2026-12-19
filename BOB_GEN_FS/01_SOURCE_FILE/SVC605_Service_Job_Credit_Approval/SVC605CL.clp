/*********************************************************************/
/** Program Name : SVC605CL                                         **/
/** Created On   : 03/06/2010                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Service Job Credit Approval CLP                  **/
/*********************************************************************/
             PGM        PARM(&ACCGRP)

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&ACCGRP) TYPE(*CHAR) LEN(1)

             /*********************************/
             /** service job credit approval **/
             /*********************************/
             CALL       PGM(SVC605) PARM(&ACCGRP)

 END:        ENDPGM
