import json
import csv

with open("./configuracao-linhas.json", "r") as configuracao_linhas_json:
    with open("./configuracao-linhas.csv", "w", newline="") as configuracao_linhas_csv:
        conteudo_linhas = configuracao_linhas_json.read()
        linhas_objeto_json = json.loads(conteudo_linhas)
        atributos_configuracao_linhas = [atributo for atributo in linhas_objeto_json[0]]
        escritor_csv = csv.DictWriter(configuracao_linhas_csv, fieldnames=atributos_configuracao_linhas)
        escritor_csv.writeheader()
        escritor_csv.writerows(linhas_objeto_json)
