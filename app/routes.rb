require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require_relative 'dominio/errores'
require_relative 'presentadores/presentador_calificaciones'
require_relative 'presentadores/presentador_conversacion'

class Routes
  include Routing

  class << self
    attr_accessor :asistente_conversacion, :calificador
  end

  on_message '/start' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{message.from.first_name}")
  end

  on_callback_data(/\Acalificar:(?<codigo>[^:]+):(?<puntaje>[1-5])\z/) do |bot, message, args|
    respuesta = begin
      calificacion = Routes.calificador.calificar(
        message.message.chat.id,
        args['codigo'],
        args['puntaje']
      )
      PresentadorCalificaciones.registrada(calificacion.descripcion, args['puntaje'])
    rescue ApiError
      PresentadorCalificaciones.error
    end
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
                  PresentadorConversacion.comando_desconocido
                else
                  Routes.asistente_conversacion.procesar_mensaje(
                    message.chat.id,
                    message.from&.username,
                    texto
                  )
                end
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("Mensaje de respuesta: #{respuesta} ")
  end
end
