import streamlit as st
import pandas as pd
from PIL import Image
import io
from datetime import date
from dao import AcademiaDAO

st.set_page_config(page_title="Sistema Academia Fit - BD", layout="wide")
st.title("🏋️ Sistema de Gestão - Academia Central Fit")

menu = st.sidebar.radio(
    "Navegação",
    [
        "1. Alunos (CRUD + Foto Binária)",
        "2. Matrículas & Procedures (FKs)",
        "3. Treinos & Teste de Triggers",
        "4. Relatórios (Views do Banco)"
    ]
)

# =====================================================================
# TELA 1: CRUD COMPLETO DE ALUNO + DADO BINÁRIO (MEDIUMBLOB)
# =====================================================================
if menu == "1. Alunos (CRUD + Foto Binária)":
    st.header("Gerenciamento de Alunos (CRUD + Foto)")
    aba_listar, aba_inserir, aba_editar, aba_deletar = st.tabs([
        "🔍 Pesquisar / Listar", "➕ Cadastrar Aluno", "✏️ Atualizar Aluno", "🗑️ Deletar Aluno"
    ])

    with aba_listar:
        busca = st.text_input("Buscar por Nome ou CPF:")
        alunos = AcademiaDAO.listar_alunos(busca)
        if alunos:
            df = pd.DataFrame(alunos).drop(columns=["Foto_aluno"])
            st.dataframe(df, use_container_width=True)

            st.subheader("Visualizar Foto Armazenada no Banco (BLOB)")
            nomes_map = {f"{a['Nome_aluno']} ({a['CPF_aluno']})": a for a in alunos}
            selecionado = st.selectbox("Selecione o aluno para ver a foto:", list(nomes_map.keys()))
            foto_bin = nomes_map[selecionado]["Foto_aluno"]
            if foto_bin:
                try:
                    img = Image.open(io.BytesIO(foto_bin))
                    st.image(img, caption=f"Foto de {selecionado} (lida do MEDIUMBLOB)", width=180)
                except Exception:
                    st.info("Registro possui bytes binários, mas o formato não é uma imagem padrão.")
            else:
                st.warning("Este aluno não possui foto cadastrada.")
        else:
            st.info("Nenhum aluno encontrado.")

    with aba_inserir:
        with st.form("form_inserir_aluno"):
            col1, col2 = st.columns(2)
            cpf = col1.text_input("CPF (somente números, até 20 chars)*", max_chars=20)
            nome = col2.text_input("Nome Completo*", max_chars=50)
            data_nasc = col1.date_input("Data de Nascimento", value=date(2000, 1, 1), min_value=date(1930, 1, 1))
            telefone = col2.text_input("Telefone (ex: (61) 99999-9999)", max_chars=20)
            email = col1.text_input("E-mail (até 20 chars conforme esquema)", max_chars=20)
            cidade = col2.text_input("Cidade", value="Brasília", max_chars=50)
            uf = col1.text_input("UF", value="DF", max_chars=3)
            rua = col2.text_input("Endereço (Rua/Quadra)", max_chars=50)
            foto_upload = st.file_uploader("Foto do Aluno (Arquivo Binário - PNG/JPG)", type=["png", "jpg", "jpeg"])

            submitted = st.form_submit_button("Salvar Aluno no Banco")
            if submitted:
                if not cpf or not nome:
                    st.error("CPF e Nome são obrigatórios!")
                else:
                    try:
                        foto_bytes = foto_upload.read() if foto_upload else None
                        AcademiaDAO.inserir_aluno(cpf, nome, data_nasc, cidade, uf, rua, telefone, email, foto_bytes)
                        st.success(f"Aluno {nome} cadastrado com sucesso!")
                    except Exception as e:
                        st.error(f"Erro ao inserir no MySQL: {e}")

    with aba_editar:
        alunos = AcademiaDAO.listar_alunos()
        if alunos:
            opcoes = {f"{a['Nome_aluno']} - CPF: {a['CPF_aluno']}": a for a in alunos}
            escolha = st.selectbox("Escolha o aluno para atualizar:", list(opcoes.keys()))
            aluno_atual = opcoes[escolha]

            with st.form("form_atualizar_aluno"):
                novo_nome = st.text_input("Nome", value=aluno_atual["Nome_aluno"], max_chars=50)
                nova_cidade = st.text_input("Cidade", value=aluno_atual["Cidade"] or "", max_chars=50)
                novo_uf = st.text_input("UF", value=aluno_atual["UF"] or "", max_chars=3)
                nova_rua = st.text_input("Rua", value=aluno_atual["Rua"] or "", max_chars=50)
                nova_foto = st.file_uploader("Substituir Foto (opcional)", type=["png", "jpg", "jpeg"])

                if st.form_submit_button("Atualizar Dados"):
                    try:
                        foto_bytes = nova_foto.read() if nova_foto else None
                        AcademiaDAO.atualizar_aluno(aluno_atual["CPF_aluno"], novo_nome, nova_cidade, novo_uf, nova_rua, foto_bytes)
                        st.success("Dados atualizados com sucesso!")
                    except Exception as e:
                        st.error(f"Erro ao atualizar: {e}")

    with aba_deletar:
        alunos = AcademiaDAO.listar_alunos()
        if alunos:
            opcoes_del = {f"{a['Nome_aluno']} - CPF: {a['CPF_aluno']}": a["CPF_aluno"] for a in alunos}
            escolha_del = st.selectbox("Selecione o aluno para excluir:", list(opcoes_del.keys()))
            st.warning("Atenção: A exclusão removerá também telefones, e-mails, matrícula e treinos vinculados a este CPF.")
            if st.button("Confirmar Exclusão", type="primary"):
                try:
                    AcademiaDAO.deletar_aluno(opcoes_del[escolha_del])
                    st.success("Aluno removido do banco de dados!")
                except Exception as e:
                    st.error(f"Erro ao deletar: {e}")

