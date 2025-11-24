# Migração gateway ASAAS para Pagar.me

## Objetivo
Migrar todos os clientes e cobranças do gateway ASAAS para Pagar.me, mantendo a integridade dos dados e evitando interrupções no fluxo de cobrança.

## Primeira etapa: Mapeamento e Análise

### 1. Mapeamento de Clientes
- Identificar todos os clientes ativos no ASAAS
- Extrair dados essenciais: ID, nome, documento, email, telefone
- Mapear histórico de pagamentos e inadimplências
- Identificar clientes com múltiplos produtos (PMS, Motor de Reservas, Channel)

### 2. Mapeamento de Tipos de Cobrança
- Classificar clientes em **recorrentes** e **avulsos**
- Para recorrentes: identificar periodicidade (mensal, trimestral, anual)
- Mapear valores e planos associados
- Identificar descontos e promoções ativas

### 3. Mapeamento de Datas e Ciclos
- Registrar datas de última cobrança realizada
- Calcular próximas datas de vencimento
- Mapear ciclos de cobrança para evitar duplicidade
- Identificar períodos de carência ou suspensões temporárias

### 4. Análise de Riscos
- Identificar possíveis riscos e incidentes:
  - Perda de dados durante migração
  - Cobranças duplicadas ou perdidas
  - Falha na sincronização de status
  - Problemas de integração com Pagar.me
  - Impacto em clientes em processo de pagamento
- Documentar plano de contingência e rollback

### 5. Preparação do Script de Migração
- Definir estrutura de dados de origem (ASAAS) e destino (Pagar.me)
- Criar mapeamento de campos entre os sistemas
- Preparar validações e regras de negócio

## Segunda etapa: Script de Migração

### 1. Análise da Estrutura Atual
- Entender completamente a estrutura de dados do ASAAS
- Mapear todos os campos e relacionamentos
- Identificar dependências e constraints
- Adaptar para a nova estrutura sem perda de dados

### 2. Migração dos Dados
- Migrar dados do gateway atual para o novo banco
- Manter campo `old_type` como "ASAAS" conforme modelagem básica do fluxograma
- Manter campo `old_id` para referência ao ID original no ASAAS
- Preservar histórico de transações e status
- Garantir integridade referencial entre clientes, cobranças e produtos

### 3. Validação e Testes
- Executar migração em ambiente de homologação
- Realizar cobranças de teste com usuário de homologação
- Validar:
  - Integridade dos dados migrados
  - Funcionamento de cobranças recorrentes
  - Processamento de cobranças avulsas
  - Sincronização de status entre sistemas
  - Notificações e webhooks

### 4. Plano de Execução em Produção
- Executar migração em lotes (batch) para reduzir riscos
- Implementar monitoramento em tempo real
- Manter janela de rollback disponível

### 5. Validação Pós-Migração
- Comparar dados migrados com origem (ASAAS)
- Validar primeira cobrança de cada cliente migrado
- Monitorar erros e inconsistências
- Garantir que não há cobranças perdidas ou duplicadas

## Considerações Importantes

- **Zero Downtime**: A migração deve ocorrer sem interrupção do serviço, apenas scripts de background
- **Rastreabilidade**: Manter logs detalhados de todas as operações
- **Rollback**: Ter plano claro para reverter migração se necessário
