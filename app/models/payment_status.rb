# frozen_string_literal: true

# Modelo de domínio para Status de Pagamento
# Enum/Value Object para representar os possíveis status de um pagamento
class PaymentStatus
  # Status possíveis
  PENDING = 'pending'
  PAID = 'paid'
  FAILED = 'failed'
  CANCELLED = 'cancelled'
  REFUNDED = 'refunded'

  # Todos os status válidos
  VALID_STATUSES = [PENDING, PAID, FAILED, CANCELLED, REFUNDED].freeze

  # Status finais (não podem ser alterados)
  FINAL_STATUSES = [PAID, FAILED, CANCELLED, REFUNDED].freeze

  # Status que indicam sucesso
  SUCCESS_STATUSES = [PAID].freeze

  # Status que indicam falha
  FAILURE_STATUSES = [FAILED, CANCELLED].freeze

  attr_reader :value

  def initialize(value)
    raise ArgumentError, "Status inválido: #{value}" unless VALID_STATUSES.include?(value.to_s)

    @value = value.to_s
  end

  # Métodos de instância

  # Verifica se é pendente
  def pending?
    value == PENDING
  end

  # Verifica se está pago
  def paid?
    value == PAID
  end

  # Verifica se falhou
  def failed?
    value == FAILED
  end

  # Verifica se foi cancelado
  def cancelled?
    value == CANCELLED
  end

  # Verifica se foi reembolsado
  def refunded?
    value == REFUNDED
  end

  # Verifica se é um status final
  def final?
    FINAL_STATUSES.include?(value)
  end

  # Verifica se é um status de sucesso
  def success?
    SUCCESS_STATUSES.include?(value)
  end

  # Verifica se é um status de falha
  def failure?
    FAILURE_STATUSES.include?(value)
  end

  # Retorna a descrição do status
  def description
    case value
    when PENDING then 'Pendente'
    when PAID then 'Pago'
    when FAILED then 'Falhou'
    when CANCELLED then 'Cancelado'
    when REFUNDED then 'Reembolsado'
    else 'Desconhecido'
    end
  end

  # Retorna a cor do status (para UI)
  def color
    case value
    when PENDING then 'yellow'
    when PAID then 'green'
    when FAILED then 'red'
    when CANCELLED then 'gray'
    when REFUNDED then 'orange'
    else 'gray'
    end
  end

  # Comparação
  def ==(other)
    other.is_a?(PaymentStatus) && value == other.value
  end

  def to_s
    value
  end

  # Métodos de classe

  # Cria um status pendente
  def self.pending
    new(PENDING)
  end

  # Cria um status pago
  def self.paid
    new(PAID)
  end

  # Cria um status falhado
  def self.failed
    new(FAILED)
  end

  # Cria um status cancelado
  def self.cancelled
    new(CANCELLED)
  end

  # Cria um status reembolsado
  def self.refunded
    new(REFUNDED)
  end

  # Verifica se um valor é um status válido
  def self.valid?(value)
    VALID_STATUSES.include?(value.to_s)
  end

  # Retorna todos os status válidos
  def self.all
    VALID_STATUSES.map { |status| new(status) }
  end
end

