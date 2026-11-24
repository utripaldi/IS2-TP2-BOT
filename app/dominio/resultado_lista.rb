class ResultadoLista
  attr_reader :contenido, :cantidad, :agregado

  def initialize(contenido:, cantidad:, agregado:)
    @contenido = contenido
    @cantidad = cantidad
    @agregado = agregado
  end
end
