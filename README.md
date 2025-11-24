# Gateway de Pagamento Unificado - Hospedin

## Sobre o Projeto

Este projeto propõe uma solução técnica para centralizar a operação de cobrança da Hospedin, migrando diferentes produtos e fluxos para um único gateway (Pagar.me), unificando os fluxos de pagamento em uma plataforma própria.

## Objetivos

- Unificar os fluxos de cobrança em uma plataforma própria
- Usar exclusivamente o Pagar.me como gateway de pagamento
- Permitir que produtos distintos (PMS, Motor de Reservas, Channel) compartilhem a mesma base de pagamento
- Manter compatibilidade com modelos de cobrança distintos (recorrente e avulso)
- Facilitar a migração de clientes do ASAAS para Pagar.me sem perda de controle

## Documentação

Este projeto foi estruturado com base na seguinte documentação:

- **[Migração Gateway ASAAS → Pagar.me](./docs/migracao_gateway.MD)** - Documentação completa do processo de migração, incluindo mapeamento, análise de riscos, script de migração e validações
- **[Fluxograma Principal](./docs/main_fluxograma.png)** - Diagrama do fluxo de processamento de pagamentos, desde a requisição do cliente até a atualização do status no banco de dados

## Arquitetura e Decisões Técnicas

### Linha de Pensamento

A solução foi desenvolvida seguindo a documentação de migração, que estabelece uma abordagem em duas etapas principais:

1. **Mapeamento e Análise**: Identificação completa de clientes, tipos de cobrança, datas e riscos
2. **Script de Migração**: Estruturação dos dados para migração sem perda de informações

### Stack Tecnológica

- **Framework**: Ruby on Rails
- **Linguagem**: Ruby
- **Padrão de API**: RESTful com versionamento (v1)
- **Gateway**: Pagar.me (com suporte legado ao ASAAS durante migração)

### Modelagem de Domínios

A modelagem foi baseada no fluxograma principal e nas necessidades identificadas na documentação de migração:

#### Modelos Principais

- **Payment** - Representa transações de pagamento com suporte a múltiplos produtos
- **Client** - Clientes que podem ter múltiplos produtos e tipos de cobrança
- **Product** - Produtos cobráveis (PMS, Motor de Reservas, Channel)
- **Subscription** - Assinaturas recorrentes com periodicidade configurável
- **PaymentProduct** - Relacionamento N:N para permitir múltiplos produtos em uma fatura
- **ClientProduct** - Relacionamento entre clientes e produtos

#### Value Objects

- **PaymentStatus** - Status de pagamento (pending, paid, failed, cancelled, refunded)
- **ChargeType** - Tipo de cobrança (recorrente, avulso)
- **GatewayType** - Gateway de pagamento (ASAAS, Pagar.me)

### Estrutura da API

A API foi estruturada seguindo as convenções REST e pensando em versionamento futuro:

#### Endpoints Principais

- **Payments**: CRUD + ações específicas (status, cancel, refund)
- **Clients**: CRUD + relacionamentos (payments, products)
- **Products**: CRUD + relacionamentos (payments, clients)
- **Subscriptions**: CRUD + ações de assinatura (cancel, pause, resume, charge)
- **Webhooks**: Recebimento de notificações do gateway (Pagar.me e ASAAS)

#### Versionamento

- Rotas versionadas: `/api/v1/*` para facilitar evolução futura
- Rotas simplificadas: `/payments`, `/clients`, etc. para facilitar acesso

### Suporte à Migração

Conforme a documentação de migração, a estrutura foi preparada para:

- **Campos de migração**: `old_type` e `old_id` para rastreabilidade
- **Webhook legado**: Suporte a webhooks do ASAAS durante período de transição
- **Zero Downtime**: Estrutura preparada para migração em background
- **Rastreabilidade**: Logs e histórico preservados

### Múltiplos Produtos por Fatura

A solução permite múltiplos produtos em uma mesma fatura através da tabela `PaymentProduct`, atendendo ao requisito bônus do desafio.

## Status do Projeto

**IMPORTANTE**: Este projeto contém apenas a **base estrutural** do sistema. Nenhum código funcional foi implementado.

### O que foi criado:

Modelos de domínio (classes, atributos e métodos)
Controllers com ações básicas REST
Rotas configuradas
Estrutura de relacionamentos entre entidades
Suporte a migração ASAAS → Pagar.me
Estrutura para webhooks  

### O que NÃO foi implementado:

Integração real com Pagar.me
Migrações de banco de dados (ActiveRecord migrations)
Validações completas de negócio
Testes automatizados
Autenticação e autorização
Processamento real de pagamentos
Jobs para processamento assíncrono

## Estrutura do Projeto

```
app/
├── controllers/
│   ├── api/v1/          # Controllers versionados
│   ├── payments_controller.rb
│   ├── clients_controller.rb
│   ├── products_controller.rb
│   ├── subscriptions_controller.rb
│   └── webhooks_controller.rb
└── models/
    ├── payment.rb
    ├── client.rb
    ├── product.rb
    ├── subscription.rb
    ├── payment_product.rb
    ├── client_product.rb
    ├── payment_status.rb
    ├── charge_type.rb
    └── gateway_type.rb

docs/
├── migracao_gateway.MD   # Documentação de migração
└── main_fluxograma.png   # Fluxograma do sistema

config/
└── routes.rb              # Rotas da API
```

## Próximos Passos

Para tornar este projeto funcional, seria necessário:

1. Criar as migrações do ActiveRecord para as tabelas
2. Implementar a integração real com Pagar.me
3. Adicionar validações de negócio completas
4. Implementar autenticação e autorização
5. Criar jobs para processamento assíncrono de pagamentos
6. Desenvolver testes automatizados
7. Implementar o script de migração do ASAAS
8. Configurar monitoramento e logging
 

## Link para desenho do fluxograma e diagrama
[Fluxograma no draw.io](https://drive.google.com/file/d/132CZ7CHnrD2WVbzZ_iMLLR5jBVGGQzt7/view?usp=sharing)