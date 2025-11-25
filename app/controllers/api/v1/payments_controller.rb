# frozen_string_literal: true

module Api
  module V1
    # Controller para gerenciar pagamentos (versão 1 da API)
    class PaymentsController < ApplicationController
      before_action :set_payment, only: [:show, :update, :cancel, :refund, :status]

      # GET /api/v1/payments
      def index
        @payments = Payment.all

        @payments = @payments.where(user_id: params[:client_id]) if params[:client_id].present?
        @payments = @payments.where(status: params[:status]) if params[:status].present?
        @payments = @payments.where(charge_type: params[:charge_type]) if params[:charge_type].present?
        @payments = @payments.where(gateway_type: params[:gateway_type]) if params[:gateway_type].present?

        render json: @payments, status: :ok
      end

      # GET /api/v1/payments/:id
      def show
        render json: @payment, status: :ok
      end

      # POST /api/v1/payments
      def create
        @payment = Payment.new(payment_params)
        @payment.status = :pending
        @payment.gateway_type = :pagarme

        if @payment.save
          process_payment
          render json: @payment, status: :created
        else
          render json: { errors: @payment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/payments/:id
      def update
        if @payment.update(payment_params)
          render json: @payment, status: :ok
        else
          render json: { errors: @payment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/payments/:id/status
      def status
        render json: {
          transaction_id: @payment.transaction_id,
          status: @payment.status,
          description: PaymentStatus.new(@payment.status).description,
          amount: @payment.amount,
          created_at: @payment.created_at,
          updated_at: @payment.updated_at
        }, status: :ok
      end

      # POST /api/v1/payments/:id/cancel
      def cancel
        unless @payment.pending?
          return render json: { error: 'Apenas pagamentos pendentes podem ser cancelados' }, status: :unprocessable_entity
        end

        if @payment.update(status: :cancelled)
          render json: @payment, status: :ok
        else
          render json: { errors: @payment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # POST /api/v1/payments/:id/refund
      def refund
        unless @payment.paid?
          return render json: { error: 'Apenas pagamentos aprovados podem ser reembolsados' }, status: :unprocessable_entity
        end

        if process_refund
          @payment.update(status: :refunded)
          render json: @payment, status: :ok
        else
          render json: { error: 'Falha ao processar reembolso' }, status: :unprocessable_entity
        end
      end

      private

      def set_payment
        @payment = Payment.find_by(transaction_id: params[:id]) || Payment.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Pagamento não encontrado' }, status: :not_found
      end

      def payment_params
        params.require(:payment).permit(
          :user_id,
          :amount,
          :charge_type,
          :due_date,
          :gateway_type,
          product_ids: []
        )
      end

      def process_payment
        gateway_response = simulate_gateway_processing(@payment)
        
        if gateway_response[:approved]
          @payment.mark_as_paid(gateway_response)
        else
          @payment.mark_as_failed(gateway_response)
        end
      end

      def simulate_gateway_processing(payment)
        {
          transaction_id: "GATEWAY_#{SecureRandom.hex(8)}",
          approved: true,
          status: 'paid',
          processed_at: Time.current
        }
      end

      def process_refund
        true
      end
    end
  end
end

