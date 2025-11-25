# frozen_string_literal: true

# Controller para receber webhooks do gateway de pagamento (Pagar.me)
# Notificações sobre mudanças de status de pagamentos
class WebhooksController < ApplicationController
  # Desabilita verificação de CSRF token para webhooks
  skip_before_action :verify_authenticity_token

  # POST /webhooks/pagarme
  # Recebe notificações do Pagar.me
  def pagarme
    webhook_data = JSON.parse(request.body.read)

    case webhook_data['type']
    when 'transaction'
      handle_transaction_webhook(webhook_data)
    when 'subscription'
      handle_subscription_webhook(webhook_data)
    else
      render json: { message: 'Tipo de webhook não suportado' }, status: :ok
    end
  rescue JSON::ParserError => e
    render json: { error: 'JSON inválido' }, status: :bad_request
  rescue StandardError => e
    Rails.logger.error "Erro ao processar webhook: #{e.message}"
    render json: { error: 'Erro ao processar webhook' }, status: :internal_server_error
  end

  # POST /webhooks/asaas
  # Recebe notificações do ASAAS (para migração/legado)
  def asaas
    webhook_data = JSON.parse(request.body.read)

    # Processa webhook do ASAAS (se necessário durante migração)
    handle_asaas_webhook(webhook_data)

    render json: { message: 'Webhook processado' }, status: :ok
  rescue JSON::ParserError => e
    render json: { error: 'JSON inválido' }, status: :bad_request
  rescue StandardError => e
    Rails.logger.error "Erro ao processar webhook ASAAS: #{e.message}"
    render json: { error: 'Erro ao processar webhook' }, status: :internal_server_error
  end

  private

  # Processa webhook de transação do Pagar.me
  def handle_transaction_webhook(webhook_data)
    transaction = webhook_data['transaction'] || webhook_data
    transaction_id = transaction['id'] || transaction['transaction_id']

    payment = Payment.find_by(gateway_transaction_id: transaction_id) ||
              Payment.find_by(transaction_id: transaction_id)

    unless payment
      Rails.logger.warn "Pagamento não encontrado para transação: #{transaction_id}"
      return render json: { message: 'Pagamento não encontrado' }, status: :ok
    end

    status = map_gateway_status(transaction['status'])

    case status
    when 'paid', 'approved'
      payment.mark_as_paid(transaction)
    when 'failed', 'refused', 'rejected'
      payment.mark_as_failed(transaction)
    when 'refunded'
      payment.update(status: :refunded, gateway_response_data: transaction)
    end

    render json: { message: 'Webhook processado com sucesso' }, status: :ok
  end

  # Processa webhook de assinatura do Pagar.me
  def handle_subscription_webhook(webhook_data)
    subscription_data = webhook_data['subscription'] || webhook_data
    subscription_id = subscription_data['id']

    subscription = Subscription.find_by(gateway_subscription_id: subscription_id)

    unless subscription
      Rails.logger.warn "Assinatura não encontrada: #{subscription_id}"
      return render json: { message: 'Assinatura não encontrada' }, status: :ok
    end

    status = map_subscription_status(subscription_data['status'])

    subscription.update(
      status: status,
      gateway_response_data: subscription_data
    )

    render json: { message: 'Webhook de assinatura processado' }, status: :ok
  end

  # Processa webhook do ASAAS (legado)
  def handle_asaas_webhook(webhook_data)
    # Implementação para processar webhooks do ASAAS durante migração
    # Pode ser usado para sincronizar dados durante o período de transição
    Rails.logger.info "Webhook ASAAS recebido: #{webhook_data}"
  end

  # Mapeia status do gateway para status interno
  def map_gateway_status(gateway_status)
    case gateway_status.to_s.downcase
    when 'paid', 'approved', 'authorized'
      'paid'
    when 'failed', 'refused', 'rejected', 'error'
      'failed'
    when 'refunded', 'reversed'
      'refunded'
    when 'pending', 'waiting_payment', 'processing'
      'pending'
    else
      'pending'
    end
  end

  # Mapeia status de assinatura do gateway
  def map_subscription_status(gateway_status)
    case gateway_status.to_s.downcase
    when 'active', 'paid'
      'active'
    when 'cancelled', 'canceled'
      'cancelled'
    when 'paused', 'suspended'
      'paused'
    when 'expired', 'ended'
      'expired'
    else
      'active'
    end
  end
end

