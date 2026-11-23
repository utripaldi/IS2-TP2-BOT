require 'spec_helper'
require_relative '../../app/dominio/interpretacion_ia'

describe InterpretacionIA do
  subject(:interpretacion) do
    described_class.new(:registrarse, nombre: 'Ana', email: 'ana@netflix.com', titulo: 'Inception')
  end

  it 'expone campos explícitos en lugar de un hash de datos' do
    expect(interpretacion).to have_attributes(intencion: :registrarse, nombre: 'Ana', email: 'ana@netflix.com', titulo: 'Inception')
    expect(interpretacion).not_to respond_to(:datos)
  end

  it 'convierte intenciones válidas en símbolos' do
    expect(described_class.new('DAR_NOMBRE').intencion).to eq(:dar_nombre)
  end

  it 'mapea intenciones desconocidas a :desconocido' do
    expect(described_class.new(:inventada).intencion).to eq(:desconocido)
    expect(described_class.new(nil).intencion).to eq(:desconocido)
  end

  it 'mantiene la normalización como responsabilidad privada' do
    expect(interpretacion).not_to respond_to(:normalizar_intencion)
  end
end
