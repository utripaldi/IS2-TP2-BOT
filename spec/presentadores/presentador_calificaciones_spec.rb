require 'spec_helper'
require_relative '../../app/presentadores/presentador_calificaciones'

describe PresentadorCalificaciones do
  it 'formatea confirmacion de calificacion' do
    expect(described_class.registrada('Inception', 5)).to eq(
      '¡Gracias por tu opinion! Calificaste Inception con 5'
    )
  end

  it 'formatea mensaje de error' do
    expect(described_class.error).to eq(
      '❌ No pudimos registrar tu calificación.'
    )
  end
end
