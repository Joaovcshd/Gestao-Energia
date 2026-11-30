⚡ Gestão Inteligente de Energia

📌 Sobre o projeto

A *Gestão Inteligente de Energia* é um projeto de banco de dados desenvolvido com MySQL, com o objetivo de monitorar e organizar o consumo de energia elétrica em residências, permitindo acompanhar o consumo dos equipamentos e identificar possíveis situações de consumo excessivo.

A proposta é utilizar recursos de banco de dados para armazenar medições, calcular médias de consumo e gerar alertas automáticos quando um equipamento apresentar consumo superior à sua média histórica.

O projeto foi desenvolvido como parte de um trabalho acadêmico voltado à prática e ao aprofundamento de conhecimentos em SQL, modelagem de banco de dados e gerenciamento de dados.

🎯 Objetivos

- Registrar usuários e suas residências.
- Cadastrar equipamentos e suas características.
- Armazenar medições de consumo de energia em kWh.
- Calcular estatísticas de consumo por equipamento.
- Identificar consumos acima da média histórica.
- Gerar alertas automaticamente.
- Organizar e consultar informações utilizando Views.

🗂️ Estrutura do banco de dados

O banco de dados foi estruturado a partir de cinco entidades principais:
Tabela \ Descrição 

 `usuario` = Armazena os dados dos usuários. 
 `residencia` =  Registra as residências vinculadas aos usuários. 
 `equipamento` = Armazena os equipamentos cadastrados em cada residência. 
 `medicao` = Registra o consumo de energia dos equipamentos. 
`alerta` = Armazena alertas gerados a partir de consumos acima da média.   
                                                                                                        🛠️ Funcionalidades implementadas

📊 Consulta de consumo por equipamento

A View `vw_consumo_por_equipamento` permite consultar informações relacionadas ao consumo dos equipamentos, incluindo:

- Quantidade de medições.
- Consumo total.
- Média de consumo.
- Maior consumo registrado.

🚨 Geração automática de alertas

O Trigger `trg_verificar_consumo` é responsável por verificar o consumo registrado de um equipamento em relação à sua média histórica.

Quando uma nova medição apresenta consumo superior à média das medições anteriores do mesmo equipamento, um alerta é gerado automaticamente no banco de dados.

📝 Registro de medições

A Stored Procedure `sp_registrar_medicao` permite registrar novas medições de consumo, realizando validações antes da inserção:

- Verifica se o consumo informado é válido e maior que zero.
- Verifica se o equipamento existe e está ativo.
- Registra a medição no banco de dados.
- Retorna o ID da medição criada.                                                                                  
                                                                                                        🔎 Consulta de alertas detalhados

A View `vw_alertas_detalhados` reúne informações dos alertas, relacionando dados do usuário, residência, equipamento, consumo, mensagem, data e status do alerta.

🧰 Tecnologias utilizadas

- *MySQL*
- *SQL*
- Views
- Triggers
- Stored Procedures
- Chaves primárias e estrangeiras
- Constraints
- Modelagem de banco de dados relacional

🗺️ Diagrama Entidade-Relacionamento (DER)

O projeto possui um Diagrama Entidade-Relacionamento que representa a estrutura do banco de dados, suas entidades, atributos, chaves primárias, chaves estrangeiras e relacionamentos.

⚙️ Como executar o projeto

1. Instale o MySQL e utilize uma ferramenta de gerenciamento, como o MySQL Workbench.
2. Abra o arquivo SQL disponibilizado neste repositório.
3. Execute os comandos de criação do banco de dados e das tabelas.
4. Execute os comandos de criação das Views, Trigger e Stored Procedure.
5. Utilize os comandos SQL para registrar e consultar os dados.

📚 Aprendizados

Durante o desenvolvimento do projeto, foram praticados conceitos de:

- Modelagem de bancos de dados relacionais.
- Organização e relacionamento entre tabelas.
- Utilização de `PRIMARY KEY` e `FOREIGN KEY`.
- Criação e utilização de Views.
- Implementação de Triggers.
- Desenvolvimento de Stored Procedures.
- Validação de dados utilizando SQL.
- Consultas e análise de informações armazenadas.

👥 Desenvolvedores

- João Victor Cardoso Simionato
- Willian Alves de Lima
- Gabriel Reis Nascimento

Desenvolvido como projeto acadêmico para aplicar conhecimentos de banco de dados e SQL, explorando como a tecnologia pode contribuir para uma gestão mais consciente do consumo de energia.
