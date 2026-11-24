class PresentadorCalificaciones
  def self.registrada(descripcion, puntaje)
    "¡Gracias por tu opinion! Calificaste #{descripcion} con #{puntaje}"
  end

  def self.error
    '❌ No pudimos registrar tu calificación.'
  end
end
