class MensajesLista
  LIMITE_MAXIMO = 20
  SEPARADOR = '_______________________'.freeze
  ICONOS = {
    pelicula: '🎥',
    serie: '📺',
    miniserie: '🎬'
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

  def self.icono(tipo)
    ICONOS.fetch(tipo.to_s.to_sym, '🎞️')
  end

  private_class_method :icono
end
