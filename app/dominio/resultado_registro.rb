class ResultadoRegistro
  attr_reader :estado, :nombre, :email

  def initialize(estado:, nombre: nil, email: nil)
    @estado = estado
    @nombre = nombre
    @email = email
  end
end
