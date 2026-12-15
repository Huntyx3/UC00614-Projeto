from flask import Flask, render_template, request, redirect
import xml.etree.ElementTree as ET
import mysql.connector
from mysql.connector import Error
import os
import unicodedata
from credenciais import ROOT, ROOT_PW


def get_connect(user, password):
    return mysql.connector.connect(
        host="localhost",
        user=user,
        password=password,
        database="db_ecofrota"
    )

def query(sql, params=None):
    resultados = []
    conn = get_connect(ROOT, ROOT_PW)
    try:
        with conn.cursor(dictionary=True) as cursor:
            cursor.execute(sql, params or ())
            resultados = cursor.fetchall() if cursor.with_rows else []
            conn.commit()
    except Error as e:
        print(f"Erro ao inserir os dados: {e}")
    finally:
        conn.close()
    #cursor.close()
    return resultados

def insert(tableName, cols, values):
    conn = get_connect("ROOT", ROOT_PW)
    try:
        with conn.cursor() as cursor:
            placeholders = ",".join(" %s" for _ in values)
            if isinstance(values, list):
                cursor.executemany(f"Insert into {tableName}({",".join(cols)}) VALUES ({placeholders})", values)
            else:
                cursor.execute(f"Insert into {tableName}({",".join(cols)}) VALUES ({placeholders})", values)
            id = cursor.lastrowid
            count = cursor.rowcount
            conn.commit()
    except Error as e:
        print(f"Erro ao inserir os dados: {e}")
    finally:
        conn.close()


                
def lerXML(ficheiro):
    tree = ET.parse(ficheiro)
    root = tree.getroot()
    
    veiculos = []
    
    for item in root:
        veiculo = {}
        for child in item:
            if child.tag == "bateria":
                try:
                    bateria = int(child.text)
                    veiculo["bateria"] = bateria if 0 <= bateria <= 100 else "Fora do intervalo esperado"
                except ValueError: # child.text não é uma string convertível em número
                    veiculo["bateria"] = "NaN"
                except TypeError: # child.text is None
                    veiculo["bateria"] = "N/A"
            elif child.tag == "autonomia":
                try:
                    autonomia = int(child.text)
                    veiculo["autonomia"] = autonomia if autonomia > 0 else "Valor inválido"
                except ValueError: # child.text não é uma string convertível em número
                    veiculo["autonomia"] = "NaN"
                except TypeError: # child.text is None
                    veiculo["bateria"] = "N/A"
            else:
                if child.text is None: # métodos do branch else causam runtime error se child.text is None
                    veiculo[child.tag] = "N/A"
                else:
                    veiculo[child.tag] = " ".join(child.text.split()) if child.text.strip() else "N/A"

        veiculos.append(veiculo)

    return veiculos

BASE_DIR = os.path.abspath(os.path.dirname(__file__))
DB_PATH = os.path.join(BASE_DIR, 'ecofrota.db')

# render_template gerar o html baseado no template
app = Flask(__name__, static_folder = os.path.join(BASE_DIR, "static"), template_folder = os.path.join(BASE_DIR, "templates"))
@app.route("/")
def index ():
    return render_template('index.html')

@app.route("/frota")
def frota ():
      # obter texto no input field "pesquisa"
    pesquisa = request.args.get('pesquisa', "").lower().split()
    disponivelFiltro = request.args.get("disponiveis")
    

    sql = """
        SELECT
            v.id,
            ma.nome_marca AS marca,
            mo.nome_modelo AS modelo,
            mo.autonomia,
            mo.potencia,
            v.cor,
            v.disponibilidade,
            v.bateria,
            v.bateria_saude,
            v.matricula,
            v.imagem
            FROM veiculo v
            INNER JOIN modelo mo
            ON v.id_modelo = mo.id
            INNER JOIN marca ma
            ON mo.id_marca = ma.id
        """

    condicoes = []
    valores = []
 
    for palavra in pesquisa:
        condicoes.append(
            "LOWER(CONCAT(ma.nome_marca, ' ', mo.nome_modelo)) LIKE %s"
        )
        valores.append("%" + palavra + "%")
 
    if disponivelFiltro:
            condicoes.append("v.disponibilidade = %s")
            valores.append("Disponível")
 
    if condicoes:
        sql += " WHERE " + " AND ".join(condicoes)
 
    sql += " ORDER BY v.id"
 
    veiculos = query(sql, tuple(valores))


    return render_template('frota.html', frota = veiculos)

@app.route("/contactos")
def contactos ():
    return render_template('contactos.html')

@app.route("/admin")
def admin():
    veiculos = query("""
        SELECT v.id, ma.nome_marca AS marca, mo.nome_modelo AS modelo,
               mo.autonomia, v.matricula, v.disponibilidade, v.bateria, v.imagem
        FROM veiculo v
        JOIN modelo mo ON mo.id = v.id_modelo
        JOIN marca  ma ON ma.id = mo.id_marca
        ORDER BY v.id
    """)
    return render_template("admin.html", frota=veiculos)

def tabela_valida(tabela):
    return bool(query(
        "SELECT table_name FROM information_schema.tables WHERE table_schema = 'db_ecofrota' AND table_name = %s",
        (tabela,),
    ))

def colunas_tabela(tabela):
    return [list(linha.values())[0] for linha in query(f"SHOW COLUMNS FROM `{tabela}`")]

@app.route("/dados")
def dados():
    tabelas = query("SELECT table_name FROM information_schema.tables WHERE table_schema = 'db_ecofrota'")
    tabela = request.args.get('tabelaSel', '')
    template = []
    idsExistentes = []
    resultados = []

    if tabela_valida(tabela):
        template = query(f"SELECT * FROM `{tabela}` LIMIT 1")
        id = request.args.get('idSel', '')
        idsExistentes = query(f"SELECT id FROM `{tabela}` ORDER BY id")
        if id.isdigit():
            resultados = query(f"SELECT * FROM `{tabela}` WHERE id = %s", (id,))

    return render_template("dados.html", tabelas = tabelas, template = template,
        resultados = resultados, idsExistentes = idsExistentes)

@app.route("/inserir", methods=["POST"])
def inserir():
    tabela = request.form.get("tabelaSel", "")
    if not tabela_valida(tabela):
        return redirect("/dados")

    nomes = []
    valores = []
    for coluna in colunas_tabela(tabela):
        if coluna == "id":
            continue
        valor = request.form.get(coluna, "").strip()
        if valor == "":
            continue
        nomes.append(f"`{coluna}`")
        valores.append(valor)

    if nomes:
        placeholders = ",".join(["%s"] * len(valores))
        query(f"INSERT INTO `{tabela}` ({','.join(nomes)}) VALUES ({placeholders})", tuple(valores))

    return redirect(f"/dados?tabelaSel={tabela}")

@app.route("/atualizar", methods=["POST"])
def atualizar():
    tabela = request.form.get("tabela", "")
    idOriginal = request.form.get("idSel2", "").strip()
    if not tabela_valida(tabela) or not idOriginal.isdigit():
        return redirect("/dados")

    campos = []
    valores = []
    for coluna in colunas_tabela(tabela):
        if coluna == "id" or coluna not in request.form:
            continue
        valor = request.form.get(coluna, "").strip()
        campos.append(f"`{coluna}` = %s")
        valores.append(valor if valor != "" else None)

    if campos:
        valores.append(idOriginal)
        query(f"UPDATE `{tabela}` SET {','.join(campos)} WHERE id = %s", tuple(valores))

    return redirect(f"/dados?tabelaSel={tabela}&idSel={idOriginal}")

if __name__ == '__main__':
    app.run(debug=True)

