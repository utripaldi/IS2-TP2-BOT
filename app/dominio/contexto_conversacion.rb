class ContextoConversacion
  REGEX_EMAIL = /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z]{2,}\b/i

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

  def completar_nombre(candidato, texto = nil)
    return self if @nombre

    valor = candidato || (texto if @estado == :esperando_nombre)
    valor = valor.to_s.strip
    @nombre = valor unless valor.empty?
    self
  end

  def completar_email(candidato, texto = nil)
    return self if @email

    valor = candidato || texto.to_s[REGEX_EMAIL]
    @email = valor unless valor.nil? || valor.to_s.strip.empty?
    self
  end

  def descartar_email
    @email = nil
    self
  end

  def solicitar_dato_faltante
    if @nombre.nil?
      esperando_nombre!
      :nombre
    else
      esperando_email!
      :email
    end
  end

  def datos_completos?
    !@nombre.nil? && !@email.nil?
  end
end
