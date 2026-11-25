require 'telegram/bot'
require 'securerandom'
require "#{File.dirname(__FILE__)}/../app/routes"
require 'semantic_logger'
require_relative 'dominio/calificador'
require_relative 'dominio/asistente_conversacion'
require_relative 'adaptadores/adaptador_gemini'
require_relative 'adaptadores/adaptador_api'

class BotClient
  attr_reader :asistente_conversacion, :calificador

  def initialize(adaptador_api, adaptador_ia, token = ENV['TELEGRAM_TOKEN'], log_level = ENV['LOG_LEVEL'] || 'error', log_url = ENV['LOG_URL'])
    @token = token
    @username = ENV['TELEGRAM_USERNAME']
    configurar_logger(log_level, log_url)
    configurar_conversacion(adaptador_api, adaptador_ia)
  end

  def start
    @logger.info "Starting bot at version:#{Version.current}"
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
    @asistente_conversacion = AsistenteConversacion.new(adaptador_ia, adaptador_api)
    @calificador = Calificador.new(adaptador_api)
    Routes.asistente_conversacion = @asistente_conversacion
    Routes.calificador = @calificador
  end

  def run_client(&block)
    Telegram::Bot::Client.run(@token, logger: @logger) { |bot| block.call bot }
  end

  def handle_message(message, bot)
    return unless message.is_a?(Telegram::Bot::Types::Message) || message.is_a?(Telegram::Bot::Types::CallbackQuery)

    correlation_id = extraer_correlation_id(message)
    Thread.current[:cid] = correlation_id
    SemanticLogger.tagged(correlation_id) do
      @logger.debug "From: @#{message.from&.username}, message: #{message.inspect}"
      Routes.new.handle(bot, message)
    end
  end

  def extraer_correlation_id(message)
    if message.is_a?(Telegram::Bot::Types::Message)
      "cid:#{message.chat.id}-#{message.message_id}"
    elsif message.is_a?(Telegram::Bot::Types::CallbackQuery)
      chat_id = message.message&.chat&.id
      msg_id = message.message&.message_id || message.id
      "cid:#{chat_id}-#{msg_id}"
    else
      "cid:#{SecureRandom.uuid}"
    end
  end
end
