class PresentadorNovedades
  ENCABEZADO = "🔔 🆕 Últimas novedades\n_______________________".freeze
  ICONOS = {
    'serie' => '📺',
    'miniserie' => '🎬'
  }.freeze

  def self.render(novedades)
    return "#{ENCABEZADO}\nPor el momento no tenemos novedades disponibles." if novedades.nil? || novedades.empty?

    "#{ENCABEZADO}\n\n#{novedades.map { |n| "#{icono(n.tipo)} #{n.titulo} (#{n.anio})" }.join("\n\n")}"
  end

  def self.error
    '❌ Ocurrió un error al obtener las novedades. Por favor, intentá nuevamente más tarde.'
  end

  def self.icono(tipo)
    ICONOS.fetch(tipo.to_s.downcase, '📽️')
  end

  private_class_method :icono
end
