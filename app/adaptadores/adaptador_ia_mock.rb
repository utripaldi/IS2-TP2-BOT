require_relative '../puertos/puerto_ia'
require_relative '../dominio/interpretacion_ia'
require_relative './interpretador_intenciones_lista_mock'

class AdaptadorIAMock < PuertoIA
  attr_accessor :siguiente_respuesta, :traduccion_mock

  def initialize(siguiente_respuesta = nil)
    super()
    @siguiente_respuesta = siguiente_respuesta
    @traduccion_mock = nil
    @interpretador_lista = InterpretadorIntencionesListaMock.new
  end

  def traducir_al_espanol(texto)
    @traduccion_mock || texto
  end

  def interpretar(mensaje_texto, contexto = Sesion.new)
    return normalizar_respuesta(@siguiente_respuesta) if siguiente_respuesta_valida?

    texto = mensaje_texto.to_s.strip
    email_match = texto[/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/]

    interpretar_intencion(texto, email_match, contexto)
  end

  private

  def siguiente_respuesta_valida?
    return false if @siguiente_respuesta.nil?
    return false if @siguiente_respuesta.respond_to?(:empty?) && @siguiente_respuesta.empty?

    true
  end

  def normalizar_respuesta(respuesta)
    return respuesta if respuesta.is_a?(InterpretacionIA)
    return InterpretacionIA.new(:error) unless respuesta.is_a?(Hash)

    entidades = extraer_entidades(respuesta)
    InterpretacionIA.new(
      respuesta[:intencion],
      nombre: entidades[:nombre],
      email: entidades[:email],
      titulo: entidades[:titulo]
    )
  end

  def extraer_entidades(respuesta)
    datos = respuesta[:datos] || {}
    {
      nombre: datos[:nombre] || respuesta[:nombre],
      email: datos[:email] || respuesta[:email],
      titulo: datos[:titulo] || respuesta[:titulo]
    }
  end

  def interpretar_intencion(texto, email_match, contexto)
    return interpretar_email_o_registro(texto, email_match) if email_match

    interpretar_sin_email(texto, contexto)
  end

  def interpretar_sin_email(texto, contexto)
    intencion_lista = @interpretador_lista.interpretar(texto)
    return intencion_lista if intencion_lista

    interpretar_otras_intenciones(texto, contexto)
  end

  def interpretar_otras_intenciones(texto, contexto)
    return InterpretacionIA.new(:consultar_likes) if likes_solicitados?(texto)
    return InterpretacionIA.new(:pedir_sugerencias) if sugerencias_solicitadas?(texto)
    return InterpretacionIA.new(:pedir_novedades) if novedades_solicitadas?(texto)
    return InterpretacionIA.new(:dar_nombre, nombre: texto) if contexto.esperando_nombre?
    return interpretar_busqueda(texto) if texto.downcase.start_with?('buscar ')
    return InterpretacionIA.new(:saludo) if texto.downcase.include?('hola')

    InterpretacionIA.new(:dar_nombre, nombre: texto)
  end

  def likes_solicitados?(texto)
    texto.downcase.include?('like')
  end

  def interpretar_busqueda(texto)
    InterpretacionIA.new(:buscar_contenido, titulo: texto.sub(/buscar\s+/i, ''))
  end

  def sugerencias_solicitadas?(texto)
    t = texto.downcase
    t.include?('sugerencia') || t.include?('recomenda') || t.include?('que puedo ver')
  end

  def novedades_solicitadas?(texto)
    texto_min = texto.downcase
    texto_min.include?('novedad') || texto_min.include?('nuevo') ||
      texto_min.include?('estreno')
  end

  def interpretar_email_o_registro(texto, email_match)
    nombre = extraer_nombre_texto(texto)
    if nombre
      InterpretacionIA.new(:registrarse, nombre: nombre, email: email_match)
    else
      InterpretacionIA.new(:dar_email, email: email_match)
    end
  end

  def extraer_nombre_texto(texto)
    texto[/me llamo\s+([a-zA-Z]+)/i, 1] || texto[/mi nombre es\s+([a-zA-Z]+)/i, 1]
  end
end
