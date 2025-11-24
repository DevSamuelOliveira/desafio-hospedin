# frozen_string_literal: true

# Modelo de domínio para relacionamento entre Cliente e Produto
# Representa quais produtos um cliente possui acesso
class ClientProduct < ApplicationRecord
  # Atributos principais
  # id: ID único (PK)
  # client_id: ID do cliente
  # product_id: ID do produto
  # active: Se o produto está ativo para o cliente
  # started_at: Data de início do produto para o cliente
  # ended_at: Data de término do produto para o cliente (se houver)
  # created_at: Data de criação
  # updated_at: Data de atualização

  # Relacionamentos
  belongs_to :client
  belongs_to :product

  # Validações
  validates :client_id, presence: true
  validates :product_id, presence: true
  validate :end_date_after_start_date

  # Métodos de instância

  # Verifica se o produto está ativo para o cliente
  def active?
    active == true && (ended_at.nil? || ended_at > Date.current)
  end

  # Ativa o produto para o cliente
  def activate
    update(active: true, started_at: Date.current) unless started_at.present?
  end

  # Desativa o produto para o cliente
  def deactivate
    update(active: false, ended_at: Date.current)
  end

  # Validação customizada
  def end_date_after_start_date
    return unless started_at.present? && ended_at.present?

    errors.add(:ended_at, 'deve ser posterior à data de início') if ended_at < started_at
  end
end

