require_relative '../presentadores/presentador_conversacion'
require_relative '../presentadores/presentador_likes'
require_relative '../presentadores/presentador_lista'
require_relative '../presentadores/presentador_novedades'
require_relative '../presentadores/presentador_registro'
require_relative '../presentadores/presentador_sugerencias'
require_relative 'errores'

class DespachadorIntenciones
  def initialize(sugeridor:, novedades:, lista:, likes:)
    @sugeridor = sugeridor
    @novedades = novedades
    @lista = lista
    @likes = likes
    @handlers = handlers
  end

  def despachar(intencion, usuario, interpretacion)
    manejador = @handlers[intencion]
    return PresentadorConversacion.saludo_registrado(usuario.nombre) unless manejador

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
      agregar_a_lista: method(:despachar_agregar_a_lista),
      ver_lista: method(:despachar_ver_lista),
      eliminar_de_lista: method(:despachar_eliminar_de_lista),
      consultar_likes: method(:despachar_likes)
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

  def despachar_agregar_a_lista(usuario, interpretacion)
    resultado = @lista.agregar(usuario, interpretacion.titulo)
    PresentadorLista.render_agregar(resultado)
  rescue TituloRequeridoError, ListaLlenaError, ContenidoInexistenteError, ApiError => e
    PresentadorLista.render_error_agregar(e)
  end

  def despachar_ver_lista(usuario, _interpretacion)
    PresentadorLista.render(@lista.ver(usuario))
  rescue ApiError
    PresentadorLista.error_al_obtener
  end

  def despachar_eliminar_de_lista(usuario, interpretacion)
    resultado = @lista.eliminar(usuario, interpretacion.titulo)
    PresentadorLista.render_eliminar(resultado)
  rescue TituloRequeridoError, ContenidoNoEnListaError, ApiError => e
    PresentadorLista.render_error_eliminar(e)
  end

  def despachar_likes(usuario, _interpretacion)
    PresentadorLikes.render(@likes.para(usuario))
  rescue ApiError
    PresentadorLikes.error_al_obtener
  end
end
