/*********************************************************************/
/*  Program Name : AP0829CL                                          */
/*  Created On   : 27/04/2009                                        */
/*  Created By   : Chua Ee Shan                                      */
/*  Description  : Vendor's Bank Details Enquiry CLP                 */
/*********************************************************************/
             PGM

             DCL        VAR(&VENDOR) TYPE(*DEC) LEN(6 0)

             CALL       PGM(AP0829) PARM(&VENDOR)

             ENDPGM
