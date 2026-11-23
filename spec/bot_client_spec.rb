require 'spec_helper'
require 'web_mock'
# Uncomment to use VCR
# require 'vcr_helper'

require "#{File.dirname(__FILE__)}/../app/bot_client"
require "#{File.dirname(__FILE__)}/../app/presentadores/presentador_sugerencias"
require "#{File.dirname(__FILE__)}/../app/adaptadores/mapeador_sugerencias_api"

def when_i_send_text(token, message_text)
  body = { "ok": true, "result": [{ "update_id": 693_981_718,
                                    "message": { "message_id": 11,
                                                 "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                                                 "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                                                 "date": 1_557_782_998, "text": message_text,
                                                 "entities": [{ "offset": 0, "length": 6, "type": 'bot_command' }] } }] }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def when_i_send_keyboard_updates(token, message_text, inline_selection)
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": { "id": '608740940475689651', "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                          "message": {
                            "message_id": 626,
                            "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                            "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                            "date": 1_595_282_006,
                            "text": message_text,
                            "reply_markup": {
                              "inline_keyboard": [
                                [{ "text": 'Jon Snow', "callback_data": '1' }],
                                [{ "text": 'Daenerys Targaryen', "callback_data": '2' }],
                                [{ "text": 'Ned Stark', "callback_data": '3' }]
                              ]
                            }
                          },
                          "chat_instance": '2671782303129352872',
                          "data": inline_selection }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def cuando_envio_actualizacion_de_calificacion(token, message_text, callback_data)
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_908,
      "callback_query": {
        "id": '608740940475689652',
        "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio',
                  "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
        "message": {
          "message_id": 627,
          "from": { "id": 715_612_264, "is_bot": true, "first_name": 'parana-bot',
                    "username": 'parana_bot' },
          "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter',
                    "username": 'egutter', "type": 'private' },
          "date": 1_595_282_006,
          "text": message_text
        },
        "chat_instance": '2671782303129352872',
        "data": callback_data
      }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def entonces_respondo_callback_query(token)
  stub_request(:post, "https://api.telegram.org/bot#{token}/answerCallbackQuery")
    .to_return(body: '{"ok":true,"result":true}', status: 200, headers: {})
end

