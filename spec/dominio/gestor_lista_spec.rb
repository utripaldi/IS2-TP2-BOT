require 'spec_helper'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/gestor_lista'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/resultado_lista'
require_relative '../../app/dominio/usuario'
require_relative '../../app/puertos/puerto_api'

describe GestorLista do
  let(:puerto) { instance_double(PuertoApi) }
  let(:gestor) { described_class.new(puerto) }
  let(:usuario) { Usuario.new(nombre: 'Ana', email: 'ana@mail.com', chat_id: '1') }

  def resultado(titulo: 'Inception', agregado: true, cantidad: 1)
    contenido = ContenidoLista.new(titulo: titulo, tipo: 'pelicula')
    ResultadoLista.new(contenido: contenido, cantidad: cantidad, agregado: agregado)
  end

  it 'pide el titulo cuando no viene en el mensaje' do
    expect(puerto).not_to receive(:agregar_a_lista)
    expect(gestor.agregar(usuario, '  ')).to eq(MensajesLista.titulo_requerido)
  end

  it 'agrega el contenido con el email del usuario' do
    allow(puerto).to receive(:agregar_a_lista) do |contenido|
      expect(contenido).to have_attributes(email: usuario.email, titulo: 'Inception')
      resultado
    end
    expect(gestor.agregar(usuario, ' Inception ')).to eq(MensajesLista.contenido_agregado('Inception', 'pelicula', 1))
  end

  it 'informa cuando el contenido ya estaba en la lista' do
    allow(puerto).to receive(:agregar_a_lista).and_return(resultado(titulo: 'Parasite', agregado: false, cantidad: 8))
    expect(gestor.agregar(usuario, 'Parasite')).to eq(MensajesLista.contenido_duplicado('Parasite', 'pelicula', 8))
  end

  it 'traduce lista llena y contenido inexistente' do
    allow(puerto).to receive(:agregar_a_lista).and_raise(ListaLlenaError)
    expect(gestor.agregar(usuario, 'x')).to eq(MensajesLista.lista_llena)
    allow(puerto).to receive(:agregar_a_lista).and_raise(ContenidoInexistenteError)
    expect(gestor.agregar(usuario, 'x')).to eq(MensajesLista.contenido_inexistente)
  end

  it 'traduce el error generico de la API al agregar' do
    allow(puerto).to receive(:agregar_a_lista).and_raise(ApiError)
    expect(gestor.agregar(usuario, 'x')).to eq(MensajesLista.error_al_agregar)
  end

  it 'muestra la lista del usuario' do
    lista = ListaContenidos.new(peliculas: [ContenidoLista.new(titulo: 'Parasite', genero: 'Drama', anio: 2019)])
    allow(puerto).to receive(:obtener_lista).with(usuario.email).and_return(lista)
    expect(gestor.ver(usuario)).to eq(MensajesLista.mostrar(lista))
  end

  it 'traduce el error de la API al obtener la lista' do
    allow(puerto).to receive(:obtener_lista).and_raise(ApiError)
    expect(gestor.ver(usuario)).to eq(MensajesLista.error_al_obtener)
  end
end
