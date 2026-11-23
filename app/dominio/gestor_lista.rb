require_relative '../mensajes_lista'

class GestorLista
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def agregar(usuario, titulo)
    titulo = titulo.to_s.strip
    return MensajesLista.titulo_requerido if titulo.empty?

    resultado = @puerto_api.agregar_a_lista(email: usuario[:email], titulo: titulo)
    return mensaje_error(resultado[:tipo_error]) unless resultado[:ok]

    mensaje_exitoso(resultado)
  end

  def ver(usuario)
    resultado = @puerto_api.obtener_lista(usuario[:email])
    return MensajesLista.error_al_obtener unless resultado[:ok]

    MensajesLista.mostrar(resultado[:lista])
  end

  private

  def mensaje_exitoso(resultado)
    contenido = resultado[:contenido]
    return MensajesLista.contenido_duplicado(contenido[:titulo], contenido[:tipo], resultado[:cantidad]) unless resultado[:agregado]

    MensajesLista.contenido_agregado(contenido[:titulo], contenido[:tipo], resultado[:cantidad])
  end

  def mensaje_error(tipo_error)
    return MensajesLista.lista_llena if tipo_error == :lista_llena
    return MensajesLista.contenido_inexistente if tipo_error == :contenido_inexistente

    MensajesLista.error_al_agregar
  end
end
