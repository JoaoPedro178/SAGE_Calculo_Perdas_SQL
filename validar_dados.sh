#!/bin/bash

CAMINHO_RESULTADO="/home/celeo/CELEO/calculo-perdas_SQL/RESULT/2025-03_data-results.csv"

awk -F, '{print $2}' configuracao-linhas.csv | xargs -i bash -c "grep '{}' $CAMINHO_RESULTADO | wc -l" | nl

