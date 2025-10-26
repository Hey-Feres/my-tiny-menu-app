# frozen_string_literal: true

class ImporterController < ApplicationController
  def create
    result = Importers::RestaurantMenuImporterService.call(
      file: params[:file],
      raw_body: request.body.read
    )

    render json: result.to_h, status: result.http_status
  end
end
