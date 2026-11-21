require 'faraday'
require 'json'
require 'securerandom'
require 'semantic_logger'
require_relative '../puertos/puerto_api'

class AdaptadorApi < PuertoApi
  def initialize(base_url = nil, http_client = nil, api_key = nil)
    super()
    @base_url = base_url || ENV['API_URL']
    @api_key = api_key || ENV['BOT_API_KEY']
    @http_client = http_client || Faraday.new(url: @base_url)
    @logger = SemanticLogger['AdaptadorApi']
  end

  def buscar_usuario_por_chat_id(chat_id)
    response = ejecutar_request { |client| client.get('usuarios', { chat_id: chat_id }) }
    return nil unless response&.status == 200

    parsed = parsear_json(response.body)
    parsed.is_a?(Array) ? parsed.first : parsed
  rescue StandardError => e
    @logger.warn "Error al buscar usuario por chat_id #{chat_id}: #{e.message}"
    nil
  end

  def registrar_usuario(datos_usuario)
    payload = {
      email: datos_usuario[:email],
      nombre: datos_usuario[:nombre],
      chat_id: datos_usuario[:chat_id].to_s,
      username: datos_usuario[:username]
    }.to_json

    response = ejecutar_request do |client|
      client.post('usuarios', payload, { 'Content-Type' => 'application/json' })
    end

    procesar_respuesta_registro(response)
  rescue StandardError => e
    @logger.error "Error en llamada a API de registro: #{e.message}"
    { ok: false, error: e.message }
  end

  def registrar_calificacion(datos_calificacion)
    payload = {
      chat_id: datos_calificacion[:chat_id].to_s,
      codigo: datos_calificacion[:codigo],
      puntaje: datos_calificacion[:puntaje]
    }.to_json

    response = ejecutar_request do |client|
      client.post('calificaciones', payload, { 'Content-Type' => 'application/json' })
    end

    procesar_respuesta_calificacion(response)
  rescue StandardError => e
    @logger.error "Error en llamada a API de calificación: #{e.message}"
    { ok: false, error: e.message }
  end

  def obtener_sugerencias(email)
    response = ejecutar_request { |client| client.get('sugerencias', { email: email }) }
    return { ok: false, error: 'Error al consultar sugerencias' } unless response&.status == 200

    parsed = parsear_json(response.body)
    { ok: true, sugerencias: parsed.is_a?(Array) ? parsed : [] }
  rescue StandardError => e
    @logger.error "Error en llamada a API de sugerencias: #{e.message}"
    { ok: false, error: e.message }
  end

  def obtener_novedades
    response = ejecutar_request { |client| client.get('novedades') }
    return { ok: false, error: 'Error al consultar novedades' } unless response&.status == 200

    parsed = parsear_json(response.body)
    { ok: true, novedades: parsed.is_a?(Array) ? parsed : [] }
  rescue StandardError => e
    @logger.error "Error en llamada a API de novedades: #{e.message}"
    { ok: false, error: e.message }
  end

  private

  def ejecutar_request
    cid = Thread.current[:cid] || "cid:#{SecureRandom.uuid}"
    @http_client.headers['cid'] = cid
    @http_client.headers['X-Api-Key'] = @api_key if @api_key
    yield @http_client
  end

  def procesar_respuesta_registro(response)
    body = parsear_json(response&.body)
    if response&.status == 201
      { ok: true, usuario: body }
    else
      { ok: false, error: body[:error] || 'Error al registrar' }
    end
  end

  def procesar_respuesta_calificacion(response)
    body = parsear_json(response&.body)
    if response&.status == 201
      { ok: true, descripcion: body[:descripcion], puntaje: body[:puntaje] }
    else
      { ok: false, error: body[:error] || 'Error al calificar' }
    end
  end

  def parsear_json(texto)
    JSON.parse(texto, symbolize_names: true)
  rescue StandardError
    {}
  end
end
