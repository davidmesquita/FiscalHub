# FiscalHub

Mini-SaaS de compliance fiscal para portfólio Full-Stack, com foco em Rails 7, PostgreSQL, Redis, Sidekiq, TDD e automação de CI.

## Escopo implementado nesta etapa

- Schema inicial para multi-tenancy simples por empresa.
- Modelos centrais: `Company`, `User`, `Invoice` e `MonthlyReport`.
- `FiscalValidationService` com fluxo TDD via RSpec.
- Infra de desenvolvimento com Docker Compose (`web`, `db`, `redis`, `sidekiq`).
- Pipeline GitHub Actions para RSpec e Cypress.

## Modelo de dados

### companies

- `name`, `legal_name`, `cnpj`, `slug`, `active`

### users

- `company_id`, `name`, `email`, `encrypted_password`, `role`, `jti`
- colunas Devise para recuperação de senha, remember me e tracking

### invoices

- `company_id`, `created_by_id`, `number`, `issuer_name`, `issuer_document`
- `total_amount`, `risk_amount`, `cfop`, `issued_on`, `status`
- `access_key`, `xml_payload`, `metadata`, `validation_message`
- `validation_requested_at`, `validated_at`

### monthly_reports

- `company_id`, `requested_by_id`, `reference_month`, `status`
- `total_invoices`, `compliant_invoices`, `total_amount`, `risk_amount`
- `report_file_path`, `generated_at`, `delivered_at`

## Regras simuladas de validacao fiscal

`FiscalValidationService` aplica as regras abaixo:

- reprova a NF se o XML nao foi informado
- reprova a NF se o documento do emitente nao tiver 14 digitos
- reprova a NF se o CFOP nao estiver na whitelist simulada
- envia para revisao manual quando o valor ultrapassa `200000.00`
- aprova automaticamente quando todas as regras sao satisfeitas

## Rodando com Docker Compose

1. Garanta que o Docker Desktop esteja com o engine Linux ativo.
2. Suba os servicos:

```bash
docker compose up --build
```

3. Em outro terminal, prepare o banco se necessario:

```bash
docker compose run --rm web bin/rails db:prepare
```

4. Rode o spec do servico:

```bash
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/services/fiscal_validation_service_spec.rb
```

## Rodando local sem Docker

Pre-requisitos:

- Ruby `3.0.6`
- PostgreSQL
- Redis
- Node 20+

Comandos principais:

```bash
bundle install
bin/rails db:prepare
bundle exec rspec
npm install
npm run cypress:run
```

## CI

O workflow em `.github/workflows/ci.yml` executa:

- `bundle exec rspec`
- `npm run cypress:run`

O teste Cypress atual e um smoke test sobre `GET /up`, pensado para manter o pipeline executavel enquanto a interface React ainda nao foi introduzida no repositorio.
