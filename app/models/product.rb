# frozen_string_literal: true

# Modelo de domínio para Produto
# Representa um produto que pode ser cobrado (PMS, Motor de Reservas, Channel)
class Product < ApplicationRecord
  # Atributos principais
  # id: ID único do produto (PK)
  # name: Nome do produto
  # code: Código único do produto
  # product_type: Tipo do produto (pms, motor_reservas, channel)
  # description: Descrição do produto
  # base_price: Preço base do produto
  # active: Se o produto está ativo
  # created_at: Data de criação
  # updated_at: Data de atualização

  # Relacionamentos
  has_many :payment_products, dependent: :destroy
  has_many :payments, through: :payment_products
  has_many :client_products, dependent: :destroy
  has_many :clients, through: :client_products

  # Enums
  enum product_type: {
    pms: 'pms',
    motor_reservas: 'motor_reservas',
    channel: 'channel',
    other: 'other'
  }

  # Validações
  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :product_type, presence: true
  validates :base_price, presence: true, numericality: { greater_than: 0 }

  # Métodos de instância

  # Verifica se o produto está ativo
  def active?
    active == true
  end

  # Desativa o produto
  def deactivate
    update(active: false)
  end

  # Ativa o produto
  def activate
    update(active: true)
  end

  # Retorna o preço formatado
  def formatted_price
    "R$ #{format('%.2f', base_price)}"
  end

  # Retorna o total arrecadado com este produto
  def total_revenue
    payments.where(status: :paid).sum(:amount)
  end

  # Retorna a quantidade de pagamentos aprovados
  def approved_payments_count
    payments.where(status: :paid).count
  end

  # Retorna a quantidade de clientes ativos
  def active_clients_count
    clients.where(active: true).count
  end

  # Retorna clientes ativos deste produto
  def active_clients
    clients.where(active: true)
  end

  # Verifica se o produto tem pagamentos recorrentes
  def has_recurring_payments?
    payments.where(charge_type: :recorrente).exists?
  end

  # Retorna pagamentos recorrentes
  def recurring_payments
    payments.where(charge_type: :recorrente)
  end

  # Retorna pagamentos avulsos
  def one_time_payments
    payments.where(charge_type: :avulso)
  end

  # Métodos de classe

  # Busca produtos ativos
  def self.active_products
    where(active: true)
  end

  # Busca produtos por tipo
  def self.by_type(product_type)
    where(product_type: product_type)
  end

  # Busca produtos com maior receita
  def self.top_by_revenue(limit = 10)
    joins(:payments)
      .where(payments: { status: :paid })
      .group('products.id')
      .select('products.*, SUM(payments.amount) as total_revenue')
      .order('total_revenue DESC')
      .limit(limit)
  end
end

