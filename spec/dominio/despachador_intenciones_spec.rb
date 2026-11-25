require 'spec_helper'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/consulta_likes'
require_relative '../../app/dominio/despachador_intenciones'
require_relative '../../app/dominio/errores'
require_relative '../../app/dominio/administrar_mi_lista'
require_relative '../../app/dominio/interpretacion_ia'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/novedad'
require_relative '../../app/dominio/novedades'
require_relative '../../app/dominio/resultado_lista'
require_relative '../../app/dominio/sugerencias_vacias'
require_relative '../../app/dominio/sugeridor'
require_relative '../../app/presentadores/presentador_conversacion'
require_relative '../../app/presentadores/presentador_likes'
require_relative '../../app/presentadores/presentador_lista'
require_relative '../../app/presentadores/presentador_novedades'
require_relative '../../app/presentadores/presentador_registro'
require_relative '../../app/presentadores/presentador_sugerencias'

describe DespachadorIntenciones do
  let(:sugeridor) { instance_double(Sugeridor, para: 'sugerencias') }
  let(:novedades) { instance_double(Novedades, para: [novedad]) }
  let(:lista) { instance_double(AdministrarMiLista) }
  let(:usuario) { Struct.new(:nombre, :email).new('Juan', 'juan@mail.com') }
  let(:despachador) do
    described_class.new(
      sugeridor: sugeridor,
      novedades: novedades,
      lista: lista,
      likes: consulta_likes
    )
  end

  def consulta_likes
    @consulta_likes ||= instance_double(ConsultaLikes)
  end

  def novedad
    Novedad.new(codigo: 'P1', titulo: 'Titanic', tipo: 'pelicula', anio: 1997)
  end

  def resultado_lista
    contenido = ContenidoLista.new(titulo: 'Inception', tipo: 'pelicula')
    ResultadoLista.new(contenido: contenido, cantidad: 1, agregado: true)
  end

  def resultado_eliminar
    contenido = ContenidoLista.new(titulo: 'Inception', tipo: 'pelicula')
    ResultadoLista.new(contenido: contenido, cantidad: 0, agregado: false)
  end

  it 'despacha sugerencias renderizando con PresentadorSugerencias' do
    sugerencia = SugerenciasVacias.new
    allow(sugeridor).to receive(:para).with(usuario).and_return(sugerencia)
    expect(despachador.despachar(:pedir_sugerencias, usuario, nil)).to eq(
      PresentadorSugerencias.render(sugerencia)
    )
  end

  it 'despacha novedades renderizando con PresentadorNovedades' do
    expect(despachador.despachar(:pedir_novedades, usuario, nil)).to eq(
      PresentadorNovedades.render([novedad])
    )
  end

  it 'reutiliza el manejador para las intenciones de registro' do
    expect(despachador.despachar(:dar_email, usuario, nil)).to eq(
      PresentadorRegistro.usuario_ya_registrado('Juan')
    )
  end

  it 'usa PresentadorConversacion para intenciones no registradas' do
    expect(despachador.despachar(:saludo, usuario, nil)).to eq(
      PresentadorConversacion.saludo_registrado('Juan')
    )
  end

  it 'despacha agregar_a_lista renderizando con PresentadorLista' do
    inter = InterpretacionIA.new(:agregar_a_lista, titulo: 'Inception')
    allow(lista).to receive(:agregar).with(usuario, 'Inception').and_return(resultado_lista)
    expect(despachador.despachar(:agregar_a_lista, usuario, inter)).to eq(
      PresentadorLista.render_agregar(resultado_lista)
    )
  end

  it 'despacha agregar_a_lista manejando errores con PresentadorLista' do
    inter = InterpretacionIA.new(:agregar_a_lista, titulo: 'x')
    allow(lista).to receive(:agregar).with(usuario, 'x').and_raise(ListaLlenaError)
    expect(despachador.despachar(:agregar_a_lista, usuario, inter)).to eq(
      PresentadorLista.render_error_agregar(ListaLlenaError.new)
    )
  end

  it 'despacha ver_lista renderizando con PresentadorLista' do
    lista_mock = ListaContenidos.new
    allow(lista).to receive(:ver).with(usuario).and_return(lista_mock)
    expect(despachador.despachar(:ver_lista, usuario, nil)).to eq(
      PresentadorLista.render(lista_mock)
    )
  end

  it 'despacha ver_lista manejando error con PresentadorLista' do
    allow(lista).to receive(:ver).with(usuario).and_raise(ApiError)
    expect(despachador.despachar(:ver_lista, usuario, nil)).to eq(
      PresentadorLista.error_al_obtener
    )
  end

  it 'despacha eliminar_de_lista renderizando con PresentadorLista' do
    inter = InterpretacionIA.new(:eliminar_de_lista, titulo: 'Inception')
    allow(lista).to receive(:eliminar).with(usuario, 'Inception').and_return(resultado_eliminar)
    expect(despachador.despachar(:eliminar_de_lista, usuario, inter)).to eq(
      PresentadorLista.render_eliminar(resultado_eliminar)
    )
  end

  it 'despacha eliminar_de_lista manejando errores con PresentadorLista' do
    inter = InterpretacionIA.new(:eliminar_de_lista, titulo: 'Inception')
    allow(lista).to receive(:eliminar).and_raise(ContenidoNoEnListaError)
    expect(despachador.despachar(:eliminar_de_lista, usuario, inter)).to eq(
      PresentadorLista.contenido_no_en_lista
    )
  end

  it 'despacha consultar_likes renderizando con PresentadorLikes' do
    likes = ListaContenidos.new
    allow(consulta_likes).to receive(:para).with(usuario).and_return(likes)
    expect(despachador.despachar(:consultar_likes, usuario, nil)).to eq(PresentadorLikes.render(likes))
  end

  it 'despacha consultar_likes manejando el error de la API' do
    allow(consulta_likes).to receive(:para).and_raise(ApiError)
    expect(despachador.despachar(:consultar_likes, usuario, nil)).to eq(PresentadorLikes.error_al_obtener)
  end
end
