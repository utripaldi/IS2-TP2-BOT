require 'json'
require_relative '../dominio/calificacion'
require_relative '../dominio/contenido_lista'
require_relative '../dominio/errores'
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
      id: datos[:id],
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
    contenido = ContenidoLista.new(codigo: body[:codigo], titulo: body[:titulo], tipo: body[:tipo])
    ResultadoLista.new(contenido: contenido, cantidad: body[:cantidad], agregado: body[:agregado])
  end

  def error_de_lista(response)
    body = parsear(response&.body)
    case body[:codigo_error]&.to_sym
    when :lista_llena then ListaLlenaError
    when :contenido_inexistente then ContenidoInexistenteError
    else ApiError
    end
  end

  def obtener_lista(response)
    body = parsear(response&.body)
    return { ok: true, lista: body } if response&.status == 200

    {
      ok: false,
      error: body[:error] || 'Error al obtener la lista',
      tipo_error: body[:codigo_error]&.to_sym
    }
  end
end
