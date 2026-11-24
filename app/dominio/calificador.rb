require_relative '../mensajes'
require_relative 'calificacion'
require_relative 'errores'

class Calificador
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def calificar(chat_id, codigo, puntaje)
    calificacion = @puerto_api.registrar_calificacion(
      Calificacion.new(chat_id: chat_id.to_s, codigo: codigo, puntaje: puntaje.to_i)
    )
    Mensajes.mensaje_calificacion_registrada(calificacion.descripcion, puntaje)
  rescue ApiError
    Mensajes.mensaje_calificacion_error
  end
end
