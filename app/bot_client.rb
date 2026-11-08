require 'telegram/bot'
require "#{File.dirname(__FILE__)}/../app/routes"
require 'semantic_logger'
require_relative 'dominio/gestor_conversacion'
require_relative 'adaptadores/adaptador_gemini'
require_relative 'adaptadores/adaptador_api'

class BotClient
  attr_reader :gestor_conversacion

  def initialize(adaptador_api, adaptador_ia, token = ENV['TELEGRAM_TOKEN'], log_level = ENV['LOG_LEVEL'] || 'error', log_url = ENV['LOG_URL'])
    @token = token
    @username = ENV['TELEGRAM_USERNAME']
    configurar_logger(log_level, log_url)
    configurar_conversacion(adaptador_api, adaptador_ia)
  end

  def start
    @logger.info "Starting bot version:#{Version.current}"
    @logger.info "username is #{@username}"
    @logger.info "token is #{@token}"
    run_client do |bot|
      bot.listen { |message| handle_message(message, bot) }
    rescue StandardError => e
      @logger.fatal e.message
    end
  end

  def run_once
    run_client do |bot|
      bot.fetch_updates { |message| handle_message(message, bot) }
    end
  end

  private

  def configurar_logger(log_level, log_url)
    SemanticLogger.default_level = log_level.to_sym
    SemanticLogger.add_appender(io: $stdout)
    unless log_url.nil? || log_url.empty?
      SemanticLogger.add_appender(
        appender: :http,
        url: log_url,
        application: 'bot',
        header: {
          'Authorization' => "Bearer #{ENV['LOG_TOKEN']}",
          'Content-Type' => 'application/x-ndjson'
        }
      )
    end
    @logger = SemanticLogger['BotClient']
  end

  def configurar_conversacion(adaptador_api, adaptador_ia)
    @gestor_conversacion = GestorConversacion.new(adaptador_api, adaptador_ia)
    Routes.gestor_conversacion = @gestor_conversacion
  end

  def run_client(&block)
    Telegram::Bot::Client.run(@token, logger: @logger) { |bot| block.call bot }
  end

  def handle_message(message, bot)
    return unless message.is_a?(Telegram::Bot::Types::Message) || message.is_a?(Telegram::Bot::Types::CallbackQuery)

    @logger.debug "From: @#{message.from&.username}, message: #{message.inspect}"

    Routes.new.handle(bot, message)
  end
end
