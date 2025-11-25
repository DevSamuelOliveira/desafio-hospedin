# frozen_string_literal: true

module Api
  module V1
    # Controller para receber webhooks do gateway de pagamento
    class WebhooksController < ApplicationController
      skip_before_action :verify_authenticity_token

      # POST /api/v1/webhooks/pagarme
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

      # POST /api/v1/webhooks/asaas
      def asaas
        webhook_data = JSON.parse(request.body.read)
        handle_asaas_webhook(webhook_data)
        render json: { message: 'Webhook processado' }, status: :ok
      rescue JSON::ParserError => e
        render json: { error: 'JSON inválido' }, status: :bad_request
      rescue StandardError => e
        Rails.logger.error "Erro ao processar webhook ASAAS: #{e.message}"
        render json: { error: 'Erro ao processar webhook' }, status: :internal_server_error
      end

      private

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

      def handle_asaas_webhook(webhook_data)
        Rails.logger.info "Webhook ASAAS recebido: #{webhook_data}"
      end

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
  end
end

