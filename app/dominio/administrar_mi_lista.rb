require_relative 'contenido_lista'
require_relative 'errores'

class AdministrarMiLista
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def agregar(usuario, titulo)
    titulo = titulo.to_s.strip
    raise TituloRequeridoError if titulo.empty?

    contenido = ContenidoLista.new(email: usuario.email, titulo: titulo)
    @puerto_api.agregar_a_lista(contenido)
  end

  def ver(usuario)
    @puerto_api.obtener_lista(usuario.email)
  end

  def eliminar(usuario, titulo)
    titulo = titulo.to_s.strip
    raise TituloRequeridoError if titulo.empty?

    contenido = ContenidoLista.new(email: usuario.email, titulo: titulo)
    @puerto_api.eliminar_de_lista(contenido)
  end
end
