# frozen_string_literal: true

# Controller para gerenciar produtos
class ProductsController < ApplicationController
  before_action :set_product, only: [:show, :update, :destroy, :payments, :clients]

  # GET /products
  # Lista todos os produtos
  def index
    @products = Product.all
    @products = @products.where(product_type: params[:product_type]) if params[:product_type].present?
    @products = @products.where(active: params[:active]) if params[:active].present?

    render json: @products, status: :ok
  end

  # GET /products/:id
  # Consulta um produto específico
  def show
    render json: @product, status: :ok
  end

  # POST /products
  # Cria um novo produto
  def create
    @product = Product.new(product_params)
    @product.active = true

    if @product.save
      render json: @product, status: :created
    else
      render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /products/:id
  # Atualiza um produto
  def update
    if @product.update(product_params)
      render json: @product, status: :ok
    else
      render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /products/:id
  # Remove um produto (soft delete - desativa)
  def destroy
    @product.deactivate
    render json: { message: 'Produto desativado com sucesso' }, status: :ok
  end

  # GET /products/:id/payments
  # Lista todos os pagamentos de um produto
  def payments
    @payments = @product.payments.order(created_at: :desc)
    render json: @payments, status: :ok
  end

  # GET /products/:id/clients
  # Lista todos os clientes de um produto
  def clients
    @clients = @product.clients.where(active: true)
    render json: @clients, status: :ok
  end

  private

  def set_product
    @product = Product.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Produto não encontrado' }, status: :not_found
  end

  def product_params
    params.require(:product).permit(
      :name,
      :code,
      :product_type,
      :description,
      :base_price,
      :active
    )
  end
end