def then_i_get_text(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544', 'text' => message_text }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def configurar_sugerencia_detallada(api, adaptador_ia)
  api.registrar_usuario(email: 'egutter@mail.com', nombre: 'Emilio', chat_id: '141733544')
  api.sugerencias_mock = [{ codigo: 'P1', titulo: 'Inception', genero: 'Ficción', anio: 2010,
                            director: 'Christopher Nolan', actores: 'Leonardo DiCaprio',
                            sinopsis: 'A thief who steals corporate secrets...' }]
  adaptador_ia.traduccion_mock = 'Un ladrón que roba secretos corporativos...'
end

def mensaje_agregado_a_lista_esperado
  "✅ ¡Agregado a tu lista!\n_______________________\n\n" \
    "🎥 Parasite\n\n" \
    "📋 Tenés 8 de 20 contenidos guardados.\n\n" \
    '🍿 ¡Ya lo tenés a mano para verlo más adelante!'
end

def mensaje_lista_esperado
  "📋 Mi lista\n_______________________\n\n" \
    "🎥 Películas\n• El Padrino · Crimen · 1972\n\n" \
    '📂 Tenés 1 de 20 contenidos guardados.'
end

def then_i_get_keyboard_message(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544',
              'reply_markup' => '{"inline_keyboard":[[{"text":"Jon Snow","callback_data":"1"},{"text":"Daenerys Targaryen","callback_data":"2"},{"text":"Ned Stark","callback_data":"3"}]]}',
              'text' => 'Quien se queda con el trono?' }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

describe 'BotClient' do
  let(:api) { AdaptadorApiMock.new }
  let(:ia) { AdaptadorIAMock.new('') }
  let(:token) { 'fake_token' }

  it 'should get a /version message and respond with current version' do
    when_i_send_text(token, '/version')
    then_i_get_text(token, Version.current)

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'should get a /say_hi message and respond with Hola Emilio' do
    when_i_send_text(token, '/say_hi Emilio')
    then_i_get_text(token, 'Hola, Emilio')

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'should get a /start message and respond with Hola' do
    when_i_send_text(token, '/start')
    then_i_get_text(token, 'Hola, Emilio')

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'should get a /stop message and respond with Chau' do
    when_i_send_text(token, '/stop')
    then_i_get_text(token, 'Chau, egutter')

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'should get a /tv message and respond with an inline keyboard' do
    when_i_send_text(token, '/tv')
    then_i_get_keyboard_message(token, 'Quien se queda con el trono?')

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'should get a "Quien se queda con el trono?" message and respond with' do
    when_i_send_keyboard_updates(token, 'Quien se queda con el trono?', '2')
    then_i_get_text(token, 'A mi también me encantan los dragones!')

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'should handle a rating callback with the content code and score' do
    cuando_envio_actualizacion_de_calificacion(token, '🎬✨ ¡Hola, Emilio! Acabás de ver el episodio 2 de Stranger Things. ¿Qué te pareció?', 'calificar:EP2:5')
    entonces_respondo_callback_query(token)
    then_i_get_text(token, Mensajes.mensaje_calificacion_registrada('Inception', 5))
    BotClient.new(api, ia, token).run_once
  end

  it 'should get an unknown message message and respond with Do not understand' do
    when_i_send_text(token, '/unknown')
    then_i_get_text(token, 'Uh? No te entiendo! Me repetis la pregunta?')

    app = BotClient.new(api, ia, token)

    app.run_once
  end

  it 'Registro exitoso cuando el usuario envía su nombre y mail' do
    when_i_send_text(token, 'Hola mi nombre es Juan y mi mail es juan@mail.com')
    then_i_get_text(token, 'Juan, tu usuario asociado al mail juan@mail.com fue creado con exito ¿Que deseas hacer ahora?')

    app = BotClient.new(api, ia, token, 'error', nil)
    app.run_once
  end

  it 'devuelve sugerencias de likes cuando un usuario registrado las solicita' do
    api.registrar_usuario(email: 'egutter@mail.com', nombre: 'Emilio', chat_id: '141733544')
    when_i_send_text(token, 'Quiero sugerencias')
    then_i_get_text(token, PresentadorSugerencias.render(MapeadorSugerenciasApi.desde_json(api.sugerencias_mock)))
    BotClient.new(api, ia, token, 'error', nil).run_once
  end

  it 'devuelve sugerencias de clima cuando la API retorna pronostico del clima' do
    api.registrar_usuario(email: 'egutter@mail.com', nombre: 'Emilio', chat_id: '141733544')
    api.sugerencias_mock = [{ codigo: 'P1', titulo: 'Inception', tipo: 'pelicula', clima: 'lluvia_hoy' }]
    when_i_send_text('fake_token', 'Quiero sugerencias')
    then_i_get_text('fake_token', PresentadorSugerencias.render(MapeadorSugerenciasApi.desde_json(api.sugerencias_mock)))
    BotClient.new(api, ia, 'fake_token', 'error', nil).run_once
  end

  it 'devuelve sugerencia detallada con sinopsis traducida cuando la API retorna datos de OMDB' do
    configurar_sugerencia_detallada(api, ia)
    sug = MapeadorSugerenciasApi.desde_json(api.sugerencias_mock).con_sinopsis('Un ladrón que roba secretos corporativos...')
    when_i_send_text(token, 'Quiero sugerencias')
    then_i_get_text(token, PresentadorSugerencias.render(sug))
    BotClient.new(api, ia, token, 'error', nil).run_once
  end

  it 'devuelve novedades cuando un usuario registrado las solicita' do
    api.registrar_usuario(email: 'egutter@mail.com', nombre: 'Emilio', chat_id: '141733544')
    when_i_send_text(token, 'Quiero ver novedades')
    then_i_get_text(token, Mensajes.mensaje_novedades(api.novedades_mock))
    BotClient.new(api, ia, token, 'error', nil).run_once
  end

  it 'agrega contenido a la lista y envia el mensaje esperado' do
    api.registrar_usuario(email: 'egutter@mail.com', nombre: 'Emilio', chat_id: '141733544')
    api.resultado_lista_mock = { ok: true, contenido: { titulo: 'Parasite', tipo: 'pelicula' }, cantidad: 8, agregado: true }
    when_i_send_text(token, 'Quiero agregar Parasite a mi lista')
    then_i_get_text(token, mensaje_agregado_a_lista_esperado)
    BotClient.new(api, ia, token, 'error', nil).run_once
  end

  it 'muestra la lista del usuario y envia el mensaje esperado' do
    api.registrar_usuario(email: 'egutter@mail.com', nombre: 'Emilio', chat_id: '141733544')
    api.lista_mock = { peliculas: [{ titulo: 'El Padrino', genero: 'Crimen', anio: 1972 }], series: [], miniseries: [] }
    when_i_send_text(token, 'Quiero ver mi lista')
    then_i_get_text(token, mensaje_lista_esperado)
    BotClient.new(api, ia, token, 'error', nil).run_once
  end
end
