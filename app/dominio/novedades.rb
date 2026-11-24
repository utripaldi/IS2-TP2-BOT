require_relative 'errores'

class Novedades
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def para(_usuario = nil)
    @puerto_api.obtener_novedades
  end
end