# =====================================================================
# TELA 2: MATRÍCULAS (TABELAS RELACIONADAS + STORED PROCEDURES)
# =====================================================================
elif menu == "2. Matrículas & Procedures (FKs)":
    st.header("Matrículas (Operação entre Tabelas Relacionadas & Procedures)")

    matriculas = AcademiaDAO.listar_matriculas()
    st.subheader("Matrículas Cadastradas (JOIN Aluno + Matrícula + Plano)")
    st.dataframe(pd.DataFrame(matriculas), use_container_width=True)

    col1, col2 = st.columns(2)
    alunos = AcademiaDAO.listar_alunos()
    planos = AcademiaDAO.listar_planos()
    planos_map = {f"{p['Id_plano']} - {p['Nome_plano']} (R$ {p['Preco']})": p["Id_plano"] for p in planos}

    with col1:
        st.subheader("Nova Matrícula (`sp_matricular_aluno`)")
        alunos_map = {f"{a['Nome_aluno']} ({a['CPF_aluno']})": a["CPF_aluno"] for a in alunos}
        aluno_sel = st.selectbox("Aluno:", list(alunos_map.keys()))
        plano_sel = st.selectbox("Plano:", list(planos_map.keys()))
        if st.button("Executar sp_matricular_aluno"):
            try:
                AcademiaDAO.chamar_sp_matricular_aluno(alunos_map[aluno_sel], planos_map[plano_sel])
                st.success("Matrícula criada via Stored Procedure!")
                st.rerun()
            except Exception as e:
                st.error(f"Erro retornado pela Procedure: {e}")

    with col2:
        st.subheader("Renovar Matrícula (`sp_renovar_matricula`)")
        mat_map = {f"ID {m['Id_matricula']} - {m['Nome_aluno']} ({m['Status_Mensalidade']})": m["Id_matricula"] for m in matriculas}
        mat_sel = st.selectbox("Matrícula:", list(mat_map.keys()))
        plano_ren = st.selectbox("Novo Plano (ou manter):", list(planos_map.keys()), key="plano_ren")
        if st.button("Executar sp_renovar_matricula"):
            try:
                AcademiaDAO.chamar_sp_renovar_matricula(mat_map[mat_sel], planos_map[plano_ren])
                st.success("Matrícula renovada para 'Em dia' via Stored Procedure!")
                st.rerun()
            except Exception as e:
                st.error(f"Erro retornado pela Procedure: {e}")

# =====================================================================
# TELA 3: TREINOS & DEMONSTRAÇÃO DAS TRIGGERS
# =====================================================================
elif menu == "3. Treinos & Teste de Triggers":
    st.header("Cadastro de Treino (Validação via Triggers do MySQL)")
    st.info(
        "Esta tela testa as duas Triggers criadas no banco:\n"
        "1. `trg_treino_bloqueia_atrasada`: bloqueia cadastro de treino se a mensalidade estiver 'Atrasada'.\n"
        "2. `trg_treino_equipamento_somente_ativo`: bloqueia vínculo com equipamento 'Manutencao' ou 'Inativo'."
    )

    matriculas = AcademiaDAO.listar_matriculas()
    equipamentos = AcademiaDAO.listar_equipamentos()

    mat_opts = {
        f"Matrícula #{m['Id_matricula']} - {m['Nome_aluno']} [Status: {m['Status_Mensalidade']}]": m["Id_matricula"]
        for m in matriculas
    }
    eq_opts = {
        f"Equipamento #{e['Id_equipamentos']} - {e['Tipo']} ({e['Marca']}) [Status: {e['Status_atual']}]": e["Id_equipamentos"]
        for e in equipamentos
    }

    with st.form("form_treino"):
        mat_escolhida = st.selectbox("Selecione a Matrícula do Aluno:", list(mat_opts.keys()))
        eq_escolhido = st.selectbox("Selecione o Equipamento:", list(eq_opts.keys()))
        descricao = st.text_input("Descrição do Exercício", value="Supino inclinado")
        tipo_ativ = st.selectbox("Tipo de Atividade", ["Musculação", "Cardio", "Funcional"])
        nr_ativ = st.number_input("Número de Atividades", min_value=1, value=1)

        if st.form_submit_button("Cadastrar Treino e Vincular Equipamento"):
            try:
                AcademiaDAO.inserir_treino_com_equipamento(
                    mat_opts[mat_escolhida], descricao, tipo_ativ, nr_ativ, eq_opts[eq_escolhido]
                )
                st.success("Treino e equipamento cadastrados com sucesso!")
            except Exception as e:
                st.error(f"Bloqueado pela Trigger do Banco de Dados: {e}")

# =====================================================================
# TELA 4: VIEWS DO BANCO
# =====================================================================
elif menu == "4. Relatórios (Views do Banco)":
    st.header("Consulta às Views do Banco de Dados")

    st.subheader("1. View: `vw_alunos_ativos`")
    dados_v1 = AcademiaDAO.consultar_view("vw_alunos_ativos")
    st.dataframe(pd.DataFrame(dados_v1), use_container_width=True)

    st.subheader("2. View: `vw_treinos_equipamentos`")
    dados_v2 = AcademiaDAO.consultar_view("vw_treinos_equipamentos")
    st.dataframe(pd.DataFrame(dados_v2), use_container_width=True)