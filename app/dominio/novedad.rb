class Novedad
  attr_reader :codigo, :titulo, :tipo, :anio

  def initialize(codigo: nil, titulo: nil, tipo: nil, anio: nil)
    @codigo = codigo
    @titulo = titulo
    @tipo = tipo
    @anio = anio
  end
end
