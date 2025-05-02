import json
import csv
import io
from collections import OrderedDict

configuracoes_linhas_json="/home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas.json"
configuracoes_linhas_csv="/home/celeo/CELEO/calculo-perdas_SQL/configuracao-linhas.csv"

with io.open(configuracoes_linhas_json, "r") as configuracao_linhas_json:
    with io.open(configuracoes_linhas_csv, "wb") as configuracao_linhas_csv:
        conteudo_linhas = configuracao_linhas_json.read()
        linhas_objeto_json = json.loads(conteudo_linhas, object_pairs_hook=OrderedDict)
        atributos_configuracao_linhas = [atributo for atributo in linhas_objeto_json[0]]
        escritor_csv = csv.DictWriter(configuracao_linhas_csv, fieldnames=atributos_configuracao_linhas)
        escritor_csv.writeheader()
        escritor_csv.writerows(linhas_objeto_json)


