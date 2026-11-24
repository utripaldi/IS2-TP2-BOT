require_relative '../mensajes_lista'
require_relative 'contenido_lista'
require_relative 'errores'

class GestorLista
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def agregar(usuario, titulo)
    titulo = titulo.to_s.strip
    return MensajesLista.titulo_requerido if titulo.empty?

    contenido = ContenidoLista.new(email: usuario.email, titulo: titulo)
    mensaje_exitoso(@puerto_api.agregar_a_lista(contenido))
  rescue ListaLlenaError
    MensajesLista.lista_llena
  rescue ContenidoInexistenteError
    MensajesLista.contenido_inexistente
  rescue ApiError
    MensajesLista.error_al_agregar
  end

  def ver(usuario)
    resultado = @puerto_api.obtener_lista(usuario.email)
    return MensajesLista.error_al_obtener unless resultado[:ok]

    MensajesLista.mostrar(resultado[:lista])
  end

  private

  def mensaje_exitoso(resultado)
    contenido = resultado.contenido
    return MensajesLista.contenido_duplicado(contenido.titulo, contenido.tipo, resultado.cantidad) unless resultado.agregado

    MensajesLista.contenido_agregado(contenido.titulo, contenido.tipo, resultado.cantidad)
  end
end
