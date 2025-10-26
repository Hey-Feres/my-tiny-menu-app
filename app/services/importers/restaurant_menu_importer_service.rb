# frozen_string_literal: true

module Importers
  class RestaurantMenuImporterService
    Result = Struct.new(:success, :summary, :logs, :error, :http_status, keyword_init: true) do
      def to_h
        return { success:, summary:, logs: } if success

        { success:, error:, summary: summary || { created: 0, skipped: 0, failed: 0 }, logs: logs || [] }
      end
    end

    def self.call(file: nil, raw_body: nil)
      new(file:, raw_body:).call
    end

    attr_accessor :logs, :created, :skipped, :failed

    def initialize(file: nil, raw_body: nil)
      @file     = file
      @raw_body = raw_body
      @logs     = []
      @created  = 0
      @skipped  = 0
      @failed   = 0
    end

    def call
      json_str = normalize_input(@file, @raw_body)
      return Result.new(success: false, error: 'No JSON provided', http_status: :bad_request) if json_str.blank?

      payload = parse_json(json_str)
      return Result.new(success: false, error: 'Invalid JSON', http_status: :unprocessable_entity) if payload.nil?

      import(payload)

      Result.new(
        success: @failed.zero?,
        summary: { created: @created, skipped: @skipped, failed: @failed },
        logs: @logs,
        http_status: (@failed.zero? ? :created : :unprocessable_entity)
      )
    rescue StandardError => e
      Rails.logger.error("[Importer] Unexpected: #{e.class} - #{e.message}")
      Result.new(success: false, error: 'Unexpected error', http_status: :internal_server_error)
    end

    private

    # # # # # #
    # Entry point of the import process
    def import(payload)
      Array(payload['restaurants']).each { |rhash| process_restaurant(rhash) }
    end

    # # # # # #
    # Input helpers
    # Responsibles for normalizing and parsing the input file

    def normalize_input(file, raw_body)
      return file.read if file.respond_to?(:read)
      return file.to_s if file.present?
      raw_body.presence
    end

    def parse_json(str)
      JSON.parse(str)
    rescue JSON::ParserError
      nil
    end

    # # # # # #
    # Handlers
    # Each handler is responsible for handling the create/update of a record type

    def process_restaurant(rhash)
      rname = safe_string(rhash['name'])
      unless present?(rname)
        @logs << log_line(scope: 'restaurant', name: rname, result: 'fail', message: 'missing restaurant name')
        @failed += 1
        return
      end

      restaurant = Restaurant.find_or_create_by(name: rname)
      @logs << log_line(scope: 'restaurant', id: restaurant.id, name: restaurant.name, result: 'ok', message: 'found_or_created')

      Array(rhash['menus']).each { |mhash| process_menu(restaurant, mhash) }
    end

    def process_menu(restaurant, mhash)
      mname = safe_string(mhash['name'])
      unless present?(mname)
        @logs << log_line(scope: 'menu', restaurant_id: restaurant.id, name: mname, result: 'fail', message: 'missing menu name')
        @failed += 1
        return
      end

      menu = restaurant.menus.find_or_create_by(name: mname)
      @logs << log_line(scope: 'menu', id: menu.id, restaurant_id: restaurant.id, name: menu.name, result: 'ok', message: 'found_or_created')

      items = Array(mhash['menu_items']).presence || Array(mhash['dishes'])
      items.each { |ihash| process_item(restaurant, menu, ihash) }
    end

    def process_item(restaurant, menu, ihash)
      iname = safe_string(ihash['name'])
      price = ihash['price']

      unless present?(iname)
        @logs << log_line(scope: 'menu_item', menu_id: menu.id, name: iname, result: 'fail', message: 'missing item name')
        @failed += 1
        return
      end

      price_cents = to_cents(price)
      if price_cents.nil? || price_cents.negative?
        @logs << log_line(scope: 'menu_item', menu_id: menu.id, name: iname, result: 'fail', message: 'invalid price')
        @failed += 1
        return
      end

      item = MenuItem.joins(:menu)
                     .where('LOWER(menu_items.name) = ?', iname.downcase)
                     .where(menus: { restaurant_id: restaurant.id })
                     .first

      if item
        item.assign_attributes(price_cents:, menu:)
        if item.changed?
          if item.save
            @logs << log_line(scope: 'menu_item', id: item.id, menu_id: item.menu_id, name: item.name, result: 'ok', message: 'updated')
          else
            @logs << log_line(scope: 'menu_item', menu_id: menu.id, name: iname, result: 'fail', message: item.errors.full_messages.join(', '))
            @failed += 1
          end
        else
          @logs << log_line(scope: 'menu_item', id: item.id, menu_id: item.menu_id, name: item.name, result: 'ok', message: 'reused')
        end
      else
        item = menu.menu_items.build(name: iname, price_cents:)
        if item.save
          @logs << log_line(scope: 'menu_item', id: item.id, menu_id: menu.id, name: item.name, result: 'ok', message: 'created')
          @created += 1
        else
          @logs << log_line(scope: 'menu_item', menu_id: menu.id, name: iname, result: 'fail', message: item.errors.full_messages.join(', '))
          @failed += 1
        end
      end
    end

    # # # # # #
    # Helpers
    # Reusable helpers for the handlers

    def present?(str)
      str.is_a?(String) && str.strip != ''
    end

    def safe_string(val)
      val.is_a?(String) ? val.strip : nil
    end

    def to_cents(price)
      return nil if price.nil?
      return (price * 100).to_i if price.is_a?(Numeric)

      num = Float(price) rescue nil
      num ? (num * 100).to_i : nil
    end

    def log_line(scope:, result:, message:, **extras)
      { timestamp: Time.current.iso8601, scope:, result:, message:, **extras }
    end
  end
end
