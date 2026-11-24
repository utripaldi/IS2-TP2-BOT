class Novedad
  attr_reader :codigo, :titulo, :tipo, :anio

  def initialize(codigo:, titulo:, tipo:, anio:)
    @codigo = codigo
    @titulo = titulo
    @tipo = tipo
    @anio = anio
  end
end
