# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Restaurants API', type: :request do
  let!(:restaurants) do
    [
      create(:restaurant, name: 'Batcave Diner'),
      create(:restaurant, name: 'Wayne Tower Cafe')
    ]
  end

  let(:json_headers) { { 'Content-Type' => 'application/json', 'Accept' => 'application/json' } }

  describe 'GET /restaurants' do
    it 'responds with success' do
      get '/restaurants'
      expect(response).to have_http_status(:ok)
    end

    it 'returns all restaurants' do
      get '/restaurants'
      expect(body_json.size).to eq(2)
    end

    it 'returns restaurants with expected keys' do
      get '/restaurants'
      expect(body_json.first.keys).to include('id', 'name')
    end
  end

  describe 'GET /restaurants/:id' do
    it 'responds with success' do
      get "/restaurants/#{restaurants.first.id}"
      expect(response).to have_http_status(:ok)
    end

    it 'returns the requested restaurant' do
      restaurant = restaurants.first
      get "/restaurants/#{restaurant.id}"
      expect(body_json).to include('id' => restaurant.id, 'name' => restaurant.name)
    end
  end

  describe 'POST /restaurants' do
    context 'with valid params' do
      let(:params) { { restaurant: { name: 'Arkham Grill' } } }

      it 'creates a restaurant' do
        expect {
          post '/restaurants', params: params.to_json, headers: json_headers
        }.to change(Restaurant, :count).by(1)
      end

      it 'responds with created status' do
        post '/restaurants', params: params.to_json, headers: json_headers
        expect(response).to have_http_status(:created)
      end

      it 'returns the created restaurant' do
        post '/restaurants', params: params.to_json, headers: json_headers
        expect(body_json).to include('name' => 'Arkham Grill')
      end

      it 'sets Location header' do
        post '/restaurants', params: params.to_json, headers: json_headers
        expect(response.headers['Location']).to be_present
      end
    end

    context 'with invalid params' do
      it 'does not create with blank name' do
        params = { restaurant: { name: '   ' } }
        expect {
          post '/restaurants', params: params.to_json, headers: json_headers
        }.not_to change(Restaurant, :count)
      end

      it 'returns error for blank name' do
        params = { restaurant: { name: '   ' } }
        post '/restaurants', params: params.to_json, headers: json_headers
        expect(body_json['name']).to include("can't be blank")
      end
    end
  end

  describe 'PATCH /restaurants/:id' do
    it 'updates the restaurant with valid params' do
      restaurant = restaurants.first
      patch "/restaurants/#{restaurant.id}",
            params: { restaurant: { name: 'Gotham Bistro' } }.to_json,
            headers: json_headers
      expect(body_json['name']).to eq('Gotham Bistro')
    end

    it 'returns error with invalid params' do
      restaurant = restaurants.first
      patch "/restaurants/#{restaurant.id}",
            params: { restaurant: { name: '   ' } }.to_json,
            headers: json_headers
      expect(body_json['name']).to include("can't be blank")
    end
  end

  describe 'DELETE /restaurants/:id' do
    it 'destroys the restaurant' do
      restaurant = create(:restaurant, name: 'Temp Place')
      expect {
        delete "/restaurants/#{restaurant.id}"
      }.to change(Restaurant, :count).by(-1)
    end
  end
end
