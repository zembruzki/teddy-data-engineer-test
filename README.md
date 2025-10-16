# 🧪 Desafio de Engenharia de Dados

## 📋 Cenário

A empresa **Teddy Open Finance** precisa processar dados da Receita Federal do Brasil, especificamente informações sobre empresas, estabelecimentos e sócios. O objetivo é estruturar esses dados em um data lake seguindo a arquitetura Medallion (Bronze → Silver → Gold) e disponibilizá-los para análises de mercado e compliance.

> **🚨 REQUISITO CRÍTICO**: O download dos dados da Receita Federal **DEVE** ser totalmente automático como parte da DAG do Airflow. Não aceitamos soluções que dependam de download manual. A DAG deve baixar, descompactar e ingerir os dados automaticamente.

### 📊 Dados Disponíveis

Os dados da Receita Federal estão disponíveis publicamente no repositório da Casa dos Dados:

**🔗 Link dos Dados**: https://dados-abertos-rf-cnpj.casadosdados.com.br/arquivos/

#### **Estrutura dos Dados**

Os dados estão organizados por data de atualização em diretórios nomeados como `YYYY-MM-DD`. Cada diretório contém arquivos ZIP com os seguintes dados:

1. **`Empresas0.zip` até `Empresas9.zip`** - Dados das empresas (CNPJ, razão social, capital social, etc.)
2. **`Estabelecimentos0.zip` até `Estabelecimentos9.zip`** - Dados dos estabelecimentos (endereços, telefones, atividades econômicas)
3. **`Socios0.zip` até `Socios9.zip`** - Dados dos sócios (CPF, nome, qualificação, data de entrada)
4. **`Cnaes.zip`** - Classificação Nacional de Atividades Econômicas

#### **Fonte dos Dados**

Os dados estão disponíveis em: https://dados-abertos-rf-cnpj.casadosdados.com.br/arquivos/

> **Nota**: Os dados contêm informações sensíveis (CPF/CNPJ mascarados). Os arquivos são grandes (centenas de MB cada), então considere usar apenas uma amostra para desenvolvimento.

#### **Metadados das Tabelas**

Para entender a estrutura e campos dos dados, consulte o arquivo `cnpj-metadados.pdf` incluído neste repositório.

## 🎯 Objetivos do Desafio

Implementar um pipeline de dados completo que demonstre:

- Ingestão automatizada de dados
- Transformação e limpeza de dados
- Modelagem em camadas (Bronze/Silver/Gold)
- Versionamento com Delta Lake
- Monitoramento e observabilidade

## 🏗️ Etapas do Desafio

### 1️⃣ **Ingestão (Airflow - Opcional)**

> **💡 Nota**: O Airflow é apenas uma sugestão para orquestração. O candidato pode optar por usar o Airflow ou até mesmo scripts Python simples sem orquestrador.

Crie um DAG do Airflow (ou equivalente) responsável por orquestrar a ingestão dos dados da Receita Federal para a camada Bronze.

**Requisitos:**

- **Download automático**: O pipeline deve baixar automaticamente os dados da fonte para alguma data (escolha uma ou duas)
- **Descompactação**: Extrair arquivos ZIP e organizar estrutura
- **Task de ingestão**: Upload dos CSVs para a camada Bronze (fictícia no filesystem local)
- **Validação**: Verificar integridade dos arquivos (tamanho, formato, encoding)
- **Logging**: Registrar métricas de ingestão (linhas processadas, erros, tempo de execução)
- **Notificação**: Registrar em log caso falha na ingestão

**Estrutura esperada:**

```
# Bronze Layer (Raw - CSV)
s3://datacorp-bronze/
├── empresas/
│   ├── year=2024/month=01/day=15/empresas_20240115.csv
│   └── year=2024/month=01/day=16/empresas_20240116.csv
├── estabelecimentos/
│   └── year=2024/month=01/day=15/estabelecimentos_20240115.csv
└── socios/
    └── year=2024/month=01/day=15/socios_20240115.csv

# Silver Layer (Delta Lake)
s3://datacorp-silver/
├── empresas/
│   └── _delta_log/
│   └── part-*.parquet
├── estabelecimentos/
│   └── _delta_log/
│   └── part-*.parquet
└── socios/
    └── _delta_log/
    └── part-*.parquet

# Gold Layer (Delta Lake)
s3://datacorp-gold/
├── dim_empresas/
│   └── _delta_log/
│   └── part-*.parquet
├── fact_estabelecimentos/
│   └── _delta_log/
│   └── part-*.parquet
└── rel_empresa_socio/
    └── _delta_log/
    └── part-*.parquet
```

