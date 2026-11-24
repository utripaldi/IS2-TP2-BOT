class Sesion
  INICIO = :inicio
  ESPERANDO_NOMBRE = :esperando_nombre
  ESPERANDO_EMAIL = :esperando_email
  REGISTRADO = :registrado
  REGEX_EMAIL = /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z]{2,}\b/i

  attr_reader :estado, :nombre, :email, :username

  def initialize(nombre: nil, email: nil, username: nil)
    @nombre = nombre
    @email = email
    @username = username
    @estado = INICIO
  end

  def registrado?
    @estado == REGISTRADO
  end

  def esperando_nombre?
    @estado == ESPERANDO_NOMBRE
  end

  def marcar_registrado(valor: true)
    if valor
      @estado = REGISTRADO
    elsif registrado?
      @estado = INICIO
    end
    self
  end

  def completar_nombre(candidato, texto = nil)
    return self if @nombre

    valor = candidato || (texto if esperando_nombre?)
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
    return nil if registrado? || datos_completos?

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

  private

  def esperando_nombre!
    @estado = ESPERANDO_NOMBRE
    self
  end

  def esperando_email!
    @estado = ESPERANDO_EMAIL
    self
  end
end
