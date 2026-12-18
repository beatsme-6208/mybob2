/*********************************************************************/
/** Program Name : BCP004CL                                         **/
/** Created On   : 19/08/2021                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : BCP System Activation Batch Inquiry CLP          **/
/*********************************************************************/
             PGM

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1) VALUE('I')

             /*************************************************/
             /** to call bcp system activation batch inquiry **/
             /*************************************************/
             CALL       PGM(BCP004) PARM(&BATCH &TYPE)

             ENDPGM
