require 'spec_helper'
require 'faraday'
require_relative '../../app/adaptadores/adaptador_gemini'

describe AdaptadorGemini do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:json_generado) do
    { candidates: [{ content: { parts: [{ text: '{"intencion":"dar_nombre","datos":{"nombre":"Pepito"}}' }] } }] }.to_json
  end
  let(:response_gemini) { Struct.new(:status, :body).new(200, json_generado) }
  let(:json_agregar_lista) do
    { candidates: [{ content: { parts: [{
      text: '{"intencion":"agregar_a_lista","datos":{"titulo":"Inception"}}'
    }] } }] }.to_json
  end

  it 'parsea respuesta json valida devuelta por la API de Gemini' do
    allow(http_client).to receive(:post).and_return(response_gemini)
    adaptador = described_class.new('fake_key', http_client)
    contexto = ContextoConversacion.new(estado: :esperando_nombre)
    expect(adaptador.interpretar('Soy Pepito', contexto).intencion).to eq(:dar_nombre)
  end

  it 'parsea intencion pedir_sugerencias devuelta por la API de Gemini' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"pedir_sugerencias"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    adaptador = described_class.new('fake_key', http_client)
    expect(adaptador.interpretar('dame sugerencias').intencion).to eq(:pedir_sugerencias)
  end

  it 'parsea intencion pedir_novedades devuelta por la API de Gemini' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"pedir_novedades"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    adaptador = described_class.new('fake_key', http_client)
    expect(adaptador.interpretar('Quiero ver novedades').intencion).to eq(:pedir_novedades)
  end

  it 'parsea la intencion agregar_a_lista con el titulo del contenido' do
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json_agregar_lista))
    adaptador = described_class.new('fake_key', http_client)
    resultado = adaptador.interpretar('Quiero agregar Inception a mi lista')
    expect(resultado.intencion).to eq(:agregar_a_lista)
    expect(resultado.titulo).to eq('Inception')
  end

  it 'parsea la intencion ver_lista devuelta por la API de Gemini' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"ver_lista"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    adaptador = described_class.new('fake_key', http_client)
    expect(adaptador.interpretar('Quiero ver mi lista').intencion).to eq(:ver_lista)
  end

  it 'devuelve intencion :error cuando no hay api_key configurada' do
    adaptador = described_class.new(nil)
    resultado = adaptador.interpretar('hola')
    expect(resultado.intencion).to eq(:error)
  end

  it 'devuelve intencion :error cuando falla la conexion con Gemini' do
    allow(http_client).to receive(:post).and_raise(Faraday::ConnectionFailed.new('timeout'))
    adaptador = described_class.new('fake_key', http_client)
    resultado = adaptador.interpretar('hola')
    expect(resultado.intencion).to eq(:error)
  end

  describe '#traducir_al_espanol' do
    let(:body_traduccion) do
      { candidates: [{ content: { parts: [{ text: 'Un ladrón que roba secretos...' }] } }] }.to_json
    end

    it 'devuelve el texto traducido cuando Gemini responde 200' do
      allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, body_traduccion))
      adaptador = described_class.new('fake_key', http_client)
      expect(adaptador.traducir_al_espanol('A thief who steals...')).to eq('Un ladrón que roba secretos...')
    end

    it 'devuelve el texto original si falla la llamada o timeout' do
      allow(http_client).to receive(:post).and_raise(Faraday::ConnectionFailed.new('timeout'))
      adaptador = described_class.new('fake_key', http_client)
      expect(adaptador.traducir_al_espanol('Original text')).to eq('Original text')
    end
  end
end
