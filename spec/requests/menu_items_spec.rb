# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'MenuItems API', type: :request do
  let!(:menu) { create(:menu, name: 'Main') }
  let!(:menu_items) do
    [
      create(:menu_item, menu:, name: 'Burger', price_cents: 1990),
      create(:menu_item, menu:, name: 'Fries', price_cents: 990)
    ]
  end

  let(:json_headers) { { 'Content-Type' => 'application/json', 'Accept' => 'application/json' } }

  describe 'GET /menu_items' do
    it 'responds with success' do
      get '/menu_items'
      expect(response).to have_http_status(:ok)
    end

    it 'returns all menu items' do
      get '/menu_items'
      expect(body_json.size).to eq(2)
    end

    it 'returns menu items with correct keys' do
      get '/menu_items'
      expect(body_json.first.keys).to include('id', 'name', 'price_cents', 'menu_id')
    end
  end

  describe 'GET /menu_items/:id' do
    it 'responds with success' do
      item = menu_items.first
      get "/menu_items/#{item.id}"
      expect(response).to have_http_status(:ok)
    end

    it 'returns the requested item data' do
      item = menu_items.first
      get "/menu_items/#{item.id}"
      expect(body_json).to include(
        'id' => item.id,
        'name' => item.name,
        'price_cents' => item.price_cents,
        'menu_id' => menu.id
      )
    end
  end

  describe 'POST /menu_items' do
    context 'with valid params' do
      let(:params) { { menu_item: { name: 'Soda', price_cents: 500, menu_id: menu.id } } }

      it 'creates a menu item' do
        expect {
          post '/menu_items', params: params.to_json, headers: json_headers
        }.to change(MenuItem, :count).by(1)
      end

      it 'responds with created status' do
        post '/menu_items', params: params.to_json, headers: json_headers
        expect(response).to have_http_status(:created)
      end

      it 'returns the created item' do
        post '/menu_items', params: params.to_json, headers: json_headers
        expect(body_json).to include('name' => 'Soda', 'price_cents' => 500, 'menu_id' => menu.id)
      end
    end

    context 'with invalid params' do
      it 'does not create with blank name' do
        params = { menu_item: { name: '   ', price_cents: 500, menu_id: menu.id } }
        expect {
          post '/menu_items', params: params.to_json, headers: json_headers
        }.not_to change(MenuItem, :count)
      end

      it 'returns error for blank name' do
        params = { menu_item: { name: '   ', price_cents: 500, menu_id: menu.id } }
        post '/menu_items', params: params.to_json, headers: json_headers
        expect(body_json['name']).to include("can't be blank")
      end

      it 'returns error for negative price' do
        params = { menu_item: { name: 'Tea', price_cents: -1, menu_id: menu.id } }
        post '/menu_items', params: params.to_json, headers: json_headers
        expect(body_json['price_cents']).to include('must be greater than or equal to 0')
      end

      it 'returns error when menu is missing' do
        params = { menu_item: { name: 'Tea', price_cents: 300 } }
        post '/menu_items', params: params.to_json, headers: json_headers
        expect(body_json.keys).to include('menu')
      end
    end
  end

  describe 'PATCH /menu_items/:id' do
    it 'updates the item with valid params' do
      item = menu_items.first
      patch "/menu_items/#{item.id}",
            params: { menu_item: { name: 'Cheeseburger' } }.to_json,
            headers: json_headers
      expect(body_json['name']).to eq('Cheeseburger')
    end

    it 'returns error with invalid params' do
      item = menu_items.first
      patch "/menu_items/#{item.id}",
            params: { menu_item: { price_cents: -50 } }.to_json,
            headers: json_headers
      expect(body_json['price_cents']).to include('must be greater than or equal to 0')
    end
  end

  describe 'DELETE /menu_items/:id' do
    it 'destroys the item' do
      item = create(:menu_item, menu:, name: 'To Delete', price_cents: 100)
      expect {
        delete "/menu_items/#{item.id}"
      }.to change(MenuItem, :count).by(-1)
    end
  end
end
