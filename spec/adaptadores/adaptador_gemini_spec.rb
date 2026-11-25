require 'spec_helper'
require 'faraday'
require_relative '../../app/adaptadores/adaptador_gemini'

describe AdaptadorGemini do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:adaptador) { described_class.new('fake_key', http_client) }
  let(:response_gemini) do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"dar_nombre","datos":{"nombre":"Pepito"}}' }] } }] }.to_json
    Struct.new(:status, :body).new(200, json)
  end
  let(:json_agregar_lista) do
    { candidates: [{ content: { parts: [{
      text: '{"intencion":"agregar_a_lista","datos":{"titulo":"Inception"}}'
    }] } }] }.to_json
  end

  def json_eliminar_lista
    { candidates: [{ content: { parts: [{
      text: '{"intencion":"eliminar_de_lista","datos":{"titulo":"Inception"}}'
    }] } }] }.to_json
  end

  it 'parsea respuesta json valida devuelta por la API de Gemini' do
    allow(http_client).to receive(:post).and_return(response_gemini)
    contexto = Sesion.new.tap(&:solicitar_dato_faltante)
    resultado = adaptador.interpretar('Soy Pepito', contexto)
    expect(resultado).to have_attributes(intencion: :dar_nombre, nombre: 'Pepito')
    expect(resultado).not_to respond_to(:datos)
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
    resultado = adaptador.interpretar('Quiero agregar Inception a mi lista')
    expect(resultado).to have_attributes(intencion: :agregar_a_lista, titulo: 'Inception')
    expect(resultado).not_to respond_to(:datos)
  end

  it 'parsea entidades que vienen directamente en la respuesta' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"registrarse","nombre":"Ana","email":"ana@netflix.com"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    resultado = adaptador.interpretar('me llamo Ana, mi mail es ana@netflix.com')
    expect(resultado).to have_attributes(intencion: :registrarse, nombre: 'Ana', email: 'ana@netflix.com')
  end

  it 'mapea una intencion desconocida a :desconocido' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"inventada"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    expect(adaptador.interpretar('texto').intencion).to eq(:desconocido)
  end

  it 'parsea la intencion ver_lista devuelta por la API de Gemini' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"ver_lista"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    adaptador = described_class.new('fake_key', http_client)
    expect(adaptador.interpretar('Quiero ver mi lista').intencion).to eq(:ver_lista)
  end

  it 'parsea la intencion eliminar_de_lista con el titulo del contenido' do
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json_eliminar_lista))
    resultado = adaptador.interpretar('Quiero eliminar Inception de mi lista')
    expect(resultado).to have_attributes(intencion: :eliminar_de_lista, titulo: 'Inception')
  end

  it 'parsea la intencion consultar_likes devuelta por la API de Gemini' do
    json = { candidates: [{ content: { parts: [{ text: '{"intencion":"consultar_likes"}' }] } }] }.to_json
    allow(http_client).to receive(:post).and_return(Struct.new(:status, :body).new(200, json))
    expect(adaptador.interpretar('Quiero ver mis likes').intencion).to eq(:consultar_likes)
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
