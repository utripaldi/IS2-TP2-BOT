require 'spec_helper'
require_relative '../../app/dominio/novedad'
require_relative '../../app/presentadores/presentador_novedades'

describe PresentadorNovedades do
  let(:novedad_peli) { Novedad.new(codigo: 'P1', titulo: 'Titanic', tipo: 'pelicula', anio: 1997) }
  let(:novedad_serie) { Novedad.new(codigo: 'S1', titulo: 'Friends', tipo: 'serie', anio: 1994) }
  let(:novedad_mini) { Novedad.new(codigo: 'MS1', titulo: 'Chernobyl', tipo: 'miniserie', anio: 2019) }
  let(:texto) { described_class.render([novedad_peli, novedad_serie, novedad_mini]) }

  it 'incluye encabezado y pelicula en novedades' do
    expect(texto).to include("🔔 🆕 Últimas novedades\n_______________________", '📽️ Titanic (1997)')
  end

  it 'incluye series y miniseries en novedades' do
    expect(texto).to include('📺 Friends (1994)', '🎬 Chernobyl (2019)')
  end

  it 'informa cuando no hay novedades' do
    esperado = "🔔 🆕 Últimas novedades\n_______________________\nPor el momento no tenemos novedades disponibles."
    expect(described_class.render([])).to eq(esperado)
    expect(described_class.render(nil)).to eq(esperado)
  end

  it 'formatea mensaje de error' do
    expect(described_class.error).to eq(
      '❌ Ocurrió un error al obtener las novedades. Por favor, intentá nuevamente más tarde.'
    )
  end
end