### 2️⃣ **Transformação**

Desenvolva scripts para processar os dados através das camadas (Pandas/Polars):

> **📝 Formato dos Dados**: 
> - **Bronze (Raw)**: Dados brutos em formato CSV
> - **Silver**: Dados limpos e validados em formato **Delta Lake**
> - **Gold**: Dados modelados e agregados em formato **Delta Lake**

#### **Bronze → Silver**

- **Limpeza de dados**: Remover caracteres especiais, normalizar encoding
- **Validação de schema**: Verificar tipos de dados e campos obrigatórios
- **Deduplicação**: Identificar e remover registros duplicados
- **Enriquecimento**: Adicionar metadados (data de processamento, origem)
- **Conversão para Delta Lake**: Salvar os dados processados em formato Delta Lake

#### **Silver → Gold**

- **Join de tabelas**: Se possível relacionar empresas, estabelecimentos e sócios
- **Agregações**: Calcular métricas consolidadas
- **Modelagem dimensional**: Criar tabelas de fatos e dimensões
- **Manter formato Delta Lake**: Garantir que os dados finais estejam em Delta Lake

### 3️⃣ **Delta Lake & Versionamento**

> **📚 Documentação do Delta Lake**: Os links abaixo são a documentação oficial do Delta Lake que você pode consultar caso necessário:
> - https://delta-io.github.io/delta-rs/
> - https://github.com/delta-io/delta-rs
> 
> **💡 Nota**: A versão oficial do Delta Lake é para rodar no Apache Spark, mas neste projeto vamos usar a versão Python (delta-rs) porque não utilizaremos Spark.

Implemente versionamento e atualização incremental:

- **Upsert (merge)**: Atualizar registros existentes e inserir novos

### 4️⃣ **Monitoramento & Observabilidade**

- **Métricas de qualidade**: Taxa de dados válidos, duplicatas, valores nulos
- **Alertas**: Notificações para falhas ou degradação de qualidade

> **Nota**: Metricas podem ser armazenadas em forma de log.

## 🚀 Como Começar

1. **Clone este repositório**
2. **Configure seu ambiente** (Airflow é opcional - veja seção abaixo)
3. **Implemente o pipeline completo** seguindo as etapas:
   - **Download automático** dos dados da Receita Federal (**OBRIGATÓRIO** - você deve implementar)
   - **Descompactação** e validação dos arquivos
   - **Ingestão** para a camada Bronze
   - **Transformação** Bronze → Silver → Gold
4. **Execute os testes e validações**
5. **Documente sua solução**

> **💡 FLEXIBILIDADE**: Você pode escolher usar Airflow ou até mesmo scripts Python simples para orquestrar o pipeline. O importante é demonstrar as habilidades de engenharia de dados.

## 📞 Suporte

Em caso de dúvidas sobre os dados ou requisitos, consulte a documentação da Receita Federal ou entre em contato com a equipe de recrutamento.

Fonte dos dados da receita: https://dados-abertos-rf-cnpj.casadosdados.com.br/arquivos/

## 🚀 Como Subir o Ambiente (Opcional - Airflow)

> **💡 Nota**: Esta seção é opcional. Se você optar por usar Airflow, siga os passos abaixo. Caso contrário, pode pular esta seção e usar sua ferramenta de orquestração preferida.

Para começar o teste com Airflow, você precisa subir o ambiente. Siga os passos abaixo:

### 1. Subir o Airflow

```bash
docker-compose up -d
```

### 2. Acessar o Airflow

- **URL**: http://localhost:8080
- **Usuário**: `airflow`
- **Senha**: `airflow`

### 3. Verificar se está funcionando

Após subir o ambiente, aguarde alguns minutos e acesse a URL acima. Você deve ver a interface do Airflow funcionando.

> **💡 Dica**: Se for a primeira vez rodando, pode demorar alguns minutos para o Airflow inicializar completamente.

### Alternativas ao Airflow

Se preferir não usar Airflow, você pode:

- **Scripts Python**: Implementação simples com cron jobs ou schedulers

O importante é demonstrar as habilidades de engenharia de dados, não a ferramenta específica.
