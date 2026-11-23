class MensajesLista
  LIMITE_MAXIMO = 20
  SEPARADOR = '_______________________'.freeze
  ICONOS = {
    pelicula: '🎥',
    serie: '📺',
    miniserie: '🎬'
  }.freeze
  SECCIONES = {
    peliculas: '🎥 Películas',
    series: '📺 Series',
    miniseries: '🎬 Miniseries'
  }.freeze

  def self.contenido_agregado(titulo, tipo, cantidad)
    "✅ ¡Agregado a tu lista!\n#{SEPARADOR}\n\n" \
      "#{icono(tipo)} #{titulo}\n\n" \
      "📋 Tenés #{cantidad} de #{LIMITE_MAXIMO} contenidos guardados.\n\n" \
      '🍿 ¡Ya lo tenés a mano para verlo más adelante!'
  end

  def self.contenido_duplicado(titulo, tipo, cantidad)
    "ℹ️ Ya lo tenés en tu lista\n#{SEPARADOR}\n\n" \
      "#{icono(tipo)} #{titulo} ya estaba guardada, así que no la agregué de nuevo.\n\n" \
      "📋 Tenés #{cantidad} de #{LIMITE_MAXIMO} contenidos guardados."
  end

  def self.lista_llena
    "🚫 Tu lista está llena\n#{SEPARADOR}\n\n" \
      "📋 Llegaste al máximo de #{LIMITE_MAXIMO} de #{LIMITE_MAXIMO} contenidos.\n\n" \
      '🗑️ Eliminá alguno para poder agregar uno nuevo.'
  end

  def self.contenido_inexistente
    "🔍 No encontré ese título\n#{SEPARADOR}\n\n" \
      'Revisá que esté bien escrito e intentá de nuevo. ' \
      'No importa si usás mayúsculas o minúsculas.'
  end

  def self.titulo_requerido
    'Indicame el título en el mismo mensaje. Por ejemplo: "Agregar Parasite a mi lista".'
  end

  def self.error_al_agregar
    '❌ No pudimos agregar el contenido a tu lista.'
  end

  def self.mostrar(lista)
    cantidad = cantidad_contenidos(lista)
    return lista_vacia if cantidad.zero?

    "📋 Mi lista\n#{SEPARADOR}\n\n" \
      "#{formatear_secciones(lista)}\n\n" \
      "📂 Tenés #{cantidad} de #{LIMITE_MAXIMO} contenidos guardados."
  end

  def self.lista_vacia
    "📋 Mi lista\n#{SEPARADOR}\n\n" \
      "📭 Todavía no guardaste ningún contenido.\n\n" \
      '💡 Agregá películas, series o miniseries para armar tu lista.'
  end

  def self.error_al_obtener
    '❌ No pudimos obtener tu lista.'
  end

  def self.icono(tipo)
    ICONOS.fetch(tipo.to_s.to_sym, '🎞️')
  end

  def self.cantidad_contenidos(lista)
    SECCIONES.keys.sum { |tipo| (lista[tipo] || []).size }
  end

  def self.formatear_secciones(lista)
    secciones = SECCIONES.each_with_object([]) do |(tipo, titulo), resultado|
      contenidos = lista[tipo] || []
      resultado << formatear_seccion(titulo, contenidos) unless contenidos.empty?
    end
    secciones.join("\n\n")
  end

  def self.formatear_seccion(titulo, contenidos)
    lineas = contenidos.map { |contenido| formatear_contenido(contenido) }
    "#{titulo}\n#{lineas.join("\n")}"
  end

  def self.formatear_contenido(contenido)
    "• #{contenido[:titulo]} · #{contenido[:genero]} · #{contenido[:anio]}"
  end

  private_class_method :icono, :cantidad_contenidos, :formatear_secciones,
                       :formatear_seccion, :formatear_contenido
end
