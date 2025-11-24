# frozen_string_literal: true

# Modelo de domínio para Tipo de Cobrança
# Enum/Value Object para representar os tipos de cobrança (recorrente ou avulso)
class ChargeType
  # Tipos possíveis
  RECORRENTE = 'recorrente'
  AVULSO = 'avulso'

  # Todos os tipos válidos
  VALID_TYPES = [RECORRENTE, AVULSO].freeze

  attr_reader :value

  def initialize(value)
    raise ArgumentError, "Tipo de cobrança inválido: #{value}" unless VALID_TYPES.include?(value.to_s)

    @value = value.to_s
  end

  # Métodos de instância

  # Verifica se é recorrente
  def recorrente?
    value == RECORRENTE
  end

  # Verifica se é avulso
  def avulso?
    value == AVULSO
  end

  # Retorna a descrição do tipo
  def description
    case value
    when RECORRENTE then 'Recorrente'
    when AVULSO then 'Avulso'
    else 'Desconhecido'
    end
  end

  # Retorna a periodicidade esperada (para recorrentes)
  def periodicity
    return nil unless recorrente?

    'monthly' # Pode ser expandido para daily, weekly, monthly, quarterly, yearly
  end

  # Comparação
  def ==(other)
    other.is_a?(ChargeType) && value == other.value
  end

  def to_s
    value
  end

  # Métodos de classe

  # Cria um tipo recorrente
  def self.recorrente
    new(RECORRENTE)
  end

  # Cria um tipo avulso
  def self.avulso
    new(AVULSO)
  end

  # Verifica se um valor é um tipo válido
  def self.valid?(value)
    VALID_TYPES.include?(value.to_s)
  end

  # Retorna todos os tipos válidos
  def self.all
    VALID_TYPES.map { |type| new(type) }
  end
end

