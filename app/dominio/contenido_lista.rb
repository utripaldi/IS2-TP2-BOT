class ContenidoLista
  attr_reader :email, :titulo, :tipo, :genero, :anio

  def initialize(email: nil, titulo: nil, tipo: nil, genero: nil, anio: nil)
    @email = email
    @titulo = titulo
    @tipo = tipo
    @genero = genero
    @anio = anio
  end
end
