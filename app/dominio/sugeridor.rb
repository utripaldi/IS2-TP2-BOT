require_relative '../mensajes'
require_relative '../presentadores/presentador_sugerencias'
require_relative 'sugerencia_detallada'

class Sugeridor
  def initialize(puerto_api, puerto_ia)
    @puerto_api = puerto_api
    @puerto_ia = puerto_ia
  end

  def para(usuario)
    sugerencia = @puerto_api.obtener_sugerencias(usuario.email)
    return Mensajes.mensaje_sugerencias_error if sugerencia.nil?

    PresentadorSugerencias.render(traducir_sinopsis(sugerencia))
  end

  private

  def traducir_sinopsis(sugerencia)
    return sugerencia unless sugerencia.is_a?(SugerenciaDetallada)

    traducida = @puerto_ia.traducir_al_espanol(sugerencia.sinopsis)
    return sugerencia if traducida.nil? || traducida.strip.empty?

    sugerencia.con_sinopsis(traducida)
  end
end
