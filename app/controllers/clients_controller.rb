# frozen_string_literal: true

# Controller para gerenciar clientes
class ClientsController < ApplicationController
  before_action :set_client, only: [:show, :update, :destroy, :payments, :products]

  # GET /clients
  # Lista todos os clientes
  def index
    @clients = Client.all
    @clients = @clients.where(client_type: params[:client_type]) if params[:client_type].present?
    @clients = @clients.where(active: params[:active]) if params[:active].present?

    render json: @clients, status: :ok
  end

  # GET /clients/:id
  # Consulta um cliente específico
  def show
    render json: @client, status: :ok
  end

  # POST /clients
  # Cria um novo cliente
  def create
    @client = Client.new(client_params)
    @client.active = true

    if @client.save
      render json: @client, status: :created
    else
      render json: { errors: @client.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /clients/:id
  # Atualiza um cliente
  def update
    if @client.update(client_params)
      render json: @client, status: :ok
    else
      render json: { errors: @client.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /clients/:id
  # Remove um cliente (soft delete - desativa)
  def destroy
    @client.deactivate
    render json: { message: 'Cliente desativado com sucesso' }, status: :ok
  end

  # GET /clients/:id/payments
  # Lista todos os pagamentos de um cliente
  def payments
    @payments = @client.payments.order(created_at: :desc)
    render json: @payments, status: :ok
  end

  # GET /clients/:id/products
  # Lista todos os produtos de um cliente
  def products
    @products = @client.products.where(active: true)
    render json: @products, status: :ok
  end

  private

  def set_client
    @client = Client.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Cliente não encontrado' }, status: :not_found
  end

  def client_params
    params.require(:client).permit(
      :name,
      :document,
      :email,
      :phone,
      :client_type,
      :active
    )
  end
end

