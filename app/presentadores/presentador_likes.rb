class PresentadorLikes
  SEPARADOR = '_______________________'.freeze
  SECCIONES = {
    peliculas: '🎥 Películas',
    series: '📺 Series',
    miniseries: '🎬 Miniseries'
  }.freeze

  def self.render(likes)
    return likes_vacios if likes.vacia?

    "👍 Mis likes\n#{SEPARADOR}\n\n" \
      "#{formatear_secciones(likes)}\n\n" \
      "👍 Le diste like a #{likes.cantidad} contenidos.\n\n" \
      '📣 ¡Recomendá tus favoritos a quien quieras!'
  end

  def self.likes_vacios
    "👍 Mis likes\n#{SEPARADOR}\n\n" \
      "📭 Todavía no le diste like a ningún contenido.\n\n" \
      '💡 Cuando algo te guste, dale like y lo vas a encontrar acá.'
  end

  def self.error_al_obtener
    '❌ No pudimos obtener tus likes.'
  end

  def self.formatear_secciones(likes)
    [
      seccion(SECCIONES[:peliculas], likes.peliculas),
      seccion(SECCIONES[:series], likes.series),
      seccion(SECCIONES[:miniseries], likes.miniseries)
    ].compact.join("\n\n")
  end

  def self.seccion(titulo, contenidos)
    return if contenidos.empty?

    lineas = contenidos.map do |contenido|
      "• #{contenido.titulo} · #{contenido.genero} · #{contenido.anio}"
    end
    "#{titulo}\n#{lineas.join("\n")}"
  end

  private_class_method :formatear_secciones, :seccion, :likes_vacios
end
