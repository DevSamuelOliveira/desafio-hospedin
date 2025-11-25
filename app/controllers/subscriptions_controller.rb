# frozen_string_literal: true

# Controller para gerenciar assinaturas recorrentes
class SubscriptionsController < ApplicationController
  before_action :set_subscription, only: [:show, :update, :cancel, :pause, :resume, :charge]

  # GET /subscriptions
  # Lista todas as assinaturas
  def index
    @subscriptions = Subscription.all
    @subscriptions = @subscriptions.where(client_id: params[:client_id]) if params[:client_id].present?
    @subscriptions = @subscriptions.where(status: params[:status]) if params[:status].present?
    @subscriptions = @subscriptions.where(product_id: params[:product_id]) if params[:product_id].present?

    render json: @subscriptions, status: :ok
  end

  # GET /subscriptions/:id
  # Consulta uma assinatura específica
  def show
    render json: @subscription, status: :ok
  end

  # POST /subscriptions
  # Cria uma nova assinatura recorrente
  def create
    @subscription = Subscription.new(subscription_params)
    @subscription.status = :active
    @subscription.gateway_type = :pagarme # Gateway padrão
    @subscription.next_charge_date = calculate_next_charge_date

    if @subscription.save
      # Cria o primeiro pagamento
      create_initial_payment
      render json: @subscription, status: :created
    else
      render json: { errors: @subscription.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /subscriptions/:id
  # Atualiza uma assinatura
  def update
    if @subscription.update(subscription_params)
      render json: @subscription, status: :ok
    else
      render json: { errors: @subscription.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /subscriptions/:id/cancel
  # Cancela uma assinatura
  def cancel
    if @subscription.cancel
      render json: @subscription, status: :ok
    else
      render json: { errors: @subscription.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /subscriptions/:id/pause
  # Pausa uma assinatura
  def pause
    if @subscription.pause
      render json: @subscription, status: :ok
    else
      render json: { errors: @subscription.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /subscriptions/:id/resume
  # Retoma uma assinatura pausada
  def resume
    if @subscription.resume
      render json: @subscription, status: :ok
    else
      render json: { errors: @subscription.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /subscriptions/:id/charge
  # Processa uma cobrança da assinatura
  def charge
    unless @subscription.active?
      return render json: { error: 'Apenas assinaturas ativas podem ser cobradas' }, status: :unprocessable_entity
    end

    if @subscription.overdue? || @subscription.next_charge_date <= Date.current
      payment = create_subscription_payment
      if payment&.paid?
        @subscription.record_charge
        render json: { subscription: @subscription, payment: payment }, status: :ok
      else
        render json: { error: 'Falha ao processar cobrança' }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Ainda não é a data de cobrança' }, status: :unprocessable_entity
    end
  end

  # GET /subscriptions/due_today
  # Lista assinaturas que devem ser cobradas hoje
  def due_today
    @subscriptions = Subscription.due_today
    render json: @subscriptions, status: :ok
  end

  # GET /subscriptions/overdue
  # Lista assinaturas vencidas
  def overdue
    @subscriptions = Subscription.overdue
    render json: @subscriptions, status: :ok
  end

  private

  def set_subscription
    @subscription = Subscription.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Assinatura não encontrada' }, status: :not_found
  end

  def subscription_params
    params.require(:subscription).permit(
      :client_id,
      :product_id,
      :amount,
      :periodicity,
      :next_charge_date
    )
  end

  def calculate_next_charge_date
    case subscription_params[:periodicity]
    when 'monthly'
      Date.current + 1.month
    when 'quarterly'
      Date.current + 3.months
    when 'yearly'
      Date.current + 1.year
    else
      Date.current + 1.month
    end
  end

  def create_initial_payment
    Payment.create_pending_payment(
      client_id: @subscription.client_id,
      products_ids: [@subscription.product_id],
      amount: @subscription.amount,
      charge_type: :recorrente,
      gateway_type: :pagarme,
      due_date: @subscription.next_charge_date
    )
  end

  def create_subscription_payment
    payment = Payment.create_pending_payment(
      client_id: @subscription.client_id,
      products_ids: [@subscription.product_id],
      amount: @subscription.amount,
      charge_type: :recorrente,
      gateway_type: :pagarme,
      due_date: Date.current
    )

    # Simula processamento
    gateway_response = {
      transaction_id: "GATEWAY_#{SecureRandom.hex(8)}",
      approved: true,
      status: 'paid',
      processed_at: Time.current
    }

    payment.mark_as_paid(gateway_response)
    payment
  end
end

