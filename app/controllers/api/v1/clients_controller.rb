# frozen_string_literal: true

module Api
  module V1
    # Controller para gerenciar clientes (versão 1 da API)
    class ClientsController < ApplicationController
      before_action :set_client, only: [:show, :update, :destroy, :payments, :products]

      # GET /api/v1/clients
      def index
        @clients = Client.all
        @clients = @clients.where(client_type: params[:client_type]) if params[:client_type].present?
        @clients = @clients.where(active: params[:active]) if params[:active].present?

        render json: @clients, status: :ok
      end

      # GET /api/v1/clients/:id
      def show
        render json: @client, status: :ok
      end

      # POST /api/v1/clients
      def create
        @client = Client.new(client_params)
        @client.active = true

        if @client.save
          render json: @client, status: :created
        else
          render json: { errors: @client.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/clients/:id
      def update
        if @client.update(client_params)
          render json: @client, status: :ok
        else
          render json: { errors: @client.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/clients/:id
      def destroy
        @client.deactivate
        render json: { message: 'Cliente desativado com sucesso' }, status: :ok
      end

      # GET /api/v1/clients/:id/payments
      def payments
        @payments = @client.payments.order(created_at: :desc)
        render json: @payments, status: :ok
      end

      # GET /api/v1/clients/:id/products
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
  end
end

