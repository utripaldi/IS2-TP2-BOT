class InterpretacionIA
  INTENCIONES_CONOCIDAS = %i[
    saludo
    registrarse
    dar_nombre
    dar_email
    pedir_sugerencias
    pedir_novedades
    agregar_a_lista
    ver_lista
    eliminar_de_lista
    consultar_likes
    buscar_contenido
    ayuda
    desconocido
    error
  ].freeze

  attr_reader :intencion, :nombre, :email, :titulo

  def initialize(intencion, nombre: nil, email: nil, titulo: nil)
    @intencion = normalizar_intencion(intencion)
    @nombre = nombre
    @email = email
    @titulo = titulo
  end

  private

  def normalizar_intencion(intencion)
    simbolo = intencion.to_s.strip.downcase.to_sym
    INTENCIONES_CONOCIDAS.include?(simbolo) ? simbolo : :desconocido
  end
end
