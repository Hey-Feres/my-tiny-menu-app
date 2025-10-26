# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Menus API', type: :request do
  let!(:restaurant) { create(:restaurant) }
  let!(:menus) do
    [
      create(:menu, name: 'Main'),
      create(:menu, name: 'Drinks')
    ]
  end

  let(:json_headers) { { 'Content-Type' => 'application/json', 'Accept' => 'application/json' } }

  describe 'GET /menus' do
    it 'responds with success' do
      get '/menus'
      expect(response).to have_http_status(:ok)
    end

    it 'returns all menus' do
      get '/menus'
      expect(body_json.size).to eq(2)
    end

    it 'returns menus with expected keys' do
      get '/menus'
      expect(body_json.first.keys).to include('id', 'name')
    end
  end

  describe 'GET /menus/:id' do
    it 'responds with success' do
      get "/menus/#{menus.first.id}"
      expect(response).to have_http_status(:ok)
    end

    it 'returns the requested menu' do
      menu = menus.first
      get "/menus/#{menu.id}"
      expect(body_json).to include('id' => menu.id, 'name' => menu.name)
    end
  end

  describe 'POST /menus' do
    context 'with valid params' do
      let(:params) { { menu: { name: 'Lunch', restaurant_id: restaurant.id } } }

      it 'creates a menu' do
        expect {
          post '/menus', params: params.to_json, headers: json_headers
        }.to change(Menu, :count).by(1)
      end

      it 'responds with created status' do
        post '/menus', params: params.to_json, headers: json_headers
        expect(response).to have_http_status(:created)
      end

      it 'returns the created menu' do
        post '/menus', params: params.to_json, headers: json_headers
        expect(body_json).to include('name' => 'Lunch')
      end
    end

    context 'with invalid params' do
      it 'does not create with blank name' do
        params = { menu: { name: '   ', restaurant_id: restaurant.id } }
        expect {
          post '/menus', params: params.to_json, headers: json_headers
        }.not_to change(Menu, :count)
      end

      it 'returns error for blank name' do
        params = { menu: { name: '   ', restaurant_id: restaurant.id } }
        post '/menus', params: params.to_json, headers: json_headers
        expect(body_json['name']).to include("can't be blank")
      end

      it 'does not create without restaurant_id' do
        params = { menu: { name: 'No Restaurant' } }
        expect {
          post '/menus', params: params.to_json, headers: json_headers
        }.not_to change(Menu, :count)
      end

      it 'returns error when restaurant_id is missing' do
        params = { menu: { name: 'No Restaurant' } }
        post '/menus', params: params.to_json, headers: json_headers
        expect(body_json.keys).to include('restaurant')
      end
    end
  end

  describe 'PATCH /menus/:id' do
    it 'updates the menu with valid params' do
      menu = menus.first
      patch "/menus/#{menu.id}",
            params: { menu: { name: 'Dinner' } }.to_json,
            headers: json_headers
      expect(body_json['name']).to eq('Dinner')
    end

    it 'returns error with invalid params' do
      menu = menus.first
      patch "/menus/#{menu.id}",
            params: { menu: { name: '   ' } }.to_json,
            headers: json_headers
      expect(body_json['name']).to include("can't be blank")
    end
  end

  describe 'DELETE /menus/:id' do
    it 'destroys the menu' do
      menu = create(:menu, name: 'Temp')
      expect {
        delete "/menus/#{menu.id}"
      }.to change(Menu, :count).by(-1)
    end
  end
end
