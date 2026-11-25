require 'faraday'
require 'json'
require 'securerandom'
require 'semantic_logger'
require_relative '../puertos/puerto_api'
require_relative '../dominio/errores'
require_relative './procesador_respuestas_api'
require_relative './mapeador_sugerencias_api'

# rubocop:disable Metrics/ClassLength
class AdaptadorApi < PuertoApi
  def initialize(base_url = nil, http_client = nil, api_key = nil)
    super()
    @base_url = base_url || ENV['API_URL']
    @api_key = api_key || ENV['BOT_API_KEY']
    @http_client = http_client || Faraday.new(url: @base_url)
    @logger = SemanticLogger['AdaptadorApi']
    @procesador_respuestas = ProcesadorRespuestasApi.new
  end

  def buscar_usuario_por_chat_id(chat_id)
    response = ejecutar_request('GET', "usuarios?chat_id=#{chat_id}") do |client|
      client.get('usuarios', { chat_id: chat_id })
    end
    raise ApiError unless response&.status == 200

    parsed = @procesador_respuestas.parsear(response.body)
    @procesador_respuestas.usuario(parsed)
  rescue StandardError => e
    @logger.warn "Error al buscar usuario por chat_id #{chat_id}: #{e.message}"
    raise ApiError
  end

  def registrar_usuario(usuario)
    payload = { email: usuario.email, nombre: usuario.nombre, chat_id: usuario.chat_id.to_s, username: usuario.username }.to_json
    response = ejecutar_request('POST', 'usuarios') do |client|
      client.post('usuarios', payload, { 'Content-Type' => 'application/json' })
    end
    return true if @procesador_respuestas.registro(response)

    @logger.error "Error en llamada a API al registrar: nombre=#{usuario.nombre}, mail=#{usuario.email}, username=#{usuario.username}"
    false
  end

  def registrar_calificacion(calificacion)
    payload = { chat_id: calificacion.chat_id.to_s, codigo: calificacion.codigo, puntaje: calificacion.puntaje }.to_json
    response = ejecutar_request('POST', 'calificaciones') do |client|
      client.post('calificaciones', payload, { 'Content-Type' => 'application/json' })
    end
    resultado = @procesador_respuestas.calificacion(response)
    raise ApiError unless resultado

    resultado
  rescue StandardError => e
    @logger.error "Error en llamada a API de calificación: #{e.message}"
    raise ApiError
  end

  def obtener_sugerencias(email)
    response = ejecutar_request('GET', "sugerencias?email=#{email}") do |client|
      client.get('sugerencias', { email: email })
    end
    return nil unless response&.status == 200

    parsed = @procesador_respuestas.parsear(response.body)
    MapeadorSugerenciasApi.desde_json(parsed.is_a?(Array) ? parsed : [])
  rescue StandardError => e
    @logger.error "Error en llamada a API de sugerencias: #{e.message}"
    nil
  end

  def obtener_novedades
    response = ejecutar_request('GET', 'novedades') { |client| client.get('novedades') }
    novedades = @procesador_respuestas.novedades(response)
    raise ApiError if novedades.nil?

    novedades
  rescue StandardError => e
    @logger.error "Error en llamada a API de novedades: #{e.message}"
    raise ApiError
  end

  def agregar_a_lista(contenido)
    payload = { email: contenido.email, titulo: contenido.titulo }.to_json
    response = ejecutar_request('POST', 'lista') do |client|
      client.post('lista', payload, { 'Content-Type' => 'application/json' })
    end
    resultado = @procesador_respuestas.agregar_a_lista(response)
    raise @procesador_respuestas.error_de_lista(response) unless resultado

    resultado
  rescue ListaLlenaError, ContenidoInexistenteError
    raise
  rescue StandardError => e
    @logger.error "Error en llamada a API de agregar a lista: #{e.message}"
    raise ApiError
  end

  def obtener_lista(email)
    response = ejecutar_request('GET', "lista?email=#{email}") do |client|
      client.get('lista', { email: email })
    end
    lista = @procesador_respuestas.obtener_lista(response)
    raise ApiError if lista.nil?

    lista
  rescue StandardError => e
    @logger.error "Error en llamada a API para obtener la lista: #{e.message}"
    raise ApiError
  end

  def eliminar_de_lista(contenido)
    payload = { email: contenido.email, titulo: contenido.titulo }.to_json

    response = ejecutar_request('DELETE', 'lista') do |client|
      client.run_request(:delete, 'lista', payload, { 'Content-Type' => 'application/json' })
    end

    resultado = @procesador_respuestas.eliminar_de_lista(response)
    raise @procesador_respuestas.error_de_lista(response) unless resultado

    resultado
  rescue ContenidoNoEnListaError
    raise
  rescue StandardError => e
    @logger.error "Error en llamada a API de eliminar de lista: #{e.message}"
    raise ApiError
  end

  def obtener_likes(email)
    response = ejecutar_request('GET', "likes?email=#{email}") do |client|
      client.get('likes', { email: email })
    end
    likes = @procesador_respuestas.obtener_likes(response)
    raise ApiError if likes.nil?

    likes
  rescue StandardError => e
    @logger.error "Error en llamada a API para obtener los likes: #{e.message}"
    raise ApiError
  end

  private

  def ejecutar_request(metodo = nil, endpoint = nil)
    cid = Thread.current[:cid] || "cid:#{SecureRandom.uuid}"
    @http_client.headers['cid'] = cid
    @http_client.headers['X-Api-Key'] = @api_key if @api_key
    @logger.info("Consultando API #{metodo} #{endpoint} en #{@base_url}") if metodo
    response = yield @http_client
    @logger.info("Respuesta de API #{endpoint} (status #{response&.status}): #{response&.body}") if endpoint
    response
  end
end
# rubocop:enable Metrics/ClassLength
