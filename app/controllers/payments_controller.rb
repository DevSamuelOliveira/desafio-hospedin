# frozen_string_literal: true

# Controller para gerenciar pagamentos
# Ações básicas de um gateway de pagamento
class PaymentsController < ApplicationController
  before_action :set_payment, only: [:show, :update, :cancel, :refund, :status]

  # GET /payments
  # Lista todos os pagamentos (com filtros opcionais)
  def index
    @payments = Payment.all

    # Filtros opcionais
    @payments = @payments.where(user_id: params[:client_id]) if params[:client_id].present?
    @payments = @payments.where(status: params[:status]) if params[:status].present?
    @payments = @payments.where(charge_type: params[:charge_type]) if params[:charge_type].present?
    @payments = @payments.where(gateway_type: params[:gateway_type]) if params[:gateway_type].present?

    render json: @payments, status: :ok
  end

  # GET /payments/:id
  # Consulta um pagamento específico
  def show
    render json: @payment, status: :ok
  end

  # POST /payments
  # Cria um novo pagamento (pendente)
  def create
    @payment = Payment.new(payment_params)
    @payment.status = :pending
    @payment.gateway_type = :pagarme # Gateway padrão

    if @payment.save
      # Processa o pagamento no gateway
      process_payment
      render json: @payment, status: :created
    else
      render json: { errors: @payment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /payments/:id
  # Atualiza um pagamento
  def update
    if @payment.update(payment_params)
      render json: @payment, status: :ok
    else
      render json: { errors: @payment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # GET /payments/:id/status
  # Consulta o status de um pagamento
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

  # POST /payments/:id/cancel
  # Cancela um pagamento pendente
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

  # POST /payments/:id/refund
  # Reembolsa um pagamento aprovado
  def refund
    unless @payment.paid?
      return render json: { error: 'Apenas pagamentos aprovados podem ser reembolsados' }, status: :unprocessable_entity
    end

    # Simula processamento de reembolso no gateway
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

  # Simula o processamento do pagamento no gateway (Pagar.me)
  def process_payment
    # Aqui seria feita a integração real com o Pagar.me
    # Por enquanto, simula o processamento
    
    gateway_response = simulate_gateway_processing(@payment)
    
    if gateway_response[:approved]
      @payment.mark_as_paid(gateway_response)
    else
      @payment.mark_as_failed(gateway_response)
    end
  end

  # Simula o processamento no gateway
  def simulate_gateway_processing(payment)
    {
      transaction_id: "GATEWAY_#{SecureRandom.hex(8)}",
      approved: true, # Em produção, isso viria da resposta do gateway
      status: 'paid',
      processed_at: Time.current
    }
  end

  # Simula o processamento de reembolso
  def process_refund
    # Aqui seria feita a integração real com o Pagar.me para reembolso
    true # Simula sucesso
  end
end

