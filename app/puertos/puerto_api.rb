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
end
