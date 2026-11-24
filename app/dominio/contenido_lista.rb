class ContenidoLista
  attr_reader :email, :codigo, :titulo, :tipo

  def initialize(email: nil, codigo: nil, titulo: nil, tipo: nil)
    @email = email
    @codigo = codigo
    @titulo = titulo
    @tipo = tipo
  end
end
