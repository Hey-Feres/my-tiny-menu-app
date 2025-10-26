# spec/services/importers/restaurant_menu_importer_spec.rb
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Importers::RestaurantMenuImporterService do
  let(:file_path) { Rails.root.join('seed-file.json') }
  let(:payload)   { File.read(file_path) }

  describe '.call (happy path)' do
    it 'returns success true' do
      result = described_class.call(raw_body: payload)
      expect(result.success).to eq(true)
    end

    it 'returns created count 7' do
      result = described_class.call(raw_body: payload)
      expect(result.summary[:created]).to eq(7)
    end

    it 'returns skipped count 0' do
      result = described_class.call(raw_body: payload)
      expect(result.summary[:skipped]).to eq(0)
    end

    it 'returns failed count 0' do
      result = described_class.call(raw_body: payload)
      expect(result.summary[:failed]).to eq(0)
    end

    it 'sets http status to :created' do
      result = described_class.call(raw_body: payload)
      expect(result.http_status).to eq(:created)
    end

    it 'creates two restaurants' do
      expect { described_class.call(raw_body: payload) }.to change(Restaurant, :count).by(2)
    end

    it 'creates four menus' do
      expect { described_class.call(raw_body: payload) }.to change(Menu, :count).by(4)
    end

    it 'creates seven menu items' do
      expect { described_class.call(raw_body: payload) }.to change(MenuItem, :count).by(7)
    end

    it 'returns logs array' do
      result = described_class.call(raw_body: payload)
      expect(result.logs).to be_an(Array)
    end
  end

  describe 'error handling' do
    it 'returns success false on invalid json' do
      result = described_class.call(raw_body: '{oops')
      expect(result.success).to eq(false)
    end

    it 'sets http status to :unprocessable_entity on invalid json' do
      result = described_class.call(raw_body: '{oops')
      expect(result.http_status).to eq(:unprocessable_entity)
    end

    it 'returns error message on invalid json' do
      result = described_class.call(raw_body: '{oops')
      expect(result.to_h[:error]).to eq('Invalid JSON')
    end

    it 'returns success false when no input provided' do
      result = described_class.call(raw_body: nil)
      expect(result.success).to eq(false)
    end

    it 'sets http status to :bad_request when no input provided' do
      result = described_class.call(raw_body: nil)
      expect(result.http_status).to eq(:bad_request)
    end

    it 'returns error message when no input provided' do
      result = described_class.call(raw_body: '')
      expect(result.to_h[:error]).to eq('No JSON provided')
    end
  end
end
