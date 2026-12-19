 /*==================================================================*/
 /*  Program Name :  ARR959CL                                        */
 /*  Created On   :  04/10/2002                                      */
 /*  Created By   :  Chua Ee Shan                                    */
 /*  Description  :  Customer Account Details Analysis CL            */
 /*                  (Selection Allowed)                             */
 /*==================================================================*/
             PGM

             DCL        VAR(&XSEL) TYPE(*CHAR) LEN(1) VALUE('Y')

             CALL       PGM(ARR960) PARM(&XSEL)

             ENDPGM
