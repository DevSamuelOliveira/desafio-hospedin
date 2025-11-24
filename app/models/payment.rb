# frozen_string_literal: true

# Modelo de domínio para Pagamento
# Representa uma transação de pagamento processada através do gateway
class Payment < ApplicationRecord
  # Atributos principais
  # transaction_id: ID único da transação (PK)
  # user_id: ID do cliente que realizou o pagamento
  # products_id: IDs dos produtos associados (pode ser múltiplos)
  # gateway_type: Tipo de gateway usado (ASAAS, Pagar.me)
  # status: Status atual do pagamento (pending, paid, failed)
  # charge_type: Tipo de cobrança (recorrente, avulso)
  # gateway_transaction_id: ID da transação no gateway externo
  # gateway_response_data: Dados completos da resposta do gateway (JSON)
  # amount: Valor da cobrança
  # due_date: Data de vencimento
  # paid_at: Data de pagamento (quando aprovado)
  # failed_at: Data de falha (quando rejeitado)
  # old_type: Gateway de origem (para migração)
  # old_id: ID original no gateway antigo (para migração)
  # created_at: Data de criação
  # updated_at: Data de atualização

  # Relacionamentos
  belongs_to :client, foreign_key: :user_id
  has_many :payment_products
  has_many :products, through: :payment_products

  # Enums
  enum status: {
    pending: 'pending',
    paid: 'paid',
    failed: 'failed',
    cancelled: 'cancelled',
    refunded: 'refunded'
  }

  enum charge_type: {
    recorrente: 'recorrente',
    avulso: 'avulso'
  }

  enum gateway_type: {
    asaas: 'ASAAS',
    pagarme: 'Pagar.me'
  }

  # Validações
  validates :transaction_id, presence: true, uniqueness: true
  validates :user_id, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true
  validates :charge_type, presence: true
  validates :gateway_type, presence: true

  # Métodos de instância

  # Verifica se o pagamento está aprovado
  def approved?
    paid?
  end

  # Verifica se o pagamento falhou
  def failed?
    status == 'failed'
  end

  # Verifica se o pagamento está pendente
  def pending?
    status == 'pending'
  end

  # Marca o pagamento como aprovado
  def mark_as_paid(gateway_data = {})
    update(
      status: :paid,
      paid_at: Time.current,
      gateway_response_data: gateway_data,
      gateway_transaction_id: gateway_data[:transaction_id]
    )
  end

  # Marca o pagamento como falhado
  def mark_as_failed(gateway_data = {})
    update(
      status: :failed,
      failed_at: Time.current,
      gateway_response_data: gateway_data,
      gateway_transaction_id: gateway_data[:transaction_id]
    )
  end

  # Verifica se o pagamento foi migrado do ASAAS
  def migrated_from_asaas?
    old_type == 'ASAAS' && gateway_type == 'pagarme'
  end

  # Retorna o valor formatado
  def formatted_amount
    "R$ #{format('%.2f', amount)}"
  end

  # Verifica se o pagamento está vencido
  def overdue?
    pending? && due_date.present? && due_date < Date.current
  end

  # Métodos de classe

  # Cria um novo pagamento pendente
  def self.create_pending_payment(client_id:, products_ids:, amount:, charge_type:, gateway_type: :pagarme, due_date: nil)
    create(
      transaction_id: generate_transaction_id,
      user_id: client_id,
      amount: amount,
      charge_type: charge_type,
      gateway_type: gateway_type,
      status: :pending,
      due_date: due_date || default_due_date,
      products_ids: Array(products_ids)
    )
  end

  # Busca pagamentos por cliente
  def self.by_client(client_id)
    where(user_id: client_id)
  end

  # Busca pagamentos por produto
  def self.by_product(product_id)
    joins(:payment_products).where(payment_products: { product_id: product_id })
  end

  # Busca pagamentos recorrentes
  def self.recurring
    where(charge_type: :recorrente)
  end

  # Busca pagamentos avulsos
  def self.one_time
    where(charge_type: :avulso)
  end

  # Busca pagamentos migrados do ASAAS
  def self.migrated_from_asaas
    where(old_type: 'ASAAS', gateway_type: :pagarme)
  end

  # Gera um ID único de transação
  def self.generate_transaction_id
    "TXN#{Time.current.to_i}#{SecureRandom.hex(4).upcase}"
  end

  # Data de vencimento padrão (30 dias)
  def self.default_due_date
    Date.current + 30.days
  end
end

