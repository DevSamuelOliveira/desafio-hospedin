# frozen_string_literal: true

module Api
  module V1
    # Controller para gerenciar produtos (versão 1 da API)
    class ProductsController < ApplicationController
      before_action :set_product, only: [:show, :update, :destroy, :payments, :clients]

      # GET /api/v1/products
      def index
        @products = Product.all
        @products = @products.where(product_type: params[:product_type]) if params[:product_type].present?
        @products = @products.where(active: params[:active]) if params[:active].present?

        render json: @products, status: :ok
      end

      # GET /api/v1/products/:id
      def show
        render json: @product, status: :ok
      end

      # POST /api/v1/products
      def create
        @product = Product.new(product_params)
        @product.active = true

        if @product.save
          render json: @product, status: :created
        else
          render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/products/:id
      def update
        if @product.update(product_params)
          render json: @product, status: :ok
        else
          render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/products/:id
      def destroy
        @product.deactivate
        render json: { message: 'Produto desativado com sucesso' }, status: :ok
      end

      # GET /api/v1/products/:id/payments
      def payments
        @payments = @product.payments.order(created_at: :desc)
        render json: @payments, status: :ok
      end

      # GET /api/v1/products/:id/clients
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
  end
end

