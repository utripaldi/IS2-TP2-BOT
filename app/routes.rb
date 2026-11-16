require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/tv/series"
require "#{File.dirname(__FILE__)}/mensajes"

class Routes
  include Routing

  class << self
    attr_accessor :gestor_conversacion
  end

  on_message '/start' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{message.from.first_name}")
  end

  on_message_pattern %r{/say_hi (?<name>.*)} do |bot, message, args|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{args['name']}")
  end

  on_message '/stop' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Chau, #{message.from.username}")
  end

  on_message '/time' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "La hora es, #{Time.now}")
  end

  on_message '/tv' do |bot, message|
    kb = [Tv::Series.all.map do |tv_serie|
      Telegram::Bot::Types::InlineKeyboardButton.new(text: tv_serie.name, callback_data: tv_serie.id.to_s)
    end]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(chat_id: message.chat.id, text: 'Quien se queda con el trono?', reply_markup: markup)
  end

  on_message '/busqueda_centro' do |bot, message|
    kb = [[
      Telegram::Bot::Types::KeyboardButton.new(text: 'Compartime tu ubicacion', request_location: true)
    ]]
    markup = Telegram::Bot::Types::ReplyKeyboardMarkup.new(keyboard: kb)
    bot.api.send_message(chat_id: message.chat.id, text: 'Busqueda por ubicacion', reply_markup: markup)
  end

  on_location_response do |bot, message|
    response = "Ubicacion es Lat:#{message.location.latitude} - Long:#{message.location.longitude}"
    puts response
    bot.api.send_message(chat_id: message.chat.id, text: response)
  end

  on_response_to 'Quien se queda con el trono?' do |bot, message|
    response = Tv::Series.handle_response message.data
    bot.api.send_message(chat_id: message.message.chat.id, text: response)
  end

  on_callback_data(/\Acalificar:(?<codigo>[^:]+):(?<puntaje>[1-5])\z/) do |bot, message, args|
    respuesta = Routes.gestor_conversacion.calificar(
      message.message.chat.id,
      args['codigo'],
      args['puntaje']
    )
    bot.api.answer_callback_query(callback_query_id: message.id)
    bot.api.send_message(chat_id: message.message.chat.id, text: respuesta)
    bot.logger.info("Mensaje de respuesta: #{respuesta} ")
  end

  on_message '/version' do |bot, message|
    respuesta = Version.current
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("Mensaje de respuesta: #{respuesta} ")
  end

  default do |bot, message|
    texto = message.text.to_s
    respuesta = if texto.start_with?('/')
                  Mensajes.mensaje_comando_desconocido
                else
                  Routes.gestor_conversacion
                  Routes.gestor_conversacion.procesar_mensaje(
                    message.chat.id,
                    message.from&.username,
                    texto
                  )
                end
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("Mensaje de respuesta: #{respuesta} ")
  end
end
