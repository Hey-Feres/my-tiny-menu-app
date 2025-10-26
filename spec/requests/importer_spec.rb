# spec/requests/importer_file_upload_spec.rb
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Importer API (file upload)', type: :request do
  let(:seed_path)     { Rails.root.join('seed-file.json') }
  let(:uploaded_file) { Rack::Test::UploadedFile.new(seed_path, 'application/json') }

  describe 'POST /import' do
    it 'responds with created' do
      post '/import', params: { file: uploaded_file }
      expect(response).to have_http_status(:created)
    end

    it 'returns success true' do
      post '/import', params: { file: uploaded_file }
      expect(body_json['success']).to eq(true)
    end

    it 'returns created count 7' do
      post '/import', params: { file: uploaded_file }
      expect(body_json['summary']['created']).to eq(7)
    end

    it 'returns skipped count 0' do
      post '/import', params: { file: uploaded_file }
      expect(body_json['summary']['skipped']).to eq(0)
    end

    it 'returns failed count 0' do
      post '/import', params: { file: uploaded_file }
      expect(body_json['summary']['failed']).to eq(0)
    end

    it 'creates two restaurants' do
      expect {
        post '/import', params: { file: uploaded_file }
      }.to change(Restaurant, :count).by(2)
    end

    it 'creates four menus' do
      expect {
        post '/import', params: { file: uploaded_file }
      }.to change(Menu, :count).by(4)
    end

    it 'creates seven menu items' do
      expect {
        post '/import', params: { file: uploaded_file }
      }.to change(MenuItem, :count).by(7)
    end

    it 'returns logs array' do
      post '/import', params: { file: uploaded_file }
      expect(body_json['logs']).to be_an(Array)
    end
  end

  describe 'error cases' do
    it 'returns bad request when file is missing' do
      post '/import'
      expect(response).to have_http_status(:bad_request)
    end

    it 'returns unprocessable when file has invalid json' do
      Tempfile.create(['bad', '.json']) do |file|
        file.write('{not json')
        file.rewind
        post '/import', params: { file: Rack::Test::UploadedFile.new(file.path, 'application/json') }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    it 'returns bad request when file is empty' do
      Tempfile.create(['empty', '.json']) do |file|
        file.write('')
        file.rewind
        post '/import', params: { file: Rack::Test::UploadedFile.new(file.path, 'application/json') }
        expect(response).to have_http_status(:bad_request)
      end
    end
  end
end
