require_relative '../dominio/sugerencias_clima'
require_relative '../dominio/sugerencias_likes'
require_relative '../dominio/sugerencias_vacias'

class MapeadorSugerenciasApi
  def self.desde_json(datos)
    return datos if es_objeto_dominio?(datos)
    return SugerenciasVacias.new if datos.nil? || datos.empty?

    lista = datos.is_a?(Array) ? datos : [datos]
    primer_elemento = lista.first

    return construir_clima(lista) if es_clima?(primer_elemento)

    construir_likes(lista)
  end

  def self.es_objeto_dominio?(obj)
    obj.is_a?(SugerenciasClima) ||
      obj.is_a?(SugerenciasLikes) ||
      obj.is_a?(SugerenciasVacias)
  end

  def self.es_clima?(item)
    return false unless item.is_a?(Hash)

    item.key?(:clima) || item.key?('clima')
  end

  def self.construir_clima(datos)
    clima = (datos.first[:clima] || datos.first['clima'] || 'despejado').to_s
    items = datos.map do |elem|
      h = simbolizar(elem)
      SugerenciasClima::Item.new(titulo: h[:titulo], tipo: h[:tipo])
    end
    SugerenciasClima.new(clima: clima, items: items)
  end

  def self.construir_likes(datos)
    items = datos.map do |elem|
      h = simbolizar(elem)
      SugerenciasLikes::Item.new(titulo: h[:titulo], tipo: h[:tipo], likes: h[:likes])
    end
    SugerenciasLikes.new(items: items)
  end

  def self.simbolizar(hash)
    hash.transform_keys(&:to_sym)
  end
end
