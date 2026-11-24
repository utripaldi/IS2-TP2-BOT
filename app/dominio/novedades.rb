require_relative '../mensajes'
require_relative 'errores'

class Novedades
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def para(_usuario = nil)
    Mensajes.mensaje_novedades(@puerto_api.obtener_novedades)
  rescue ApiError
    Mensajes.mensaje_novedades_error
  end
end
