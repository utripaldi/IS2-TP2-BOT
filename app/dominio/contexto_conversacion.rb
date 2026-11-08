class ContextoConversacion
  attr_reader :estado, :nombre, :registrado

  def initialize(estado: :inicio, nombre: nil, registrado: false)
    @estado = estado
    @nombre = nombre
    @registrado = registrado
  end

  def registrado?
    @registrado == true
  end

  def to_h
    {
      estado: @estado,
      nombre: @nombre,
      registrado: @registrado
    }
  end
end
