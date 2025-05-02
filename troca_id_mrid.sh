#!/bin/bash

for linha in $(cat /home/celeo/CELEO/calculo-perdas_SQL/nad_mrid); do
	ID_MEDIDA=$(cut -d, -f1 <<<$linha)
	MRID_MEDIDA=$(cut -d, -f2 <<<$linha)
	sed -i -e s/\"$ID_MEDIDA\",/\"$MRID_MEDIDA\",/g -e s/\"$ID_MEDIDA\"/\"$MRID_MEDIDA\"/g -e s///g /home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas.json
done
