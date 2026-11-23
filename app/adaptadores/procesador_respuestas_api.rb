require 'json'

class ProcesadorRespuestasApi
  def parsear(texto)
    JSON.parse(texto, symbolize_names: true)
  rescue StandardError
    {}
  end

  def registro(response)
    body = parsear(response&.body)
    return { ok: true, usuario: body } if response&.status == 201

    { ok: false, error: body[:error] || 'Error al registrar' }
  end

  def calificacion(response)
    body = parsear(response&.body)
    return { ok: true, descripcion: body[:descripcion], puntaje: body[:puntaje] } if response&.status == 201

    { ok: false, error: body[:error] || 'Error al calificar' }
  end

  def agregar_a_lista(response)
    body = parsear(response&.body)
    return respuesta_lista_exitosa(body) if response&.status == 201

    {
      ok: false,
      error: body[:error] || 'Error al agregar a la lista',
      tipo_error: body[:codigo_error]&.to_sym
    }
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

  private

  def respuesta_lista_exitosa(body)
    contenido = { codigo: body[:codigo], titulo: body[:titulo], tipo: body[:tipo] }
    { ok: true, contenido: contenido, cantidad: body[:cantidad], agregado: body[:agregado] }
  end
end
