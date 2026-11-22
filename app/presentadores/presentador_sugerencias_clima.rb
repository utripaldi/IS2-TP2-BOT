class PresentadorSugerenciasClima
  SUBTITULOS_CLIMA = {
    'lluvia_hoy' => '☔ Día de lluvia: ideal para quedarse en casa',
    'lluvia_2_dias' => '☂️ Lluvia para hoy y mañana: ideal para una maratón corta',
    'lluvia_3_dias' => '🌊 Varios días de lluvia: hora de una serie larga',
    'despejado' => '🌤️ Día despejado: una peli y a disfrutar el resto del día'
  }.freeze

  ICONOS_CLIMA = { 'serie' => '📺', 'miniserie' => '🎬', 'pelicula' => '🎥' }.freeze
  ENCABEZADO = "Sugerencias para hoy\n____________________________________".freeze

  def self.render(sugerencias_clima)
    sit = sugerencias_clima.clima
    icono_encabezado = sit == 'despejado' ? '☀️' : '🌧️'
    encabezado = "#{icono_encabezado} #{ENCABEZADO}"
    subtitulo = SUBTITULOS_CLIMA.fetch(sit, SUBTITULOS_CLIMA['despejado'])
    cuerpo = sugerencias_clima.items.map do |item|
      tipo = item.tipo.to_s.downcase
      "#{ICONOS_CLIMA.fetch(tipo, '🎥')} #{item.titulo}"
    end.join("\n")

    "#{encabezado}\n\n#{subtitulo}\n\n#{cuerpo}"
  end
end
