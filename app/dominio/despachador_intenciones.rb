require_relative '../mensajes'
require_relative '../presentadores/presentador_novedades'
require_relative '../presentadores/presentador_registro'
require_relative '../presentadores/presentador_sugerencias'
require_relative 'errores'

class DespachadorIntenciones
  def initialize(sugeridor:, novedades:, lista:)
    @sugeridor = sugeridor
    @novedades = novedades
    @lista = lista
    @handlers = handlers
  end

  def despachar(intencion, usuario, interpretacion)
    manejador = @handlers[intencion]
    return Mensajes.mensaje_default_registrado(usuario.nombre) unless manejador

    manejador.call(usuario, interpretacion)
  end

  private

  def handlers
    {
      registrarse: method(:usuario_ya_registrado),
      dar_nombre: method(:usuario_ya_registrado),
      dar_email: method(:usuario_ya_registrado),
      pedir_sugerencias: method(:despachar_sugerencias),
      pedir_novedades: method(:despachar_novedades),
      agregar_a_lista: ->(usuario, interpretacion) { @lista.agregar(usuario, interpretacion.titulo) },
      ver_lista: ->(usuario, _interpretacion) { @lista.ver(usuario) }
    }
  end

  def usuario_ya_registrado(usuario, _interpretacion)
    PresentadorRegistro.usuario_ya_registrado(usuario.nombre)
  end

  def despachar_novedades(_usuario, _interpretacion)
    PresentadorNovedades.render(@novedades.para)
  rescue ApiError
    PresentadorNovedades.error
  end

  def despachar_sugerencias(usuario, _interpretacion)
    sugerencia = @sugeridor.para(usuario)
    return PresentadorSugerencias.error if sugerencia.nil?

    PresentadorSugerencias.render(sugerencia)
  end
end
