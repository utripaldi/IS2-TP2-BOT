require_relative '../dominio/sugerencia_detallada'
require_relative '../dominio/sugerencias_clima'
require_relative '../dominio/sugerencias_likes'
require_relative '../dominio/sugerencias_vacias'
require_relative './presentador_sugerencia_detallada'
require_relative './presentador_sugerencias_clima'
require_relative './presentador_sugerencias_likes'

class PresentadorSugerencias
  MENSAJE_SIN_SUGERENCIAS = '🍿😕 Por el momento no tenemos sugerencias disponibles para vos.'.freeze

  def self.render(sugerencia)
    case sugerencia
    when SugerenciaDetallada
      PresentadorSugerenciaDetallada.render(sugerencia)
    when SugerenciasClima
      PresentadorSugerenciasClima.render(sugerencia)
    when SugerenciasLikes
      PresentadorSugerenciasLikes.render(sugerencia)
    else
      MENSAJE_SIN_SUGERENCIAS
    end
  end

  def self.error
    '❌ Ocurrió un error al obtener las sugerencias. Por favor, intentá nuevamente más tarde.'
  end
end
