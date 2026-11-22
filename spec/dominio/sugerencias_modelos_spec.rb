require 'spec_helper'
require_relative '../../app/dominio/detalles_omdb'
require_relative '../../app/dominio/sugerencia_detallada'
require_relative '../../app/dominio/sugerencias_clima'
require_relative '../../app/dominio/sugerencias_likes'
require_relative '../../app/dominio/sugerencias_vacias'

describe 'Modelos de dominio de sugerencias' do
  describe SugerenciaDetallada do
    let(:detalles) { DetallesOmdb.new(director: 'Nolan', actores: 'DiCaprio', sinopsis: 'Trama') }
    let(:sug) { described_class.new(titulo: 'Inception', genero: 'Sci-Fi', anio: 2010, detalles_omdb: detalles) }

    it 'encapsula datos basicos de la pelicula' do
      expect(sug.titulo).to eq('Inception')
      expect(sug.anio).to eq(2010)
      expect(sug.genero).to eq('Sci-Fi')
    end

    it 'delega los detalles de OMDB' do
      expect(sug.director).to eq('Nolan')
      expect(sug.actores).to eq('DiCaprio')
      expect(sug.sinopsis).to eq('Trama')
    end

    it 'permite generar una copia con nueva sinopsis' do
      nueva = sug.con_sinopsis('Nueva sinopsis')
      expect(nueva.sinopsis).to eq('Nueva sinopsis')
      expect(sug.sinopsis).to eq('Trama')
    end
  end

  describe SugerenciasClima do
    let(:item) { SugerenciasClima::Item.new(titulo: 'Chernobyl', tipo: 'miniserie') }
    let(:sug) { described_class.new(clima: 'lluvia_hoy', items: [item]) }

    it 'encapsula el clima y sus items' do
      expect(sug.clima).to eq('lluvia_hoy')
      expect(sug.items.size).to eq(1)
      expect(sug.items.first.titulo).to eq('Chernobyl')
    end
  end

  describe SugerenciasLikes do
    let(:item) { SugerenciasLikes::Item.new(titulo: 'Inception', tipo: 'pelicula', likes: 100) }
    let(:sug) { described_class.new(items: [item]) }

    it 'encapsula los items rankeados por likes' do
      expect(sug.items.size).to eq(1)
      expect(sug.items.first.titulo).to eq('Inception')
      expect(sug.items.first.likes).to eq(100)
    end
  end

  describe SugerenciasVacias do
    it 'indica que esta vacia' do
      expect(described_class.new).to be_empty
    end
  end
end
