#!/bin/bash

python "/home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas-para-csv_py2.py"
bash "/home/celeo/CELEO/calculo-perdas_SQL/coleta_bh_chave.sh"

CAMINHO_CONFIGURACAO_LINHAS="/home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas-com-bh_chave.csv"
CAMINHO_RESULTADO="/home/celeo/CELEO/calculo-perdas_SQL/RESULT/2024-11_data-results.csv"
CONFIGURACAO_LINHAS=$(tail -n +2 ${CAMINHO_CONFIGURACAO_LINHAS} | sed 's/\r$//')

#CONTADOR="0"

printf "" > "${CAMINHO_RESULTADO}"

while IFS="," read -r concessao nome subestacao_A subestacao_B tensao_nominal ponto_potencia_A bh_chave_potencia_A ponto_potencia_B bh_chave_potencia_B
do
	#clear
	#CONTADOR=$(echo "$CONTADOR + 1" | bc)
	echo "$ponto_potencia_A,$ponto_potencia_B"
	#echo ""
	#echo "$CONTADOR de $(echo $(wc -l ${CAMINHO_CONFIGURACAO_LINHAS} | cut -f1 -d' ') -1 | bc)"
	
	psql -U postgres -d bhceleo_rtnp_sage -c "\COPY (\
	SELECT 	'$concessao' AS concessao,\
		'$nome' AS nome,\
		'$subestacao_A' AS subestacao_A,\
		'$subestacao_B' AS subestacao_B,\
		A.hora::timestamp,\
		ROUND(A.valor::numeric, 2) AS potencia_A,\
		ROUND(B.valor::numeric, 2) AS potencia_B\
	FROM (\
		SELECT date_trunc('hour', bh_dthr) as hora, AVG(valor) AS valor\
		FROM pas_h\
		WHERE bh_chave = $bh_chave_potencia_A\
		AND bh_dthr >= '2024-11-01 00:00:00-03'\
		AND bh_dthr <= '2024-11-30 23:59:59-03'\
		GROUP BY hora\
		ORDER BY hora\
	) A\
	LEFT JOIN (\

		SELECT date_trunc('hour', bh_dthr) as hora, AVG(valor) AS valor\
		FROM pas_h\
		WHERE bh_chave = $bh_chave_potencia_B\
		AND bh_dthr >= '2024-11-01 00:00:00-03'\
		AND bh_dthr <= '2024-11-30 23:59:59-03'\
		GROUP BY hora\
		ORDER BY hora\
	) B\
	ON B.hora = A.hora) to PROGRAM 'cat >>${CAMINHO_RESULTADO}' WITH DELIMITER ',';"

	#exit

done <<< "$CONFIGURACAO_LINHAS"

sed -i 's/\\t\\t//' "${CAMINHO_RESULTADO}"

