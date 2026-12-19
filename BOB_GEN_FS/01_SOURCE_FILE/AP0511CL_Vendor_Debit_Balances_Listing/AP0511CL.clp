             PGM

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('VDR_CR_LST')
             CALL       SBMPGM ('AP0511JQ')
/*           CALL       MSGJOBQ 'VDR_CR_LST'*/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
