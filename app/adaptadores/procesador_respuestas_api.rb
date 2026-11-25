require 'json'
require_relative '../dominio/calificacion'
require_relative '../dominio/contenido_lista'
require_relative '../dominio/errores'
require_relative '../dominio/lista_contenidos'
require_relative '../dominio/novedad'
require_relative '../dominio/resultado_lista'
require_relative '../dominio/usuario'

class ProcesadorRespuestasApi
  def parsear(texto)
    JSON.parse(texto, symbolize_names: true)
  rescue StandardError
    {}
  end

  def usuario(body)
    datos = body.is_a?(Array) ? body.first : body
    return nil unless datos.is_a?(Hash)

    Usuario.new(
      nombre: datos[:nombre],
      email: datos[:email],
      chat_id: datos[:chat_id],
      username: datos[:username]
    )
  end

  def registro(response)
    parsear(response&.body)
    return true if response&.status == 201

    false
  end

  def calificacion(response)
    return unless response&.status == 201

    body = parsear(response.body)
    Calificacion.new(descripcion: body[:descripcion], puntaje: body[:puntaje])
  end

  def novedades(response)
    return unless response&.status == 200

    cuerpo = parsear(response.body)
    return [] unless cuerpo.is_a?(Array)

    cuerpo.map do |datos|
      Novedad.new(codigo: datos[:codigo], titulo: datos[:titulo], tipo: datos[:tipo], anio: datos[:anio])
    end
  end

  def agregar_a_lista(response)
    return unless response&.status == 201

    body = parsear(response.body)
    contenido = ContenidoLista.new(titulo: body[:titulo], tipo: body[:tipo])
    ResultadoLista.new(contenido: contenido, cantidad: body[:cantidad], agregado: body[:agregado])
  end

  def eliminar_de_lista(response)
    return unless response&.status == 200

    body = parsear(response.body)
    contenido = ContenidoLista.new(titulo: body[:titulo], tipo: body[:tipo])
    ResultadoLista.new(contenido: contenido, cantidad: body[:cantidad], agregado: false)
  end

  def error_de_lista(response)
    body = parsear(response&.body)
    case body[:codigo_error]&.to_sym
    when :lista_llena then ListaLlenaError
    when :contenido_inexistente then ContenidoInexistenteError
    when :contenido_no_en_lista then ContenidoNoEnListaError
    else ApiError
    end
  end

  def obtener_lista(response)
    contenidos_agrupados(response)
  end

  def obtener_likes(response)
    contenidos_agrupados(response)
  end

  private

  def contenidos_agrupados(response)
    return unless response&.status == 200

    body = parsear(response.body)
    ListaContenidos.new(
      peliculas: contenidos(body[:peliculas]),
      series: contenidos(body[:series]),
      miniseries: contenidos(body[:miniseries])
    )
  end

  def contenidos(datos)
    Array(datos).map do |contenido|
      ContenidoLista.new(titulo: contenido[:titulo], genero: contenido[:genero], anio: contenido[:anio])
    end
  end
end
