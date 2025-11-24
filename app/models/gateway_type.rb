# frozen_string_literal: true

# Modelo de domínio para Tipo de Gateway
# Enum/Value Object para representar os gateways de pagamento suportados
class GatewayType
  # Gateways possíveis
  ASAAS = 'ASAAS'
  PAGARME = 'Pagar.me'

  # Todos os gateways válidos
  VALID_GATEWAYS = [ASAAS, PAGARME].freeze

  attr_reader :value

  def initialize(value)
    raise ArgumentError, "Gateway inválido: #{value}" unless VALID_GATEWAYS.include?(value.to_s)

    @value = value.to_s
  end

  # Métodos de instância

  # Verifica se é ASAAS
  def asaas?
    value == ASAAS
  end

  # Verifica se é Pagar.me
  def pagarme?
    value == PAGARME
  end

  # Retorna a descrição do gateway
  def description
    case value
    when ASAAS then 'ASAAS'
    when PAGARME then 'Pagar.me'
    else 'Desconhecido'
    end
  end

  # Retorna o gateway padrão (Pagar.me)
  def self.default
    new(PAGARME)
  end

  # Verifica se é o gateway atual (Pagar.me)
  def current?
    pagarme?
  end

  # Verifica se é um gateway legado (ASAAS)
  def legacy?
    asaas?
  end

  # Comparação
  def ==(other)
    other.is_a?(GatewayType) && value == other.value
  end

  def to_s
    value
  end

  # Métodos de classe

  # Cria um gateway ASAAS
  def self.asaas
    new(ASAAS)
  end

  # Cria um gateway Pagar.me
  def self.pagarme
    new(PAGARME)
  end

  # Verifica se um valor é um gateway válido
  def self.valid?(value)
    VALID_GATEWAYS.include?(value.to_s)
  end

  # Retorna todos os gateways válidos
  def self.all
    VALID_GATEWAYS.map { |gateway| new(gateway) }
  end
end

