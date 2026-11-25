require_relative '../dominio/errores'

# rubocop:disable Metrics/ClassLength
class PresentadorLista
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

  def self.render(lista)
    return lista_vacia if lista.vacia?

    "📋 Mi lista\n#{SEPARADOR}\n\n" \
      "#{formatear_secciones(lista)}\n\n" \
      "📂 Tenés #{lista.cantidad} de #{LIMITE_MAXIMO} contenidos guardados."
  end

  def self.mostrar(lista)
    render(lista)
  end

  def self.render_agregar(resultado)
    contenido = resultado.contenido
    return contenido_duplicado(contenido.titulo, contenido.tipo, resultado.cantidad) unless resultado.agregado

    contenido_agregado(contenido.titulo, contenido.tipo, resultado.cantidad)
  end

  def self.render_error_agregar(error)
    case error
    when TituloRequeridoError then titulo_requerido
    when ListaLlenaError then lista_llena
    when ContenidoInexistenteError then contenido_inexistente
    else error_al_agregar
    end
  end

  def self.render_eliminar(resultado)
    contenido = resultado.contenido
    "🗑️ ¡Eliminado de tu lista!\n#{SEPARADOR}\n\n" \
      "#{icono(contenido.tipo)} #{contenido.titulo}\n\n" \
      "📋 Tenés #{resultado.cantidad} de #{LIMITE_MAXIMO} contenidos guardados.\n\n" \
      '✨ Tu lista queda actualizada.'
  end

  def self.render_error_eliminar(error)
    case error
    when TituloRequeridoError then titulo_requerido_eliminar
    when ContenidoNoEnListaError then contenido_no_en_lista
    else error_al_eliminar
    end
  end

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

  def self.titulo_requerido_eliminar
    'Indicame el título en el mismo mensaje. Por ejemplo: "Eliminar Parasite de mi lista".'
  end

  def self.contenido_no_en_lista
    "🔍 No está en tu lista\n#{SEPARADOR}\n\n" \
      "No encontré ese título entre tus contenidos guardados, así que no hay nada para eliminar.\n\n" \
      '💡 Revisá que esté bien escrito o consultá tu lista para ver qué tenés guardado.'
  end

  def self.error_al_eliminar
    '❌ No pudimos eliminar el contenido de tu lista.'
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

  def self.formatear_secciones(lista)
    [
      seccion(SECCIONES[:peliculas], lista.peliculas),
      seccion(SECCIONES[:series], lista.series),
      seccion(SECCIONES[:miniseries], lista.miniseries)
    ].compact.join("\n\n")
  end

  def self.seccion(titulo, contenidos)
    formatear_seccion(titulo, contenidos) unless contenidos.empty?
  end

  def self.formatear_seccion(titulo, contenidos)
    lineas = contenidos.map { |contenido| formatear_contenido(contenido) }
    "#{titulo}\n#{lineas.join("\n")}"
  end

  def self.formatear_contenido(contenido)
    "• #{contenido.titulo} · #{contenido.genero} · #{contenido.anio}"
  end

  private_class_method :icono, :formatear_secciones, :seccion, :formatear_seccion, :formatear_contenido
end
# rubocop:enable Metrics/ClassLength
