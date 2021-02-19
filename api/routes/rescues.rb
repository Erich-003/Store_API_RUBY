# frozen_string_literal: true

module Rescues
  ACCESS_CONTroll_CORS = { 'Access-Controll-Allow-Origin' => '*' }.freeze
  def self.included(base)
    base.class_eval do
      rescue_from RuntimeError do |e|
        error!({ status: 'fail', message: e.message }, 500, ACCESS_CONTroll_CORS)
      end
    end
  end
end
