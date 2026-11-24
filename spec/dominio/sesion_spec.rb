require 'spec_helper'
require_relative '../../app/dominio/sesion'

describe Sesion do
  subject(:sesion) { described_class.new(username: 'carlos_tg') }

  it 'comienza en el estado inicial y sin registrar' do
    expect(sesion.estado).to eq(described_class::INICIO)
    expect(sesion).not_to be_registrado
    expect(sesion.username).to eq('carlos_tg')
  end

  it 'modela el registro como un estado explicito' do
    sesion.marcar_registrado

    expect(sesion).to be_registrado
    expect(sesion.estado).to eq(described_class::REGISTRADO)
  end

  it 'vuelve al inicio cuando se marca como no registrado' do
    sesion.marcar_registrado.marcar_registrado(valor: false)

    expect(sesion).not_to be_registrado
    expect(sesion.estado).to eq(described_class::INICIO)
  end

  it 'no pide datos ni cambia el estado si ya esta registrada' do
    sesion.marcar_registrado

    expect(sesion.solicitar_dato_faltante).to be_nil
    expect(sesion.estado).to eq(described_class::REGISTRADO)
  end

  it 'conserva la espera de datos al marcar como no registrado' do
    sesion.solicitar_dato_faltante
    sesion.marcar_registrado(valor: false)

    expect(sesion.estado).to eq(described_class::ESPERANDO_NOMBRE)
  end

  it 'transiciona a esperando nombre al pedir el nombre' do
    expect(sesion.solicitar_dato_faltante).to eq(:nombre)
    expect(sesion.estado).to eq(described_class::ESPERANDO_NOMBRE)
  end

  it 'transiciona a esperando email luego de completar el nombre' do
    sesion.solicitar_dato_faltante
    sesion.completar_nombre(nil, 'Ana')

    expect(sesion.solicitar_dato_faltante).to eq(:email)
    expect(sesion.estado).to eq(described_class::ESPERANDO_EMAIL)
  end

  it 'expone cuando espera el nombre' do
    sesion.solicitar_dato_faltante

    expect(sesion).to be_esperando_nombre
  end

  it 'usa el texto como nombre solo mientras espera el nombre' do
    sesion.completar_nombre(nil, 'Ana')
    expect(sesion.nombre).to be_nil

    sesion.solicitar_dato_faltante
    sesion.completar_nombre(nil, 'Ana')
    expect(sesion.nombre).to eq('Ana')
  end

  it 'extrae el email del texto y permite descartarlo' do
    sesion.completar_email(nil, 'Mi mail es ana@netflix.com')
    expect(sesion.email).to eq('ana@netflix.com')

    sesion.descartar_email
    expect(sesion.email).to be_nil
  end

  it 'reconoce cuando estan completos los datos' do
    sesion.completar_nombre('Ana').completar_email('ana@netflix.com')

    expect(sesion).to be_datos_completos
    expect(sesion.solicitar_dato_faltante).to be_nil
  end
end
