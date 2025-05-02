#!/bin/bash

CAMINHO_APLICACAO="/home/celeo/CELEO/calculo-perdas_SQL/"

python "${CAMINHO_APLICACAO}configuracao-linhas-para-csv_py2.py"
bash "${CAMINHO_APLICACAO}coleta_bh_chave.sh"

CAMINHO_CONFIGURACAO_LINHAS="${CAMINHO_APLICACAO}configuracao-linhas-com-bh_chave.csv"
CAMINHO_RESULTADO="${CAMINHO_APLICACAO}RESULT/2025-03_data-results.csv"
CONFIGURACAO_LINHAS=$(tail -n +2 ${CAMINHO_CONFIGURACAO_LINHAS} | sed 's/\r$//')

printf "" > "${CAMINHO_RESULTADO}"

clear

while IFS="," read -r concessao nome subestacao_A subestacao_B tensao_nominal ponto_potencia_A bh_chave_potencia_A ponto_potencia_B bh_chave_potencia_B
do
	echo "$concessao ${tensao_nominal}V: $subestacao_A <- $subestacao_B"
	
	psql -U postgres -d bhceleo_rtnp_sage -c "\COPY (\
	SELECT 	'$concessao' AS concessao,\
		'$nome' AS nome,\
		'$subestacao_A' AS subestacao_A,\
		'$subestacao_B' AS subestacao_B,\
		A.hora::timestamp,\
		ROUND(A.valor::numeric, 2) AS potencia_A,\
		ROUND(B.valor::numeric, 2) AS potencia_B\
	FROM (\
		SELECT bh_dthr as hora, AVG(valor) AS valor\
		FROM pas_h\
		WHERE bh_chave = $bh_chave_potencia_A\
			AND bh_dthr >= '2025-03-01 00:00:00-03'\
			AND bh_dthr <= '2025-03-31 23:59:59-03'\
			AND bh_dthr = time_bucket('1 hour', bh_dthr)\
		GROUP BY hora\
		ORDER BY hora\
	) A\
	LEFT JOIN (\

		SELECT bh_dthr as hora, AVG(valor) AS valor\
		FROM pas_h\
		WHERE bh_chave = $bh_chave_potencia_B\
			AND bh_dthr >= '2025-03-01 00:00:00-03'\
			AND bh_dthr <= '2025-03-31 23:59:59-03'\
			AND bh_dthr = time_bucket('1 hour', bh_dthr)\
		GROUP BY hora\
		ORDER BY hora\
	) B\
	ON B.hora = A.hora) to PROGRAM 'cat >>${CAMINHO_RESULTADO}' WITH DELIMITER ',';"

done <<< "$CONFIGURACAO_LINHAS"

sed -i 's/\\t\\t//' "${CAMINHO_RESULTADO}"

