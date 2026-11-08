require_relative '../dominio/contexto_conversacion'
require_relative '../dominio/interpretacion_ia'

class PuertoIA
  def interpretar(_mensaje_texto, _contexto = ContextoConversacion.new)
    raise NotImplementedError, 'Los adaptadores de IA deben implementar #interpretar'
  end
end
