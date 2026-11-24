require 'spec_helper'
require_relative '../../app/dominio/despachador_intenciones'
require_relative '../../app/dominio/gestor_lista'
require_relative '../../app/dominio/novedad'
require_relative '../../app/dominio/novedades'
require_relative '../../app/dominio/sugerencias_vacias'
require_relative '../../app/dominio/sugeridor'
require_relative '../../app/presentadores/presentador_novedades'
require_relative '../../app/presentadores/presentador_registro'
require_relative '../../app/presentadores/presentador_sugerencias'

describe DespachadorIntenciones do
  let(:sugeridor) { instance_double(Sugeridor, para: 'sugerencias') }
  let(:novedades) { instance_double(Novedades, para: [novedad]) }
  let(:lista) { instance_double(GestorLista, agregar: 'agregado', ver: 'vista') }
  let(:usuario) { Struct.new(:nombre).new('Ana') }
  let(:despachador) do
    described_class.new(
      sugeridor: sugeridor,
      novedades: novedades,
      lista: lista
    )
  end

  def novedad
    Novedad.new(codigo: 'P1', titulo: 'Titanic', tipo: 'pelicula', anio: 1997)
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
      PresentadorRegistro.usuario_ya_registrado('Ana')
    )
  end

  it 'usa el manejador por defecto para intenciones no registradas' do
    allow(Mensajes).to receive(:mensaje_default_registrado).with('Ana').and_return('por defecto')
    expect(despachador.despachar(:saludo, usuario, nil)).to eq('por defecto')
  end
end
