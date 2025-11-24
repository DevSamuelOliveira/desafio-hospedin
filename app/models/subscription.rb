# frozen_string_literal: true

# Modelo de domínio para Assinatura
# Representa uma assinatura recorrente de um cliente
class Subscription < ApplicationRecord
  # Atributos principais
  # id: ID único (PK)
  # client_id: ID do cliente
  # product_id: ID do produto
  # status: Status da assinatura (active, cancelled, paused)
  # charge_type: Tipo de cobrança (recorrente)
  # amount: Valor da assinatura
  # periodicity: Periodicidade (monthly, quarterly, yearly)
  # next_charge_date: Próxima data de cobrança
  # last_charge_date: Data da última cobrança
  # gateway_subscription_id: ID da assinatura no gateway
  # gateway_type: Tipo de gateway (Pagar.me)
  # old_gateway_id: ID no gateway antigo (para migração)
  # old_gateway_type: Tipo do gateway antigo (ASAAS)
  # created_at: Data de criação
  # updated_at: Data de atualização

  # Relacionamentos
  belongs_to :client
  belongs_to :product

  # Enums
  enum status: {
    active: 'active',
    cancelled: 'cancelled',
    paused: 'paused',
    expired: 'expired'
  }

  enum periodicity: {
    monthly: 'monthly',
    quarterly: 'quarterly',
    yearly: 'yearly'
  }

  enum gateway_type: {
    asaas: 'ASAAS',
    pagarme: 'Pagar.me'
  }

  # Validações
  validates :client_id, presence: true
  validates :product_id, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true
  validates :periodicity, presence: true
  validates :next_charge_date, presence: true

  # Métodos de instância

  # Verifica se a assinatura está ativa
  def active?
    status == 'active'
  end

  # Cancela a assinatura
  def cancel
    update(status: :cancelled)
  end

  # Pausa a assinatura
  def pause
    update(status: :paused)
  end

  # Retoma a assinatura
  def resume
    update(status: :active)
  end

  # Atualiza a próxima data de cobrança após um pagamento
  def update_next_charge_date
    return unless last_charge_date.present?

    case periodicity
    when 'monthly'
      self.next_charge_date = last_charge_date + 1.month
    when 'quarterly'
      self.next_charge_date = last_charge_date + 3.months
    when 'yearly'
      self.next_charge_date = last_charge_date + 1.year
    end
    save
  end

  # Registra uma cobrança realizada
  def record_charge(charge_date = Date.current)
    update(
      last_charge_date: charge_date,
      next_charge_date: calculate_next_charge_date(charge_date)
    )
  end

  # Calcula a próxima data de cobrança
  def calculate_next_charge_date(from_date)
    case periodicity
    when 'monthly'
      from_date + 1.month
    when 'quarterly'
      from_date + 3.months
    when 'yearly'
      from_date + 1.year
    else
      from_date + 1.month
    end
  end

  # Verifica se a assinatura está vencida (próxima cobrança passou)
  def overdue?
    active? && next_charge_date.present? && next_charge_date < Date.current
  end

  # Verifica se foi migrada do ASAAS
  def migrated_from_asaas?
    old_gateway_type == 'ASAAS' && gateway_type == 'pagarme'
  end

  # Retorna o valor formatado
  def formatted_amount
    "R$ #{format('%.2f', amount)}"
  end

  # Métodos de classe

  # Busca assinaturas ativas
  def self.active_subscriptions
    where(status: :active)
  end

  # Busca assinaturas vencidas
  def self.overdue
    where(status: :active)
      .where('next_charge_date < ?', Date.current)
  end

  # Busca assinaturas que precisam ser cobradas hoje
  def self.due_today
    where(status: :active)
      .where(next_charge_date: Date.current)
  end

  # Busca assinaturas migradas do ASAAS
  def self.migrated_from_asaas
    where(old_gateway_type: 'ASAAS', gateway_type: :pagarme)
  end
end

