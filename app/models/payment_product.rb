# frozen_string_literal: true

# Modelo de domínio para relacionamento entre Pagamento e Produto
# Tabela de junção para permitir múltiplos produtos em um pagamento
class PaymentProduct < ApplicationRecord
  # Atributos principais
  # id: ID único (PK)
  # payment_id: ID do pagamento
  # product_id: ID do produto
  # quantity: Quantidade do produto
  # unit_price: Preço unitário do produto
  # total_price: Preço total (quantity * unit_price)
  # created_at: Data de criação
  # updated_at: Data de atualização

  # Relacionamentos
  belongs_to :payment
  belongs_to :product

  # Validações
  validates :payment_id, presence: true
  validates :product_id, presence: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than: 0 }
  validates :total_price, presence: true, numericality: { greater_than: 0 }

  # Callbacks
  before_validation :calculate_total_price

  # Métodos de instância

  # Calcula o preço total
  def calculate_total_price
    return unless quantity.present? && unit_price.present?

    self.total_price = quantity * unit_price
  end

  # Retorna o preço total formatado
  def formatted_total_price
    "R$ #{format('%.2f', total_price)}"
  end

  # Retorna o preço unitário formatado
  def formatted_unit_price
    "R$ #{format('%.2f', unit_price)}"
  end
end

