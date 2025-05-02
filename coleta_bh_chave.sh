#!/bin/bash

CAMINHO_CONFIGURACAO_LINHAS="/home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas.csv"
CAMINHO_RESULTADO="/home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas-com-bh_chave.csv"
CONFIGURACAO_LINHAS=$(tail -n +2 ${CAMINHO_CONFIGURACAO_LINHAS} | sed 's/\r$//')

echo "concessao,nome,subestacao_A,subestacao_B,tensao_nominal,ponto_potencia_A,bh_chave_potencia_A,ponto_potencia_B,bh_chave_potencia_B" > $CAMINHO_RESULTADO

while IFS="," read -r concessao nome subestacao_A subestacao_B tensao_nominal ponto_potencia_A ponto_potencia_B
do

	psql -U postgres -d bhceleo_rtnp_sage -c "\COPY (\
		SELECT '$concessao' as concessao,\
		       '$nome' as nome,\
		       '$subestacao_A' as subestacao_A,\
		       '$subestacao_B' as subestacao_B,\
		       '$tensao_nominal' as tensao_nominal,\
		       TRIM(r.bh_mrid) as ponto_potencia_A,\
		       r.bh_chave as bh_chave_potencia_A,\
		       TRIM(B.bh_mrid) as ponto_potencia_B,\
		       B.bh_chave as bh_chave_potencia_B\
		FROM pas_r r, (SELECT bh_mrid, bh_chave FROM pas_r WHERE TRIM(bh_mrid) = '$ponto_potencia_B') B\
		WHERE TRIM(r.bh_mrid) = '$ponto_potencia_A') to PROGRAM 'cat >>${CAMINHO_RESULTADO}' WITH DELIMITER ',';"

done <<< "$CONFIGURACAO_LINHAS"
