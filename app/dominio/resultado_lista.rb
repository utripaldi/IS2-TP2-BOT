class ResultadoLista
  attr_reader :contenido, :cantidad, :agregado

  def initialize(contenido: nil, cantidad: nil, agregado: nil)
    @contenido = contenido
    @cantidad = cantidad
    @agregado = agregado
  end
end
