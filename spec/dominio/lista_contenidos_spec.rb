require 'spec_helper'
require_relative '../../app/dominio/lista_contenidos'

describe ListaContenidos do
  it 'suma los contenidos de todos los tipos' do
    lista = described_class.new(peliculas: %i[p1 p2], series: %i[s1], miniseries: [])
    expect(lista.cantidad).to eq(3)
  end

  it 'se considera vacia cuando no tiene contenidos' do
    expect(described_class.new).to be_vacia
  end

  it 'no se considera vacia cuando tiene contenido' do
    expect(described_class.new(series: [:s1])).not_to be_vacia
  end
end
