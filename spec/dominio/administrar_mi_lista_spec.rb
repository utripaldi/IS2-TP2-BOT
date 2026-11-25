require 'spec_helper'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/errores'
require_relative '../../app/dominio/administrar_mi_lista'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/resultado_lista'
require_relative '../../app/dominio/usuario'
require_relative '../../app/puertos/puerto_api'

describe AdministrarMiLista do
  let(:puerto) { instance_double(PuertoApi) }
  let(:administrador) { described_class.new(puerto) }
  let(:usuario) { Usuario.new(nombre: 'Ana', email: 'ana@mail.com', chat_id: '1') }

  def resultado(titulo: 'Inception', agregado: true, cantidad: 1)
    contenido = ContenidoLista.new(titulo: titulo, tipo: 'pelicula')
    ResultadoLista.new(contenido: contenido, cantidad: cantidad, agregado: agregado)
  end

  it 'lanza TituloRequeridoError cuando no viene el titulo' do
    expect(puerto).not_to receive(:agregar_a_lista)
    expect { administrador.agregar(usuario, '  ') }.to raise_error(TituloRequeridoError)
  end

  it 'agrega el contenido con el email del usuario retornando ResultadoLista' do
    allow(puerto).to receive(:agregar_a_lista) do |contenido|
      expect(contenido).to have_attributes(email: usuario.email, titulo: 'Inception')
      resultado
    end
    expect(administrador.agregar(usuario, ' Inception ')).to have_attributes(agregado: true, cantidad: 1)
  end

  it 'retorna ResultadoLista cuando el contenido es duplicado' do
    allow(puerto).to receive(:agregar_a_lista).and_return(resultado(titulo: 'Parasite', agregado: false, cantidad: 8))
    expect(administrador.agregar(usuario, 'Parasite')).to have_attributes(agregado: false, cantidad: 8)
  end

  it 'propaga ListaLlenaError y ContenidoInexistenteError' do
    allow(puerto).to receive(:agregar_a_lista).and_raise(ListaLlenaError)
    expect { administrador.agregar(usuario, 'x') }.to raise_error(ListaLlenaError)
    allow(puerto).to receive(:agregar_a_lista).and_raise(ContenidoInexistenteError)
    expect { administrador.agregar(usuario, 'x') }.to raise_error(ContenidoInexistenteError)
  end

  it 'propaga el error de la API al agregar' do
    allow(puerto).to receive(:agregar_a_lista).and_raise(ApiError)
    expect { administrador.agregar(usuario, 'x') }.to raise_error(ApiError)
  end

  it 'obtiene la lista de contenidos del usuario' do
    lista = ListaContenidos.new(peliculas: [ContenidoLista.new(titulo: 'Parasite', genero: 'Drama', anio: 2019)])
    allow(puerto).to receive(:obtener_lista).with(usuario.email).and_return(lista)
    expect(administrador.ver(usuario)).to eq(lista)
  end

  it 'propaga el error de la API al obtener la lista' do
    allow(puerto).to receive(:obtener_lista).and_raise(ApiError)
    expect { administrador.ver(usuario) }.to raise_error(ApiError)
  end

  it 'elimina el contenido con el email del usuario' do
    allow(puerto).to receive(:eliminar_de_lista) { |contenido| contenido }
    expect(administrador.eliminar(usuario, ' Inception ')).to have_attributes(email: usuario.email, titulo: 'Inception')
  end

  it 'no llama a la API al eliminar sin titulo' do
    expect(puerto).not_to receive(:eliminar_de_lista)
    expect { administrador.eliminar(usuario, '  ') }.to raise_error(TituloRequeridoError)
  end
end
