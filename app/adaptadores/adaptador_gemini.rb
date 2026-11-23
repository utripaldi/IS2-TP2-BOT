require 'faraday'
require 'json'
require_relative '../puertos/puerto_ia'
require_relative '../dominio/interpretacion_ia'
require_relative '../dominio/contexto_conversacion'

class AdaptadorGemini < PuertoIA
  URL_BASE = ENV['GEMINI_URL_BASE']

  def initialize(api_key = ENV['GEMINI_API_KEY'], http_client = nil)
    super()
    @api_key = api_key
    @http_client = http_client || Faraday.new
  end

  def interpretar(mensaje_texto, contexto = ContextoConversacion.new)
    return InterpretacionIA.new(:error) if @api_key.nil? || @api_key.empty?

    prompt = construir_prompt(mensaje_texto, contexto)
    payload = {
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig: { responseMimeType: 'application/json' }
    }
    url = "#{URL_BASE}?key=#{@api_key}"
    response = @http_client.post(url, payload.to_json, { 'Content-Type' => 'application/json' })
    procesar_respuesta(response.body)
  rescue StandardError
    InterpretacionIA.new(:error)
  end

  def traducir_al_espanol(texto)
    return texto unless texto_traducible?(texto)

    ejecutar_traduccion(texto)
  rescue StandardError
    texto
  end

  private

  def texto_traducible?(texto)
    !@api_key.to_s.strip.empty? && !texto.to_s.strip.empty?
  end

  def ejecutar_traduccion(texto)
    prompt = construir_prompt_traduccion(texto)
    payload = { contents: [{ parts: [{ text: prompt }] }] }
    url = "#{URL_BASE}?key=#{@api_key}"
    response = @http_client.post(url, payload.to_json, { 'Content-Type' => 'application/json' })
    return texto unless response&.status == 200

    traduccion = extraer_texto(response.body)
    traduccion.to_s.strip.empty? ? texto : traduccion.strip
  end

  def construir_prompt_traduccion(texto)
    'Sos un traductor cinematográfico profesional. ' \
      'Si el siguiente texto está en inglés o en otro idioma que no sea español, ' \
      'traducilo a un español neutro y atractivo para una plataforma de streaming. ' \
      'Si ya está en español, devolvelo exactamente igual sin cambios. ' \
      "Devolvé únicamente la traducción, sin comillas ni comentarios adicionales:\n\n#{texto}"
  end

  def construir_prompt(mensaje, contexto)
    datos_contexto = {
      estado: contexto.estado,
      nombre: contexto.nombre,
      registrado: contexto.registrado
    }
    'Sos el asistente conversacional inteligente del bot de Netflix en Telegram. ' \
      'Analiza el mensaje del usuario y su contexto para clasificar su intención y extraer entidades. ' \
      "Mensaje: '#{mensaje}'. Contexto: #{datos_contexto.to_json}. " \
      'Devuelve un JSON con: ' \
      "'intencion' (saludo, registrarse, dar_nombre, dar_email, pedir_sugerencias, " \
      'pedir_novedades, agregar_a_lista, ver_lista, ayuda, desconocido) ' \
      "y 'datos' (objeto con campos relevantes como 'nombre', 'email', 'titulo')."
  end

  def procesar_respuesta(body)
    texto = extraer_texto(body)
    return InterpretacionIA.new(:error) if texto.nil?

    resultado = parsear_json_ia(texto)
    return InterpretacionIA.new(:error) unless resultado.is_a?(Hash)

    entidades = extraer_entidades(resultado)
    InterpretacionIA.new(
      resultado[:intencion],
      nombre: entidades[:nombre],
      email: entidades[:email],
      titulo: entidades[:titulo]
    )
  end

  def extraer_texto(body)
    parsed = JSON.parse(body)
    parsed.dig('candidates', 0, 'content', 'parts', 0, 'text')
  rescue JSON::ParserError
    nil
  end

  def parsear_json_ia(texto)
    limpio = texto.gsub(/```(?:json)?\n?/, '').strip
    JSON.parse(limpio, symbolize_names: true)
  rescue JSON::ParserError
    nil
  end

  def extraer_entidades(resultado)
    datos = resultado[:datos] || {}
    {
      nombre: datos[:nombre] || resultado[:nombre],
      email: datos[:email] || resultado[:email],
      titulo: datos[:titulo] || resultado[:titulo]
    }
  end
end
