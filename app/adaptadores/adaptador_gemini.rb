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

  private

  def construir_prompt(mensaje, contexto)
    'Sos el asistente conversacional inteligente del bot de Netflix en Telegram. ' \
      'Analiza el mensaje del usuario y su contexto para clasificar su intención y extraer entidades. ' \
      "Mensaje: '#{mensaje}'. Contexto: #{contexto.to_h.to_json}. " \
      'Devuelve un JSON con: ' \
      "'intencion' (saludo, registrarse, dar_nombre, dar_email, pedir_sugerencias, " \
      'pedir_novedades, agregar_a_lista, ayuda, desconocido) ' \
      "y 'datos' (objeto con campos relevantes como 'nombre', 'email', 'titulo')."
  end

  def procesar_respuesta(body)
    texto = extraer_texto(body)
    return InterpretacionIA.new(:error) if texto.nil?

    resultado = parsear_json_ia(texto)
    return InterpretacionIA.new(:error) if resultado.nil?

    intencion = (resultado[:intencion] || :desconocido).to_sym
    datos = extraer_datos(resultado)
    InterpretacionIA.new(intencion, datos)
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

  def extraer_datos(resultado)
    datos = resultado[:datos] || {}
    datos[:email] ||= resultado[:email]
    datos[:nombre] ||= resultado[:nombre]
    datos[:titulo] ||= resultado[:titulo]
    datos
  end
end
