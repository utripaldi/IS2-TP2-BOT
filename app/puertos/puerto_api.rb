class PuertoApi
  def buscar_usuario_por_chat_id(_chat_id)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #buscar_usuario_por_chat_id'
  end

  def registrar_usuario(_datos_usuario)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #registrar_usuario'
  end

  def registrar_calificacion(_datos_calificacion)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #registrar_calificacion'
  end

  def obtener_sugerencias(_email)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_sugerencias'
  end

  def obtener_novedades
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_novedades'
  end

  def agregar_a_lista(_datos_contenido)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #agregar_a_lista'
  end

  def obtener_lista(_email)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_lista'
  end
end
