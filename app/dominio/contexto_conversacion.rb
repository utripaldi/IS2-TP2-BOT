class ContextoConversacion
  attr_reader :estado, :nombre, :email, :username, :registrado

  def initialize(estado: :inicio, nombre: nil, email: nil, username: nil, registrado: false)
    @estado = estado
    @nombre = nombre
    @email = email
    @username = username
    @registrado = registrado
  end

  def registrado?
    @registrado == true
  end

  def marcar_registrado(valor: true)
    @registrado = valor
    self
  end

  def esperando_nombre!
    @estado = :esperando_nombre
    self
  end

  def esperando_email!
    @estado = :esperando_email
    self
  end

  def registrar_nombre(valor)
    @nombre = valor
    self
  end

  def registrar_email(valor)
    @email = valor
    self
  end

  def descartar_email
    @email = nil
    self
  end

  def datos_completos?
    !@nombre.nil? && !@email.nil?
  end
end
