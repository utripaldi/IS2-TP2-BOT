require_relative 'calificacion'
require_relative 'errores'

class Calificador
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def calificar(chat_id, codigo, puntaje)
    @puerto_api.registrar_calificacion(
      Calificacion.new(chat_id: chat_id.to_s, codigo: codigo, puntaje: puntaje.to_i)
    )
  end
end
