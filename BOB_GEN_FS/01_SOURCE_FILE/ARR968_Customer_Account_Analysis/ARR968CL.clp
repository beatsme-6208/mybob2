 /********************************************************************/
 /*  Program Name  :  ARR968CL                                       */
 /*  Created On    :  16/10/2002                                     */
 /*  Created By    :  Chua Ee Shan                                   */
 /*  Description   :  Customer Account Analysis CL                   */
 /********************************************************************/
             PGM

             DCL        VAR(&XSEL) TYPE(*CHAR) LEN(1) VALUE('Y')

             CALL       PGM(ARR969) PARM(&XSEL)

             ENDPGM
