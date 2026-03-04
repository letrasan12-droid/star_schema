# Star Schema de Vendas

Repositório com **modelo dimensional (Star Schema)** para o domínio de **Vendas**, incluindo DDL MySQL, documento técnico, exemplos de consultas e tabela métrica.

## Estrutura
```
star_schema_repo/
├─ docs/
│  └─ Documento_Star_Schema_Vendas.docx
├─ sql/
│  └─ star_schema_vendas_mysql.sql
├─ examples/
│  └─ queries.sql
├─ semantic/
│  └─ dax_measures.txt
├─ METRICS_TABLE.md
├─ LICENSE
└─ .gitignore
```

## Como executar rapidamente (MySQL)
1. Importe o script SQL:
   ```sql
   SOURCE sql/star_schema_vendas_mysql.sql;
   ```
2. Popular dimensões de tempo e hora:
   ```sql
   USE dw_vendas;
   CALL sp_popula_dim_tempo('2020-01-01','2030-12-31');
   CALL sp_popula_dim_hora();
   ```
3. Carregue suas dimensões SCD2 e a fato a partir da staging (veja comentários no próprio `.sql`).

## Documento Técnico
O arquivo `docs/Documento_Star_Schema_Vendas.docx` descreve: grão, dimensões/fatos, SCD, ETL, consultas, medidas e **Tabela Métrica**.

## DAX (Power BI)
Arquivo `semantic/dax_measures.txt` com medidas prontas para o modelo semântico (Power BI).

## Publicação neste repositório
Se você já clonou o repositório **letrasan12-droid/star_schema**, copie o conteúdo deste pacote para a raiz do repositório e faça o commit:

```bash
git clone https://github.com/letrasan12-droid/star_schema.git
cd star_schema
# copie os arquivos/dirs deste pacote para cá
git add .
git commit -m "Add star schema de vendas: DDL, doc técnico, métricas e exemplos"
git push origin main
```

## Observação
As definições de **SCD Tipo 2** e a lógica de vigência estão implementadas no DDL e nos exemplos de carga.

## Licença
Este projeto está licenciado sob a licença MIT (ver `LICENSE`).
