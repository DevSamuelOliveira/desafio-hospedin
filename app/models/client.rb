# frozen_string_literal: true

# Modelo de domínio para Cliente
# Representa um cliente que pode realizar pagamentos
class Client < ApplicationRecord
  # Atributos principais
  # id: ID único do cliente (PK)
  # name: Nome completo do cliente
  # document: CPF/CNPJ do cliente
  # email: Email de contato
  # phone: Telefone de contato
  # client_type: Tipo de cliente (pms, channels, etc)
  # active: Se o cliente está ativo
  # old_gateway_id: ID no gateway antigo (para migração)
  # old_gateway_type: Tipo do gateway antigo (ASAAS)
  # created_at: Data de criação
  # updated_at: Data de atualização

  # Relacionamentos
  has_many :payments, foreign_key: :user_id, dependent: :restrict_with_error
  has_many :client_products
  has_many :products, through: :client_products
  has_many :subscriptions, dependent: :destroy

  # Enums
  enum client_type: {
    pms: 'pms',
    channels: 'channels',
    motor_reservas: 'motor_reservas',
    other: 'other'
  }

  # Validações
  validates :name, presence: true
  validates :document, presence: true, uniqueness: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true

  # Métodos de instância

  # Verifica se o cliente está ativo
  def active?
    active == true
  end

  # Desativa o cliente
  def deactivate
    update(active: false)
  end

  # Ativa o cliente
  def activate
    update(active: true)
  end

  # Retorna o histórico de pagamentos
  def payment_history
    payments.order(created_at: :desc)
  end

  # Retorna pagamentos aprovados
  def approved_payments
    payments.where(status: :paid)
  end

  # Retorna pagamentos pendentes
  def pending_payments
    payments.where(status: :pending)
  end

  # Retorna pagamentos falhados
  def failed_payments
    payments.where(status: :failed)
  end

  # Verifica se o cliente tem pagamentos recorrentes
  def has_recurring_payments?
    payments.where(charge_type: :recorrente).exists?
  end

  # Retorna a próxima data de cobrança recorrente
  def next_recurring_charge_date
    last_recurring = payments.recorrente.order(paid_at: :desc).first
    return nil unless last_recurring&.paid_at

    last_recurring.paid_at + 1.month
  end

  # Verifica se o cliente foi migrado do ASAAS
  def migrated_from_asaas?
    old_gateway_type == 'ASAAS'
  end

  # Retorna o total pago pelo cliente
  def total_paid
    approved_payments.sum(:amount)
  end

  # Retorna o total pendente
  def total_pending
    pending_payments.sum(:amount)
  end

  # Verifica se o cliente tem produtos associados
  def has_products?
    products.any?
  end

  # Retorna os produtos do cliente
  def client_products_list
    products.pluck(:name)
  end

  # Métodos de classe

  # Busca clientes ativos
  def self.active_clients
    where(active: true)
  end

  # Busca clientes por tipo
  def self.by_type(client_type)
    where(client_type: client_type)
  end

  # Busca clientes migrados do ASAAS
  def self.migrated_from_asaas
    where(old_gateway_type: 'ASAAS')
  end

  # Busca clientes com pagamentos recorrentes
  def self.with_recurring_payments
    joins(:payments).where(payments: { charge_type: :recorrente }).distinct
  end

  # Busca clientes com pagamentos avulsos
  def self.with_one_time_payments
    joins(:payments).where(payments: { charge_type: :avulso }).distinct
  end
end

