require_relative '../dominio/interpretacion_ia'

class InterpretadorIntencionesListaMock
  def interpretar(texto)
    return interpretar_agregar(texto) if agregar_solicitado?(texto)
    return interpretar_eliminar(texto) if eliminar_solicitado?(texto)

    InterpretacionIA.new(:ver_lista) if ver_solicitado?(texto)
  end

  private

  def agregar_solicitado?(texto)
    texto = texto.downcase
    texto.include?('lista') && (texto.include?('agregar') || texto.include?('sumar'))
  end

  def interpretar_agregar(texto)
    InterpretacionIA.new(:agregar_a_lista, titulo: extraer_titulo_agregar(texto))
  end

  def extraer_titulo_agregar(texto)
    texto[/(?:agregar|sumar)\s+(.+?)\s+a\s+mi\s+lista/i, 1]&.strip
  end

  def eliminar_solicitado?(texto)
    texto = texto.downcase
    texto.include?('lista') && %w[quitar eliminar sacar].any? { |verbo| texto.include?(verbo) }
  end

  def interpretar_eliminar(texto)
    InterpretacionIA.new(:eliminar_de_lista, titulo: extraer_titulo_eliminar(texto))
  end

  def extraer_titulo_eliminar(texto)
    texto[/(?:quitar|eliminar|sacar)\s+(.+?)\s+de\s+mi\s+lista/i, 1]&.strip
  end

  def ver_solicitado?(texto)
    texto = texto.downcase
    texto.include?('lista') && %w[ver mostr consult tengo].any? { |expresion| texto.include?(expresion) }
  end
end
