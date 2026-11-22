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
end
